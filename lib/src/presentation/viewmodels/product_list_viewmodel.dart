import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shopping_mini_app/src/core/host_provider.dart';
import 'package:shopping_mini_app/src/data/repositories/shopping_repository_impl.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';

part 'product_list_viewmodel.g.dart';

@riverpod
Future<List<Product>> productListViewModel(ProductListViewModelRef ref) {
  return ref.watch(shoppingRepositoryProvider).getProducts();
}

@riverpod
Future<Product> productDetailViewModel(ProductDetailViewModelRef ref, int id) {
  return ref.watch(shoppingRepositoryProvider).getProduct(id);
}
