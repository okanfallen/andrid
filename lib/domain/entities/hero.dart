import 'package:equatable/equatable.dart';

import 'package:idle_rpg/domain/entities/equipment.dart';
import 'package:idle_rpg/domain/entities/equipment_type.dart';

class Hero extends Equatable {
  final String id;
  final String name;
  final int level;
  final int experience;
  final int strength;
  final int agility;
  final int intelligence;
  final int maxHealth;
  final int damage;
  final double attackSpeed;
  final int defense;
  final double dodge;
  final bool isActive;
  final Map<EquipmentType, Equipment> equipment;

  const Hero({
    required this.id,
    required this.name,
    this.level = 1,
    this.experience = 0,
    this.strength = 1,
    this.agility = 1,
    this.intelligence = 1,
    this.maxHealth = 100,
    this.damage = 10,
    this.attackSpeed = 1,
    this.defense = 0,
    this.dodge = 0,
    this.isActive = true,
    this.equipment = const {},
  });

  Hero copyWith({
    String? id,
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
    return Hero(
      id: id ?? this.id,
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

  @override
  List<Object?> get props => [
        id,
        name,
        level,
        experience,
        strength,
        agility,
        intelligence,
        maxHealth,
        damage,
        attackSpeed,
        defense,
        dodge,
        isActive,
        equipment,
      ];
}

extension HeroEffectiveStats on Hero {
  int get effectiveMaxHealth =>
      maxHealth + equipment.values.fold<int>(0, (sum, e) => sum + e.healthBonus);
  int get effectiveDamage =>
      damage + equipment.values.fold<int>(0, (sum, e) => sum + e.damageBonus);
  double get effectiveAttackSpeed {
    final bonus = equipment.values.fold<double>(0, (sum, e) => sum + e.attackSpeedBonus);
    return attackSpeed / (1 + bonus);
  }
  int get effectiveDefense =>
      defense + equipment.values.fold<int>(0, (sum, e) => sum + e.defenseBonus);
  double get effectiveDodge =>
      dodge + equipment.values.fold<double>(0, (sum, e) => sum + e.dodgeBonus);
}
