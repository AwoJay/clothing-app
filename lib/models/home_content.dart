class HomeBanner {
  final String? id;
  final String title;
  final String subtitle;
  final String discount;
  final String buttonText;
  final String? imageUrl;
  final bool isActive;
  final int order;

  HomeBanner({
    this.id,
    required this.title,
    required this.subtitle,
    required this.discount,
    required this.buttonText,
    this.imageUrl,
    this.isActive = true,
    this.order = 0,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'title': title,
      'subtitle': subtitle,
      'discount': discount,
      'button_text': buttonText,
      'image_url': imageUrl,
      'is_active': isActive,
      'order': order,
    };
    // Only include id if it's not null (for updates)
    if (id != null) {
      map['id'] = id!;
    }
    return map;
  }

  factory HomeBanner.fromJson(Map<String, dynamic> json) {
    return HomeBanner(
      id: json['id'],
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      discount: json['discount'] ?? '',
      buttonText: json['button_text'] ?? 'Shop Now',
      imageUrl: json['image_url'],
      isActive: json['is_active'] ?? true,
      order: json['order'] ?? 0,
    );
  }
}

class Product {
  final String? id;
  final String name;
  final String category;
  final String description;
  final double price;
  final double? originalPrice;
  final String? imageUrl;
  final String? gender; // Male, Female, or null (Not Defined)
  final double? rating; // Product rating (0-5)
  final bool isActive;
  final int order;

  Product({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    this.originalPrice,
    this.imageUrl,
    this.gender,
    this.rating,
    this.isActive = true,
    this.order = 0,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'original_price': originalPrice,
      'image_url': imageUrl,
      'gender': gender,
      'rating': rating,
      'is_active': isActive,
      'order': order,
    };
    // Only include id if it's not null (for updates)
    if (id != null) {
      map['id'] = id!;
    }
    return map;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      originalPrice: json['original_price'] != null
          ? (json['original_price'] as num).toDouble()
          : null,
      imageUrl: json['image_url'],
      gender: json['gender'],
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      isActive: json['is_active'] ?? true,
      order: json['order'] ?? 0,
    );
  }
}

class Category {
  final String? id;
  final String name;
  final String? imageUrl;
  final bool isActive;
  final int order;

  Category({
    this.id,
    required this.name,
    this.imageUrl,
    this.isActive = true,
    this.order = 0,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'is_active': isActive,
      'order': order,
    };
    // Only include id if it's not null (for updates)
    if (id != null) {
      map['id'] = id!;
    }
    // Only include image_url if it's not null (optional field)
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      map['image_url'] = imageUrl;
    }
    return map;
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'] ?? '',
      imageUrl: json['image_url'],
      isActive: json['is_active'] ?? true,
      order: json['order'] ?? 0,
    );
  }
}

