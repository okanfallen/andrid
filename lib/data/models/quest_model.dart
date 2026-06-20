import 'package:idle_rpg/domain/entities/quest.dart';

class QuestModel extends Quest {
  const QuestModel({
    required super.id,
    required super.type,
    required super.tier,
    required super.target,
    super.progress,
    required super.rewardType,
    required super.rewardAmount,
    super.claimed,
    super.completedAt,
  });

  factory QuestModel.fromJson(Map<String, dynamic> json) {
    return QuestModel(
      id: json['id'] as String,
      type: QuestType.values.firstWhere(
        (e) => e.name == json['type'] as String,
      ),
      tier: QuestTier.values.firstWhere(
        (e) => e.name == json['tier'] as String,
      ),
      target: json['target'] as int? ?? 1,
      progress: json['progress'] as int? ?? 0,
      rewardType: QuestRewardType.values.firstWhere(
        (e) => e.name == json['rewardType'] as String,
      ),
      rewardAmount: json['rewardAmount'] as int? ?? 0,
      claimed: json['claimed'] as bool? ?? false,
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'tier': tier.name,
      'target': target,
      'progress': progress,
      'rewardType': rewardType.name,
      'rewardAmount': rewardAmount,
      'claimed': claimed,
      'completedAt': completedAt?.toIso8601String(),
    };
  }
}
