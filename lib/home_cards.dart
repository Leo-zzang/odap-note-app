part of 'class_screen.dart';

// ───────────────────────── 역할별 첫 화면 카드 ─────────────────────────
// 바다 배경 위에 흰 카드를 올려요. 각자 가장 많이 하는 일이 한눈에 보이게.
// 학생: 오늘 복습할 문제 3개 + 숙제 마감
// 선생님: 오늘 챙길 학생 + 내 반 + [숙제 내기]
// 학부모: 자녀의 이번 주 오답·복습·숙제 제출률 + 최근 7일 그래프

/// 바다 배경 위의 흰 카드 (제목 + 내용).
class HomeCard extends StatelessWidget {
  const HomeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.action,
  });
  final IconData icon;
  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
    decoration: BoxDecoration(
      color: const Color(0xF2FFFFFF),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: gold),
      boxShadow: const [
        BoxShadow(
          color: Color(0x2608283C),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: goldOnWhite),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
            ),
            ?action,
          ],
        ),
        const SizedBox(height: 4),
        child,
      ],
    ),
  );
}

class _CardNote extends StatelessWidget {
  const _CardNote(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      text,
      style: const TextStyle(fontSize: 14, height: 1.5, color: _muted),
    ),
  );
}

class _CardLoading extends StatelessWidget {
  const _CardLoading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Center(
      child: SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );
}

/// 선생님·학부모 기능은 프리미엄일 때만: 카드 안에 안내 + [요금제 보기].
class _PaidCard extends StatelessWidget {
  const _PaidCard({required this.teacher});
  final bool teacher;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HomeCard(
      icon: Icons.workspace_premium_outlined,
      title: teacher ? t.teacherPaidTitle : t.parentPaidTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardNote(teacher ? t.teacherPaidBody : t.parentPaidBody),
          GoldOutlineButton(
            label: t.similarSeePlans,
            onTap: () => showPlanSheet(context),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

// ───────────── 학생 ─────────────

/// 학생 첫 화면 카드: 오늘 복습할 문제 3개 + (반에 들어갔으면) 숙제 마감.
class StudentHomeCards extends StatefulWidget {
  const StudentHomeCards({super.key, required this.onOpenFolder});

  /// 폴더 열기 (null이면 정리 전 문제들).
  final Future<void> Function(String? folder) onOpenFolder;

  @override
  State<StudentHomeCards> createState() => _StudentHomeCardsState();
}

class _StudentHomeCardsState extends State<StudentHomeCards> {
  final _store = NoteStore();
  final _svc = ClassService.instance;
  List<Note>? _review;
  List<Homework>? _homework;

  @override
  void initState() {
    super.initState();
    notesChanged.addListener(_loadNotes);
    _svc.joined.addListener(_loadHomework);
    _loadNotes();
    _loadHomework();
  }

  @override
  void dispose() {
    notesChanged.removeListener(_loadNotes);
    _svc.joined.removeListener(_loadHomework);
    super.dispose();
  }

  /// 아직 복습 안 한 문제 중 오래된 것부터 3개.
  Future<void> _loadNotes() async {
    final notes = await _store.load();
    final todo = notes.where((n) => !n.reviewed).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (mounted) setState(() => _review = todo.take(3).toList());
  }

  /// 아직 안 낸 숙제를 마감이 가까운 순서로.
  Future<void> _loadHomework() async {
    if (_svc.joined.value.isEmpty) {
      if (mounted) setState(() => _homework = null);
      return;
    }
    try {
      final list = await _svc.myHomework();
      final todo = list.where((h) => h.submittedAt == null).toList()
        ..sort((a, b) {
          final x = a.dueAt, y = b.dueAt;
          if (x == null && y == null) return 0;
          if (x == null) return 1;
          if (y == null) return -1;
          return x.compareTo(y);
        });
      if (mounted) setState(() => _homework = todo.take(3).toList());
    } catch (_) {
      if (mounted) setState(() => _homework = const []);
    }
  }

  String _noteTitle(BuildContext context, Note n) {
    final t = context.l10n;
    if (!n.isOrganized) return t.unsorted;
    return [n.subject, n.unit].whereType<String>().join(' · ');
  }

  String _noteSubtitle(BuildContext context, Note n) {
    final text = (n.stem ?? n.ocrText).replaceAll(RegExp(r'\s+'), ' ').trim();
    final short = text.length > 40 ? '${text.substring(0, 40)}…' : text;
    return [
      context.l10n.savedOn(_day(n.createdAt)),
      short,
    ].where((s) => s.isNotEmpty).join(' · ');
  }

  String _due(BuildContext context, Homework h) {
    final t = context.l10n;
    final due = h.dueAt;
    if (due == null) return t.hwNoDue;
    if (h.overdue) return t.hwOverdue;
    final now = DateTime.now();
    final days = DateTime(
      due.year,
      due.month,
      due.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    return days <= 0 ? t.homeDueToday : t.homeDueIn(days);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final review = _review;
    final homework = _homework;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeCard(
          icon: Icons.replay_outlined,
          title: t.homeReviewToday,
          child: review == null
              ? const _CardLoading()
              : review.isEmpty
              ? _CardNote(t.homeReviewEmpty)
              : Column(
                  children: [
                    for (final n in review)
                      _Row(
                        icon: Icons.edit_note_outlined,
                        title: _noteTitle(context, n),
                        subtitle: _noteSubtitle(context, n),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: _muted,
                        ),
                        onTap: () => widget.onOpenFolder(n.folder),
                      ),
                  ],
                ),
        ),
        if (homework != null)
          HomeCard(
            icon: Icons.assignment_outlined,
            title: t.homeHomeworkDue,
            child: homework.isEmpty
                ? _CardNote(t.homeHomeworkNone)
                : Column(
                    children: [
                      for (final h in homework)
                        _Row(
                          icon: Icons.assignment_late_outlined,
                          title: h.title,
                          subtitle: h.className ?? '',
                          trailing: Text(
                            _due(context, h),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: h.overdue ? _warn : _goldText,
                            ),
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    HomeworkSubmitScreen(homework: h),
                              ),
                            );
                            await _loadHomework();
                          },
                        ),
                    ],
                  ),
          ),
      ],
    );
  }
}

