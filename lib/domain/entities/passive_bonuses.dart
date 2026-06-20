import 'package:equatable/equatable.dart';

class PassiveBonuses extends Equatable {
  final double damageMultiplier;
  final double healthMultiplier;
  final double goldMultiplier;
  final double experienceMultiplier;
  final double attackSpeedMultiplier;
  final double dropChanceMultiplier;
  final double critChance;
  final double critDamageMultiplier;

  const PassiveBonuses({
    this.damageMultiplier = 1,
    this.healthMultiplier = 1,
    this.goldMultiplier = 1,
    this.experienceMultiplier = 1,
    this.attackSpeedMultiplier = 1,
    this.dropChanceMultiplier = 1,
    this.critChance = 0,
    this.critDamageMultiplier = 1.5,
  });

  PassiveBonuses copyWith({
    double? damageMultiplier,
    double? healthMultiplier,
    double? goldMultiplier,
    double? experienceMultiplier,
    double? attackSpeedMultiplier,
    double? dropChanceMultiplier,
    double? critChance,
    double? critDamageMultiplier,
  }) {
    return PassiveBonuses(
      damageMultiplier: damageMultiplier ?? this.damageMultiplier,
      healthMultiplier: healthMultiplier ?? this.healthMultiplier,
      goldMultiplier: goldMultiplier ?? this.goldMultiplier,
      experienceMultiplier: experienceMultiplier ?? this.experienceMultiplier,
      attackSpeedMultiplier: attackSpeedMultiplier ?? this.attackSpeedMultiplier,
      dropChanceMultiplier: dropChanceMultiplier ?? this.dropChanceMultiplier,
      critChance: critChance ?? this.critChance,
      critDamageMultiplier: critDamageMultiplier ?? this.critDamageMultiplier,
    );
  }

  @override
  List<Object?> get props => [
        damageMultiplier,
        healthMultiplier,
        goldMultiplier,
        experienceMultiplier,
        attackSpeedMultiplier,
        dropChanceMultiplier,
        critChance,
        critDamageMultiplier,
      ];
}
