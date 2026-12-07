import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'gold.dart';
import 'lang.dart';
import 'math_text.dart';
import 'note_store.dart';
import 'usage_stats.dart';

const _ink = Color(0xFF1A1F26);
const _muted = Color(0xFF5A6370);
const _line = Color(0xFFEEF0F2);
const _gold = Color(0xFF7A5612);
const _ok = Color(0xFF2E7D4F);
const _bad = Color(0xFFD9534F);

/// 오답 1문제의 유사문제 풀기.
/// 기본 3문제(쌍둥이 → 조건 바꾼 문제 → 한 단계 어려운 문제)를 풀고,
/// 하나라도 또 틀리면 쉬운 문제 2개를 더 받아요 (최대 5문제).
class SimilarScreen extends StatefulWidget {
  const SimilarScreen({super.key, required this.note});

  final Note note;

  @override
  State<SimilarScreen> createState() => _SimilarScreenState();
}

class _SimilarScreenState extends State<SimilarScreen> {
  final _store = NoteStore();

  /// 주관식에서 [정답 보기]를 누른 문제 번호.
  final _revealed = <int>{};
  bool _loading = false;
  bool _loadingEasy = false;
  String? _error;

  Note get _note => widget.note;
  List<SimilarProblem> get _core =>
      _note.similar.where((p) => p.kind != 'easier').toList();
  List<SimilarProblem> get _easy =>
      _note.similar.where((p) => p.kind == 'easier').toList();

  @override
  void initState() {
    super.initState();
    if (_core.isEmpty) _fetch(easy: false);
  }

  Future<void> _fetch({required bool easy}) async {
    setState(() {
      _error = null;
      if (easy) {
        _loadingEasy = true;
      } else {
        _loading = true;
      }
    });
    try {
      await AiService.instance.similar(_note, _store, easy: easy);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingEasy = false;
        });
      }
    }
  }

  Future<void> _mark(int index, {int? picked, required bool correct}) async {
    final p = _note.similar[index];
    if (p.correct != null) return;
    setState(() {
      p.picked = picked;
      p.correct = correct;
      _revealed.add(index);
    });
    // 같은 유형 재오답률 계산용 (숫자만 보내요).
    UsageStats.instance.bump(correct ? 'simRight' : 'simWrong');
    await _store.update(_note);
  }

  Future<void> _restart() async {
    setState(() {
      for (final p in _note.similar) {
        p.picked = null;
        p.correct = null;
      }
      _revealed.clear();
    });
    await _store.update(_note);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final core = _core;
    final easy = _easy;
    final coreDone = core.isNotEmpty && core.every((p) => p.correct != null);
    final coreMissed = core.any((p) => p.correct == false);
    final easyDone = easy.isNotEmpty && easy.every((p) => p.correct != null);
    final anyAnswered = _note.similar.any((p) => p.correct != null);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _line)),
              ),
              child: Row(
                children: [
                  GoldOutlineButton(
                    circle: true,
                    icon: Icons.chevron_left,
                    onTap: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t.similarTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: _muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 40),
                children: [
                  _Original(note: _note),
                  if (_loading) _Working(text: t.similarMaking),
                  for (var i = 0; i < _note.similar.length; i++)
                    _ProblemCard(
                      no: i + 1,
                      problem: _note.similar[i],
                      revealed:
                          _revealed.contains(i) ||
                          _note.similar[i].correct != null,
                      onPick: (c) => _mark(
                        i,
                        picked: c,
                        correct: c == _note.similar[i].answerIndex,
                      ),
                      onReveal: () => setState(() => _revealed.add(i)),
                      onSelfMark: (ok) => _mark(i, correct: ok),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _error!,
                            style: const TextStyle(color: _bad, height: 1.5),
                          ),
                          const SizedBox(height: 10),
                          GoldOutlineButton(
                            label: t.similarRetry,
                            onTap: () => _fetch(easy: core.isNotEmpty),
                          ),
                        ],
                      ),
                    ),
                  if (coreDone && !coreMissed && easy.isEmpty)
                    _Banner(text: t.similarAllCorrect, good: true),
                  if (coreDone && coreMissed && easy.isEmpty) ...[
                    _Banner(text: t.similarSomeWrong, good: false),
                    if (_loadingEasy)
                      _Working(text: t.similarMakingEasy)
                    else if (_error == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: GoldOutlineButton(
                            label: t.similarMoreEasy,
                            onTap: () => _fetch(easy: true),
                          ),
                        ),
                      ),
                  ],
                  if (easyDone) _Banner(text: t.similarFinished, good: true),
                  if (anyAnswered)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Center(
                        child: TextButton.icon(
                          onPressed: _restart,
                          icon: const Icon(Icons.replay, size: 18),
                          label: Text(t.similarRestart),
                        ),
                      ),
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

