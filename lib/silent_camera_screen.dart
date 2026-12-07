import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'lang.dart';
import 'plan.dart';
import 'plan_sheet.dart';

/// 무음 카메라: 셔터(takePicture)를 쓰지 않고 미리보기 화면의 한 장면을 저장해서
/// 촬영음이 나지 않아요. 찍은 사진 파일 경로를 돌려줘요(취소하면 null).
/// 앨범(갤러리)에 있는 사진이나 화면 캡처도 골라서 등록할 수 있어요.
///
/// [pageMode]를 주면 셔터 위에 "한 문제 | 한 쪽 채점" 고르기가 보여요.
/// 닫힌 뒤 [pageMode].value로 어느 쪽을 골랐는지 알 수 있어요.
class SilentCameraScreen extends StatefulWidget {
  const SilentCameraScreen({super.key, this.pageMode});

  final ValueNotifier<bool>? pageMode;

  @override
  State<SilentCameraScreen> createState() => _SilentCameraScreenState();
}

class _SilentCameraScreenState extends State<SilentCameraScreen> {
  CameraController? _controller;
  CameraDescription? _camera;
  String? _error;
  bool _capturing = false;
  bool _torch = false;
  CameraImage? _latest;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final cams = await availableCameras();
      _camera = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cams.first,
      );
      final c = CameraController(
        _camera!,
        ResolutionPreset.veryHigh, // 1080p: 문제 글자를 읽기에 충분해요
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await c.initialize();
      await c.startImageStream((frame) => _latest = frame);
      if (!mounted) return;
      setState(() => _controller = c);
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.cameraOpenFailed('$e'));
    }
  }

  @override
  void dispose() {
    final c = _controller;
    if (c != null) {
      if (c.value.isStreamingImages) c.stopImageStream();
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _capture() async {
    final frame = _latest;
    if (frame == null || _capturing) return;
    setState(() => _capturing = true);
    try {
      final data = _FrameData.from(frame, _camera!.sensorOrientation);
      final jpeg = await compute(_frameToJpeg, data);
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/shot_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await file.writeAsBytes(jpeg, flush: true);
      if (mounted) Navigator.pop(context, file.path);
    } catch (e) {
      if (!mounted) return;
      setState(() => _capturing = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.captureFailed('$e'))));
    }
  }

  /// 앨범에서 문제 사진(또는 온라인 숙제 화면 캡처)을 골라요.
  Future<void> _pickFromGallery() async {
    if (_capturing) return;
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 3000,
        maxHeight: 3000,
      );
      if (picked != null && mounted) Navigator.pop(context, picked.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.cameraOpenFailed('$e'))),
      );
    }
  }

  /// 한 쪽 채점은 프리미엄 기능이에요. 무료면 안내 후 요금제 창을 열어요.
  Future<void> _setPageMode(bool v) async {
    final mode = widget.pageMode!;
    if (v && !Plan.instance.premium.value) {
      await showGradePremiumDialog(context);
      if (!Plan.instance.premium.value) return;
    }
    setState(() => mode.value = v);
  }

  Widget _modeSwitch(BuildContext context) {
    final page = widget.pageMode!.value;
    Widget item(String label, bool value) => GestureDetector(
      onTap: () => _setPageMode(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: page == value ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: page == value ? Colors.black : Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(21),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          item(context.l10n.modeOneProblem, false),
          item(context.l10n.modePageGrade, true),
        ],
      ),
    );
  }

  Future<void> _toggleTorch() async {
    final c = _controller;
    if (c == null) return;
    _torch = !_torch;
    await c.setFlashMode(_torch ? FlashMode.torch : FlashMode.off);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final page = widget.pageMode?.value ?? false;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            if (_error != null)
              Center(
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.white),
                ),
              )
            else if (c == null)
              const Center(child: CircularProgressIndicator())
            else
              Center(child: CameraPreview(c)),
            // 문제를 맞출 안내 테두리
            if (c != null)
              IgnorePointer(
                child: Center(
                  child: FractionallySizedBox(
                    widthFactor: page ? 0.94 : 0.9,
                    heightFactor: page ? 0.78 : 0.55,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white70, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: context.l10n.closeCamera,
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: _toggleTorch,
                tooltip: context.l10n.flash,
                icon: Icon(
                  _torch ? Icons.flash_on : Icons.flash_off,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
            Positioned(
              top: 20,
              left: 56,
              right: 56,
              child: Text(
                page ? context.l10n.cameraHintPage : context.l10n.cameraHint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            // 셔터 위: 한 문제 / 한 쪽 채점
            if (widget.pageMode != null)
              Positioned(
                bottom: 126,
                left: 0,
                right: 0,
                child: Center(child: _modeSwitch(context)),
              ),
            // 왼쪽 아래: 앨범에서 고르기
            Positioned(
              bottom: 44,
              left: 28,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: _pickFromGallery,
                    tooltip: context.l10n.pickFromGallery,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white24,
                      fixedSize: const Size(52, 52),
                    ),
                    icon: const Icon(
                      Icons.photo_library_outlined,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _capturing ? Colors.white38 : Colors.white,
                      border: Border.all(color: Colors.white54, width: 6),
                    ),
                    child: _capturing
                        ? const Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(strokeWidth: 3),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 다른 isolate로 넘기기 위해 카메라 프레임을 복사해 둔 것.
class _FrameData {
  _FrameData(
    this.width,
    this.height,
    this.planes,
    this.rowStrides,
    this.pixelStrides,
    this.rotation,
  );

  final int width, height, rotation;
  final List<Uint8List> planes;
  final List<int> rowStrides;
  final List<int> pixelStrides;

  factory _FrameData.from(CameraImage f, int rotation) => _FrameData(
    f.width,
    f.height,
    [for (final p in f.planes) Uint8List.fromList(p.bytes)],
    [for (final p in f.planes) p.bytesPerRow],
    [for (final p in f.planes) p.bytesPerPixel ?? 1],
    rotation,
  );
}

/// YUV420 프레임 → 세운 JPEG.
Uint8List _frameToJpeg(_FrameData f) {
  final out = img.Image(width: f.width, height: f.height);
  final y = f.planes[0], u = f.planes[1], v = f.planes[2];
  final yStride = f.rowStrides[0];
  final uvStride = f.rowStrides[1];
  final uvPixel = f.pixelStrides[1];
  for (var row = 0; row < f.height; row++) {
    final uvRow = (row >> 1) * uvStride;
    for (var col = 0; col < f.width; col++) {
      final yy = y[row * yStride + col];
      final uvIndex = uvRow + (col >> 1) * uvPixel;
      final uu = u[uvIndex] - 128;
      final vv = v[uvIndex] - 128;
      final r = (yy + 1.402 * vv).round().clamp(0, 255);
      final g = (yy - 0.344136 * uu - 0.714136 * vv).round().clamp(0, 255);
      final b = (yy + 1.772 * uu).round().clamp(0, 255);
      out.setPixelRgb(col, row, r, g, b);
    }
  }
  final upright = f.rotation == 0
      ? out
      : img.copyRotate(out, angle: f.rotation);
  return img.encodeJpg(upright, quality: 92);
}
