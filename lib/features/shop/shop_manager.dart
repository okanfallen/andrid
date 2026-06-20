import 'dart:math';

import 'package:equatable/equatable.dart';

import 'package:idle_rpg/core/utils/hero_progression.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/battle_pass/battle_pass_manager.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';
import 'package:idle_rpg/features/daily_quests/daily_quests_manager.dart';
import 'package:idle_rpg/features/hero/hero_manager.dart';
import 'package:idle_rpg/features/inventory/inventory_manager.dart';

class ShopResult extends Equatable {
  final Equipment? equipment;
  final Hero? hero;

  const ShopResult({this.equipment, this.hero});

  bool get isHero => hero != null;
  bool get isEquipment => equipment != null;

  @override
  List<Object?> get props => [equipment, hero];
}

class ChestOpenResult extends Equatable {
  final int chestCount;
  final List<Equipment> equipment;
  final int gold;
  final int gems;
  final int souls;
  final int heroShards;

  const ChestOpenResult({
    this.chestCount = 0,
    this.equipment = const [],
    this.gold = 0,
    this.gems = 0,
    this.souls = 0,
    this.heroShards = 0,
  });

  Map<Rarity, int> get rarityCounts {
    final counts = <Rarity, int>{};
    for (final item in equipment) {
      counts[item.rarity] = (counts[item.rarity] ?? 0) + 1;
    }
    return counts;
  }

  @override
  List<Object?> get props => [
        chestCount,
        equipment,
        gold,
        gems,
        souls,
        heroShards,
      ];
}

class ShopManager {
  final InventoryManager _inventoryManager;
  final HeroManager _heroManager;
  final CurrencyManager _currencyManager;
  final DailyQuestsManager _dailyQuestsManager;
  final GenerateLoot _generateLoot;
  final BattlePassManager _battlePassManager;
  static final Random _random = Random();

  ShopManager({
    required InventoryManager inventoryManager,
    required HeroManager heroManager,
    required CurrencyManager currencyManager,
    required DailyQuestsManager dailyQuestsManager,
    required GenerateLoot generateLoot,
    required BattlePassManager battlePassManager,
  })  : _inventoryManager = inventoryManager,
        _heroManager = heroManager,
        _currencyManager = currencyManager,
        _dailyQuestsManager = dailyQuestsManager,
        _generateLoot = generateLoot,
        _battlePassManager = battlePassManager;

  Future<ChestOpenResult?> buyEquipmentChestGold(int stageIndex, int quantity) async {
    if (quantity <= 0) return null;
    final totalCost = 100 * quantity;
    if (!await _currencyManager.spendGold(totalCost)) return null;
    final equipment = <Equipment>[];
    var gold = 0;
    var gems = 0;
    for (var i = 0; i < quantity; i++) {
      final item = _guaranteedEquipment(stageIndex, isBoss: false);
      equipment.add(item);
      gold += 10 + _random.nextInt(41);
      if (_random.nextDouble() < 0.03) gems += 1;
    }
    for (final item in equipment) {
      await _inventoryManager.addEquipment(item);
    }
    if (gold > 0) await _currencyManager.addGold(gold);
    if (gems > 0) await _currencyManager.addGems(gems);
    _dailyQuestsManager.recordChestOpen(quantity);
    _battlePassManager.addXp(2 * quantity);
    return ChestOpenResult(
      chestCount: quantity,
      equipment: equipment,
      gold: gold,
      gems: gems,
    );
  }

  Future<ChestOpenResult?> buyEquipmentChestGem(int stageIndex, int quantity) async {
    if (quantity <= 0) return null;
    final totalCost = 10 * quantity;
    if (!await _currencyManager.spendGems(totalCost)) return null;
    final equipment = <Equipment>[];
    var gold = 0;
    var gems = 0;
    for (var i = 0; i < quantity; i++) {
      final item = _guaranteedEquipment(stageIndex, isBoss: true);
      equipment.add(item);
      gold += 20 + _random.nextInt(81);
      gems += 1 + _random.nextInt(3);
    }
    for (final item in equipment) {
      await _inventoryManager.addEquipment(item);
    }
    if (gold > 0) await _currencyManager.addGold(gold);
    if (gems > 0) await _currencyManager.addGems(gems);
    _dailyQuestsManager.recordChestOpen(quantity);
    _battlePassManager.addXp(2 * quantity);
    return ChestOpenResult(
      chestCount: quantity,
      equipment: equipment,
      gold: gold,
      gems: gems,
    );
  }

  Future<ShopResult?> buyHeroChestGem() async {
    if (!await _currencyManager.spendGems(50)) return null;
    final currentCount = _heroManager.currentCount;
    final newHero = Hero(
      id: 'hero_${currentCount + 1}',
      name: 'Hero ${currentCount + 1}',
      maxHealth: HeroProgression.baseHealth(currentCount),
      damage: HeroProgression.baseDamage(currentCount),
      attackSpeed: HeroProgression.baseAttackSpeed(currentCount),
      defense: HeroProgression.baseDefense(currentCount),
      dodge: HeroProgression.baseDodge(currentCount),
      isActive: _heroManager.activeCount < 3,
    );
    final added = await _heroManager.addHero(newHero);
    if (!added) {
      await _currencyManager.addGems(50);
      return const ShopResult();
    }
    return ShopResult(hero: newHero);
  }

