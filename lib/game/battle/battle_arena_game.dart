import 'dart:math';
import 'dart:ui' hide TextStyle;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart' show TextStyle, FontWeight;

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/game/battle/battle_enemy_component.dart';
import 'package:idle_rpg/game/battle/battle_hero_component.dart';
import 'package:idle_rpg/game/battle/floating_text_component.dart';

class BattleArenaGame extends FlameGame {
  final List<Hero> heroes;
  final Enemy enemy;
  final Stage stage;
  PassiveBonuses _passiveBonuses;
  final void Function(bool isBoss, Enemy enemy)? onEnemyDefeated;
  bool _showDamageNumbers;
  bool _showHealthBars;
  bool _screenShakeEnabled;
  BattleEnemyComponent? _enemy;
  TextComponent? _stageText;
  final List<BattleHeroComponent> _heroComponents = [];
  final List<bool> _heroAlive = [];
  final List<double> _heroRespawnTimers = [];
  bool _enemyAlive = false;
  double _enemyRespawnTimer = 0;
  int _stageIndex;
  int _wave;
  double _screenShakeDuration = 0;
  final Random _random = Random();

  BattleArenaGame({
    required this.heroes,
    required this.enemy,
    required this.stage,
    required PassiveBonuses passiveBonuses,
    this.onEnemyDefeated,
    bool showDamageNumbers = true,
    bool showHealthBars = true,
    bool screenShakeEnabled = true,
  })  : _passiveBonuses = passiveBonuses,
        _showDamageNumbers = showDamageNumbers,
        _showHealthBars = showHealthBars,
        _screenShakeEnabled = screenShakeEnabled,
        _stageIndex = stage.index,
        _wave = stage.wave;

  int get heroCount => _heroComponents.length;

  Stage get currentStage => Stage(
        id: stage.id,
        name: stage.name,
        index: _stageIndex,
        wave: _wave,
        enemiesPerWave: stage.enemiesPerWave,
        isBoss: _wave == stage.enemiesPerWave,
      );

  PassiveBonuses get passiveBonuses => _passiveBonuses;

  void updateSettings({
    required bool showDamageNumbers,
    required bool showHealthBars,
    required bool screenShakeEnabled,
  }) {
    _showDamageNumbers = showDamageNumbers;
    _showHealthBars = showHealthBars;
    _screenShakeEnabled = screenShakeEnabled;
    for (final hero in _heroComponents) {
      hero.showHealthBar = showHealthBars;
    }
    _enemy?.showHealthBar = showHealthBars;
  }

  void updatePassiveBonuses(PassiveBonuses bonuses) {
    _passiveBonuses = bonuses;
    for (var i = 0; i < heroes.length; i++) {
      updateHero(heroes[i]);
    }
  }

  void _triggerScreenShake(double duration) {
    _screenShakeDuration = duration;
  }

  void reset(Stage stage) {
    _stageIndex = stage.index;
    _wave = stage.wave;
    _stageText?.text = _stageLabel;
    _enemyRespawnTimer = 0;
    _enemyAlive = false;
    _enemy?.removeFromParent();
    _spawnEnemy();
  }

  @override
  Color backgroundColor() => const Color(0xFF212121);

