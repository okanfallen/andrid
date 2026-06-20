import 'package:idle_rpg/domain/domain.dart';

class GetEnemy {
  final EnemyRepository _repository;

  const GetEnemy(this._repository);

  Future<Enemy> call() async {
    final enemy = await _repository.read();
    return enemy ?? const Enemy(id: 'enemy_1', name: 'Slime');
  }
}
