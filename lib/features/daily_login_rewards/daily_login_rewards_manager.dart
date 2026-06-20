import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';
import 'package:idle_rpg/features/inventory/inventory_manager.dart';
import 'package:idle_rpg/features/stage/stage_manager.dart';

class DailyLoginRewardsManager extends StateNotifier<AsyncValue<DailyLoginRewards>> {
  static final Random _random = Random();

  final CurrencyManager _currencyManager;
  final InventoryManager _inventoryManager;
  final StageManager _stageManager;
  final GenerateLoot _generateLoot;
  final Future<void> Function() _saveGame;

  DailyLoginRewardsManager({
    required CurrencyManager currencyManager,
    required InventoryManager inventoryManager,
    required StageManager stageManager,
    required GenerateLoot generateLoot,
    required Future<void> Function() saveGame,
  })  : _currencyManager = currencyManager,
        _inventoryManager = inventoryManager,
        _stageManager = stageManager,
        _generateLoot = generateLoot,
        _saveGame = saveGame,
        super(const AsyncValue.data(DailyLoginRewards()));

  void load(DailyLoginRewards rewards) {
    final currentWeek = DailyLoginRewards.currentWeekStart();
    if (rewards.weekStart == null ||
        !_isSameDay(rewards.weekStart!, currentWeek)) {
      state = AsyncValue.data(
        DailyLoginRewards(
          weekStart: currentWeek,
          claimedDays: const [],
        ),
      );
      _saveGame();
      return;
    }
    state = AsyncValue.data(rewards);
  }

  Future<void> claimDay(int dayIndex) async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (dayIndex != DailyLoginRewards.currentDayIndex()) return;
    if (current.isClaimed(dayIndex) || current.isMissed(dayIndex)) return;

    final reward = dailyLoginRewardForDay(dayIndex);
    await _grantReward(reward);

    final updatedClaimedDays = [...current.claimedDays, dayIndex];
    state = AsyncValue.data(
      current.copyWith(
        claimedDays: updatedClaimedDays,
        lastClaimDate: DateTime.now(),
      ),
    );
    await _saveGame();
  }

  Future<void> _grantReward(DailyLoginReward reward) async {
    switch (reward.type) {
      case DailyLoginRewardType.gold:
        await _currencyManager.addGold(reward.amount);
      case DailyLoginRewardType.gems:
        await _currencyManager.addGems(reward.amount);
      case DailyLoginRewardType.souls:
        await _currencyManager.addSouls(reward.amount);
      case DailyLoginRewardType.equipmentChest:
        await _grantEquipment(amount: reward.amount, isBoss: false);
      case DailyLoginRewardType.weaponChest:
        await _grantEquipment(amount: reward.amount, isBoss: true);
      case DailyLoginRewardType.epicChest:
        await _grantEquipment(
          amount: reward.amount,
          isBoss: true,
          forcedRarity: Rarity.epic,
        );
      case DailyLoginRewardType.legendaryChest:
        await _grantEquipment(
          amount: reward.amount,
          isBoss: true,
          forcedRarity: Rarity.legendary,
        );
    }
  }

  Future<void> _grantEquipment({
    required int amount,
    bool isBoss = false,
    Rarity? forcedRarity,
  }) async {
    final stage = _stageManager.state.valueOrNull;
    if (stage == null) return;
    for (var i = 0; i < amount; i++) {
      final loot = _generateLoot.call(
        enemy: _dummyEnemy(stage.index),
        isBoss: isBoss,
      );
      if (loot.equipment == null) continue;
      final equipment = forcedRarity == null
          ? loot.equipment!
          : loot.equipment!.copyWith(
              rarity: forcedRarity,
              name: '${forcedRarity.displayName} ${loot.equipment!.type.displayName}',
            );
      await _inventoryManager.addEquipment(equipment);
    }
  }

  static Enemy _dummyEnemy(int stageIndex) {
    return Enemy(
      id: 'daily_login_reward_enemy_${_random.nextInt(100000)}',
      name: 'Daily Login Reward Enemy',
      level: stageIndex,
      maxHealth: 100,
      damage: 10,
      attackSpeed: 1,
      rewardGold: 0,
      rewardExperience: 0,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
