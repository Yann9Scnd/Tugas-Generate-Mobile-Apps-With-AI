import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/core/services/auth_service.dart';
import 'package:flutter_app/app/data/models/address_model.dart';
import 'package:flutter_app/app/data/providers/mock_data_provider.dart';

class ProfileController extends GetxController {
  final AuthService authService = Get.find<AuthService>();
  final MockDataProvider _provider = MockDataProvider();

  final RxList<AddressModel> addresses = <AddressModel>[].obs;
  final RxBool isLoadingAddresses = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (authService.isLoggedIn.value) {
      loadAddresses();
    }
  }

  Future<void> loadAddresses() async {
    isLoadingAddresses.value = true;
    try {
      final list = await _provider.getAddresses();
      addresses.assignAll(list);
    } finally {
      isLoadingAddresses.value = false;
    }
  }

  Future<void> saveAddress(AddressModel address, {bool isEdit = false}) async {
    if (isEdit) {
      await _provider.updateAddress(address);
    } else {
      await _provider.addAddress(address);
    }
    loadAddresses();
    Get.back();
    Get.snackbar('Sukses', 'Alamat berhasil disimpan');
  }

  Future<void> deleteAddress(String id) async {
    await _provider.deleteAddress(id);
    loadAddresses();
    Get.snackbar('Sukses', 'Alamat telah dihapus');
  }

  void logout() {
    Get.defaultDialog(
      title: 'Konfirmasi Keluar',
      middleText: 'Apakah Anda yakin ingin keluar dari akun ini?',
      textConfirm: 'Keluar',
      textCancel: 'Batal',
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xFFDC2626),
      onConfirm: () {
        Get.back();
        authService.logout();
      },
    );
  }
}
