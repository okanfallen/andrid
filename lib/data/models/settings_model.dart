import 'package:idle_rpg/domain/domain.dart';

class SettingsModel extends Settings {
  const SettingsModel({
    super.musicEnabled,
    super.soundEffectsEnabled,
    super.damageNumbersEnabled,
    super.lootPopupsEnabled,
    super.screenShakeEnabled,
    super.lowPerformanceModeEnabled,
    super.showHpBarsEnabled,
    super.confirmRebirthEnabled,
    super.autoSaveEnabled,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      musicEnabled: json['musicEnabled'] as bool? ?? true,
      soundEffectsEnabled: json['soundEffectsEnabled'] as bool? ?? true,
      damageNumbersEnabled: json['damageNumbersEnabled'] as bool? ?? true,
      lootPopupsEnabled: json['lootPopupsEnabled'] as bool? ?? true,
      screenShakeEnabled: json['screenShakeEnabled'] as bool? ?? true,
      lowPerformanceModeEnabled: json['lowPerformanceModeEnabled'] as bool? ?? false,
      showHpBarsEnabled: json['showHpBarsEnabled'] as bool? ?? true,
      confirmRebirthEnabled: json['confirmRebirthEnabled'] as bool? ?? true,
      autoSaveEnabled: json['autoSaveEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'musicEnabled': musicEnabled,
      'soundEffectsEnabled': soundEffectsEnabled,
      'damageNumbersEnabled': damageNumbersEnabled,
      'lootPopupsEnabled': lootPopupsEnabled,
      'screenShakeEnabled': screenShakeEnabled,
      'lowPerformanceModeEnabled': lowPerformanceModeEnabled,
      'showHpBarsEnabled': showHpBarsEnabled,
      'confirmRebirthEnabled': confirmRebirthEnabled,
      'autoSaveEnabled': autoSaveEnabled,
    };
  }
}
