import 'package:idle_rpg/core/core.dart';
import 'package:idle_rpg/data/data.dart';
import 'package:idle_rpg/domain/domain.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final LocalSaveDataSource _dataSource;

  InventoryRepositoryImpl({required LocalSaveDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<List<Equipment>?> read() async {
    final data = await _dataSource.read();
    if (data == null) return null;
    final inventoryData = data[AppConstants.inventoryPrefsKey] as List<dynamic>?;
    if (inventoryData == null) return null;
    return inventoryData
        .cast<Map<String, dynamic>>()
        .map(EquipmentModel.fromJson)
        .toList();
  }

  @override
  Future<void> write(List<Equipment> inventory) async {
    final current = await _dataSource.read() ?? {};
    current[AppConstants.inventoryPrefsKey] = inventory
        .map(
          (equipment) => EquipmentModel(
            id: equipment.id,
            name: equipment.name,
            type: equipment.type,
            rarity: equipment.rarity,
            level: equipment.level,
            healthBonus: equipment.healthBonus,
            damageBonus: equipment.damageBonus,
            attackSpeedBonus: equipment.attackSpeedBonus,
          ).toJson(),
        )
        .toList();
    await _dataSource.write(current);
  }

  @override
  Future<void> delete() async {
    final current = await _dataSource.read() ?? {};
    current.remove(AppConstants.inventoryPrefsKey);
    await _dataSource.write(current);
  }
}
