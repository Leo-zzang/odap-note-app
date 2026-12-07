import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:odap_note/lang.dart';
import 'package:odap_note/main.dart';
import 'package:odap_note/role.dart';

/// 지원하는 모든 언어로 첫 화면과 언어 고르기 창이 오류 없이 뜨는지 확인해요.
void main() {
  for (final code in AppLang.names.keys) {
    testWidgets('첫 화면이 $code 언어로 열려요', (tester) async {
      AppLang.chosen.value = code;
      AppRole.role.value = AppRole.student;
      AppRole.payIntroSeen.value = true;
      await tester.pumpWidget(const OdapNoteApp());
      // 복습 카드는 불러오는 동안 빙글빙글 돌아서 pumpAndSettle 대신 시간을 넘겨요.
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      final t = lookupAppLocalizations(Locale(code));
      // 학생 첫 화면: 가운데 큰 [오답 찍기] 버튼
      expect(find.bySemanticsLabel(t.homeSnap), findsOneWidget);

      // 언어 버튼 → 아래에서 올라오는 창 (Material 위젯 문구를 써요)
      await tester.tap(find.byIcon(Icons.language));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.text(t.systemLanguage), findsOneWidget);
    });
  }

  // 선생님·학부모 첫 화면도 오류 없이 떠요 (무료면 프리미엄 안내 카드).
  for (final role in [AppRole.teacher, AppRole.parent]) {
    testWidgets('$role 첫 화면이 열려요', (tester) async {
      AppLang.chosen.value = 'ko';
      AppRole.role.value = role;
      AppRole.payIntroSeen.value = true;
      await tester.pumpWidget(const OdapNoteApp());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      final t = lookupAppLocalizations(const Locale('ko'));
      expect(
        find.text(
          role == AppRole.teacher ? t.teacherPaidTitle : t.parentPaidTitle,
        ),
        findsOneWidget,
      );
    });
  }
}
