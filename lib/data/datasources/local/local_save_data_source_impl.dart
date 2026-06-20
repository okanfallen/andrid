import 'dart:convert';

import 'package:idle_rpg/core/core.dart';
import 'package:idle_rpg/data/data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalSaveDataSourceImpl implements LocalSaveDataSource {
  final SharedPreferences _preferences;

  LocalSaveDataSourceImpl({required SharedPreferences preferences})
      : _preferences = preferences;

  @override
  Future<Map<String, dynamic>?> read() async {
    final jsonString = _preferences.getString(AppConstants.saveKey);
    if (jsonString == null) return null;
    return json.decode(jsonString) as Map<String, dynamic>;
  }

  @override
  Future<void> write(Map<String, dynamic> data) async {
    await _preferences.setString(
      AppConstants.saveKey,
      json.encode(data),
    );
  }

  @override
  Future<void> delete() async {
    await _preferences.remove(AppConstants.saveKey);
  }
}
