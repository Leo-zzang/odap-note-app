import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'gold.dart';
import 'lang.dart';
import 'role.dart';

/// 만 14세 미만 학생의 보호자(법정대리인) 동의.
///
/// 개인정보 보호법 제22조의2: 만 14세 미만 아동의 개인정보를 처리하려면 법정대리인의 동의가 필요해요.
/// 학생으로 처음 열면 나이를 묻고, 14세 미만이면 보호자 동의 화면을 보여 줘요.
/// 동의 전에는 서버로 정보를 보내는 기능(AI 정리·해설·유사문제, 반·학부모 연결, 숙제 제출)을 막아요.
/// 사진 찍기·폴더 정리처럼 휴대폰 안에서만 하는 일은 동의 없이도 돼요.
///
/// 선생님·학부모는 어른이라고 보고 묻지 않아요.
class Consent {
  Consent._();

  /// 개인정보 처리방침 주소 (GitHub Pages, docs/privacy).
  static const policyKo = 'https://leo-zzang.github.io/odap-note-app/privacy/';
  static const policyEn =
      'https://leo-zzang.github.io/odap-note-app/privacy/en.html';

  /// 나이를 골랐는지 (false면 학생에게 나이 확인 화면이 떠요).
  static final decided = ValueNotifier<bool>(false);

  /// 만 14세 미만이라고 골랐는지.
  static bool under14 = false;

  /// 보호자가 동의한 때 (동의 안 했거나 철회하면 null).
  static DateTime? guardianAt;

  /// 서버로 정보를 보내는 기능을 써도 되는지.
  static bool get allowed =>
      !AppRole.isStudent || !under14 || guardianAt != null;

  /// 학생인데 아직 나이를 안 골랐으면 확인 화면을 보여 줘야 해요.
  static bool get needsScreen => AppRole.isStudent && !decided.value;

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/consent.json');
  }

  static Future<void> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return;
      final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      under14 = m['under14'] == true;
      guardianAt = DateTime.tryParse(m['guardianAt'] as String? ?? '');
      decided.value = m['decided'] == true;
    } catch (_) {}
  }

  static Future<void> _save() async {
    try {
      await (await _file()).writeAsString(
        jsonEncode({
          'decided': decided.value,
          'under14': under14,
          'guardianAt': guardianAt?.toIso8601String(),
        }),
      );
    } catch (_) {}
  }

  static Future<void> setOver14() async {
    under14 = false;
    decided.value = true;
    await _save();
  }

  /// 14세 미만. [agreed]가 true면 보호자가 동의했어요.
  static Future<void> setUnder14({required bool agreed}) async {
    under14 = true;
    guardianAt = agreed ? DateTime.now() : null;
    decided.value = true;
    await _save();
  }

  static Future<void> withdraw() async {
    guardianAt = null;
    await _save();
  }

  /// 서버 기능을 쓰기 전에 불러요. 동의가 없으면 사용자에게 보일 문장을 던져요.
  static void check() {
    if (!allowed) throw AppLang.t.consentNeeded;
  }

  static Future<void> openPolicy() async {
    final url = AppLang.code == 'ko' ? policyKo : policyEn;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}

