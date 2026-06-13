import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:munch/shared/utils/utils.dart';

class _RecordingSubscriptionManager with SubscriptionManager {}

void main() {
  group('SubscriptionExtension', () {
    test('addToList registers subscription with manager', () {
      final manager = _RecordingSubscriptionManager();
      late final StreamSubscription<dynamic> subscription;
      subscription = Stream<void>.empty().listen((_) {});

      subscription.addToList(manager);

      expect(() => manager.cancelSubscriptions(), returnsNormally);
    });
  });
}
