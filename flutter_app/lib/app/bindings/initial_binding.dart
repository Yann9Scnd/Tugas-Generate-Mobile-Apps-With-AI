import 'package:get/get.dart';
import 'package:flutter_app/app/core/services/storage_service.dart';
import 'package:flutter_app/app/core/services/auth_service.dart';
import 'package:flutter_app/app/core/network/api_client.dart';
import 'package:flutter_app/app/core/network/api_service.dart';
import 'package:flutter_app/app/modules/cart/controllers/cart_controller.dart';
import 'package:flutter_app/app/modules/wishlist/controllers/wishlist_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Persistent Services
    final storage = Get.isRegistered<StorageService>()
        ? Get.find<StorageService>()
        : Get.put<StorageService>(StorageService(), permanent: true);
    Get.put<ApiClient>(ApiClient(storageService: storage), permanent: true);
    Get.put<ApiService>(ApiService(client: Get.find<ApiClient>()), permanent: true);
    Get.put<AuthService>(AuthService(storageService: storage), permanent: true);

    // Global Controllers (PRD Section 14 & 16: Cart & Wishlist permanent)
    Get.put<CartController>(CartController(), permanent: true);
    Get.put<WishlistController>(WishlistController(), permanent: true);
  }
}
