import 'package:idle_rpg/domain/domain.dart';

class EnemyModel extends Enemy {
  const EnemyModel({
    required super.id,
    required super.name,
    super.level,
    super.maxHealth,
    super.damage,
    super.attackSpeed,
    super.rewardExperience,
    super.rewardGold,
  });

  factory EnemyModel.fromJson(Map<String, dynamic> json) {
    return EnemyModel(
      id: json['id'] as String,
      name: json['name'] as String,
      level: json['level'] as int? ?? 1,
      maxHealth: json['maxHealth'] as int? ?? 10,
      damage: json['damage'] as int? ?? 1,
      attackSpeed: (json['attackSpeed'] as num?)?.toDouble() ?? 1.5,
      rewardExperience: json['rewardExperience'] as int? ?? 1,
      rewardGold: json['rewardGold'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'maxHealth': maxHealth,
      'damage': damage,
      'attackSpeed': attackSpeed,
      'rewardExperience': rewardExperience,
      'rewardGold': rewardGold,
    };
  }
}
