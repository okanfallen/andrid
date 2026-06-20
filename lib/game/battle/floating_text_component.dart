import 'package:flame/components.dart';

class FloatingTextComponent extends TextComponent {
  final double _duration;
  final Vector2 _velocity;
  double _elapsed = 0;

  FloatingTextComponent({
    required super.text,
    required super.position,
    super.anchor = Anchor.center,
    super.textRenderer,
    double duration = 0.8,
    Vector2? velocity,
  })  : _duration = duration,
        _velocity = velocity ?? Vector2(0, -30);

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position += _velocity * dt;
    if (_elapsed >= _duration) {
      removeFromParent();
    }
  }
}
