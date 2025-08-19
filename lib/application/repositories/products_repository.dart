import 'package:caveo_mobile_task/domain/entities/product.dart';

abstract class ProductsRepository {
  Future<List<Product>> fetchPage({required int page, required int pageSize});

  Future<List<Product>?> loadCachedFirstPage();
}
