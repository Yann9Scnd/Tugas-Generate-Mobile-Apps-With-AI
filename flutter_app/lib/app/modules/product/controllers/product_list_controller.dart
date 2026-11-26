import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/data/models/product_filter_model.dart';
import 'package:flutter_app/app/data/models/category_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';
import 'package:flutter_app/app/core/services/storage_service.dart';
import 'package:flutter_app/app/core/utils/debouncer.dart';
import 'package:flutter_app/app/core/network/api_result.dart';

class ProductListArgs {
  final String? title;
  final String? categoryId;
  final String? query;
  final bool? onlyDiscount;
  final ProductSort? sort;

  ProductListArgs({
    this.title,
    this.categoryId,
    this.query,
    this.onlyDiscount,
    this.sort,
  });
}

class ProductListController extends GetxController {
  final MockDataProvider _provider = MockDataProvider();
  final StorageService _storage = Get.find<StorageService>();

  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(delay: const Duration(milliseconds: 400));

  final Rx<ViewState> viewState = ViewState.initial.obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  final Rx<ProductFilterModel> filter = ProductFilterModel().obs;
  final RxBool isGridView = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxString pageTitle = 'Daftar Produk'.obs;
  final RxString errorMessage = ''.obs;

  int _currentPage = 1;

  @override
  void onInit() {
    super.onInit();
    isGridView.value = _storage.isGridView;

    // Read route arguments
    final args = Get.arguments;
    if (args is ProductListArgs) {
      if (args.title != null) pageTitle.value = args.title!;
      filter.value = filter.value.copyWith(
        categoryId: args.categoryId,
        query: args.query,
        onlyDiscount: args.onlyDiscount,
        sortBy: args.sort ?? ProductSort.newest,
      );
      if (args.query != null) {
        searchController.text = args.query!;
      }
    } else if (args is Map) {
      if (args['title'] != null) pageTitle.value = args['title'];
      filter.value = filter.value.copyWith(
        categoryId: args['categoryId'],
        query: args['query'],
        onlyDiscount: args['onlyDiscount'],
      );
      if (args['query'] != null) {
        searchController.text = args['query'];
      }
    }

    scrollController.addListener(_onScroll);
    loadInitialData();
  }

  void _onScroll() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200 &&
        !isLoadingMore.value &&
        hasMore.value &&
        viewState.value == ViewState.success) {
      loadMore();
    }
  }

  Future<void> loadInitialData() async {
    viewState.value = ViewState.loading;
    errorMessage.value = '';
    _currentPage = 1;

    try {
      final cats = await _provider.getCategories();
      categories.assignAll(cats);

      final list = await _provider.getProducts(
        filter: filter.value,
        page: _currentPage,
      );

      products.assignAll(list);
      hasMore.value = list.length >= 20;

      if (products.isEmpty) {
        viewState.value = ViewState.empty;
      } else {
        viewState.value = ViewState.success;
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      viewState.value = ViewState.error;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    _currentPage++;

    try {
      final nextList = await _provider.getProducts(
        filter: filter.value,
        page: _currentPage,
      );
      if (nextList.isEmpty) {
        hasMore.value = false;
      } else {
        products.addAll(nextList);
        hasMore.value = nextList.length >= 20;
      }
    } catch (_) {
      // Keep existing list
    } finally {
      isLoadingMore.value = false;
    }
  }

  void onSearchChanged(String val) {
    _debouncer.run(() {
      filter.value = filter.value.copyWith(query: val.trim().isEmpty ? null : val.trim());
      loadInitialData();
    });
  }

  void onClearSearch() {
    searchController.clear();
    filter.value = filter.value.copyWith(query: null);
    loadInitialData();
  }

  void toggleViewMode() {
    isGridView.value = !isGridView.value;
    _storage.setGridView(isGridView.value);
  }

  void applyFilter(ProductFilterModel newFilter) {
    filter.value = newFilter;
    loadInitialData();
  }

  void applySort(ProductSort sort) {
    filter.value = filter.value.copyWith(sortBy: sort);
    loadInitialData();
  }

  void resetFilter() {
    filter.value.reset();
    searchController.clear();
    loadInitialData();
  }

  String? get currentCategoryName {
    if (filter.value.categoryId == null) return null;
    try {
      return categories.firstWhere((c) => c.id == filter.value.categoryId).name;
    } catch (_) {
      return null;
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchController.dispose();
    _debouncer.cancel();
    super.onClose();
  }
}