/// 학생이 처음 열 때(또는 메뉴에서) 보는 나이 확인 + 보호자 동의 화면.
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key, this.fromMenu = false});

  /// 메뉴에서 열었으면 끝날 때 화면을 닫아요.
  final bool fromMenu;

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  /// 14세 미만을 골라 보호자 안내를 보는 중인지.
  late bool _guardianStep = widget.fromMenu && Consent.under14;
  bool _checked = false;

  void _done() {
    if (widget.fromMenu && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: OceanBackground(
        child: SafeArea(
          child: Column(
            children: [
              if (widget.fromMenu)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      shadows: textShadow,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              Expanded(
                child: _guardianStep ? _guardian(context) : _age(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _age(BuildContext context) {
    final t = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.consentAgeTitle, textAlign: TextAlign.center, style: _title),
            const SizedBox(height: 12),
            Text(t.consentAgeBody, textAlign: TextAlign.center, style: _body),
            const SizedBox(height: 28),
            _BigButton(
              label: t.consentOver14,
              onTap: () async {
                await Consent.setOver14();
                _done();
              },
            ),
            const SizedBox(height: 14),
            _BigButton(
              label: t.consentUnder14,
              onTap: () => setState(() => _guardianStep = true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guardian(BuildContext context) {
    final t = context.l10n;
    final agreed = Consent.under14 && Consent.guardianAt != null;
    Widget item(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: Colors.white, shadows: textShadow),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: _body)),
        ],
      ),
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
            children: [
              Text(
                t.consentGuardianTitle,
                textAlign: TextAlign.center,
                style: _title,
              ),
              const SizedBox(height: 10),
              Text(
                t.consentGuardianLead,
                textAlign: TextAlign.center,
                style: _body,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: goldGlass(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    item(Icons.smartphone, t.consentItemDevice),
                    item(Icons.auto_awesome, t.consentItemAi),
                    item(Icons.groups_outlined, t.consentItemClass),
                    item(Icons.bar_chart, t.consentItemStats),
                    item(Icons.block, t.consentItemNoAds),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: Consent.openPolicy,
                  icon: const Icon(
                    Icons.open_in_new,
                    color: Colors.white,
                    shadows: textShadow,
                  ),
                  label: Text(
                    t.consentReadPolicy,
                    style: _body.copyWith(
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.white,
                    ),
                  ),
                ),
              ),
              if (agreed)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    t.consentAgreedOn(
                      MaterialLocalizations.of(context)
                          .formatMediumDate(Consent.guardianAt!),
                    ),
                    style: _body.copyWith(fontWeight: FontWeight.w800),
                  ),
                )
              else
                Theme(
                  data: Theme.of(context)
                      .copyWith(unselectedWidgetColor: Colors.white),
                  child: CheckboxListTile(
                    value: _checked,
                    onChanged: (v) => setState(() => _checked = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    side: const BorderSide(color: Colors.white, width: 2),
                    activeColor: gold,
                    checkColor: const Color(0xFF1A1F26),
                    title: Text(
                      t.consentCheck,
                      style: _body.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          child: agreed
              ? SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => _withdraw(context),
                    child: Text(t.consentWithdraw, style: _button),
                  ),
                )
              : Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () async {
                          await Consent.setUnder14(agreed: false);
                          _done();
                        },
                        child: Text(
                          t.consentSkip,
                          textAlign: TextAlign.center,
                          style: _button,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: gold,
                          foregroundColor: const Color(0xFF1A1F26),
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: _checked
                            ? () async {
                                await Consent.setUnder14(agreed: true);
                                _done();
                              }
                            : null,
                        child: Text(
                          t.consentAgree,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _withdraw(BuildContext context) async {
    final t = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.consentWithdraw),
        content: Text(t.consentWithdrawBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.consentWithdraw),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await Consent.withdraw();
    if (mounted) setState(() => _checked = false);
  }

  static const _title = TextStyle(
    color: Colors.white,
    fontSize: 24,
    fontWeight: FontWeight.w900,
    shadows: textShadow,
  );
  static const _body = TextStyle(
    color: Colors.white,
    fontSize: 15,
    height: 1.45,
    shadows: textShadow,
  );
  static const _button = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    shadows: textShadow,
  );
}

class _BigButton extends StatelessWidget {
  const _BigButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: goldGlass(22),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              shadows: textShadow,
            ),
          ),
        ),
      ),
    ),
  );
}

/// 메뉴에 보일 현재 상태 한 줄.
String consentStatus(BuildContext context) {
  final t = context.l10n;
  if (!Consent.decided.value) return t.consentStatusNone;
  if (!Consent.under14) return t.consentStatusOver14;
  return Consent.guardianAt != null
      ? t.consentStatusAgreed
      : t.consentStatusNone;
}
