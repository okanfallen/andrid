import 'package:idle_rpg/domain/domain.dart';

class UpdateStage {
  final StageRepository _repository;

  const UpdateStage(this._repository);

  Future<void> call(Stage stage) => _repository.write(stage);
}
