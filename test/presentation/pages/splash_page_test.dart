import 'package:caveo_mobile_task/application/repositories/products_repository.dart';
import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:caveo_mobile_task/presentation/pages/splash_page.dart';
import 'package:caveo_mobile_task/shared/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _TargetProductsPage extends StatelessWidget {
  const _TargetProductsPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('TARGET_PRODUCTS')),
    );
  }
}

class _NoopRepo implements ProductsRepository {
  const _NoopRepo();

  @override
  Future<List<Product>> fetchPage({
    required int page,
    required int pageSize,
  }) async =>
      const <Product>[];

  @override
  Future<List<Product>?> loadCachedFirstPage() async => null;
}

class _SpyProductsNotifier extends ProductsNotifier {
  _SpyProductsNotifier() : super(const _NoopRepo());

  bool loadInitialCalled = false;

  @override
  Future<void> loadInitial() async {
    loadInitialCalled = true;
  }

  void simulateLoaded() {
    state = state.copyWith(
      items: const [
        Product(
          id: 1,
          title: 'P1',
          price: 10,
          description: 'd',
          category: 'c',
          image: 'u',
        ),
      ],
      page: 1,
      isLoading: false,
      isLoadingMore: false,
      hasMore: true,
    );
  }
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

GoRouter _buildRouter(Widget splash) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => splash,
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => const _TargetProductsPage(),
      ),
    ],
  );
}

void main() {
  group('SplashPage', () {
    testWidgets('calls initial load on first frame', (tester) async {
      final spy = _SpyProductsNotifier();

      final router = _buildRouter(const SplashPage());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsNotifierProvider.overrideWith((ref) => spy),
          ],
          child: MaterialApp.router(
            routerConfig: router,
          ),
        ),
      );

      await _boundedPump(tester);

      expect(spy.loadInitialCalled, isTrue);
      expect(find.byType(SplashPage), findsOneWidget);
      expect(find.text('TARGET_PRODUCTS'), findsNothing);
    });

    testWidgets(
        'navigates to /products when state has items and is not loading',
        (tester) async {
      final spy = _SpyProductsNotifier();

      final router = _buildRouter(const SplashPage());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsNotifierProvider.overrideWith((ref) => spy),
          ],
          child: MaterialApp.router(
            routerConfig: router,
          ),
        ),
      );

      await _boundedPump(tester);

      spy.simulateLoaded();

      await _boundedPump(tester);

      expect(find.text('TARGET_PRODUCTS'), findsOneWidget);
      expect(find.byType(SplashPage), findsNothing);
    });
  });
}
