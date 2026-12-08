import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odap_note/consent.dart';
import 'package:odap_note/lang.dart';
import 'package:odap_note/main.dart';
import 'package:odap_note/role.dart';

/// 지원하는 모든 언어로 첫 화면과 언어 고르기 창이 오류 없이 뜨는지 확인해요.
void main() {
  // 역할·결제 안내·나이 확인을 이미 마친 학생의 첫 화면.
  setUp(() {
    AppRole.role.value = AppRole.student;
    AppRole.payIntroSeen.value = true;
    Consent.decided.value = true;
  });

  for (final code in AppLang.names.keys) {
    testWidgets('첫 화면이 $code 언어로 열려요', (tester) async {
      AppLang.chosen.value = code;
      await tester.pumpWidget(const OdapNoteApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final t = lookupAppLocalizations(Locale(code));
      expect(find.bySemanticsLabel(t.takePhoto), findsOneWidget);

      // 언어 버튼 → 아래에서 올라오는 창 (Material 위젯 문구를 써요)
      await tester.tap(find.byIcon(Icons.language));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(t.systemLanguage), findsOneWidget);
    });
  }
}
