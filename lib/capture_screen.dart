import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:image/image.dart' as img;

import 'note_store.dart';
import 'problem_detector.dart';

/// 촬영 직후 화면: 문제 위치에 사각형을 띄우고 "저장할까요?"를 물어봐요.
class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key, required this.photoPath});

  final String photoPath;

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

/// 화면에서 돌아갈 때 알려주는 결과.
sealed class CaptureResult {}

class Saved extends CaptureResult {
  Saved(this.note, {required this.withAi});
  final Note note;

  /// "저장 + AI 해설"을 눌렀으면 true: 바로 해설 화면으로 이어져요.
  final bool withAi;
}

class Retake extends CaptureResult {}

class _CaptureScreenState extends State<CaptureScreen> {
  final _detector = ProblemDetector();
  final _store = NoteStore();

  PreparedPhoto? _photo;
  Rect? _rect; // 사진 픽셀 좌표의 사각형
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _detect();
  }

  @override
  void dispose() {
    _detector.close();
    super.dispose();
  }

  Future<void> _detect() async {
    try {
      final photo = await _detector.prepare(widget.photoPath);
      if (!mounted) return;
      setState(() {
        _photo = photo;
        _rect = photo.problemRect;
      });
      // 사각형이 보인 뒤 바로 저장 여부를 물어봐요.
      WidgetsBinding.instance.addPostFrameCallback((_) => _askSave());
    } catch (e) {
      if (mounted) setState(() => _error = '문제를 찾지 못했어요: $e');
    }
  }

  Future<void> _askSave() async {
    final choice = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('오답노트에 저장할까요?'),
        content: const Text('사각형 안의 문제를 잘라서 저장해요.\n'
            'AI 해설을 함께 받으면 과목·단원도 자동으로 정리돼요.\n'
            '범위가 맞지 않으면 "범위 조정"을 눌러 모서리를 움직여 주세요.'),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'retake'),
            child: const Text('다시 찍기'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'adjust'),
            child: const Text('범위 조정'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, 'save'),
            child: const Text('저장만'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'save_ai'),
            child: const Text('저장 + AI 해설'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'save':
        await _save(withAi: false);
      case 'save_ai':
        await _save(withAi: true);
      case 'retake':
        Navigator.pop<CaptureResult>(context, Retake());
      default:
        break; // 범위 조정: 화면에 남아서 모서리를 움직이게 해요.
    }
  }

  Future<void> _save({required bool withAi}) async {
    final photo = _photo!;
    final r = _rect!;
    setState(() => _saving = true);
    try {
      final cropped = img.copyCrop(
        photo.image,
        x: r.left.round(),
        y: r.top.round(),
        width: r.width.round(),
        height: r.height.round(),
      );
      final bytes = img.encodeJpg(cropped, quality: 90);

      // 잘라낸 부분만 다시 인식해서 문제 글자로 저장해요.
      final tmp = File('${photo.file.parent.path}/crop_'
          '${DateTime.now().millisecondsSinceEpoch}.jpg');
      await tmp.writeAsBytes(bytes, flush: true);
      final text = await _detector.readText(tmp);

      final note = await _store.add(jpegBytes: bytes, ocrText: text);
      if (mounted) {
        Navigator.pop<CaptureResult>(context, Saved(note, withAi: withAi));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('저장하지 못했어요: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('문제 인식'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
      bottomNavigationBar: _photo == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white),
                        onPressed: _saving
                            ? null
                            : () => Navigator.pop<CaptureResult>(
                                context, Retake()),
                        child: const Text('다시 찍기'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving ? null : _askSave,
                        child: const Text('저장'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return Center(
        child: Text(_error!, style: const TextStyle(color: Colors.white)),
      );
    }
    final photo = _photo;
    if (photo == null || _saving) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              _saving ? '저장하는 중…' : '문제를 찾는 중…',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(builder: (context, box) {
      // 사진을 화면에 맞추고, 사진 좌표 ↔ 화면 좌표 변환 비율을 구해요.
      final scale = math.min(
        box.maxWidth / photo.size.width,
        box.maxHeight / photo.size.height,
      );
      final shown = photo.size * scale;
      final offset = Offset(
        (box.maxWidth - shown.width) / 2,
        (box.maxHeight - shown.height) / 2,
      );
      final screenRect = Rect.fromLTRB(
        offset.dx + _rect!.left * scale,
        offset.dy + _rect!.top * scale,
        offset.dx + _rect!.right * scale,
        offset.dy + _rect!.bottom * scale,
      );

      return Stack(
        children: [
          Positioned(
            left: offset.dx,
            top: offset.dy,
            width: shown.width,
            height: shown.height,
            child: Image.file(photo.file, fit: BoxFit.fill),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _RectPainter(screenRect)),
            ),
          ),
          for (final corner in _Corner.values)
            _handle(corner, screenRect, scale, photo.size),
        ],
      );
    });
  }

  /// 모서리 손잡이: 끌면 사각형 범위가 바뀌어요.
  Widget _handle(_Corner corner, Rect screenRect, double scale, Size limit) {
    const size = 36.0;
    final pos = corner.of(screenRect);
    return Positioned(
      left: pos.dx - size / 2,
      top: pos.dy - size / 2,
      width: size,
      height: size,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (d) {
          final dx = d.delta.dx / scale, dy = d.delta.dy / scale;
          const minSide = 40.0;
          var r = _rect!;
          var left = r.left, top = r.top, right = r.right, bottom = r.bottom;
          if (corner.isLeft) {
            left = (left + dx).clamp(0, right - minSide);
          } else {
            right = (right + dx).clamp(left + minSide, limit.width);
          }
          if (corner.isTop) {
            top = (top + dy).clamp(0, bottom - minSide);
          } else {
            bottom = (bottom + dy).clamp(top + minSide, limit.height);
          }
          setState(() => _rect = Rect.fromLTRB(left, top, right, bottom));
        },
        child: Center(
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.lightGreenAccent, width: 3),
            ),
          ),
        ),
      ),
    );
  }
}

enum _Corner {
  topLeft(true, true),
  topRight(false, true),
  bottomLeft(true, false),
  bottomRight(false, false);

  const _Corner(this.isLeft, this.isTop);
  final bool isLeft;
  final bool isTop;

  Offset of(Rect r) => Offset(isLeft ? r.left : r.right, isTop ? r.top : r.bottom);
}

/// 사각형 바깥을 어둡게 하고 인식 영역에 초록 테두리를 그려요.
class _RectPainter extends CustomPainter {
  _RectPainter(this.rect);
  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) {
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(rect);
    canvas.drawPath(outside, Paint()..color = Colors.black54);
    canvas.drawRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.lightGreenAccent,
    );
  }

  @override
  bool shouldRepaint(_RectPainter old) => old.rect != rect;
}
