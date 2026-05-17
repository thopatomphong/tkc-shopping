import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:shopping_mini_app/src/data/shopping_repository.dart';

void main() {
  test('getProducts parses the product list', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://test'));
    final adapter = DioAdapter(dio: dio);
    adapter.onGet(
      '/product',
      (server) => server.reply(200, <dynamic>[
        <String, dynamic>{
          'id': 1,
          'name': 'Apple AirPods',
          'description': '...',
          'price': 4490,
          'image': 'http://x/airpods.png',
        },
      ]),
    );

    final repo = ShoppingRepository(dio);
    final products = await repo.getProducts();
    expect(products.single.name, 'Apple AirPods');
    expect(products.single.price, 4490);
  });

  test('createOrder posts items and parses the order', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://test'));
    final adapter = DioAdapter(dio: dio);
    adapter.onPost(
      '/order',
      (server) => server.reply(201, <String, dynamic>{
        'id': 1,
        'userId': 1,
        'items': <dynamic>[
          <String, dynamic>{
            'product': <String, dynamic>{
              'id': 1,
              'name': 'Apple AirPods',
              'description': '...',
              'price': 4490,
              'image': 'x',
            },
            'quantity': 2,
            'subtotal': 8980,
          },
        ],
        'total': 8980,
        'createdAt': '2026-03-05T04:30:00.000Z',
      }),
      data: <String, dynamic>{
        'items': <dynamic>[
          <String, dynamic>{'productId': 1, 'quantity': 2},
        ],
      },
    );

    final repo = ShoppingRepository(dio);
    final order = await repo.createOrder(<int, int>{1: 2});
    expect(order.total, 8980);
    expect(order.items.single.quantity, 2);
  });

  test('createOrder parses assignment order items without product description',
      () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://test'));
    final adapter = DioAdapter(dio: dio);
    adapter.onPost(
      '/order',
      (server) => server.reply(201, <String, dynamic>{
        'id': 1,
        'userId': 1,
        'items': <dynamic>[
          <String, dynamic>{
            'product': <String, dynamic>{
              'id': 1,
              'name': 'Apple AirPods',
              'price': 4490,
              'image': 'http://localhost:3000/images/products/airpods.png',
            },
            'quantity': 2,
            'subtotal': 8980,
          },
        ],
        'total': 8980,
        'createdAt': '2026-03-05T04:30:00.000Z',
      }),
      data: <String, dynamic>{
        'items': <dynamic>[
          <String, dynamic>{'productId': 1, 'quantity': 2},
        ],
      },
    );

    final order = await ShoppingRepository(dio).createOrder(<int, int>{1: 2});

    expect(order.items.single.product.description, '');
    expect(order.total, 8980);
  });
}
