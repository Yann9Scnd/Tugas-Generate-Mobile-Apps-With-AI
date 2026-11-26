import 'app_exception.dart';

class ErrorMapper {
  static String map(dynamic error) {
    if (error is AppException) {
      switch (error.type) {
        case AppExceptionType.network:
          return 'Tidak ada koneksi internet. Silakan periksa jaringan Anda.';
        case AppExceptionType.unauthenticated:
          return 'Sesi Anda telah berakhir. Silakan masuk kembali.';
        case AppExceptionType.forbidden:
          return 'Anda tidak memiliki akses ke fitur ini.';
        case AppExceptionType.notFound:
          return 'Data yang dicari tidak ditemukan.';
        case AppExceptionType.outOfStock:
          return 'Maaf, stok produk telah habis atau tidak mencukupi.';
        case AppExceptionType.priceChanged:
          return 'Terdapat perubahan harga pada katalog.';
        case AppExceptionType.validationError:
          return error.message.isNotEmpty ? error.message : 'Mohon periksa kembali formulir yang Anda isi.';
        case AppExceptionType.rateLimited:
          return 'Terlalu banyak permintaan. Mohon tunggu beberapa saat.';
        case AppExceptionType.internalError:
          return 'Terjadi kesalahan pada server. Silakan coba beberapa saat lagi.';
        case AppExceptionType.unknown:
          return error.message.isNotEmpty ? error.message : 'Terjadi kesalahan tak terduga.';
      }
    }
    return error?.toString() ?? 'Terjadi kesalahan tak terduga.';
  }
}
