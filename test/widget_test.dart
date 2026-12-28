import 'package:chips_and_triks/app.dart';
import 'package:chips_and_triks/l10n/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppBar показывает заголовок приложения', (WidgetTester tester) async {
    await tester.pumpWidget(const ChipsApp());

    expect(find.text(AppStrings.appTitle), findsOneWidget);

    await tester.pumpAndSettle();
  });
}
