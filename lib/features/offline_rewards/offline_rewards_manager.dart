import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/battle_pass/battle_pass_manager.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';
import 'package:idle_rpg/features/daily_quests/daily_quests_manager.dart';
import 'package:idle_rpg/features/inventory/inventory_manager.dart';
import 'package:idle_rpg/features/upgrades/global_upgrades_manager.dart';

class OfflineRewardsManager extends StateNotifier<AsyncValue<OfflineRewards>> {
  static const int maxOfflineMinutes = 12 * 60;
  static const int minOfflineMinutes = 1;
  static final Random _random = Random();

  final GenerateLoot _generateLoot;
  final CurrencyManager _currencyManager;
  final InventoryManager _inventoryManager;
  final GlobalUpgradesManager _globalUpgradesManager;
  final DailyQuestsManager _dailyQuestsManager;
  final Future<void> Function() _saveGame;
  final BattlePassManager _battlePassManager;

  OfflineRewardsManager({
    required GenerateLoot generateLoot,
    required CurrencyManager currencyManager,
    required InventoryManager inventoryManager,
    required GlobalUpgradesManager globalUpgradesManager,
    required DailyQuestsManager dailyQuestsManager,
    required Future<void> Function() saveGame,
    required BattlePassManager battlePassManager,
  })  : _generateLoot = generateLoot,
        _currencyManager = currencyManager,
        _inventoryManager = inventoryManager,
        _globalUpgradesManager = globalUpgradesManager,
        _dailyQuestsManager = dailyQuestsManager,
        _saveGame = saveGame,
        _battlePassManager = battlePassManager,
        super(const AsyncValue.data(OfflineRewards()));

  void calculate(GameSave save) {
    final savedAt = save.savedAt;
    final now = DateTime.now().toUtc();
    var duration = now.difference(savedAt);
    if (duration.inMinutes < minOfflineMinutes) {
      state = const AsyncValue.data(OfflineRewards(claimed: true));
      return;
    }
    if (duration.inMinutes > maxOfflineMinutes) {
      duration = const Duration(minutes: maxOfflineMinutes);
    }

    final stage = save.stage;
    final wave = stage.wave;
    final stageIndex = stage.index;
    final offlineMinutes = duration.inMinutes;

    final gold = _calculateGold(offlineMinutes, stageIndex, wave);
    final equipment = _calculateEquipment(offlineMinutes, stageIndex, save);
    final souls = _calculateSouls(offlineMinutes, save.playerStats);

    state = AsyncValue.data(
      OfflineRewards(
        duration: duration,
        gold: gold,
        equipment: equipment,
        souls: souls,
        claimed: false,
      ),
    );
  }

  Future<void> claim({double multiplier = 1}) async {
    final rewards = state.valueOrNull;
    if (rewards == null || rewards.claimed) return;

    final gold = (rewards.gold * multiplier).toInt();
    if (gold > 0) {
      await _currencyManager.addGold(gold);
    }
    final souls = (rewards.souls * multiplier).toInt();
    if (souls > 0) {
      await _currencyManager.addSouls(souls);
    }
    for (final item in rewards.equipment) {
      await _inventoryManager.addEquipment(item);
    }

    state = AsyncValue.data(rewards.copyWith(claimed: true));
    _dailyQuestsManager.recordOfflineRewardsClaimed();
    await _battlePassManager.addXp(25);
    await _saveGame();
  }

  int _calculateGold(int offlineMinutes, int stageIndex, int wave) {
    final goldPerMinute = (stageIndex * 10 + wave * 2) * 5;
    return offlineMinutes * goldPerMinute;
  }

  List<Equipment> _calculateEquipment(
    int offlineMinutes,
    int stageIndex,
    GameSave save,
  ) {
    final effectivePassive = _globalUpgradesManager.effectivePassiveBonuses(save.passiveBonuses);
    final dropChance = 0.2 * effectivePassive.dropChanceMultiplier;
    final rolls = (offlineMinutes / 10).floor().clamp(0, 5);
    final items = <Equipment>[];
    for (var i = 0; i < rolls; i++) {
      if (_random.nextDouble() <= dropChance) {
        final loot = _generateLoot.call(
          enemy: _dummyEnemy(stageIndex),
          passiveBonuses: effectivePassive,
        );
        if (loot.equipment != null) {
          items.add(loot.equipment!);
        }
      }
    }
    return items;
  }

  int _calculateSouls(int offlineMinutes, PlayerStats playerStats) {
    if (playerStats.rebirths <= 0) return 0;
    final hours = offlineMinutes / 60;
    final chance = (hours * 0.02).clamp(0.0, 0.5);
    if (_random.nextDouble() > chance) return 0;
    return hours.clamp(1.0, 10.0).toInt();
  }

  Enemy _dummyEnemy(int stageIndex) {
    return Enemy(
      id: 'offline_enemy',
      name: 'Offline Enemy',
      level: stageIndex,
      maxHealth: 100,
      damage: 10,
      attackSpeed: 1,
      rewardGold: 0,
      rewardExperience: 0,
    );
  }
}
