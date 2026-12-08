import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'folder_screen.dart';
import 'lang.dart';
import 'math_text.dart';
import 'note_store.dart';

/// 한 쪽 채점에서 "다시 찍기"를 눌렀을 때 돌려주는 값.
const gradeRetake = -1;

/// 다 푼 문제집 한 쪽 사진 → AI 채점 → 학생이 확인·수정 → 틀린 문제만 오답노트에 저장.
/// [오답하기]를 누르면 틀린 문제를 저장하고, 그 문제들만 쭉 보여주는 화면으로 넘어가요.
/// 다시 찍기면 [gradeRetake]를 돌려줘요.
class GradeScreen extends StatefulWidget {
  const GradeScreen({
    super.key,
    required this.photoPath,
    required this.onOrganize,
  });

  final String photoPath;
  final Future<void> Function(Note) onOrganize;

  @override
  State<GradeScreen> createState() => _GradeScreenState();
}

class _Problem {
  _Problem(Map<String, dynamic> j)
    : number = '${j['number'] ?? ''}',
      box = Map<String, dynamic>.from(j['box'] as Map? ?? const {}),
      stem = j['stem'] as String? ?? '',
      choices = ((j['choices'] as List?) ?? const []).cast<String>(),
      hasFigure = j['hasFigure'] as bool? ?? false,
      unit = j['unit'] as String?,
      difficulty = j['difficulty'] as String?,
      studentAnswer = j['studentAnswer'] as String? ?? '',
      correctAnswer = j['correctAnswer'] as String? ?? '',
      verdict = j['verdict'] as String? ?? 'wrong',
      marked = j['markedOnPage'] as bool? ?? false,
      explanation = j['explanation'] as String? ?? '',
      confident = j['confident'] as bool? ?? true {
    wrong = verdict != 'correct';
  }

  final String number;
  final Map<String, dynamic> box;
  final String stem;
  final List<String> choices;
  final bool hasFigure;
  final String? unit;
  final String? difficulty;
  final String studentAnswer;
  final String correctAnswer;
  final String verdict;
  final bool marked;
  final String explanation;
  final bool confident;

  /// 오답노트에 넣을지 (학생이 눌러서 바꿀 수 있어요).
  late bool wrong;

  /// 0~1 비율 사각형.
  Rect get rect {
    double v(String k) => ((box[k] as num?)?.toDouble() ?? 0) / 1000;
    final r = Rect.fromLTRB(v('x0'), v('y0'), v('x1'), v('y1'));
    return r.width <= 0 || r.height <= 0 ? const Rect.fromLTWH(0, 0, 1, 1) : r;
  }
}

/// 사진을 세우고 AI에 보낼 크기(긴 변 2000px)로 줄여요. 다른 isolate에서 돌려요.
Uint8List _preparePage(String path) {
  final decoded = img.decodeImage(File(path).readAsBytesSync());
  if (decoded == null) throw 'decode';
  var page = img.bakeOrientation(decoded);
  if (math.max(page.width, page.height) > 2000) {
    page = page.width >= page.height
        ? img.copyResize(page, width: 2000)
        : img.copyResize(page, height: 2000);
  }
  return img.encodeJpg(page, quality: 85);
}

/// 쪽 사진에서 문제 하나를 잘라요 (위아래·옆을 조금 넉넉하게).
Uint8List _cropProblem((Uint8List, double, double, double, double) a) {
  final (bytes, l, t, r, b) = a;
  final page = img.decodeJpg(bytes)!;
  const pad = 0.015;
  final x0 = ((l - pad).clamp(0.0, 1.0) * page.width).round();
  final y0 = ((t - pad).clamp(0.0, 1.0) * page.height).round();
  final x1 = ((r + pad).clamp(0.0, 1.0) * page.width).round();
  final y1 = ((b + pad).clamp(0.0, 1.0) * page.height).round();
  var crop = img.copyCrop(
    page,
    x: x0,
    y: y0,
    width: math.max(1, x1 - x0),
    height: math.max(1, y1 - y0),
  );
  if (math.max(crop.width, crop.height) > 1400) {
    crop = crop.width >= crop.height
        ? img.copyResize(crop, width: 1400)
        : img.copyResize(crop, height: 1400);
  }
  return img.encodeJpg(crop, quality: 85);
}

