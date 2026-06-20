import 'dart:math';

import 'package:flame/components.dart';

import 'package:idle_rpg/game/battle/battle_enemy_component.dart';
import 'package:idle_rpg/game/battle/health_bar_component.dart';
import 'package:idle_rpg/game/battle/hero_animation_component.dart';

class BattleHeroComponent extends PositionComponent {
  double maxHealth;
  double health;
  double damage;
  double attackSpeed;
  double critChance;
  double critDamageMultiplier;
  final String assetFolder;
  final Random _random;
  double _attackTimer = 0;
  void Function()? onDeath;
  void Function()? onDeadAnimationComplete;
  void Function(double damage, Vector2 position)? onDamageTaken;
  bool isDead = false;
  late final HeroAnimationComponent _body;
  late final HealthBarComponent _healthBar;
  Vector2 _targetPosition;
  bool _ready = false;
  bool _showHealthBar = true;
  static const double _moveSpeed = 120;

  set showHealthBar(bool value) {
    _showHealthBar = value;
    if (_ready) {
      _healthBar.visible = value;
    }
  }

  BattleHeroComponent({
    required this.maxHealth,
    required this.damage,
    required this.attackSpeed,
    this.critChance = 0,
    this.critDamageMultiplier = 1.5,
    required super.size,
    required super.position,
    Vector2? targetPosition,
    this.assetFolder = 'Hero assets/Hero 1',
    Random? random,
    this.onDamageTaken,
  })  : health = maxHealth,
        _random = random ?? Random(),
        _targetPosition = targetPosition ?? position!.clone();

  @override
  Future<void> onLoad() async {
    _body = HeroAnimationComponent(
      assetFolder: assetFolder,
      size: size,
    );
    _body.onDeadAnimationComplete = () {
      onDeadAnimationComplete?.call();
    };
    _healthBar = HealthBarComponent(
      size: Vector2(size.x, 8),
      position: Vector2(0, -12),
    );
    await add(_body);
    await add(_healthBar);
    await _body.loaded;
    await _healthBar.loaded;
    _healthBar.visible = _showHealthBar;
    _ready = true;
  }

  void moveTo(Vector2 target) {
    _targetPosition = target;
  }

  void updateStats({
    double? maxHealth,
    double? damage,
    double? attackSpeed,
    double? critChance,
    double? critDamageMultiplier,
  }) {
    if (maxHealth != null) {
      this.maxHealth = maxHealth;
      _healthBar.setHealth(health / this.maxHealth);
    }
    if (damage != null) {
      this.damage = damage;
    }
    if (attackSpeed != null) {
      this.attackSpeed = attackSpeed;
    }
    if (critChance != null) {
      this.critChance = critChance;
    }
    if (critDamageMultiplier != null) {
      this.critDamageMultiplier = critDamageMultiplier;
    }
  }

  void takeDamage(double amount) {
    if (!_ready || health <= 0 || isDead) return;
    health = max(0, health - amount);
    _healthBar.setHealth(health / maxHealth);
    onDamageTaken?.call(amount, position + Vector2(size.x / 2, -24));
    if (health <= 0) {
      isDead = true;
      _body.setState(HeroAnimationState.dead);
      onDeath?.call();
    } else {
      _body.setState(HeroAnimationState.hurt);
    }
  }

  void attackEnemy(double dt, BattleEnemyComponent enemy) {
    if (!_ready || health <= 0 || isDead) return;
    _attackTimer += dt;
    if (_attackTimer >= attackSpeed) {
      _attackTimer -= attackSpeed;
      _body.setState(HeroAnimationState.attack);
      final isCrit = _random.nextDouble() < critChance;
      final finalDamage = isCrit ? damage * critDamageMultiplier : damage;
      enemy.takeDamage(finalDamage);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_ready || isDead) return;
    _updateMovement(dt);
  }

  void _updateMovement(double dt) {
    if (_targetPosition == position) return;

    final direction = (_targetPosition - position).normalized();
    final step = direction * _moveSpeed * dt;
    if (step.length >= (_targetPosition - position).length) {
      position = _targetPosition;
      _body.setState(HeroAnimationState.idle);
    } else {
      position += step;
      _body.setState(HeroAnimationState.walk);
    }
  }
}
