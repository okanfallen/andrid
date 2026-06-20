import 'package:equatable/equatable.dart';

class Enemy extends Equatable {
  final String id;
  final String name;
  final int level;
  final int maxHealth;
  final int damage;
  final double attackSpeed;
  final int rewardExperience;
  final int rewardGold;

  const Enemy({
    required this.id,
    required this.name,
    this.level = 1,
    this.maxHealth = 10,
    this.damage = 1,
    this.attackSpeed = 1.5,
    this.rewardExperience = 1,
    this.rewardGold = 1,
  });

  @override
  List<Object?> get props =>
      [id, name, level, maxHealth, damage, attackSpeed, rewardExperience, rewardGold];
}
