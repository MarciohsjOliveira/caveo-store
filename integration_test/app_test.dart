import 'package:caveo_mobile_task/app/app_widget.dart';
import 'package:caveo_mobile_task/application/repositories/products_repository.dart';
import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:caveo_mobile_task/shared/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

class _RepoIT implements ProductsRepository {
  @override
  Future<List<Product>> fetchPage({
    required int page,
    required int pageSize,
  }) async {
    return List.generate(
      pageSize,
      (i) => Product(
        id: (page - 1) * pageSize + i + 1,
        title: 'IT ${(page - 1) * pageSize + i + 1}',
        price: 10.0,
        description: 'd',
        category: 'c',
        image: 'https://picsum.photos/seed/it${(page - 1) * pageSize + i}/200',
      ),
    );
  }

  @override
  Future<List<Product>?> loadCachedFirstPage() async => null;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Full flow: splash -> products -> infinite scroll',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          productsRepositoryProvider.overrideWithValue(_RepoIT()),
        ],
        child: const AppWidget(),
      ),
    );

    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Produtos'), findsOneWidget);

    final listFinder = find.byType(ListView);
    await tester.drag(listFinder, const Offset(0, -800));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.byType(Card), findsWidgets);
  });
}
