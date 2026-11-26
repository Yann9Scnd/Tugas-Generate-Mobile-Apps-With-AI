import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_app/app/theme/app_colors.dart';
import 'package:flutter_app/app/theme/app_spacing.dart';
import 'package:flutter_app/app/theme/app_text_styles.dart';
import 'package:flutter_app/app/data/models/address_model.dart';
import 'package:flutter_app/app/shared/widgets/app_button.dart';
import 'package:flutter_app/app/shared/widgets/app_text_field.dart';
import 'package:flutter_app/app/core/utils/validators.dart';
import '../controllers/profile_controller.dart';

class AddEditAddressView extends StatefulWidget {
  const AddEditAddressView({super.key});

  @override
  State<AddEditAddressView> createState() => _AddEditAddressViewState();
}

class _AddEditAddressViewState extends State<AddEditAddressView> {
  final ProfileController controller = Get.find<ProfileController>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late TextEditingController labelController;
  late TextEditingController recipientController;
  late TextEditingController phoneController;
  late TextEditingController provinceController;
  late TextEditingController cityController;
  late TextEditingController districtController;
  late TextEditingController postalController;
  late TextEditingController streetController;

  bool isDefault = false;
  AddressModel? existingAddress;

  @override
  void initState() {
    super.initState();
    existingAddress = Get.arguments is AddressModel ? Get.arguments as AddressModel : null;

    labelController = TextEditingController(text: existingAddress?.label ?? '');
    recipientController = TextEditingController(text: existingAddress?.recipientName ?? '');
    phoneController = TextEditingController(text: existingAddress?.phone ?? '');
    provinceController = TextEditingController(text: existingAddress?.province ?? 'Jawa Timur');
    cityController = TextEditingController(text: existingAddress?.city ?? 'Kota Malang');
    districtController = TextEditingController(text: existingAddress?.district ?? 'Lowokwaru');
    postalController = TextEditingController(text: existingAddress?.postalCode ?? '65141');
    streetController = TextEditingController(text: existingAddress?.street ?? '');
    isDefault = existingAddress?.isDefault ?? false;
  }

  @override
  void dispose() {
    labelController.dispose();
    recipientController.dispose();
    phoneController.dispose();
    provinceController.dispose();
    cityController.dispose();
    districtController.dispose();
    postalController.dispose();
    streetController.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;

    final addr = AddressModel(
      id: existingAddress?.id ?? '',
      userId: 'u_01',
      label: labelController.text.trim(),
      recipientName: recipientController.text.trim(),
      phone: phoneController.text.trim(),
      province: provinceController.text.trim(),
      city: cityController.text.trim(),
      district: districtController.text.trim(),
      postalCode: postalController.text.trim(),
      street: streetController.text.trim(),
      isDefault: isDefault,
    );

    controller.saveAddress(addr, isEdit: existingAddress != null);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = existingAddress != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Alamat' : 'Tambah Alamat'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              AppTextField(
                label: 'Label Alamat (Rumah/Kantor/Kost)',
                hintText: 'Contoh: Rumah',
                controller: labelController,
                validator: (v) => Validators.required(v, 'Label alamat wajib diisi'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Nama Penerima',
                hintText: 'Nama lengkap penerima',
                controller: recipientController,
                validator: (v) => Validators.required(v, 'Nama penerima wajib diisi'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Nomor Telepon',
                hintText: '0812xxxx',
                controller: phoneController,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Provinsi',
                      controller: provinceController,
                      validator: (v) => Validators.required(v, 'Provinsi wajib'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppTextField(
                      label: 'Kota/Kabupaten',
                      controller: cityController,
                      validator: (v) => Validators.required(v, 'Kota wajib'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Kecamatan',
                      controller: districtController,
                      validator: (v) => Validators.required(v, 'Kecamatan wajib'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppTextField(
                      label: 'Kode Pos',
                      controller: postalController,
                      keyboardType: TextInputType.number,
                      validator: (v) => Validators.required(v, 'Kode pos wajib'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Alamat Lengkap / Jalan / No. Rumah',
                hintText: 'Nama jalan, blok, RT/RW, dan patokan',
                controller: streetController,
                maxLines: 2,
                validator: (v) => Validators.required(v, 'Alamat lengkap wajib diisi'),
              ),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                title: const Text('Jadikan Alamat Utama', style: AppTextStyles.bodyMedium),
                value: isDefault,
                onChanged: (val) => setState(() => isDefault = val),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                text: 'Simpan Alamat',
                onPressed: save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
