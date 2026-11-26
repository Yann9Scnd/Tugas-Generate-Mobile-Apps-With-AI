import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/app/core/utils/currency_formatter.dart';
import 'package:flutter_app/app/core/utils/validators.dart';
import 'package:flutter_app/app/data/models/product_model.dart';
import 'package:flutter_app/app/data/models/coupon_model.dart';
import 'package:flutter_app/app/data/models/cart_item_model.dart';

void main() {
  group('CurrencyFormatter Tests', () {
    test('formats positive integer to IDR currency correctly', () {
      final formatted = CurrencyFormatter.format(5200000);
      expect(formatted, contains('5.200.000'));
      expect(formatted, contains('Rp'));
    });

    test('formats zero correctly', () {
      final formatted = CurrencyFormatter.format(0);
      expect(formatted, contains('0'));
    });
  });

  group('Validators Tests', () {
    test('validates required fields', () {
      expect(Validators.required(''), isNotNull);
      expect(Validators.required('   '), isNotNull);
      expect(Validators.required('Orenji'), isNull);
    });

    test('validates email format', () {
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('test@'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);
    });

    test('validates password requirements', () {
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('onlyletters'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
      expect(Validators.password('validPass123'), isNull);
    });

    test('validates password confirmation', () {
      expect(Validators.confirmPassword('passA', 'passB'), isNotNull);
      expect(Validators.confirmPassword('pass123', 'pass123'), isNull);
    });
  });

  group('ProductModel Business Logic Tests', () {
    test('computes effective price and discount percent correctly', () {
      final product = ProductModel(
        id: 'p_01',
        categoryId: 'c_01',
        name: 'Sony XM5',
        description: 'Test description',
        price: 6500000,
        discountPrice: 5200000,
        discountPercent: 20,
        stock: 10,
        ratingAvg: 4.8,
        reviewCount: 100,
        thumbnailUrl: 'https://example.com/img.jpg',
      );

      expect(product.hasDiscount, isTrue);
      expect(product.effectivePrice, 5200000);
      expect(product.computedDiscountPercent, 20);
      expect(product.stockStatus, StockStatus.inStock);
    });

    test('handles limited stock (<= 5) and out of stock (<= 0)', () {
      final limitedProduct = ProductModel(
        id: 'p_limited',
        categoryId: 'c_01',
        name: 'Limited Item',
        description: 'Limited',
        price: 100000,
        stock: 3,
        ratingAvg: 4.5,
        reviewCount: 10,
        thumbnailUrl: 'https://example.com/img.jpg',
      );
      expect(limitedProduct.stockStatus, StockStatus.limitedStock);

      final outOfStockProduct = ProductModel(
        id: 'p_empty',
        categoryId: 'c_01',
        name: 'Empty Item',
        description: 'Empty',
        price: 100000,
        stock: 0,
        ratingAvg: 4.0,
        reviewCount: 5,
        thumbnailUrl: 'https://example.com/img.jpg',
      );
      expect(outOfStockProduct.stockStatus, StockStatus.outOfStock);
    });
  });

  group('CouponModel Calculation Tests', () {
    test('calculates percent discount capped by maxDiscount', () {
      final coupon = CouponModel(
        id: 'cp_01',
        code: 'HEMAT10',
        type: CouponType.percent,
        value: 10,
        maxDiscount: 50000,
        minPurchase: 100000,
      );

      // Subtotal below min purchase -> 0
      expect(coupon.calculateDiscount(50000), 0);

      // 10% of 200,000 = 20,000
      expect(coupon.calculateDiscount(200000), 20000);

      // 10% of 1,000,000 = 100,000 capped at 50,000
      expect(coupon.calculateDiscount(1000000), 50000);
    });

    test('calculates fixed discount', () {
      final coupon = CouponModel(
        id: 'cp_02',
        code: 'DISKON50K',
        type: CouponType.fixed,
        value: 50000,
        minPurchase: 200000,
      );

      expect(coupon.calculateDiscount(100000), 0);
      expect(coupon.calculateDiscount(300000), 50000);
    });
  });

  group('CartItemModel Total Calculation Tests', () {
    test('computes itemTotal accurately', () {
      final product = ProductModel(
        id: 'p_01',
        categoryId: 'c_01',
        name: 'Test Item',
        description: 'Desc',
        price: 100000,
        discountPrice: 80000,
        stock: 10,
        ratingAvg: 5.0,
        reviewCount: 1,
        thumbnailUrl: 'https://example.com/img.jpg',
      );

      final cartItem = CartItemModel(
        id: 'ci_01',
        productId: product.id,
        quantity: 3,
        product: product,
      );

      expect(cartItem.unitPrice, 80000);
      expect(cartItem.itemTotal, 240000);
    });
  });
}

