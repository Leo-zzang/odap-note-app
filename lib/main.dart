import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'billing.dart';
import 'capture_screen.dart';
import 'class_screen.dart';
import 'class_service.dart';
import 'folder_screen.dart';
import 'gold.dart';
import 'lang.dart';
import 'move_folder_sheet.dart';
import 'note_store.dart';
import 'plan.dart';
import 'plan_sheet.dart';
import 'consent.dart';
import 'role.dart';
import 'silent_camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Plan.instance.load();
  await AppLang.load();
  await AppRole.load();
  await Consent.load();
  await AiService.instance.init();
  // 구독 확인은 기다리지 않아요 (인터넷이 느려도 앱이 바로 켜지게).
  Billing.instance.init();
  // 들어간 반·선생님 코멘트도 기다리지 않고 뒤에서 받아요.
  ClassService.instance.init();
  runApp(const OdapNoteApp());
}

class OdapNoteApp extends StatelessWidget {
  const OdapNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 언어를 바꾸면 앱 전체가 새 언어로 다시 그려져요.
    return ValueListenableBuilder<String?>(
      valueListenable: AppLang.chosen,
      builder: (context, _, _) => MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        locale: AppLang.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFFC9A13B),
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
        ),
        // 처음 열면 학생 / 선생님 / 학부모를 골라요.
        // 학생이면 나이를 묻고, 만 14세 미만이면 보호자 동의 화면을 보여 줘요.
        // 그다음 결제 안내를 한 번 보여 줘요 ([나중에]로 건너뛰기).
        home: ListenableBuilder(
          listenable: Listenable.merge([
            AppRole.role,
            Consent.decided,
            AppRole.payIntroSeen,
          ]),
          builder: (context, _) {
            final role = AppRole.role.value;
            if (role == null) return const RoleScreen();
            if (Consent.needsScreen) return const ConsentScreen();
            if (!AppRole.payIntroSeen.value) return const PaymentIntroScreen();
            return HomeScreen(key: ValueKey(role));
          },
        ),
      ),
    );
  }
}

