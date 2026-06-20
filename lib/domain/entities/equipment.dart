import 'package:equatable/equatable.dart';

import 'package:idle_rpg/domain/domain.dart';

class Equipment extends Equatable {
  final String id;
  final String name;
  final EquipmentType type;
  final Rarity rarity;
  final int level;
  final int healthBonus;
  final int damageBonus;
  final double attackSpeedBonus;
  final int defenseBonus;
  final double dodgeBonus;

  const Equipment({
    required this.id,
    required this.name,
    required this.type,
    required this.rarity,
    this.level = 1,
    this.healthBonus = 0,
    this.damageBonus = 0,
    this.attackSpeedBonus = 0,
    this.defenseBonus = 0,
    this.dodgeBonus = 0,
  });

  Equipment copyWith({
    String? id,
    String? name,
    EquipmentType? type,
    Rarity? rarity,
    int? level,
    int? healthBonus,
    int? damageBonus,
    double? attackSpeedBonus,
    int? defenseBonus,
    double? dodgeBonus,
  }) {
    return Equipment(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      rarity: rarity ?? this.rarity,
      level: level ?? this.level,
      healthBonus: healthBonus ?? this.healthBonus,
      damageBonus: damageBonus ?? this.damageBonus,
      attackSpeedBonus: attackSpeedBonus ?? this.attackSpeedBonus,
      defenseBonus: defenseBonus ?? this.defenseBonus,
      dodgeBonus: dodgeBonus ?? this.dodgeBonus,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        rarity,
        level,
        healthBonus,
        damageBonus,
        attackSpeedBonus,
        defenseBonus,
        dodgeBonus,
      ];
}
