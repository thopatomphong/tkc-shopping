# Clean Architecture & MVVM Migration Plan

## Goal
Restructure the Shopping Mini App to strictly follow Clean Architecture and the MVVM pattern with a **Layer-first** directory structure.

## Target Structure (Layer-First)
- `lib/src/domain/` (Entities, Use Cases / Repository Interfaces)
- `lib/src/data/` (Models, DTOs, Repository Implementations, Data Sources/API Services)
- `lib/src/presentation/` (ViewModels/Controllers, UI Widgets, Screens)
- `lib/src/core/` (Shared utilities, DI providers, Host interfaces)

## Current Status
Currently, the structure is loosely grouped:
- `lib/src/models` -> Needs to move to Domain (Entities) or Data (DTOs). Currently, they act as both. We'll treat them as Domain Entities.
- `lib/src/data` -> Currently holds `ShoppingApiService`, `ShoppingRepository` (impl), and providers.
- `lib/src/ui` -> Holds screens. Needs to move to `presentation/ui`.
- `lib/src/cart` -> Holds `cart_controller`. Needs to move to `presentation/viewmodels`.
- ViewModels: Currently logic is somewhat mixed in Screens or standard Riverpod providers. We need to introduce distinct ViewModel classes (e.g. `ProductListViewModel`, `CartViewModel`) following MVVM.

## Trade-offs & Recommendations
1. **Layer-First Approach**: Gives excellent visibility into the architectural layers but separates related feature files (e.g., Product Model is far from Product Screen). Good for enforcing strict dependency rules (Presentation -> Domain <- Data).
2. **State Management**: We will use Riverpod (specifically `Notifier` / `AsyncNotifier`) as the ViewModel layer in MVVM. The ViewModel holds state and exposes methods to the View, delegating business logic to the Domain layer (Repositories).
3. **Domain Layer**: We will extract abstract Repository interfaces into the Domain layer to invert dependencies. `lib/src/data/shopping_repository.dart` will implement the interface defined in `lib/src/domain/repositories/shopping_repository.dart`.

## Phases of Migration
1. **Core & Domain Setup**:
   - Move `shopping_host.dart` and `host_provider.dart` to `lib/src/core/`.
   - Move `cart_item.dart`, `order.dart`, `product.dart` to `lib/src/domain/entities/`.
   - Create abstract `IShoppingRepository` in `lib/src/domain/repositories/`.
2. **Data Layer Refactoring**:
   - Make `ShoppingRepositoryImpl` implement `IShoppingRepository`.
   - Keep `ShoppingApiService` as the remote data source.
3. **Presentation Layer (MVVM)**:
   - Create ViewModels (Notifier/AsyncNotifier) for Product List, Product Detail, Cart, and Order History inside `lib/src/presentation/viewmodels/`.
   - Move `lib/src/ui` to `lib/src/presentation/ui/`.
   - Update Screens to consume ViewModels instead of interacting with Repositories directly.
4. **Cleanup**:
   - Fix all imports.
   - Run `build_runner` for Freezed/JSON serializable.
   - Run `flutter test`.
