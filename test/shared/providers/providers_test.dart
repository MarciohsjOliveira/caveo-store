import 'package:caveo_mobile_task/application/repositories/products_repository.dart';
import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:caveo_mobile_task/infrastructure/api/products_api.dart';
import 'package:caveo_mobile_task/infrastructure/repositories/products_repository_impl.dart';
import 'package:caveo_mobile_task/shared/providers/providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Product _p(int id) => Product(
      id: id,
      title: 'P$id',
      price: id * 10,
      description: 'd',
      category: 'c',
      image: 'u',
    );

class _RepoSpy implements ProductsRepository {
  _RepoSpy({
    this.cached = const <Product>[],
    this.pages = const <int, List<Product>>{},
    this.throwOnFetch = false,
    this.throwOnLoadCache = false,
  });

  final List<Product> cached;
  final Map<int, List<Product>> pages;
  final bool throwOnFetch;
  final bool throwOnLoadCache;

  int fetchCalls = 0;
  int? lastFetchPage;
  int? lastFetchSize;
  int loadCacheCalls = 0;

  @override
  Future<List<Product>> fetchPage({
    required int page,
    required int pageSize,
  }) async {
    fetchCalls += 1;
    lastFetchPage = page;
    lastFetchSize = pageSize;
    if (throwOnFetch) {
      throw Exception('fetch fail');
    }
    final items = pages[page] ??
        List.generate(
          pageSize,
          (i) => _p((page - 1) * pageSize + i + 1),
        );
    return items;
  }

  @override
  Future<List<Product>?> loadCachedFirstPage() async {
    loadCacheCalls += 1;
    if (throwOnLoadCache) {
      throw Exception('cache fail');
    }
    return cached.isEmpty ? null : List<Product>.from(cached);
  }
}

ProductsNotifier _notifierWithRepo(ProductsRepository repo) =>
    ProductsNotifier(repo);

void main() {
  group('Providers wiring (construction only)', () {
    test('dioProvider builds a Dio', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final dio = container.read(dioProvider);
      expect(dio, isA<Dio>());
    });

    test('productsApiProvider builds ProductsApi', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final api = container.read(productsApiProvider);
      expect(api, isA<ProductsApi>());
    });

    test('productsRepositoryProvider builds ProductsRepositoryImpl', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final repo = container.read(productsRepositoryProvider);
      expect(repo, isA<ProductsRepositoryImpl>());
    });
  });

  group('ProductsNotifier.loadInitial', () {
    test('uses cached first page when available (no fetch)', () async {
      final repo = _RepoSpy(
        cached: <Product>[_p(1), _p(2), _p(3)],
      );
      final notifier = _notifierWithRepo(repo);

      await notifier.loadInitial();

      expect(repo.loadCacheCalls, 1);
      expect(repo.fetchCalls, 0);
      expect(notifier.state.page, 1);
      expect(notifier.state.items.length, 3);
      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.hasMore, isTrue);
      expect(notifier.state.error, isNull);
    });

    test('fetches page 1 when no cache; sets hasMore=true if full page',
        () async {
      final repo = _RepoSpy();
      final notifier = _notifierWithRepo(repo);

      await notifier.loadInitial();

      expect(repo.loadCacheCalls, 1);
      expect(repo.fetchCalls, 1);
      expect(repo.lastFetchPage, 1);
      expect(repo.lastFetchSize, notifier.state.pageSize);
      expect(notifier.state.page, 1);
      expect(notifier.state.items.length, notifier.state.pageSize);
      expect(notifier.state.hasMore, isTrue);
      expect(notifier.state.error, isNull);
    });

    test('fetches page 1 with hasMore=false when fewer than pageSize items',
        () async {
      final repo = _RepoSpy(
        pages: <int, List<Product>>{
          1: List<Product>.generate(5, (i) => _p(i + 1)),
        },
      );
      final notifier = _notifierWithRepo(repo);

      await notifier.loadInitial();

      expect(repo.fetchCalls, 1);
      expect(notifier.state.items.length, 5);
      expect(notifier.state.page, 1);
      expect(notifier.state.hasMore, isFalse);
    });

    test('sets error on exception (loadInitial)', () async {
      final repo = _RepoSpy(throwOnFetch: true);
      final notifier = _notifierWithRepo(repo);

      await notifier.loadInitial();

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.error, 'Falha ao carregar produtos');
    });

    test('returns early if already loading', () async {
      final repo = _RepoSpy();
      final notifier = _notifierWithRepo(repo);

      notifier.state = notifier.state.copyWith(isLoading: true);

      await notifier.loadInitial();

      expect(repo.loadCacheCalls, 0);
      expect(repo.fetchCalls, 0);
    });
  });

  group('ProductsNotifier.loadNext', () {
    test('appends next page and increments page when hasMore=true', () async {
      final repo = _RepoSpy();
      final notifier = _notifierWithRepo(repo);

      final firstPage =
          List<Product>.generate(notifier.state.pageSize, (i) => _p(i + 1));
      notifier.state = notifier.state.copyWith(
        items: firstPage,
        page: 1,
        isLoading: false,
        isLoadingMore: false,
        hasMore: true,
      );

      await notifier.loadNext();

      expect(repo.lastFetchPage, 2);
      expect(repo.lastFetchSize, notifier.state.pageSize);

      expect(notifier.state.items.length, notifier.state.pageSize * 2);
      expect(notifier.state.page, 2);
      expect(notifier.state.isLoadingMore, isFalse);
      expect(notifier.state.error, isNull);
    });

    test('does nothing when isLoadingMore=true', () async {
      final repo = _RepoSpy();
      final notifier = _notifierWithRepo(repo);

      notifier.state = notifier.state.copyWith(
        isLoadingMore: true,
        page: 1,
        hasMore: true,
        items: <Product>[_p(1)],
      );

      await notifier.loadNext();

      expect(repo.fetchCalls, 0);

      expect(notifier.state.isLoadingMore, isTrue);
    });

    test('does nothing when hasMore=false', () async {
      final repo = _RepoSpy();
      final notifier = _notifierWithRepo(repo);

      notifier.state = notifier.state.copyWith(
        isLoadingMore: false,
        page: 1,
        hasMore: false,
        items: <Product>[_p(1)],
      );

      await notifier.loadNext();

      expect(repo.fetchCalls, 0);
      expect(notifier.state.page, 1);
      expect(notifier.state.items.length, 1);
    });

    test('sets error on exception (loadNext) and clears isLoadingMore',
        () async {
      final repo = _RepoSpy(throwOnFetch: true);
      final notifier = _notifierWithRepo(repo);

      notifier.state = notifier.state.copyWith(
        page: 1,
        hasMore: true,
        isLoadingMore: false,
        items: <Product>[_p(1)],
      );

      await notifier.loadNext();

      expect(notifier.state.isLoadingMore, isFalse);
      expect(notifier.state.error, 'Falha ao carregar mais produtos');
    });
  });

  group('ProductsNotifier.refresh', () {
    test('resets state and calls loadInitial', () async {
      final repo = _RepoSpy(
        pages: <int, List<Product>>{
          1: List<Product>.generate(10, (i) => _p(i + 1)),
        },
      );
      final notifier = _notifierWithRepo(repo);

      notifier.state = notifier.state.copyWith(
        page: 3,
        items: <Product>[_p(99)],
        isLoading: false,
        isLoadingMore: false,
        hasMore: false,
        error: 'x',
      );

      await notifier.refresh();

      expect(notifier.state.page, 1);
      expect(notifier.state.items.length, notifier.state.pageSize);
      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.error, isNull);
    });
  });
}
