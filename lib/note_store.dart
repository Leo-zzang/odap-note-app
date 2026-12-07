import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'class_service.dart';
import 'lang.dart';
import 'usage_stats.dart';

/// 저장된 문제가 바뀔 때마다 숫자가 올라가요. 화면들이 듣고 새로 불러와요.
final notesChanged = ValueNotifier<int>(0);

/// 오답노트에 저장된 문제 하나.
class Note {
  Note({
    required this.id,
    required this.imagePath,
    required this.ocrText,
    required this.createdAt,
    this.contextPath,
  });

  final String id;

  /// 사각형 범위로 잘라낸 문제 사진 경로.
  final String imagePath;

  /// 찍은 사진 전체 (사각형이 문제 일부만 잡았을 때 AI가 나머지를 찾아요).
  final String? contextPath;

  /// 기기 안에서 인식한 문제 글자.
  final String ocrText;
  final DateTime createdAt;

  // AI가 채워주는 값 (정리 전에는 비어 있어요)
  String? levelKind; // student | exam
  String? level; // 예: 고1, 정보처리기사
  String? subject;
  String? unit;
  String? difficulty; // easy | normal | hard (해설 모델 고를 때 써요)
  String? stem; // 깔끔하게 옮겨 적은 문제 본문 ($수식$ 포함)
  List<String> choices = [];
  bool hasFigure = false;
  String? answer;
  String? explanation;
  bool? confident;

  // 무료 버전: 학생이 직접 찍어 붙인 정답·해설 사진
  String? answerImagePath;
  String? explainImagePath;

  /// 유사문제 (기본 3문제 + 또 틀리면 쉬운 문제 2개, 최대 5문제).
  List<SimilarProblem> similar = [];

  /// 선생님에게 공유했는지 (선생님 반에 들어간 학생만 켤 수 있어요).
  bool sharedWithTeacher = false;

  /// 학생이 직접 "복습 완료"로 표시한 때.
  DateTime? reviewedAt;

  bool get isOrganized => subject != null;

  /// 복습 완료: 직접 표시했거나, 유사문제를 끝까지 풀어 마지막 단계를 모두 맞혔을 때.
  bool get reviewed {
    if (reviewedAt != null) return true;
    if (similar.isEmpty || similar.any((p) => p.correct == null)) return false;
    final easy = similar.where((p) => p.kind == 'easier').toList();
    final last = easy.isNotEmpty ? easy : similar;
    return last.every((p) => p.correct == true);
  }

  /// 정답·해설 결과만 채워요.
  void applyExplain(Map<String, dynamic> d) {
    answer = d['answer'] as String?;
    explanation = d['explanation'] as String?;
    confident = d['confident'] as bool?;
  }

  /// AI가 학년을 못 정했을 때 "알 수 없음" 같은 말 대신 "기타"로 모아요.
  static String? _cleanLevel(String? v) {
    final t = v?.trim() ?? '';
    final other = AppLang.t.levelOther;
    if (t.isEmpty) return other;
    const unknown = [
      '알 수 없음',
      '알수없음',
      '미상',
      '불명',
      '모름',
      'unknown',
      '판단 불가',
      '不明',
      'không rõ',
      'không xác định',
      'tidak diketahui',
    ];
    return unknown.any((u) => t.toLowerCase().contains(u)) ? other : t;
  }

