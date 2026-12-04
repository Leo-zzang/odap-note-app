import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'capture_screen.dart';
import 'folder_screen.dart';
import 'note_store.dart';
import 'silent_camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
        colorSchemeSeed: const Color(0xFF3F51B5),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
      ),
      home: const HomeScreen(),
    );
  }
}

/// 첫 화면: 카메라 버튼 + 내가 저장한 "학년 › 과목" 폴더만.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _store = NoteStore();
  final _ai = AiService.instance;
  List<Note> _notes = [];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final notes = await _store.load();
    if (mounted) setState(() => _notes = notes);
  }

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
        await _reload();
        _organize(result.note);
        return;
      }
      if (result is! Retake) return;
    }
  }

  /// 저장한 문제를 AI로 정리해요. 기다리지 않고 바로 다음 문제를 찍을 수 있어요.
  Future<void> _organize(Note note) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_ai.available) {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장했어요. AI 서버가 연결되면 학년·과목 폴더로 정리돼요.')),
      );
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('저장했어요. AI가 학년·과목을 찾아 정리하는 중이에요…')),
    );
    setState(() {});
    try {
      await _ai.analyze(note, _store);
      messenger.showSnackBar(
        SnackBar(content: Text('"${note.folder}" 폴더에 정리했어요.')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('정리하지 못했어요: $e')));
    }
    await _reload();
  }

  Future<void> _openFolder(String? folder) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FolderScreen(folder: folder, onOrganize: _organize),
      ),
    );
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    // 폴더별로 묶기: "고1 › 수학" → 문제 수
    final folders = <String, List<Note>>{};
    final unsorted = <Note>[];
    for (final n in _notes) {
      final f = n.folder;
      if (f == null) {
        unsorted.add(n);
      } else {
        folders.putIfAbsent(f, () => []).add(n);
      }
    }
    final names = folders.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '오답노트',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: _notes.isEmpty
          ? _EmptyHome(onCamera: _takePhoto)
          : GridView.count(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                for (final name in names)
                  _FolderTile(
                    title: name.split(' › ').last,
                    subtitle: name.split(' › ').first,
                    count: folders[name]!.length,
                    onTap: () => _openFolder(name),
                  ),
                if (unsorted.isNotEmpty)
                  _FolderTile(
                    title: _ai.working.isNotEmpty ? '정리 중' : '정리 전',
                    subtitle: '분류를 기다리는 문제',
                    count: unsorted.length,
                    muted: true,
                    onTap: () => _openFolder(null),
                  ),
              ],
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _notes.isEmpty
          ? null
          : SizedBox(
              height: 64,
              child: FloatingActionButton.extended(
                onPressed: _takePhoto,
                icon: const Icon(Icons.photo_camera, size: 28),
                label: const Text('문제 찍기', style: TextStyle(fontSize: 18)),
              ),
            ),
    );
  }
}

class _EmptyHome extends StatelessWidget {
  const _EmptyHome({required this.onCamera});
  final VoidCallback onCamera;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 160,
            height: 160,
            child: FilledButton(
              style: FilledButton.styleFrom(shape: const CircleBorder()),
              onPressed: onCamera,
              child: const Icon(Icons.photo_camera, size: 64),
            ),
          ),
          const SizedBox(height: 24),
          Text('틀린 문제를 찍어 보세요', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('학년과 과목은 AI가 알아서 정리해요.'),
        ],
      ),
    );
  }
}

class _FolderTile extends StatelessWidget {
  const _FolderTile({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.onTap,
    this.muted = false,
  });

  final String title;
  final String subtitle;
  final int count;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: muted ? scheme.surfaceContainerHighest : Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: muted ? 0 : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.folder_rounded,
                color: muted ? scheme.outline : scheme.primary,
                size: 32,
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '$subtitle · $count문제',
                style: TextStyle(color: scheme.outline),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
