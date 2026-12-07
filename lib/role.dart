import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'gold.dart';
import 'lang.dart';
import 'plan.dart';
import 'plan_sheet.dart';

/// 앱을 쓰는 사람: 학생 / 선생님 / 학부모. 처음 열 때 한 번 고르고, 언어 메뉴에서 바꿀 수 있어요.
/// 학생: 오답 찍기 + 코드로 반 참여 + 숙제 제출 + 부모님 연결 코드
/// 선생님: 반 만들기, 학생 오답·숙제 확인
/// 학부모: 연결한 자녀의 오답·복습 현황 보기
class AppRole {
  AppRole._();

  static const student = 'student';
  static const teacher = 'teacher';
  static const parent = 'parent';

  /// null이면 아직 안 골랐어요 (역할 고르기 화면이 떠요).
  static final role = ValueNotifier<String?>(null);

  static bool get isStudent => role.value == student;

  /// 처음 역할을 고른 뒤 결제 안내를 봤는지 (한 번만 보여요).
  static final payIntroSeen = ValueNotifier<bool>(false);

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/role.json');
  }

  static Future<void> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return;
      final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      final r = m['role'];
      if (r == student || r == teacher || r == parent) role.value = r as String;
      // 이전 버전에서 이미 역할을 고른 사람은 안내를 다시 보지 않아요.
      payIntroSeen.value = m['payIntroSeen'] as bool? ?? role.value != null;
    } catch (_) {}
  }

  static Future<void> set(String? r) async {
    role.value = r;
    await _save();
  }

  static Future<void> markPayIntroSeen() async {
    payIntroSeen.value = true;
    await _save();
  }

  static Future<void> _save() async {
    try {
      await (await _file()).writeAsString(
        jsonEncode({'role': role.value, 'payIntroSeen': payIntroSeen.value}),
      );
    } catch (_) {}
  }

  static String label(BuildContext context, String? r) => switch (r) {
    teacher => context.l10n.roleTeacher,
    parent => context.l10n.roleParent,
    _ => context.l10n.roleStudent,
  };
}

/// 처음 열면 나오는 화면: 학생 / 선생님 / 학부모 고르기.
class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      body: OceanBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    t.appTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      shadows: textShadow,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    t.roleQuestion,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      shadows: textShadow,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _RoleButton(
                    icon: Icons.edit_note,
                    title: t.roleStudent,
                    desc: t.roleStudentDesc,
                    onTap: () => AppRole.set(AppRole.student),
                  ),
                  const SizedBox(height: 14),
                  _RoleButton(
                    icon: Icons.school_outlined,
                    title: t.roleTeacher,
                    desc: t.roleTeacherDesc,
                    onTap: () => AppRole.set(AppRole.teacher),
                  ),
                  const SizedBox(height: 14),
                  _RoleButton(
                    icon: Icons.family_restroom,
                    title: t.roleParent,
                    desc: t.roleParentDesc,
                    onTap: () => AppRole.set(AppRole.parent),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    t.roleChangeLater,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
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

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.icon,
    required this.title,
    required this.desc,
    required this.onTap,
  });
  final IconData icon;
  final String title, desc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: title,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: goldGlass(22),
          child: Row(
            children: [
              Icon(icon, size: 34, color: Colors.white, shadows: textShadow),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        shadows: textShadow,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      desc,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.4,
                        shadows: textShadow,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// 역할을 고른 다음 한 번 보여 주는 결제 안내 (한 화면, [나중에]로 건너뛰기).
class PaymentIntroScreen extends StatelessWidget {
  const PaymentIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final student = AppRole.isStudent;
    const head = TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w900,
      shadows: textShadow,
    );
    Widget line(String text) => Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '·  ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              shadows: textShadow,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.45,
                shadows: textShadow,
              ),
            ),
          ),
        ],
      ),
    );
    Widget box(List<Widget> children) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: goldGlass(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
    return Scaffold(
      body: OceanBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 12),
                  children: [
                    Text(
                      t.payIntroTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        shadows: textShadow,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (student)
                      box([
                        Text(t.payIntroFree, style: head),
                        line(t.planFreeLimitLine(Plan.freeDailyLimit)),
                        line(t.planFreeLine2),
                        line(t.payIntroFreeClass),
                      ]),
                    box([
                      Text(
                        t.payIntroPremium(
                          t.priceMonthlyDefault,
                          t.priceYearlyDefault,
                        ),
                        style: head,
                      ),
                      if (student) ...[
                        line(t.planPremiumLine1),
                        line(t.planPremiumLine3),
                        line(t.planPremiumLine4),
                      ],
                      line(t.payIntroTeacherParent),
                    ]),
                    box([
                      Text(t.payHowTitle, style: head),
                      line(t.payHowCard),
                      line(t.payHowGiftCard),
                      line(t.payHowPhone),
                      if (student) line(t.payHowParent),
                      line(t.payHowCancel),
                    ]),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: AppRole.markPayIntroSeen,
                        child: Text(
                          t.later,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            shadows: textShadow,
                          ),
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
                        onPressed: () async {
                          await showPlanSheet(context);
                          await AppRole.markPayIntroSeen();
                        },
                        child: Text(
                          t.similarSeePlans,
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
          ),
        ),
      ),
    );
  }
}
