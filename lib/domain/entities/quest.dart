import 'package:equatable/equatable.dart';

enum QuestTier { easy, medium, hard }

enum QuestRewardType { gold, gems, souls, equipmentChest, weaponChest }

enum QuestType {
  killEnemies,
  killBosses,
  performRebirths,
  mergeItems,
  upgradeHeroes,
  openChests,
  earnGold,
  collectOfflineRewards,
  reachStage,
}

class Quest extends Equatable {
  final String id;
  final QuestType type;
  final QuestTier tier;
  final int target;
  final int progress;
  final QuestRewardType rewardType;
  final int rewardAmount;
  final bool claimed;
  final DateTime? completedAt;

  const Quest({
    required this.id,
    required this.type,
    required this.tier,
    required this.target,
    this.progress = 0,
    required this.rewardType,
    required this.rewardAmount,
    this.claimed = false,
    this.completedAt,
  });

  bool get isComplete => progress >= target;

  Quest copyWith({
    String? id,
    QuestType? type,
    QuestTier? tier,
    int? target,
    int? progress,
    QuestRewardType? rewardType,
    int? rewardAmount,
    bool? claimed,
    DateTime? completedAt,
  }) {
    return Quest(
      id: id ?? this.id,
      type: type ?? this.type,
      tier: tier ?? this.tier,
      target: target ?? this.target,
      progress: progress ?? this.progress,
      rewardType: rewardType ?? this.rewardType,
      rewardAmount: rewardAmount ?? this.rewardAmount,
      claimed: claimed ?? this.claimed,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        tier,
        target,
        progress,
        rewardType,
        rewardAmount,
        claimed,
        completedAt,
      ];
}
