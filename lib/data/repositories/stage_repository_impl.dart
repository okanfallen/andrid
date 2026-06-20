import 'package:idle_rpg/core/core.dart';
import 'package:idle_rpg/data/data.dart';
import 'package:idle_rpg/domain/domain.dart';

class StageRepositoryImpl implements StageRepository {
  final LocalSaveDataSource _dataSource;

  StageRepositoryImpl({required LocalSaveDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Stage?> read() async {
    final data = await _dataSource.read();
    if (data == null) return null;
    final stageData = data[AppConstants.stagePrefsKey] as Map<String, dynamic>?;
    if (stageData == null) return null;
    return StageModel.fromJson(stageData);
  }

  @override
  Future<void> write(Stage stage) async {
    final current = await _dataSource.read() ?? {};
    current[AppConstants.stagePrefsKey] = StageModel(
      id: stage.id,
      name: stage.name,
      index: stage.index,
      wave: stage.wave,
      enemiesPerWave: stage.enemiesPerWave,
      isBoss: stage.isBoss,
    ).toJson();
    await _dataSource.write(current);
  }

  @override
  Future<void> delete() async {
    final current = await _dataSource.read() ?? {};
    current.remove(AppConstants.stagePrefsKey);
    await _dataSource.write(current);
  }
}
