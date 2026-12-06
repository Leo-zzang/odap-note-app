import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odap_note/lang.dart';
import 'package:odap_note/note_store.dart';
import 'package:odap_note/similar_screen.dart';

/// 유사문제 화면: 미리 받아 둔 3문제로 채점 흐름과 "쉬운 문제 2개 더" 버튼을 확인해요.
Note _note() =>
    Note(
        id: '1',
        imagePath: '/none.jpg',
        ocrText: '',
        createdAt: DateTime(2026, 12, 6),
      )
      ..stem = r'$2x+3=7$ 일 때 $x$의 값은?'
      ..similar = [
        SimilarProblem(
          kind: 'twin',
          stem: r'$2x+5=9$ 일 때 $x$는?',
          choices: ['1', '2', '3'],
          answerIndex: 1,
          answer: '② 2',
          explanation: '양변에서 5를 빼고 2로 나눠요.',
        ),
        SimilarProblem(
          kind: 'variant',
          stem: r'$3x-1=8$ 일 때 $x$는?',
          choices: ['2', '3', '4'],
          answerIndex: 1,
          answer: '② 3',
          explanation: '양변에 1을 더하고 3으로 나눠요.',
        ),
        SimilarProblem(
          kind: 'harder',
          stem: r'$2(x+1)=10$ 일 때 $x$를 구하세요.',
          choices: const [],
          answerIndex: -1,
          answer: '4',
          explanation: r'괄호를 풀면 $2x+2=10$.',
        ),
      ];

Widget _app(Note note, String code) => MaterialApp(
  locale: Locale(code),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: SimilarScreen(note: note),
);

void main() {
  testWidgets('JSON으로 저장했다가 다시 읽어도 유사문제가 그대로예요', (tester) async {
    final n = _note()..similar.first.correct = true;
    final back = Note.fromJson(n.toJson());
    expect(back.similar.length, 3);
    expect(back.similar.first.correct, isTrue);
    expect(back.similar.last.multipleChoice, isFalse);
  });

  testWidgets('또 틀리면 쉬운 문제 2개 더 풀기 버튼이 나와요', (tester) async {
    final note = _note();
    await tester.pumpWidget(_app(note, 'ko'));
    await tester.pumpAndSettle();
    final t = lookupAppLocalizations(const Locale('ko'));
    expect(find.text('1. ${t.similarKindTwin}'), findsOneWidget);

    // 1번: 틀린 보기, 2번: 맞는 보기
    await tester.tap(find.textContaining('① 1'));
    await tester.pumpAndSettle();
    expect(note.similar[0].correct, isFalse);
    await tester.ensureVisible(find.textContaining('② 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('② 3'));
    await tester.pumpAndSettle();
    expect(note.similar[1].correct, isTrue);

    // 3번(주관식): 정답 보기 → 맞았어요
    await tester.ensureVisible(find.text(t.similarShowAnswer));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.similarShowAnswer));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(t.similarIGotIt));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.similarIGotIt));
    await tester.pumpAndSettle();
    expect(note.similar[2].correct, isTrue);

    await tester.ensureVisible(find.text(t.similarMoreEasy));
    await tester.pumpAndSettle();
    expect(find.text(t.similarSomeWrong), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final code in AppLang.names.keys) {
    testWidgets('모두 맞히면 칭찬 문구가 나와요 ($code)', (tester) async {
      final note = _note();
      for (final p in note.similar) {
        p.correct = true;
      }
      await tester.pumpWidget(_app(note, code));
      await tester.pumpAndSettle();
      final t = lookupAppLocalizations(Locale(code));
      await tester.scrollUntilVisible(find.text(t.similarAllCorrect), 300);
      expect(find.text(t.similarAllCorrect), findsOneWidget);
      expect(find.text(t.similarMoreEasy), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
