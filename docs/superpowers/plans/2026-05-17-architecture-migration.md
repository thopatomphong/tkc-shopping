# Architecture Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restructure the Shopping Mini App to follow Clean Architecture (Layer-first) and MVVM pattern.

**Architecture:** We will move existing files into a strict `core`, `domain`, `data`, and `presentation` layer structure. We will introduce explicit `ViewModel` classes (via Riverpod `Notifier` / `AsyncNotifier`) to manage state and connect the UI to the Data/Domain layer.

**Tech Stack:** Flutter, Riverpod (State Management / MVVM), Freezed (Data Models)

---

### Task 1: Create Directory Structure and Move Core/Domain Files

**Files:**
- Create: `lib/src/core/`
- Create: `lib/src/domain/entities/`
- Create: `lib/src/domain/repositories/`
- Create: `lib/src/data/models/`
- Create: `lib/src/data/datasources/`
- Create: `lib/src/data/repositories/`
- Create: `lib/src/presentation/viewmodels/`
- Create: `lib/src/presentation/ui/`

- [ ] **Step 1: Create directories**
```bash
mkdir -p lib/src/core
mkdir -p lib/src/domain/entities
mkdir -p lib/src/domain/repositories
mkdir -p lib/src/data/models
mkdir -p lib/src/data/datasources
mkdir -p lib/src/data/repositories
mkdir -p lib/src/presentation/viewmodels
mkdir -p lib/src/presentation/ui
```

- [ ] **Step 2: Move Core files**
```bash
mv lib/src/shopping_host.dart lib/src/core/
mv lib/src/host_provider.dart lib/src/core/
```

- [ ] **Step 3: Move Domain files (Entities)**
```bash
mv lib/src/models/cart_item.dart lib/src/domain/entities/
mv lib/src/models/order.dart lib/src/domain/entities/
mv lib/src/models/order.freezed.dart lib/src/domain/entities/
mv lib/src/models/order.g.dart lib/src/domain/entities/
mv lib/src/models/product.dart lib/src/domain/entities/
mv lib/src/models/product.freezed.dart lib/src/domain/entities/
mv lib/src/models/product.g.dart lib/src/domain/entities/
rmdir lib/src/models
```

- [ ] **Step 4: Update imports in moved files**
Use `dart fix --apply` or manual replacement to fix broken imports in the moved files. Since we just moved them, we should do a global find-and-replace for the old paths.

```bash
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/shopping_host.dart|src/core/shopping_host.dart|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/host_provider.dart|src/core/host_provider.dart|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/models/cart_item.dart|src/domain/entities/cart_item.dart|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/models/order.dart|src/domain/entities/order.dart|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/models/product.dart|src/domain/entities/product.dart|g' {} +
```

- [ ] **Step 5: Run tests to ensure no breakages yet**
```bash
flutter test
```

- [ ] **Step 6: Commit**
```bash
git add lib test
git commit -m "refactor: restructure core and domain directories"
```

### Task 2: Define Domain Repository Interface

**Files:**
- Create: `lib/src/domain/repositories/shopping_repository.dart`

- [ ] **Step 1: Create IShoppingRepository interface**

Create `lib/src/domain/repositories/shopping_repository.dart`:
```dart
import 'package:shopping_mini_app/src/domain/entities/order.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';

abstract class IShoppingRepository {
  Future<List<Product>> getProducts();
  Future<Product> getProduct(int id);
  Future<List<Order>> getOrders();
  Future<Order> getOrder(int id);
  Future<Order> createOrder(Map<int, int> quantities);
}
```

- [ ] **Step 2: Commit**
```bash
git add lib/src/domain/repositories/shopping_repository.dart
git commit -m "feat: add IShoppingRepository interface"
```

### Task 3: Refactor Data Layer

