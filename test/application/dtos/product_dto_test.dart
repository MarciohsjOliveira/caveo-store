import 'package:caveo_mobile_task/application/dtos/product_dto.dart';
import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProductDto.fromJson', () {
    test('parses a full, well-typed payload', () {
      final dto = ProductDto.fromJson({
        'id': 1,
        'title': 'Bag',
        'price': 99.9,
        'description': 'Nice',
        'category': 'fashion',
        'image': 'https://example.com/img.png',
      });

      expect(dto.id, 1);
      expect(dto.title, 'Bag');
      expect(dto.price, 99.9);
      expect(dto.description, 'Nice');
      expect(dto.category, 'fashion');
      expect(dto.image, 'https://example.com/img.png');
    });

    test('coerces numeric id (double) to int via toInt', () {
      final dto = ProductDto.fromJson({
        'id': 1.0, // double coming from API
        'title': 'Item',
        'price': 10.0,
        'description': 'd',
        'category': 'c',
        'image': 'u',
      });

      expect(dto.id, 1); // toInt applied
    });

    test('assigns sensible defaults when fields are missing/null', () {
      final dto = ProductDto.fromJson(<String, dynamic>{});

      expect(dto.id, 0);
      expect(dto.title, isEmpty);
      expect(dto.price, 0);
      expect(dto.description, isEmpty);
      expect(dto.category, isEmpty);
      expect(dto.image, isEmpty);
    });
  });

  group('ProductDto.toEntity', () {
    test('maps all fields correctly to Product', () {
      const dto = ProductDto(
        id: 42,
        title: 'Watch',
        price: 199.0,
        description: 'Classic',
        category: 'accessories',
        image: 'https://example.com/watch.png',
      );

      final entity = dto.toEntity();

      expect(entity, isA<Product>());
      expect(entity.id, 42);
      expect(entity.title, 'Watch');
      expect(entity.price, 199.0);
      expect(entity.description, 'Classic');
      expect(entity.category, 'accessories');
      expect(entity.image, 'https://example.com/watch.png');
    });
  });
}
