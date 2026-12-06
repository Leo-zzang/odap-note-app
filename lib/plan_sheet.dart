import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'gold.dart';
import 'lang.dart';
import 'plan.dart';

/// 요금제 보기·바꾸기 (무료 ↔ 프리미엄).
Future<void> showPlanSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => const SafeArea(child: _PlanSheet()),
  );
}

class _PlanSheet extends StatelessWidget {
  const _PlanSheet();

  @override
  Widget build(BuildContext context) {
    final plan = Plan.instance;
    final t = context.l10n;
    return ValueListenableBuilder<bool>(
      valueListenable: plan.premium,
      builder: (context, premium, _) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.planCurrent(premium ? t.planPremium : t.planFree),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            _PlanCard(
              title: t.planFree,
              selected: !premium,
              lines: [t.planFreeLine1, t.planFreeLine2, t.planFreeLine3],
            ),
            const SizedBox(height: 10),
            _PlanCard(
              title: t.planPremiumTitle,
              selected: premium,
              lines: [t.planPremiumLine1, t.planPremiumLine2, t.planPremiumLine3],
            ),
            const SizedBox(height: 16),
            if (!premium)
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: const Color(0xFFC9A13B),
                ),
                onPressed: () async {
                  // TODO(출시): 여기서 구글 플레이 결제(구독·이용권)를 열어요.
                  final messenger = ScaffoldMessenger.of(context);
                  final nav = Navigator.of(context);
                  await plan.setPremium(true);
                  nav.pop();
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        AiService.instance.available
                            ? t.planSwitchedPremium
                            : t.planSwitchedPremiumNoAi,
                      ),
                    ),
                  );
                },
                child: Text(
                  t.planSwitchToPremium,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              )
            else
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: goldOnWhite),
                ),
                onPressed: () async {
                  await plan.setPremium(false);
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(t.planBackToFree),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.selected,
    required this.lines,
  });

  final String title;
  final bool selected;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFFBF6E6) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? goldOnWhite : const Color(0xFFE3E6EA),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (selected)
                Text(
                  context.l10n.inUse,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF7A5612)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text('· $l', style: const TextStyle(fontSize: 14, height: 1.5)),
            ),
        ],
      ),
    );
  }
}
