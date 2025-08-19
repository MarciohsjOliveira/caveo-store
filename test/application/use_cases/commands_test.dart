import 'package:caveo_mobile_task/application/repositories/products_repository.dart';
import 'package:caveo_mobile_task/application/use_cases/commands.dart';
import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:caveo_mobile_task/shared/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _SpyProductsNotifier extends ProductsNotifier {
  _SpyProductsNotifier() : super(_NoopRepo());

  bool loadInitialCalled = false;
  bool loadNextCalled = false;
  bool refreshCalled = false;

  @override
  Future<void> loadInitial() async {
    loadInitialCalled = true;
  }

  @override
  Future<void> loadNext() async {
    loadNextCalled = true;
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

class _CommandHarness extends ConsumerStatefulWidget {
  const _CommandHarness({required this.run});
  final Future<void> Function(WidgetRef ref) run;

  @override
  ConsumerState<_CommandHarness> createState() => _CommandHarnessState();
}

class _CommandHarnessState extends ConsumerState<_CommandHarness> {
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await widget.run(ref);
      });
    }
    return const SizedBox.shrink();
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

void main() {
  group('Commands', () {
    testWidgets('LoadInitialProductsCommand calls notifier.loadInitial',
        (tester) async {
      final spy = _SpyProductsNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsNotifierProvider.overrideWith((ref) => spy),
          ],
          child: _CommandHarness(
            run: (ref) => LoadInitialProductsCommand(ref).call(),
          ),
        ),
      );

      await _boundedPump(tester);
      expect(spy.loadInitialCalled, isTrue);
      expect(spy.loadNextCalled, isFalse);
      expect(spy.refreshCalled, isFalse);
    });

    testWidgets('LoadNextPageCommand calls notifier.loadNext', (tester) async {
      final spy = _SpyProductsNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsNotifierProvider.overrideWith((ref) => spy),
          ],
          child: _CommandHarness(
            run: (ref) => LoadNextPageCommand(ref).call(),
          ),
        ),
      );

      await _boundedPump(tester);
      expect(spy.loadInitialCalled, isFalse);
      expect(spy.loadNextCalled, isTrue);
      expect(spy.refreshCalled, isFalse);
    });

    testWidgets('RefreshProductsCommand calls notifier.refresh',
        (tester) async {
      final spy = _SpyProductsNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productsNotifierProvider.overrideWith((ref) => spy),
          ],
          child: _CommandHarness(
            run: (ref) => RefreshProductsCommand(ref).call(),
          ),
        ),
      );

      await _boundedPump(tester);
      expect(spy.loadInitialCalled, isFalse);
      expect(spy.loadNextCalled, isFalse);
      expect(spy.refreshCalled, isTrue);
    });
  });
}
