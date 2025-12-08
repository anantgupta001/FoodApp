class Shop {
  final String name;
  final String imageUrl;
  final String category;
  final double? rating; // Made rating nullable
  final int reviewCount;
  final String location;
  final List<MenuItem> menu;

  Shop({
    required this.name,
    required this.imageUrl,
    required this.category,
    this.rating = 0.0, // Provided a default value
    required this.reviewCount,
    required this.location,
    required this.menu,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    var list = json['menu'] as List;
    List<MenuItem> menuList = list.map((i) => MenuItem.fromJson(i)).toList();

    return Shop(
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      category: json['category'] as String,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0, // Safely parse nullable rating and provide default
      reviewCount: json['reviewCount'] as int,
      location: json['location'] as String,
      menu: menuList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'imageUrl': imageUrl,
      'category': category,
      'rating': rating,
      'reviewCount': reviewCount,
      'location': location,
      'menu': menu.map((item) => item.toJson()).toList(),
    };
  }
}

class MenuItem {
  final String name;
  final double price;
  bool isFavorite;
  final double? rating; // Made rating nullable
    final String? shopName; // Add this field
  int quantity;

  MenuItem({
    required this.name,
    required this.price,
    this.isFavorite = false, // Set default for isFavorite
    this.rating, // No longer required
    this.shopName,
    this.quantity = 0,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      isFavorite: json['isFavorite'] as bool? ?? false, // Handle nullable and provide default
      rating: (json['rating'] as num?)?.toDouble(), // Safely parse nullable rating
      shopName: json['shopName'] as String?,
      quantity: json['quantity'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'isFavorite': isFavorite,
      'rating': rating,
      'shopName': shopName, // Serialize shopName
      'quantity': quantity,
    };
  }
}
