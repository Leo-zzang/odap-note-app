import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'capture_screen.dart';
import 'class_screen.dart';
import 'class_service.dart';
import 'gold.dart';
import 'lang.dart';
import 'math_text.dart';
import 'move_folder_sheet.dart';
import 'note_store.dart';
import 'plan.dart';
import 'plan_sheet.dart';
import 'silent_camera_screen.dart';
import 'similar_screen.dart';

const _ink = Color(0xFF1A1F26);
const _muted = Color(0xFF5A6370);
const _line = Color(0xFFEEF0F2);

/// 폴더 안 문제들 (시안 D): 흰 바탕에 문제를 세로로 쭉, 문제마다 정답·해설 버튼.
/// [folder]가 null이면 "정리 전" 문제들이에요.
class FolderScreen extends StatefulWidget {
  const FolderScreen({
    super.key,
    required this.folder,
    required this.onOrganize,
    this.onlyIds,
    this.title,
    this.header,
  });

  final String? folder;

  /// 한 쪽 채점 뒤 "오답하기": 이 문제들만 쭉 보여줘요 (폴더와 상관없이).
  final Set<String>? onlyIds;
  final String? title;

  /// 목록 맨 위 안내 문장.
  final String? header;
  final Future<void> Function(Note) onOrganize;

