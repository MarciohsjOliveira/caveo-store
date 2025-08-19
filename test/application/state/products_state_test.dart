import 'package:caveo_mobile_task/application/state/products_state.dart';
import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProductsState', () {
    test('initial() exposes expected defaults', () {
      final state = ProductsState.initial();

      expect(state.items, isEmpty);
      expect(state.page, 0);
      expect(state.pageSize, 10);
      expect(state.isLoading, isFalse);
      expect(state.isLoadingMore, isFalse);
      expect(state.hasMore, isTrue);
      expect(state.error, isNull);
    });

    test(
        'copyWith overrides provided fields and preserves the rest (note: error resets to null if omitted)',
        () {
      final base = ProductsState.initial().copyWith(
        items: const [
          Product(
            id: 1,
            title: 'T',
            price: 10.0,
            description: 'd',
            category: 'c',
            image: 'u',
          ),
        ],
        page: 1,
        isLoading: false,
        hasMore: true,
        error: 'boom',
      );

      final updated = base.copyWith(
        // override a couple of fields
        page: 2,
        isLoadingMore: true,
        // omit `error` on purpose to validate current behavior
      );

      // Overridden fields
      expect(updated.page, 2);
      expect(updated.isLoadingMore, isTrue);

      // Preserved fields
      expect(updated.items, base.items);
      expect(updated.pageSize, base.pageSize);
      expect(updated.isLoading, base.isLoading);
      expect(updated.hasMore, base.hasMore);

      // Current copyWith implementation sets `error` to null when omitted
      expect(updated.error, isNull);
    });

    test('copyWith can explicitly set/clear error', () {
      final withError = ProductsState.initial().copyWith(error: 'failed');
      expect(withError.error, 'failed');

      final cleared = withError.copyWith();
      expect(cleared.error, isNull);
    });
  });
}
