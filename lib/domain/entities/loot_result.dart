import 'package:equatable/equatable.dart';

import 'package:idle_rpg/domain/domain.dart';

class LootResult extends Equatable {
  final int gold;
  final Equipment? equipment;

  const LootResult({
    this.gold = 0,
    this.equipment,
  });

  bool get hasEquipment => equipment != null;

  @override
  List<Object?> get props => [gold, equipment];
}
