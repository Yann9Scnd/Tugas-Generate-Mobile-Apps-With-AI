import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/data/models/coupon_model.dart';
import 'package:flutter_app/app/data/models/product_filter_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';

class DealsController extends GetxController {
  final MockDataProvider _provider = MockDataProvider();

  final RxList<ProductModel> dealProducts = <ProductModel>[].obs;
  final RxList<CouponModel> availableCoupons = <CouponModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString selectedFilter = 'Semua'.obs;

  final List<String> filterOptions = ['Semua', 'Flash Sale', 'Diskon Terbesar', 'Kupon'];

  @override
  void onInit() {
    super.onInit();
    loadDeals();
  }

  Future<void> loadDeals() async {
    isLoading.value = true;
    try {
      final prods = await _provider.getProducts(
        filter: ProductFilterModel(
          onlyDiscount: true,
          sortBy: selectedFilter.value == 'Diskon Terbesar' ? ProductSort.priceAsc : ProductSort.newest,
        ),
      );
      dealProducts.assignAll(prods);

      final coupons = await _provider.getCoupons();
      availableCoupons.assignAll(coupons);
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
    loadDeals();
  }
}
