import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/order_model.dart';
import 'package:flutter_app/app/data/models/tracking_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';

class OrderController extends GetxController {
  final MockDataProvider _provider = MockDataProvider();

  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt selectedTab = 0.obs;

  // Selected Order Detail
  final Rxn<OrderModel> currentOrderDetail = Rxn<OrderModel>();
  final Rxn<TrackingDetailModel> trackingDetail = Rxn<TrackingDetailModel>();
  final RxBool isTrackingLoading = false.obs;

  final List<String> statusTabs = [
    'Semua',
    'Menunggu Bayar',
    'Diproses',
    'Dikirim',
    'Selesai',
    'Dibatalkan',
  ];

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    isLoading.value = true;
    try {
      OrderStatus? statusFilter;
      switch (selectedTab.value) {
        case 1:
          statusFilter = OrderStatus.pendingPayment;
          break;
        case 2:
          statusFilter = OrderStatus.processing;
          break;
        case 3:
          statusFilter = OrderStatus.shipped;
          break;
        case 4:
          statusFilter = OrderStatus.delivered;
          break;
        case 5:
          statusFilter = OrderStatus.cancelled;
          break;
      }
      final list = await _provider.getOrders(status: statusFilter);
      orders.assignAll(list);
    } finally {
      isLoading.value = false;
    }
  }

  void onTabChanged(int index) {
    selectedTab.value = index;
    loadOrders();
  }

  Future<void> loadOrderDetail(String orderId) async {
    isLoading.value = true;
    try {
      final o = await _provider.getOrderById(orderId);
      currentOrderDetail.value = o;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadTracking(String orderId) async {
    isTrackingLoading.value = true;
    try {
      final t = await _provider.getTracking(orderId);
      trackingDetail.value = t;
    } finally {
      isTrackingLoading.value = false;
    }
  }

  Future<void> cancelOrder(String orderId, String reason) async {
    final success = await _provider.cancelOrder(orderId, reason);
    if (success) {
      Get.snackbar('Pesanan Dibatalkan', 'Pesanan telah berhasil dibatalkan');
      loadOrders();
      if (currentOrderDetail.value?.id == orderId) {
        loadOrderDetail(orderId);
      }
    } else {
      Get.snackbar('Gagal Membatalkan', 'Pesanan tidak dapat dibatalkan karena sudah dalam pengiriman.');
    }
  }
}
