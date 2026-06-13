import 'cancelable.dart';
import 'constants.dart';
import 'serializable.dart';

/// Deserialize value from JSON.
typedef DeserializeValue<T> = T Function(Json json);

/// Contract for fetching data via HTTP (GET, POST, PUT, DELETE, PATCH).
abstract class HttpDataSource {
  Future<T> get<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  });

  Future<T> post<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? body,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  });

  Future<T> put<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? body,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  });

  Future<T> delete<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  });

  Future<T> patch<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? body,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  });
}
