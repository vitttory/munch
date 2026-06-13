import '../../constants.dart';

/// Munch API error body: `{ "error": "human readable message" }`.
class ApiErrorDto {
  const ApiErrorDto({this.error});

  final String? error;

  String? get message => error;

  factory ApiErrorDto.fromJson(Json json) {
    final error = json['error'];
    return ApiErrorDto(error: error is String ? error : error?.toString());
  }
}
