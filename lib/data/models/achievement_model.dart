import 'package:idle_rpg/domain/domain.dart';

class AchievementModel extends Achievement {
  const AchievementModel({
    required super.id,
    required super.title,
    required super.type,
    required super.target,
    super.rewardGold,
    super.rewardGems,
    super.rewardSouls,
    super.claimed,
  });

  factory AchievementModel.fromJson(Map<String, dynamic> json) {
    return AchievementModel(
      id: json['id'] as String,
      title: json['title'] as String,
      type: AchievementType.values.firstWhere(
        (e) => e.name == json['type'] as String,
      ),
      target: json['target'] as int,
      rewardGold: json['rewardGold'] as int? ?? 0,
      rewardGems: json['rewardGems'] as int? ?? 0,
      rewardSouls: json['rewardSouls'] as int? ?? 0,
      claimed: json['claimed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.name,
      'target': target,
      'rewardGold': rewardGold,
      'rewardGems': rewardGems,
      'rewardSouls': rewardSouls,
      'claimed': claimed,
    };
  }
}
