import 'package:idle_rpg/domain/domain.dart';

class PassiveBonusesModel extends PassiveBonuses {
  const PassiveBonusesModel({
    super.damageMultiplier,
    super.healthMultiplier,
    super.goldMultiplier,
    super.experienceMultiplier,
    super.attackSpeedMultiplier,
    super.dropChanceMultiplier,
    super.critChance,
    super.critDamageMultiplier,
  });

  factory PassiveBonusesModel.fromJson(Map<String, dynamic> json) {
    return PassiveBonusesModel(
      damageMultiplier:
          (json['damageMultiplier'] as num?)?.toDouble() ?? 1,
      healthMultiplier:
          (json['healthMultiplier'] as num?)?.toDouble() ?? 1,
      goldMultiplier:
          (json['goldMultiplier'] as num?)?.toDouble() ?? 1,
      experienceMultiplier:
          (json['experienceMultiplier'] as num?)?.toDouble() ?? 1,
      attackSpeedMultiplier:
          (json['attackSpeedMultiplier'] as num?)?.toDouble() ?? 1,
      dropChanceMultiplier:
          (json['dropChanceMultiplier'] as num?)?.toDouble() ?? 1,
      critChance: (json['critChance'] as num?)?.toDouble() ?? 0,
      critDamageMultiplier:
          (json['critDamageMultiplier'] as num?)?.toDouble() ?? 1.5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'damageMultiplier': damageMultiplier,
      'healthMultiplier': healthMultiplier,
      'goldMultiplier': goldMultiplier,
      'experienceMultiplier': experienceMultiplier,
      'attackSpeedMultiplier': attackSpeedMultiplier,
      'dropChanceMultiplier': dropChanceMultiplier,
      'critChance': critChance,
      'critDamageMultiplier': critDamageMultiplier,
    };
  }
}
