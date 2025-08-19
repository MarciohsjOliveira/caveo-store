import 'package:caveo_mobile_task/application/repositories/products_repository.dart';
import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:caveo_mobile_task/presentation/pages/products_page.dart';
import 'package:caveo_mobile_task/presentation/widgets/product_card.dart';
import 'package:caveo_mobile_task/shared/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _SpyProductsNotifier extends ProductsNotifier {
  _SpyProductsNotifier() : super(_NoopRepo()) {
    state = state.copyWith(
      items: List.generate(
        15,
        (i) => Product(
          id: i + 1,
          title: 'P$i',
          price: (i + 1) * 10,
          description: 'd',
          category: 'c',
          image: 'https://example.com/$i.png',
        ),
      ),
      page: 1,
      isLoading: false,
      isLoadingMore: false,
      hasMore: true,
    );
  }

  bool loadNextCalled = false;
  bool refreshCalled = false;

  @override
  Future<void> loadNext() async {
    loadNextCalled = true;
    state = state.copyWith(isLoadingMore: true);
  }

  @override
  Future<void> refresh() async {
    refreshCalled = true;
  }
}

class _NoopRepo implements ProductsRepository {
  @override
  Future<List<Product>> fetchPage({
    required int page,
    required int pageSize,
  }) async {
    return const <Product>[];
  }

  @override
  Future<List<Product>?> loadCachedFirstPage() async => null;
}

Future<void> _boundedPump(
  WidgetTester tester, {
  int ticks = 10,
  Duration step = const Duration(milliseconds: 50),
}) async {
  for (var i = 0; i < ticks; i++) {
    await tester.pump(step);
  }
}

void main() {
  group('ProductsPage', () {
    testWidgets('renders items from state (lazy ListView)', (tester) async {
      final spy = _SpyProductsNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsNotifierProvider.overrideWith((ref) => spy),
          ],
          child: const MaterialApp(
            home: ProductsPage(),
          ),
        ),
      );

      await _boundedPump(tester);

      expect(find.text('Produtos'), findsOneWidget);

      expect(find.byType(ProductCard), findsWidgets);
      expect(find.text('P0'), findsOneWidget);

      final listFinder = find.byType(ListView);
      for (var i = 0; i < 20 && find.text('P14').evaluate().isEmpty; i++) {
        await tester.drag(listFinder, const Offset(0, -400));
        await _boundedPump(tester, ticks: 2);
      }
      expect(find.text('P14'), findsOneWidget);
    });

    testWidgets('scroll near bottom triggers loadNext and shows footer loader',
        (tester) async {
      final spy = _SpyProductsNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsNotifierProvider.overrideWith((ref) => spy),
          ],
          child: const MaterialApp(
            home: ProductsPage(),
          ),
        ),
      );

      await _boundedPump(tester);

      final listFinder = find.byType(ListView);
      expect(listFinder, findsOneWidget);

      await tester.drag(listFinder, const Offset(0, -2000));
      await _boundedPump(tester);

      expect(spy.loadNextCalled, isTrue);

      final footerPaddingFinder = find.byWidgetPredicate(
        (w) => w is Padding && w.padding == const EdgeInsets.all(24),
      );
      expect(
        find.descendant(
          of: footerPaddingFinder,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsWidgets,
      );
    });

    testWidgets('pull-to-refresh triggers notifier.refresh', (tester) async {
      final spy = _SpyProductsNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsNotifierProvider.overrideWith((ref) => spy),
          ],
          child: const MaterialApp(
            home: ProductsPage(),
          ),
        ),
      );

      await _boundedPump(tester);

      final listFinder = find.byType(ListView);
      expect(listFinder, findsOneWidget);

      await tester.drag(listFinder, const Offset(0, 300));
      await _boundedPump(tester);

      expect(spy.refreshCalled, isTrue);
    });
  });
}
