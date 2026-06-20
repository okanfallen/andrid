enum EquipmentType {
  weapon,
  helmet,
  armor,
  gloves,
  boots,
  accessory,
}

extension EquipmentTypeName on EquipmentType {
  String get displayName {
    return switch (this) {
      EquipmentType.weapon => 'Weapon',
      EquipmentType.helmet => 'Helmet',
      EquipmentType.armor => 'Armor',
      EquipmentType.gloves => 'Gloves',
      EquipmentType.boots => 'Boots',
      EquipmentType.accessory => 'Accessory',
    };
  }
}
