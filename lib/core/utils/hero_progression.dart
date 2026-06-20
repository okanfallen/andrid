import 'dart:math';

class HeroProgression {
  static const List<int> _costs = [
    0,
    1000,
    5000,
    20000,
    75000,
    250000,
    1000000,
    5000000,
    20000000,
    100000000,
  ];

  static int costForIndex(int index) {
    if (index < 0) return 0;
    if (index < _costs.length) return _costs[index];
    return (_costs.last * pow(2.5, index - _costs.length + 1)).toInt();
  }

  static int baseDamage(int index) => (10 * pow(2, index)).toInt();

  static int baseHealth(int index) => (100 * pow(1.5, index)).toInt();

  static double baseAttackSpeed(int index) => 1.0 + index * 0.05;

  static int baseDefense(int index) => index * 2;

  static double baseDodge(int index) => index * 0.01;

  static int upgradeCost(int level, int multiplier) {
    var total = 0;
    for (var i = 0; i < multiplier; i++) {
      final targetLevel = level + i;
      final effectiveLevel = targetLevel < 1 ? 1 : targetLevel;
      total += (100 * effectiveLevel * pow(1.15, effectiveLevel)).toInt();
    }
    return total;
  }
}
