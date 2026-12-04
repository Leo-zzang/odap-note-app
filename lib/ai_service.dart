import 'dart:convert';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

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
      throw '아직 AI 서버가 연결되지 않았어요.';
    }
    working.add(note.id);
    try {
      final bytes = await File(note.imagePath).readAsBytes();
      final ctx = note.contextPath == null ? null : File(note.contextPath!);
      final ctxBytes =
          ctx != null && await ctx.exists() ? await ctx.readAsBytes() : null;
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
      });
      note.apply(Map<String, dynamic>.from(res.data));
      creditsLeft = (res.data['creditsLeft'] as num?)?.toInt();
      await store.update(note);
      return note;
    } on FirebaseFunctionsException catch (e) {
      throw e.message ?? '정리하지 못했어요.';
    } finally {
      working.remove(note.id);
    }
  }
}
