import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:justdoit/services/storage_helper.dart';
import 'package:justdoit/team_crud_template.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
      'migration keeps valid records with the original student when the name changes',
      () async {
    final original = competitionCatalog.first.copyWith(name: 'My math entry');
    SharedPreferences.setMockInitialValues({
      'justdoit.profileName': 'Alex',
      'justdoit.customCompetitions': jsonEncode([
        original.toJson(),
        {'id': 'bad'},
        'invalid',
      ]),
    });

    final active = StorageHelper();
    await active.saveProfileName('Sam');
    expect(await active.readProfileName(), 'Sam');
    expect(await active.readCustomItems(), isEmpty);
    final saved = await StorageHelper(profileName: 'alex').readCustomItems();
    expect(saved.single.name, original.name);
    expect(saved.single.price, original.price);
    expect(
        (await SharedPreferences.getInstance())
            .containsKey('justdoit.customCompetitions'),
        isFalse);
  });

  test('classroom migration restores a saved name and saved rows only once',
      () async {
    final catalogItem = competitionCatalog.first;
    SharedPreferences.setMockInitialValues({
      'user_name': 'Alex',
      'team_items_list': <String>['Poster contest', '', catalogItem.name],
    });

    final storage = StorageHelper();
    expect(await storage.readProfileName(), 'Alex');
    await storage.saveProfileName('Alex');
    final rows = await storage.readCustomItems();
    expect(rows.map((row) => row.name), ['Poster contest', catalogItem.name]);
    expect(rows.first.price, 0);
    expect(rows.last.id, catalogItem.id);
    expect(rows.last.price, catalogItem.price);
    await storage.deleteCustomItem(rows.first.id);
    await storage.saveProfileName('Alex');
    expect((await storage.readCustomItems()).single.id, catalogItem.id);
  });

  test(
      'malformed legacy payload is backed up and the list can accept new entries',
      () async {
    SharedPreferences.setMockInitialValues({
      'justdoit.profileName': 'Alex',
      'justdoit.customCompetitions': '{broken',
    });
    final storage = StorageHelper();
    final item = competitionCatalog.first;
    expect(await storage.readCustomItems(), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(jsonDecode(prefs.getString('justdoit.customCompetitions.recovery')!),
        '{broken');
    await storage.createCustomItem(item);
    expect((await storage.readCustomItems()).single.id, item.id);
  });

  test(
      'overlapping writes preserve order across helper instances and isolate profiles',
      () async {
    SharedPreferences.setMockInitialValues({});
    final alex = StorageHelper(profileName: 'Alex');
    final another = StorageHelper(profileName: 'Alex');
    final sam = StorageHelper(profileName: 'Sam');
    final first = competitionCatalog.first;
    final last = competitionCatalog.last;
    await Future.wait([
      alex.createCustomItem(first),
      another.createCustomItem(last),
      alex.updateCustomItem(last.copyWith(name: 'Debate finals')),
      sam.createCustomItem(first),
      another.deleteCustomItem(first.id),
    ]);
    final remaining = (await alex.readCustomItems()).single;
    expect(remaining.id, last.id);
    expect(remaining.name, 'Debate finals');
    await alex.clearCustomItems();
    expect(await alex.readCustomItems(), isEmpty);
    expect((await sam.readCustomItems()).single.id, first.id);
  });

  test('invalid writes are rejected without blocking later saves', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageHelper(profileName: 'Alex');
    await expectLater(storage.saveProfileName('  '), throwsArgumentError);
    await expectLater(
        storage.createCustomItem(competitionCatalog.first.copyWith(name: '  ')),
        throwsArgumentError);
    expect(await storage.readCustomItems(), isEmpty);
    await storage.createCustomItem(competitionCatalog.last);
    expect((await storage.readCustomItems()).single.id,
        competitionCatalog.last.id);
  });
}
