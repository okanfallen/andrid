import 'package:idle_rpg/domain/domain.dart';

class EquipmentModel extends Equipment {
  const EquipmentModel({
    required super.id,
    required super.name,
    required super.type,
    required super.rarity,
    super.level,
    super.healthBonus,
    super.damageBonus,
    super.attackSpeedBonus,
    super.defenseBonus,
    super.dodgeBonus,
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: EquipmentType.values.firstWhere(
        (e) => e.name == json['type'] as String,
      ),
      rarity: Rarity.values.firstWhere(
        (e) => e.name == json['rarity'] as String,
      ),
      level: json['level'] as int? ?? 1,
      healthBonus: json['healthBonus'] as int? ?? 0,
      damageBonus: json['damageBonus'] as int? ?? 0,
      attackSpeedBonus: (json['attackSpeedBonus'] as num?)?.toDouble() ?? 0,
      defenseBonus: json['defenseBonus'] as int? ?? 0,
      dodgeBonus: (json['dodgeBonus'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'rarity': rarity.name,
      'level': level,
      'healthBonus': healthBonus,
      'damageBonus': damageBonus,
      'attackSpeedBonus': attackSpeedBonus,
      'defenseBonus': defenseBonus,
      'dodgeBonus': dodgeBonus,
    };
  }
}
