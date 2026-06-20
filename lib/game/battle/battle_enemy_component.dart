import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextStyle, FontWeight;

import 'package:idle_rpg/game/battle/battle_hero_component.dart';
import 'package:idle_rpg/game/battle/health_bar_component.dart';

class BattleEnemyComponent extends PositionComponent {
  final double maxHealth;
  double health;
  final double damage;
  final double attackSpeed;
  final Color color;
  final String name;
  final bool isBoss;
  double _attackTimer = 0;
  void Function()? onDeath;
  void Function(double damage, Vector2 position)? onDamageTaken;
  late final RectangleComponent _body;
  late final HealthBarComponent _healthBar;
  TextComponent? _nameLabel;
  bool _ready = false;
  bool _showHealthBar = true;

  set showHealthBar(bool value) {
    _showHealthBar = value;
    if (_ready) {
      _healthBar.visible = value;
    }
  }

  BattleEnemyComponent({
    required this.maxHealth,
    required this.damage,
    required this.attackSpeed,
    required this.name,
    this.isBoss = false,
    required super.size,
    required super.position,
    this.color = const Color(0xFFF44336),
    this.onDamageTaken,
  }) : health = maxHealth;

  @override
  Future<void> onLoad() async {
    _body = RectangleComponent(
      size: size,
      paint: Paint()..color = color,
    );
    _healthBar = HealthBarComponent(
      size: Vector2(isBoss ? size.x * 1.5 : size.x, isBoss ? 12 : 8),
      position: Vector2(isBoss ? -size.x * 0.25 : 0, isBoss ? -24 : -12),
      borderWidth: isBoss ? 3 : 2,
      borderRadius: isBoss ? 6 : 4,
    );
    add(_body);
    add(_healthBar);
    _healthBar.visible = _showHealthBar;
    _ready = true;

    if (isBoss) {
      _nameLabel = TextComponent(
        text: name,
        anchor: Anchor.bottomCenter,
        position: Vector2(size.x / 2, -28),
        textRenderer: TextPaint(
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      add(_nameLabel!);
    }
  }

  void takeDamage(double amount) {
    if (!_ready || health <= 0) return;
    health = max(0, health - amount);
    _healthBar.setHealth(health / maxHealth);
    onDamageTaken?.call(amount, position + Vector2(size.x / 2, isBoss ? -32 : -16));
    if (health <= 0) {
      onDeath?.call();
    }
  }

  void attackHero(double dt, BattleHeroComponent hero) {
    if (health <= 0) return;
    _attackTimer += dt;
    if (_attackTimer >= attackSpeed) {
      _attackTimer -= attackSpeed;
      hero.takeDamage(damage);
    }
  }
}
