import 'package:shared_preferences/shared_preferences.dart';

/// Ids of notices the student has read, kept on the device so the read state
/// survives an app restart even though the mock server starts fresh.
class ReadFlagsStore {
  ReadFlagsStore(this._prefs);

  static const storageKey = 'notices.read_ids';

  final SharedPreferences _prefs;

  Set<String> readIds() =>
      (_prefs.getStringList(storageKey) ?? const []).toSet();

  Future<void> markRead(Iterable<String> ids) async {
    final next = readIds()..addAll(ids);
    await _prefs.setStringList(storageKey, next.toList()..sort());
  }
}
