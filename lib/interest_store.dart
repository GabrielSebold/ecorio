import 'package:shared_preferences/shared_preferences.dart';

abstract class InterestStore {
  Future<Set<int>> load();
  Future<void> save(Set<int> interests);
}

class LocalInterestStore implements InterestStore {
  final _preferences = SharedPreferencesAsync();
  static const _key = 'ecorio.campaign_interests.v1';

  @override
  Future<Set<int>> load() async {
    final values = await _preferences.getStringList(_key) ?? [];
    return values
        .map(int.tryParse)
        .whereType<int>()
        .where((id) => id >= 0 && id < 2)
        .toSet();
  }

  @override
  Future<void> save(Set<int> interests) => _preferences.setStringList(
    _key,
    interests.map((id) => id.toString()).toList()..sort(),
  );
}
