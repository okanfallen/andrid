import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';

class PlayerStatsManager extends StateNotifier<AsyncValue<PlayerStats>> {
  Timer? _playTimer;

  PlayerStatsManager() : super(const AsyncValue.data(PlayerStats()));

  PlayerStats? get current => state.valueOrNull;

  Future<void> load(PlayerStats stats) async {
    state = await AsyncValue.guard(() => Future.value(stats));
  }

  void startPlayTimer() {
    _playTimer?.cancel();
    _playTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      addPlayTime(const Duration(minutes: 1));
    });
  }

  void stopPlayTimer() {
    _playTimer?.cancel();
    _playTimer = null;
  }

  Future<void> addPlayTime(Duration duration) async {
    final current = state.valueOrNull;
    if (current == null) return;
    await updateStats(
      current.copyWith(totalPlayTimeSeconds: current.totalPlayTimeSeconds + duration.inSeconds),
    );
  }

  @override
  void dispose() {
    stopPlayTimer();
    super.dispose();
  }

  Future<void> updateStats(PlayerStats stats) async {
    state = await AsyncValue.guard(() => Future.value(stats));
  }

  Future<void> recordEnemyKill({int count = 1}) async {
    final current = state.valueOrNull;
    if (current == null) return;
    await updateStats(current.copyWith(enemiesKilled: current.enemiesKilled + count));
  }

  Future<void> recordGoldEarned(int amount) async {
    final current = state.valueOrNull;
    if (current == null) return;
    await updateStats(current.copyWith(totalGoldEarned: current.totalGoldEarned + amount));
  }

  Future<void> recordStage(int stageIndex, int wave) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final newStage = stageIndex > current.highestStage ? stageIndex : current.highestStage;
    final newWave = wave > current.highestWave ? wave : current.highestWave;
    await updateStats(current.copyWith(highestStage: newStage, highestWave: newWave));
  }

  Future<void> recordChestOpened() async {
    final current = state.valueOrNull;
    if (current == null) return;
    await updateStats(current.copyWith(chestsOpened: current.chestsOpened + 1));
  }

  Future<void> recordRebirth() async {
    final current = state.valueOrNull;
    if (current == null) return;
    await updateStats(current.copyWith(rebirths: current.rebirths + 1));
  }
}
