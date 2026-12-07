part of 'class_screen.dart';

// ───────────────────────── 숙제 ─────────────────────────

/// 선생님 반 화면 안의 숙제 칸: [숙제 내기] + 숙제 목록 (제출 n/m명).
class ClassHomeworkSection extends StatefulWidget {
  const ClassHomeworkSection({super.key, required this.classId});
  final String classId;

  @override
  State<ClassHomeworkSection> createState() => _ClassHomeworkSectionState();
}

class _ClassHomeworkSectionState extends State<ClassHomeworkSection> {
  final _svc = ClassService.instance;
  List<Homework>? _list;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await _svc.classHomework(widget.classId);
      if (mounted) setState(() => _list = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _add() async {
    final made = await _homeworkDialog(context);
    if (made == null) return;
    try {
      await _svc.addHomework(widget.classId, made.$1, made.$2, made.$3);
      if (mounted) _toast(context, context.l10n.hwAdded);
      await _load();
    } catch (e) {
      if (mounted) _toast(context, '$e');
    }
  }

  Future<void> _open(Homework h) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            HomeworkDetailScreen(classId: widget.classId, homework: h),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final list = _list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _SectionTitle(t.homeworkTitle)),
            GoldOutlineButton(label: t.addHomework, onTap: _add),
          ],
        ),
        if (_error != null)
          Text(_error!, style: const TextStyle(color: _warn))
        else if (list == null)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(t.noHomework, style: const TextStyle(color: _muted)),
          ),
        for (final h in list ?? const <Homework>[])
          _Row(
            icon: Icons.assignment_outlined,
            title: h.title,
            subtitle: [
              if (h.dueAt != null) t.dueOn(_day(h.dueAt)) else t.hwNoDue,
              t.hwSubmitted(h.submitted, h.students),
            ].join(' · '),
            trailing: const Icon(Icons.chevron_right, color: _muted),
            onTap: () => _open(h),
          ),
      ],
    );
  }
}

/// 숙제 내기 창: 제목, 내용, 마감일.
Future<(String, String, DateTime?)?> _homeworkDialog(BuildContext context) {
  final title = TextEditingController();
  final body = TextEditingController();
  DateTime? due = DateTime.now().add(const Duration(days: 7));
  return showDialog<(String, String, DateTime?)>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final t = context.l10n;
        return AlertDialog(
          title: Text(t.addHomework),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  autofocus: true,
                  maxLength: 80,
                  decoration: InputDecoration(
                    labelText: t.hwTitleLabel,
                    counterText: '',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: body,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: 2000,
                  decoration: InputDecoration(
                    labelText: t.hwBodyLabel,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.event, color: _muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(due == null ? t.hwNoDue : t.dueOn(_day(due))),
                    ),
                    TextButton(
                      onPressed: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: due ?? now,
                          firstDate: DateTime(now.year, now.month, now.day),
                          lastDate: now.add(const Duration(days: 365)),
                        );
                        if (picked != null) setState(() => due = picked);
                      },
                      child: Text(t.hwPickDue),
                    ),
                    if (due != null)
                      IconButton(
                        tooltip: t.hwNoDue,
                        onPressed: () => setState(() => due = null),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: title.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(context, (
                      title.text.trim(),
                      body.text.trim(),
                      due,
                    )),
              child: Text(t.addHomework),
            ),
          ],
        );
      },
    ),
  );
}

/// 선생님: 숙제 하나 — 학생별 제출 여부, 늦게 냄, 사진 보기·확인.
class HomeworkDetailScreen extends StatefulWidget {
  const HomeworkDetailScreen({
    super.key,
    required this.classId,
    required this.homework,
  });
  final String classId;
  final Homework homework;

  @override
  State<HomeworkDetailScreen> createState() => _HomeworkDetailScreenState();
}

class _HomeworkDetailScreenState extends State<HomeworkDetailScreen> {
  final _svc = ClassService.instance;
  List<HomeworkStudent>? _students;
  String? _error;

