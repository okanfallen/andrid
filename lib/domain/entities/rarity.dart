import 'dart:ui';

enum Rarity {
  common,
  uncommon,
  rare,
  epic,
  legendary,
  radiant,
}

extension RarityName on Rarity {
  String get displayName {
    return switch (this) {
      Rarity.common => 'Common',
      Rarity.uncommon => 'Uncommon',
      Rarity.rare => 'Rare',
      Rarity.epic => 'Epic',
      Rarity.legendary => 'Legendary',
      Rarity.radiant => 'Radiant',
    };
  }

  Color get color {
    return switch (this) {
      Rarity.common => const Color(0xFFB0B0B0),
      Rarity.uncommon => const Color(0xFF4CAF50),
      Rarity.rare => const Color(0xFF2196F3),
      Rarity.epic => const Color(0xFF9C27B0),
      Rarity.legendary => const Color(0xFFFFA000),
      Rarity.radiant => const Color(0xFFFF5722),
    };
  }
}
