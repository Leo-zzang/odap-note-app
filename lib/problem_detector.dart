import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

import 'lang.dart';

/// 촬영한 사진을 바로 세우고(회전 정보 반영), 문제 영역을 찾아요.
class PreparedPhoto {
  PreparedPhoto({
    required this.file,
    required this.image,
    required this.problemRect,
  });

  /// 방향을 바로잡아 다시 저장한 사진 파일.
  final File file;
  final img.Image image;

  /// 인식된 문제 영역 (사진 픽셀 좌표).
  final Rect problemRect;

  Size get size => Size(image.width.toDouble(), image.height.toDouble());
}

class ProblemDetector {
  // 앱 언어에 맞는 글자 인식 모델을 써요. 한글·일본어 모델은 라틴 문자(영어 등)도 함께 읽어요.
  final _recognizer = TextRecognizer(script: scriptFor(AppLang.code));

  static TextRecognitionScript scriptFor(String lang) => switch (lang) {
    'ko' => TextRecognitionScript.korean,
    'ja' => TextRecognitionScript.japanese,
    _ => TextRecognitionScript.latin, // en, vi, id
  };

  Future<PreparedPhoto> prepare(String path) async {
    // 1) EXIF 회전 정보를 픽셀에 반영해서 화면, 인식, 자르기 좌표를 하나로 맞춰요.
    final decoded = img.decodeImage(await File(path).readAsBytes());
    if (decoded == null) {
      throw FormatException(AppLang.t.cannotOpenPhoto);
    }
    var upright = img.bakeOrientation(decoded);
    // 너무 큰 사진은 인식 속도를 위해 긴 변 2000px로 줄여요.
    final longSide = math.max(upright.width, upright.height);
    if (longSide > 2000) {
      upright = upright.width >= upright.height
          ? img.copyResize(upright, width: 2000)
          : img.copyResize(upright, height: 2000);
    }
    final file = File(
      '${File(path).parent.path}/upright_'
      '${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes(img.encodeJpg(upright, quality: 90), flush: true);

    // 2) 기기 안에서 글자 영역 인식.
    final result = await _recognizer.processImage(
      InputImage.fromFilePath(file.path),
    );
    final size = Size(upright.width.toDouble(), upright.height.toDouble());
    final rect = _pickProblem(result.blocks.map((b) => b.boundingBox), size);

    return PreparedPhoto(file: file, image: upright, problemRect: rect);
  }

  /// 사각형 안쪽의 글자를 다시 인식해서 문제 글자로 저장해요.
  Future<String> readText(File croppedFile) async {
    final result = await _recognizer.processImage(
      InputImage.fromFilePath(croppedFile.path),
    );
    return result.text.trim();
  }

  /// 화면 가운데에 가장 가까운 글자 덩어리에서 시작해,
  /// 가까이 붙어 있는 덩어리를 차례로 합쳐 문제 하나의 범위를 만들어요.
  static Rect _pickProblem(Iterable<Rect> blocks, Size size) {
    final list = blocks.toList();
    if (list.isEmpty) {
      // 글자를 못 찾으면 가운데 80% 영역을 기본값으로 보여줘요.
      return Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * 0.8,
        height: size.height * 0.5,
      );
    }

    final center = size.center(Offset.zero);
    list.sort(
      (a, b) =>
          (a.center - center).distance.compareTo((b.center - center).distance),
    );

    var rect = list.first;
    final rest = list.skip(1).toList();
    // 문제 본문과 보기 사이는 줄 간격보다 넓을 때가 많아서, 위아래로는 넉넉히(7%),
    // 옆으로는 좁게(4%) 이어 붙여요. 옆 단(2단 시험지)의 문제는 섞이지 않게요.
    final gap = math.min(size.width, size.height) * 0.03;
    final dx = size.width * 0.04;
    final dy = size.height * 0.07;
    var grew = true;
    while (grew) {
      grew = false;
      for (final b in List.of(rest)) {
        final grown = Rect.fromLTRB(
          rect.left - dx,
          rect.top - dy,
          rect.right + dx,
          rect.bottom + dy,
        );
        if (grown.overlaps(b)) {
          rect = rect.expandToInclude(b);
          rest.remove(b);
          grew = true;
        }
      }
    }

    // 테두리에 여유를 조금 주고 사진 밖으로 나가지 않게 해요.
    final pad = gap;
    return Rect.fromLTRB(
      math.max(0, rect.left - pad),
      math.max(0, rect.top - pad),
      math.min(size.width, rect.right + pad),
      math.min(size.height, rect.bottom + pad),
    );
  }

  void close() => _recognizer.close();
}
