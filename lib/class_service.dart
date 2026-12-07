import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import 'ai_service.dart';
import 'lang.dart';
import 'note_store.dart';

/// 학생이 들어간 반 / 선생님이 만든 반.
class ClassInfo {
  ClassInfo({
    required this.id,
    required this.name,
    required this.teacherName,
    this.subject = '',
    this.code,
    this.studentCount = 0,
  });

  final String id;
  final String name;
  final String teacherName;

  /// 반 과목 (비어 있으면 모든 과목). 학생 오답은 과목이 맞는 반 선생님에게만 보여요.
  final String subject;

  /// 선생님에게만 보여요.
  final String? code;
  final int studentCount;

  factory ClassInfo.fromJson(Map<String, dynamic> j) => ClassInfo(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    teacherName: j['teacherName'] as String? ?? '',
    subject: j['subject'] as String? ?? '',
    code: j['code'] as String?,
    studentCount: (j['studentCount'] as num?)?.toInt() ?? 0,
  );
}

/// 선생님이 남긴 코멘트.
class TeacherComment {
  TeacherComment({
    required this.id,
    required this.text,
    required this.teacherName,
    required this.at,
  });

  final String id;
  final String text;
  final String teacherName;
  final DateTime at;

  factory TeacherComment.fromJson(Map<String, dynamic> j) => TeacherComment(
    id: j['id'] as String? ?? '',
    text: j['text'] as String? ?? '',
    teacherName: j['teacherName'] as String? ?? '',
    at: DateTime.fromMillisecondsSinceEpoch((j['at'] as num?)?.toInt() ?? 0),
  );
}

/// 선생님 화면: 반의 학생 한 명.
class StudentSummary {
  StudentSummary({
    required this.uid,
    required this.name,
    required this.shared,
    required this.reviewed,
    required this.neglected,
    this.lastSharedAt,
  });

  final String uid;
  final String name;
  final int shared, reviewed, neglected;
  final DateTime? lastSharedAt;

  factory StudentSummary.fromJson(Map<String, dynamic> j) => StudentSummary(
    uid: j['uid'] as String,
    name: j['name'] as String? ?? '',
    shared: (j['shared'] as num?)?.toInt() ?? 0,
    reviewed: (j['reviewed'] as num?)?.toInt() ?? 0,
    neglected: (j['neglected'] as num?)?.toInt() ?? 0,
    lastSharedAt: _date(j['lastSharedAt']),
  );
}

/// 선생님 화면: 학생이 공유한 오답 하나.
class SharedNote {
  SharedNote({
    required this.noteId,
    required this.level,
    required this.subject,
    required this.unit,
    required this.stem,
    required this.choices,
    required this.answer,
    required this.explanation,
    required this.ocrText,
    required this.hasImage,
    required this.createdAt,
    required this.reviewed,
    required this.neglected,
    required this.similarTotal,
    required this.similarCorrect,
    required this.comments,
  });

  final String noteId;
  final String? level, subject, unit, stem, answer, explanation;
  final List<String> choices;
  final String ocrText;
  final bool hasImage, reviewed, neglected;
  final DateTime? createdAt;
  final int similarTotal, similarCorrect;
  final List<TeacherComment> comments;

  factory SharedNote.fromJson(Map<String, dynamic> j) => SharedNote(
    noteId: j['noteId'] as String? ?? '',
    level: j['level'] as String?,
    subject: j['subject'] as String?,
    unit: j['unit'] as String?,
    stem: j['stem'] as String?,
    choices: ((j['choices'] as List?) ?? const []).cast<String>(),
    answer: j['answer'] as String?,
    explanation: j['explanation'] as String?,
    ocrText: j['ocrText'] as String? ?? '',
    hasImage: j['hasImage'] as bool? ?? false,
    createdAt: _date(j['createdAt']),
    reviewed: j['reviewed'] as bool? ?? false,
    neglected: j['neglected'] as bool? ?? false,
    similarTotal: (j['similarTotal'] as num?)?.toInt() ?? 0,
    similarCorrect: (j['similarCorrect'] as num?)?.toInt() ?? 0,
    comments: _comments(j['comments']),
  );
}

DateTime? _date(Object? v) =>
    v is num ? DateTime.fromMillisecondsSinceEpoch(v.toInt()) : null;

List<TeacherComment> _comments(Object? v) => [
  for (final c in (v as List?) ?? const [])
    TeacherComment.fromJson(Map<String, dynamic>.from(c as Map)),
];