/// 첫 화면: 바다 배경 + 폴더 버튼 + 카메라 버튼.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _store = NoteStore();
  final _ai = AiService.instance;

  /// 카메라 → 사각형 → 저장 → AI가 뒤에서 학년·과목 폴더로 정리.
  Future<void> _takePhoto() async {
    // 무료는 하루 5장, 프리미엄은 한 달 300장까지 (서버도 같은 값으로 막아요).
    final now = DateTime.now();
    final notes = await _store.load();
    bool sameMonth(Note n) =>
        n.createdAt.year == now.year && n.createdAt.month == now.month;
    if (Plan.instance.premium.value) {
      if (notes.where(sameMonth).length >= Plan.premiumMonthlyLimit) {
        if (mounted) await showMonthlyLimitDialog(context);
        return;
      }
    } else {
      final today = notes
          .where((n) => sameMonth(n) && n.createdAt.day == now.day)
          .length;
      if (today >= Plan.freeDailyLimit) {
        if (mounted) await showFreeLimitDialog(context);
        return;
      }
    }
    while (true) {
      if (!mounted) return;
      // 앱 안의 무음 카메라로 찍어요 (공부 중에도 소리 없이).
      final shot = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (_) => const SilentCameraScreen()),
      );
      if (shot == null || !mounted) return; // 촬영 취소

      final result = await Navigator.push<CaptureResult>(
        context,
        MaterialPageRoute(builder: (_) => CaptureScreen(photoPath: shot)),
      );
      if (result is Saved) {
        if (Plan.instance.premium.value) {
          _organize(result.note);
        } else {
          await _askFolder(result.note);
        }
        return;
      }
      if (result is! Retake) return;
    }
  }

  /// 무료 버전: 어느 과목 폴더에 저장할지 물어봐요.
  Future<void> _askFolder(Note note) async {
    final folders = await _store.folders();
    if (!mounted) return;
    final picked = await pickFolder(
      context,
      folders: folders,
      title: context.l10n.askSubjectTitle,
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final t = context.l10n;
    if (picked == null) {
      messenger.showSnackBar(SnackBar(content: Text(t.savedPickSubjectLater)));
      return;
    }
    final (level, subject) = picked;
    note
      ..level = level
      ..subject = subject;
    await _store.update(note);
    messenger.showSnackBar(
      SnackBar(content: Text(t.savedToFolder('$level › $subject'))),
    );
  }

  /// 저장한 문제를 AI로 정리해요. 기다리지 않고 바로 다음 문제를 찍을 수 있어요.
  Future<void> _organize(Note note) async {
    final messenger = ScaffoldMessenger.of(context);
    final t = context.l10n;
    if (!_ai.available) {
      messenger.showSnackBar(SnackBar(content: Text(t.savedUnsorted)));
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(t.savedAiOrganizing)));
    try {
      await _ai.analyze(note, _store);
      messenger.showSnackBar(
        SnackBar(content: Text(t.organizedToFolder(note.folder ?? ''))),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(t.organizeFailed('$e'))));
    }
  }

  Future<void> _openFolders() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            FolderListScreen(onCamera: _takePhoto, onOrganize: _organize),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 시안 D: 바다 배경 + 아래쪽 금테 버튼 두 개 (폴더, 카메라). 글자 없음.
    return Scaffold(
      body: OceanBackground(
        child: SafeArea(
          child: Stack(
            children: [
              // 왼쪽 위 작은 금테 버튼: 언어 바꾸기
              Positioned(
                top: 12,
                left: 16,
                child: Semantics(
                  button: true,
                  label: context.l10n.language,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () => _pickLanguage(context),
                      borderRadius: BorderRadius.circular(20),
                      child: Ink(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: goldGlass(20),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.language,
                              size: 20,
                              color: Colors.white,
                              shadows: textShadow,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              AppLang.code.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                shadows: textShadow,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // 언어 버튼 아래 작은 금테 버튼: 반 (학생: 반 참여·숙제·부모님 연결)
              if (AppRole.isStudent)
                Positioned(
                  top: 62,
                  left: 16,
                  child: Semantics(
                    button: true,
                    label: context.l10n.classButton,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const ClassHubScreen(teacher: false),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Ink(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: goldGlass(20),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.groups_outlined,
                                size: 20,
                                color: Colors.white,
                                shadows: textShadow,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                context.l10n.classButton,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  shadows: textShadow,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              // 오른쪽 위 작은 금테 버튼: 무료 ↔ 프리미엄 바꾸기
              Positioned(
                top: 12,
                right: 16,
                child: ValueListenableBuilder<bool>(
                  valueListenable: Plan.instance.premium,
                  builder: (context, premium, _) => Semantics(
                    button: true,
                    label: premium
                        ? context.l10n.planPremiumInUse
                        : context.l10n.planFreeSwitch,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: () => showPlanSheet(context),
                        borderRadius: BorderRadius.circular(20),
                        child: Ink(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: goldGlass(20),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                premium
                                    ? Icons.workspace_premium
                                    : Icons.workspace_premium_outlined,
                                size: 20,
                                color: Colors.white,
                                shadows: textShadow,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                premium
                                    ? context.l10n.planPremium
                                    : context.l10n.planFree,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  shadows: textShadow,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (!AppRole.isStudent)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
                    child: _RoleHomeButton(
                      teacher: AppRole.role.value == AppRole.teacher,
                    ),
                  ),
                ),
              if (AppRole.isStudent)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
                    child: Row(
                      children: [
                        Expanded(
                          child: GoldIconButton(
                            icon: Icons.folder_outlined,
                            label: context.l10n.myFolders,
                            onTap: _openFolders,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: GoldIconButton(
                            icon: Icons.photo_camera_outlined,
                            label: context.l10n.takePhoto,
                            onTap: _takePhoto,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 언어 고르기: 기기 설정 따르기 또는 지원하는 언어 중 하나.
Future<void> _pickLanguage(BuildContext context) async {
  final current = AppLang.chosen.value;
  final picked = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  context.l10n.language,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.smartphone),
              title: Text(context.l10n.systemLanguage),
              trailing: current == null ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final e in AppLang.names.entries)
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(e.value),
                trailing: current == e.key ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, e.key),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.switch_account_outlined),
              title: Text(context.l10n.roleChange),
              subtitle: Text(
                context.l10n.roleNow(
                  AppRole.label(context, AppRole.role.value),
                ),
              ),
              onTap: () => Navigator.pop(context, '__role'),
            ),
            if (AppRole.isStudent)
              ListTile(
                leading: const Icon(Icons.family_restroom),
                title: Text(context.l10n.consentMenu),
                subtitle: Text(consentStatus(context)),
                onTap: () => Navigator.pop(context, '__consent'),
              ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(context.l10n.privacyPolicy),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => Navigator.pop(context, '__privacy'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
  if (picked == null) return;
  if (picked == '__role') {
    await AppRole.set(null);
    return;
  }
  if (picked == '__consent') {
    if (!context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConsentScreen(fromMenu: true)),
    );
    return;
  }
  if (picked == '__privacy') {
    await Consent.openPolicy();
    return;
  }
  await AppLang.set(picked.isEmpty ? null : picked);
}

/// 무료 사용자가 선생님 모드·학부모 기능을 누르면: 유료 안내 → 요금제 보기.
Future<void> showPaidOnlyDialog(
  BuildContext context, {
  required bool teacher,
}) async {
  final t = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(teacher ? t.teacherPaidTitle : t.parentPaidTitle),
      content: Text(teacher ? t.teacherPaidBody : t.parentPaidBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.later),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.similarSeePlans),
        ),
      ],
    ),
  );
  if (ok == true && context.mounted) await showPlanSheet(context);
}

/// 선생님·학부모 첫 화면의 큰 버튼 하나 (선생님: 내 반, 학부모: 자녀 오답).
class _RoleHomeButton extends StatelessWidget {
  const _RoleHomeButton({required this.teacher});
  final bool teacher;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final label = teacher ? t.teacherHomeButton : t.parentHomeButton;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GoldIconButton(
          icon: teacher ? Icons.groups_outlined : Icons.family_restroom,
          label: label,
          width: 164,
          onTap: () async {
            // 선생님 모드·학부모 기능은 유료(프리미엄)일 때만 써요.
            if (!Plan.instance.premium.value) {
              await showPaidOnlyDialog(context, teacher: teacher);
              return;
            }
            if (!context.mounted) return;
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => teacher
                    ? const ClassHubScreen(teacher: true)
                    : const ParentScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            shadows: textShadow,
          ),
        ),
      ],
    );
  }
}

/// 내 폴더: 학년(시험)별 제목 아래 과목 폴더 줄 + 카메라 버튼.
class FolderListScreen extends StatefulWidget {
  const FolderListScreen({
    super.key,
    required this.onCamera,
    required this.onOrganize,
  });

  final Future<void> Function() onCamera;
  final Future<void> Function(Note) onOrganize;

  @override
  State<FolderListScreen> createState() => _FolderListScreenState();
}

class _FolderListScreenState extends State<FolderListScreen> {
  final _store = NoteStore();
  List<Note> _notes = [];
  List<(String, String)> _custom = [];

  @override
  void initState() {
    super.initState();
    notesChanged.addListener(_reload);
    _reload();
  }

  @override
  void dispose() {
    notesChanged.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    final notes = await _store.load();
    final custom = await _store.customFolders();
    if (mounted) {
      setState(() {
        _notes = notes;
        _custom = custom;
      });
    }
  }

  Future<void> _newFolder() async {
    final made = await newFolderDialog(context, null);
    if (made == null) return;
    final (level, subject) = made;
    await _store.addFolder(level, subject);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.folderCreated('$level › $subject'))),
    );
  }

  Future<void> _open(String? folder) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            FolderScreen(folder: folder, onOrganize: widget.onOrganize),
      ),
    );
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    // 학년 → 과목 → 문제 수
    final levels = <String, Map<String, int>>{};
    var unsorted = 0;
    for (final (l, s) in _custom) {
      levels.putIfAbsent(l, () => {}).putIfAbsent(s, () => 0);
    }
    for (final n in _notes) {
      if (!n.isOrganized) {
        unsorted++;
        continue;
      }
      final subjects = levels.putIfAbsent(
        n.level ?? context.l10n.levelOther,
        () => {},
      );
      subjects[n.subject!] = (subjects[n.subject!] ?? 0) + 1;
    }
    final levelNames = levels.keys.toList()..sort();
    final top = MediaQuery.of(context).size.height * 0.22;
    const heading = TextStyle(
      color: Colors.white,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      shadows: textShadow,
    );

    return Scaffold(
      body: OceanBackground(
        // 폴더 목록은 카메라 버튼 위쪽에서만 스크롤돼요. 과목이 많아도 버튼을 가리지 않아요.
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, top, 20, 12),
                children: [
                  if (_notes.isEmpty && _custom.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        context.l10n.emptyHome,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.6,
                          shadows: textShadow,
                        ),
                      ),
                    ),
                  for (final level in levelNames) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
                      child: Text(level, style: heading),
                    ),
                    for (final subject
                        in (levels[level]!.keys.toList()..sort()))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: GoldFolderRow(
                          title: subject,
                          count: levels[level]![subject]!,
                          onTap: () => _open('$level › $subject'),
                        ),
                      ),
                  ],
                  if (unsorted > 0) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
                      child: Text(
                        !Plan.instance.premium.value
                            ? context.l10n.unsortedNoSubject
                            : AiService.instance.available
                            ? context.l10n.unsortedForAi
                            : context.l10n.unsortedAiPending,
                        style: heading,
                      ),
                    ),
                    GoldFolderRow(
                      title: AiService.instance.working.isNotEmpty
                          ? context.l10n.organizing
                          : context.l10n.unsorted,
                      icon: Icons.hourglass_empty,
                      count: unsorted,
                      onTap: () => _open(null),
                    ),
                  ],
                  const SizedBox(height: 4),
                  // 과목 폴더 직접 만들기
                  Center(
                    child: TextButton.icon(
                      onPressed: _newFolder,
                      icon: const Icon(
                        Icons.create_new_folder_outlined,
                        color: Colors.white,
                        shadows: textShadow,
                      ),
                      label: Text(
                        context.l10n.newSubjectFolder,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          shadows: textShadow,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 36),
                child: GoldIconButton(
                  icon: Icons.photo_camera_outlined,
                  label: context.l10n.takePhoto,
                  width: 164,
                  onTap: widget.onCamera,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
