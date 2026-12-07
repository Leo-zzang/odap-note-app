import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'class_service.dart';
import 'gold.dart';
import 'lang.dart';
import 'role.dart';
import 'usage_stats.dart';

const _ink = Color(0xFF1A1F26);
const _muted = Color(0xFF5A6370);
const _line = Color(0xFFEEF0F2);
const _ok = Color(0xFF2E7D4F);

String _num(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// 선생님: 내 반 학생들의 사용 통계와 설문 결과 (합계·평균만).
/// 창업지원·학교·학원 제안서에 붙일 요약 글을 복사할 수 있어요.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.classes});
  final List<ClassInfo> classes;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  String? _classId;
  int _weeks = 8;
  ClassStats? _stats;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final s = await UsageStats.instance.classStats(
        classId: _classId,
        weeks: _weeks,
      );
      if (mounted) setState(() => _stats = s);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _day(DateTime d) =>
      '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';

  String _roleName(BuildContext context, String r) => AppRole.label(context, r);

  /// 신청서에 붙여 넣을 요약 글.
  String _summary(BuildContext context, ClassStats s) {
    final t = context.l10n;
    final lines = <String>[
      t.statsSummaryHeader(_day(s.since), s.weeks, s.students),
      if (!s.tooSmall) ...[
        '- ${t.statsActive}: ${t.statsActiveValue(s.everActive, s.students)}',
        '- ${t.statsWeeklyActive}: ${_num(s.avgWeeklyActive)}',
        '- ${t.statsOpens}: ${_num(s.opensPerStudentWeek)}',
        '- ${t.statsDays}: ${_num(s.daysPerStudentWeek)}',
        '- ${t.statsAdded}: ${s.added}',
        '- ${t.statsReviewed}: ${s.reviewed}',
        if (s.repeatRateFirst != null && s.repeatRateLast != null)
          '- ${t.statsRepeat}: ${t.statsRepeatChange(_num(s.repeatRateFirst!), _num(s.repeatRateLast!))}'
        else if (s.repeatRateAll != null)
          '- ${t.statsRepeat}: ${_num(s.repeatRateAll!)}%',
      ],
      if (s.hwPct != null)
        '- ${t.statsHomework}: ${s.hwPct}% (${t.statsHomeworkLine(s.hwCount, s.hwSubmitted, s.hwExpected)})',
      for (final v in s.surveys)
        '- ${t.statsSurvey} (${_roleName(context, v.role)}): ${t.statsSurveyLine(v.count, _num(v.satisfactionAvg ?? 0), v.wantAgainPct ?? 0)}'
            '${v.helpedAvg != null ? ' · ${t.statsHelpedLine(_num(v.helpedAvg!))}' : ''}',
      if (s.quotes.isNotEmpty) ...[
        '',
        '${t.statsQuotes}:',
        for (final (r, text, _) in s.quotes)
          '"$text" (${_roleName(context, r)})',
      ],
    ];
    return lines.join('\n');
  }

  Future<void> _copy(ClassStats s) async {
    await Clipboard.setData(ClipboardData(text: _summary(context, s)));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.statsCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final s = _stats;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(22, 12, 12, 12),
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
                      t.statsButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                  if (s != null)
                    TextButton.icon(
                      onPressed: () => _copy(s),
                      icon: const Icon(Icons.copy, size: 18),
                      label: Text(t.statsCopy),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 40),
                  children: [
                    Text(
                      t.statsIntro,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: _muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _filters(context),
                    const SizedBox(height: 8),
                    if (_loading && s == null)
                      const Padding(
                        padding: EdgeInsets.all(30),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            Text(_error!, textAlign: TextAlign.center),
                            TextButton(
                              onPressed: _load,
                              child: Text(t.refresh),
                            ),
                          ],
                        ),
                      )
                    else if (s != null)
                      ..._body(context, s),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filters(BuildContext context) {
    final t = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (widget.classes.length > 1)
          DropdownButton<String?>(
            value: _classId,
            items: [
              DropdownMenuItem(value: null, child: Text(t.statsAllClasses)),
              for (final c in widget.classes)
                DropdownMenuItem(value: c.id, child: Text(c.name)),
            ],
            onChanged: (v) {
              _classId = v;
              _load();
            },
          ),
        for (final w in const [4, 8, 12])
          ChoiceChip(
            label: Text(t.statsWeeks(w)),
            selected: _weeks == w,
            onSelected: (_) {
              _weeks = w;
              _load();
            },
          ),
      ],
    );
  }

  List<Widget> _body(BuildContext context, ClassStats s) {
    final t = context.l10n;
    final first = s.repeatRateFirst;
    final last = s.repeatRateLast;
    return [
      if (s.tooSmall)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            t.statsTooSmall(s.minGroup),
            style: const TextStyle(color: _muted),
          ),
        )
      else ...[
        _Tile(
          label: t.statsActive,
          value: t.statsActiveValue(s.everActive, s.students),
        ),
        _Tile(label: t.statsWeeklyActive, value: _num(s.avgWeeklyActive)),
        _Tile(label: t.statsOpens, value: _num(s.opensPerStudentWeek)),
        _Tile(label: t.statsDays, value: _num(s.daysPerStudentWeek)),
        _Tile(label: t.statsAdded, value: '${s.added}'),
        _Tile(label: t.statsReviewed, value: '${s.reviewed}'),
        _Tile(
          label: t.statsRepeat,
          value: s.repeatRateAll == null ? '—' : '${_num(s.repeatRateAll!)}%',
          detail: first != null && last != null
              ? t.statsRepeatChange(_num(first), _num(last))
              : null,
          good: first != null && last != null && last < first,
          hint: t.statsRepeatHint,
        ),
      ],
      _Tile(
        label: t.statsHomework,
        value: s.hwPct == null ? '—' : '${s.hwPct}%',
        detail: s.hwCount > 0
            ? t.statsHomeworkLine(s.hwCount, s.hwSubmitted, s.hwExpected)
            : null,
      ),
      const SizedBox(height: 22),
      _title(t.statsSurvey),
      if (s.surveys.isEmpty)
        Text(t.statsNoSurvey, style: const TextStyle(color: _muted))
      else
        for (final v in s.surveys)
          _Tile(
            label: _roleName(context, v.role),
            value: '${_num(v.satisfactionAvg ?? 0)}/5',
            detail: [
              t.statsSurveyLine(
                v.count,
                _num(v.satisfactionAvg ?? 0),
                v.wantAgainPct ?? 0,
              ),
              if (v.helpedAvg != null) t.statsHelpedLine(_num(v.helpedAvg!)),
            ].join(' · '),
          ),
      if (s.quotes.isNotEmpty) ...[
        const SizedBox(height: 18),
        _title(t.statsQuotes),
        for (final (r, text, sat) in s.quotes)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F4EC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"$text"',
                  style: const TextStyle(fontSize: 15, color: _ink),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_roleName(context, r)} · ${'★' * sat}',
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
          ),
      ],
      if (s.series.isNotEmpty) ...[
        const SizedBox(height: 18),
        _title(t.statsWeekly),
        _weekTable(context, s.series),
      ],
    ];
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: _muted,
      ),
    ),
  );

  Widget _weekTable(BuildContext context, List<WeekStats> weeks) {
    final t = context.l10n;
    TableRow row(List<String> cells, {bool head = false}) => TableRow(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      children: [
        for (final c in cells)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            child: Text(
              c,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: head ? FontWeight.w700 : FontWeight.w400,
                color: head ? _muted : _ink,
              ),
            ),
          ),
      ],
    );
    return Table(
      columnWidths: const {0: FlexColumnWidth(1.3)},
      children: [
        row([
          t.statsColWeek,
          t.statsColActive,
          t.statsColOpens,
          t.statsColAdded,
          t.statsColReviewed,
          t.statsColRepeat,
        ], head: true),
        for (final w in weeks)
          row([
            w.week.length >= 10
                ? w.week.substring(5).replaceAll('-', '/')
                : w.week,
            '${w.active}',
            '${w.opens}',
            '${w.added}',
            '${w.reviewed}',
            w.repeatRate == null ? '—' : '${w.repeatRate!.round()}%',
          ]),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    this.detail,
    this.hint,
    this.good = false,
  });
  final String label, value;
  final String? detail, hint;
  final bool good;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: _line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 15, color: _ink),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ],
        ),
        if (detail != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              detail!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: good ? FontWeight.w700 : FontWeight.w400,
                color: good ? _ok : _muted,
              ),
            ),
          ),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              hint!,
              style: const TextStyle(fontSize: 12, color: _muted),
            ),
          ),
      ],
    ),
  );
}
