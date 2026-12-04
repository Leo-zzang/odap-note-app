import 'package:flutter_math_fork/flutter_math.dart';
import 'package:material_ui/material_ui.dart';

/// "$x^2$ 처럼 수식이 섞인 글"을 보기 좋게 그려요.
/// $$...$$ 는 가운데 정렬된 큰 수식, $...$ 는 글 속 수식이에요.
class MathText extends StatelessWidget {
  const MathText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  static final _display = RegExp(r'\$\$(.+?)\$\$', dotAll: true);
  static final _inline = RegExp(r'\$(.+?)\$', dotAll: true);

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final blocks = <Widget>[];
    var last = 0;
    for (final m in _display.allMatches(text)) {
      if (m.start > last) {
        blocks.add(_inlineBlock(text.substring(last, m.start), base));
      }
      blocks.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _math(m.group(1)!, base, MathStyle.display),
            ),
          ),
        ),
      );
      last = m.end;
    }
    if (last < text.length) {
      blocks.add(_inlineBlock(text.substring(last), base));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks,
    );
  }

  Widget _inlineBlock(String s, TextStyle base) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _inline.allMatches(s)) {
      if (m.start > last) spans.add(TextSpan(text: s.substring(last, m.start)));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: _math(m.group(1)!, base, MathStyle.text),
        ),
      );
      last = m.end;
    }
    if (last < s.length) spans.add(TextSpan(text: s.substring(last)));
    return Text.rich(
      TextSpan(style: base.copyWith(height: 1.7), children: spans),
    );
  }

  Widget _math(String tex, TextStyle base, MathStyle mathStyle) => Math.tex(
    tex,
    mathStyle: mathStyle,
    textStyle: base,
    // 수식을 못 읽으면 원래 글자를 그대로 보여줘요.
    onErrorFallback: (_) => Text(tex, style: base),
  );
}
