import 'package:idle_rpg/domain/domain.dart';

class GetInventory {
  final InventoryRepository _repository;

  const GetInventory(this._repository);

  Future<List<Equipment>> call() async {
    final inventory = await _repository.read();
    return inventory ?? [];
  }
}
