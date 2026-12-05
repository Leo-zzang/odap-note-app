import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'capture_screen.dart';
import 'folder_screen.dart';
import 'gold.dart';
import 'move_folder_sheet.dart';
import 'note_store.dart';
import 'plan.dart';
import 'plan_sheet.dart';
import 'silent_camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Plan.instance.load();
  await AiService.instance.init();
  runApp(const OdapNoteApp());
}

class OdapNoteApp extends StatelessWidget {
  const OdapNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오답노트',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFC9A13B),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const HomeScreen(),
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
      title: '어느 과목에 저장할까요?',
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (picked == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장했어요. 과목은 나중에 "정리 전"에서 정할 수 있어요.')),
      );
      return;
    }
    final (level, subject) = picked;
    note
      ..level = level
      ..subject = subject;
    await _store.update(note);
    messenger.showSnackBar(
      SnackBar(content: Text('"$level › $subject" 폴더에 저장했어요.')),
    );
  }

  /// 저장한 문제를 AI로 정리해요. 기다리지 않고 바로 다음 문제를 찍을 수 있어요.
  Future<void> _organize(Note note) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_ai.available) {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장했어요. 지금은 "정리 전"에 있어요.')),
      );
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('저장했어요. AI가 학년·과목을 찾아 정리하는 중이에요…')),
    );
    try {
      await _ai.analyze(note, _store);
      messenger.showSnackBar(
        SnackBar(content: Text('"${note.folder}" 폴더에 정리했어요.')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('정리하지 못했어요: $e')));
    }
  }

  Future<void> _openFolders() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FolderListScreen(
          onCamera: _takePhoto,
          onOrganize: _organize,
        ),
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
              // 오른쪽 위 작은 금테 버튼: 무료 ↔ 프리미엄 바꾸기
              Positioned(
                top: 12,
                right: 16,
                child: ValueListenableBuilder<bool>(
                  valueListenable: Plan.instance.premium,
                  builder: (context, premium, _) => Semantics(
                    button: true,
                    label: premium ? '프리미엄 사용 중' : '무료 버전, 프리미엄으로 바꾸기',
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
                                premium ? '프리미엄' : '무료',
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
              Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
              child: Row(
                children: [
                  Expanded(
                    child: GoldIconButton(
                      icon: Icons.folder_outlined,
                      label: '내 오답 폴더',
                      onTap: _openFolders,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: GoldIconButton(
                      icon: Icons.photo_camera_outlined,
                      label: '문제 찍기',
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
      SnackBar(content: Text('"$level › $subject" 폴더를 만들었어요.')),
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
      final subjects = levels.putIfAbsent(n.level ?? '기타', () => {});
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
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      '아직 저장한 문제가 없어요.\n아래 카메라로 틀린 문제를 찍어 보세요.',
                      style: TextStyle(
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
                  for (final subject in (levels[level]!.keys.toList()..sort()))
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
                          ? '과목을 정하지 않은 문제'
                          : AiService.instance.available
                          ? 'AI가 분류할 문제'
                          : '저장 완료 · AI 연결 후 자동 분류',
                      style: heading,
                    ),
                  ),
                  GoldFolderRow(
                    title: AiService.instance.working.isNotEmpty
                        ? '정리 중'
                        : '정리 전',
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
                    label: const Text(
                      '새 과목 폴더 만들기',
                      style: TextStyle(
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
                    label: '문제 찍기',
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
