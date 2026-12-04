import 'dart:convert';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'note_store.dart';
import 'profile.dart';

/// 서버 함수(analyzeProblem)를 불러 과목·단원 분류와 정답·해설을 받아요.
/// Firebase 설정 전에는 [available]이 false라서 앱은 저장·복습만 동작해요.
class AiService {
  AiService._();
  static final instance = AiService._();

  bool available = false;
  int? creditsLeft;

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
  Future<Note> analyze(Note note, Profile profile, NoteStore store) async {
    if (!available) {
      throw '아직 AI 서버가 연결되지 않았어요.';
    }
    final bytes = await File(note.imagePath).readAsBytes();
    try {
      final callable = FirebaseFunctions.instanceFor(region: 'asia-northeast3')
          .httpsCallable('analyzeProblem',
              options: HttpsCallableOptions(timeout: const Duration(minutes: 5)));
      final res = await callable.call<Map<String, dynamic>>({
        'imageBase64': base64Encode(bytes),
        'profile': profile.toJson(),
        'ocrText': note.ocrText,
      });
      final d = res.data;
      note
        ..subject = d['subject'] as String?
        ..unit = d['unit'] as String?
        ..problemText = d['problemText'] as String?
        ..answer = d['answer'] as String?
        ..explanation = d['explanation'] as String?
        ..confident = d['confident'] as bool?;
      creditsLeft = (d['creditsLeft'] as num?)?.toInt();
      await store.update(note);
      return note;
    } on FirebaseFunctionsException catch (e) {
      throw e.message ?? '해설을 만들지 못했어요.';
    }
  }
}
