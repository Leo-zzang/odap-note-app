import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:material_ui/material_ui.dart';

import 'billing.dart';
import 'gold.dart';
import 'lang.dart';
import 'plan.dart';

/// 요금제 보기 + 프리미엄 구독하기.
Future<void> showPlanSheet(BuildContext context) {
  Billing.instance.loadProducts().catchError((_) {});
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => const SafeArea(child: _PlanSheet()),
  );
}

/// 프리미엄 한 달 등록 수를 다 썼을 때.
Future<void> showMonthlyLimitDialog(BuildContext context) {
  final t = context.l10n;
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.monthlyLimitTitle),
      content: Text(t.monthlyLimitBody(Plan.premiumMonthlyLimit)),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    ),
  );
}

/// 한 쪽 채점(프리미엄)을 무료에서 누를 때: 안내하고 요금제 창을 열어요.
Future<void> showGradePremiumDialog(BuildContext context) async {
  final t = context.l10n;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.gradePremiumTitle),
      content: Text(t.gradePremiumBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.later),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.seePremium),
        ),
      ],
    ),
  );
  if (go == true && context.mounted) await showPlanSheet(context);
}

/// 무료 하루 등록 수를 다 썼을 때: 안내하고 요금제 창을 열어요.
Future<void> showFreeLimitDialog(BuildContext context) async {
  final t = context.l10n;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.freeLimitTitle),
      content: Text(t.freeLimitBody(Plan.freeDailyLimit)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.later),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.seePremium),
        ),
      ],
    ),
  );
  if (go == true && context.mounted) await showPlanSheet(context);
}

class _PlanSheet extends StatefulWidget {
  const _PlanSheet();

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  final _billing = Billing.instance;

  @override
  void initState() {
    super.initState();
    _billing.message.addListener(_showMessage);
  }

  @override
  void dispose() {
    _billing.message.removeListener(_showMessage);
    super.dispose();
  }

  void _showMessage() {
    final m = _billing.message.value;
    if (m == null || !mounted) return;
    _billing.message.value = null;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final plan = Plan.instance;
    final t = context.l10n;
    return AnimatedBuilder(
      animation: Listenable.merge([
        plan.premium,
        _billing.products,
        _billing.busy,
      ]),
      builder: (context, _) {
        final premium = plan.premium.value;
        final busy = _billing.busy.value;
        final products = _billing.products.value;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.planCurrent(premium ? t.planPremium : t.planFree),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              _PlanCard(
                title: t.planFree,
                selected: !premium,
                lines: [
                  t.planFreeLimitLine(Plan.freeDailyLimit),
                  t.planFreeLine1,
                  t.planFreeLine2,
                ],
              ),
              const SizedBox(height: 10),
              _PlanCard(
                title: t.planPremiumTitle,
                selected: premium,
                lines: [
                  t.planPremiumMonthlyLine(Plan.premiumMonthlyLimit),
                  t.planPremiumLine1,
                  t.planPremiumLine2,
                  t.planPremiumLine3,
                  t.planPremiumLine4,
                ],
              ),
              const SizedBox(height: 16),
              if (!plan.subscribed) ...[
                _BuyButton(
                  label: t.buyMonthly(
                    _price(products[Billing.monthlyId], t.priceMonthlyDefault),
                  ),
                  busy: busy,
                  onTap: () => _billing.buy(Billing.monthlyId),
                ),
                const SizedBox(height: 10),
                _BuyButton(
                  label: t.buyYearly(
                    _price(products[Billing.yearlyId], t.priceYearlyDefault),
                  ),
                  badge: t.yearlySave,
                  busy: busy,
                  onTap: () => _billing.buy(Billing.yearlyId),
                ),
                const SizedBox(height: 8),
                Text(
                  t.subscriptionNote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
                TextButton(
                  onPressed: busy ? null : _billing.restore,
                  child: Text(t.restorePurchase),
                ),
              ] else
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: goldOnWhite),
                  ),
                  onPressed: _billing.openManage,
                  child: Text(t.manageSubscription),
                ),
              if (Plan.testSwitch) ...[
                const Divider(height: 28),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.testPremiumSwitch),
                  value: plan.testPremium,
                  onChanged: plan.setTestPremium,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// 플레이 스토어가 알려준 가격. 아직 상품 등록 전이면 기본 문구.
  String _price(ProductDetails? p, String fallback) => p?.price ?? fallback;
}

class _BuyButton extends StatelessWidget {
  const _BuyButton({
    required this.label,
    required this.busy,
    required this.onTap,
    this.badge,
  });

  final String label;
  final String? badge;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: const Color(0xFFC9A13B),
      ),
      onPressed: busy ? null : onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF7A5612),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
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
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (selected)
                Text(
                  context.l10n.inUse,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF7A5612),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                '· $l',
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ),
        ],
      ),
    );
  }
}
