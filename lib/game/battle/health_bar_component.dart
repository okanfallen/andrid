import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

class HealthBarComponent extends PositionComponent {
  final double _maxWidth;
  final double _height;
  final Color _backgroundColor;
  final Color _borderColor;
  final double _borderWidth;
  final double _borderRadius;
  double _targetRatio;
  double _currentRatio;
  bool visible = true;

  HealthBarComponent({
    required Vector2 size,
    super.position,
    Color backgroundColor = const Color(0xFF424242),
    Color borderColor = const Color(0xFF000000),
    double borderWidth = 2,
    double borderRadius = 4,
  })  : _maxWidth = size.x,
        _height = size.y,
        _backgroundColor = backgroundColor,
        _borderColor = borderColor,
        _borderWidth = borderWidth,
        _borderRadius = borderRadius,
        _targetRatio = 1,
        _currentRatio = 1;

  @override
  void update(double dt) {
    super.update(dt);
    final diff = _targetRatio - _currentRatio;
    if (diff.abs() < 0.001) {
      _currentRatio = _targetRatio;
    } else {
      _currentRatio += diff * min(1, 10 * dt);
    }
  }

  @override
  void render(Canvas canvas) {
    if (!visible) return;
    final fullRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, _maxWidth, _height),
      Radius.circular(_borderRadius),
    );
    final bgPaint = Paint()..color = _backgroundColor;
    canvas.drawRRect(fullRect, bgPaint);

    final foregroundWidth = _maxWidth * _currentRatio.clamp(0, 1);
    final foregroundRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, foregroundWidth, _height),
      Radius.circular(_borderRadius),
    );
    final fgPaint = Paint()..color = _healthColor(_currentRatio);
    canvas.drawRRect(foregroundRect, fgPaint);

    final borderPaint = Paint()
      ..color = _borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _borderWidth;
    canvas.drawRRect(fullRect, borderPaint);
  }

  void setHealth(double ratio) {
    _targetRatio = ratio.clamp(0, 1);
  }

  Color _healthColor(double ratio) {
    if (ratio > 0.7) return const Color(0xFF4CAF50);
    if (ratio > 0.3) return const Color(0xFFFFC107);
    return const Color(0xFFF44336);
  }
}
