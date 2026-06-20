import 'package:idle_rpg/core/core.dart';
import 'package:idle_rpg/data/data.dart';
import 'package:idle_rpg/domain/domain.dart';

class EnemyRepositoryImpl implements EnemyRepository {
  final LocalSaveDataSource _dataSource;

  EnemyRepositoryImpl({required LocalSaveDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Enemy?> read() async {
    final data = await _dataSource.read();
    if (data == null) return null;
    final enemyData = data[AppConstants.enemyPrefsKey] as Map<String, dynamic>?;
    if (enemyData == null) return null;
    return EnemyModel.fromJson(enemyData);
  }

  @override
  Future<void> write(Enemy enemy) async {
    final current = await _dataSource.read() ?? {};
    current[AppConstants.enemyPrefsKey] = EnemyModel(
      id: enemy.id,
      name: enemy.name,
      level: enemy.level,
      maxHealth: enemy.maxHealth,
      damage: enemy.damage,
      attackSpeed: enemy.attackSpeed,
      rewardExperience: enemy.rewardExperience,
      rewardGold: enemy.rewardGold,
    ).toJson();
    await _dataSource.write(current);
  }

  @override
  Future<void> delete() async {
    final current = await _dataSource.read() ?? {};
    current.remove(AppConstants.enemyPrefsKey);
    await _dataSource.write(current);
  }
}
