import 'package:equatable/equatable.dart';

class Stage extends Equatable {
  final String id;
  final String name;
  final int index;
  final int wave;
  final int enemiesPerWave;
  final bool isBoss;

  const Stage({
    required this.id,
    required this.name,
    this.index = 1,
    this.wave = 1,
    this.enemiesPerWave = 10,
    this.isBoss = false,
  });

  @override
  List<Object?> get props => [id, name, index, wave, enemiesPerWave, isBoss];
}
