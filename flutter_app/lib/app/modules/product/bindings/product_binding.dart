import 'package:get/get.dart';
import 'package:flutter_app/app/modules/product/controllers/product_list_controller.dart';

class ProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductListController>(() => ProductListController());
  }
}
