/// HTTP request timeout constants.
abstract class HttpTimeouts {
  /// Short timeout for lightweight checks.
  static const Duration shortTimeout = Duration(seconds: 5);

  /// Default timeout for API calls.
  static const Duration defaultTimeout = Duration(seconds: 15);

  /// Extended timeout for heavy operations.
  static const Duration longTimeout = Duration(seconds: 30);

  /// LLM recipe generation can take longer.
  static const Duration aiTimeout = Duration(seconds: 90);
}

/// Defines the type of JSON object.
typedef Json = Map<String, dynamic>;
