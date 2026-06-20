import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';

class SettingsManager extends StateNotifier<AsyncValue<Settings>> {
  final Future<void> Function() _saveGame;

  SettingsManager({
    required Future<void> Function() saveGame,
  })  : _saveGame = saveGame,
        super(const AsyncValue.data(Settings()));

  void load(Settings settings) {
    state = AsyncValue.data(settings);
  }

  Future<void> _update(Settings Function(Settings current) updater) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(updater(current));
    await _saveGame();
  }

  Future<void> setMusic(bool enabled) => _update((s) => s.copyWith(musicEnabled: enabled));
  Future<void> setSoundEffects(bool enabled) => _update((s) => s.copyWith(soundEffectsEnabled: enabled));
  Future<void> setDamageNumbers(bool enabled) => _update((s) => s.copyWith(damageNumbersEnabled: enabled));
  Future<void> setLootPopups(bool enabled) => _update((s) => s.copyWith(lootPopupsEnabled: enabled));
  Future<void> setScreenShake(bool enabled) => _update((s) => s.copyWith(screenShakeEnabled: enabled));
  Future<void> setLowPerformanceMode(bool enabled) => _update((s) => s.copyWith(lowPerformanceModeEnabled: enabled));
  Future<void> setShowHpBars(bool enabled) => _update((s) => s.copyWith(showHpBarsEnabled: enabled));
  Future<void> setConfirmRebirth(bool enabled) => _update((s) => s.copyWith(confirmRebirthEnabled: enabled));
  Future<void> setAutoSave(bool enabled) => _update((s) => s.copyWith(autoSaveEnabled: enabled));
}
