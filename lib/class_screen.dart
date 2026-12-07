import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'capture_screen.dart';
import 'class_service.dart';
import 'gold.dart';
import 'lang.dart';
import 'math_text.dart';
import 'move_folder_sheet.dart';
import 'note_store.dart';
import 'plan.dart';
import 'plan_sheet.dart';
import 'silent_camera_screen.dart';

part 'home_cards.dart';
part 'homework_screen.dart';
part 'parent_screen.dart';

const _ink = Color(0xFF1A1F26);
const _muted = Color(0xFF5A6370);
const _line = Color(0xFFEEF0F2);
const _goldText = Color(0xFF7A5612);
const _ok = Color(0xFF2E7D4F);
const _warn = Color(0xFFD9534F);

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

String _day(DateTime? d) => d == null
    ? ''
    : '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';

/// 흰 화면 위쪽 줄: 뒤로 버튼 + 제목 (+ 오른쪽 메뉴).
class _Header extends StatelessWidget {
  const _Header({required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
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
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// 확인 창 (예/아니오).
Future<bool> _confirm(BuildContext context, String body, String yes) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(yes, style: const TextStyle(color: _warn)),
        ),
      ],
    ),
  );
  return ok == true;
}

/// 칸 두세 개짜리 입력 창. 앞의 두 칸을 채워야 [ok]를 누를 수 있어요.
/// [label3]이 있으면 비워 둬도 되는 세 번째 칸(과목)이 생겨요.
Future<(String, String, String)?> _twoFieldDialog(
  BuildContext context, {
  required String title,
  required String label1,
  required String label2,
  required String ok,
  String initial2 = '',
  bool digits1 = false,
  String? label3,
  String? help3,
}) {
  final a = TextEditingController();
  final b = TextEditingController(text: initial2);
  final c = TextEditingController();
  return showDialog<(String, String, String)>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final ready =
            a.text.trim().isNotEmpty &&
            b.text.trim().isNotEmpty &&
            (!digits1 || a.text.trim().length == 6);
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: a,
                autofocus: true,
                keyboardType: digits1 ? TextInputType.number : null,
                maxLength: digits1 ? 6 : 40,
                inputFormatters: digits1
                    ? [FilteringTextInputFormatter.digitsOnly]
                    : null,
                decoration: InputDecoration(labelText: label1, counterText: ''),
                style: digits1
                    ? const TextStyle(fontSize: 22, letterSpacing: 6)
                    : null,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: b,
                maxLength: 30,
                decoration: InputDecoration(labelText: label2, counterText: ''),
                onChanged: (_) => setState(() {}),
              ),
              if (label3 != null) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: c,
                  maxLength: 30,
                  decoration: InputDecoration(
                    labelText: label3,
                    helperText: help3,
                    helperMaxLines: 3,
                    counterText: '',
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: ready
                  ? () => Navigator.pop(context, (
                      a.text.trim(),
                      b.text.trim(),
                      c.text.trim(),
                    ))
                  : null,
              child: Text(ok),
            ),
          ],
        );
      },
    ),
  );
}

// ───────────────────────── 반 (학생 / 선생님 모드) ─────────────────────────

/// 첫 화면 [반] 버튼: 위쪽 탭으로 학생 / 선생님 모드를 골라요.
/// 학생: [반] (숙제, 반 참여, 부모님 연결) / 선생님: [내 반] (반 만들기·관리).
class ClassHubScreen extends StatefulWidget {
  const ClassHubScreen({super.key, required this.teacher});
  final bool teacher;

  @override
  State<ClassHubScreen> createState() => _ClassHubScreenState();
}