**Files:**
- Move: `lib/src/data/shopping_repository.dart` -> `lib/src/data/repositories/shopping_repository_impl.dart`
- Move: `lib/src/data/shopping_api_service.dart` -> `lib/src/data/datasources/shopping_api_service.dart`
- Move: `lib/src/data/order_providers.dart` -> `lib/src/presentation/viewmodels/order_viewmodel.dart` (will refactor later)
- Move: `lib/src/data/product_providers.dart` -> `lib/src/presentation/viewmodels/product_viewmodel.dart` (will refactor later)

- [ ] **Step 1: Move Data files**
```bash
mv lib/src/data/shopping_repository.dart lib/src/data/repositories/shopping_repository_impl.dart
mv lib/src/data/shopping_api_service.dart lib/src/data/datasources/shopping_api_service.dart
```

- [ ] **Step 2: Update ShoppingRepositoryImpl to implement IShoppingRepository**

Edit `lib/src/data/repositories/shopping_repository_impl.dart`.
Add import: `import 'package:shopping_mini_app/src/domain/repositories/shopping_repository.dart';`
Change class declaration:
```dart
class ShoppingRepositoryImpl implements IShoppingRepository {
// ...
}
```
Rename the provider inside this file:
```dart
@riverpod
IShoppingRepository shoppingRepository(ShoppingRepositoryRef ref) {
  final apiService = ref.watch(shoppingApiServiceProvider);
  return ShoppingRepositoryImpl(apiService: apiService);
}
```

- [ ] **Step 3: Fix imports for data layer moves**
```bash
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/data/shopping_repository.dart|src/data/repositories/shopping_repository_impl.dart|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/data/shopping_api_service.dart|src/data/datasources/shopping_api_service.dart|g' {} +
```

