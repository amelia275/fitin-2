import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// connectivity_plus tidak punya implementasi di `flutter test`.
/// Mock channel-nya supaya provider tidak melempar MissingPluginException.
void mockConnectivityChannels() {
  for (final name in [
    'dev.fluttercommunity.plus/connectivity',
    'dev.fluttercommunity.plus/connectivity_status',
  ]) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannel(name), (call) async {
          if (call.method == 'checkConnectivity') {
            return <String>['wifi'];
          }
          return null;
        });
  }
}
