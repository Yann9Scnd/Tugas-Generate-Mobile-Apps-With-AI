enum ProductSort {
  newest,
  priceAsc,
  priceDesc,
  rating,
}

extension ProductSortExtension on ProductSort {
  String get label {
    switch (this) {
      case ProductSort.newest:
        return 'Terbaru';
      case ProductSort.priceAsc:
        return 'Harga Terendah';
      case ProductSort.priceDesc:
        return 'Harga Tertinggi';
      case ProductSort.rating:
        return 'Ulasan Tertinggi';
    }
  }

  String get apiValue {
    switch (this) {
      case ProductSort.newest:
        return 'newest';
      case ProductSort.priceAsc:
        return 'price_asc';
      case ProductSort.priceDesc:
        return 'price_desc';
      case ProductSort.rating:
        return 'rating';
    }
  }

  static ProductSort fromApi(String? value) {
    switch (value) {
      case 'price_asc':
        return ProductSort.priceAsc;
      case 'price_desc':
        return ProductSort.priceDesc;
      case 'rating':
        return ProductSort.rating;
      case 'newest':
      default:
        return ProductSort.newest;
    }
  }
}

class ProductFilterModel {
  String? categoryId;
  String? query;
  int? minPrice;
  int? maxPrice;
  bool? onlyDiscount;
  bool? inStockOnly;
  ProductSort sortBy;

  ProductFilterModel({
    this.categoryId,
    this.query,
    this.minPrice,
    this.maxPrice,
    this.onlyDiscount,
    this.inStockOnly,
    this.sortBy = ProductSort.newest,
  });

  bool get hasActiveFilter =>
      (categoryId != null && categoryId!.isNotEmpty) ||
      (minPrice != null && minPrice! > 0) ||
      (maxPrice != null && maxPrice! > 0) ||
      (onlyDiscount == true) ||
      (inStockOnly == true);

  void reset() {
    categoryId = null;
    minPrice = null;
    maxPrice = null;
    onlyDiscount = null;
    inStockOnly = null;
    sortBy = ProductSort.newest;
  }

  ProductFilterModel copyWith({
    String? categoryId,
    String? query,
    int? minPrice,
    int? maxPrice,
    bool? onlyDiscount,
    bool? inStockOnly,
    ProductSort? sortBy,
  }) {
    return ProductFilterModel(
      categoryId: categoryId ?? this.categoryId,
      query: query ?? this.query,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      onlyDiscount: onlyDiscount ?? this.onlyDiscount,
      inStockOnly: inStockOnly ?? this.inStockOnly,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}
