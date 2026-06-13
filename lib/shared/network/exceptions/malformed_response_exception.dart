import 'constants.dart';

/// Thrown when a response cannot be processed due to malformed syntax.
class MalformedResponseException implements Exception {
  const MalformedResponseException({this.message, this.details});

  final String? message;
  final String? details;

  @override
  String toString() => message ?? defaultMalformedResponseMessage;
}