/// 선생님 모드(반) 서버 함수 [classroom]을 불러요.
class ClassService {
  ClassService._();
  static final instance = ClassService._();

  /// 학생으로 들어간 반 (비어 있으면 공유 메뉴를 숨겨요).
  final joined = ValueNotifier<List<ClassInfo>>([]);

  /// 학생: 내가 공유한 문제 id → 선생님 코멘트.
  final comments = ValueNotifier<Map<String, List<TeacherComment>>>({});

  /// 지난번에 쓴 이름 (다음에 미리 채워요).
  String studentName = '';
  String teacherName = '';

  final _timers = <String, Timer>{};

  bool get available => AiService.instance.available;

  Future<Map<String, dynamic>> call(
    String action, [
    Map<String, dynamic> data = const {},
  ]) async {
    if (!available) throw AppLang.t.classNeedsInternet;
    try {
      final res = await FirebaseFunctions.instanceFor(region: 'asia-northeast3')
          .httpsCallable(
            'classroom',
            options: HttpsCallableOptions(timeout: const Duration(seconds: 60)),
          )
          .call<Map<String, dynamic>>({
            ...data,
            'action': action,
            'lang': AppLang.code,
          });
      return Map<String, dynamic>.from(res.data);
    } on FirebaseFunctionsException catch (e) {
      throw e.message ?? AppLang.t.classError;
    }
  }

  // ───────────── 이름 기억 ─────────────