  /// 폴더 이름: "고1 › 수학" / 정리 전이면 null
  String? get folder => isOrganized ? '${level ?? ''} › $subject' : null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'imagePath': imagePath,
    'contextPath': contextPath,
    'ocrText': ocrText,
    'createdAt': createdAt.toIso8601String(),
    'levelKind': levelKind,
    'level': level,
    'subject': subject,
    'unit': unit,
    'difficulty': difficulty,
    'stem': stem,
    'choices': choices,
    'hasFigure': hasFigure,
    'answer': answer,
    'explanation': explanation,
    'confident': confident,
    'answerImagePath': answerImagePath,
    'explainImagePath': explainImagePath,
    'similar': similar.map((p) => p.toJson()).toList(),
    'sharedWithTeacher': sharedWithTeacher,
    'reviewedAt': reviewedAt?.toIso8601String(),
  };

  factory Note.fromJson(Map<String, dynamic> json) =>
      Note(
          id: json['id'] as String,
          imagePath: json['imagePath'] as String,
          contextPath: json['contextPath'] as String?,
          ocrText: json['ocrText'] as String? ?? '',
          createdAt: DateTime.parse(json['createdAt'] as String),
        )
        ..apply(json)
        ..answerImagePath = json['answerImagePath'] as String?
        ..explainImagePath = json['explainImagePath'] as String?
        ..sharedWithTeacher = json['sharedWithTeacher'] as bool? ?? false
        ..reviewedAt = DateTime.tryParse(json['reviewedAt'] as String? ?? '')
        ..similar = [
          for (final p in (json['similar'] as List?) ?? const [])
            SimilarProblem.fromJson(Map<String, dynamic>.from(p as Map)),
        ];

  /// 저장된 값이나 AI 결과(같은 이름의 키)를 채워 넣어요.
  void apply(Map<String, dynamic> d) {
    levelKind = d['levelKind'] as String?;
    level = _cleanLevel(d['level'] as String?);
    subject = d['subject'] as String?;
    unit = d['unit'] as String?;
    difficulty = d['difficulty'] as String?;
    stem = d['stem'] as String?;
    choices = ((d['choices'] as List?) ?? const []).cast<String>();
    hasFigure = d['hasFigure'] as bool? ?? false;
    answer = d['answer'] as String?;
    explanation = d['explanation'] as String?;
    confident = d['confident'] as bool?;
  }
}

/// 기기 안에 JSON 파일로 저장하는 간단한 저장소.
/// 나중에 Firestore로 옮길 때 이 클래스만 바꾸면 돼요.
class NoteStore {
  Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/notes');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _indexFile() async => File('${(await _dir()).path}/notes.json');

