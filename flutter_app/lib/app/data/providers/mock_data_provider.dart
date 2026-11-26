import 'dart:async';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../core/exceptions/app_exception.dart';
import '../../core/network/api_service.dart';
import '../models/user_model.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../models/address_model.dart';
import '../models/coupon_model.dart';
import '../models/order_model.dart';
import '../models/tracking_model.dart';
import '../models/product_filter_model.dart';

class MockDataProvider {
  static final MockDataProvider _instance = MockDataProvider._internal();
  factory MockDataProvider() => _instance;
  MockDataProvider._internal() {
    _initData();
  }

  final _uuid = const Uuid();
  late final ApiService _api = Get.find<ApiService>();

  // In-memory persistent state during app session
  UserModel? _currentUser;
  final List<CategoryModel> _categories = [];
  final List<ProductModel> _products = [];
  final List<CartItemModel> _cartItems = [];
  final Set<String> _wishlistIds = {};
  final List<AddressModel> _addresses = [];
  final List<CouponModel> _coupons = [];
  final List<ShippingOptionModel> _shippingOptions = [];
  final List<OrderModel> _orders = [];
  final List<Map<String, dynamic>> _banners = [];

  void _initData() {
    // Current user default mock
    _currentUser = UserModel(
      id: 'u_01',
      name: 'Yann Pratama',
      email: 'yann@mail.com',
      phone: '081234567890',
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    );

    // Banners
    _banners.addAll([
      {
        'id': 'b_01',
        'title': 'Super Sale Elektronik 50%',
        'subtitle': 'Khusus bulan ini dapatkan cashback hingga 50%',
        'image_url': 'https://images.unsplash.com/photo-1550009158-9ebf69173e03?w=800',
        'tag': 'Flash Sale',
      },
      {
        'id': 'b_02',
        'title': 'Gaya Maksimal, Hemat Total',
        'subtitle': 'Koleksi fashion musim dingin terbaru',
        'image_url': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800',
        'tag': 'Fashion',
      },
      {
        'id': 'b_03',
        'title': 'Gratis Ongkir Se-Indonesia',
        'subtitle': 'Tanpa minimum pembelian dengan OrenjiPay',
        'image_url': 'https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=800',
        'tag': 'Promo',
      },
    ]);

    // Categories
    _categories.addAll([
      CategoryModel(id: 'c_01', name: 'Elektronik', slug: 'elektronik', iconUrl: 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=120'),
      CategoryModel(id: 'c_02', name: 'Gadget', slug: 'gadget', iconUrl: 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=120'),
      CategoryModel(id: 'c_03', name: 'Fashion Pria', slug: 'fashion-pria', iconUrl: 'https://images.unsplash.com/photo-1516257984-b1b4d707412e?w=120'),
      CategoryModel(id: 'c_04', name: 'Fashion Wanita', slug: 'fashion-wanita', iconUrl: 'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=120'),
      CategoryModel(id: 'c_05', name: 'Rumah Tangga', slug: 'rumah-tangga', iconUrl: 'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?w=120'),
      CategoryModel(id: 'c_06', name: 'Olahraga', slug: 'olahraga', iconUrl: 'https://images.unsplash.com/photo-1517649763962-0c623266ddc0?w=120'),
    ]);

    // Products
    _products.addAll([
      ProductModel(
        id: 'p_01',
        categoryId: 'c_01',
        categoryName: 'Elektronik',
        name: 'Sony WH-1000XM5 Wireless Headphone',
        description: 'Headphone peredam kebisingan nirkabel premium terdepan di industri dari Sony dengan prosesor V1 dan kualitas suara luar biasa definisi tinggi.',
        price: 6500000,
        discountPrice: 5200000,
        discountPercent: 20,
        stock: 12,
        ratingAvg: 4.8,
        reviewCount: 1285,
        thumbnailUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
        isFeatured: true,
        images: [
          ProductImageModel(id: 'img_1', productId: 'p_01', url: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800'),
          ProductImageModel(id: 'img_2', productId: 'p_01', url: 'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=800'),
        ],
        variants: [
          ProductVariantModel(id: 'v_01', productId: 'p_01', name: 'Hitam Matte', sku: 'SONY-XM5-BLK', stock: 8),
          ProductVariantModel(id: 'v_02', productId: 'p_01', name: 'Silver Platinum', sku: 'SONY-XM5-SLV', stock: 4),
        ],
      ),
      ProductModel(
        id: 'p_02',
        categoryId: 'c_02',
        categoryName: 'Gadget',
        name: 'Apple iPhone 15 Pro Max 256GB',
        description: 'Desain titanium tangguh dan ringan, tombol Aksi yang dapat disesuaikan, chip A17 Pro revolusioner, dan sistem kamera Pro paling bertenaga.',
        price: 24999000,
        discountPrice: 22499000,
        discountPercent: 10,
        stock: 5,
        ratingAvg: 4.9,
        reviewCount: 3420,
        thumbnailUrl: 'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=500',
        isFeatured: true,
        images: [
          ProductImageModel(id: 'img_3', productId: 'p_02', url: 'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=800'),
        ],
        variants: [
          ProductVariantModel(id: 'v_03', productId: 'p_02', name: 'Natural Titanium', sku: 'IP15P-NAT', stock: 3),
          ProductVariantModel(id: 'v_04', productId: 'p_02', name: 'Blue Titanium', sku: 'IP15P-BLU', stock: 2),
        ],
      ),
      ProductModel(
        id: 'p_03',
        categoryId: 'c_03',
        categoryName: 'Fashion Pria',
        name: 'Orenji Oxford Cotton Casual Shirt',
        description: 'Kemeja pria lengan panjang berbahan 100% katun Oxford premium, adem, jahitan rapi, dan nyaman dipakai kerja maupun santai.',
        price: 349000,
        discountPrice: 249000,
        discountPercent: 28,
        stock: 35,
        ratingAvg: 4.6,
        reviewCount: 450,
        thumbnailUrl: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=500',
        isFeatured: true,
        images: [
          ProductImageModel(id: 'img_4', productId: 'p_03', url: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=800'),
        ],
        variants: [
          ProductVariantModel(id: 'v_05', productId: 'p_03', name: 'Putih - M', sku: 'SHT-WHT-M', stock: 15),
          ProductVariantModel(id: 'v_06', productId: 'p_03', name: 'Navy - L', sku: 'SHT-NVY-L', stock: 20),
        ],
      ),
      ProductModel(
        id: 'p_04',
        categoryId: 'c_04',
        categoryName: 'Fashion Wanita',
        name: 'Minimalist Tote Bag Kulit Vegan',
        description: 'Tas selempang & bahu wanita dengan kompartemen luas untuk laptop hingga 14 inci, material kulit sintetis ramah lingkungan anti air.',
        price: 499000,
        discountPrice: 329000,
        discountPercent: 34,
        stock: 22,
        ratingAvg: 4.7,
        reviewCount: 780,
        thumbnailUrl: 'https://images.unsplash.com/photo-1591561954557-26941169b49e?w=500',
        isFeatured: true,
        images: [
          ProductImageModel(id: 'img_5', productId: 'p_04', url: 'https://images.unsplash.com/photo-1591561954557-26941169b49e?w=800'),
        ],
        variants: [
          ProductVariantModel(id: 'v_07', productId: 'p_04', name: 'Caramel Brown', sku: 'BAG-BRN', stock: 12),
          ProductVariantModel(id: 'v_08', productId: 'p_04', name: 'Midnight Black', sku: 'BAG-BLK', stock: 10),
        ],
      ),
      ProductModel(
        id: 'p_05',
        categoryId: 'c_01',
        categoryName: 'Elektronik',
        name: 'Smart Air Purifier HEPA 13 Filter',
        description: 'Pembersih udara pintar dengan sensor debu PM2.5 real-time, kontrol via smartphone, menyaring 99.97% polutan dan virus ruangan.',
        price: 1899000,
        discountPrice: 1499000,
        discountPercent: 21,
        stock: 4, // Limited stock test case
        ratingAvg: 4.8,
        reviewCount: 310,
        thumbnailUrl: 'https://images.unsplash.com/photo-1585771724684-38269d6639fd?w=500',
        isFeatured: false,
      ),
      ProductModel(
        id: 'p_06',
        categoryId: 'c_06',
        categoryName: 'Olahraga',
        name: 'Nike Air Zoom Pegasus 40 Running Shoes',
        description: 'Sepatu lari fleksibel dan responsif dengan bantalan ganda Zoom Air untuk stabilitas ekstra di setiap langkah lari Anda.',
        price: 2199000,
        discountPrice: null, // No discount test case
        stock: 0, // Out of stock test case
        ratingAvg: 4.9,
        reviewCount: 1540,
        thumbnailUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500',
        isFeatured: true,
      ),
      ProductModel(
        id: 'p_07',
        categoryId: 'c_05',
        categoryName: 'Rumah Tangga',
        name: 'Aroma Diffuser Ultrasonic Humidifier 500ml',
        description: 'Humidifier ultrasonik dengan lampu LED 7 warna suasana, pengatur waktu otomatis, dan penyebaran aroma esensial yang menenangkan.',
        price: 250000,
        discountPrice: 175000,
        discountPercent: 30,
        stock: 50,
        ratingAvg: 4.5,
        reviewCount: 620,
        thumbnailUrl: 'https://images.unsplash.com/photo-1608571423902-eed4a5ad8108?w=500',
        isFeatured: false,
      ),
      ProductModel(
        id: 'p_08',
        categoryId: 'c_02',
        categoryName: 'Gadget',
        name: 'Smartwatch AMOLED GPS Fitness Tracker',
        description: 'Jam tangan pintar layar sentuh HD AMOLED, pemantau detak jantung 24 jam, SpO2, tahan air 5ATM, baterai tahan 14 hari.',
        price: 1299000,
        discountPrice: 999000,
        discountPercent: 23,
        stock: 18,
        ratingAvg: 4.7,
        reviewCount: 890,
        thumbnailUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500',
        isFeatured: true,
      ),
      ProductModel(
        id: 'p_09',
        categoryId: 'c_01',
        categoryName: 'Elektronik',
        name: 'Mechanical Gaming Keyboard RGB Hot-swap',
        description: 'Keyboard mekanik switch merah empuk dan responsif, pencahayaan RGB dapat diprogram, koneksi Bluetooth + kabel USB-C.',
        price: 850000,
        discountPrice: 680000,
        discountPercent: 20,
        stock: 14,
        ratingAvg: 4.8,
        reviewCount: 420,
        thumbnailUrl: 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=500',
        isFeatured: false,
      ),
      ProductModel(
        id: 'p_10',
        categoryId: 'c_06',
        categoryName: 'Olahraga',
        name: 'Matras Yoga Anti Slip TPE Eco-Friendly',
        description: 'Matras senam dan yoga tebal 6mm dengan tekstur anti licin di kedua sisi, bebas bau dan ramah lingkungan.',
        price: 180000,
        discountPrice: 135000,
        discountPercent: 25,
        stock: 40,
        ratingAvg: 4.6,
        reviewCount: 290,
        thumbnailUrl: 'https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f?w=500',
        isFeatured: false,
      ),
    ]);

    // Pre-populate wishlist with p_01
    _wishlistIds.add('p_01');

    // Cart items
    _cartItems.add(
      CartItemModel(
        id: 'ci_01',
        cartId: 'cart_01',
        productId: 'p_01',
        variantId: 'v_01',
        quantity: 1,
        isSelected: true,
        product: _products.firstWhere((p) => p.id == 'p_01'),
        variant: _products.firstWhere((p) => p.id == 'p_01').variants.first,
      ),
    );

    // Coupons
    _coupons.addAll([
      CouponModel(
        id: 'cp_01',
        code: 'HEMAT10',
        type: CouponType.percent,
        value: 10,
        maxDiscount: 50000,
        minPurchase: 100000,
        validUntil: DateTime.now().add(const Duration(days: 30)),
      ),
      CouponModel(
        id: 'cp_02',
        code: 'DISKON50K',
        type: CouponType.fixed,
        value: 50000,
        minPurchase: 300000,
        validUntil: DateTime.now().add(const Duration(days: 15)),
      ),
      CouponModel(
        id: 'cp_03',
        code: 'ORENJI20',
        type: CouponType.percent,
        value: 20,
        maxDiscount: 100000,
        minPurchase: 250000,
        validUntil: DateTime.now().add(const Duration(days: 60)),
      ),
    ]);

    // Shipping options
    _shippingOptions.addAll([
      ShippingOptionModel(code: 'REG', name: 'Reguler (J&T / SiCepat)', cost: 15000, etaDays: '2 - 3 hari'),
      ShippingOptionModel(code: 'EXP', name: 'Ekspres (Next Day)', cost: 30000, etaDays: '1 hari'),
      ShippingOptionModel(code: 'KGO', name: 'Kargo (JNE Trucking)', cost: 25000, etaDays: '3 - 5 hari'),
    ]);

    // Addresses
    _addresses.addAll([
      AddressModel(
        id: 'a_01',
        userId: 'u_01',
        label: 'Rumah',
        recipientName: 'Yann Pratama',
        phone: '081234567890',
        province: 'Jawa Timur',
        city: 'Kota Malang',
        district: 'Lowokwaru',
        postalCode: '65141',
        street: 'Jl. Soekarno Hatta No. 45, RT 02 / RW 05',
        isDefault: true,
      ),
      AddressModel(
        id: 'a_02',
        userId: 'u_01',
        label: 'Kantor',
        recipientName: 'Yann Pratama (Orenji Tech)',
        phone: '081234567890',
        province: 'DKI Jakarta',
        city: 'Jakarta Selatan',
        district: 'Kebayoran Baru',
        postalCode: '12160',
        street: 'Sudirman Central Business District (SCBD) Tower A Lt. 12',
        isDefault: false,
      ),
    ]);

    // Historical Orders
    final sampleOrder = OrderModel(
      id: 'o_01',
      orderNumber: 'ORN-20261125-0001',
      userId: 'u_01',
      addressSnapshot: _addresses[0].toJson(),
      subtotal: 5200000,
      discountTotal: 50000,
      shippingCost: 0,
      total: 5150000,
      status: OrderStatus.shipped,
      paymentMethod: 'BCA Virtual Account',
      shippingCourier: 'Reguler (J&T Express)',
      trackingNumber: 'JT99281203912',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      items: [
        OrderItemModel(
          id: 'oi_01',
          orderId: 'o_01',
          productId: 'p_01',
          nameSnapshot: 'Sony WH-1000XM5 Wireless Headphone (Hitam Matte)',
          thumbnailUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
          unitPrice: 5200000,
          quantity: 1,
        ),
      ],
    );
    _orders.add(sampleOrder);
  }

  // --- Auth APIs ---
  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (password == 'wrongpassword') {
      throw Exception('Email atau password salah');
    }
    _currentUser = UserModel(
      id: 'u_01',
      name: email.split('@').first,
      email: email,
      phone: '081234567890',
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      createdAt: DateTime.now(),
    );
    return _currentUser!;
  }

  Future<UserModel> register(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _currentUser = UserModel(
      id: 'u_${_uuid.v4().substring(0, 8)}',
      name: name,
      email: email,
      phone: '',
      createdAt: DateTime.now(),
    );
    return _currentUser!;
  }

  UserModel? getCurrentUser() => _currentUser;

  Future<UserModel> updateProfile(String name, String phone, String? avatarUrl) async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(name: name, phone: phone, avatarUrl: avatarUrl);
    }
    return _currentUser!;
  }

  void setCurrentUser(UserModel user) => _currentUser = user;

  // --- Categories & Home ---
  Future<List<CategoryModel>> getCategories() async {
    try {
      return await _api.getCategories();
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 200));
      return List.from(_categories);
    }
  }

  Future<List<Map<String, dynamic>>> getBanners() async {
    try {
      return await _api.getBanners();
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 200));
      return List.from(_banners);
    }
  }

  // --- Products ---
  Future<List<ProductModel>> getProducts({
    ProductFilterModel? filter,
    int page = 1,
    int limit = 20,
  }) async {
    List<ProductModel> source;
    try {
      source = await _api.getProducts(filter: filter, page: page, limit: limit);
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 350));
      source = List<ProductModel>.from(_products);
    }
    var result = source;

    if (filter != null) {
      if (filter.categoryId != null && filter.categoryId!.isNotEmpty) {
        result = result.where((p) => p.categoryId == filter.categoryId).toList();
      }
      if (filter.query != null && filter.query!.trim().isNotEmpty) {
        final q = filter.query!.trim().toLowerCase();
        result = result.where((p) => p.name.toLowerCase().contains(q) || p.description.toLowerCase().contains(q)).toList();
      }
      if (filter.minPrice != null && filter.minPrice! > 0) {
        result = result.where((p) => p.effectivePrice >= filter.minPrice!).toList();
      }
      if (filter.maxPrice != null && filter.maxPrice! > 0) {
        result = result.where((p) => p.effectivePrice <= filter.maxPrice!).toList();
      }
      if (filter.onlyDiscount == true) {
        result = result.where((p) => p.hasDiscount).toList();
      }
      if (filter.inStockOnly == true) {
        result = result.where((p) => p.stock > 0).toList();
      }

      // Sort
      switch (filter.sortBy) {
        case ProductSort.priceAsc:
          result.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
          break;
        case ProductSort.priceDesc:
          result.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
          break;
        case ProductSort.rating:
          result.sort((a, b) => b.ratingAvg.compareTo(a.ratingAvg));
          break;
        case ProductSort.newest:
          break;
      }
    }

    // Attach wishlisted flag
    return result.map((p) => p.copyWith(isWishlisted: _wishlistIds.contains(p.id))).toList();
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      final product = await _api.getProductById(id);
      if (product != null) {
        return product.copyWith(isWishlisted: _wishlistIds.contains(product.id));
      }
      return null;
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 250));
      try {
        final p = _products.firstWhere((prod) => prod.id == id);
        return p.copyWith(isWishlisted: _wishlistIds.contains(p.id));
      } catch (_) {
        return null;
      }
    }
  }

  Future<List<ProductModel>> getRelatedProducts(String categoryId, String excludeId) async {
    List<ProductModel> source;
    try {
      source = await _api.getProducts(
        filter: ProductFilterModel(categoryId: categoryId),
      );
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 200));
      source = List<ProductModel>.from(_products);
    }
    return source
        .where((p) => p.categoryId == categoryId && p.id != excludeId)
        .map((p) => p.copyWith(isWishlisted: _wishlistIds.contains(p.id)))
        .toList();
  }

  // --- Wishlist ---
  Set<String> getWishlistIds() => Set.from(_wishlistIds);

  Future<bool> toggleWishlist(String productId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
      return false;
    } else {
      _wishlistIds.add(productId);
      return true;
    }
  }

  Future<List<ProductModel>> getWishlistProducts() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return _products
        .where((p) => _wishlistIds.contains(p.id))
        .map((p) => p.copyWith(isWishlisted: true))
        .toList();
  }

  // --- Cart ---
  List<CartItemModel> getCartItems() => List.from(_cartItems);

  Future<void> addToCart(ProductModel product, {ProductVariantModel? variant, int quantity = 1}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _cartItems.indexWhere((item) =>
        item.productId == product.id && item.variantId == variant?.id);

    if (index >= 0) {
      _cartItems[index].quantity += quantity;
    } else {
      _cartItems.add(
        CartItemModel(
          id: 'ci_${_uuid.v4().substring(0, 8)}',
          productId: product.id,
          variantId: variant?.id,
          quantity: quantity,
          isSelected: true,
          product: product,
          variant: variant,
        ),
      );
    }
  }

  Future<void> updateCartQuantity(String itemId, int quantity) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _cartItems.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      if (quantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index].quantity = quantity;
      }
    }
  }

  Future<void> toggleCartSelection(String itemId, bool isSelected) async {
    final index = _cartItems.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      _cartItems[index].isSelected = isSelected;
    }
  }

  Future<void> removeCartItem(String itemId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _cartItems.removeWhere((item) => item.id == itemId);
  }

  Future<void> clearSelectedCartItems() async {
    _cartItems.removeWhere((item) => item.isSelected);
  }

  // --- Address ---
  Future<List<AddressModel>> getAddresses() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.from(_addresses);
  }

  Future<AddressModel> addAddress(AddressModel address) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final newAddress = AddressModel(
      id: 'a_${_uuid.v4().substring(0, 8)}',
      userId: address.userId,
      label: address.label,
      recipientName: address.recipientName,
      phone: address.phone,
      province: address.province,
      city: address.city,
      district: address.district,
      postalCode: address.postalCode,
      street: address.street,
      isDefault: _addresses.isEmpty ? true : address.isDefault,
    );
    if (newAddress.isDefault) {
      for (var a in _addresses) {
        _addresses[_addresses.indexOf(a)] = a.copyWith(isDefault: false);
      }
    }
    _addresses.add(newAddress);
    return newAddress;
  }

  Future<AddressModel> updateAddress(AddressModel address) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final index = _addresses.indexWhere((a) => a.id == address.id);
    if (index >= 0) {
      if (address.isDefault) {
        for (var a in _addresses) {
          _addresses[_addresses.indexOf(a)] = a.copyWith(isDefault: false);
        }
      }
      _addresses[index] = address;
    }
    return address;
  }

  Future<void> deleteAddress(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _addresses.removeWhere((a) => a.id == id);
    if (_addresses.isNotEmpty && !_addresses.any((a) => a.isDefault)) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
  }

  // --- Shipping & Coupons ---
  Future<List<ShippingOptionModel>> getShippingOptions() async {
    try {
      return await _api.getShippingOptions();
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 150));
      return List.from(_shippingOptions);
    }
  }

  Future<List<CouponModel>> getCoupons() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.from(_coupons);
  }

  Future<CouponModel?> validateCoupon(String code, int subtotal) async {
    try {
      return await _api.validateCoupon(code, subtotal);
    } on AppException catch (e) {
      if (e.type != AppExceptionType.network) rethrow;
    } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 300));
    final coupon = _coupons.firstWhere(
      (c) => c.code.toUpperCase() == code.trim().toUpperCase(),
      orElse: () => throw Exception('Kode kupon tidak valid atau telah kedaluwarsa.'),
    );
    if (coupon.minPurchase != null && subtotal < coupon.minPurchase!) {
      throw Exception('Minimum belanja untuk kupon ini adalah Rp ${coupon.minPurchase}');
    }
    return coupon;
  }

  // --- Orders & Checkout ---
  Future<List<OrderModel>> getOrders({OrderStatus? status}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (status != null) {
      return _orders.where((o) => o.status == status).toList();
    }
    return List.from(_orders);
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _orders.firstWhere((o) => o.id == orderId);
    } catch (_) {
      return null;
    }
  }

  Future<OrderModel> createOrder({
    required AddressModel address,
    required ShippingOptionModel shipping,
    required String paymentMethod,
    required List<CartItemModel> items,
    CouponModel? coupon,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    // Calculate totals server-side
    int subtotal = 0;
    int discountTotal = 0;
    for (var item in items) {
      subtotal += item.product.price * item.quantity;
      if (item.product.hasDiscount) {
        discountTotal += (item.product.price - item.product.effectivePrice) * item.quantity;
      }
    }

    int voucherDiscount = coupon != null ? coupon.calculateDiscount(subtotal - discountTotal) : 0;
    discountTotal += voucherDiscount;

    // Free shipping threshold >= Rp 250.000 (A-16)
    int shippingCost = (subtotal - discountTotal >= 250000) ? 0 : shipping.cost;
    int finalTotal = (subtotal - discountTotal) + shippingCost;
    if (finalTotal < 0) finalTotal = 0;

    final orderItems = items.map((ci) {
      return OrderItemModel(
        id: 'oi_${_uuid.v4().substring(0, 8)}',
        orderId: '',
        productId: ci.productId,
        variantId: ci.variantId,
        nameSnapshot: ci.product.name + (ci.variant != null ? ' (${ci.variant!.name})' : ''),
        thumbnailUrl: ci.product.thumbnailUrl,
        unitPrice: ci.unitPrice,
        quantity: ci.quantity,
      );
    }).toList();

    final order = OrderModel(
      id: 'o_${_uuid.v4().substring(0, 8)}',
      orderNumber: 'ORN-${DateTime.now().year}${DateTime.now().month.toString().padLeft(2, '0')}${DateTime.now().day.toString().padLeft(2, '0')}-${(1000 + _orders.length).toString()}',
      userId: _currentUser?.id ?? 'guest',
      addressSnapshot: address.toJson(),
      couponId: coupon?.id,
      subtotal: subtotal,
      discountTotal: discountTotal,
      shippingCost: shippingCost,
      total: finalTotal,
      status: OrderStatus.pendingPayment,
      paymentMethod: paymentMethod,
      shippingCourier: shipping.name,
      createdAt: DateTime.now(),
      items: orderItems,
    );

    _orders.insert(0, order);
    await clearSelectedCartItems();
    return order;
  }

  Future<bool> processMockPayment(String orderId, {bool simulateSuccess = true}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      if (simulateSuccess) {
        _orders[index].status = OrderStatus.processing;
        return true;
      } else {
        return false;
      }
    }
    return false;
  }

  Future<bool> cancelOrder(String orderId, String reason) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index >= 0 && _orders[index].canBeCancelled) {
      _orders[index].status = OrderStatus.cancelled;
      return true;
    }
    return false;
  }

  Future<TrackingDetailModel> getTracking(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final order = await getOrderById(orderId);
    final status = order?.status ?? OrderStatus.processing;

    final events = <TrackingEventModel>[
      TrackingEventModel(
        status: 'Order Placed',
        description: 'Pesanan telah dibuat dan pembayaran diverifikasi.',
        occurredAt: order?.createdAt ?? DateTime.now(),
      ),
    ];

    if (status == OrderStatus.processing || status == OrderStatus.shipped || status == OrderStatus.delivered) {
      events.add(
        TrackingEventModel(
          status: 'Diproses Penjual',
          description: 'Pesanan sedang dikemas oleh penjual dan menunggu penjemputan kurir.',
          occurredAt: (order?.createdAt ?? DateTime.now()).add(const Duration(hours: 3)),
        ),
      );
    }

    if (status == OrderStatus.shipped || status == OrderStatus.delivered) {
      events.add(
        TrackingEventModel(
          status: 'Dalam Pengiriman',
          description: 'Paket telah diserahkan ke kurir dan sedang dalam perjalanan ke kota tujuan.',
          occurredAt: (order?.createdAt ?? DateTime.now()).add(const Duration(hours: 12)),
        ),
      );
    }

    if (status == OrderStatus.delivered) {
      events.add(
        TrackingEventModel(
          status: 'Tiba di Tujuan',
          description: 'Paket telah diterima oleh penerima yang bersangkutan.',
          occurredAt: (order?.createdAt ?? DateTime.now()).add(const Duration(days: 2)),
        ),
      );
    }

    return TrackingDetailModel(
      orderId: orderId,
      orderNumber: order?.orderNumber ?? 'ORN-MOCK',
      status: status.label,
      courier: order?.shippingCourier ?? 'Reguler (J&T Express)',
      trackingNumber: order?.trackingNumber ?? 'JT883921901',
      estimatedArrival: 'Besok, 18:00 WIB',
      events: events.reversed.toList(),
    );
  }
}
