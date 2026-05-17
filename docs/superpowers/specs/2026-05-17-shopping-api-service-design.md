# Design Spec: Shopping API Service Layer

**Date:** 2026-05-17
**Topic:** Implementation of a dedicated API service layer and refactoring of the repository.

## 1. Overview
Currently, the `ShoppingRepository` directly uses `Dio` to perform network requests and map JSON to domain models. To improve separation of concerns and maintainability, we will introduce a `ShoppingApiService` to handle raw HTTP interactions, leaving the repository to focus on domain logic and mapping.

## 2. Architecture

### Layers
1.  **UI/Providers:** Consume `ShoppingRepository`.
2.  **ShoppingRepository (Domain Layer):** Orchestrates data operations, maps JSON/DTOs to domain models (`Product`, `Order`).
3.  **ShoppingApiService (Data Layer):** Handles raw network requests using `Dio`.
4.  **Dio (Infrastructure):** Underlying HTTP client.

## 3. Components

### 3.1 `ShoppingApiService`
*   **Location:** `lib/src/data/shopping_api_service.dart`
*   **Responsibility:** Low-level HTTP requests.
*   **Methods:**
    *   `Future<List<dynamic>> fetchProducts()`: `GET /product`
    *   `Future<Map<String, dynamic>> fetchProduct(int id)`: `GET /product/{id}`
    *   `Future<Map<String, dynamic>> createOrder(List<Map<String, dynamic>> items)`: `POST /order`
    *   `Future<List<dynamic>> fetchOrders()`: `GET /order`
    *   `Future<Map<String, dynamic>> fetchOrder(int id)`: `GET /order/{id}` (New)

### 3.2 `ShoppingRepository` (Refactored)
*   **Location:** `lib/src/data/shopping_repository.dart`
*   **Responsibility:** Domain model mapping.
*   **Changes:**
    *   Depend on `ShoppingApiService` instead of `Dio`.
    *   Call service methods and map results to `Product` or `Order` objects.
    *   Add `getOrder(id)` method.

## 4. Data Flow Example (Fetch Products)
1.  `productListProvider` calls `repository.getProducts()`.
2.  `repository.getProducts()` calls `service.fetchProducts()`.
3.  `service.fetchProducts()` performs `dio.get('/product')`.
4.  `service` returns `List<dynamic>` to the repository.
5.  `repository` maps `List<dynamic>` to `List<Product>` and returns to the provider.

## 5. Error Handling
*   `ShoppingApiService` will catch `DioException` and rethrow custom exceptions or pass through structured errors.
*   `ShoppingRepository` will remain agnostic of HTTP details where possible.

## 6. Testing Strategy
*   **Unit Tests for `ShoppingApiService`:** Mock `Dio` using `http_mock_adapter` to verify correct endpoint usage and parameter passing.
*   **Unit Tests for `ShoppingRepository`:** Mock `ShoppingApiService` to verify correct model mapping and orchestration.