class _GradeScreenState extends State<GradeScreen> {
  final _store = NoteStore();
  Uint8List? _page;
  Map<String, dynamic>? _result;
  List<_Problem> _problems = [];
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _grade();
  }

  Future<void> _grade() async {
    setState(() {
      _error = null;
      _result = null;
    });
    try {
      _page ??= await compute(_preparePage, widget.photoPath);
      final res = await AiService.instance.gradePage(_page!, _store);
      if (!mounted) return;
      setState(() {
        _result = res;
        _problems = [
          for (final p in (res['problems'] as List?) ?? const [])
            _Problem(Map<String, dynamic>.from(p as Map)),
        ];
      });
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.gradeFailed('$e'));
    }
  }

  Future<void> _save() async {
    final res = _result!;
    final page = _page!;
    final picked = _problems.where((p) => p.wrong).toList();
    final t = context.l10n;
    final header = t.gradeReviewHint(_numbers(context, picked));
    final ids = <String>{};
    setState(() => _saving = true);
    try {
      for (final p in picked) {
        final r = p.rect;
        final crop = await compute(_cropProblem, (
          page,
          r.left,
          r.top,
          r.right,
          r.bottom,
        ));
        final note = await _store.add(
          jpegBytes: crop,
          ocrText: p.stem,
          contextBytes: page,
        );
        note.apply({
          'levelKind': res['levelKind'],
          'level': res['level'],
          'subject': res['subject'],
          'unit': p.unit,
          'difficulty': p.difficulty,
          'stem': p.stem,
          'choices': p.choices,
          'hasFigure': p.hasFigure,
          'answer': p.correctAnswer.isEmpty ? null : p.correctAnswer,
          // 해설이 비어 있으면 나중에 [해설]을 눌러 AI에게 받을 수 있어요.
          'explanation': p.explanation.isEmpty ? null : p.explanation,
          'confident': p.confident,
        });
        note.myAnswer = p.studentAnswer.isEmpty ? null : p.studentAnswer;
        await _store.update(note);
        ids.add(note.id);
      }
      if (!mounted) return;
      // 틀린 문제만 쭉: 문제마다 정답·해설·유사문제로 바로 오답해요.
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => FolderScreen(
            folder: null,
            onOrganize: widget.onOrganize,
            onlyIds: ids,
            title: t.gradeReviewTitle,
            header: header,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(t.gradeTitle)),
      body: _body(context),
      bottomNavigationBar: _result == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.pop(context, gradeRetake),
                      child: Text(t.retake),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _problems.any((p) => p.wrong)
                          ? FilledButton(
                              onPressed: _saving ? null : _save,
                              child: _saving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      t.gradeSave(
                                        _problems.where((p) => p.wrong).length,
                                      ),
                                    ),
                            )
                          : Text(
                              _problems.isEmpty ? '' : t.gradeAllCorrect,
                              textAlign: TextAlign.center,
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _body(BuildContext context) {
    final t = context.l10n;
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, gradeRetake),
                    child: Text(t.retake),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _grade, child: Text(t.gradeRetry)),
                ],
              ),
            ],
          ),
        ),
      );
    }
    if (_result == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(t.grading),
          ],
        ),
      );
    }
    if (_problems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(t.gradeNoProblems, textAlign: TextAlign.center),
        ),
      );
    }
    final wrong = _problems.where((p) => p.wrong).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          wrong.isEmpty
              ? t.gradeAllCorrectSummary(_problems.length)
              : t.gradeSummary(
                  _problems.length,
                  _numbers(context, wrong),
                  wrong.length,
                ),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          t.gradeCheckHint,
          style: TextStyle(color: Theme.of(context).hintColor),
        ),
        const SizedBox(height: 12),
        // 쪽 사진 위에 문제마다 빨강(틀림)·초록(맞음) 테두리
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Image.memory(
                _page!,
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
              Positioned.fill(
                child: CustomPaint(painter: _BoxPainter(_problems)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final p in _problems) _tile(context, p),
      ],
    );
  }

  /// "3번, 5번, 9번"
  String _numbers(BuildContext context, List<_Problem> list) =>
      list.map((p) => context.l10n.gradeProblemNo(p.number)).join(', ');

  Widget _tile(BuildContext context, _Problem p) {
    final t = context.l10n;
    final color = p.wrong ? Colors.red.shade600 : Colors.green.shade600;
    final label = !p.wrong
        ? t.gradeCorrect
        : p.verdict == 'blank'
        ? t.gradeBlank
        : t.gradeWrong;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _saving ? null : () => setState(() => p.wrong = !p.wrong),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: color,
                child: Icon(
                  p.wrong ? Icons.close : Icons.circle_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          t.gradeProblemNo(p.number),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          label,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (p.marked) _chip(t.gradeMarked),
                        if (!p.confident && !p.marked) _chip(t.gradeUnsure),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.gradeMyAnswer(
                        p.studentAnswer.isEmpty ? '-' : p.studentAnswer,
                      ),
                    ),
                    if (p.correctAnswer.isNotEmpty)
                      MathText(t.gradeRightAnswer(p.correctAnswer)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: Colors.amber.shade100,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(text, style: const TextStyle(fontSize: 12)),
  );
}

class _BoxPainter extends CustomPainter {
  _BoxPainter(this.problems);
  final List<_Problem> problems;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in problems) {
      final r = p.rect;
      if (r.width >= 0.99 && r.height >= 0.99) continue; // 위치 모름
      final rect = Rect.fromLTRB(
        r.left * size.width,
        r.top * size.height,
        r.right * size.width,
        r.bottom * size.height,
      );
      final color = p.wrong ? Colors.red : Colors.green;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = color,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: ' ${p.number} ',
          style: TextStyle(
            color: Colors.white,
            backgroundColor: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, rect.topLeft);
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) => true;
}
