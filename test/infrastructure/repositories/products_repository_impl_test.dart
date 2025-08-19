import 'package:caveo_mobile_task/infrastructure/api/products_api.dart';
import 'package:caveo_mobile_task/infrastructure/repositories/products_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SpyApi implements ProductsApi {
  _SpyApi();

  final limits = <int>[];

  @override
  Future<List<dynamic>> getProducts({required int limit}) async {
    limits.add(limit);
    // Deterministic payload of `limit` items
    return List.generate(limit, (i) {
      final id = i + 1;
      return <String, dynamic>{
        'id': id,
        'title': 'Item $id',
        'price': id * 10,
        'description': 'Desc $id',
        'category': 'cat',
        'image': 'https://example.com/$id.png',
      };
    });
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _SpyApi api;
  late ProductsRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    api = _SpyApi();
    repo = ProductsRepositoryImpl(api);
  });

  group('ProductsRepositoryImpl.fetchPage', () {
    test('requests growing limit (page * pageSize) and slices page 1 correctly',
        () async {
      const pageSize = 10;
      final page1 = await repo.fetchPage(page: 1, pageSize: pageSize);

      expect(api.limits, contains(1 * pageSize));

      expect(page1.length, pageSize);
      expect(page1.first.id, 1);
      expect(page1.last.id, pageSize);
    });

    test('page 2 returns next slice and uses larger limit', () async {
      const pageSize = 10;

      final page1 = await repo.fetchPage(page: 1, pageSize: pageSize);
      final page2 = await repo.fetchPage(page: 2, pageSize: pageSize);

      expect(api.limits, <int>[10, 20]);

      expect(page1.length, 10);
      expect(page2.length, 10);
      expect(page2.first.id, 11);
      expect(page2.last.id, 20);
    });
  });

  group('ProductsRepositoryImpl cache', () {
    test('loadCachedFirstPage returns null when nothing cached', () async {
      final cached = await repo.loadCachedFirstPage();
      expect(cached, isNull);
    });

    test('cacheFirstPageRaw then loadCachedFirstPage returns mapped entities',
        () async {
      final raw = List.generate(10, (i) {
        final id = i + 1;
        return <String, dynamic>{
          'id': id,
          'title': 'Cached $id',
          'price': id * 5,
          'description': 'Cached Desc $id',
          'category': 'cached-cat',
          'image': 'https://example.com/cached/$id.png',
        };
      });

      await repo.cacheFirstPageRaw(raw);
      final cached = await repo.loadCachedFirstPage();

      expect(cached, isNotNull);
      expect(cached!.length, 10);
      expect(cached.first.id, 1);
      expect(cached.first.title, 'Cached 1');
      expect(cached.last.id, 10);
    });
  });
}
