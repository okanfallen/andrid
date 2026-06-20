import 'package:idle_rpg/data/models/equipment_model.dart';
import 'package:idle_rpg/domain/domain.dart';

class OfflineRewardsModel extends OfflineRewards {
  const OfflineRewardsModel({
    super.duration,
    super.gold,
    super.equipment,
    super.souls,
    super.claimed,
  });

  factory OfflineRewardsModel.fromJson(Map<String, dynamic> json) {
    return OfflineRewardsModel(
      duration: Duration(minutes: json['durationMinutes'] as int? ?? 0),
      gold: json['gold'] as int? ?? 0,
      equipment: (json['equipment'] as List<dynamic>?)
              ?.map((e) => EquipmentModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      souls: json['souls'] as int? ?? 0,
      claimed: json['claimed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'durationMinutes': duration.inMinutes,
      'gold': gold,
      'equipment': equipment
          .map(
            (e) => EquipmentModel(
              id: e.id,
              name: e.name,
              type: e.type,
              rarity: e.rarity,
              level: e.level,
              healthBonus: e.healthBonus,
              damageBonus: e.damageBonus,
              attackSpeedBonus: e.attackSpeedBonus,
              defenseBonus: e.defenseBonus,
              dodgeBonus: e.dodgeBonus,
            ).toJson(),
          )
          .toList(),
      'souls': souls,
      'claimed': claimed,
    };
  }
}