- [ ] **Step 4: Run build_runner**
Since we moved providers and changed provider return types, we need to regenerate.
```bash
dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 5: Run tests**
```bash
flutter test
```

- [ ] **Step 6: Commit**
```bash
git add lib test
git commit -m "refactor: restructure data layer and implement IShoppingRepository"
```

### Task 4: Move and Refactor Presentation Layer (UI and ViewModels)

**Files:**
- Move: `lib/src/ui/*` -> `lib/src/presentation/ui/`
- Move: `lib/src/cart/cart_controller.dart` -> `lib/src/presentation/viewmodels/cart_viewmodel.dart`
- Move: `lib/src/data/product_providers.dart` -> `lib/src/presentation/viewmodels/product_list_viewmodel.dart`
- Move: `lib/src/data/order_providers.dart` -> `lib/src/presentation/viewmodels/order_history_viewmodel.dart`

- [ ] **Step 1: Move UI files**
```bash
mv lib/src/ui/* lib/src/presentation/ui/
rmdir lib/src/ui
```

- [ ] **Step 2: Move ViewModels (formerly controllers/providers)**
```bash
mv lib/src/cart/cart_controller.dart lib/src/presentation/viewmodels/cart_viewmodel.dart
mv lib/src/cart/cart_controller.g.dart lib/src/presentation/viewmodels/cart_viewmodel.g.dart
mv lib/src/data/product_providers.dart lib/src/presentation/viewmodels/product_list_viewmodel.dart
mv lib/src/data/product_providers.g.dart lib/src/presentation/viewmodels/product_list_viewmodel.g.dart
mv lib/src/data/order_providers.dart lib/src/presentation/viewmodels/order_history_viewmodel.dart
mv lib/src/data/order_providers.g.dart lib/src/presentation/viewmodels/order_history_viewmodel.g.dart
rmdir lib/src/cart
```

- [ ] **Step 3: Fix imports globally**
```bash
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/ui/|src/presentation/ui/|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/cart/cart_controller.dart|src/presentation/viewmodels/cart_viewmodel.dart|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/data/product_providers.dart|src/presentation/viewmodels/product_list_viewmodel.dart|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|src/data/order_providers.dart|src/presentation/viewmodels/order_history_viewmodel.dart|g' {} +
```

- [ ] **Step 4: Rename CartController to CartViewModel**

Edit `lib/src/presentation/viewmodels/cart_viewmodel.dart`:
Change:
```dart
part 'cart_viewmodel.g.dart'; // update part

@riverpod
class CartViewModel extends _$CartViewModel { // Rename class
  // ...
```
Update all references in `lib/src/presentation/ui/` from `CartController` to `CartViewModel` and `cartControllerProvider` to `cartViewModelProvider`.
```bash
find lib test -type f -name "*.dart" -exec sed -i '' 's|CartController|CartViewModel|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|cartControllerProvider|cartViewModelProvider|g' {} +
```

- [ ] **Step 5: Rename Product Providers to ViewModels**

Edit `lib/src/presentation/viewmodels/product_list_viewmodel.dart`:
Change the `part` directive to `part 'product_list_viewmodel.g.dart';`.
Update provider names:
```dart
@riverpod
Future<List<Product>> productListViewModel(ProductListViewModelRef ref) {
  return ref.watch(shoppingRepositoryProvider).getProducts();
}

@riverpod
Future<Product> productDetailViewModel(ProductDetailViewModelRef ref, int id) {
  return ref.watch(shoppingRepositoryProvider).getProduct(id);
}
```
Update UI to use `productListViewModelProvider` and `productDetailViewModelProvider`.
```bash
find lib test -type f -name "*.dart" -exec sed -i '' 's|productListProvider|productListViewModelProvider|g' {} +
find lib test -type f -name "*.dart" -exec sed -i '' 's|productDetailProvider|productDetailViewModelProvider|g' {} +
```

- [ ] **Step 6: Rename Order Providers to ViewModels**

Edit `lib/src/presentation/viewmodels/order_history_viewmodel.dart`:
Change the `part` directive to `part 'order_history_viewmodel.g.dart';`.
Update provider names:
```dart
@riverpod
Future<List<Order>> orderHistoryViewModel(OrderHistoryViewModelRef ref) {
  return ref.watch(shoppingRepositoryProvider).getOrders();
}
```
Update UI to use `orderHistoryViewModelProvider`.
```bash
find lib test -type f -name "*.dart" -exec sed -i '' 's|orderHistoryProvider|orderHistoryViewModelProvider|g' {} +
```

- [ ] **Step 7: Run build_runner**
```bash
dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 8: Run tests and fix any issues**
```bash
flutter test
```
*(Note: We might need to update imports or mocks in the test folder to match the new structure, especially `shopping_repository_test.dart` -> `test/data/repositories/shopping_repository_impl_test.dart` etc., but `flutter test` will surface these.)*

- [ ] **Step 9: Commit**
```bash
git add lib test
git commit -m "refactor: establish presentation layer with UI and ViewModels"
```

### Task 5: Final Test and Code Formatting

- [ ] **Step 1: Format code**
```bash
dart format .
```

- [ ] **Step 2: Analyze code**
```bash
flutter analyze
```

- [ ] **Step 3: Run all tests**
```bash
flutter test
```

- [ ] **Step 4: Update test directory structure to match lib**
Move test files to match the new `lib/src/` structure.
```bash
mkdir -p test/domain/entities test/data/repositories test/presentation/viewmodels test/presentation/ui test/data/datasources
mv test/cart/cart_controller_test.dart test/presentation/viewmodels/cart_viewmodel_test.dart
mv test/data/shopping_repository_test.dart test/data/repositories/shopping_repository_impl_test.dart
mv test/data/shopping_api_service_test.dart test/data/datasources/shopping_api_service_test.dart
mv test/ui/product_list_screen_test.dart test/presentation/ui/product_list_screen_test.dart
rmdir test/cart
rmdir test/data
rmdir test/ui
```

- [ ] **Step 5: Fix imports in moved test files and run tests again**
Use `dart run build_runner build --delete-conflicting-outputs` if necessary, and fix imports manually if `sed` missed any.
```bash
flutter test
```

- [ ] **Step 6: Commit**
```bash
git add lib test
git commit -m "chore: format, analyze, and sync test directory structure"
```
