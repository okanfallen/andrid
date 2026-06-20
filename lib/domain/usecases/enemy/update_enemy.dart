import 'package:idle_rpg/domain/domain.dart';

class UpdateEnemy {
  final EnemyRepository _repository;

  const UpdateEnemy(this._repository);

  Future<void> call(Enemy enemy) => _repository.write(enemy);
}
