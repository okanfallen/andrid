import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';

class InventoryManager extends StateNotifier<AsyncValue<List<Equipment>>> {
  final GetInventory _getInventory;
  final UpdateInventory _updateInventory;

  InventoryManager({
    required GetInventory getInventory,
    required UpdateInventory updateInventory,
  })  : _getInventory = getInventory,
        _updateInventory = updateInventory,
        super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _getInventory());
  }

  Future<void> updateInventory(List<Equipment> inventory) async {
    state = await AsyncValue.guard(() async {
      await _updateInventory(inventory);
      return inventory;
    });
  }

  Future<void> addEquipment(Equipment equipment) async {
    final current = state.valueOrNull ?? [];
    await updateInventory([...current, equipment]);
  }

  Future<void> removeEquipment(String id) async {
    final current = state.valueOrNull ?? [];
    await updateInventory(current.where((e) => e.id != id).toList());
  }

  Future<void> mergeItems(List<String> ids, Equipment newItem) async {
    final current = state.valueOrNull ?? [];
    final updated = current.where((e) => !ids.contains(e.id)).toList();
    updated.add(newItem);
    await updateInventory(updated);
  }
}
