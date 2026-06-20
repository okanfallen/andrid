import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/data/data.dart';

class SaveRepositoryImpl implements SaveRepository {
  final LocalSaveDataSource _local;
  final RemoteSaveDataSource _remote;

  SaveRepositoryImpl({
    required LocalSaveDataSource local,
    required RemoteSaveDataSource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<GameSave?> load() async {
    final remote = await _remote.read();
    if (remote != null) {
      return GameSaveModel.fromJson(remote);
    }
    final local = await _local.read();
    if (local != null) {
      return GameSaveModel.fromJson(local);
    }
    return null;
  }

  @override
  Future<void> save(GameSave data) async {
    final json = GameSaveModel(
      currency: data.currency,
      stage: data.stage,
      heroes: data.heroes,
      inventory: data.inventory,
      playerStats: data.playerStats,
      passiveBonuses: data.passiveBonuses,
      globalUpgrades: data.globalUpgrades,
      achievements: data.achievements,
      dailyQuests: data.dailyQuests,
      settings: data.settings,
      battlePass: data.battlePass,
      savedAt: data.savedAt,
      version: data.version,
    ).toJson();
    await _local.write(json);
    await _remote.write(json);
  }

  @override
  Future<void> clear() async {
    await _local.delete();
    await _remote.delete();
  }
}
