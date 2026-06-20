import 'package:equatable/equatable.dart';

import 'package:idle_rpg/domain/domain.dart';

enum BattlePassRewardType {
  gold,
  gems,
  souls,
  equipmentChest,
  weaponChest,
  epicChest,
  radiantChest,
  equipment,
}

class BattlePassReward extends Equatable {
  final BattlePassRewardType type;
  final int amount;
  final Rarity? rarity;

  const BattlePassReward({
    required this.type,
    this.amount = 1,
    this.rarity,
  });

  @override
  List<Object?> get props => [type, amount, rarity];
}

class BattlePass extends Equatable {
  final int currentLevel;
  final int currentXp;
  final bool isPremium;
  final List<int> claimedFreeLevels;
  final List<int> claimedPremiumLevels;

  const BattlePass({
    this.currentLevel = 1,
    this.currentXp = 0,
    this.isPremium = false,
    this.claimedFreeLevels = const [],
    this.claimedPremiumLevels = const [],
  });

  static int xpForLevel(int level) => 100 + (level - 1) * 50;

  int get xpRequiredForCurrentLevel => currentLevel >= 50 ? 0 : xpForLevel(currentLevel);

  int get xpToNextLevel => currentLevel >= 50
      ? 0
      : (xpRequiredForCurrentLevel - currentXp).clamp(0, xpRequiredForCurrentLevel);

  double get progress => currentLevel >= 50
      ? 1.0
      : xpRequiredForCurrentLevel == 0
          ? 1.0
          : (currentXp / xpRequiredForCurrentLevel).clamp(0.0, 1.0);

  bool isFreeClaimed(int level) => claimedFreeLevels.contains(level);
  bool isPremiumClaimed(int level) => claimedPremiumLevels.contains(level);

  bool canClaimFree(int level) => level <= currentLevel && !isFreeClaimed(level);
  bool canClaimPremium(int level) => isPremium && level <= currentLevel && !isPremiumClaimed(level);

  bool get hasClaimableFree {
    for (var level = 1; level <= currentLevel && level <= 50; level++) {
      if (canClaimFree(level)) return true;
    }
    return false;
  }

  bool get hasClaimablePremium {
    if (!isPremium) return false;
    for (var level = 1; level <= currentLevel && level <= 50; level++) {
      if (canClaimPremium(level)) return true;
    }
    return false;
  }

  bool get hasClaimable => hasClaimableFree || hasClaimablePremium;

  BattlePass copyWith({
    int? currentLevel,
    int? currentXp,
    bool? isPremium,
    List<int>? claimedFreeLevels,
    List<int>? claimedPremiumLevels,
  }) {
    return BattlePass(
      currentLevel: currentLevel ?? this.currentLevel,
      currentXp: currentXp ?? this.currentXp,
      isPremium: isPremium ?? this.isPremium,
      claimedFreeLevels: claimedFreeLevels ?? this.claimedFreeLevels,
      claimedPremiumLevels: claimedPremiumLevels ?? this.claimedPremiumLevels,
    );
  }

  @override
  List<Object?> get props => [
        currentLevel,
        currentXp,
        isPremium,
        claimedFreeLevels,
        claimedPremiumLevels,
      ];
}

extension BattlePassRewardTypeUi on BattlePassRewardType {
  String get label {
    return switch (this) {
      BattlePassRewardType.gold => 'Gold',
      BattlePassRewardType.gems => 'Gems',
      BattlePassRewardType.souls => 'Souls',
      BattlePassRewardType.equipmentChest => 'Equipment Chest',
      BattlePassRewardType.weaponChest => 'Weapon Chest',
      BattlePassRewardType.epicChest => 'Epic Chest',
      BattlePassRewardType.radiantChest => 'Radiant Chest',
      BattlePassRewardType.equipment => 'Equipment',
    };
  }
}
