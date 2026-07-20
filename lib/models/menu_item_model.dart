class MenuItemModel {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String category; // 'food' or 'drink'
  final String campusBranch; // 'Kampus A' or 'Kampus B' or 'all'
  final String imagePath;
  final bool isAvailable;

  MenuItemModel({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.campusBranch,
    required this.imagePath,
    this.isAvailable = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'campusBranch': campusBranch,
      'imagePath': imagePath,
      'isAvailable': isAvailable ? 1 : 0,
    };
  }

  factory MenuItemModel.fromMap(Map<String, dynamic> map) {
    return MenuItemModel(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      price: map['price'],
      category: map['category'],
      campusBranch: map['campusBranch'],
      imagePath: map['imagePath'],
      isAvailable: map['isAvailable'] == 1,
    );
  }
}
