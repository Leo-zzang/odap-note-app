import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// 오답노트에 저장된 문제 하나.
class Note {
  Note({
    required this.id,
    required this.imagePath,
    required this.ocrText,
    required this.createdAt,
    this.subject,
    this.unit,
    this.problemText,
    this.answer,
    this.explanation,
    this.confident,
  });

  final String id;

  /// 사각형 범위로 잘라낸 문제 사진 경로.
  final String imagePath;

  /// 기기 안에서 인식한 문제 글자.
  final String ocrText;
  final DateTime createdAt;

  // AI가 채워주는 값 (해설을 받기 전에는 비어 있어요)
  String? subject;
  String? unit;
  String? problemText;
  String? answer;
  String? explanation;
  bool? confident;

  bool get hasExplanation => explanation != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'ocrText': ocrText,
        'createdAt': createdAt.toIso8601String(),
        'subject': subject,
        'unit': unit,
        'problemText': problemText,
        'answer': answer,
        'explanation': explanation,
        'confident': confident,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        imagePath: json['imagePath'] as String,
        ocrText: json['ocrText'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
        subject: json['subject'] as String?,
        unit: json['unit'] as String?,
        problemText: json['problemText'] as String?,
        answer: json['answer'] as String?,
        explanation: json['explanation'] as String?,
        confident: json['confident'] as bool?,
      );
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
    return list
        .map((e) => Note.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _write(List<Note> notes) async {
    await (await _indexFile())
        .writeAsString(jsonEncode(notes.map((n) => n.toJson()).toList()));
  }

  /// 잘라낸 사진 바이트와 인식 글자를 저장하고 새 Note를 돌려줘요.
  Future<Note> add({required List<int> jpegBytes, required String ocrText}) async {
    final dir = await _dir();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final image = File('${dir.path}/$id.jpg');
    await image.writeAsBytes(jpegBytes, flush: true);

    final note = Note(
      id: id,
      imagePath: image.path,
      ocrText: ocrText,
      createdAt: DateTime.now(),
    );
    await _write((await load())..insert(0, note));
    return note;
  }

  /// AI 결과 등으로 바뀐 Note를 다시 저장해요.
  Future<void> update(Note note) async {
    final notes = await load();
    final i = notes.indexWhere((n) => n.id == note.id);
    if (i >= 0) notes[i] = note;
    await _write(notes);
  }
}
