import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'gold.dart';
import 'lang.dart';
import 'role.dart';
import 'usage_stats.dart';

const _ink = Color(0xFF1A1F26);
const _muted = Color(0xFF5A6370);

/// 첫 화면을 감싸요. 2주쯤 쓴 사람에게 한 번 짧은 설문을 띄워요.
class SurveyPrompter extends StatefulWidget {
  const SurveyPrompter({super.key, required this.child});
  final Widget child;

  @override
  State<SurveyPrompter> createState() => _SurveyPrompterState();
}

class _SurveyPrompterState extends State<SurveyPrompter> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // 앱이 켜지고 첫 화면이 자리 잡은 뒤에 물어봐요.
    if (UsageStats.instance.shouldAskSurvey) {
      _timer = Timer(const Duration(seconds: 3), _maybeAsk);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _maybeAsk() async {
    if (!mounted) return;
    final stats = UsageStats.instance;
    if (!stats.shouldAskSurvey) return;
    await stats.checkSurveyOnServer();
    if (!mounted || !stats.shouldAskSurvey) return;
    // 다른 화면(카메라 등)을 보고 있으면 묻지 않아요.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    await stats.markSurveyAsked();
    if (mounted) await showSurveySheet(context);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// 짧은 설문: 만족도(1~5), 계속 쓰고 싶은지, 도움이 됐는지(1~5), 한 줄 후기, 이름 없이 소개 동의.
Future<void> showSurveySheet(BuildContext context) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => const _SurveyForm(),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.surveyThanks)));
  }
}

class _SurveyForm extends StatefulWidget {
  const _SurveyForm();

  @override
  State<_SurveyForm> createState() => _SurveyFormState();
}

class _SurveyFormState extends State<_SurveyForm> {
  int? _satisfaction;
  bool? _wantAgain;
  int? _helped;
  bool _quoteOk = true;
  final _review = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await UsageStats.instance.submitSurvey(
        satisfaction: _satisfaction!,
        wantAgain: _wantAgain!,
        helped: _helped,
        review: _review.text.trim(),
        quoteOk: _quoteOk,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: _ink,
      ),
    ),
  );

  Widget _stars(int? value, ValueChanged<int> onPick) => Row(
    children: [
      for (var i = 1; i <= 5; i++)
        IconButton(
          tooltip: '$i/5',
          onPressed: () => onPick(i),
          icon: Icon(
            value != null && i <= value ? Icons.star : Icons.star_border,
            color: goldOnWhite,
            size: 34,
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final helpedQ = switch (AppRole.role.value) {
      AppRole.teacher => t.surveyHelpedTeacher,
      AppRole.parent => t.surveyHelpedParent,
      _ => t.surveyHelpedStudent,
    };
    final ready = _satisfaction != null && _wantAgain != null && !_busy;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.surveyTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(t.surveyIntro, style: const TextStyle(color: _muted)),
              _label(t.surveySatisfaction),
              _stars(_satisfaction, (v) => setState(() => _satisfaction = v)),
              _label(t.surveyWantAgain),
              Wrap(
                spacing: 10,
                children: [
                  ChoiceChip(
                    label: Text(t.surveyYes),
                    selected: _wantAgain == true,
                    onSelected: (_) => setState(() => _wantAgain = true),
                  ),
                  ChoiceChip(
                    label: Text(t.surveyNo),
                    selected: _wantAgain == false,
                    onSelected: (_) => setState(() => _wantAgain = false),
                  ),
                ],
              ),
              _label(helpedQ),
              _stars(_helped, (v) => setState(() => _helped = v)),
              _label(t.surveyReview),
              TextField(
                controller: _review,
                maxLength: 200,
                maxLines: 2,
                minLines: 1,
                decoration: InputDecoration(
                  hintText: t.surveyReviewHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _quoteOk,
                onChanged: (v) => setState(() => _quoteOk = v ?? false),
                title: Text(
                  t.surveyQuoteOk,
                  style: const TextStyle(fontSize: 13, color: _muted),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFD9534F)),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(t.later),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: ready ? _send : null,
                    child: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(t.surveySend),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