  Future<List<Note>> load() async {
    final file = await _indexFile();
    if (!await file.exists()) return [];
    final list = jsonDecode(await file.readAsString()) as List<dynamic>;
    return list.map((e) => Note.fromJson(e as Map<String, dynamic>)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _write(List<Note> notes) async {
    await (await _indexFile()).writeAsString(
      jsonEncode(notes.map((n) => n.toJson()).toList()),
    );
    notesChanged.value++;
  }

  /// 잘라낸 사진 바이트와 인식 글자를 저장하고 새 Note를 돌려줘요.
  Future<Note> add({
    required List<int> jpegBytes,
    required String ocrText,
    List<int>? contextBytes,
  }) async {
    final dir = await _dir();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final image = File('${dir.path}/$id.jpg');
    await image.writeAsBytes(jpegBytes, flush: true);
    File? full;
    if (contextBytes != null) {
      full = File('${dir.path}/${id}_full.jpg');
      await full.writeAsBytes(contextBytes, flush: true);
    }

    final note = Note(
      id: id,
      imagePath: image.path,
      contextPath: full?.path,
      ocrText: ocrText,
      createdAt: DateTime.now(),
    );
    await _write((await load())..insert(0, note));
    UsageStats.instance.bump('added');
    // 부모님과 연결된 학생이면 새 오답도 사진과 함께 올려요.
    if (ClassService.instance.parentCount.value > 0) {
      ClassService.instance.syncAll().ignore();
    }
    return note;
  }

  /// 내가 가진 폴더 목록 (학년, 과목) — 이름순.
  Future<File> _foldersFile() async =>
      File('${(await _dir()).path}/folders.json');

  /// 학생이 직접 만든 폴더 (아직 문제가 없어도 보여요).
  Future<List<(String, String)>> customFolders() async {
    try {
      final f = await _foldersFile();
      if (!await f.exists()) return [];
      final list = jsonDecode(await f.readAsString()) as List<dynamic>;
      return [
        for (final e in list.cast<Map<String, dynamic>>())
          (e['level'] as String, e['subject'] as String),
      ];
    } catch (_) {
      return [];
    }
  }

  /// 새 폴더를 만들어 둬요.
  Future<void> addFolder(String level, String subject) async {
    final list = await customFolders();
    if (list.contains((level, subject))) return;
    list.add((level, subject));
    await (await _foldersFile()).writeAsString(
      jsonEncode([
        for (final (l, s) in list) {'level': l, 'subject': s},
      ]),
    );
    notesChanged.value++;
  }

  /// 직접 만든 빈 폴더를 지워요.
  Future<void> removeFolder(String level, String subject) async {
    final list = await customFolders()
      ..remove((level, subject));
    await (await _foldersFile()).writeAsString(
      jsonEncode([
        for (final (l, s) in list) {'level': l, 'subject': s},
      ]),
    );
    notesChanged.value++;
  }

  Future<List<(String level, String subject)>> folders() async {
    final set = <String, (String, String)>{};
    for (final (l, s) in await customFolders()) {
      set['$l › $s'] = (l, s);
    }
    for (final n in await load()) {
      if (n.isOrganized) set[n.folder!] = (n.level ?? '', n.subject!);
    }
    final keys = set.keys.toList()..sort();
    return [for (final k in keys) set[k]!];
  }

  /// AI 결과 등으로 바뀐 Note를 다시 저장해요.
  Future<void> update(Note note) async {
    final notes = await load();
    final i = notes.indexWhere((n) => n.id == note.id);
    // 이번 저장으로 "복습 완료"가 됐으면 사용 통계에 1을 더해요 (숫자만).
    if (i >= 0 && !notes[i].reviewed && note.reviewed) {
      UsageStats.instance.bump('reviewed');
    }
    if (i >= 0) notes[i] = note;
    await _write(notes);
    // 선생님에게 공유한 문제면 바뀐 내용(해설·복습 상태)을 선생님 쪽에도 맞춰요.
    // 부모님과 연결된 학생은 모든 오답을 맞춰요.
    if (ClassService.instance.needsSync(note)) {
      ClassService.instance.syncLater(note);
    }
  }

  /// 정답 또는 해설 사진을 저장해요. [kind]는 'answer' 또는 'explain'.
  Future<void> attachImage(Note note, String kind, List<int> jpegBytes) async {
    final dir = await _dir();
    final file = File(
      '${dir.path}/${note.id}_${kind}_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes(jpegBytes, flush: true);
    final old = kind == 'answer' ? note.answerImagePath : note.explainImagePath;
    if (kind == 'answer') {
      note.answerImagePath = file.path;
    } else {
      note.explainImagePath = file.path;
    }
    await update(note);
    if (old != null) {
      try {
        await File(old).delete();
      } catch (_) {}
    }
  }

  /// 문제를 지우고 사진 파일도 함께 지워요.
  Future<void> delete(Note note) async {
    final notes = await load()
      ..removeWhere((n) => n.id == note.id);
    await _write(notes);
    if (ClassService.instance.needsSync(note)) {
      ClassService.instance.unshareQuietly(note.id);
    }
    for (final path in [
      note.imagePath,
      note.contextPath,
      note.answerImagePath,
      note.explainImagePath,
    ]) {
      if (path == null) continue;
      try {
        await File(path).delete();
      } catch (_) {}
    }
  }
}

/// AI가 만든 유사문제 하나와 학생이 푼 결과.
class SimilarProblem {
  SimilarProblem({
    required this.kind,
    required this.stem,
    required this.choices,
    required this.answerIndex,
    required this.answer,
    required this.explanation,
    this.picked,
    this.correct,
  });

  /// twin(숫자만 바꾼 쌍둥이) | variant(조건 바꾼 문제) | harder(한 단계 어려운) | easier(쉬운 문제)
  final String kind;
  final String stem;
  final List<String> choices;

  /// 객관식이면 정답 보기 번호(0부터), 주관식이면 -1.
  final int answerIndex;
  final String answer;
  final String explanation;

  /// 학생이 고른 보기 (객관식).
  int? picked;

  /// 맞았는지 (null이면 아직 안 풂).
  bool? correct;

  bool get multipleChoice => answerIndex >= 0 && choices.length >= 2;

  factory SimilarProblem.fromJson(Map<String, dynamic> j) => SimilarProblem(
    kind: j['kind'] as String? ?? 'twin',
    stem: j['stem'] as String? ?? '',
    choices: ((j['choices'] as List?) ?? const []).cast<String>(),
    answerIndex: (j['answerIndex'] as num?)?.toInt() ?? -1,
    answer: j['answer'] as String? ?? '',
    explanation: j['explanation'] as String? ?? '',
    picked: (j['picked'] as num?)?.toInt(),
    correct: j['correct'] as bool?,
  );

  Map<String, dynamic> toJson() => {
    'kind': kind,
    'stem': stem,
    'choices': choices,
    'answerIndex': answerIndex,
    'answer': answer,
    'explanation': explanation,
    'picked': picked,
    'correct': correct,
  };
}
