import 'package:get/get.dart';
import 'app_routes.dart';
import 'middleware/auth_middleware.dart';
import 'middleware/guest_only_middleware.dart';

// Splash & Onboarding
import 'package:flutter_app/app/modules/splash/views/splash_view.dart';
import 'package:flutter_app/app/modules/splash/bindings/splash_binding.dart';
import 'package:flutter_app/app/modules/onboarding/views/onboarding_view.dart';
import 'package:flutter_app/app/modules/onboarding/bindings/onboarding_binding.dart';

// Auth
import 'package:flutter_app/app/modules/auth/views/login_view.dart';
import 'package:flutter_app/app/modules/auth/views/register_view.dart';
import 'package:flutter_app/app/modules/auth/views/forgot_password_view.dart';
import 'package:flutter_app/app/modules/auth/bindings/auth_binding.dart';

// Main Shell & Tabs
import 'package:flutter_app/app/modules/main_shell/views/main_shell_view.dart';
import 'package:flutter_app/app/modules/main_shell/bindings/main_shell_binding.dart';
import 'package:flutter_app/app/modules/home/views/home_view.dart';
import 'package:flutter_app/app/modules/home/bindings/home_binding.dart';
import 'package:flutter_app/app/modules/category/views/category_view.dart';
import 'package:flutter_app/app/modules/category/bindings/category_binding.dart';
import 'package:flutter_app/app/modules/deals/views/deals_view.dart';
import 'package:flutter_app/app/modules/deals/bindings/deals_binding.dart';
import 'package:flutter_app/app/modules/cart/views/cart_view.dart';
import 'package:flutter_app/app/modules/cart/bindings/cart_binding.dart';
import 'package:flutter_app/app/modules/profile/views/profile_view.dart';
import 'package:flutter_app/app/modules/profile/bindings/profile_binding.dart';

// Products & Search
import 'package:flutter_app/app/modules/product/views/product_list_view.dart';
import 'package:flutter_app/app/modules/product/bindings/product_binding.dart';
import 'package:flutter_app/app/modules/product/views/product_detail_view.dart';
import 'package:flutter_app/app/modules/product/bindings/product_detail_binding.dart';
import 'package:flutter_app/app/modules/product/views/search_view.dart';
import 'package:flutter_app/app/modules/product/bindings/search_binding.dart';

// Shopping & Transactions
import 'package:flutter_app/app/modules/wishlist/views/wishlist_view.dart';
import 'package:flutter_app/app/modules/wishlist/bindings/wishlist_binding.dart';
import 'package:flutter_app/app/modules/checkout/views/checkout_view.dart';
import 'package:flutter_app/app/modules/checkout/bindings/checkout_binding.dart';
import 'package:flutter_app/app/modules/order/views/order_confirmation_view.dart';
import 'package:flutter_app/app/modules/order/views/orders_view.dart';
import 'package:flutter_app/app/modules/order/views/order_detail_view.dart';
import 'package:flutter_app/app/modules/order/views/tracking_view.dart';
import 'package:flutter_app/app/modules/order/bindings/order_binding.dart';

// Profile Sub-pages
import 'package:flutter_app/app/modules/profile/views/addresses_view.dart';
import 'package:flutter_app/app/modules/profile/views/add_edit_address_view.dart';
import 'package:flutter_app/app/modules/profile/views/notifications_view.dart';
import 'package:flutter_app/app/modules/profile/views/settings_view.dart';
import 'package:flutter_app/app/modules/profile/views/help_view.dart';

class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
      middlewares: [GuestOnlyMiddleware()],
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
      middlewares: [GuestOnlyMiddleware()],
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: AuthBinding(),
    ),

    // Main Shell
    GetPage(
      name: AppRoutes.mainShell,
      page: () => const MainShellView(),
      binding: MainShellBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoryView(),
      binding: CategoryBinding(),
    ),
    GetPage(
      name: AppRoutes.deals,
      page: () => const DealsView(),
      binding: DealsBinding(),
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartView(),
      binding: CartBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),

    // Product Listing & Details
    GetPage(
      name: AppRoutes.products,
      page: () => const ProductListView(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const ProductDetailView(),
      binding: ProductDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => const SearchView(),
      binding: SearchBinding(),
    ),

    // Protected Shopping & Transactions (Auth Guarded)
    GetPage(
      name: AppRoutes.wishlist,
      page: () => const WishlistView(),
      binding: WishlistBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutView(),
      binding: CheckoutBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.orderConfirmation,
      page: () => const OrderConfirmationView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.orders,
      page: () => const OrdersView(),
      binding: OrderBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.orderDetail,
      page: () => const OrderDetailView(),
      binding: OrderBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.tracking,
      page: () => const TrackingView(),
      binding: OrderBinding(),
      middlewares: [AuthMiddleware()],
    ),

    // Profile Sub-pages
    GetPage(
      name: AppRoutes.addresses,
      page: () => const AddressesView(),
      binding: ProfileBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.addEditAddress,
      page: () => const AddEditAddressView(),
      binding: ProfileBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsView(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
    ),
    GetPage(
      name: AppRoutes.help,
      page: () => const HelpView(),
    ),
  ];
}
