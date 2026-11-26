class TrackingEventModel {
  final String status;
  final String description;
  final DateTime occurredAt;

  TrackingEventModel({
    required this.status,
    required this.description,
    required this.occurredAt,
  });

  factory TrackingEventModel.fromJson(Map<String, dynamic> json) {
    return TrackingEventModel(
      status: json['status'] ?? '',
      description: json['description'] ?? '',
      occurredAt: json['occurred_at'] != null
          ? DateTime.tryParse(json['occurred_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'description': description,
      'occurred_at': occurredAt.toIso8601String(),
    };
  }
}

class TrackingDetailModel {
  final String orderId;
  final String orderNumber;
  final String status;
  final String courier;
  final String? trackingNumber;
  final String? estimatedArrival;
  final List<TrackingEventModel> events;

  TrackingDetailModel({
    required this.orderId,
    required this.orderNumber,
    required this.status,
    required this.courier,
    this.trackingNumber,
    this.estimatedArrival,
    this.events = const [],
  });

  factory TrackingDetailModel.fromJson(Map<String, dynamic> json) {
    var eventList = <TrackingEventModel>[];
    if (json['events'] is List) {
      eventList = (json['events'] as List)
          .map((e) => TrackingEventModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return TrackingDetailModel(
      orderId: json['order_id'] ?? '',
      orderNumber: json['order_number'] ?? '',
      status: json['status'] ?? '',
      courier: json['courier'] ?? 'Reguler',
      trackingNumber: json['tracking_number'],
      estimatedArrival: json['estimated_arrival'],
      events: eventList,
    );
  }
}
