import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../rest/dtos/api_error_dto.dart';
import 'detail/index.dart';

/// Thrown when the server responds with an error status code.
class HttpException implements Exception {
  @protected
  const HttpException(this.statusCode, this.response, this.details);

  final int? statusCode;
  final String? response;
  final String? details;

  @override
  String toString() =>
      'HttpException: (statusCode: $statusCode, response: $response)';

  static Exception fromResponse<T>(Response<T> response) {
    final statusCode = response.statusCode;
    final responseData = _messageFromData(response.data);
    final options = response.requestOptions;
    final details = '${options.method} ${options.path}';
    switch (statusCode) {
      case HttpStatus.badRequest:
        return BadRequestException(response: responseData, details: details);
      case HttpStatus.unauthorized:
        return UnauthorizedException(response: responseData, details: details);
      case HttpStatus.forbidden:
        return ForbiddenException(response: responseData, details: details);
      case HttpStatus.notFound:
        return NotFoundException(response: responseData, details: details);
      case HttpStatus.requestTimeout:
        return RequestTimeoutException(
          response: responseData,
          details: details,
        );
      case HttpStatus.conflict:
        return ConflictException(response: responseData, details: details);
      case HttpStatus.locked:
        return LockedException(response: responseData, details: details);
      case HttpStatus.upgradeRequired:
        return UpgradeRequiredException(
          response: responseData,
          details: details,
        );
      case HttpStatus.tooManyRequests:
        return TooManyRequestsException(
          response: responseData,
          details: details,
        );
      case HttpStatus.gone:
        return GoneException(response: responseData, details: details);
      case HttpStatus.internalServerError:
        return InternalServerErrorException(
          response: responseData,
          details: details,
        );
      case HttpStatus.serviceUnavailable:
        return ServiceUnavailableException(
          response: responseData,
          details: details,
        );
    }
    return HttpException(statusCode, responseData, details);
  }

  /// Parses Munch API `{ "error": "..." }` or falls back to debug dump.
  static String? _messageFromData(dynamic data) {
    if (data is Map<String, dynamic>) {
      return ApiErrorDto.fromJson(data).message;
    }
    if (kDebugMode && data != null) {
      return data.toString();
    }
    return null;
  }
}