  @override
  State<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends State<FolderScreen> {
  final _store = NoteStore();
  List<Note> _notes = [];
  final _openAnswer = <String>{};
  final _openExplain = <String>{};
  final _openPhoto = <String>{};
  final _explaining = <String>{};

  @override
  void initState() {
    super.initState();
    notesChanged.addListener(_reload);
    ClassService.instance.comments.addListener(_onComments);
    _reload();
  }

  @override
  void dispose() {
    notesChanged.removeListener(_reload);
    ClassService.instance.comments.removeListener(_onComments);
    super.dispose();
  }

  void _onComments() {
    if (mounted) setState(() {});
  }

  /// 선생님 코멘트를 새로 받아요 (공유한 문제가 있을 때만).
  Future<void> _refreshComments() async {
    if (!_notes.any((n) => n.sharedWithTeacher)) return;
    try {
      await ClassService.instance.refreshComments();
    } catch (_) {}
  }

  /// 선생님에게 공유하기 / 그만하기.
  Future<void> _toggleShare(Note n) async {
    final t = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (n.sharedWithTeacher) {
        await ClassService.instance.unshare(n, _store);
        messenger.showSnackBar(SnackBar(content: Text(t.stopSharingDone)));
      } else {
        final to = await ClassService.instance.share(n, _store);
        final names = to
            .map(
              (c) => c.subject.isEmpty
                  ? t.teacherOf(c.teacherName)
                  : '${t.teacherOf(c.teacherName)}(${c.subject})',
            )
            .toSet()
            .join(', ');
        messenger.showSnackBar(
          SnackBar(
            content: Text(names.isEmpty ? t.sharedDone : t.sharedTo(names)),
          ),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _toggleReviewed(Note n) async {
    final wasReviewed = n.reviewedAt != null;
    n.reviewedAt = wasReviewed ? null : DateTime.now();
    await _store.update(n);
    if (!mounted || wasReviewed) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.markedReviewed)));
  }

  Future<void> _reload() async {
    final all = await _store.load();
    if (!mounted) return;
    final first = _notes.isEmpty;
    setState(() {
      final only = widget.onlyIds;
      _notes =
          all
              .where(
                (n) => only != null
                    ? only.contains(n.id)
                    : n.folder == widget.folder,
              )
              .toList()
            ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    });
    if (first) _refreshComments();
  }

  void _toggle(Set<String> set, String id) => setState(() {
    if (!set.remove(id)) set.add(id);
  });

  /// [정답]/[해설]을 누르면:
  /// - 이미 있으면(글 또는 사진) 바로 펼치고 접어요.
  /// - 프리미엄이면 처음 한 번 AI에게 받아요 (이용권 1회).
  /// - 무료면 정답·해설 사진을 직접 찍어 붙여요.
  Future<void> _reveal(Set<String> set, Note n, String kind) async {
    final hasImage =
        (kind == 'answer' ? n.answerImagePath : n.explainImagePath) != null;
    if (n.answer != null || hasImage || set.contains(n.id)) {
      _toggle(set, n.id);
      return;
    }
    final ai = AiService.instance;
    if (!Plan.instance.premium.value || !ai.available) {
      final t = context.l10n;
      final label = kind == 'answer' ? t.answer : t.explanation;
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.noPhotoYetTitle(label)),
          content: Text(t.noPhotoYetBody(label)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.later),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.shootLabel(label)),
            ),
          ],
        ),
      );
      if (ok == true && await _attach(n, kind)) {
        if (mounted) setState(() => set.add(n.id));
      }
      return;
    }
    if (_explaining.contains(n.id)) return;
    setState(() => _explaining.add(n.id));
    try {
      await ai.explain(n, _store);
      if (!mounted) return;
      setState(() => set.add(n.id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _explaining.remove(n.id));
    }
  }

  /// [유사문제]: 프리미엄이면 유사문제 풀기 화면으로, 무료면 요금제 안내.
  Future<void> _similar(Note n) async {
    final t = context.l10n;
    if (!Plan.instance.premium.value || !AiService.instance.available) {
      final go = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.similarPremiumTitle),
          content: Text(t.similarPremiumBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.later),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.similarSeePlans),
            ),
          ],
        ),
      );
      if (go == true && mounted) await showPlanSheet(context);
      return;
    }
    if (n.stem == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.similarNeedsAi)));
      return;
    }
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => SimilarScreen(note: n)),
    );
  }

  /// 정답·해설 사진을 무음 카메라로 찍고, 사각형으로 잘라 붙여요.
  Future<bool> _attach(Note n, String kind) async {
    while (true) {
      if (!mounted) return false;
      final shot = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (_) => const SilentCameraScreen()),
      );
      if (shot == null || !mounted) return false;
      final result = await Navigator.push<CaptureResult>(
        context,
        MaterialPageRoute(
          builder: (_) => CaptureScreen(photoPath: shot, attachKind: kind),
        ),
      );
      if (result is Cropped) {
        await _store.attachImage(n, kind, result.jpegBytes);
        return true;
      }
      if (result is! Retake) return false;
    }
  }

  Future<void> _organize(Note n) async {
    setState(() {}); // "정리 중" 표시
    await widget.onOrganize(n);
    await _reload();
  }

  Future<void> _move(Note note) async {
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.movedToFolder('$level › $subject'))),
    );
  }

  Future<void> _more(Note n) async {
    final t = context.l10n;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (n.stem != null)
              ListTile(
                leading: const Icon(Icons.photo_outlined),
                title: Text(
                  _openPhoto.contains(n.id) ? t.hideOriginal : t.showOriginal,
                ),
                onTap: () => Navigator.pop(context, 'photo'),
              ),
            ListTile(
              leading: const Icon(Icons.add_a_photo_outlined),
              title: Text(
                n.answerImagePath == null
                    ? t.shootAnswerPhoto
                    : t.reshootAnswerPhoto,
              ),
              onTap: () => Navigator.pop(context, 'shotAnswer'),
            ),
            ListTile(
              leading: const Icon(Icons.add_a_photo_outlined),
              title: Text(
                n.explainImagePath == null
                    ? t.shootExplainPhoto
                    : t.reshootExplainPhoto,
              ),
              onTap: () => Navigator.pop(context, 'shotExplain'),
            ),
            if (n.isOrganized &&
                Plan.instance.premium.value &&
                AiService.instance.available)
              ListTile(
                leading: const Icon(Icons.refresh),
                title: Text(t.reorganizeAi),
                subtitle: Text(t.usesOneCredit),
                onTap: () => Navigator.pop(context, 'redo'),
              ),
            if (n.sharedWithTeacher ||
                ClassService.instance.joined.value.isNotEmpty)
              ListTile(
                leading: Icon(
                  n.sharedWithTeacher
                      ? Icons.person_off_outlined
                      : Icons.co_present_outlined,
                ),
                title: Text(
                  n.sharedWithTeacher ? t.stopSharing : t.shareWithTeacher,
                ),
                onTap: () => Navigator.pop(context, 'share'),
              ),
            ListTile(
              leading: Icon(n.reviewedAt != null ? Icons.undo : Icons.task_alt),
              title: Text(
                n.reviewedAt != null ? t.unmarkReviewed : t.markReviewed,
              ),
              onTap: () => Navigator.pop(context, 'reviewed'),
            ),
            if (n.isOrganized)
              ListTile(
                leading: const Icon(Icons.drive_file_move_outline),
                title: Text(t.moveToOtherFolder),
                onTap: () => Navigator.pop(context, 'move'),
              ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: Colors.redAccent,
              ),
              title: Text(
                t.deleteProblem,
                style: const TextStyle(color: Colors.redAccent),
              ),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (choice == 'photo') _toggle(_openPhoto, n.id);
    if (choice == 'move') await _move(n);
    if (choice == 'redo') await _organize(n);
    if (choice == 'delete') await _delete(n);
    if (choice == 'share') await _toggleShare(n);
    if (choice == 'reviewed') await _toggleReviewed(n);
    if (choice == 'shotAnswer' && await _attach(n, 'answer') && mounted) {
      setState(() => _openAnswer.add(n.id));
    }
    if (choice == 'shotExplain' && await _attach(n, 'explain') && mounted) {
      setState(() => _openExplain.add(n.id));
    }
  }

  Future<void> _delete(Note n) async {
    final t = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deleteConfirmTitle),
        content: Text(t.deleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              t.delete,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _store.delete(n);
    _openAnswer.remove(n.id);
    _openExplain.remove(n.id);
    await _reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t.deleted)));
    // 폴더가 비면 폴더 목록으로 돌아가요.
    if (_notes.isEmpty) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final title = widget.title ?? widget.folder ?? t.unsorted;
    final ai = AiService.instance;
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
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: _muted,
                      ),
                    ),
                  ),
                  Text(
                    t.problemCount(_notes.length),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _muted,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 40),
                children: [
                  if (widget.header != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Text(
                        widget.header!,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                          color: _ink,
                        ),
                      ),
                    ),
                  if (widget.folder == null &&
                      widget.onlyIds == null &&
                      ai.available &&
                      Plan.instance.premium.value &&
                      _notes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: GoldOutlineButton(
                          label: t.organizeAllAi,
                          onTap: () async {
                            for (final n in List.of(_notes)) {
                              await _organize(n);
                            }
                          },
                        ),
                      ),
                    ),
                  if (_notes.isEmpty &&
                      widget.folder != null &&
                      widget.onlyIds == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Column(
                        children: [
                          Text(
                            t.emptyFolder,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.6,
                              color: _muted,
                            ),
                          ),
                          const SizedBox(height: 16),
                          GoldOutlineButton(
                            label: t.deleteEmptyFolder,
                            onTap: () async {
                              final parts = widget.folder!.split(' › ');
                              await _store.removeFolder(
                                parts.first,
                                parts.sublist(1).join(' › '),
                              );
                              if (context.mounted) Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  for (var i = 0; i < _notes.length; i++)
                    _ProblemSection(
                      no: i + 1,
                      note: _notes[i],
                      showAnswer: _openAnswer.contains(_notes[i].id),
                      showExplain: _openExplain.contains(_notes[i].id),
                      showPhoto: _openPhoto.contains(_notes[i].id),
                      working: ai.working.contains(_notes[i].id),
                      aiAvailable: ai.available && Plan.instance.premium.value,
                      explaining: _explaining.contains(_notes[i].id),
                      onAnswer: () => _reveal(_openAnswer, _notes[i], 'answer'),
                      onExplain: () =>
                          _reveal(_openExplain, _notes[i], 'explain'),
                      onSimilar: () => _similar(_notes[i]),
                      onPickFolder: () => _move(_notes[i]),
                      onMore: () => _more(_notes[i]),
                      onOrganize: () => _organize(_notes[i]),
                      comments:
                          ClassService.instance.comments.value[_notes[i].id] ??
                          const [],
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

/// 문제 한 개: 번호. 문제 / 보기 / [정답][해설] / 펼친 정답·해설.
class _ProblemSection extends StatelessWidget {
  const _ProblemSection({
    required this.no,
    required this.note,
    required this.showAnswer,
    required this.showExplain,
    required this.showPhoto,
    required this.working,
    required this.explaining,
    required this.aiAvailable,
    required this.onAnswer,
    required this.onExplain,
    required this.onSimilar,
    required this.onMore,
    required this.onOrganize,
    required this.onPickFolder,
    required this.comments,
  });

  final List<TeacherComment> comments;
  final int no;
  final Note note;
  final bool showAnswer,
      showExplain,
      showPhoto,
      working,
      explaining,
      aiAvailable;
  final VoidCallback onAnswer,
      onExplain,
      onSimilar,
      onMore,
      onOrganize,
      onPickFolder;

  static const _body = TextStyle(fontSize: 17, height: 1.8, color: _ink);
  static const _choice = TextStyle(fontSize: 15, height: 1.6, color: _ink);
  static const _marks = ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧'];

  String _mark(int i, String c) {
    // AI가 이미 ①을 붙였으면 그대로, 아니면 붙여요.
    if (_marks.any(c.trimLeft().startsWith)) return c;
    return '${i < _marks.length ? _marks[i] : '${i + 1}.'} $c';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    // 글로 옮겨진 문제(AI 정리)인지, 사진 그대로인지
    final organized = note.stem != null;
    // 폴더가 정해졌으면 [정답][해설] 버튼을 보여줘요.
    final filed = note.isOrganized;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 26),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$no.', style: _body.copyWith(fontWeight: FontWeight.w500)),
              const SizedBox(width: 8),
              Expanded(
                child: organized
                    ? MathText(note.stem!, style: _body)
                    : _Photo(note.imagePath),
              ),
            ],
          ),
          if (organized && note.hasFigure) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: _Photo(note.imagePath),
            ),
          ],
          if (organized && note.choices.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: LayoutBuilder(
                builder: (context, c) {
                  // 보기가 짧으면 한 줄에 3개, 길면 한 줄에 1개.
                  final long = note.choices.any((x) => x.length > 7);
                  final w = long
                      ? c.maxWidth
                      : (c.maxWidth / 3).floorToDouble();
                  return Wrap(
                    runSpacing: 4,
                    children: [
                      for (var i = 0; i < note.choices.length; i++)
                        SizedBox(
                          width: w,
                          child: MathText(
                            _mark(i, note.choices[i]),
                            style: _choice,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
          if (showPhoto && organized) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: _Photo(note.imagePath),
            ),
          ],
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: filed
                ? Row(
                    children: [
                      // 버튼이 화면보다 길면(긴 언어) 다음 줄로 넘어가요.
                      Expanded(
                        child: Wrap(
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            GoldOutlineButton(
                              label: t.answer,
                              selected: showAnswer,
                              onTap: onAnswer,
                            ),
                            GoldOutlineButton(
                              label: t.explanation,
                              selected: showExplain,
                              onTap: onExplain,
                            ),
                            GoldOutlineButton(
                              label: t.similarButton,
                              onTap: onSimilar,
                            ),
                            if (explaining)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      t.writingSolution,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: _muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onMore,
                        tooltip: t.more,
                        icon: const Icon(Icons.more_horiz, color: _muted),
                      ),
                    ],
                  )
                : working
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            t.aiTranscribing,
                            style: const TextStyle(color: _muted),
                          ),
                        ),
                      ],
                    ),
                  )
                : aiAvailable
                ? GoldOutlineButton(label: t.organizeWithAi, onTap: onOrganize)
                : Row(
                    children: [
                      GoldOutlineButton(
                        label: t.pickSubject,
                        onTap: onPickFolder,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: onMore,
                        tooltip: t.more,
                        icon: const Icon(Icons.more_horiz, color: _muted),
                      ),
                    ],
                  ),
          ),
          if (showAnswer &&
              filed &&
              note.answer == null &&
              note.answerImagePath != null)
            _AttachedPhoto(
              label: t.answer,
              isAnswer: true,
              path: note.answerImagePath!,
            ),
          if (showAnswer && filed && note.answer != null)
            Container(
              margin: const EdgeInsets.only(left: 22, top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFFBF6E6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Text(
                    t.answer,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7A5612),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MathText(
                      note.answer ?? '-',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // 한 쪽 채점으로 저장한 문제: 숙제에 내가 쓴 답
          if (showAnswer && filed && note.myAnswer != null)
            Padding(
              padding: const EdgeInsets.only(left: 36, top: 6),
              child: Text(
                t.gradeMyAnswer(note.myAnswer!),
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (showExplain &&
              filed &&
              note.explanation == null &&
              note.explainImagePath != null)
            _AttachedPhoto(
              label: t.explanation,
              isAnswer: false,
              path: note.explainImagePath!,
            ),
          if (showExplain && filed && note.explanation != null)
            Container(
              margin: const EdgeInsets.only(left: 22, top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6F8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (note.confident == false)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        t.notConfident,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.deepOrange,
                        ),
                      ),
                    ),
                  MathText(
                    note.explanation ?? t.noExplanationYet,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.7,
                      color: _ink,
                    ),
                  ),
                ],
              ),
            ),
          if (note.sharedWithTeacher || note.reviewed)
            Padding(
              padding: const EdgeInsets.only(left: 22, top: 8),
              child: Wrap(
                spacing: 12,
                children: [
                  if (note.sharedWithTeacher)
                    _Tag(icon: Icons.co_present_outlined, label: t.sharedBadge),
                  if (note.reviewed)
                    _Tag(icon: Icons.task_alt, label: t.filterReviewed),
                ],
              ),
            ),
          if (comments.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 22),
              child: Column(
                children: [for (final c in comments) CommentBubble(comment: c)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 문제 아래 작은 표시 (선생님 공유 중, 복습 완료).
class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: const Color(0xFF7A5612)),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF7A5612),
        ),
      ),
    ],
  );
}

/// 직접 찍어 붙인 정답·해설 사진.
class _AttachedPhoto extends StatelessWidget {
  const _AttachedPhoto({
    required this.label,
    required this.isAnswer,
    required this.path,
  });
  final String label;
  final bool isAnswer;
  final String path;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 22, top: 8),
      padding: const EdgeInsets.all(10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: isAnswer ? const Color(0xFFFBF6E6) : const Color(0xFFF3F6F8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF7A5612),
            ),
          ),
          const SizedBox(height: 6),
          _Photo(path),
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.path);
  final String path;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: Image.file(File(path)),
  );
}
