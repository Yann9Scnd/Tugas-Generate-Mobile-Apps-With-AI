import 'package:get/get.dart';
import 'package:flutter_app/app/modules/deals/controllers/deals_controller.dart';

class DealsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DealsController>(() => DealsController());
  }
}
