import 'product_model.dart';

class CartItemModel {
  final String id;
  final String? cartId;
  final String productId;
  final String? variantId;
  int quantity;
  bool isSelected;
  final ProductModel product;
  final ProductVariantModel? variant;

  CartItemModel({
    required this.id,
    this.cartId,
    required this.productId,
    this.variantId,
    required this.quantity,
    this.isSelected = true,
    required this.product,
    this.variant,
  });

  int get unitPrice {
    if (variant != null && variant!.priceOverride != null) {
      return variant!.priceOverride!;
    }
    return product.effectivePrice;
  }

  int get originalUnitPrice {
    if (variant != null && variant!.priceOverride != null) {
      return variant!.priceOverride!;
    }
    return product.price;
  }

  int get itemTotal => unitPrice * quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] ?? '',
      cartId: json['cart_id'],
      productId: json['product_id'] ?? '',
      variantId: json['variant_id'],
      quantity: json['quantity'] ?? 1,
      isSelected: json['is_selected'] ?? true,
      product: ProductModel.fromJson(json['product'] ?? {}),
      variant: json['variant'] != null ? ProductVariantModel.fromJson(json['variant']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cart_id': cartId,
      'product_id': productId,
      'variant_id': variantId,
      'quantity': quantity,
      'is_selected': isSelected,
      'product': product.toJson(),
      'variant': variant?.toJson(),
    };
  }

  CartItemModel copyWith({
    int? quantity,
    bool? isSelected,
  }) {
    return CartItemModel(
      id: id,
      cartId: cartId,
      productId: productId,
      variantId: variantId,
      quantity: quantity ?? this.quantity,
      isSelected: isSelected ?? this.isSelected,
      product: product,
      variant: variant,
    );
  }
}