  Future<File> _prefsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/class_prefs.json');
  }

  /// main()에서 불러요. 인터넷이 없으면 조용히 넘어가요.
  Future<void> init() async {
    try {
      final f = await _prefsFile();
      if (await f.exists()) {
        final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        studentName = m['studentName'] as String? ?? '';
        teacherName = m['teacherName'] as String? ?? '';
      }
    } catch (_) {}
    if (!available) return;
    try {
      await refreshStudent();
    } catch (_) {}
  }

  Future<void> _savePrefs() async {
    try {
      await (await _prefsFile()).writeAsString(
        jsonEncode({'studentName': studentName, 'teacherName': teacherName}),
      );
    } catch (_) {}
  }

  // ───────────── 학생 ─────────────

  /// 들어간 반과 선생님 코멘트를 새로 받아요.
  Future<void> refreshStudent() async {
    final c = await call('myClasses');
    joined.value = [
      for (final e in (c['classes'] as List?) ?? const [])
        ClassInfo.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
    await refreshComments();
  }

  Future<void> refreshComments() async {
    final s = await call('myShared');
    final notes = Map<String, dynamic>.from((s['notes'] as Map?) ?? const {});
    comments.value = {
      for (final e in notes.entries)
        e.key: _comments(Map<String, dynamic>.from(e.value as Map)['comments']),
    };
  }

  Future<ClassInfo> join(String code, String name) async {
    final r = await call('joinClass', {'code': code, 'studentName': name});
    studentName = name;
    await _savePrefs();
    await refreshStudent();
    return ClassInfo.fromJson(Map<String, dynamic>.from(r['class'] as Map));
  }

  Future<void> leave(String classId) async {
    await call('leaveClass', {'classId': classId});
    await refreshStudent();
  }

  /// 오답을 선생님에게 공유해요 (사진은 작게 줄여서 한 번만 보내요).
  /// 과목이 맞는 반의 선생님에게만 보여요. 받는 반 목록을 돌려줘요.
  Future<List<ClassInfo>> share(Note note, NoteStore store) async {
    final image = await _smallJpeg(note.imagePath);
    final r = await call('shareNote', {
      ..._fields(note),
      'initial': true,
      if (image != null) 'imageBase64': base64Encode(image),
    });
    note.sharedWithTeacher = true;
    await store.update(note);
    // 방금 다 보냈으니 update가 예약한 동기화는 필요 없어요.
    _timers.remove(note.id)?.cancel();
    return [
      for (final e in (r['to'] as List?) ?? const [])
        ClassInfo.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  Future<void> unshare(Note note, NoteStore store) async {
    await call('unshareNote', {'noteId': note.id});
    note.sharedWithTeacher = false;
    comments.value = {...comments.value}..remove(note.id);
    await store.update(note);
  }

  /// 공유한 문제가 바뀌면(해설·복습) 잠시 뒤 한 번만 서버에 맞춰요.
  void syncLater(Note note) {
    if (!available) return;
    final fields = _fields(note);
    _timers[note.id]?.cancel();
    _timers[note.id] = Timer(const Duration(seconds: 2), () async {
      _timers.remove(note.id);
      try {
        await call('shareNote', fields);
      } catch (_) {}
    });
  }

  void unshareQuietly(String noteId) {
    _timers.remove(noteId)?.cancel();
    if (!available) return;
    call('unshareNote', {'noteId': noteId}).ignore();
  }

  Map<String, dynamic> _fields(Note n) => {
    'noteId': n.id,
    'level': n.level,
    'subject': n.subject,
    'unit': n.unit,
    'stem': n.stem,
    'choices': n.choices,
    'answer': n.answer,
    'explanation': n.explanation,
    'ocrText': n.ocrText,
    'createdAt': n.createdAt.millisecondsSinceEpoch,
    'reviewed': n.reviewed,
    'reviewedAt': (n.reviewedAt ?? (n.reviewed ? DateTime.now() : null))
        ?.millisecondsSinceEpoch,
    'similarTotal': n.similar.where((p) => p.correct != null).length,
    'similarCorrect': n.similar.where((p) => p.correct == true).length,
  };

  // ───────────── 선생님 ─────────────

  Future<ClassInfo> createClass(
    String name,
    String teacher,
    String subject,
  ) async {
    final r = await call('createClass', {
      'name': name,
      'teacherName': teacher,
      'subject': subject,
    });
    teacherName = teacher;
    await _savePrefs();
    return ClassInfo.fromJson(r);
  }

  Future<List<ClassInfo>> teacherClasses() async {
    final r = await call('teacherClasses');
    return [
      for (final e in (r['classes'] as List?) ?? const [])
        ClassInfo.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  Future<void> deleteClass(String classId) =>
      call('deleteClass', {'classId': classId});

  Future<(ClassInfo, List<StudentSummary>)> students(String classId) async {
    final r = await call('classStudents', {'classId': classId});
    return (
      ClassInfo.fromJson(Map<String, dynamic>.from(r['class'] as Map)),
      [
        for (final e in (r['students'] as List?) ?? const [])
          StudentSummary.fromJson(Map<String, dynamic>.from(e as Map)),
      ],
    );
  }

  Future<List<SharedNote>> studentNotes(
    String classId,
    String studentUid,
  ) async {
    final r = await call('studentNotes', {
      'classId': classId,
      'studentUid': studentUid,
    });
    return [
      for (final e in (r['notes'] as List?) ?? const [])
        SharedNote.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  final _images = <String, Uint8List?>{};

  Future<Uint8List?> noteImage(
    String classId,
    String studentUid,
    String noteId,
  ) async {
    final key = '$studentUid/$noteId';
    if (_images.containsKey(key)) return _images[key];
    final r = await call('noteImage', {
      'classId': classId,
      'studentUid': studentUid,
      'noteId': noteId,
    });
    final b64 = r['imageBase64'] as String?;
    return _images[key] = b64 == null ? null : base64Decode(b64);
  }

  Future<TeacherComment> addComment(
    String classId,
    String studentUid,
    String noteId,
    String text,
  ) async {
    final r = await call('addComment', {
      'classId': classId,
      'studentUid': studentUid,
      'noteId': noteId,
      'text': text,
    });
    return TeacherComment.fromJson(
      Map<String, dynamic>.from(r['comment'] as Map),
    );
  }

  Future<void> deleteComment(
    String classId,
    String studentUid,
    String noteId,
    String commentId,
  ) => call('deleteComment', {
    'classId': classId,
    'studentUid': studentUid,
    'noteId': noteId,
    'commentId': commentId,
  });

  Future<void> removeStudent(String classId, String studentUid) =>
      call('removeStudent', {'classId': classId, 'studentUid': studentUid});
}

/// 선생님에게 보낼 사진: 긴 변 1000px, 화질 75 (보통 100~200KB).
Future<Uint8List?> _smallJpeg(String path) async {
  try {
    final bytes = await File(path).readAsBytes();
    return await compute(_shrink, bytes);
  } catch (_) {
    return null;
  }
}

Uint8List? _shrink(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final resized = decoded.width >= decoded.height
      ? (decoded.width > 1000 ? img.copyResize(decoded, width: 1000) : decoded)
      : (decoded.height > 1000
            ? img.copyResize(decoded, height: 1000)
            : decoded);
  return img.encodeJpg(resized, quality: 75);
}