class _ClassHubScreenState extends State<ClassHubScreen> {
  final _svc = ClassService.instance;
  final _store = NoteStore();
  List<ClassInfo>? _teaching;
  List<Homework>? _homework;
  String? _parentCode;
  int _sharedCount = 0;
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
      if (widget.teacher) {
        final teaching = await _svc.teacherClasses();
        if (mounted) setState(() => _teaching = teaching);
        return;
      }
      final notes = await _store.load();
      _sharedCount = notes.where((n) => n.sharedWithTeacher).length;
      await _svc.refreshStudent();
      final hw = await _svc.myHomework();
      if (mounted) setState(() => _homework = hw);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _run(Future<void> Function() job) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await job();
    } catch (e) {
      if (mounted) _toast(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    final t = context.l10n;
    final r = await _twoFieldDialog(
      context,
      title: t.joinClassButton,
      label1: t.joinCodeLabel,
      label2: t.myNameLabel,
      ok: t.join,
      initial2: _svc.studentName,
      digits1: true,
    );
    if (r == null) return;
    await _run(() async {
      final c = await _svc.join(r.$1, r.$2);
      if (mounted) _toast(context, t.joinedClass(c.name));
    });
  }

  Future<void> _leave(ClassInfo c) async {
    final t = context.l10n;
    if (!await _confirm(context, t.leaveClassConfirm(c.name), t.leaveClass)) {
      return;
    }
    await _run(() => _svc.leave(c.id));
  }

  Future<void> _create() async {
    final t = context.l10n;
    final r = await _twoFieldDialog(
      context,
      title: t.createClass,
      label1: t.classNameLabel,
      label2: t.teacherNameLabel,
      ok: t.create,
      initial2: _svc.teacherName,
      label3: t.classSubjectLabel,
      help3: t.classSubjectHelp,
    );
    if (r == null) return;
    await _run(() async {
      final c = await _svc.createClass(r.$1, r.$2, r.$3);
      if (!mounted) return;
      _toast(context, t.classCreated(c.name, c.code ?? ''));
      await _load();
      if (mounted) await _openClass(c);
    });
  }

  Future<void> _makeParentCode() async {
    await _run(() async {
      final code = await _svc.createParentCode();
      if (mounted) setState(() => _parentCode = code);
    });
  }

  Future<void> _unlinkParents() async {
    final t = context.l10n;
    if (!await _confirm(context, t.unlinkParentsConfirm, t.unlinkParents)) {
      return;
    }
    await _run(() => _svc.unlinkParents());
  }

  /// [오답 찍어 선생님께 보내기]: 반을 고르고 → 찍고 → 저장 → 그 반 과목으로 정리 → 공유.
  Future<void> _sendWrongAnswer(List<ClassInfo> joined) async {
    final t = context.l10n;
    ClassInfo? cls = joined.length == 1 ? joined.first : null;
    cls ??= await showModalBottomSheet<ClassInfo>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                t.sendToWhichClass,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final c in joined)
              ListTile(
                leading: const Icon(Icons.groups_outlined),
                title: Text(c.name),
                subtitle: Text(
                  [
                    t.teacherOf(c.teacherName),
                    c.subject.isEmpty ? t.allSubjects : c.subject,
                  ].join(' · '),
                ),
                onTap: () => Navigator.pop(context, c),
              ),
          ],
        ),
      ),
    );
    if (cls == null || !mounted) return;
    final note = await captureNote(context);
    if (note == null || !mounted) return;
    await _run(() async {
      await _fileForClass(note, cls!);
      final to = await _svc.share(note, _store);
      if (!mounted) return;
      final names = to
          .map((c) => t.teacherOf(c.teacherName))
          .toSet()
          .join(', ');
      _toast(context, names.isEmpty ? t.sharedDone : t.sharedTo(names));
      await _load();
    });
  }

  /// 반 과목 폴더에 넣어요. 프리미엄이면 AI가 먼저 정리하고, 과목이 반과 다르면 반 과목으로 맞춰요.
  Future<void> _fileForClass(Note note, ClassInfo cls) async {
    if (Plan.instance.premium.value && AiService.instance.available) {
      try {
        await AiService.instance.analyze(note, _store);
      } catch (_) {}
    }
    String norm(String? v) =>
        (v ?? '').replaceAll(RegExp(r'\s+'), '').toLowerCase();
    final want = norm(cls.subject);
    final have = norm(note.subject);
    final matches = want.isEmpty
        ? have.isNotEmpty
        : have.isNotEmpty && (have.contains(want) || want.contains(have));
    if (matches) return;
    var subject = cls.subject;
    String? level;
    if (subject.isEmpty) {
      // 모든 과목 반이면 과목을 물어봐요.
      final folders = await _store.folders();
      if (!mounted) return;
      final t = context.l10n;
      final picked = await pickFolder(
        context,
        folders: folders,
        title: t.askSubjectTitle,
      );
      if (picked == null) throw t.savedPickSubjectLater;
      (level, subject) = picked;
    } else {
      for (final (l, s) in await _store.folders()) {
        if (norm(s) == want) level = l;
      }
    }
    note
      ..subject = subject
      ..level = level ?? note.level ?? AppLang.t.levelOther;
    await _store.update(note);
  }

  Future<void> _openHomework(Homework h) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HomeworkSubmitScreen(homework: h)),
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

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return DefaultTabController(
      length: 1,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              _Header(
                title: widget.teacher ? t.teacherHomeButton : t.classButton,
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
                child: _error != null
                    ? _ErrorView(message: _error!, onRetry: _load)
                    : widget.teacher
                    ? _teacherTab(context)
                    : _studentTab(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _studentTab(BuildContext context) {
    final t = context.l10n;
    return ValueListenableBuilder<List<ClassInfo>>(
      valueListenable: _svc.joined,
      builder: (context, joined, _) => RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 40),
          children: [
            if (joined.isNotEmpty) ...[
              // 반 안에서 바로 오답을 찍어 선생님께 보내요.
              _BigAction(
                icon: Icons.photo_camera_outlined,
                label: t.sendWrongAnswer,
                hint: t.sendWrongAnswerHint,
                onTap: () => _sendWrongAnswer(joined),
              ),
              const SizedBox(height: 24),
              _SectionTitle(t.myHomework),
              if (_homework == null)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_homework!.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    t.noHomework,
                    style: const TextStyle(color: _muted),
                  ),
                ),
              for (final h in _homework ?? const <Homework>[])
                _Row(
                  icon: h.submittedAt != null
                      ? Icons.task_alt
                      : Icons.assignment_outlined,
                  title: h.title,
                  subtitle: [
                    h.className ?? '',
                    if (h.dueAt != null) t.dueOn(_day(h.dueAt)),
                  ].where((x) => x.isNotEmpty).join(' · '),
                  warning: h.submittedAt == null && h.overdue
                      ? t.hwOverdue
                      : null,
                  trailing: Text(
                    h.submittedAt == null
                        ? t.hwNotSubmitted
                        : h.checked
                        ? t.hwChecked
                        : t.hwDone,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: h.submittedAt == null ? _warn : _ok,
                    ),
                  ),
                  onTap: () => _openHomework(h),
                ),
              const SizedBox(height: 26),
            ],
            Text(
              t.joinClassIntro,
              style: const TextStyle(fontSize: 15, height: 1.6, color: _muted),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: GoldOutlineButton(label: t.joinClassButton, onTap: _join),
            ),
            const SizedBox(height: 22),
            Text(
              t.myClassesTitle,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _muted,
              ),
            ),
            const SizedBox(height: 6),
            if (joined.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  t.noJoinedClass,
                  style: const TextStyle(color: _muted),
                ),
              ),
            for (final c in joined)
              _Row(
                icon: Icons.groups_outlined,
                title: c.name,
                subtitle: [
                  t.teacherOf(c.teacherName),
                  c.subject.isEmpty ? t.allSubjects : c.subject,
                ].join(' · '),
                trailing: TextButton(
                  onPressed: () => _leave(c),
                  child: Text(
                    t.leaveClass,
                    style: const TextStyle(color: _warn),
                  ),
                ),
              ),
            if (joined.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                t.sharedCount(_sharedCount),
                style: const TextStyle(fontSize: 14, color: _muted),
              ),
            ],
            const SizedBox(height: 30),
            _SectionTitle(t.parentLinkTitle),
            Text(
              t.parentLinkIntro,
              style: const TextStyle(fontSize: 15, height: 1.6, color: _muted),
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<int>(
              valueListenable: _svc.parentCount,
              builder: (context, count, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (count > 0)
                    Text(
                      t.parentsLinked(count),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _ok,
                      ),
                    ),
                  if (_parentCode != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _CodeCard(
                        code: _parentCode!,
                        hint: t.parentCodeHint,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Wrap(
                    children: [
                      GoldOutlineButton(
                        label: t.makeParentCode,
                        onTap: _makeParentCode,
                      ),
                      if (count > 0)
                        TextButton(
                          onPressed: _unlinkParents,
                          child: Text(
                            t.unlinkParents,
                            style: const TextStyle(color: _warn),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _teacherTab(BuildContext context) {
    final t = context.l10n;
    final teaching = _teaching;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 40),
        children: [
          Text(
            t.teacherIntro,
            style: const TextStyle(fontSize: 15, height: 1.6, color: _muted),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: GoldOutlineButton(label: t.createClass, onTap: _create),
          ),
          const SizedBox(height: 22),
          Text(
            t.myTeacherClasses,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _muted,
            ),
          ),
          const SizedBox(height: 6),
          if (teaching == null)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (teaching.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                t.noTeacherClass,
                style: const TextStyle(color: _muted),
              ),
            ),
          for (final c in teaching ?? const <ClassInfo>[])
            _Row(
              icon: Icons.school_outlined,
              title: c.name,
              subtitle: [
                c.subject.isEmpty ? t.allSubjects : c.subject,
                t.studentCount(c.studentCount),
                t.classCodeLine(c.code ?? ''),
              ].join(' · '),
              trailing: const Icon(Icons.chevron_right, color: _muted),
              onTap: () => _openClass(c),
            ),
        ],
      ),
    );
  }
}

class _BigAction extends StatelessWidget {
  const _BigAction({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
  });
  final IconData icon;
  final String label, hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFFBF6E6),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: goldOnWhite),
        ),
        child: Row(
          children: [
            Icon(icon, size: 34, color: _goldText),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hint,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: _muted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _muted),
          ],
        ),
      ),
    ),
  );
}