// ───────────── 선생님 ─────────────

/// 선생님 첫 화면 카드: 오늘 챙길 학생 → 내 반 목록 → [숙제 내기].
class TeacherHomeCards extends StatefulWidget {
  const TeacherHomeCards({super.key});

  @override
  State<TeacherHomeCards> createState() => _TeacherHomeCardsState();
}

class _TeacherHomeCardsState extends State<TeacherHomeCards> {
  final _svc = ClassService.instance;
  List<ClassInfo>? _classes;
  List<CareStudent>? _care;
  String? _error;

  @override
  void initState() {
    super.initState();
    Plan.instance.premium.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    Plan.instance.premium.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (!Plan.instance.premium.value) return;
    setState(() => _error = null);
    try {
      final classes = await _svc.teacherClasses();
      if (mounted) setState(() => _classes = classes);
      final care = await _svc.teacherToday(classes);
      if (mounted) setState(() => _care = care);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _openHub() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ClassHubScreen(teacher: true)),
    );
    await _load();
  }

  Future<void> _openClass(ClassInfo c) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TeacherClassScreen(classInfo: c)),
    );
    await _load();
  }

  Future<void> _openStudent(CareStudent s) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherStudentScreen(
          classId: s.classId,
          student: StudentSummary(
            uid: s.uid,
            name: s.name,
            shared: 0,
            reviewed: 0,
            neglected: s.neglected,
          ),
        ),
      ),
    );
    await _load();
  }

  /// [숙제 내기]: 반이 여러 개면 먼저 반을 골라요.
  Future<void> _addHomework() async {
    final classes = _classes ?? const <ClassInfo>[];
    final t = context.l10n;
    if (classes.isEmpty) {
      await _openHub();
      return;
    }
    var c = classes.first;
    if (classes.length > 1) {
      final picked = await showModalBottomSheet<ClassInfo>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  t.homePickClass,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final x in classes)
                ListTile(
                  leading: const Icon(Icons.groups_outlined),
                  title: Text(x.name),
                  subtitle: Text(t.studentCount(x.studentCount)),
                  onTap: () => Navigator.pop(context, x),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
      if (picked == null) return;
      c = picked;
    }
    if (!mounted) return;
    final made = await _homeworkDialog(context);
    if (made == null) return;
    try {
      await _svc.addHomework(c.id, made.$1, made.$2, made.$3);
      if (mounted) _toast(context, t.hwAdded);
    } catch (e) {
      if (mounted) _toast(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return ValueListenableBuilder<bool>(
      valueListenable: Plan.instance.premium,
      builder: (context, premium, _) {
        if (!premium) return const _PaidCard(teacher: true);
        if (_error != null) {
          return HomeCard(
            icon: Icons.cloud_off_outlined,
            title: t.teacherHomeButton,
            child: _ErrorView(message: _error!, onRetry: _load),
          );
        }
        final classes = _classes;
        final care = _care;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeCard(
              icon: Icons.priority_high_rounded,
              title: t.homeCareToday,
              child: care == null
                  ? const _CardLoading()
                  : care.isEmpty
                  ? _CardNote(t.homeCareNone)
                  : Column(
                      children: [
                        for (final s in care.take(5))
                          _Row(
                            icon: Icons.person_outline,
                            title: s.name,
                            subtitle: s.className,
                            warning: [
                              if (s.missing > 0) t.homeCareMissing(s.missing),
                              if (s.neglected > 0)
                                t.neglectedCount(s.neglected),
                            ].join(' · '),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: _muted,
                            ),
                            onTap: () => _openStudent(s),
                          ),
                      ],
                    ),
            ),
            HomeCard(
              icon: Icons.groups_outlined,
              title: t.teacherHomeButton,
              action: TextButton(
                onPressed: _openHub,
                child: Text(t.createClass),
              ),
              child: classes == null
                  ? const _CardLoading()
                  : classes.isEmpty
                  ? _CardNote(t.homeNoClasses)
                  : Column(
                      children: [
                        for (final c in classes)
                          _Row(
                            icon: Icons.class_outlined,
                            title: c.name,
                            subtitle: [
                              if (c.subject.isNotEmpty) c.subject,
                              t.studentCount(c.studentCount),
                            ].join(' · '),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: _muted,
                            ),
                            onTap: () => _openClass(c),
                          ),
                      ],
                    ),
            ),
            if (classes != null && classes.isNotEmpty)
              GoldLabelButton(
                icon: Icons.assignment_add,
                label: t.addHomework,
                onTap: _addHomework,
              ),
          ],
        );
      },
    );
  }
}

