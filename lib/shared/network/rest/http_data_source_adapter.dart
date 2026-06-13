import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show protected;

import '../cancelable.dart';
import '../constants.dart';
import '../exceptions/index.dart';
import '../http_data_source.dart';
import '../serializable.dart';
import 'http_cancel_token.dart';

/// [Dio]-backed implementation of [HttpDataSource].
class HttpDataSourceAdapter implements HttpDataSource {
  const HttpDataSourceAdapter(this.client);

  final Dio client;

  @protected
  Future<T> request<T>(
    String path, {
    required String method,
    Serializable? queryParameters,
    Serializable? body,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration? timeout,
  }) async {
    cancelable = cancellationStream != null ? HttpCancelToken() : cancelable;
    final subscription = cancellationStream?.listen((_) {
      cancelable?.cancel();
    });

    try {
      final options = _buildRequestOptions(
        path,
        method: method,
        headers: headers,
        body: body,
        queryParameters: queryParameters,
        cancelable: cancelable,
        timeout: timeout,
      );

      final data = await fetch(options);
      return deserialize(deserializer, data);
    } finally {
      await subscription?.cancel();
    }
  }

  RequestOptions _buildRequestOptions(
    String path, {
    required String method,
    Serializable? headers,
    Serializable? body,
    Serializable? queryParameters,
    Cancelable? cancelable,
    Duration? timeout,
  }) {
    assert(
      cancelable == null || cancelable is HttpCancelToken,
      '[cancelable] must be an instance of HttpCancelToken',
    );

    final options = Options(
      method: method,
      headers: headers?.toJson(),
      receiveTimeout: timeout,
      sendTimeout: timeout,
    ).compose(
      client.options,
      path,
      data: body?.toJson(),
      queryParameters: queryParameters?.toJson(),
      cancelToken: cancelable as HttpCancelToken?,
    );

    return options.copyWith(connectTimeout: timeout);
  }

  @protected
  Future<dynamic> fetch(RequestOptions options) async {
    try {
      final response = await client.fetch(options);
      return response.data;
    } on DioException catch (error) {
      final details = '${options.method} ${options.path}';
      if (error.response != null &&
          error.type == DioExceptionType.badResponse) {
        throw HttpException.fromResponse(error.response!);
      } else if (error.type == DioExceptionType.cancel) {
        throw CanceledException(details: details);
      } else if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw RequestTimeoutException(details: details);
      }
      rethrow;
    }
  }

  @protected
  T deserialize<T>(DeserializeValue<T>? deserializer, dynamic data) {
    if (deserializer == null) return data as T;
    if (data == null) throw const MalformedResponseException();
    return deserializer(data as Json);
  }

  @override
  Future<T> get<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  }) =>
      request(
        path,
        method: 'GET',
        queryParameters: queryParameters,
        headers: headers,
        cancelable: cancelable,
        cancellationStream: cancellationStream,
        deserializer: deserializer,
        timeout: timeout,
      );

  @override
  Future<T> post<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? body,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  }) =>
      request(
        path,
        method: 'POST',
        queryParameters: queryParameters,
        body: body,
        headers: headers,
        cancelable: cancelable,
        cancellationStream: cancellationStream,
        deserializer: deserializer,
        timeout: timeout,
      );

  @override
  Future<T> put<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? body,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  }) =>
      request(
        path,
        method: 'PUT',
        queryParameters: queryParameters,
        body: body,
        headers: headers,
        cancelable: cancelable,
        cancellationStream: cancellationStream,
        deserializer: deserializer,
        timeout: timeout,
      );

  @override
  Future<T> delete<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  }) =>
      request(
        path,
        method: 'DELETE',
        queryParameters: queryParameters,
        headers: headers,
        cancelable: cancelable,
        cancellationStream: cancellationStream,
        deserializer: deserializer,
        timeout: timeout,
      );

  @override
  Future<T> patch<T>(
    String path, {
    Serializable? queryParameters,
    Serializable? body,
    Serializable? headers,
    Cancelable? cancelable,
    Stream<dynamic>? cancellationStream,
    DeserializeValue<T>? deserializer,
    Duration timeout = HttpTimeouts.defaultTimeout,
  }) =>
      request(
        path,
        method: 'PATCH',
        queryParameters: queryParameters,
        body: body,
        headers: headers,
        cancelable: cancelable,
        cancellationStream: cancellationStream,
        deserializer: deserializer,
        timeout: timeout,
      );
}