/// 문제 한 장 찍기 (무료 하루 5장 / 프리미엄 한 달 상한 확인 → 무음 카메라 → 사각형 → 저장).
/// 저장한 Note를 돌려줘요. 취소하면 null.
Future<Note?> captureNote(BuildContext context) async {
  final store = NoteStore();
  final now = DateTime.now();
  final notes = await store.load();
  bool sameMonth(Note n) =>
      n.createdAt.year == now.year && n.createdAt.month == now.month;
  if (!context.mounted) return null;
  if (Plan.instance.premium.value) {
    if (notes.where(sameMonth).length >= Plan.premiumMonthlyLimit) {
      await showMonthlyLimitDialog(context);
      return null;
    }
  } else if (notes
          .where((n) => sameMonth(n) && n.createdAt.day == now.day)
          .length >=
      Plan.freeDailyLimit) {
    await showFreeLimitDialog(context);
    return null;
  }
  while (true) {
    if (!context.mounted) return null;
    final shot = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const SilentCameraScreen()),
    );
    if (shot == null || !context.mounted) return null;
    final result = await Navigator.push<CaptureResult>(
      context,
      MaterialPageRoute(builder: (_) => CaptureScreen(photoPath: shot)),
    );
    if (result is Saved) return result.note;
    if (result is! Retake) return null;
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: _muted,
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.warning,
  });
  final IconData icon;
  final String title, subtitle;
  final String? warning;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          Icon(icon, color: goldOnWhite),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 13, color: _muted),
                ),
                if (warning != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    warning!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _warn,
                    ),
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, height: 1.6),
          ),
          const SizedBox(height: 14),
          GoldOutlineButton(label: context.l10n.refresh, onTap: onRetry),
        ],
      ),
    ),
  );
}

