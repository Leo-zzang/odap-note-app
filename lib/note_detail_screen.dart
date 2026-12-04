import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'note_store.dart';
import 'profile.dart';

/// 문제 상세: 사진, 과목·단원, 정답(가려짐), 해설.
/// [autoAnalyze]가 true면 들어오자마자 AI 해설을 요청해요.
class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({
    super.key,
    required this.note,
    required this.profile,
    this.autoAnalyze = false,
  });

  final Note note;
  final Profile profile;
  final bool autoAnalyze;

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  final _store = NoteStore();
  final _ai = AiService.instance;
  bool _loading = false;
  bool _showAnswer = false;
  String? _error;

  Note get note => widget.note;

  @override
  void initState() {
    super.initState();
    if (widget.autoAnalyze && !note.hasExplanation) _analyze();
  }

  Future<void> _analyze() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _ai.analyze(note, widget.profile, _store);
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(note.unit ?? '문제')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(File(note.imagePath)),
          ),
          const SizedBox(height: 12),
          if (note.subject != null)
            Wrap(spacing: 8, children: [
              Chip(label: Text(note.subject!)),
              if (note.unit != null) Chip(label: Text(note.unit!)),
            ]),
          const SizedBox(height: 8),
          if (_loading)
            const _Waiting()
          else if (_error != null)
            _ErrorBox(message: _error!, onRetry: _analyze)
          else if (!note.hasExplanation)
            FilledButton.icon(
              onPressed: _ai.available ? _analyze : null,
              icon: const Icon(Icons.auto_awesome),
              label: Text(_ai.available
                  ? 'AI 정답·해설 받기 (이용권 1회)'
                  : 'AI 해설은 서버 연결 후 사용할 수 있어요'),
            )
          else ...[
            if (note.confident == false)
              Card(
                color: theme.colorScheme.tertiaryContainer,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('사진이 흐리거나 잘려서 AI가 확신하지 못했어요. '
                      '해설을 확인하고, 필요하면 다시 찍어 주세요.'),
                ),
              ),
            const SizedBox(height: 8),
            Text('정답', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            // 다시 풀기를 위해 정답은 눌러야 보여요.
            InkWell(
              onTap: () => setState(() => _showAnswer = !_showAnswer),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_showAnswer ? note.answer! : '눌러서 정답 보기'),
              ),
            ),
            const SizedBox(height: 16),
            Text('해설', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            if (_showAnswer)
              SelectableText(note.explanation!)
            else
              const Text('정답을 열면 해설도 보여요. 먼저 스스로 풀어 보세요.'),
          ],
          if (_ai.creditsLeft != null) ...[
            const SizedBox(height: 16),
            Text('남은 이용권 ${_ai.creditsLeft}회',
                style: theme.textTheme.labelMedium),
          ],
        ],
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Column(children: [
        CircularProgressIndicator(),
        SizedBox(height: 12),
        Text('과목·단원을 정리하고 해설을 쓰는 중이에요…'),
      ]),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      TextButton(onPressed: onRetry, child: const Text('다시 시도')),
    ]);
  }
}
