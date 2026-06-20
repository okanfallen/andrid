import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/battle_pass/battle_pass_manager.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';

const List<Achievement> defaultAchievements = [
  Achievement(
    id: 'kill_100',
    title: 'Slayer',
    type: AchievementType.killEnemies,
    target: 100,
    rewardGold: 100,
  ),
  Achievement(
    id: 'reach_stage_10',
    title: 'Stage Master',
    type: AchievementType.reachStage,
    target: 10,
    rewardGems: 50,
  ),
  Achievement(
    id: 'earn_10000_gold',
    title: 'Wealthy',
    type: AchievementType.earnGold,
    target: 10000,
    rewardSouls: 10,
  ),
];

class AchievementManager extends StateNotifier<AsyncValue<List<Achievement>>> {
  final CurrencyManager _currencyManager;
  final BattlePassManager _battlePassManager;

  AchievementManager({
    required CurrencyManager currencyManager,
    required BattlePassManager battlePassManager,
  })  : _currencyManager = currencyManager,
        _battlePassManager = battlePassManager,
        super(const AsyncValue.data(defaultAchievements));

  Future<void> load(List<Achievement> achievements) async {
    final effective = achievements.isEmpty ? defaultAchievements : achievements;
    state = await AsyncValue.guard(() => Future.value(effective));
  }

  Future<void> check(PlayerStats stats) async {
    final current = state.valueOrNull ?? defaultAchievements;
    final updated = current.map((achievement) {
      if (achievement.claimed) return achievement;
      final completed = _isCompleted(achievement, stats);
      return completed
          ? achievement.copyWith(claimed: false)
          : achievement;
    }).toList();
    state = await AsyncValue.guard(() => Future.value(updated));
  }

  bool isCompleted(Achievement achievement, PlayerStats stats) {
    return _isCompleted(achievement, stats);
  }

  Future<void> claim(Achievement achievement, PlayerStats stats) async {
    final current = state.valueOrNull ?? [];
    if (!_isCompleted(achievement, stats) || achievement.claimed) return;
    await _currencyManager.addGold(achievement.rewardGold);
    await _currencyManager.addGems(achievement.rewardGems);
    await _currencyManager.addSouls(achievement.rewardSouls);
    await _battlePassManager.addXp(100);
    final updated = current.map((a) {
      if (a.id == achievement.id) return a.copyWith(claimed: true);
      return a;
    }).toList();
    state = await AsyncValue.guard(() => Future.value(updated));
  }

  static bool _isCompleted(Achievement achievement, PlayerStats stats) {
    return switch (achievement.type) {
      AchievementType.killEnemies => stats.enemiesKilled >= achievement.target,
      AchievementType.reachStage => stats.highestStage >= achievement.target,
      AchievementType.earnGold => stats.totalGoldEarned >= achievement.target,
    };
  }
}
