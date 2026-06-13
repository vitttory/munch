import 'constants.dart';

/// Thrown when a request is canceled.
class CanceledException implements Exception {
  const CanceledException({this.reason, this.details});

  final String? reason;
  final String? details;

  @override
  String toString() => reason ?? defaultCancellationReason;
}
