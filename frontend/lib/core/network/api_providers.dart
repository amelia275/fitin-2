import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/core/network/api_actions.dart';
import 'package:fitin_app/core/network/api_client.dart';
import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/auth_token_store.dart';
import 'package:fitin_app/core/services/offline_cache.dart';
import 'package:fitin_app/core/services/push_notification_service.dart';

final authTokenStoreProvider = Provider<AuthTokenStore>(
  (ref) => SharedPreferencesAuthTokenStore(),
);

final offlineCacheProvider = Provider<OfflineCache>(
  (ref) => const OfflineCache(),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    baseUrl: ApiConfig.url,
    tokenStore: ref.watch(authTokenStoreProvider),
    cache: ref.watch(offlineCacheProvider),
  ),
);

final apiActionsProvider = Provider<ApiActions>(
  (ref) => ApiActions(ref.watch(apiClientProvider)),
);

final pushNotificationServiceProvider = Provider<PushNotificationService>(
  (ref) => PushNotificationService(ref.watch(apiActionsProvider)),
);
