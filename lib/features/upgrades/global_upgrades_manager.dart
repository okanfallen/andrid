import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';

class GlobalUpgradesManager extends StateNotifier<AsyncValue<GlobalUpgrades>> {
  GlobalUpgradesManager() : super(const AsyncValue.data(GlobalUpgrades()));

  Future<void> load(GlobalUpgrades upgrades) async {
    state = await AsyncValue.guard(() => Future.value(upgrades));
  }

  Future<void> updateUpgrades(GlobalUpgrades upgrades) async {
    state = await AsyncValue.guard(() => Future.value(upgrades));
  }

  Future<bool> upgradeLevel(UpgradeType type, CurrencyManager currencyManager) async {
    final current = state.valueOrNull;
    if (current == null) return false;

    final level = current.levelOf(type);
    final cost = upgradeCost(level);
    if (!await currencyManager.spendGold(cost)) return false;

    await updateUpgrades(current.copyWithLevel(type, level + 1));
    return true;
  }

  static int upgradeCost(int level) {
    final effectiveLevel = level < 1 ? 1 : level;
    return (100 * effectiveLevel * pow(1.15, effectiveLevel)).toInt();
  }

  static double damageBonus(int level) => level * 0.05;
  static double healthBonus(int level) => level * 0.05;
  static double attackSpeedBonus(int level) => level * 0.03;
  static double goldGainBonus(int level) => level * 0.05;
  static double bossHunterBonus(int level) => level * 0.1;
  static double lootLuckBonus(int level) => level * 0.1;
  static double soulHarvestBonus(int level) => level * 0.1;
  static double critChanceBonus(int level) => (level * 0.02).clamp(0, 0.5);
  static double critDamageBonus(int level) => level * 0.1;

  PassiveBonuses effectivePassiveBonuses(PassiveBonuses base) {
    final levels = state.valueOrNull?.levels ?? {};
    return PassiveBonuses(
      damageMultiplier: base.damageMultiplier * (1 + damageBonus(levelOf(levels, UpgradeType.power))),
      healthMultiplier: base.healthMultiplier * (1 + healthBonus(levelOf(levels, UpgradeType.vitality))),
      goldMultiplier: base.goldMultiplier * (1 + goldGainBonus(levelOf(levels, UpgradeType.goldGain))),
      experienceMultiplier: base.experienceMultiplier,
      attackSpeedMultiplier: base.attackSpeedMultiplier * (1 + attackSpeedBonus(levelOf(levels, UpgradeType.attackSpeed))),
      dropChanceMultiplier: base.dropChanceMultiplier * (1 + lootLuckBonus(levelOf(levels, UpgradeType.lootLuck))),
      critChance: (base.critChance + critChanceBonus(levelOf(levels, UpgradeType.critChance))).clamp(0.0, 0.5),
      critDamageMultiplier: base.critDamageMultiplier * (1 + critDamageBonus(levelOf(levels, UpgradeType.critDamage))),
    );
  }

  double bossHunterMultiplier() {
    final levels = state.valueOrNull?.levels ?? {};
    return 1 + bossHunterBonus(levelOf(levels, UpgradeType.bossHunter));
  }

  double soulHarvestMultiplier() {
    final levels = state.valueOrNull?.levels ?? {};
    return 1 + soulHarvestBonus(levelOf(levels, UpgradeType.soulHarvest));
  }

  double lootLuckDropMultiplier() {
    final levels = state.valueOrNull?.levels ?? {};
    return 1 + lootLuckBonus(levelOf(levels, UpgradeType.lootLuck));
  }

  static int levelOf(Map<UpgradeType, int> levels, UpgradeType type) => levels[type] ?? 0;
}