  @override
  Future<void> onLoad() async {
    _spawnHeroes();
    _spawnEnemy();

    _stageText = TextComponent(
      text: _stageLabel,
      anchor: Anchor.topCenter,
      position: Vector2.zero(),
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 24,
          color: Color(0xFFFFFFFF),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(_stageText!);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _repositionHeroes();
    final enemy = _enemy;
    if (enemy != null && enemy.isMounted) {
      enemy.position = Vector2(size.x * 3 / 4, size.y / 2);
    }
    final stageText = _stageText;
    if (stageText != null && stageText.isMounted) {
      stageText.position = Vector2(size.x / 2, 20);
    }
  }

  String get _stageLabel {
    final label = 'Stage $_stageIndex-$_wave';
    return _wave == 10 ? '$label Boss' : label;
  }

  Vector2 _heroPosition(int index, int count) {
    if (!hasLayout) {
      return Vector2.zero();
    }
    return Vector2(
      size.x / 4,
      size.y * (index + 1) / (count + 1),
    );
  }

  void _spawnHeroes() {
    for (var i = 0; i < heroes.length; i++) {
      _spawnHero(heroes[i], i);
    }
  }

  void _spawnHero(Hero hero, int index) {
    final target = _heroPosition(index, heroes.length);
    final component = BattleHeroComponent(
      maxHealth: _effectiveHealth(hero),
      damage: _effectiveDamage(hero),
      attackSpeed: _effectiveAttackSpeed(hero),
      critChance: passiveBonuses.critChance,
      critDamageMultiplier: passiveBonuses.critDamageMultiplier,
      size: Vector2(80, 80),
      position: target - Vector2(120, 0),
      targetPosition: target,
    );
    component.onDamageTaken = (damage, position) => showFloatingDamage(damage, position, isEnemy: true);
    component.onDeath = () {
      final i = _heroComponents.indexOf(component);
      if (i < 0) return;
      _heroAlive[i] = false;
    };
    component.onDeadAnimationComplete = () {
      component.removeFromParent();
    };
    component.showHealthBar = _showHealthBars;
    add(component);
    _heroComponents.add(component);
    _heroAlive.add(true);
    _heroRespawnTimers.add(0);
  }

  void _respawnHero(int index) {
    final hero = heroes[index];
    final target = _heroPosition(index, heroes.length);
    final component = BattleHeroComponent(
      maxHealth: _effectiveHealth(hero),
      damage: _effectiveDamage(hero),
      attackSpeed: _effectiveAttackSpeed(hero),
      critChance: passiveBonuses.critChance,
      critDamageMultiplier: passiveBonuses.critDamageMultiplier,
      size: Vector2(80, 80),
      position: target - Vector2(120, 0),
      targetPosition: target,
    );
    component.onDamageTaken = (damage, position) => showFloatingDamage(damage, position, isEnemy: true);
    component.onDeath = () {
      final i = _heroComponents.indexOf(component);
      if (i < 0) return;
      _heroAlive[i] = false;
    };
    component.onDeadAnimationComplete = () {
      component.removeFromParent();
    };
    component.showHealthBar = _showHealthBars;
    add(component);
    _heroComponents[index] = component;
    _heroAlive[index] = true;
    _heroRespawnTimers[index] = 0;
  }

  void _repositionHeroes() {
    for (var i = 0; i < _heroComponents.length; i++) {
      _heroComponents[i].moveTo(_heroPosition(i, _heroComponents.length));
    }
  }

  void addHero(Hero hero) {
    if (heroes.length >= 3) return;
    heroes.add(hero);
    _spawnHero(hero, heroes.length - 1);
    _repositionHeroes();
  }

  void updateHero(Hero hero) {
    final index = heroes.indexWhere((h) => h.id == hero.id);
    if (index < 0 || index >= _heroComponents.length) return;
    heroes[index] = hero;
    _heroComponents[index].updateStats(
      maxHealth: _effectiveHealth(hero),
      damage: _effectiveDamage(hero),
      attackSpeed: _effectiveAttackSpeed(hero),
      critChance: passiveBonuses.critChance,
      critDamageMultiplier: passiveBonuses.critDamageMultiplier,
    );
  }

  double _effectiveHealth(Hero hero) {
    return hero.effectiveMaxHealth * passiveBonuses.healthMultiplier;
  }

  double _effectiveDamage(Hero hero) {
    return hero.effectiveDamage * passiveBonuses.damageMultiplier;
  }

  double _effectiveAttackSpeed(Hero hero) {
    return max(0.2, hero.effectiveAttackSpeed / passiveBonuses.attackSpeedMultiplier * 0.5);
  }

  void _spawnEnemy() {
    final enemyData = _createEnemy();
    final isBoss = _wave == 10;
    final enemyPosition = hasLayout
        ? Vector2(size.x * 3 / 4, size.y / 2)
        : Vector2.zero();
    _enemy = BattleEnemyComponent(
      maxHealth: enemyData.maxHealth.toDouble(),
      damage: enemyData.damage.toDouble(),
      attackSpeed: enemyData.attackSpeed,
      name: enemyData.name,
      isBoss: isBoss,
      size: Vector2(80, 80),
      position: enemyPosition,
      color: const Color(0xFFF44336),
    );
    _enemy!.onDamageTaken = (damage, position) => showFloatingDamage(damage, position, isEnemy: false);
    _enemy!.showHealthBar = _showHealthBars;
    _enemy!.onDeath = () {
      final isBoss = _wave == 10;
      _enemyAlive = false;
      _enemy?.removeFromParent();
      if (isBoss && _screenShakeEnabled) {
        _triggerScreenShake(0.3);
      }
      onEnemyDefeated?.call(isBoss, enemyData);
      _advanceWave();
    };
    add(_enemy!);
    _enemyAlive = true;
  }

  Enemy _createEnemy() {
    final isBoss = _wave == 10;
    final stageMultiplier = pow(1.07, _stageIndex).toDouble();
    final waveMultiplier = 1 + (_wave - 1) * 0.05;
    final health = (enemy.maxHealth * stageMultiplier * waveMultiplier).toInt();
    final damage = (enemy.damage * stageMultiplier * waveMultiplier).toInt();
    final goldReward = ((10 * _stageIndex + _wave * 2) * pow(1.08, _stageIndex)).toInt();
    return Enemy(
      id: 'enemy_${_stageIndex}_$_wave',
      name: isBoss ? 'Boss' : enemy.name,
      level: _stageIndex,
      maxHealth: isBoss ? (health * 3).toInt() : health,
      damage: isBoss ? (damage * 2).toInt() : damage,
      attackSpeed: enemy.attackSpeed * (isBoss ? 1.0 : 0.5),
      rewardGold: isBoss ? goldReward * 3 : goldReward,
    );
  }

  void showFloatingGold(int amount) {
    final position = _enemy?.position ??
        (hasLayout ? Vector2(size.x / 2, size.y / 2) : Vector2.zero());
    add(
      FloatingTextComponent(
        text: '+$amount',
        position: position + Vector2(0, -20),
        textRenderer: TextPaint(
          style: const TextStyle(
            fontSize: 22,
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void showFloatingDamage(double damage, Vector2 position, {bool isEnemy = false, bool isCrit = false}) {
    if (!_showDamageNumbers) return;
    add(
      FloatingTextComponent(
        text: damage.toInt().toString(),
        position: position,
        textRenderer: TextPaint(
          style: TextStyle(
            fontSize: isCrit ? 20 : 14,
            color: isEnemy ? const Color(0xFFFF5252) : const Color(0xFFFFFFFF),
            fontWeight: isCrit ? FontWeight.bold : FontWeight.normal,
            shadows: const [
              Shadow(color: Color(0xFF000000), blurRadius: 2, offset: Offset(0, 1)),
            ],
          ),
        ),
      ),
    );
  }

  void _advanceWave() {
    if (_wave == 10) {
      _stageIndex++;
      _wave = 1;
    } else {
      _wave++;
    }
    _stageText?.text = _stageLabel;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_screenShakeDuration > 0) {
      _screenShakeDuration -= dt;
      const intensity = 3.0;
      camera.viewfinder.position = Vector2(
        _random.nextDouble() * intensity * 2 - intensity,
        _random.nextDouble() * intensity * 2 - intensity,
      );
      if (_screenShakeDuration <= 0) {
        camera.viewfinder.position = Vector2.zero();
      }
    }

    for (var i = 0; i < _heroComponents.length; i++) {
      final enemy = _enemy;
      if (_heroAlive[i] && _enemyAlive && enemy != null) {
        _heroComponents[i].attackEnemy(dt, enemy);
      }
      if (!_heroAlive[i]) {
        _heroRespawnTimers[i] += dt;
        if (_heroRespawnTimers[i] >= 2) {
          _respawnHero(i);
        }
      }
    }

    if (_enemyAlive) {
      final aliveTargets = <BattleHeroComponent>[];
      for (var i = 0; i < _heroComponents.length; i++) {
        if (_heroAlive[i]) aliveTargets.add(_heroComponents[i]);
      }
      final enemy = _enemy;
      if (aliveTargets.isNotEmpty && enemy != null) {
        enemy.attackHero(dt, aliveTargets.first);
      }
    }

    if (!_enemyAlive) {
      _enemyRespawnTimer += dt;
      if (_enemyRespawnTimer >= 1) {
        _enemyRespawnTimer = 0;
        _spawnEnemy();
      }
    }
  }
}
