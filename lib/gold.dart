import 'package:material_ui/material_ui.dart';

import 'lang.dart';

/// 시안 D 공통 색과 위젯: 바다 배경 + 투명한 금테 버튼.
const gold = Color(0xFFE3BE5C);
const goldOnWhite = Color(0xFFD9B350);

const _iconShadow = [
  Shadow(color: Color(0x59000000), blurRadius: 3, offset: Offset(0, 1)),
];
const textShadow = [
  Shadow(color: Color(0x73000000), blurRadius: 4, offset: Offset(0, 1)),
];

/// 화면 전체를 덮는 바다 배경.
class OceanBackground extends StatelessWidget {
  const OceanBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/bg.jpg', fit: BoxFit.cover),
        child,
      ],
    );
  }
}

/// 거의 투명한 안쪽 + 1px 금색 테두리 + 위쪽 옅은 반사광.
BoxDecoration goldGlass(double radius) => BoxDecoration(
  color: const Color(0x0AFFFFFF),
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: gold, width: 1),
  boxShadow: const [
    BoxShadow(color: Color(0x1A08283C), blurRadius: 8, offset: Offset(0, 3)),
  ],
  gradient: const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x26FFF0BE), Color(0x00FFFFFF), Color(0x0F78540E)],
    stops: [0, 0.15, 1],
  ),
);

/// 금테 아이콘 버튼 (첫 화면·폴더 화면 아래쪽).
class GoldIconButton extends StatelessWidget {
  const GoldIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.width,
  });

  final IconData icon;
  final String label; // 화면에는 안 보이고, 읽어 주기용
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        width: width,
        height: 76,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(26),
            splashColor: gold.withValues(alpha: 0.25),
            child: Ink(
              decoration: goldGlass(26),
              child: Center(
                child: Icon(
                  icon,
                  size: 34,
                  color: Colors.white,
                  shadows: _iconShadow,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 폴더 화면의 금테 줄 (폴더 아이콘 · 이름 · 문제 수 · 화살표).
class GoldFolderRow extends StatelessWidget {
  const GoldFolderRow({
    super.key,
    required this.title,
    required this.count,
    required this.onTap,
    this.icon = Icons.folder_outlined,
  });

  final String title;
  final int count;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white, shadows: textShadow);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: gold.withValues(alpha: 0.25),
        child: Ink(
          decoration: goldGlass(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 21,
                    color: Colors.white,
                    shadows: _iconShadow,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: white.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    context.l10n.problemCount(count),
                    style: white.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 22,
                    color: Colors.white,
                    shadows: _iconShadow,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 흰 화면 위의 얇은 금테 버튼 (정답 / 해설 / 뒤로).
class GoldOutlineButton extends StatelessWidget {
  const GoldOutlineButton({
    super.key,
    required this.onTap,
    this.label,
    this.icon,
    this.selected = false,
    this.circle = false,
  });

  final VoidCallback onTap;
  final String? label;
  final IconData? icon;
  final bool selected;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final visual = Container(
      height: circle ? 44 : 34,
      width: circle ? 44 : null,
      padding: circle ? null : const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFFBF6E6) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: goldOnWhite),
      ),
      child: label != null
          ? Text(
              label!,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1F26),
              ),
            )
          : Icon(icon, size: 22, color: const Color(0xFF1A1F26)),
    );
    // 보이는 버튼보다 누르는 곳을 넓게 (손가락으로 편하게).
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: circle
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          child: visual,
        ),
      ),
    );
  }
}

/// 금테 버튼 (아이콘 + 글자). 첫 화면의 [내 오답 폴더]·[숙제 내기] 같은 버튼.
class GoldLabelButton extends StatelessWidget {
  const GoldLabelButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: 60,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            splashColor: gold.withValues(alpha: 0.25),
            child: Ink(
              decoration: goldGlass(22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 26,
                    color: Colors.white,
                    shadows: _iconShadow,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        shadows: textShadow,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 첫 화면 한가운데의 큰 동그란 금테 버튼 (아이콘 + 글자). 학생 [오답 찍기].
class GoldBigButton extends StatelessWidget {
  const GoldBigButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 168,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            splashColor: gold.withValues(alpha: 0.3),
            child: Ink(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x1AFFFFFF),
                border: Border.all(color: gold, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x3308283C),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
                gradient: const RadialGradient(
                  colors: [Color(0x33FFF0BE), Color(0x0AFFFFFF)],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: size * 0.32,
                    color: Colors.white,
                    shadows: _iconShadow,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      shadows: textShadow,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
