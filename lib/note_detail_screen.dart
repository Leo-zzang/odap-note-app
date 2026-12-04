import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'math_text.dart';
import 'move_folder_sheet.dart';
import 'note_store.dart';

/// 문제 한 개: AI가 깔끔하게 옮겨 적은 문제 카드 + 정답·해설(눌러야 보임).
class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({super.key, required this.note});
  final Note note;

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  final _store = NoteStore();
  final _ai = AiService.instance;
  bool _loading = false;
  bool _showAnswer = false;
  bool _showPhoto = false;
  String? _error;

  Note get note => widget.note;

  Future<void> _organize() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _ai.analyze(note, _store);
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  /// AI가 과목을 잘못 알아봤을 때 다른 폴더로 옮겨요.
  Future<void> _move() async {
    final folders = await _store.folders();
    if (!mounted) return;
    final picked = await pickFolder(
      context,
      folders: folders,
      currentLevel: note.level,
      currentSubject: note.subject,
    );
    if (picked == null) return;
    final (level, subject) = picked;
    note
      ..level = level
      ..subject = subject;
    await _store.update(note);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('"$level › $subject" 폴더로 옮겼어요.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(note.unit ?? '문제'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: _move,
            tooltip: '다른 폴더로 옮기기',
            icon: const Icon(Icons.drive_file_move_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          if (note.isOrganized) ...[
            Wrap(
              spacing: 8,
              children: [
                _Tag(note.level ?? ''),
                _Tag(note.subject!),
                if (note.unit != null) _Tag(note.unit!),
              ],
            ),
            const SizedBox(height: 12),
            if (note.stem != null)
              _ProblemCard(note: note)
            else
              _Photo(note.imagePath),
            const SizedBox(height: 8),
            if (note.stem != null)
              TextButton.icon(
                onPressed: () => setState(() => _showPhoto = !_showPhoto),
                icon: Icon(
                  _showPhoto ? Icons.expand_less : Icons.photo_outlined,
                ),
                label: Text(_showPhoto ? '원본 사진 접기' : '원본 사진 보기'),
              ),
            if (_showPhoto) _Photo(note.imagePath),
            const SizedBox(height: 12),
            if (note.explanation != null)
              _AnswerSection(
                note: note,
                open: _showAnswer,
                onToggle: () => setState(() => _showAnswer = !_showAnswer),
              ),
          ] else ...[
            _Photo(note.imagePath),
            const SizedBox(height: 16),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('학년·과목을 찾고 문제를 깔끔하게 옮기는 중이에요…'),
                    ],
                  ),
                ),
              )
            else ...[
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              FilledButton.icon(
                onPressed: _ai.available ? _organize : null,
                icon: const Icon(Icons.auto_awesome),
                label: Text(
                  _ai.available ? 'AI로 정리하기' : 'AI 서버 연결 후 정리할 수 있어요',
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// 시험지처럼 깔끔한 문제 카드.
class _ProblemCard extends StatelessWidget {
  const _ProblemCard({required this.note});
  final Note note;

  static const _marks = ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧'];

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(fontSize: 17, color: Color(0xFF1B1B1F));
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MathText(note.stem ?? '', style: body),
          if (note.hasFigure) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(File(note.imagePath)),
            ),
            const SizedBox(height: 4),
            const Text(
              '그림이 있는 문제라 원본을 함께 보여줘요.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
          if (note.choices.isNotEmpty) ...[
            const SizedBox(height: 16),
            for (var i = 0; i < note.choices.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        i < _marks.length ? _marks[i] : '${i + 1}.',
                        style: body,
                      ),
                    ),
                    Expanded(child: MathText(note.choices[i], style: body)),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _AnswerSection extends StatelessWidget {
  const _AnswerSection({
    required this.note,
    required this.open,
    required this.onToggle,
  });
  final Note note;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (!open) {
      return FilledButton.tonal(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        onPressed: onToggle,
        child: const Text('먼저 풀어 보고, 정답·해설 보기'),
      );
    }
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (note.confident == false)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                '사진이 흐리거나 잘려서 AI가 확신하지 못했어요.',
                style: TextStyle(color: Colors.deepOrange),
              ),
            ),
          Text(
            '정답',
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          MathText(note.answer ?? '', style: const TextStyle(fontSize: 17)),
          const SizedBox(height: 16),
          Text(
            '해설',
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          MathText(
            note.explanation ?? '',
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(text),
    visualDensity: VisualDensity.compact,
    side: BorderSide.none,
    backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
  );
}

class _Photo extends StatelessWidget {
  const _Photo(this.path);
  final String path;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.file(File(path)),
  );
}
