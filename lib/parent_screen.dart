part of 'class_screen.dart';

// ───────────────────────── 학부모 ─────────────────────────

/// 학부모 첫 화면 [자녀 오답]: 연결한 자녀 목록 (오답 수·복습 완료·오래 방치·이번 주).
class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  final _svc = ClassService.instance;
  List<ChildSummary>? _children;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final c = await _svc.myChildren();
      if (mounted) setState(() => _children = c);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _link() async {
    final t = context.l10n;
    final r = await _twoFieldDialog(
      context,
      title: t.linkChild,
      label1: t.parentCodeLabel,
      label2: t.childNameLabel,
      ok: t.linkChild,
      digits1: true,
    );
    if (r == null) return;
    setState(() => _busy = true);
    try {
      final name = await _svc.linkChild(r.$1, r.$2);
      if (mounted) _toast(context, t.linkedChild(name));
      await _load();
    } catch (e) {
      if (mounted) _toast(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(ChildSummary c) async {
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
    final children = _children;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: t.parentHomeButton,
              trailing: _busy
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 40),
                  children: [
                    Text(
                      t.parentIntro,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: _muted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GoldOutlineButton(
                        label: t.linkChild,
                        onTap: _link,
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (_error != null)
                      _ErrorView(message: _error!, onRetry: _load)
                    else if (children == null)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (children.isEmpty)
                      Text(t.noChildren, style: const TextStyle(color: _muted)),
                    for (final c in children ?? const <ChildSummary>[])
                      _Row(
                        icon: Icons.face_outlined,
                        title: c.name,
                        subtitle: [
                          t.childStats(c.total, c.reviewed),
                          t.thisWeek(c.thisWeek),
                        ].join(' · '),
                        warning: c.neglected > 0
                            ? t.neglectedCount(c.neglected)
                            : null,
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: _muted,
                        ),
                        onTap: () => _open(c),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
