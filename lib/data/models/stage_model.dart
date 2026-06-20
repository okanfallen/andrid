import 'package:idle_rpg/domain/domain.dart';

class StageModel extends Stage {
  const StageModel({
    required super.id,
    required super.name,
    super.index,
    super.wave,
    super.enemiesPerWave,
    super.isBoss,
  });

  factory StageModel.fromJson(Map<String, dynamic> json) {
    return StageModel(
      id: json['id'] as String,
      name: json['name'] as String,
      index: json['index'] as int? ?? 1,
      wave: json['wave'] as int? ?? 1,
      enemiesPerWave: json['enemiesPerWave'] as int? ?? 10,
      isBoss: json['isBoss'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'index': index,
      'wave': wave,
      'enemiesPerWave': enemiesPerWave,
      'isBoss': isBoss,
    };
  }
}
