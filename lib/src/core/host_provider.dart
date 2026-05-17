import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/data/shopping_api_service.dart';
import 'package:shopping_mini_app/src/data/shopping_repository.dart';
import 'package:shopping_mini_app/src/core/shopping_host.dart';

/// Holds the host injected by `ShoppingMiniApp.create`. The base value throws;
/// it must always be overridden at the Mini App's ProviderScope.
final shoppingHostProvider = Provider<ShoppingHost>((ref) {
  throw StateError('shoppingHostProvider must be overridden with a host');
});

/// Service for raw network calls.
final shoppingApiServiceProvider = Provider<ShoppingApiService>((ref) {
  return ShoppingApiService(ref.watch(shoppingHostProvider).httpClient);
});

/// Repository wired to the API service.
final shoppingRepositoryProvider = Provider<ShoppingRepository>((ref) {
  return ShoppingRepository(ref.watch(shoppingApiServiceProvider));
});
