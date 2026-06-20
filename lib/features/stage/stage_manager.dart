import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idle_rpg/domain/domain.dart';

class StageManager extends StateNotifier<AsyncValue<Stage>> {
  final GetStage _getStage;
  final UpdateStage _updateStage;

  StageManager({
    required GetStage getStage,
    required UpdateStage updateStage,
  })  : _getStage = getStage,
        _updateStage = updateStage,
        super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _getStage());
  }

  Future<void> updateStage(Stage stage) async {
    state = await AsyncValue.guard(() async {
      await _updateStage(stage);
      return stage;
    });
  }

  Future<void> advanceStage() async {
    state = await AsyncValue.guard(() async {
      final stage = await _getStage();
      final next = Stage(
        id: stage.id,
        name: stage.name,
        index: stage.index + 1,
        wave: stage.wave,
        enemiesPerWave: stage.enemiesPerWave,
        isBoss: stage.isBoss,
      );
      await _updateStage(next);
      return next;
    });
  }

  Future<void> nextWave() async {
    state = await AsyncValue.guard(() async {
      final stage = await _getStage();
      final isBoss = stage.wave == stage.enemiesPerWave;
      final nextStage = isBoss ? stage.index + 1 : stage.index;
      final nextWave = isBoss ? 1 : stage.wave + 1;
      final next = Stage(
        id: stage.id,
        name: stage.name,
        index: nextStage,
        wave: nextWave,
        enemiesPerWave: stage.enemiesPerWave,
        isBoss: nextWave == stage.enemiesPerWave,
      );
      await _updateStage(next);
      return next;
    });
  }
}
