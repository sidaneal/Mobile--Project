class MenuPackage {
  MenuPackage({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerGuest,
    required this.imageUrl,
    required this.category,
    required this.isActive,
  });

  final String id;
  final String name;
  final String description;
  final double pricePerGuest;
  final String imageUrl;
  final String category;
  final bool isActive;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price_per_guest': pricePerGuest,
      'image_url': imageUrl,
      'category': category,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory MenuPackage.fromMap(
      Map<String, Object?> map,
      ) {
    return MenuPackage(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      pricePerGuest:
      (map['price_per_guest'] as num)
          .toDouble(),
      imageUrl: map['image_url'] as String,
      category: map['category'] as String,
      isActive:
      (map['is_active'] as int) == 1,
    );
  }
}
