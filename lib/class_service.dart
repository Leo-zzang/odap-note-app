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

  /// 학생: 연결된 부모님 수. 1명 이상이면 모든 오답을 올려 부모님이 볼 수 있게 해요.
  final parentCount = ValueNotifier<int>(0);

  /// 서버에 올라가 있는 내 오답 id → 사진도 올라갔는지.
  Map<String, bool> _remote = {};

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
      // 서버에 classroom 함수가 아직 없을 때 (PR을 합쳐 서버가 올라가기 전).
      final missing =
          e.code == 'unimplemented' ||
          (e.code == 'not-found' &&
              (e.message == null || e.message!.toUpperCase() == 'NOT_FOUND'));
      if (missing) throw AppLang.t.classServerNotReady;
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
    final p = await call('myParents');
    parentCount.value = (p['count'] as num?)?.toInt() ?? 0;
    await refreshComments();
    if (parentCount.value > 0) syncAll().ignore();
  }

  bool _syncing = false;

  /// 부모님과 연결되어 있으면 아직 안 올라간 오답을 모두 올려요 (사진 포함).
  Future<void> syncAll() async {
    if (_syncing || parentCount.value == 0) return;
    _syncing = true;
    try {
      for (final n in await NoteStore().load()) {
        final hasImage = _remote[n.id];
        if (hasImage == true) continue;
        final image = await smallJpeg(n.imagePath);
        await call('shareNote', {
          ..._fields(n),
          if (image != null) 'imageBase64': base64Encode(image),
        });
        _remote[n.id] = image != null;
      }
    } catch (_) {
    } finally {
      _syncing = false;
    }
  }

  /// 오답이 바뀌면 서버에 맞춰야 하는지 (선생님 공유 중이거나 부모님과 연결됨).
  bool needsSync(Note n) => n.sharedWithTeacher || parentCount.value > 0;

  Future<void> refreshComments() async {
    final s = await call('myShared');
    final notes = Map<String, dynamic>.from((s['notes'] as Map?) ?? const {});
    comments.value = {
      for (final e in notes.entries)
        e.key: _comments(Map<String, dynamic>.from(e.value as Map)['comments']),
    };
    _remote = {
      for (final e in notes.entries)
        e.key: Map<String, dynamic>.from(e.value as Map)['hasImage'] == true,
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
    final image = await smallJpeg(note.imagePath);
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
    note.sharedWithTeacher = false;
    if (parentCount.value > 0) {
      // 부모님은 계속 볼 수 있게 남기고, 선생님에게만 안 보이게 해요.
      await call('shareNote', _fields(note));
    } else {
      await call('unshareNote', {'noteId': note.id});
      _remote.remove(note.id);
    }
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
    _remote.remove(noteId);
    if (!available) return;
    call('unshareNote', {'noteId': noteId}).ignore();
  }

  Map<String, dynamic> _fields(Note n) => {
    'noteId': n.id,
    'toTeacher': n.sharedWithTeacher,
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

  /// 오늘 챙길 학생: 오래 방치한 오답이 있거나 마감 지난 숙제를 안 낸 학생.
  /// 서버에 아직 이 기능이 없으면 반마다 학생 목록을 받아 "오래 방치"만 봐요.
  Future<List<CareStudent>> teacherToday(List<ClassInfo> classes) async {
    try {
      final r = await call('teacherToday');
      return [
        for (final e in (r['students'] as List?) ?? const [])
          CareStudent.fromJson(Map<String, dynamic>.from(e as Map)),
      ];
    } catch (_) {
      final out = <CareStudent>[];
      for (final c in classes) {
        final (_, list) = await students(c.id);
        for (final s in list.where((s) => s.neglected > 0)) {
          out.add(
            CareStudent(
              classId: c.id,
              className: c.name,
              uid: s.uid,
              name: s.name,
              neglected: s.neglected,
            ),
          );
        }
      }
      out.sort((a, b) => b.neglected - a.neglected);
      return out;
    }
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

extension ParentApi on ClassService {
  /// 학생: 부모님 연결 코드 (6자리, 24시간).
  Future<String> createParentCode() async {
    final r = await call('createParentCode');
    return r['code'] as String;
  }

  Future<void> unlinkParents() async {
    await call('unlinkParents');
    parentCount.value = 0;
    await refreshComments();
  }

  /// 학부모: 자녀 연결.
  Future<String> linkChild(String code, String childName) async {
    final r = await call('linkChild', {'code': code, 'childName': childName});
    return Map<String, dynamic>.from(r['child'] as Map)['name'] as String;
  }

  Future<List<ChildSummary>> myChildren() async {
    final r = await call('myChildren');
    return [
      for (final e in (r['children'] as List?) ?? const [])
        ChildSummary.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  Future<List<SharedNote>> childNotes(String childUid) async {
    final r = await call('childNotes', {'childUid': childUid});
    return [
      for (final e in (r['notes'] as List?) ?? const [])
        SharedNote.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  Future<Uint8List?> childNoteImage(String childUid, String noteId) async {
    final r = await call('childNoteImage', {
      'childUid': childUid,
      'noteId': noteId,
    });
    final b64 = r['imageBase64'] as String?;
    return b64 == null ? null : base64Decode(b64);
  }

  Future<void> unlinkChild(String childUid) =>
      call('unlinkChild', {'childUid': childUid});
}

extension HomeworkApi on ClassService {
  Future<Homework> addHomework(
    String classId,
    String title,
    String body,
    DateTime? due,
  ) async {
    final r = await call('addHomework', {
      'classId': classId,
      'title': title,
      'body': body,
      // 마감일 하루 끝(23:59)까지
      'dueAt': due == null
          ? null
          : DateTime(
              due.year,
              due.month,
              due.day,
              23,
              59,
              59,
            ).millisecondsSinceEpoch,
    });
    return Homework.fromJson(Map<String, dynamic>.from(r['homework'] as Map));
  }

  Future<void> deleteHomework(String classId, String hwId) =>
      call('deleteHomework', {'classId': classId, 'hwId': hwId});

  Future<List<Homework>> classHomework(String classId) async {
    final r = await call('classHomework', {'classId': classId});
    return [
      for (final e in (r['homework'] as List?) ?? const [])
        Homework.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  Future<List<HomeworkStudent>> homeworkSubs(
    String classId,
    String hwId,
  ) async {
    final r = await call('homeworkSubs', {'classId': classId, 'hwId': hwId});
    return [
      for (final e in (r['students'] as List?) ?? const [])
        HomeworkStudent.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  Future<Uint8List?> homeworkImage(
    String classId,
    String hwId,
    String? studentUid,
    int index,
  ) async {
    final r = await call('homeworkImage', {
      'classId': classId,
      'hwId': hwId,
      'studentUid': ?studentUid,
      'index': index,
    });
    final b64 = r['imageBase64'] as String?;
    return b64 == null ? null : base64Decode(b64);
  }

  Future<void> checkSubmission(
    String classId,
    String hwId,
    String studentUid,
    bool checked,
  ) => call('checkSubmission', {
    'classId': classId,
    'hwId': hwId,
    'studentUid': studentUid,
    'checked': checked,
  });

  Future<List<Homework>> myHomework() async {
    final r = await call('myHomework');
    return [
      for (final e in (r['homework'] as List?) ?? const [])
        Homework.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  /// 사진(파일 경로)을 작게 줄여 숙제로 제출해요.
  Future<void> submitHomework(
    String classId,
    String hwId,
    List<String> photoPaths,
  ) async {
    final images = <String>[];
    for (final p in photoPaths) {
      final b = await smallJpeg(p);
      if (b != null) images.add(base64Encode(b));
    }
    if (images.isEmpty) throw AppLang.t.classError;
    await call('submitHomework', {
      'classId': classId,
      'hwId': hwId,
      'imagesBase64': images,
    });
  }
}

/// 학부모 화면: 연결한 자녀 한 명.
class ChildSummary {
  ChildSummary({
    required this.uid,
    required this.name,
    required this.total,
    required this.reviewed,
    required this.neglected,
    required this.thisWeek,
    this.reviewedThisWeek,
    this.days = const [],
    this.hwTotal = 0,
    this.hwSubmitted = 0,
  });
  final String uid, name;
  final int total, reviewed, neglected, thisWeek;

  /// 이번 주 복습 완료한 오답 수 (서버가 아직 안 보내면 null).
  final int? reviewedThisWeek;

  /// 최근 7일 하루하루 오답 수 (6일 전 → 오늘). 첫 화면 그래프에 써요.
  final List<int> days;

  /// 최근 30일 숙제: 낼 숙제 수 / 낸 숙제 수.
  final int hwTotal, hwSubmitted;

  factory ChildSummary.fromJson(Map<String, dynamic> j) => ChildSummary(
    uid: j['uid'] as String,
    name: j['name'] as String? ?? '',
    total: (j['total'] as num?)?.toInt() ?? 0,
    reviewed: (j['reviewed'] as num?)?.toInt() ?? 0,
    neglected: (j['neglected'] as num?)?.toInt() ?? 0,
    thisWeek: (j['thisWeek'] as num?)?.toInt() ?? 0,
    reviewedThisWeek: (j['reviewedThisWeek'] as num?)?.toInt(),
    days: [
      for (final d in (j['days'] as List?) ?? const []) (d as num).toInt(),
    ],
    hwTotal: (j['hwTotal'] as num?)?.toInt() ?? 0,
    hwSubmitted: (j['hwSubmitted'] as num?)?.toInt() ?? 0,
  );
}

/// 선생님 첫 화면 "오늘 챙길 학생" 한 명.
class CareStudent {
  CareStudent({
    required this.classId,
    required this.className,
    required this.uid,
    required this.name,
    this.neglected = 0,
    this.missing = 0,
  });
  final String classId, className, uid, name;

  /// 오래 방치한 오답 수 / 마감 지났는데 안 낸 숙제 수
  final int neglected, missing;

  factory CareStudent.fromJson(Map<String, dynamic> j) => CareStudent(
    classId: j['classId'] as String,
    className: j['className'] as String? ?? '',
    uid: j['uid'] as String,
    name: j['name'] as String? ?? '',
    neglected: (j['neglected'] as num?)?.toInt() ?? 0,
    missing: (j['missing'] as num?)?.toInt() ?? 0,
  );
}

/// 숙제 하나. 선생님 목록에는 [submitted]/[students], 학생 목록에는 [submittedAt] 등이 채워져요.
class Homework {
  Homework({
    required this.id,
    required this.title,
    required this.body,
    this.dueAt,
    this.createdAt,
    this.submitted = 0,
    this.students = 0,
    this.classId,
    this.className,
    this.teacherName,
    this.submittedAt,
    this.photos = 0,
    this.checked = false,
  });
  final String id, title, body;
  final DateTime? dueAt, createdAt, submittedAt;
  final int submitted, students, photos;
  final String? classId, className, teacherName;
  final bool checked;

  bool get overdue => dueAt != null && DateTime.now().isAfter(dueAt!);

  factory Homework.fromJson(Map<String, dynamic> j) => Homework(
    id: j['id'] as String,
    title: j['title'] as String? ?? '',
    body: j['body'] as String? ?? '',
    dueAt: _date(j['dueAt']),
    createdAt: _date(j['createdAt']),
    submitted: (j['submitted'] as num?)?.toInt() ?? 0,
    students: (j['students'] as num?)?.toInt() ?? 0,
    classId: j['classId'] as String?,
    className: j['className'] as String?,
    teacherName: j['teacherName'] as String?,
    submittedAt: _date(j['submittedAt']),
    photos: (j['photos'] as num?)?.toInt() ?? 0,
    checked: j['checked'] as bool? ?? false,
  );
}

/// 선생님 화면: 숙제 하나에 대한 학생 한 명의 제출.
class HomeworkStudent {
  HomeworkStudent({
    required this.uid,
    required this.name,
    this.submittedAt,
    this.photos = 0,
    this.late = false,
    this.checked = false,
  });
  final String uid, name;
  final DateTime? submittedAt;
  final int photos;
  final bool late;
  bool checked;

  factory HomeworkStudent.fromJson(Map<String, dynamic> j) => HomeworkStudent(
    uid: j['uid'] as String,
    name: j['name'] as String? ?? '',
    submittedAt: _date(j['submittedAt']),
    photos: (j['photos'] as num?)?.toInt() ?? 0,
    late: j['late'] as bool? ?? false,
    checked: j['checked'] as bool? ?? false,
  );
}

/// 선생님에게 보낼 사진: 긴 변 1000px, 화질 75 (보통 100~200KB).
Future<Uint8List?> smallJpeg(String path) async {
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