  Future<ChestOpenResult?> buySoulWeaponChest(int stageIndex, int quantity) async {
    if (quantity <= 0) return null;
    final totalCost = 100 * quantity;
    if (!await _currencyManager.spendSouls(totalCost)) return null;
    final equipment = <Equipment>[];
    var souls = 0;
    for (var i = 0; i < quantity; i++) {
      final item = _rollSoulChestEquipment(
        stageIndex,
        weights: const [0.4, 0.3, 0.2, 0.08, 0.02, 0.0],
      );
      equipment.add(item);
      souls += 2 + _random.nextInt(9);
    }
    for (final item in equipment) {
      await _inventoryManager.addEquipment(item);
    }
    if (souls > 0) await _currencyManager.addSouls(souls);
    _dailyQuestsManager.recordChestOpen(quantity);
    _battlePassManager.addXp(2 * quantity);
    return ChestOpenResult(
      chestCount: quantity,
      equipment: equipment,
      souls: souls,
    );
  }

  Future<ChestOpenResult?> buySoulPremiumChest(int stageIndex, int quantity) async {
    if (quantity <= 0) return null;
    final totalCost = 500 * quantity;
    if (!await _currencyManager.spendSouls(totalCost)) return null;
    final equipment = <Equipment>[];
    var souls = 0;
    for (var i = 0; i < quantity; i++) {
      final item = _rollSoulChestEquipment(
        stageIndex,
        weights: const [0.0, 0.2, 0.35, 0.3, 0.12, 0.03],
      );
      equipment.add(item);
      souls += 5 + _random.nextInt(21);
    }
    for (final item in equipment) {
      await _inventoryManager.addEquipment(item);
    }
    if (souls > 0) await _currencyManager.addSouls(souls);
    _dailyQuestsManager.recordChestOpen(quantity);
    _battlePassManager.addXp(2 * quantity);
    return ChestOpenResult(
      chestCount: quantity,
      equipment: equipment,
      souls: souls,
    );
  }

  Equipment _rollSoulChestEquipment(
    int stageIndex, {
    required List<double> weights,
  }) {
    final roll = _random.nextDouble();
    double cumulative = 0;
    Rarity rarity = Rarity.common;
    for (var i = 0; i < Rarity.values.length; i++) {
      cumulative += weights[i];
      if (roll <= cumulative) {
        rarity = Rarity.values[i];
        break;
      }
    }
    final type = EquipmentType.values[_random.nextInt(EquipmentType.values.length)];
    final loot = _generateLoot.call(
      enemy: _dummyEnemy(stageIndex),
      isBoss: false,
    );
    return loot.equipment?.copyWith(
          rarity: rarity,
          type: type,
          name: '${rarity.displayName} ${type.displayName}',
        ) ??
        _fallbackEquipment(stageIndex, rarity: rarity, type: type);
  }

  Equipment _guaranteedEquipment(int stageIndex, {bool isBoss = false}) {
    final loot = _generateLoot.call(
      enemy: _dummyEnemy(stageIndex, levelOffset: isBoss ? 5 : 0),
      isBoss: isBoss,
    );
    return loot.equipment ?? _fallbackEquipment(stageIndex);
  }

  Equipment _fallbackEquipment(
    int stageIndex, {
    Rarity rarity = Rarity.common,
    EquipmentType? type,
  }) {
    final equipmentType = type ?? EquipmentType.values[_random.nextInt(EquipmentType.values.length)];
    final levelMultiplier = 1 + (stageIndex - 1) * 0.1;
    return Equipment(
      id: 'fallback_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(100000)}',
      name: '${rarity.displayName} ${equipmentType.displayName}',
      type: equipmentType,
      rarity: rarity,
      level: stageIndex,
      healthBonus: equipmentType == EquipmentType.weapon || equipmentType == EquipmentType.accessory
          ? 0
          : (5 * levelMultiplier).ceil(),
      damageBonus: equipmentType == EquipmentType.weapon || equipmentType == EquipmentType.accessory
          ? (1 * levelMultiplier).ceil()
          : 0,
      attackSpeedBonus: equipmentType == EquipmentType.gloves || equipmentType == EquipmentType.accessory
          ? 0.01 * levelMultiplier
          : 0,
      defenseBonus: equipmentType == EquipmentType.armor || equipmentType == EquipmentType.accessory
          ? (1 * levelMultiplier).ceil()
          : 0,
      dodgeBonus: equipmentType == EquipmentType.boots || equipmentType == EquipmentType.accessory
          ? 0.01 * levelMultiplier
          : 0,
    );
  }

  Enemy _dummyEnemy(int stageIndex, {int levelOffset = 0}) {
    return Enemy(
      id: 'shop_enemy',
      name: 'Shop Enemy',
      level: stageIndex + levelOffset,
      maxHealth: 100,
      damage: 10,
      attackSpeed: 1,
      rewardGold: 0,
      rewardExperience: 0,
    );
  }
}
