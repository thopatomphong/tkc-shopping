# Shopping API Service Layer Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement a dedicated `ShoppingApiService` to handle raw HTTP calls and refactor `ShoppingRepository` to use it for domain model mapping.

**Architecture:** We are introducing a 3-layer data architecture: `Dio` -> `ShoppingApiService` (Raw JSON) -> `ShoppingRepository` (Domain Models). This decouples the network logic from business logic and improves testability.

**Tech Stack:** Dart, Flutter, Dio, Riverpod, Freezed, Mocktail.

---

### Task 1: Create ShoppingApiService

**Files:**
- Create: `lib/src/data/shopping_api_service.dart`
- Create: `test/data/shopping_api_service_test.dart`

- [ ] **Step 1: Write the failing test for `ShoppingApiService`**

```dart
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopping_mini_app/src/data/shopping_api_service.dart';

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
        data: [{'id': 1, 'name': 'Test'}],
        requestOptions: RequestOptions(path: '/product'),
      ),
    );

    final result = await apiService.fetchProducts();
    expect(result, isA<List<dynamic>>());
    expect(result.first['id'], 1);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `dart test test/data/shopping_api_service_test.dart`
Expected: FAIL (Compilation error: `ShoppingApiService` not found)

- [ ] **Step 3: Implement `ShoppingApiService`**

```dart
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

  Future<Map<String, dynamic>> createOrder(List<Map<String, dynamic>> items) async {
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
```

- [ ] **Step 4: Run test to verify it passes**

Run: `dart test test/data/shopping_api_service_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/src/data/shopping_api_service.dart test/data/shopping_api_service_test.dart
git commit -m "feat: add ShoppingApiService for raw network calls"
```

---

### Task 2: Refactor ShoppingRepository

**Files:**
- Modify: `lib/src/data/shopping_repository.dart`
- Modify: `test/data/shopping_repository_test.dart`

- [ ] **Step 1: Update `ShoppingRepository` tests to mock `ShoppingApiService`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopping_mini_app/src/data/shopping_api_service.dart';
import 'package:shopping_mini_app/src/data/shopping_repository.dart';
import 'package:shopping_mini_app/src/models/product.dart';

class MockShoppingApiService extends Mock implements ShoppingApiService {}

void main() {
  late MockShoppingApiService mockService;
  late ShoppingRepository repository;

  setUp(() {
    mockService = MockShoppingApiService();
    repository = ShoppingRepository(mockService);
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `dart test test/data/shopping_repository_test.dart`
Expected: FAIL (Compilation error: `ShoppingRepository` constructor changed)

- [ ] **Step 3: Implement `ShoppingRepository` refactor**

```dart
import 'package:shopping_mini_app/src/data/shopping_api_service.dart';
import 'package:shopping_mini_app/src/models/order.dart';
import 'package:shopping_mini_app/src/models/product.dart';

class ShoppingRepository {
  const ShoppingRepository(this._apiService);

  final ShoppingApiService _apiService;

  Future<List<Product>> getProducts() async {
    final data = await _apiService.fetchProducts();
    return data
        .map((dynamic item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Product> getProduct(int id) async {
    final data = await _apiService.fetchProduct(id);
    return Product.fromJson(data);
  }

  Future<Order> createOrder(Map<int, int> quantities) async {
    final items = quantities.entries
        .map(
          (entry) => <String, dynamic>{
            'productId': entry.key,
            'quantity': entry.value,
          },
        )
        .toList();
    final data = await _apiService.createOrder(items);
    return Order.fromJson(data);
  }

  Future<List<Order>> getOrders() async {
    final data = await _apiService.fetchOrders();
    return data
        .map((dynamic item) => Order.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Order> getOrder(int id) async {
    final data = await _apiService.fetchOrder(id);
    return Order.fromJson(data);
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `dart test test/data/shopping_repository_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add lib/src/data/shopping_repository.dart test/data/shopping_repository_test.dart
git commit -m "refactor: ShoppingRepository now uses ShoppingApiService"
```

---

### Task 3: Update Providers and DI

**Files:**
- Modify: `lib/src/host_provider.dart`
- Modify: `lib/src/data/order_providers.dart`

- [ ] **Step 1: Update `host_provider.dart`**

```dart
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/data/shopping_api_service.dart';
import 'package:shopping_mini_app/src/data/shopping_repository.dart';
import 'package:shopping_mini_app/src/shopping_host.dart';

final shoppingHostProvider = Provider<ShoppingHost>((ref) {
  throw StateError('shoppingHostProvider must be overridden with a host');
});

final shoppingApiServiceProvider = Provider<ShoppingApiService>((ref) {
  return ShoppingApiService(ref.watch(shoppingHostProvider).httpClient);
});

final shoppingRepositoryProvider = Provider<ShoppingRepository>((ref) {
  return ShoppingRepository(ref.watch(shoppingApiServiceProvider));
});
```

- [ ] **Step 2: Add `orderDetailProvider` to `order_providers.dart`**

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shopping_mini_app/src/host_provider.dart';
import 'package:shopping_mini_app/src/models/order.dart';

part 'order_providers.g.dart';

@riverpod
Future<List<Order>> orderHistory(OrderHistoryRef ref) {
  return ref.watch(shoppingRepositoryProvider).getOrders();
}

@riverpod
Future<Order> orderDetail(OrderDetailRef ref, int id) {
  return ref.watch(shoppingRepositoryProvider).getOrder(id);
}
```

- [ ] **Step 3: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 4: Run all tests to ensure no regressions**

Run: `dart test`
Expected: All tests pass.

- [ ] **Step 5: Commit**

```bash
git add lib/src/host_provider.dart lib/src/data/order_providers.dart lib/src/data/order_providers.g.dart
git commit -m "feat: update providers to wire new API service layer"
```