/// 맨 위: 내가 틀린 원래 문제 (짧게).
class _Original extends StatelessWidget {
  const _Original({required this.note});
  final Note note;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6F8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.similarOriginal,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _muted,
            ),
          ),
          const SizedBox(height: 6),
          MathText(
            note.stem ?? note.ocrText,
            style: const TextStyle(fontSize: 14, height: 1.6, color: _ink),
          ),
        ],
      ),
    );
  }
}

class _Working extends StatelessWidget {
  const _Working({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Row(
      children: [
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(text, style: const TextStyle(color: _muted)),
        ),
      ],
    ),
  );
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.good});
  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    width: double.infinity,
    decoration: BoxDecoration(
      color: good ? const Color(0xFFEAF6EE) : const Color(0xFFFBF6E6),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w600,
        color: good ? _ok : _gold,
      ),
    ),
  );
}

/// 유사문제 하나: 종류 / 문제 / 보기(누르면 채점) 또는 [정답 보기] → 맞았어요·틀렸어요 / 풀이.
class _ProblemCard extends StatelessWidget {
  const _ProblemCard({
    required this.no,
    required this.problem,
    required this.revealed,
    required this.onPick,
    required this.onReveal,
    required this.onSelfMark,
  });

  final int no;
  final SimilarProblem problem;
  final bool revealed;
  final ValueChanged<int> onPick;
  final VoidCallback onReveal;
  final ValueChanged<bool> onSelfMark;

  static const _marks = ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧', '⑨', '⑩'];

  String _kind(AppLocalizations t) => switch (problem.kind) {
    'variant' => t.similarKindVariant,
    'harder' => t.similarKindHarder,
    'easier' => t.similarKindEasier,
    _ => t.similarKindTwin,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final p = problem;
    final answered = p.correct != null;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$no. ${_kind(t)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _gold,
                ),
              ),
              const Spacer(),
              if (answered)
                Icon(
                  p.correct! ? Icons.circle_outlined : Icons.close,
                  color: p.correct! ? _ok : _bad,
                  size: 22,
                ),
            ],
          ),
          const SizedBox(height: 8),
          MathText(
            p.stem,
            style: const TextStyle(fontSize: 17, height: 1.8, color: _ink),
          ),
          if (p.multipleChoice) ...[
            const SizedBox(height: 10),
            for (var i = 0; i < p.choices.length; i++)
              _ChoiceTile(
                label:
                    '${i < _marks.length ? _marks[i] : '${i + 1}.'} ${p.choices[i]}',
                state: !answered
                    ? null
                    : i == p.answerIndex
                    ? true
                    : i == p.picked
                    ? false
                    : null,
                onTap: answered ? null : () => onPick(i),
              ),
          ] else if (!revealed) ...[
            const SizedBox(height: 12),
            GoldOutlineButton(label: t.similarShowAnswer, onTap: onReveal),
          ],
          if (revealed || answered) ...[
            if (!p.multipleChoice)
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFFBF6E6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: MathText(
                  p.answer,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: _ink,
                  ),
                ),
              ),
            if (!p.multipleChoice && !answered)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Wrap(
                  spacing: 8,
                  children: [
                    GoldOutlineButton(
                      label: t.similarIGotIt,
                      onTap: () => onSelfMark(true),
                    ),
                    GoldOutlineButton(
                      label: t.similarIMissed,
                      onTap: () => onSelfMark(false),
                    ),
                  ],
                ),
              ),
            if (answered)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  p.correct! ? t.similarCorrect : t.similarWrong,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: p.correct! ? _ok : _bad,
                  ),
                ),
              ),
            if (answered)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6F8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: MathText(
                  p.explanation,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: _ink,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// 객관식 보기 한 줄. [state]: null(보통), true(정답), false(내가 고른 오답).
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.label, required this.state, this.onTap});

  final String label;
  final bool? state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      true => _ok,
      false => _bad,
      null => _line,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Material(
        color: switch (state) {
          true => const Color(0xFFEAF6EE),
          false => const Color(0xFFFCEDEC),
          null => Colors.white,
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color, width: state == null ? 1 : 1.6),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: MathText(
              label,
              style: const TextStyle(fontSize: 15, height: 1.6, color: _ink),
            ),
          ),
        ),
      ),
    );
  }
}
