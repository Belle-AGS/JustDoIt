import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../team_crud_template.dart';

/// Device-local registration lists, one for each saved student name.
class StorageHelper {
  StorageHelper({this.profileName});

  final String? profileName;
  static const _profileKey = 'justdoit.profileName';
  static const _oldItemsKey = 'justdoit.customCompetitions';
  static const _classroomName = 'user_name';
  static const _classroomItems = 'team_items_list';

  // Separate screen instances can submit operations before a prior write finishes.
  static Future<void>? _pending;

  Future<T> _serialized<T>(Future<T> Function(SharedPreferences) action) {
    final result = (_pending ?? Future<void>.value()).then((_) async {
      final prefs = await SharedPreferences.getInstance();
      try {
        return await action(prefs);
      } catch (_) {
        // setString updates the preferences cache before the platform acknowledges
        // the write. Discard that optimistic value if the platform rejected it.
        await prefs.reload();
        rethrow;
      }
    });
    final tail =
        result.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    _pending = tail;
    tail.then((_) {
      if (identical(_pending, tail)) _pending = null;
    });
    return result;
  }

  String? _name(SharedPreferences prefs, String key) {
    final value = prefs.get(key);
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  String _itemsKey(String name) =>
      'justdoit.registrations.${Uri.encodeComponent(name.trim().toLowerCase())}';

  Future<void> _check(Future<bool> result) async {
    if (!await result) {
      throw StateError('Could not save changes on this device.');
    }
  }

  Future<String?> readProfileName() => _serialized((prefs) async =>
      _name(prefs, _profileKey) ?? _name(prefs, _classroomName));

  Future<void> saveProfileName(String name) => _serialized((prefs) async {
        final clean = name.trim();
        if (clean.isEmpty) throw ArgumentError('Enter a profile name.');
        await _migrate(prefs, clean);
        await _check(prefs.setString(_profileKey, clean));
      });

  List<Competition> _decode(Object? raw) {
    if (raw == null) return [];
    if (raw is! String) throw const FormatException('Unreadable saved list.');
    final decoded = jsonDecode(raw);
    if (decoded is! List) throw const FormatException('Unreadable saved list.');
    final items = <String, Competition>{};
    for (final record in decoded.whereType<Map<String, dynamic>>()) {
      try {
        final item = Competition.fromJson(record);
        items[item.id] = item;
      } on FormatException {
        // A damaged individual record must not hide the rest of the list.
        continue;
      }
    }
    return items.values.toList();
  }

  Future<void> _write(
          SharedPreferences prefs, String key, List<Competition> items) =>
      _check(prefs.setString(
          key, jsonEncode(items.map((e) => e.toJson()).toList())));

  Future<List<Competition>> _readList(
      SharedPreferences prefs, String key) async {
    final raw = prefs.get(key);
    try {
      return _decode(raw);
    } on FormatException {
      // Keep the original value for recovery before starting a fresh list.
      await _check(prefs.setString('$key.recovery', jsonEncode(raw)));
      await _write(prefs, key, []);
      return [];
    }
  }

  Future<void> _migrate(SharedPreferences prefs, String fallbackName) async {
    // Migrate the original device-wide list before switching to a new student.
    for (final oldKey in [_oldItemsKey, _classroomItems]) {
      final raw = prefs.get(oldKey);
      if (raw == null) continue;
      final classroom = oldKey == _classroomItems;
      final owner = _name(prefs, classroom ? _classroomName : _profileKey) ??
          fallbackName;
      final key = _itemsKey(owner);
      final current = await _readList(prefs, key);
      final imported = <Competition>[];
      if (classroom) {
        if (raw is! List) {
          await _check(prefs.setString('$oldKey.recovery', jsonEncode(raw)));
          await _check(prefs.remove(oldKey));
          continue;
        }
        for (var i = 0; i < raw.length; i++) {
          final name = raw[i];
          if (name is! String || name.trim().isEmpty) continue;
          final match = competitionCatalog.where(
            (c) => c.name.toLowerCase() == name.trim().toLowerCase(),
          );
          imported.add(match.isNotEmpty
              ? match.first
              : Competition.custom(
                  id: 'classroom-$i',
                  name: name.trim(),
                  category: 'General',
                ));
        }
      } else {
        imported.addAll(await _readList(prefs, oldKey));
      }
      final known = current.map((e) => e.id).toSet();
      current.addAll(imported.where((e) => known.add(e.id)));
      await _write(prefs, key, current);
      await _check(prefs.remove(oldKey));
    }
  }

  Future<String> _activeKey(SharedPreferences prefs) async {
    final name = profileName ??
        _name(prefs, _profileKey) ??
        _name(prefs, _classroomName);
    if (name == null || name.trim().isEmpty) {
      throw StateError('Choose a profile first.');
    }
    await _migrate(prefs, name);
    return _itemsKey(name);
  }

  Future<List<Competition>> readCustomItems() => _serialized((prefs) async {
        final key = await _activeKey(prefs);
        return _readList(prefs, key);
      });

  Future<void> _change(void Function(List<Competition>) change) =>
      _serialized((prefs) async {
        final key = await _activeKey(prefs);
        final items = await _readList(prefs, key);
        change(items);
        await _write(prefs, key, items);
      });

  Future<void> createCustomItem(Competition item) => _change((items) {
        if (item.name.trim().isEmpty) {
          throw ArgumentError('Enter a competition name.');
        }
        if (items.every((e) => e.id != item.id)) items.add(item);
      });

  Future<void> updateCustomItem(Competition item) => _change((items) {
        if (item.name.trim().isEmpty) {
          throw ArgumentError('Enter a competition name.');
        }
        final index = items.indexWhere((e) => e.id == item.id);
        if (index < 0) {
          throw StateError('This competition is no longer in your list.');
        }
        items[index] = item;
      });

  Future<void> deleteCustomItem(String id) =>
      _change((items) => items.removeWhere((e) => e.id == id));

  Future<void> clearCustomItems() => _change((items) => items.clear());
}
