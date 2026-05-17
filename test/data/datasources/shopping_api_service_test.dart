import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopping_mini_app/src/data/datasources/shopping_api_service.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late ShoppingApiService apiService;

  setUp(() {
    mockDio = MockDio();
    apiService = ShoppingApiService(mockDio);
  });

  test('fetchProducts returns raw list', () async {
    when(() => mockDio.get<List<dynamic>>('/product')).thenAnswer(
      (_) async => Response(
        data: [
          {'id': 1, 'name': 'Test'}
        ],
        requestOptions: RequestOptions(path: '/product'),
      ),
    );

    final result = await apiService.fetchProducts();
    expect(result, isA<List<dynamic>>());
    expect(result.first['id'], 1);
  });
}
