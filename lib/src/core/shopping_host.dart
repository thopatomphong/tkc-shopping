import 'package:dio/dio.dart';

/// The contract the Core App must satisfy to embed the Shopping Mini App.
///
/// The Mini App calls `httpClient` for all API requests; the Core App is
/// responsible for attaching the auth token and refreshing it. The Mini App
/// never sees login or token logic.
abstract interface class ShoppingHost {
  /// A Dio instance with auth + auto-refresh already wired by the host.
  Dio get httpClient;

  /// Base URL of the API (used for resolving relative image paths).
  String get apiBaseUrl;

  /// Ask the host to leave the Mini App and return to its launcher.
  void onExit();
}
