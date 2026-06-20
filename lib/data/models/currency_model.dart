import 'package:idle_rpg/domain/domain.dart';

class CurrencyModel extends Currency {
  const CurrencyModel({
    required super.id,
    super.gold,
    super.gems,
    super.souls,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      id: json['id'] as String,
      gold: json['gold'] as int? ?? 0,
      gems: json['gems'] as int? ?? 0,
      souls: json['souls'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gold': gold,
      'gems': gems,
      'souls': souls,
    };
  }

  CurrencyModel copyWithModel({
    int? gold,
    int? gems,
    int? souls,
  }) {
    return CurrencyModel(
      id: id,
      gold: gold ?? this.gold,
      gems: gems ?? this.gems,
      souls: souls ?? this.souls,
    );
  }
}
