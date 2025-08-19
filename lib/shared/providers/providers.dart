import 'package:caveo_mobile_task/application/repositories/products_repository.dart';
import 'package:caveo_mobile_task/application/state/products_state.dart';
import 'package:caveo_mobile_task/infrastructure/api/products_api.dart';
import 'package:caveo_mobile_task/infrastructure/repositories/products_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  return dio;
});

final productsApiProvider =
    Provider<ProductsApi>((ref) => ProductsApi(ref.read(dioProvider)));

final productsRepositoryProvider = Provider<ProductsRepository>(
  (ref) => ProductsRepositoryImpl(ref.read(productsApiProvider)),
);

class ProductsNotifier extends StateNotifier<ProductsState> {
  ProductsNotifier(this._repo) : super(ProductsState.initial());

  final ProductsRepository _repo;

  Future<void> loadInitial() async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
    );
    try {
      final cached = await _repo.loadCachedFirstPage();
      if (cached != null && cached.isNotEmpty) {
        state = state.copyWith(
          items: cached,
          page: 1,
          isLoading: false,
          hasMore: true,
        );
        return;
      }
      final items = await _repo.fetchPage(page: 1, pageSize: state.pageSize);
      state = state.copyWith(
        items: items,
        page: 1,
        isLoading: false,
        hasMore: items.length == state.pageSize,
      );
    } catch (e) {
      state =
          state.copyWith(isLoading: false, error: 'Falha ao carregar produtos');
    }
  }

  Future<void> loadNext() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(
      isLoadingMore: true,
    );
    final nextPage = state.page + 1;
    try {
      final items =
          await _repo.fetchPage(page: nextPage, pageSize: state.pageSize);
      final all = List.of(state.items)..addAll(items);
      state = state.copyWith(
        items: all,
        page: nextPage,
        isLoadingMore: false,
        hasMore: items.length == state.pageSize,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        error: 'Falha ao carregar mais produtos',
      );
    }
  }

  Future<void> refresh() async {
    state = ProductsState.initial();
    await loadInitial();
  }
}

final productsNotifierProvider =
    StateNotifierProvider<ProductsNotifier, ProductsState>(
  (ref) => ProductsNotifier(ref.read(productsRepositoryProvider)),
);
