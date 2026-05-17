import 'package:dio/dio.dart';

class ShoppingApiService {
  const ShoppingApiService(this._dio);
  final Dio _dio;

  Future<List<dynamic>> fetchProducts() async {
    final res = await _dio.get<List<dynamic>>('/product');
    return res.data ?? <dynamic>[];
  }

  Future<Map<String, dynamic>> fetchProduct(int id) async {
    final res = await _dio.get<Map<String, dynamic>>('/product/$id');
    return res.data!;
  }

  Future<Map<String, dynamic>> createOrder(
      List<Map<String, dynamic>> items) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/order',
      data: {'items': items},
    );
    return res.data!;
  }

  Future<List<dynamic>> fetchOrders() async {
    final res = await _dio.get<List<dynamic>>('/order');
    return res.data ?? <dynamic>[];
  }

  Future<Map<String, dynamic>> fetchOrder(int id) async {
    final res = await _dio.get<Map<String, dynamic>>('/order/$id');
    return res.data!;
  }
}
