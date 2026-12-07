import 'package:material_ui/material_ui.dart';

import 'lang.dart';

/// 문제를 옮길 폴더 고르기. 고르면 (학년, 과목)을, 취소하면 null을 돌려줘요.
Future<(String, String)?> pickFolder(
  BuildContext context, {
  required List<(String, String)> folders,
  String? currentLevel,
  String? currentSubject,
  String? title,
}) {
  return showModalBottomSheet<(String, String)>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                title ?? context.l10n.moveToWhichFolder,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            for (final (level, subject) in folders)
              ListTile(
                leading: const Icon(Icons.folder_rounded),
                title: Text(subject),
                subtitle: Text(level),
                trailing: level == currentLevel && subject == currentSubject
                    ? Text(context.l10n.currentFolder)
                    : null,
                enabled: !(level == currentLevel && subject == currentSubject),
                onTap: () => Navigator.pop(context, (level, subject)),
              ),
            ListTile(
              leading: const Icon(Icons.create_new_folder_outlined),
              title: Text(context.l10n.newFolder),
              onTap: () async {
                final made = await newFolderDialog(context, currentLevel);
                if (made != null && context.mounted) {
                  Navigator.pop(context, made);
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

/// 새 과목 폴더 만들기. 학년(시험)은 비워도 돼요.
Future<(String, String)?> newFolderDialog(
  BuildContext context,
  String? level,
) {
  final levelCtrl = TextEditingController(text: level);
  final subjectCtrl = TextEditingController();
  return showDialog<(String, String)>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.newFolderTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: levelCtrl,
            decoration: InputDecoration(
              labelText: context.l10n.levelFieldLabel,
              hintText: context.l10n.levelFieldHint,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: subjectCtrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: context.l10n.subjectFieldLabel,
              hintText: context.l10n.subjectFieldHint,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final l = levelCtrl.text.trim();
            final s = subjectCtrl.text.trim();
            if (s.isEmpty) return;
            Navigator.pop(context, (l.isEmpty ? context.l10n.myLevelDefault : l, s));
          },
          child: Text(context.l10n.create),
        ),
      ],
    ),
  );
}
