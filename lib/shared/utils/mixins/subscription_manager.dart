import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';

/// Encapsulates management of [StreamSubscription]s.
mixin SubscriptionManager {
  final _compositeSubscription = CompositeSubscription();
  final _cancellationNotifier = StreamController.broadcast();

  /// Cancel all [StreamSubscription]s managed by this manager.
  void cancelSubscriptions() {
    _compositeSubscription.dispose();
    _compositeSubscription.clear();
    _cancellationNotifier.add(null);
    _cancellationNotifier.close();
  }

  /// Manage the given [subscription].
  void addSubscription(StreamSubscription<dynamic> subscription) {
    if (!_compositeSubscription.isDisposed) {
      _compositeSubscription.add(subscription);
    }
  }

  /// Emits when active subscriptions should be canceled.
  ///
  /// Use with `takeUntil(cancellation)` to auto-cancel streams on dispose.
  @protected
  @visibleForTesting
  Stream<dynamic> get cancellation => _cancellationNotifier.stream;
}