// ───────────────────────── 선생님: 반 하나 ─────────────────────────

/// 반 코드 + 학생 목록 (공유 수 · 복습 완료 · 오래 방치).
class TeacherClassScreen extends StatefulWidget {
  const TeacherClassScreen({super.key, required this.classInfo});
  final ClassInfo classInfo;

  @override
  State<TeacherClassScreen> createState() => _TeacherClassScreenState();
}

class _TeacherClassScreenState extends State<TeacherClassScreen> {
  final _svc = ClassService.instance;
  late ClassInfo _info = widget.classInfo;
  List<StudentSummary>? _students;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final (info, students) = await _svc.students(widget.classInfo.id);
      if (mounted) {
        setState(() {
          _info = info;
          _students = students;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _deleteClass() async {
    final t = context.l10n;
    if (!await _confirm(
      context,
      t.deleteClassConfirm(_info.name),
      t.deleteClass,
    )) {
      return;
    }
    try {
      await _svc.deleteClass(_info.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _toast(context, '$e');
    }
  }

  Future<void> _openStudent(StudentSummary s) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherStudentScreen(classId: _info.id, student: s),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final students = _students;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: _info.name,
              trailing: PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, color: _muted),
                onSelected: (v) {
                  if (v == 'delete') _deleteClass();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      t.deleteClass,
                      style: const TextStyle(color: _warn),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 40),
                  children: [
                    _CodeCard(code: _info.code ?? ''),
                    const SizedBox(height: 14),
                    Text(
                      _info.subject.isEmpty
                          ? t.subjectLineAll
                          : t.subjectLine(_info.subject),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: _muted,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ClassHomeworkSection(classId: _info.id),
                    const SizedBox(height: 22),
                    Text(
                      t.studentCount(students?.length ?? _info.studentCount),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _muted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (_error != null)
                      _ErrorView(message: _error!, onRetry: _load)
                    else if (students == null)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (students.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          t.noStudentsYet,
                          style: const TextStyle(color: _muted, height: 1.6),
                        ),
                      ),
                    for (final s in students ?? const <StudentSummary>[])
                      _Row(
                        icon: Icons.person_outline,
                        title: s.name,
                        subtitle: t.studentStats(s.shared, s.reviewed),
                        warning: s.neglected > 0
                            ? t.neglectedCount(s.neglected)
                            : null,
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: _muted,
                        ),
                        onTap: () => _openStudent(s),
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

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.code, this.hint});
  final String code;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF6E6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: goldOnWhite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.classCodeTitle,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _goldText,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  code,
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                    color: _ink,
                  ),
                ),
              ),
              GoldOutlineButton(
                label: t.copyCode,
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (context.mounted) _toast(context, t.codeCopied);
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hint ?? t.shareCodeHint,
            style: const TextStyle(fontSize: 13, height: 1.5, color: _muted),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── 선생님: 학생 한 명의 오답 ─────────────────────────

enum _Filter { all, notReviewed, neglected, reviewed }

/// 선생님: 반 학생 한 명의 공유 오답 (코멘트 가능).
/// 학부모: [classId]가 null이면 연결한 자녀의 모든 오답 (읽기만).
class TeacherStudentScreen extends StatefulWidget {
  const TeacherStudentScreen({
    super.key,
    required this.classId,
    required this.student,
  });
  final String? classId;
  final StudentSummary student;

  @override
  State<TeacherStudentScreen> createState() => _TeacherStudentScreenState();
}

class _TeacherStudentScreenState extends State<TeacherStudentScreen> {
  final _svc = ClassService.instance;
  List<SharedNote>? _notes;
  String? _error;
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final cid = widget.classId;
      final notes = cid == null
          ? await _svc.childNotes(widget.student.uid)
          : await _svc.studentNotes(cid, widget.student.uid);
      if (mounted) setState(() => _notes = notes);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _remove() async {
    final t = context.l10n;
    final cid = widget.classId;
    if (!await _confirm(
      context,
      cid == null
          ? t.unlinkChildConfirm(widget.student.name)
          : t.removeStudentConfirm(widget.student.name),
      cid == null ? t.unlinkChild : t.removeStudent,
    )) {
      return;
    }
    try {
      if (cid == null) {
        await _svc.unlinkChild(widget.student.uid);
      } else {
        await _svc.removeStudent(cid, widget.student.uid);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _toast(context, '$e');
    }
  }

  bool _match(SharedNote n) => switch (_filter) {
    _Filter.all => true,
    _Filter.notReviewed => !n.reviewed,
    _Filter.neglected => n.neglected,
    _Filter.reviewed => n.reviewed,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final notes = _notes;
    final shown = notes?.where(_match).toList() ?? const <SharedNote>[];
    String label(_Filter f) => switch (f) {
      _Filter.all => t.filterAll,
      _Filter.notReviewed => t.filterNotReviewed,
      _Filter.neglected => t.filterNeglected,
      _Filter.reviewed => t.filterReviewed,
    };
    int count(_Filter f) {
      final saved = _filter;
      _filter = f;
      final c = notes?.where(_match).length ?? 0;
      _filter = saved;
      return c;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: widget.student.name,
              trailing: PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, color: _muted),
                onSelected: (v) {
                  if (v == 'remove') _remove();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'remove',
                    child: Text(
                      widget.classId == null ? t.unlinkChild : t.removeStudent,
                      style: const TextStyle(color: _warn),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                children: [
                  for (final f in _Filter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${label(f)} ${count(f)}'),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: _error != null
                    ? ListView(
                        children: [
                          _ErrorView(message: _error!, onRetry: _load),
                        ],
                      )
                    : notes == null
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(22, 0, 22, 40),
                        children: [
                          if (shown.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 40),
                              child: Text(
                                t.noSharedNotes,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: _muted),
                              ),
                            ),
                          for (final n in shown)
                            _SharedNoteCard(
                              key: ValueKey(n.noteId),
                              classId: widget.classId,
                              studentUid: widget.student.uid,
                              note: n,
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

/// 학생이 공유한 오답 하나: 문제 / 정답 / 복습 상태 / 코멘트.
class _SharedNoteCard extends StatefulWidget {
  const _SharedNoteCard({
    super.key,
    required this.classId,
    required this.studentUid,
    required this.note,
  });

  /// null이면 학부모 화면 (코멘트 없이 읽기만).
  final String? classId;
  final String studentUid;
  final SharedNote note;

  @override
  State<_SharedNoteCard> createState() => _SharedNoteCardState();
}

class _SharedNoteCardState extends State<_SharedNoteCard> {
  final _svc = ClassService.instance;
  final _input = TextEditingController();
  late final List<TeacherComment> _comments = [...widget.note.comments];
  Future<Uint8List?>? _image;
  bool _showAnswer = false;
  bool _sending = false;

  SharedNote get n => widget.note;

  @override
  void initState() {
    super.initState();
    // 글로 옮겨지지 않은 문제(사진만)나 그림이 있는 문제는 사진을 받아 보여줘요.
    if (n.hasImage) {
      final cid = widget.classId;
      _image = cid == null
          ? _svc.childNoteImage(widget.studentUid, n.noteId)
          : _svc.noteImage(cid, widget.studentUid, n.noteId);
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final c = await _svc.addComment(
        widget.classId!,
        widget.studentUid,
        n.noteId,
        text,
      );
      if (!mounted) return;
      setState(() {
        _comments.add(c);
        _input.clear();
      });
      FocusScope.of(context).unfocus();
    } catch (e) {
      if (mounted) _toast(context, '$e');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _delete(TeacherComment c) async {
    final t = context.l10n;
    if (!await _confirm(context, c.text, t.deleteComment)) return;
    try {
      await _svc.deleteComment(
        widget.classId!,
        widget.studentUid,
        n.noteId,
        c.id,
      );
      if (mounted) setState(() => _comments.remove(c));
    } catch (e) {
      if (mounted) _toast(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final folder = [
      n.level,
      n.subject,
      n.unit,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' › ');
    final (statusText, statusColor) = n.reviewed
        ? (t.filterReviewed, _ok)
        : n.neglected
        ? (t.statusNeglected, _warn)
        : (t.filterNotReviewed, _muted);
    const body = TextStyle(fontSize: 16, height: 1.7, color: _ink);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              folder,
              t.savedOn(_day(n.createdAt)),
            ].where((s) => s.isNotEmpty).join('  ·  '),
            style: const TextStyle(fontSize: 13, color: _muted),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 10,
            children: [
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
              if (n.similarTotal > 0)
                Text(
                  t.similarProgress(n.similarCorrect, n.similarTotal),
                  style: const TextStyle(fontSize: 13, color: _muted),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (n.stem != null) MathText(n.stem!, style: body),
          if (n.stem == null && n.ocrText.isNotEmpty && !n.hasImage)
            Text(n.ocrText, style: body),
          if (_image != null) ...[
            const SizedBox(height: 8),
            FutureBuilder<Uint8List?>(
              future: _image,
              builder: (context, snap) {
                final bytes = snap.data;
                if (snap.connectionState != ConnectionState.done) {
                  return const SizedBox(
                    height: 80,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                if (bytes == null) return const SizedBox.shrink();
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(bytes),
                );
              },
            ),
          ],
          if (n.choices.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (var i = 0; i < n.choices.length; i++)
              MathText(
                '${i + 1}) ${n.choices[i]}',
                style: const TextStyle(fontSize: 15, height: 1.6, color: _ink),
              ),
          ],
          if (n.answer != null || n.explanation != null) ...[
            const SizedBox(height: 6),
            GoldOutlineButton(
              label: t.answer,
              selected: _showAnswer,
              onTap: () => setState(() => _showAnswer = !_showAnswer),
            ),
            if (_showAnswer)
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6F8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (n.answer != null)
                      MathText(
                        '${t.answer}: ${n.answer}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                    if (n.explanation != null) ...[
                      const SizedBox(height: 6),
                      MathText(
                        n.explanation!,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.7,
                          color: _ink,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
          const SizedBox(height: 12),
          for (final c in _comments)
            GestureDetector(
              onLongPress: widget.classId == null ? null : () => _delete(c),
              child: CommentBubble(comment: c),
            ),
          if (widget.classId != null)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 500,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText: t.commentHint,
                      counterText: '',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _sending
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        tooltip: t.send,
                        onPressed: _send,
                        icon: const Icon(Icons.send, color: _goldText),
                      ),
              ],
            ),
        ],
      ),
    );
  }
}

/// 선생님 코멘트 말풍선 (선생님 화면과 학생 오답 아래에 같이 써요).
class CommentBubble extends StatelessWidget {
  const CommentBubble({super.key, required this.comment});
  final TeacherComment comment;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    width: double.infinity,
    decoration: BoxDecoration(
      color: const Color(0xFFFBF6E6),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${context.l10n.teacherOf(comment.teacherName)} · ${_day(comment.at)}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: _goldText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          comment.text,
          style: const TextStyle(fontSize: 15, height: 1.6, color: _ink),
        ),
      ],
    ),
  );
}
