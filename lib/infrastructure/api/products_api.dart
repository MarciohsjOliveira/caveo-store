import 'package:dio/dio.dart';

class ProductsApi {
  ProductsApi(this._dio);

  final Dio _dio;
  static const _baseUrl = 'https://fakestoreapi.com';

  Future<List<dynamic>> getProducts({required int limit}) async {
    final resp = await _dio.get<List<dynamic>>(
      '$_baseUrl/products',
      queryParameters: {'limit': limit},
    );
    if (resp.statusCode != 200) {
      throw Exception('HTTP ${resp.statusCode}: failed to fetch products');
    }
    final data = resp.data;
    if (data is List) return data;
    throw Exception('Unexpected response');
  }
}
