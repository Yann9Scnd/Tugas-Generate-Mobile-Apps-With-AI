class ProductVariantModel {
  final String id;
  final String productId;
  final String name;
  final String sku;
  final int? priceOverride;
  final int stock;

  ProductVariantModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.sku,
    this.priceOverride,
    required this.stock,
  });

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    return ProductVariantModel(
      id: json['id'] ?? '',
      productId: json['product_id'] ?? '',
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      priceOverride: json['price_override'],
      stock: json['stock'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'name': name,
      'sku': sku,
      'price_override': priceOverride,
      'stock': stock,
    };
  }
}

class ProductImageModel {
  final String id;
  final String productId;
  final String url;
  final int sortOrder;

  ProductImageModel({
    required this.id,
    required this.productId,
    required this.url,
    this.sortOrder = 0,
  });

  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    return ProductImageModel(
      id: json['id'] ?? '',
      productId: json['product_id'] ?? '',
      url: json['url'] ?? '',
      sortOrder: json['sort_order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'url': url,
      'sort_order': sortOrder,
    };
  }
}

enum StockStatus {
  inStock,
  limitedStock,
  outOfStock,
}

class ProductModel {
  final String id;
  final String categoryId;
  final String? categoryName;
  final String name;
  final String description;
  final int price;
  final int? discountPrice;
  final int? discountPercent;
  final int stock;
  final double ratingAvg;
  final int reviewCount;
  final String thumbnailUrl;
  final bool isFeatured;
  final List<ProductImageModel> images;
  final List<ProductVariantModel> variants;
  final bool isWishlisted;

  ProductModel({
    required this.id,
    required this.categoryId,
    this.categoryName,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    this.discountPercent,
    required this.stock,
    required this.ratingAvg,
    required this.reviewCount,
    required this.thumbnailUrl,
    this.isFeatured = false,
    this.images = const [],
    this.variants = const [],
    this.isWishlisted = false,
  });

  // Effective price to be paid
  int get effectivePrice => discountPrice ?? price;

  // Stock status logic
  StockStatus get stockStatus {
    if (stock <= 0) return StockStatus.outOfStock;
    if (stock <= 5) return StockStatus.limitedStock;
    return StockStatus.inStock;
  }

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  int get computedDiscountPercent {
    if (discountPercent != null) return discountPercent!;
    if (hasDiscount) {
      return (((price - discountPrice!) / price) * 100).round();
    }
    return 0;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    String? catName;
    String catId = json['category_id'] ?? '';
    if (json['category'] is Map) {
      catId = json['category']['id'] ?? catId;
      catName = json['category']['name'];
    } else if (json['category_name'] != null) {
      catName = json['category_name'];
    }

    var imgList = <ProductImageModel>[];
    if (json['images'] is List) {
      imgList = (json['images'] as List)
          .map((i) => ProductImageModel.fromJson(Map<String, dynamic>.from(i)))
          .toList();
    }

    var varList = <ProductVariantModel>[];
    if (json['variants'] is List) {
      varList = (json['variants'] as List)
          .map((v) => ProductVariantModel.fromJson(Map<String, dynamic>.from(v)))
          .toList();
    }

    return ProductModel(
      id: json['id'] ?? '',
      categoryId: catId,
      categoryName: catName,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? 0,
      discountPrice: json['discount_price'],
      discountPercent: json['discount_percent'],
      stock: json['stock'] ?? 0,
      ratingAvg: (json['rating_avg'] != null) ? (json['rating_avg'] as num).toDouble() : 0.0,
      reviewCount: json['review_count'] ?? 0,
      thumbnailUrl: json['thumbnail_url'] ?? '',
      isFeatured: json['is_featured'] ?? false,
      images: imgList,
      variants: varList,
      isWishlisted: json['is_wishlisted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'category_name': categoryName,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'discount_percent': discountPercent,
      'stock': stock,
      'rating_avg': ratingAvg,
      'review_count': reviewCount,
      'thumbnail_url': thumbnailUrl,
      'is_featured': isFeatured,
      'images': images.map((i) => i.toJson()).toList(),
      'variants': variants.map((v) => v.toJson()).toList(),
      'is_wishlisted': isWishlisted,
    };
  }

  ProductModel copyWith({
    bool? isWishlisted,
    int? stock,
  }) {
    return ProductModel(
      id: id,
      categoryId: categoryId,
      categoryName: categoryName,
      name: name,
      description: description,
      price: price,
      discountPrice: discountPrice,
      discountPercent: discountPercent,
      stock: stock ?? this.stock,
      ratingAvg: ratingAvg,
      reviewCount: reviewCount,
      thumbnailUrl: thumbnailUrl,
      isFeatured: isFeatured,
      images: images,
      variants: variants,
      isWishlisted: isWishlisted ?? this.isWishlisted,
    );
  }
}
