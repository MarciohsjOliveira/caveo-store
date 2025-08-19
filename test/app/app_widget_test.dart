import 'package:caveo_mobile_task/app/app_widget.dart';
import 'package:caveo_mobile_task/application/repositories/products_repository.dart';
import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:caveo_mobile_task/presentation/pages/products_page.dart';
import 'package:caveo_mobile_task/presentation/pages/splash_page.dart';
import 'package:caveo_mobile_task/shared/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepoEmpty implements ProductsRepository {
  @override
  Future<List<Product>> fetchPage({
    required int page,
    required int pageSize,
  }) async {
    // Return empty so Splash does NOT navigate.
    return <Product>[];
  }

  @override
  Future<List<Product>?> loadCachedFirstPage() async => null;
}

class _RepoNonEmpty implements ProductsRepository {
  @override
  Future<List<Product>> fetchPage({
    required int page,
    required int pageSize,
  }) async {
    // Return a non-empty first page so Splash WILL navigate to /products.
    return List.generate(
      pageSize,
      (i) => Product(
        id: i + 1,
        title: 'Item $i',
        price: 10.0,
        description: 'd',
        category: 'c',
        image: 'https://example.com/$i.png',
      ),
    );
  }

  @override
  Future<List<Product>?> loadCachedFirstPage() async => null;
}

void main() {
  group('AppWidget', () {
    testWidgets('builds MaterialApp.router and shows Splash first',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsRepositoryProvider.overrideWithValue(_RepoEmpty()),
          ],
          child: const AppWidget(),
        ),
      );

      expect(find.byType(MaterialApp), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SplashPage), findsOneWidget);

      expect(find.text('Produtos'), findsNothing);
    });

    testWidgets('navigates to /products when initial batch is ready',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsRepositoryProvider.overrideWithValue(_RepoNonEmpty()),
          ],
          child: const AppWidget(),
        ),
      );

      await tester.pump();

      var navigated = false;
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (find.byType(ProductsPage).evaluate().isNotEmpty) {
          navigated = true;
          break;
        }
      }

      expect(
        navigated,
        isTrue,
        reason: 'Should navigate from Splash to Products within bounded pumps',
      );

      expect(find.text('Produtos'), findsOneWidget);
    });
  });
}