  Homework get h => widget.homework;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final s = await _svc.homeworkSubs(widget.classId, h.id);
      if (mounted) setState(() => _students = s);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _delete() async {
    final t = context.l10n;
    if (!await _confirm(
      context,
      t.hwDeleteConfirm(h.title),
      t.deleteHomework,
    )) {
      return;
    }
    try {
      await _svc.deleteHomework(widget.classId, h.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _toast(context, '$e');
    }
  }

  Future<void> _openPhotos(HomeworkStudent s) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubmissionPhotosScreen(
          classId: widget.classId,
          homework: h,
          student: s,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final students = _students;
    final done = students?.where((s) => s.submittedAt != null).length ?? 0;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: h.title,
              trailing: PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, color: _muted),
                onSelected: (v) {
                  if (v == 'delete') _delete();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      t.deleteHomework,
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
                    if (h.body.isNotEmpty)
                      Text(
                        h.body,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          color: _ink,
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      [
                        if (h.dueAt != null)
                          t.dueOn(_day(h.dueAt))
                        else
                          t.hwNoDue,
                        if (students != null)
                          t.hwSubmitted(done, students.length),
                      ].join(' · '),
                      style: const TextStyle(fontSize: 14, color: _muted),
                    ),
                    const SizedBox(height: 16),
                    if (_error != null)
                      _ErrorView(message: _error!, onRetry: _load)
                    else if (students == null)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (students.isEmpty)
                      Text(
                        t.noStudentsYet,
                        style: const TextStyle(color: _muted),
                      ),
                    for (final s in students ?? const <HomeworkStudent>[])
                      _Row(
                        icon: s.submittedAt == null
                            ? Icons.radio_button_unchecked
                            : Icons.task_alt,
                        title: s.name,
                        subtitle: s.submittedAt == null
                            ? t.hwNotSubmitted
                            : [
                                t.hwSubmittedAt(_day(s.submittedAt)),
                                t.hwPhotoCount(s.photos),
                                if (s.checked) t.hwChecked,
                              ].join(' · '),
                        warning: s.late ? t.hwLate : null,
                        trailing: s.submittedAt == null
                            ? null
                            : const Icon(Icons.chevron_right, color: _muted),
                        onTap: s.submittedAt == null
                            ? null
                            : () => _openPhotos(s),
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

/// 선생님: 학생이 낸 숙제 사진 + [확인했어요].
class SubmissionPhotosScreen extends StatefulWidget {
  const SubmissionPhotosScreen({
    super.key,
    required this.classId,
    required this.homework,
    required this.student,
  });
  final String classId;
  final Homework homework;
  final HomeworkStudent student;

  @override
  State<SubmissionPhotosScreen> createState() => _SubmissionPhotosScreenState();
}

class _SubmissionPhotosScreenState extends State<SubmissionPhotosScreen> {
  final _svc = ClassService.instance;
  late final List<Future<Uint8List?>> _photos = [
    for (var i = 0; i < widget.student.photos; i++)
      _svc.homeworkImage(
        widget.classId,
        widget.homework.id,
        widget.student.uid,
        i,
      ),
  ];

  Future<void> _toggleCheck() async {
    final s = widget.student;
    try {
      await _svc.checkSubmission(
        widget.classId,
        widget.homework.id,
        s.uid,
        !s.checked,
      );
      if (mounted) setState(() => s.checked = !s.checked);
    } catch (e) {
      if (mounted) _toast(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final s = widget.student;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _Header(title: '${s.name} · ${widget.homework.title}'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 40),
                children: [
                  Text(
                    [
                      t.hwSubmittedAt(_day(s.submittedAt)),
                      if (s.late) t.hwLate,
                    ].join(' · '),
                    style: TextStyle(
                      fontSize: 14,
                      color: s.late ? _warn : _muted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final f in _photos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _NetPhoto(future: f),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GoldOutlineButton(
                      label: s.checked ? t.hwChecked : t.hwCheck,
                      selected: s.checked,
                      onTap: _toggleCheck,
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

class _NetPhoto extends StatelessWidget {
  const _NetPhoto({required this.future});
  final Future<Uint8List?> future;

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: future,
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }
      final bytes = snap.data;
      if (bytes == null) return const SizedBox.shrink();
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(bytes),
      );
    },
  );
}

/// 학생: 숙제 보기 + 사진 찍어(또는 앨범에서) 최대 3장 제출.
class HomeworkSubmitScreen extends StatefulWidget {
  const HomeworkSubmitScreen({super.key, required this.homework});
  final Homework homework;

  @override
  State<HomeworkSubmitScreen> createState() => _HomeworkSubmitScreenState();
}

class _HomeworkSubmitScreenState extends State<HomeworkSubmitScreen> {
  final _svc = ClassService.instance;
  final _picked = <String>[];
  bool _sending = false;
  late List<Future<Uint8List?>> _sent = _loadSent();

  Homework get h => widget.homework;

  List<Future<Uint8List?>> _loadSent() => [
    for (var i = 0; i < h.photos; i++)
      _svc.homeworkImage(h.classId!, h.id, null, i),
  ];

  Future<void> _addPhoto() async {
    if (_picked.length >= 3) return;
    final path = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const SilentCameraScreen()),
    );
    if (path != null && mounted) setState(() => _picked.add(path));
  }

  Future<void> _submit() async {
    if (_picked.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await _svc.submitHomework(h.classId!, h.id, _picked);
      if (!mounted) return;
      _toast(context, context.l10n.hwSubmittedDone);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) _toast(context, '$e');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final submitted = h.submittedAt != null;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _Header(title: h.title),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 40),
                children: [
                  Text(
                    [
                      h.className ?? '',
                      if (h.teacherName != null) t.teacherOf(h.teacherName!),
                    ].where((x) => x.isNotEmpty).join(' · '),
                    style: const TextStyle(fontSize: 13, color: _muted),
                  ),
                  const SizedBox(height: 8),
                  if (h.body.isNotEmpty)
                    Text(
                      h.body,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: _ink,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    h.dueAt == null ? t.hwNoDue : t.dueOn(_day(h.dueAt)),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: !submitted && h.overdue ? _warn : _muted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (submitted) ...[
                    Text(
                      [
                        t.hwSubmittedAt(_day(h.submittedAt)),
                        if (h.checked) t.hwStudentChecked,
                      ].join(' · '),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _ok,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final f in _sent)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _NetPhoto(future: f),
                      ),
                    const SizedBox(height: 10),
                  ],
                  if (_picked.isNotEmpty) ...[
                    Text(
                      t.hwPhotoCount(_picked.length),
                      style: const TextStyle(fontSize: 14, color: _muted),
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < _picked.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(File(_picked[i])),
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: IconButton.filledTonal(
                                onPressed: () =>
                                    setState(() => _picked.removeAt(i)),
                                icon: const Icon(Icons.close),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  Wrap(
                    spacing: 6,
                    children: [
                      if (_picked.length < 3)
                        GoldOutlineButton(
                          label: _picked.isEmpty
                              ? (submitted ? t.hwResubmit : t.hwSubmit)
                              : t.hwAddPhoto,
                          onTap: _addPhoto,
                        ),
                      if (_picked.isNotEmpty)
                        _sending
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : GoldOutlineButton(
                                label: t.hwSend,
                                selected: true,
                                onTap: _submit,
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

  @override
  void didUpdateWidget(covariant HomeworkSubmitScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.homework != widget.homework) _sent = _loadSent();
  }
}
