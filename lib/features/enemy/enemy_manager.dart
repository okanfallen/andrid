import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idle_rpg/domain/domain.dart';

class EnemyManager extends StateNotifier<AsyncValue<Enemy>> {
  final GetEnemy _getEnemy;
  final UpdateEnemy _updateEnemy;

  EnemyManager({
    required GetEnemy getEnemy,
    required UpdateEnemy updateEnemy,
  })  : _getEnemy = getEnemy,
        _updateEnemy = updateEnemy,
        super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _getEnemy());
  }

  Future<void> updateEnemy(Enemy enemy) async {
    state = await AsyncValue.guard(() async {
      await _updateEnemy(enemy);
      return enemy;
    });
  }

  Future<void> spawnEnemy() async {
    state = await AsyncValue.guard(() async {
      final enemy = await _getEnemy();
      return enemy;
    });
  }
}
