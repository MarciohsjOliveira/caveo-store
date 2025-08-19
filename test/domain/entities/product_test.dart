import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Product', () {
    test('constructor assigns all fields correctly', () {
      const product = Product(
        id: 1,
        title: 'Bag',
        price: 99.9,
        description: 'Nice',
        category: 'fashion',
        image: 'https://example.com/img.png',
      );

      expect(product.id, 1);
      expect(product.title, 'Bag');
      expect(product.price, 99.9);
      expect(product.description, 'Nice');
      expect(product.category, 'fashion');
      expect(product.image, 'https://example.com/img.png');
    });

    test('supports both int and double for `price` (num)', () {
      const pInt = Product(
        id: 1,
        title: 'Int',
        price: 100,
        description: 'd',
        category: 'c',
        image: 'u',
      );
      const pDouble = Product(
        id: 1,
        title: 'Double',
        price: 100.0,
        description: 'd',
        category: 'c',
        image: 'u',
      );

      expect(pInt.price, 100);
      expect(pDouble.price, 100.0);
    });

    test('const instances with same values are canonicalized', () {
      const a = Product(
        id: 1,
        title: 'X',
        price: 1.0,
        description: 'Y',
        category: 'Z',
        image: 'U',
      );
      const b = Product(
        id: 1,
        title: 'X',
        price: 1.0,
        description: 'Y',
        category: 'Z',
        image: 'U',
      );

      expect(identical(a, b), isTrue);
    });
  });
}
