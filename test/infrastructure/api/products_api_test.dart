import 'package:caveo_mobile_task/infrastructure/api/products_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProductsApi.getProducts', () {
    test('returns a List when server responds with 200 and JSON array',
        () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final limit = (options.queryParameters['limit'] as int?) ?? 0;
            final data = List.generate(limit, (i) {
              final id = i + 1;
              return {
                'id': id,
                'title': 'Item $id',
                'price': id * 10,
                'description': 'Desc $id',
                'category': 'cat',
                'image': 'https://example.com/$id.png',
              };
            });
            handler.resolve(
              Response<List<dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: data,
              ),
            );
          },
        ),
      );

      final api = ProductsApi(dio);
      final result = await api.getProducts(limit: 5);

      expect(result, isA<List<dynamic>>());
      expect(result.length, 5);
      expect(result.first, containsPair('id', 1));
    });

    test('throws when statusCode != 200', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response<List<dynamic>>(
                requestOptions: options,
                statusCode: 500, // triggers line 15 throw
                data: const <dynamic>[],
              ),
            );
          },
        ),
      );

      final api = ProductsApi(dio);

      await expectLater(
        api.getProducts(limit: 3),
        throwsA(isA<Exception>()),
      );
    });

    test('throws when response data is not a List (null payload)', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response<List<dynamic>>(
                requestOptions: options,
                statusCode: 200,
              ),
            );
          },
        ),
      );

      final api = ProductsApi(dio);

      await expectLater(
        api.getProducts(limit: 1),
        throwsA(isA<Exception>()),
      );
    });
  });
}
