class CategoryModel {
  final int id;
  final int? parentId;
  final String name;
  final String iconName;
  final String colorHex;
  final bool isActive;

  CategoryModel({
    required this.id,
    this.parentId,
    required this.name,
    required this.iconName,
    required this.colorHex,
    this.isActive = true,
  });

  bool get isMainCategory => parentId == null;

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: (map['id'] as num).toInt(),
      parentId: map['parent_id'] != null ? (map['parent_id'] as num).toInt() : null,
      name: map['name']?.toString() ?? '',
      iconName: map['icon_name']?.toString() ?? 'place',
      colorHex: map['color_hex']?.toString() ?? '#0D9488',
      isActive: (map['is_active'] ?? 1) == 1 || map['is_active'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'parent_id': parentId,
        'name': name,
        'icon_name': iconName,
        'color_hex': colorHex,
        'is_active': isActive ? 1 : 0,
      };
}
