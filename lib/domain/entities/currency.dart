import 'package:equatable/equatable.dart';

class Currency extends Equatable {
  final String id;
  final int gold;
  final int gems;
  final int souls;

  const Currency({
    required this.id,
    this.gold = 0,
    this.gems = 0,
    this.souls = 0,
  });

  @override
  List<Object?> get props => [id, gold, gems, souls];
}
