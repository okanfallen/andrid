import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';
import 'package:idle_rpg/features/inventory/inventory_manager.dart';
import 'package:idle_rpg/features/stage/stage_manager.dart';

class BattlePassManager extends StateNotifier<AsyncValue<BattlePass>> {
  static final Random _random = Random();

  final CurrencyManager _currencyManager;
  final InventoryManager _inventoryManager;
  final StageManager _stageManager;
  final GenerateLoot _generateLoot;
  final Future<void> Function() _saveGame;

  BattlePassManager({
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
        super(const AsyncValue.data(BattlePass()));

  void load(BattlePass battlePass) {
    state = AsyncValue.data(battlePass);
  }

  Future<void> addXp(int amount) async {
    final current = state.valueOrNull;
    if (current == null || amount <= 0) return;
    if (current.currentLevel >= 50) return;

    var level = current.currentLevel;
    var xp = current.currentXp + amount;
    while (level < 50) {
      final required = BattlePass.xpForLevel(level);
      if (xp < required) break;
      xp -= required;
      level++;
    }
    if (level >= 50) {
      level = 50;
      xp = 0;
    }
    state = AsyncValue.data(current.copyWith(currentLevel: level, currentXp: xp));
    await _saveGame();
  }

  Future<void> claimFree(int level) async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (!current.canClaimFree(level)) return;

    await _grantReward(freeRewardForLevel(level));
    final claimed = {...current.claimedFreeLevels, level}.toList()..sort();
    state = AsyncValue.data(current.copyWith(claimedFreeLevels: claimed));
    await _saveGame();
  }

  Future<void> claimPremium(int level) async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (!current.canClaimPremium(level)) return;

    await _grantReward(premiumRewardForLevel(level));
    final claimed = {...current.claimedPremiumLevels, level}.toList()..sort();
    state = AsyncValue.data(current.copyWith(claimedPremiumLevels: claimed));
    await _saveGame();
  }

  Future<void> claimAllFree() async {
    final current = state.valueOrNull;
    if (current == null) return;
    for (var level = 1; level <= current.currentLevel && level <= 50; level++) {
      if (current.canClaimFree(level)) {
        await claimFree(level);
      }
    }
  }

  Future<void> claimAllPremium() async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (!current.isPremium) return;
    for (var level = 1; level <= current.currentLevel && level <= 50; level++) {
      if (current.canClaimPremium(level)) {
        await claimPremium(level);
      }
    }
  }

  Future<void> setPremium(bool isPremium) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(isPremium: isPremium));
    await _saveGame();
  }

  Future<void> _grantReward(BattlePassReward reward) async {
    switch (reward.type) {
      case BattlePassRewardType.gold:
        await _currencyManager.addGold(reward.amount);
      case BattlePassRewardType.gems:
        await _currencyManager.addGems(reward.amount);
      case BattlePassRewardType.souls:
        await _currencyManager.addSouls(reward.amount);
      case BattlePassRewardType.equipmentChest:
        await _grantEquipment(amount: reward.amount, isBoss: false);
      case BattlePassRewardType.weaponChest:
        await _grantEquipment(amount: reward.amount, isBoss: true);
      case BattlePassRewardType.epicChest:
        await _grantEquipment(amount: reward.amount, isBoss: true, forcedRarity: Rarity.epic);
      case BattlePassRewardType.radiantChest:
        await _grantEquipment(amount: reward.amount, isBoss: true, forcedRarity: Rarity.radiant);
      case BattlePassRewardType.equipment:
        await _grantEquipment(
          amount: reward.amount,
          isBoss: true,
          forcedRarity: reward.rarity,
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
      id: 'battle_pass_enemy_${_random.nextInt(100000)}',
      name: 'Battle Pass Enemy',
      level: stageIndex,
      maxHealth: 100,
      damage: 10,
      attackSpeed: 1,
      rewardGold: 0,
      rewardExperience: 0,
    );
  }

  static BattlePassReward freeRewardForLevel(int level) {
    final cycle = (level - 1) % 10;
    return switch (cycle) {
      0 => BattlePassReward(
          type: BattlePassRewardType.gold,
          amount: 1000 + (level - 1) * 100,
        ),
      1 => BattlePassReward(
          type: BattlePassRewardType.gems,
          amount: 10 + ((level - 1) ~/ 2) * 2,
        ),
      2 => BattlePassReward(
          type: BattlePassRewardType.souls,
          amount: 5 + ((level - 1) ~/ 3),
        ),
      3 => const BattlePassReward(type: BattlePassRewardType.equipmentChest),
      4 => const BattlePassReward(type: BattlePassRewardType.weaponChest),
      5 => BattlePassReward(
          type: BattlePassRewardType.gold,
          amount: 2000 + (level - 1) * 150,
        ),
      6 => BattlePassReward(
          type: BattlePassRewardType.gems,
          amount: 20 + ((level - 1) ~/ 2) * 3,
        ),
      7 => BattlePassReward(
          type: BattlePassRewardType.souls,
          amount: 8 + ((level - 1) ~/ 3),
        ),
      8 => const BattlePassReward(type: BattlePassRewardType.equipmentChest),
      9 => const BattlePassReward(type: BattlePassRewardType.epicChest),
      _ => const BattlePassReward(type: BattlePassRewardType.gold),
    };
  }

  static BattlePassReward premiumRewardForLevel(int level) {
    final cycle = (level - 1) % 10;
    return switch (cycle) {
      0 => BattlePassReward(
          type: BattlePassRewardType.gems,
          amount: 50 + ((level - 1) ~/ 2) * 10,
        ),
      1 => BattlePassReward(
          type: BattlePassRewardType.gold,
          amount: 5000 + (level - 1) * 500,
        ),
      2 => BattlePassReward(
          type: BattlePassRewardType.souls,
          amount: 30 + ((level - 1) ~/ 2) * 5,
        ),
      3 => BattlePassReward(
          type: BattlePassRewardType.weaponChest,
          amount: 2 + (level >= 30 ? 1 : 0),
        ),
      4 => BattlePassReward(
          type: BattlePassRewardType.equipment,
          amount: 1,
          rarity: level >= 30 ? Rarity.radiant : (level >= 15 ? Rarity.legendary : Rarity.epic),
        ),
      5 => BattlePassReward(
          type: BattlePassRewardType.gems,
          amount: 100 + ((level - 1) ~/ 2) * 15,
        ),
      6 => BattlePassReward(
          type: BattlePassRewardType.gold,
          amount: 10000 + (level - 1) * 750,
        ),
      7 => BattlePassReward(
          type: BattlePassRewardType.souls,
          amount: 60 + ((level - 1) ~/ 2) * 10,
        ),
      8 => const BattlePassReward(
          type: BattlePassRewardType.equipmentChest,
          amount: 3,
        ),
      9 => BattlePassReward(
          type: BattlePassRewardType.epicChest,
          amount: 1 + (level >= 40 ? 1 : 0),
        ),
      _ => const BattlePassReward(type: BattlePassRewardType.gems),
    };
  }
}