// ───────────── 학부모 ─────────────

/// 학부모 첫 화면 카드: 자녀마다 이번 주 숫자 3개 + 최근 7일 그래프.
class ParentHomeCards extends StatefulWidget {
  const ParentHomeCards({super.key});

  @override
  State<ParentHomeCards> createState() => _ParentHomeCardsState();
}

class _ParentHomeCardsState extends State<ParentHomeCards> {
  final _svc = ClassService.instance;
  List<ChildSummary>? _children;
  String? _error;

  @override
  void initState() {
    super.initState();
    Plan.instance.premium.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    Plan.instance.premium.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (!Plan.instance.premium.value) return;
    setState(() => _error = null);
    try {
      final c = await _svc.myChildren();
      if (mounted) setState(() => _children = c);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _openParent() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ParentScreen()),
    );
    await _load();
  }

  Future<void> _openChild(ChildSummary c) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherStudentScreen(
          classId: null,
          student: StudentSummary(
            uid: c.uid,
            name: c.name,
            shared: c.total,
            reviewed: c.reviewed,
            neglected: c.neglected,
          ),
        ),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return ValueListenableBuilder<bool>(
      valueListenable: Plan.instance.premium,
      builder: (context, premium, _) {
        if (!premium) return const _PaidCard(teacher: false);
        if (_error != null) {
          return HomeCard(
            icon: Icons.cloud_off_outlined,
            title: t.parentHomeButton,
            child: _ErrorView(message: _error!, onRetry: _load),
          );
        }
        final children = _children;
        if (children == null) {
          return HomeCard(
            icon: Icons.family_restroom,
            title: t.parentHomeButton,
            child: const _CardLoading(),
          );
        }
        if (children.isEmpty) {
          return HomeCard(
            icon: Icons.family_restroom,
            title: t.parentHomeButton,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CardNote('${t.noChildren}\n${t.parentIntro}'),
                GoldOutlineButton(label: t.linkChild, onTap: _openParent),
                const SizedBox(height: 6),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final c in children)
              HomeCard(
                icon: Icons.face_outlined,
                title: c.name,
                action: TextButton(
                  onPressed: () => _openChild(c),
                  child: Text(t.homeSeeAll),
                ),
                child: _ChildWeek(child: c),
              ),
            Center(
              child: TextButton.icon(
                onPressed: _openParent,
                icon: const Icon(
                  Icons.person_add_alt,
                  color: Colors.white,
                  shadows: textShadow,
                ),
                label: Text(
                  t.linkChild,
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
        );
      },
    );
  }
}

/// 자녀 한 명의 이번 주: 큰 숫자 3개 + 최근 7일 막대그래프.
class _ChildWeek extends StatelessWidget {
  const _ChildWeek({required this.child});
  final ChildSummary child;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final c = child;
    final rate = c.hwTotal == 0
        ? '-'
        : '${(c.hwSubmitted * 100 / c.hwTotal).round()}%';
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Stat(value: '${c.thisWeek}', label: t.homeWeekWrong),
              _Stat(
                value: '${c.reviewedThisWeek ?? '-'}',
                label: t.homeWeekReviewed,
                color: _ok,
              ),
              _Stat(value: rate, label: t.homeHwRate),
            ],
          ),
          if (c.days.length == 7) ...[
            const SizedBox(height: 16),
            Text(
              t.homeLast7Days,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _muted,
              ),
            ),
            const SizedBox(height: 8),
            _WeekBars(days: c.days),
          ],
          if (c.neglected > 0) ...[
            const SizedBox(height: 10),
            Text(
              t.neglectedCount(c.neglected),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _warn,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.color = _ink});
  final String value, label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: _muted),
        ),
      ],
    ),
  );
}

/// 최근 7일 막대 (왼쪽 6일 전 → 오른쪽 오늘). 막대 위에 숫자.
class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.days});
  final List<int> days;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final top = days.fold<int>(1, (a, b) => b > a ? b : a);
    final now = DateTime.now();
    const barMax = 64.0;
    return Semantics(
      label: '${t.homeLast7Days}: ${days.join(', ')}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      days[i] > 0 ? '${days[i]}' : '',
                      style: const TextStyle(fontSize: 11, color: _muted),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      height: days[i] == 0 ? 3 : 6 + barMax * days[i] / top,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: i == 6 ? goldOnWhite : const Color(0xFFE9DDB8),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      i == 6
                          ? t.homeToday
                          : '${now.subtract(Duration(days: 6 - i)).day}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: i == 6 ? FontWeight.w800 : FontWeight.w500,
                        color: i == 6 ? _goldText : _muted,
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
