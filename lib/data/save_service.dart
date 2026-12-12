import 'package:hive_ce_flutter/hive_flutter.dart';

class SaveService {
  static const String _boxName = 'broken_toy_save_v1';
  static const String _stateKey = 'game_state';
  static const int currentSchemaVersion = 2;

  Box<dynamic>? _box;

  Future<void> init() async {
    try {
      await Hive.initFlutter();
      _box = await Hive.openBox<dynamic>(_boxName);
    } catch (_) {
      // Headless / widget test environments without path_provider channel.
    }
  }

  Future<void> saveRawState(Map<String, dynamic> data) async {
    final box = _box;
    if (box == null) return;
    final payload = Map<String, dynamic>.from(data)
      ..['schemaVersion'] = currentSchemaVersion
      ..['lastSavedMs'] = DateTime.now().millisecondsSinceEpoch;
    await box.put(_stateKey, payload);
  }

  Map<String, dynamic>? loadRawState() {
    final box = _box;
    if (box == null) return null;
    final raw = box.get(_stateKey);
    if (raw is! Map) return null;
    return migrateSaveData(Map<String, dynamic>.from(raw));
  }

  Future<void> clearSave() async {
    await _box?.delete(_stateKey);
  }

  /// Migrates older save schemas to [currentSchemaVersion].
  static Map<String, dynamic> migrateSaveData(Map<String, dynamic> raw) {
    final migrated = Map<String, dynamic>.from(raw);
    final version = (migrated['schemaVersion'] as int?) ?? 1;

    if (version < 2) {
      migrated.putIfAbsent('mutationStage', () => 1);
      migrated.putIfAbsent('rebirthCount', () => 0);
      migrated.putIfAbsent('permanentUpgrades', () => <String, int>{});
      migrated.putIfAbsent('houseLevels', () => <String, int>{});
      migrated.putIfAbsent('discoveredStories', () => <String>[]);
      migrated.putIfAbsent('unlockedAchievements', () => <String>[]);
      migrated['schemaVersion'] = 2;
    }

    return migrated;
  }
}
