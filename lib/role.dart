import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'gold.dart';
import 'lang.dart';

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
    } catch (_) {}
  }

  static Future<void> set(String? r) async {
    role.value = r;
    try {
      await (await _file()).writeAsString(jsonEncode({'role': r}));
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
