import 'package:idle_rpg/domain/domain.dart';

class GetStage {
  final StageRepository _repository;

  const GetStage(this._repository);

  Future<Stage> call() async {
    final stage = await _repository.read();
    return stage ?? const Stage(id: 'stage_1', name: 'Forest');
  }
}
