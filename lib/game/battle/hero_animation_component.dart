import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/foundation.dart';

enum HeroAnimationState { idle, walk, attack, hurt, dead }

class HeroAnimationComponent extends SpriteAnimationComponent {
  final String assetFolder;
  final void Function(HeroAnimationState)? onStateChanged;
  VoidCallback? onDeadAnimationComplete;

  late final SpriteAnimation _idle;
  late final SpriteAnimation _walk;
  late final SpriteAnimation _attack1;
  late final SpriteAnimation _attack2;
  late final SpriteAnimation _attack3;
  late final SpriteAnimation _hurt;
  late final SpriteAnimation _dead;

  HeroAnimationComponent({
    required this.assetFolder,
    required super.size,
    this.onStateChanged,
    super.position,
  });

  @override
  Future<void> onLoad() async {
    _idle = await _loadAnimation('Idle.png', stepTime: 0.1, loop: true);
    _walk = await _loadAnimation('Walk.png', stepTime: 0.08, loop: true);
    _attack1 = await _loadAnimation('Attack_1.png', stepTime: 0.08, loop: false);
    _attack2 = await _loadAnimation('Attack_2.png', stepTime: 0.08, loop: false);
    _attack3 = await _loadAnimation('Attack_3.png', stepTime: 0.08, loop: false);
    _hurt = await _loadAnimation('Hurt.png', stepTime: 0.1, loop: false);
    _dead = await _loadAnimation('Dead.png', stepTime: 0.15, loop: false);

    _debugReport();

    setState(HeroAnimationState.idle);
  }

  Future<SpriteAnimation> _loadAnimation(
    String fileName, {
    required double stepTime,
    required bool loop,
  }) async {
    final path = '$assetFolder/$fileName';
    final image = await Flame.images.load(path);
    final frameHeight = image.height.toDouble();
    final frameWidth = frameHeight;
    final frameCount = (image.width / frameHeight).floor();

    return SpriteAnimation.fromFrameData(
      image,
      SpriteAnimationData.sequenced(
        amount: frameCount,
        stepTime: stepTime,
        textureSize: Vector2(frameWidth, frameHeight),
        loop: loop,
      ),
    );
  }

  void setState(HeroAnimationState state) {
    switch (state) {
      case HeroAnimationState.idle:
        animation = _idle;
      case HeroAnimationState.walk:
        animation = _walk;
      case HeroAnimationState.attack:
        animation = _randomAttack();
        animationTicker?.onComplete = () {
          setState(HeroAnimationState.idle);
        };
      case HeroAnimationState.hurt:
        animation = _hurt;
        animationTicker?.onComplete = () {
          setState(HeroAnimationState.idle);
        };
      case HeroAnimationState.dead:
        animation = _dead;
        animationTicker?.onComplete = () {
          onDeadAnimationComplete?.call();
        };
    }
    onStateChanged?.call(state);
  }

  SpriteAnimation _randomAttack() {
    final attacks = [_attack1, _attack2, _attack3];
    return attacks[Random().nextInt(attacks.length)];
  }

  void _debugReport() {
    debugPrint('Starter Hero Asset Folder: $assetFolder');
    debugPrint('Idle Animation Loaded: ${_idle.frames.length} frames');
    debugPrint('Walk Animation Loaded: ${_walk.frames.length} frames');
    debugPrint('Attack_1 Loaded: ${_attack1.frames.length} frames');
    debugPrint('Attack_2 Loaded: ${_attack2.frames.length} frames');
    debugPrint('Attack_3 Loaded: ${_attack3.frames.length} frames');
    debugPrint('Hurt Loaded: ${_hurt.frames.length} frames');
    debugPrint('Dead Loaded: ${_dead.frames.length} frames');
  }
}
