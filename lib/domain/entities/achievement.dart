import 'package:equatable/equatable.dart';

enum AchievementType {
  killEnemies,
  reachStage,
  earnGold,
}

class Achievement extends Equatable {
  final String id;
  final String title;
  final AchievementType type;
  final int target;
  final int rewardGold;
  final int rewardGems;
  final int rewardSouls;
  final bool claimed;

  const Achievement({
    required this.id,
    required this.title,
    required this.type,
    required this.target,
    this.rewardGold = 0,
    this.rewardGems = 0,
    this.rewardSouls = 0,
    this.claimed = false,
  });

  Achievement copyWith({
    String? id,
    String? title,
    AchievementType? type,
    int? target,
    int? rewardGold,
    int? rewardGems,
    int? rewardSouls,
    bool? claimed,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      target: target ?? this.target,
      rewardGold: rewardGold ?? this.rewardGold,
      rewardGems: rewardGems ?? this.rewardGems,
      rewardSouls: rewardSouls ?? this.rewardSouls,
      claimed: claimed ?? this.claimed,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        type,
        target,
        rewardGold,
        rewardGems,
        rewardSouls,
        claimed,
      ];
}
