import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odap_note/consent.dart';
import 'package:odap_note/lang.dart';
import 'package:odap_note/main.dart';
import 'package:odap_note/role.dart';

/// 학생으로 처음 열면 나이 확인 → 14세 미만이면 보호자 동의 화면이 나오고,
/// 동의 전에는 서버 기능이 막히는지 확인해요.
void main() {
  setUp(() {
    AppRole.role.value = AppRole.student;
    AppRole.payIntroSeen.value = true;
    Consent.decided.value = false;
    Consent.under14 = false;
    Consent.guardianAt = null;
  });

  for (final code in AppLang.names.keys) {
    testWidgets('$code: 14세 미만은 보호자가 체크해야 동의 버튼이 눌려요', (tester) async {
      AppLang.chosen.value = code;
      final t = lookupAppLocalizations(Locale(code));
      await tester.pumpWidget(const OdapNoteApp());
      await tester.pumpAndSettle();
      expect(find.text(t.consentAgeTitle), findsOneWidget);

      await tester.tap(find.text(t.consentUnder14));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(t.consentGuardianTitle), findsOneWidget);

      FilledButton agree() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, t.consentAgree),
      );
      expect(agree().onPressed, isNull);
      expect(Consent.allowed, isTrue); // 아직 나이 확정 전

      await tester.scrollUntilVisible(
        find.byType(Checkbox),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(agree().onPressed, isNotNull);

      await tester.tap(find.text(t.consentAgree));
      await tester.pumpAndSettle();
      expect(Consent.allowed, isTrue);
      expect(Consent.guardianAt, isNotNull);
      expect(find.bySemanticsLabel(t.takePhoto), findsOneWidget);
    });
  }

  testWidgets('[나중에]를 고르면 앱은 쓰지만 서버 기능은 막혀요', (tester) async {
    AppLang.chosen.value = 'ko';
    final t = lookupAppLocalizations(const Locale('ko'));
    await tester.pumpWidget(const OdapNoteApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.consentUnder14));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.consentSkip));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(t.takePhoto), findsOneWidget);
    expect(Consent.allowed, isFalse);
    expect(() => Consent.check(), throwsA(t.consentNeeded));
  });

  testWidgets('14세 이상은 바로 첫 화면으로 가요', (tester) async {
    AppLang.chosen.value = 'ko';
    final t = lookupAppLocalizations(const Locale('ko'));
    await tester.pumpWidget(const OdapNoteApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.consentOver14));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(t.takePhoto), findsOneWidget);
    expect(Consent.allowed, isTrue);
  });

  test('선생님·학부모는 묻지 않아요', () {
    AppRole.role.value = AppRole.teacher;
    expect(Consent.needsScreen, isFalse);
    expect(Consent.allowed, isTrue);
  });
}
