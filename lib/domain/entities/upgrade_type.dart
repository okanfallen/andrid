enum UpgradeType {
  power,
  vitality,
  attackSpeed,
  goldGain,
  bossHunter,
  lootLuck,
  soulHarvest,
  critChance,
  critDamage,
}

extension UpgradeTypeInfo on UpgradeType {
  String get displayName {
    return switch (this) {
      UpgradeType.power => 'Power',
      UpgradeType.vitality => 'Vitality',
      UpgradeType.attackSpeed => 'Attack Speed',
      UpgradeType.goldGain => 'Gold Gain',
      UpgradeType.bossHunter => 'Boss Hunter',
      UpgradeType.lootLuck => 'Loot Luck',
      UpgradeType.soulHarvest => 'Soul Harvest',
      UpgradeType.critChance => 'Critical Chance',
      UpgradeType.critDamage => 'Critical Damage',
    };
  }

  String get description {
    return switch (this) {
      UpgradeType.power => 'Increase global damage',
      UpgradeType.vitality => 'Increase global health',
      UpgradeType.attackSpeed => 'Increase global attack speed',
      UpgradeType.goldGain => 'Gain more gold from enemies',
      UpgradeType.bossHunter => 'Increase boss rewards',
      UpgradeType.lootLuck => 'Improve item drop chances',
      UpgradeType.soulHarvest => 'Gain more souls from rebirth',
      UpgradeType.critChance => 'Increase global crit chance',
      UpgradeType.critDamage => 'Increase global crit damage',
    };
  }

  String get statLabel {
    return switch (this) {
      UpgradeType.power => 'Damage',
      UpgradeType.vitality => 'Health',
      UpgradeType.attackSpeed => 'Attack Speed',
      UpgradeType.goldGain => 'Gold',
      UpgradeType.bossHunter => 'Boss Rewards',
      UpgradeType.lootLuck => 'Drop Chance',
      UpgradeType.soulHarvest => 'Souls',
      UpgradeType.critChance => 'Crit Chance',
      UpgradeType.critDamage => 'Crit Damage',
    };
  }
}
