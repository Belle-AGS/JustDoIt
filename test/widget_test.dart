import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// If your pubspec.yaml "name:" is not ags_flutter_starter, change it here.
import 'package:ags_flutter_starter/main.dart';

void main() {
  testWidgets('JustDoIt smoke test: login screen shows the app name', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('JustDoIt'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
  });
}
