import 'package:idle_rpg/domain/domain.dart';

abstract class EnemyRepository {
  Future<Enemy?> read();
  Future<void> write(Enemy enemy);
  Future<void> delete();
}
