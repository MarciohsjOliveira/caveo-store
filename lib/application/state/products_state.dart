import 'package:caveo_mobile_task/domain/entities/product.dart';

class ProductsState {
  const ProductsState({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    this.error,
  });

  factory ProductsState.initial() => const ProductsState(
        items: <Product>[],
        page: 0,
        pageSize: 10,
        isLoading: false,
        isLoadingMore: false,
        hasMore: true,
      );

  final List<Product> items;

  final int page;

  final int pageSize;

  final bool isLoading;

  final bool isLoadingMore;

  final bool hasMore;

  final String? error;

  ProductsState copyWith({
    List<Product>? items,
    int? page,
    int? pageSize,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
  }) {
    return ProductsState(
      items: items ?? this.items,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: error,
    );
  }
}
