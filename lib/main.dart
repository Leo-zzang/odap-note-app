import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import 'ai_service.dart';
import 'capture_screen.dart';
import 'note_detail_screen.dart';
import 'note_store.dart';
import 'profile.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AiService.instance.init();
  final profile = await Profile.load();
  runApp(OdapNoteApp(profile: profile));
}

class OdapNoteApp extends StatelessWidget {
  const OdapNoteApp({super.key, this.profile});
  final Profile? profile;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오답노트',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: HomeScreen(initialProfile: profile),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.initialProfile});
  final Profile? initialProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _store = NoteStore();
  final _picker = ImagePicker();
  List<Note> _notes = [];
  Profile? _profile;
  String? _subjectFilter; // null = 전체

  @override
  void initState() {
    super.initState();
    _profile = widget.initialProfile;
    _reload();
    if (_profile == null) {
      // 처음 실행: 학년이나 자격증부터 골라요.
      WidgetsBinding.instance.addPostFrameCallback((_) => _editProfile());
    }
  }

  Future<void> _reload() async {
    final notes = await _store.load();
    if (mounted) setState(() => _notes = notes);
  }

  Future<void> _editProfile() async {
    final p = await Navigator.push<Profile>(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen(initial: _profile)),
    );
    if (p != null) setState(() => _profile = p);
  }

  /// 사진 버튼: 카메라 → 문제 인식(사각형) → 저장할까요? → (선택) AI 해설.
  /// "다시 찍기"를 누르면 카메라가 다시 열려요.
  Future<void> _takePhoto() async {
    if (_profile == null) {
      await _editProfile();
      if (_profile == null) return;
    }
    while (mounted) {
      final shot = await _picker.pickImage(source: ImageSource.camera);
      if (shot == null || !mounted) return; // 촬영 취소

      final result = await Navigator.push<CaptureResult>(
        context,
        MaterialPageRoute(builder: (_) => CaptureScreen(photoPath: shot.path)),
      );
      if (result is Saved) {
        await _reload();
        if (!mounted) return;
        if (result.withAi) {
          await _open(result.note, autoAnalyze: true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('오답노트에 저장했어요.')),
          );
        }
        return;
      }
      if (result is! Retake) return;
    }
  }

  Future<void> _open(Note note, {bool autoAnalyze = false}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NoteDetailScreen(
          note: note,
          profile: _profile!,
          autoAnalyze: autoAnalyze,
        ),
      ),
    );
    await _reload(); // 해설·분류가 채워졌을 수 있어요.
  }

  @override
  Widget build(BuildContext context) {
    final subjects = {
      for (final n in _notes)
        if (n.subject != null) n.subject!
    }.toList()
      ..sort();
    final shown = _subjectFilter == null
        ? _notes
        : _notes.where((n) => n.subject == _subjectFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('오답노트'),
        actions: [
          if (_profile != null)
            TextButton.icon(
              onPressed: _editProfile,
              icon: const Icon(Icons.person_outline),
              label: Text(_profile!.label),
            ),
        ],
      ),
      body: _notes.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton.filled(
                    iconSize: 56,
                    padding: const EdgeInsets.all(24),
                    onPressed: _takePhoto,
                    icon: const Icon(Icons.photo_camera),
                    tooltip: '사진',
                  ),
                  const SizedBox(height: 16),
                  const Text('사진을 눌러 틀린 문제를 찍어 보세요.'),
                ],
              ),
            )
          : Column(
              children: [
                if (subjects.isNotEmpty)
                  SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        _filterChip('전체', null),
                        for (final s in subjects) _filterChip(s, s),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _NoteCard(
                      note: shown[i],
                      onTap: () => _open(shown[i]),
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: _notes.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _takePhoto,
              icon: const Icon(Icons.photo_camera),
              label: const Text('사진'),
            ),
    );
  }

  Widget _filterChip(String label, String? value) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: _subjectFilter == value,
          onSelected: (_) => setState(() => _subjectFilter = value),
        ),
      );
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.onTap});
  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = note.createdAt;
    final tags = [note.subject, note.unit].whereType<String>().join(' · ');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.file(File(note.imagePath), fit: BoxFit.contain),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tags.isEmpty ? '${d.month}월 ${d.day}일 · 분류 전' : tags,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note.problemText ??
                        (note.ocrText.isEmpty ? '(인식된 글자 없음)' : note.ocrText),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
