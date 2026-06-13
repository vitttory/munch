import 'dart:async';

import '../mixins/subscription_manager.dart';

/// Adds a [StreamSubscription] to a [SubscriptionManager].
extension SubscriptionExtension on StreamSubscription<dynamic> {
  void addToList(SubscriptionManager manager) => manager.addSubscription(this);
}
