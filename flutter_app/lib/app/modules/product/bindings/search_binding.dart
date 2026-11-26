import 'package:get/get.dart';
import 'package:flutter_app/app/modules/product/controllers/search_controller.dart' as search_ctrl;

class SearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<search_ctrl.SearchController>(() => search_ctrl.SearchController());
  }
}
