import 'package:equatable/equatable.dart';

class Settings extends Equatable {
  final bool musicEnabled;
  final bool soundEffectsEnabled;
  final bool damageNumbersEnabled;
  final bool lootPopupsEnabled;
  final bool screenShakeEnabled;
  final bool lowPerformanceModeEnabled;
  final bool showHpBarsEnabled;
  final bool confirmRebirthEnabled;
  final bool autoSaveEnabled;

  const Settings({
    this.musicEnabled = true,
    this.soundEffectsEnabled = true,
    this.damageNumbersEnabled = true,
    this.lootPopupsEnabled = true,
    this.screenShakeEnabled = true,
    this.lowPerformanceModeEnabled = false,
    this.showHpBarsEnabled = true,
    this.confirmRebirthEnabled = true,
    this.autoSaveEnabled = true,
  });

  Settings copyWith({
    bool? musicEnabled,
    bool? soundEffectsEnabled,
    bool? damageNumbersEnabled,
    bool? lootPopupsEnabled,
    bool? screenShakeEnabled,
    bool? lowPerformanceModeEnabled,
    bool? showHpBarsEnabled,
    bool? confirmRebirthEnabled,
    bool? autoSaveEnabled,
  }) {
    return Settings(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      damageNumbersEnabled: damageNumbersEnabled ?? this.damageNumbersEnabled,
      lootPopupsEnabled: lootPopupsEnabled ?? this.lootPopupsEnabled,
      screenShakeEnabled: screenShakeEnabled ?? this.screenShakeEnabled,
      lowPerformanceModeEnabled: lowPerformanceModeEnabled ?? this.lowPerformanceModeEnabled,
      showHpBarsEnabled: showHpBarsEnabled ?? this.showHpBarsEnabled,
      confirmRebirthEnabled: confirmRebirthEnabled ?? this.confirmRebirthEnabled,
      autoSaveEnabled: autoSaveEnabled ?? this.autoSaveEnabled,
    );
  }

  @override
  List<Object?> get props => [
        musicEnabled,
        soundEffectsEnabled,
        damageNumbersEnabled,
        lootPopupsEnabled,
        screenShakeEnabled,
        lowPerformanceModeEnabled,
        showHpBarsEnabled,
        confirmRebirthEnabled,
        autoSaveEnabled,
      ];
}
