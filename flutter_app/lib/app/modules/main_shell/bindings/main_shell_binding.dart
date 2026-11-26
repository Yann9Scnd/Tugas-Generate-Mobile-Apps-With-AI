import 'package:get/get.dart';
import 'package:flutter_app/app/modules/main_shell/controllers/main_shell_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../category/controllers/category_controller.dart';
import '../../deals/controllers/deals_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class MainShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainShellController>(() => MainShellController());
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<CategoryController>(() => CategoryController());
    Get.lazyPut<DealsController>(() => DealsController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
