import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'math_text.dart';
import 'note_detail_screen.dart';
import 'note_store.dart';

/// 폴더 안 문제 목록. [folder]가 null이면 "정리 전" 문제들이에요.
class FolderScreen extends StatefulWidget {
  const FolderScreen({
    super.key,
    required this.folder,
    required this.onOrganize,
  });

  final String? folder;
  final Future<void> Function(Note) onOrganize;

  @override
  State<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends State<FolderScreen> {
  final _store = NoteStore();
  List<Note> _notes = [];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final all = await _store.load();
    if (!mounted) return;
    setState(
      () => _notes = all.where((n) => n.folder == widget.folder).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.folder ?? '정리 전';
    // 단원별로 묶어서 보여줘요.
    final byUnit = <String, List<Note>>{};
    for (final n in _notes) {
      byUnit.putIfAbsent(n.unit ?? '기타', () => []).add(n);
    }

    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          if (widget.folder == null && AiService.instance.available)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton.icon(
                onPressed: () async {
                  for (final n in List.of(_notes)) {
                    await widget.onOrganize(n);
                  }
                  await _reload();
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('모두 AI로 정리하기'),
              ),
            ),
          for (final unit in byUnit.keys) ...[
            if (widget.folder != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                child: Text(
                  unit,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: Theme.of(context).colorScheme.primary),
                ),
              ),
            for (final n in byUnit[unit]!)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ProblemPreview(
                  note: n,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NoteDetailScreen(note: n),
                      ),
                    );
                    await _reload();
                  },
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ProblemPreview extends StatelessWidget {
  const _ProblemPreview({required this.note, required this.onTap});
  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = note.createdAt;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${d.month}월 ${d.day}일',
                style: TextStyle(color: Theme.of(context).colorScheme.outline),
              ),
              const SizedBox(height: 6),
              if (note.stem != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 96),
                  child: ClipRect(child: MathText(note.stem!)),
                )
              else
                Text(
                  note.ocrText.isEmpty ? '(정리 전 문제)' : note.ocrText,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
