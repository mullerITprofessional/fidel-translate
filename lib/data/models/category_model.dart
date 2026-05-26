class CategoryModel {
  final int id;
  final String nameEn;
  final String nameAm;
  final String iconName;

  CategoryModel({
    required this.id,
    required this.nameEn,
    required this.nameAm,
    required this.iconName,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int,
      nameEn: map['name_en'] as String? ?? '',
      nameAm: map['name_am'] as String? ?? '',
      iconName: map['icon_name'] as String? ?? 'folder',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name_en': nameEn,
      'name_am': nameAm,
      'icon_name': iconName,
    };
  }
}
