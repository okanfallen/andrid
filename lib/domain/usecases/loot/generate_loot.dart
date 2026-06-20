import 'dart:math';

import 'package:idle_rpg/domain/domain.dart';

class GenerateLoot {
  static final Random _random = Random();
  static int _idCounter = 0;

  const GenerateLoot();

  LootResult call({
    required Enemy enemy,
    bool isBoss = false,
    PassiveBonuses passiveBonuses = const PassiveBonuses(),
  }) {
    final gold = _generateGold(enemy, isBoss);
    final equipment = _rollEquipmentDrop(enemy, isBoss, passiveBonuses);

    return LootResult(
      gold: gold,
      equipment: equipment,
    );
  }

  int _generateGold(Enemy enemy, bool isBoss) {
    final base = enemy.rewardGold;
    final multiplier = isBoss ? 3.0 : 1.0;
    final variance = 0.9 + _random.nextDouble() * 0.2;
    return (base * multiplier * variance).ceil();
  }

  Equipment? _rollEquipmentDrop(Enemy enemy, bool isBoss, PassiveBonuses passiveBonuses) {
    final dropChance = (isBoss ? 0.6 : 0.2) * passiveBonuses.dropChanceMultiplier;
    if (_random.nextDouble() > dropChance) return null;

    final rarity = _rollRarity(isBoss);
    final type = _rollType();
    final stats = _generateStats(rarity, enemy.level);

    return _buildEquipmentForType(type, rarity, enemy.level, stats);
  }

  Equipment _buildEquipmentForType(
    EquipmentType type,
    Rarity rarity,
    int level,
    _EquipmentStats stats,
  ) {
    final name = _generateName(type, rarity);
    final id = _generateId();
    return switch (type) {
      EquipmentType.weapon => Equipment(
          id: id,
          name: name,
          type: type,
          rarity: rarity,
          level: level,
          damageBonus: stats.damageBonus,
        ),
      EquipmentType.helmet => Equipment(
          id: id,
          name: name,
          type: type,
          rarity: rarity,
          level: level,
          healthBonus: stats.healthBonus,
        ),
      EquipmentType.armor => Equipment(
          id: id,
          name: name,
          type: type,
          rarity: rarity,
          level: level,
          healthBonus: stats.healthBonus,
          defenseBonus: stats.defenseBonus,
        ),
      EquipmentType.gloves => Equipment(
          id: id,
          name: name,
          type: type,
          rarity: rarity,
          level: level,
          attackSpeedBonus: stats.attackSpeedBonus,
        ),
      EquipmentType.boots => Equipment(
          id: id,
          name: name,
          type: type,
          rarity: rarity,
          level: level,
          dodgeBonus: stats.dodgeBonus,
        ),
      EquipmentType.accessory => Equipment(
          id: id,
          name: name,
          type: type,
          rarity: rarity,
          level: level,
          healthBonus: (stats.healthBonus * 0.5).ceil(),
          damageBonus: (stats.damageBonus * 0.5).ceil(),
          attackSpeedBonus: stats.attackSpeedBonus * 0.5,
          defenseBonus: (stats.defenseBonus * 0.5).ceil(),
          dodgeBonus: stats.dodgeBonus * 0.5,
        ),
    };
  }

  Rarity _rollRarity(bool isBoss) {
    final roll = _random.nextDouble();
    final thresholds = isBoss
        ? [0.35, 0.6, 0.8, 0.92, 0.98, 1.0]
        : [0.5, 0.8, 0.92, 0.97, 0.995, 1.0];
    const rarities = Rarity.values;
    for (var i = 0; i < rarities.length; i++) {
      if (roll <= thresholds[i]) return rarities[i];
    }
    return Rarity.common;
  }

  EquipmentType _rollType() {
    return EquipmentType.values[_random.nextInt(EquipmentType.values.length)];
  }

  _EquipmentStats _generateStats(Rarity rarity, int level) {
    final multipliers = {
      Rarity.common: 1.0,
      Rarity.uncommon: 2.0,
      Rarity.rare: 4.0,
      Rarity.epic: 8.0,
      Rarity.legendary: 16.0,
      Rarity.radiant: 32.0,
    };
    final multiplier = multipliers[rarity] ?? 1.0;
    final levelMultiplier = 1 + (level - 1) * 0.1;
    return _EquipmentStats(
      healthBonus: (5 * multiplier * levelMultiplier).ceil(),
      damageBonus: (1 * multiplier * levelMultiplier).ceil(),
      attackSpeedBonus: (0.01 * multiplier * levelMultiplier),
      defenseBonus: (1 * multiplier * levelMultiplier).ceil(),
      dodgeBonus: (0.01 * multiplier * levelMultiplier),
    );
  }

  String _generateName(EquipmentType type, Rarity rarity) {
    return '${rarity.displayName} ${type.displayName}';
  }

  String _generateId() {
    _idCounter++;
    return 'equipment_${DateTime.now().millisecondsSinceEpoch}_$_idCounter';
  }
}

class _EquipmentStats {
  final int healthBonus;
  final int damageBonus;
  final double attackSpeedBonus;
  final int defenseBonus;
  final double dodgeBonus;

  const _EquipmentStats({
    required this.healthBonus,
    required this.damageBonus,
    required this.attackSpeedBonus,
    required this.defenseBonus,
    required this.dodgeBonus,
  });
}
