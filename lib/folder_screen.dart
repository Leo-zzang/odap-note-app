import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';
import 'capture_screen.dart';
import 'gold.dart';
import 'math_text.dart';
import 'move_folder_sheet.dart';
import 'note_store.dart';
import 'plan.dart';
import 'silent_camera_screen.dart';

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
  });

  final String? folder;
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
    _reload();
  }

  @override
  void dispose() {
    notesChanged.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    final all = await _store.load();
    if (!mounted) return;
    setState(() {
      _notes = all.where((n) => n.folder == widget.folder).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    });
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
      final label = kind == 'answer' ? '정답' : '해설';
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('$label 사진이 아직 없어요'),
          content: Text('책이나 답지의 $label을(를) 찍어서 이 문제에 붙일까요?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('나중에'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('$label 찍기'),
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

  /// 정답·해설 사진을 무음 카메라로 찍고, 사각형으로 잘라 붙여요.
  Future<bool> _attach(Note n, String kind) async {
    final label = kind == 'answer' ? '정답' : '해설';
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
          builder: (_) => CaptureScreen(photoPath: shot, attachLabel: label),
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
      SnackBar(content: Text('"$level › $subject" 폴더로 옮겼어요.')),
    );
  }

  Future<void> _more(Note n) async {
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
                title: Text(_openPhoto.contains(n.id) ? '원본 사진 접기' : '원본 사진 보기'),
                onTap: () => Navigator.pop(context, 'photo'),
              ),
            ListTile(
              leading: const Icon(Icons.add_a_photo_outlined),
              title: Text(n.answerImagePath == null ? '정답 사진 찍기' : '정답 사진 다시 찍기'),
              onTap: () => Navigator.pop(context, 'shotAnswer'),
            ),
            ListTile(
              leading: const Icon(Icons.add_a_photo_outlined),
              title: Text(n.explainImagePath == null ? '해설 사진 찍기' : '해설 사진 다시 찍기'),
              onTap: () => Navigator.pop(context, 'shotExplain'),
            ),
            if (n.isOrganized &&
                Plan.instance.premium.value &&
                AiService.instance.available)
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('AI로 다시 정리하기'),
                subtitle: const Text('이용권 1회를 써요'),
                onTap: () => Navigator.pop(context, 'redo'),
              ),
            if (n.isOrganized)
              ListTile(
                leading: const Icon(Icons.drive_file_move_outline),
                title: const Text('다른 폴더로 옮기기'),
                onTap: () => Navigator.pop(context, 'move'),
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: const Text(
                '이 문제 지우기',
                style: TextStyle(color: Colors.redAccent),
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
    if (choice == 'shotAnswer' && await _attach(n, 'answer') && mounted) {
      setState(() => _openAnswer.add(n.id));
    }
    if (choice == 'shotExplain' && await _attach(n, 'explain') && mounted) {
      setState(() => _openExplain.add(n.id));
    }
  }

  Future<void> _delete(Note n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이 문제를 지울까요?'),
        content: const Text('지운 문제는 되돌릴 수 없어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('지우기', style: TextStyle(color: Colors.redAccent)),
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('문제를 지웠어요.')),
    );
    // 폴더가 비면 폴더 목록으로 돌아가요.
    if (_notes.isEmpty) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.folder ?? '정리 전';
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
                    '${_notes.length}문제',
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
                  if (widget.folder == null &&
                      ai.available &&
                      Plan.instance.premium.value &&
                      _notes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: GoldOutlineButton(
                          label: '모두 AI로 정리하기',
                          onTap: () async {
                            for (final n in List.of(_notes)) {
                              await _organize(n);
                            }
                          },
                        ),
                      ),
                    ),
                  if (_notes.isEmpty && widget.folder != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Column(
                        children: [
                          const Text(
                            '아직 문제가 없어요.\n문제를 찍고 이 과목을 고르면 여기에 쌓여요.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, height: 1.6, color: _muted),
                          ),
                          const SizedBox(height: 16),
                          GoldOutlineButton(
                            label: '빈 폴더 지우기',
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
                      onExplain: () => _reveal(_openExplain, _notes[i], 'explain'),
                      onPickFolder: () => _move(_notes[i]),
                      onMore: () => _more(_notes[i]),
                      onOrganize: () => _organize(_notes[i]),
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
    required this.onMore,
    required this.onOrganize,
    required this.onPickFolder,
  });

  final int no;
  final Note note;
  final bool showAnswer, showExplain, showPhoto, working, explaining, aiAvailable;
  final VoidCallback onAnswer, onExplain, onMore, onOrganize, onPickFolder;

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
                  final w = long ? c.maxWidth : (c.maxWidth / 3).floorToDouble();
                  return Wrap(
                    runSpacing: 4,
                    children: [
                      for (var i = 0; i < note.choices.length; i++)
                        SizedBox(
                          width: w,
                          child: MathText(_mark(i, note.choices[i]), style: _choice),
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
                      GoldOutlineButton(
                        label: '정답',
                        selected: showAnswer,
                        onTap: onAnswer,
                      ),
                      GoldOutlineButton(
                        label: '해설',
                        selected: showExplain,
                        onTap: onExplain,
                      ),
                      if (explaining) ...[
                        const SizedBox(width: 8),
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 6),
                        const Flexible(
                          child: Text(
                            '풀이 쓰는 중…',
                            style: TextStyle(fontSize: 13, color: _muted),
                          ),
                        ),
                      ],
                      const Spacer(),
                      IconButton(
                        onPressed: onMore,
                        tooltip: '더 보기',
                        icon: const Icon(Icons.more_horiz, color: _muted),
                      ),
                    ],
                  )
                : working
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 10),
                        Text('AI가 문제를 깔끔하게 옮기는 중이에요…',
                            style: TextStyle(color: _muted)),
                      ],
                    ),
                  )
                : aiAvailable
                ? GoldOutlineButton(label: 'AI로 정리하기', onTap: onOrganize)
                : Row(
                    children: [
                      GoldOutlineButton(label: '과목 정하기', onTap: onPickFolder),
                      const Spacer(),
                      IconButton(
                        onPressed: onMore,
                        tooltip: '더 보기',
                        icon: const Icon(Icons.more_horiz, color: _muted),
                      ),
                    ],
                  ),
          ),
          if (showAnswer && filed && note.answer == null && note.answerImagePath != null)
            _AttachedPhoto(label: '정답', path: note.answerImagePath!),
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
                  const Text(
                    '정답',
                    style: TextStyle(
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
          if (showExplain && filed && note.explanation == null && note.explainImagePath != null)
            _AttachedPhoto(label: '해설', path: note.explainImagePath!),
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
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Text(
                        '사진이 흐리거나 잘려서 AI가 확신하지 못했어요.',
                        style: TextStyle(fontSize: 13, color: Colors.deepOrange),
                      ),
                    ),
                  MathText(
                    note.explanation ?? '해설이 아직 없어요.',
                    style: const TextStyle(fontSize: 14, height: 1.7, color: _ink),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 직접 찍어 붙인 정답·해설 사진.
class _AttachedPhoto extends StatelessWidget {
  const _AttachedPhoto({required this.label, required this.path});
  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 22, top: 8),
      padding: const EdgeInsets.all(10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: label == '정답' ? const Color(0xFFFBF6E6) : const Color(0xFFF3F6F8),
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
