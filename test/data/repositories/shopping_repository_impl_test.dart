import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopping_mini_app/src/data/datasources/shopping_api_service.dart';
import 'package:shopping_mini_app/src/data/repositories/shopping_repository_impl.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';

class MockShoppingApiService extends Mock implements ShoppingApiService {}

void main() {
  late MockShoppingApiService mockService;
  late ShoppingRepositoryImpl repository;

  setUp(() {
    mockService = MockShoppingApiService();
    repository = ShoppingRepositoryImpl(apiService: mockService);
  });

  test('getProducts maps JSON to Product models', () async {
    when(() => mockService.fetchProducts()).thenAnswer(
      (_) async => [
        {
          'id': 1,
          'name': 'Test Product',
          'price': 100,
          'image': 'test.png',
          'description': 'Desc'
        }
      ],
    );

    final products = await repository.getProducts();
    expect(products.first, isA<Product>());
    expect(products.first.name, 'Test Product');
  });
}
