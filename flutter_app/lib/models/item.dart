class Item {
  final int? id;
  final String name;
  final String category;
  final String? subCategory;
  final double price;
  final String? imageUrl;
  final String? note;
  final String? createdAt;

  Item({
    this.id,
    required this.name,
    required this.category,
    this.subCategory,
    this.price = 0,
    this.imageUrl,
    this.note,
    this.createdAt,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      subCategory: json['sub_category'],
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['image_url'],
      note: json['note'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'sub_category': subCategory,
      'price': price,
      'image_url': imageUrl,
      'note': note,
    };
  }

  Item copyWith({
    int? id,
    String? name,
    String? category,
    String? subCategory,
    double? price,
    String? imageUrl,
    String? note,
    String? createdAt,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
