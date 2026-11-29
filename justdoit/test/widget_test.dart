import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:justdoit/main.dart';
import 'package:justdoit/services/storage_helper.dart';
import 'package:justdoit/team_crud_template.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder keyed(String value) => find.byKey(ValueKey(value));

Future<void> press(WidgetTester t, Finder button) async {
  await t.pump(const Duration(seconds: 5));
  await t.pumpAndSettle();
  if (button.evaluate().isEmpty) {
    await t.scrollUntilVisible(button, 140,
        scrollable: find.byType(Scrollable).first);
  }
  await t.ensureVisible(button);
  await t.pumpAndSettle();
  await t.tap(button);
  await t.pumpAndSettle();
}

Future<void> startPhone(WidgetTester t) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 640);
  addTearDown(t.view.reset);
  await t.pumpWidget(const JustDoItApp());
  await t.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
      'Blank names show warnings and the editor scrolls above the keyboard',
      (t) async {
    await startPhone(t);
    t.view.viewInsets = const FakeViewPadding(bottom: 295);
    await t.enterText(keyed('profileName'), '   ');
    await press(t, keyed('continueLogin'));
    expect(find.text('Enter your name to continue.'), findsOneWidget);
    await t.enterText(keyed('profileName'), ' Alex ');
    t.view.resetViewInsets();
    await press(t, keyed('continueLogin'));
    expect(find.text('Logged In: Alex'), findsOneWidget);
    await press(t, keyed('addCompetition'));
    t.view.viewInsets = const FakeViewPadding(bottom: 295);
    await t.enterText(keyed('competitionName'), '   ');
    await t.scrollUntilVisible(keyed('saveCompetition'), 100,
        scrollable: find.byType(Scrollable).first);
    await press(t, keyed('saveCompetition'));
    expect(find.text('Enter a competition name.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'A custom competition survives restart and can be edited and deleted',
      (t) async {
    await startPhone(t);
    await t.enterText(keyed('profileName'), 'Alex');
    await press(t, keyed('continueLogin'));
    await press(t, keyed('addCompetition'));
    await t.enterText(keyed('competitionName'), 'School Science Fair');
    await press(t, find.widgetWithText(ChoiceChip, 'Science'));
    await t.enterText(keyed('entryFee'), '25000');
    await press(t, keyed('saveCompetition'));
    expect(find.text('School Science Fair'), findsOneWidget);
    expect(find.text('Science · ${formatRupiah(25000)}'), findsOneWidget);
    await press(t, find.byTooltip('Edit School Science Fair'));
    await t.enterText(keyed('competitionName'), 'District Science Fair');
    await press(t, keyed('saveCompetition'));
    expect(find.text('District Science Fair'), findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(const JustDoItApp());
    await t.pumpAndSettle();
    expect(t.widget<TextField>(keyed('profileName')).controller!.text, 'Alex');
    await press(t, keyed('continueLogin'));
    await press(t, find.byTooltip('Open cart'));
    await press(t, find.byTooltip('Delete District Science Fair'));
    expect(find.text('Your list is empty'), findsOneWidget);
    expect(await StorageHelper(profileName: 'Alex').readCustomItems(), isEmpty);
  });

  testWidgets('Checkout keeps the list on cancel and clears it on confirmation',
      (t) async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'Alex',
      'team_items_list': <String>['Debate club']
    });
    await startPhone(t);
    await press(t, keyed('continueLogin'));
    await press(
        t,
        find.text(
            'Register · ${formatRupiah(competitionCatalog.first.price)}'));
    final storage = StorageHelper(profileName: 'Alex');
    expect((await storage.readCustomItems()).length, 2);
    await press(t, find.text('Checkout'));
    await press(t, find.text('Cancel'));
    expect((await storage.readCustomItems()).length, 2);
    await press(t, find.text('Checkout'));
    await press(t, find.text('Confirm'));
    expect(await storage.readCustomItems(), isEmpty);
    expect(find.text('Your list is empty'), findsOneWidget);
  });
}
