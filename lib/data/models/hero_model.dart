import 'package:idle_rpg/data/models/equipment_model.dart';
import 'package:idle_rpg/domain/entities/equipment.dart';
import 'package:idle_rpg/domain/entities/equipment_type.dart';
import 'package:idle_rpg/domain/entities/hero.dart';

class HeroModel extends Hero {
  const HeroModel({
    required super.id,
    required super.name,
    super.level,
    super.experience,
    super.strength,
    super.agility,
    super.intelligence,
    super.maxHealth,
    super.damage,
    super.attackSpeed,
    super.defense,
    super.dodge,
    super.isActive,
    super.equipment,
  });

  factory HeroModel.fromJson(Map<String, dynamic> json) {
    return HeroModel(
      id: json['id'] as String,
      name: json['name'] as String,
      level: json['level'] as int? ?? 1,
      experience: json['experience'] as int? ?? 0,
      strength: json['strength'] as int? ?? 1,
      agility: json['agility'] as int? ?? 1,
      intelligence: json['intelligence'] as int? ?? 1,
      maxHealth: json['maxHealth'] as int? ?? 100,
      damage: json['damage'] as int? ?? 10,
      attackSpeed: (json['attackSpeed'] as num?)?.toDouble() ?? 1,
      defense: json['defense'] as int? ?? 0,
      dodge: (json['dodge'] as num?)?.toDouble() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      equipment: (json['equipment'] as Map<String, dynamic>?)
              ?.map((key, value) {
            final type = EquipmentType.values.firstWhere(
              (e) => e.name == key,
            );
            return MapEntry(type, EquipmentModel.fromJson(value as Map<String, dynamic>));
          }) ??
          const {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'experience': experience,
      'strength': strength,
      'agility': agility,
      'intelligence': intelligence,
      'maxHealth': maxHealth,
      'damage': damage,
      'attackSpeed': attackSpeed,
      'defense': defense,
      'dodge': dodge,
      'isActive': isActive,
      'equipment': equipment.map((type, e) => MapEntry(
            type.name,
            EquipmentModel(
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
          )),
    };
  }

  HeroModel copyWithModel({
    String? name,
    int? level,
    int? experience,
    int? strength,
    int? agility,
    int? intelligence,
    int? maxHealth,
    int? damage,
    double? attackSpeed,
    int? defense,
    double? dodge,
    bool? isActive,
    Map<EquipmentType, Equipment>? equipment,
  }) {
    return HeroModel(
      id: id,
      name: name ?? this.name,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      strength: strength ?? this.strength,
      agility: agility ?? this.agility,
      intelligence: intelligence ?? this.intelligence,
      maxHealth: maxHealth ?? this.maxHealth,
      damage: damage ?? this.damage,
      attackSpeed: attackSpeed ?? this.attackSpeed,
      defense: defense ?? this.defense,
      dodge: dodge ?? this.dodge,
      isActive: isActive ?? this.isActive,
      equipment: equipment ?? this.equipment,
    );
  }
}
