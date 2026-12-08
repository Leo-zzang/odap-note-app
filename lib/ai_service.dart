import 'dart:convert';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'lang.dart';
import 'note_store.dart';

/// 서버 함수(analyzeProblem)를 불러 학년·과목 분류, 문제 옮겨 적기, 정답·해설을 받아요.
/// Firebase 설정 전에는 [available]이 false라서 문제는 "정리 전" 폴더에 저장만 돼요.
class AiService {
  AiService._();
  static final instance = AiService._();

  bool available = false;
  int? creditsLeft;

  /// 지금 정리 중인 문제 id (화면에 "정리 중" 표시용)
  final Set<String> working = {};

  /// main()에서 한 번 불러요. google-services.json이 없으면 조용히 꺼져요.
  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      final auth = FirebaseAuth.instance;
      // 첫 버전은 익명 로그인. 구글 로그인은 다음 단계에서 붙여요.
      if (auth.currentUser == null) await auth.signInAnonymously();
      available = true;
    } catch (_) {
      available = false;
    }
  }

  /// 문제를 분석해 [note]를 채우고 저장해요. 실패하면 사용자에게 보일 문장을 던져요.
  Future<Note> analyze(Note note, NoteStore store) async {
    if (!available) {
      throw AppLang.t.aiNotConnected;
    }
    working.add(note.id);
    try {
      final bytes = await File(note.imagePath).readAsBytes();
      final ctx = note.contextPath == null ? null : File(note.contextPath!);
      final ctxBytes = ctx != null && await ctx.exists()
          ? await ctx.readAsBytes()
          : null;
      final callable = FirebaseFunctions.instanceFor(region: 'asia-northeast3')
          .httpsCallable(
            'analyzeProblem',
            options: HttpsCallableOptions(timeout: const Duration(minutes: 5)),
          );
      // 이미 있는 폴더 이름을 알려줘서 같은 과목은 같은 폴더에 쌓이게 해요.
      final folders = <String, Map<String, String>>{};
      for (final n in await store.load()) {
        if (n.isOrganized) {
          folders[n.folder!] = {'level': n.level ?? '', 'subject': n.subject!};
        }
      }
      final res = await callable.call<Map<String, dynamic>>({
        'imageBase64': base64Encode(bytes),
        if (ctxBytes != null) 'contextImageBase64': base64Encode(ctxBytes),
        'ocrText': note.ocrText,
        'existingFolders': folders.values.toList(),
        // 학년·과목·단원 이름을 이 언어와 그 나라 교육과정으로 써 줘요.
        'lang': AppLang.code,
      });
      note.apply(Map<String, dynamic>.from(res.data));
      await store.update(note);
      return note;
    } on FirebaseFunctionsException catch (e) {
      throw e.message ?? AppLang.t.organizeError;
    } finally {
      working.remove(note.id);
    }
  }

  /// [정답]/[해설]을 처음 누를 때만 불러요. 같은 문제는 서버에 저장된 해설을 다시 써요.
  Future<Note> explain(Note note, NoteStore store) async {
    if (!available) throw AppLang.t.aiNotConnected;
    try {
      final callable = FirebaseFunctions.instanceFor(region: 'asia-northeast3')
          .httpsCallable(
            'explainProblem',
            options: HttpsCallableOptions(timeout: const Duration(minutes: 5)),
          );
      // 그림이 있는 문제만 사진을 보내요. 나머지는 글자만 (더 싸요).
      final img = note.hasFigure
          ? base64Encode(await File(note.imagePath).readAsBytes())
          : null;
      final res = await callable.call<Map<String, dynamic>>({
        'stem': note.stem ?? note.ocrText,
        'choices': note.choices,
        'level': note.level,
        'subject': note.subject,
        'unit': note.unit,
        'difficulty': note.difficulty,
        'imageBase64': ?img,
        'lang': AppLang.code,
      });
      final data = Map<String, dynamic>.from(res.data);
      note.applyExplain(data);
      final left = (data['creditsLeft'] as num?)?.toInt();
      if (left != null) creditsLeft = left;
      await store.update(note);
      return note;
    } on FirebaseFunctionsException catch (e) {
      throw e.message ?? AppLang.t.explainError;
    }
  }

  /// 다 푼 문제집 한 쪽 사진([jpeg])을 채점해요 (gradePage).
  /// 돌려주는 값: level, subject, levelKind, problems(문제별 위치·학생 답·정답·채점·해설).
  Future<Map<String, dynamic>> gradePage(
    List<int> jpeg,
    NoteStore store,
  ) async {
    if (!available) throw AppLang.t.aiNotConnected;
    try {
      final callable = FirebaseFunctions.instanceFor(region: 'asia-northeast3')
          .httpsCallable(
            'gradePage',
            options: HttpsCallableOptions(timeout: const Duration(minutes: 5)),
          );
      // 이미 있는 폴더 이름을 알려줘서 같은 과목은 같은 폴더에 쌓이게 해요.
      final folders = [
        for (final (l, s) in await store.folders()) {'level': l, 'subject': s},
      ];
      final res = await callable.call<Map<String, dynamic>>({
        'imageBase64': base64Encode(jpeg),
        'existingFolders': folders,
        'lang': AppLang.code,
      });
      final data = Map<String, dynamic>.from(res.data);
      final left = (data['creditsLeft'] as num?)?.toInt();
      if (left != null) creditsLeft = left;
      return data;
    } on FirebaseFunctionsException catch (e) {
      throw e.message ?? AppLang.t.organizeError;
    }
  }

  /// [유사문제]를 누르면 불러요. [easy]가 false면 기본 3문제, true면 또 틀렸을 때 쉬운 문제 2개.
  /// 같은 문제는 서버에 저장된 유사문제를 다시 써요 (이용권·횟수 안 씀).
  Future<Note> similar(Note note, NoteStore store, {bool easy = false}) async {
    if (!available) throw AppLang.t.aiNotConnected;
    try {
      final callable = FirebaseFunctions.instanceFor(region: 'asia-northeast3')
          .httpsCallable(
            'similarProblems',
            options: HttpsCallableOptions(timeout: const Duration(minutes: 5)),
          );
      final img = note.hasFigure
          ? base64Encode(await File(note.imagePath).readAsBytes())
          : null;
      final res = await callable.call<Map<String, dynamic>>({
        'stem': note.stem ?? note.ocrText,
        'choices': note.choices,
        'level': note.level,
        'subject': note.subject,
        'unit': note.unit,
        'difficulty': note.difficulty,
        'imageBase64': ?img,
        'stage': easy ? 'easy' : 'core',
        'lang': AppLang.code,
      });
      final data = Map<String, dynamic>.from(res.data);
      final problems = [
        for (final p in (data['problems'] as List?) ?? const [])
          SimilarProblem.fromJson(Map<String, dynamic>.from(p as Map)),
      ];
      if (problems.isEmpty) throw AppLang.t.similarError;
      // 기본 3문제는 새로 받으면 바꾸고, 쉬운 문제는 뒤에 붙여요.
      note.similar = easy
          ? [...note.similar.where((p) => p.kind != 'easier'), ...problems]
          : problems;
      final left = (data['creditsLeft'] as num?)?.toInt();
      if (left != null) creditsLeft = left;
      await store.update(note);
      return note;
    } on FirebaseFunctionsException catch (e) {
      throw e.message ?? AppLang.t.similarError;
    }
  }
}
