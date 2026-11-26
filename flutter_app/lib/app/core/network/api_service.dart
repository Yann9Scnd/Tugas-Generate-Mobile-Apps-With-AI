import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../exceptions/app_exception.dart';
import '../../data/models/category_model.dart';
import '../../data/models/coupon_model.dart';
import '../../data/models/product_filter_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/user_model.dart';
import 'api_client.dart';

class ApiService {
  final ApiClient client;

  ApiService({required this.client});

  Future<dynamic> _request(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      final body = response.data;
      if (body is Map && body['error'] != null) {
        final err = _asMap(body['error']);
        throw AppException(
          message: err['message'] ?? 'Terjadi kesalahan.',
          code: err['code'],
          statusCode: response.statusCode,
        );
      }
      if (body is Map && body.containsKey('data')) return body['data'];
      return body;
    } on DioException catch (e) {
      final error = e.error;
      if (error is AppException) throw error;
      throw AppException(
        message: e.message ?? 'Koneksi gagal atau waktu habis.',
        type: AppExceptionType.network,
      );
    }
  }

  List<dynamic> _asList(dynamic value) => value is List ? value : const [];

  Map<String, dynamic> _asMap(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  Future<void> _saveTokens(Map<String, dynamic> data) async {
    final access = data['access_token'];
    final refresh = data['refresh_token'];
    if (access is String && access.isNotEmpty) {
      await client.storageService.saveAccessToken(access);
    }
    if (refresh is String && refresh.isNotEmpty) {
      await client.storageService.saveRefreshToken(refresh);
    }
  }

  Future<List<Map<String, dynamic>>> getBanners() async {
    final data = await _request(() => client.dio.get(ApiConstants.home));
    final banners = _asMap(data)['banners'];
    return _asList(banners).map((e) => _asMap(e)).toList();
  }

  Future<List<CategoryModel>> getCategories() async {
    final data = await _request(() => client.dio.get(ApiConstants.categories));
    return _asList(data).map((e) => CategoryModel.fromJson(_asMap(e))).toList();
  }

  Future<List<ProductModel>> getProducts({
    ProductFilterModel? filter,
    int page = 1,
    int limit = 20,
  }) async {
    final query = <String, dynamic>{'page': page, 'limit': limit};
    if (filter != null && filter.categoryId != null && filter.categoryId!.isNotEmpty) {
      query['category_id'] = filter.categoryId;
    }
    if (filter != null && filter.query != null && filter.query!.trim().isNotEmpty) {
      query['q'] = filter.query!.trim();
    }
    final data = await _request(
      () => client.dio.get(ApiConstants.products, queryParameters: query),
    );
    return _asList(data).map((e) => ProductModel.fromJson(_asMap(e))).toList();
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      final data = await _request(
        () => client.dio.get('${ApiConstants.products}/$id'),
      );
      return ProductModel.fromJson(_asMap(data));
    } on AppException catch (e) {
      if (e.type == AppExceptionType.notFound) return null;
      rethrow;
    }
  }

  Future<List<ShippingOptionModel>> getShippingOptions() async {
    final data = await _request(() => client.dio.get(ApiConstants.shippingOptions));
    return _asList(data).map((e) => ShippingOptionModel.fromJson(_asMap(e))).toList();
  }

  Future<CouponModel> validateCoupon(String code, int subtotal) async {
    final data = await _request(
      () => client.dio.post(
        ApiConstants.couponsValidate,
        data: {'code': code, 'subtotal': subtotal},
      ),
    );
    return CouponModel.fromJson(_asMap(_asMap(data)['coupon']));
  }

  Future<UserModel> login(String email, String password) async {
    final data = await _request(
      () => client.dio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      ),
    );
    final map = _asMap(data);
    await _saveTokens(map);
    return UserModel.fromJson(_asMap(map['user']));
  }

  Future<UserModel> register(String name, String email, String password) async {
    final data = await _request(
      () => client.dio.post(
        ApiConstants.register,
        data: {'name': name, 'email': email, 'password': password},
      ),
    );
    final map = _asMap(data);
    await _saveTokens(map);
    return UserModel.fromJson(_asMap(map['user']));
  }

  Future<UserModel> getProfile() async {
    final data = await _request(() => client.dio.get(ApiConstants.profile));
    return UserModel.fromJson(_asMap(data));
  }
}
