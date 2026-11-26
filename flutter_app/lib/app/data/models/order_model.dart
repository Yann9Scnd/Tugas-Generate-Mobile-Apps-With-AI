enum OrderStatus {
  pendingPayment,
  processing,
  shipped,
  delivered,
  cancelled;

  String get label {
    switch (this) {
      case OrderStatus.pendingPayment:
        return 'Menunggu Pembayaran';
      case OrderStatus.processing:
        return 'Diproses';
      case OrderStatus.shipped:
        return 'Dikirim';
      case OrderStatus.delivered:
        return 'Selesai';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  static OrderStatus fromString(String? value) {
    switch (value) {
      case 'processing':
        return OrderStatus.processing;
      case 'shipped':
        return OrderStatus.shipped;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      case 'pending_payment':
      default:
        return OrderStatus.pendingPayment;
    }
  }

  String toApiString() {
    switch (this) {
      case OrderStatus.processing:
        return 'processing';
      case OrderStatus.shipped:
        return 'shipped';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
      case OrderStatus.pendingPayment:
        return 'pending_payment';
    }
  }
}

class OrderItemModel {
  final String id;
  final String orderId;
  final String productId;
  final String? variantId;
  final String nameSnapshot;
  final String? thumbnailUrl;
  final int unitPrice;
  final int quantity;

  OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    this.variantId,
    required this.nameSnapshot,
    this.thumbnailUrl,
    required this.unitPrice,
    required this.quantity,
  });

  int get total => unitPrice * quantity;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] ?? '',
      orderId: json['order_id'] ?? '',
      productId: json['product_id'] ?? '',
      variantId: json['variant_id'],
      nameSnapshot: json['name_snapshot'] ?? json['name'] ?? '',
      thumbnailUrl: json['thumbnail_url'],
      unitPrice: json['unit_price'] ?? 0,
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'variant_id': variantId,
      'name_snapshot': nameSnapshot,
      'thumbnail_url': thumbnailUrl,
      'unit_price': unitPrice,
      'quantity': quantity,
    };
  }
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String userId;
  final Map<String, dynamic> addressSnapshot;
  final String? couponId;
  final int subtotal;
  final int discountTotal;
  final int shippingCost;
  final int total;
  OrderStatus status;
  final String paymentMethod;
  final String shippingCourier;
  final String? trackingNumber;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.addressSnapshot,
    this.couponId,
    required this.subtotal,
    required this.discountTotal,
    required this.shippingCost,
    required this.total,
    required this.status,
    required this.paymentMethod,
    required this.shippingCourier,
    this.trackingNumber,
    required this.createdAt,
    this.items = const [],
  });

  bool get canBeCancelled =>
      status == OrderStatus.pendingPayment || status == OrderStatus.processing;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var itemsList = <OrderItemModel>[];
    if (json['items'] is List) {
      itemsList = (json['items'] as List)
          .map((i) => OrderItemModel.fromJson(Map<String, dynamic>.from(i)))
          .toList();
    }

    return OrderModel(
      id: json['id'] ?? '',
      orderNumber: json['order_number'] ?? '',
      userId: json['user_id'] ?? '',
      addressSnapshot: json['address_snapshot'] is Map
          ? Map<String, dynamic>.from(json['address_snapshot'])
          : {},
      couponId: json['coupon_id'],
      subtotal: json['subtotal'] ?? 0,
      discountTotal: json['discount_total'] ?? 0,
      shippingCost: json['shipping_cost'] ?? 0,
      total: json['total'] ?? 0,
      status: OrderStatus.fromString(json['status']),
      paymentMethod: json['payment_method'] ?? 'Transfer Bank',
      shippingCourier: json['shipping_courier'] ?? 'Reguler',
      trackingNumber: json['tracking_number'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      items: itemsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'user_id': userId,
      'address_snapshot': addressSnapshot,
      'coupon_id': couponId,
      'subtotal': subtotal,
      'discount_total': discountTotal,
      'shipping_cost': shippingCost,
      'total': total,
      'status': status.toApiString(),
      'payment_method': paymentMethod,
      'shipping_courier': shippingCourier,
      'tracking_number': trackingNumber,
      'created_at': createdAt.toIso8601String(),
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}
