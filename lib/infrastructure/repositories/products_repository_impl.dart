import 'dart:convert';

import 'package:caveo_mobile_task/application/dtos/product_dto.dart';
import 'package:caveo_mobile_task/application/repositories/products_repository.dart';
import 'package:caveo_mobile_task/domain/entities/product.dart';
import 'package:caveo_mobile_task/infrastructure/api/products_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl(this._api);

  final ProductsApi _api;

  static const _cacheKeyFirstPage = 'cache_products_first_page';

  @override
  Future<List<Product>> fetchPage({
    required int page,
    required int pageSize,
  }) async {
    final limit = page * pageSize;
    final raw = await _api.getProducts(limit: limit);
    final all = raw
        .cast<Map<String, dynamic>>()
        .map(ProductDto.fromJson)
        .map((e) => e.toEntity())
        .toList();
    final start = (page - 1) * pageSize;
    if (start >= all.length) return <Product>[];
    final end =
        (start + pageSize) > all.length ? all.length : (start + pageSize);
    return all.sublist(start, end);
  }

  @override
  Future<List<Product>?> loadCachedFirstPage() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKeyFirstPage);
    if (cached == null) return null;
    final decoded = jsonDecode(cached) as List;
    return decoded
        .cast<Map<String, dynamic>>()
        .map(ProductDto.fromJson)
        .map((e) => e.toEntity())
        .toList();
  }

  Future<void> cacheFirstPageRaw(List<dynamic> raw) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKeyFirstPage, jsonEncode(raw));
  }
}
