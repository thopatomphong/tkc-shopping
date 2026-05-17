# Task 2: Define Domain Repository Interface Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create the abstract interface `IShoppingRepository` in the domain layer to define required data operations.

**Architecture:** Domain layer interface for dependency inversion.

**Tech Stack:** Dart.

---

### Task 1: Create IShoppingRepository interface

**Files:**
- Create: `lib/src/domain/repositories/shopping_repository.dart`

- [ ] **Step 1: Create the interface file**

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

- [ ] **Step 2: Verify with static analysis**

Run: `dart analyze lib/src/domain/repositories/shopping_repository.dart`
Expected: PASS (No issues found)

- [ ] **Step 3: Commit changes**

```bash
git add lib/src/domain/repositories/shopping_repository.dart
git commit -m "feat: add IShoppingRepository interface"
```
