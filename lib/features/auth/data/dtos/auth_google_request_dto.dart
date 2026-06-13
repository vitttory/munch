import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'auth_google_request_dto.freezed.dart';
part 'auth_google_request_dto.g.dart';

@freezed
class AuthGoogleRequestDto with _$AuthGoogleRequestDto implements Serializable {
  const factory AuthGoogleRequestDto({
    @JsonKey(name: 'id_token') required String idToken,
  }) = _AuthGoogleRequestDto;

  factory AuthGoogleRequestDto.fromJson(Map<String, dynamic> json) =>
      _$AuthGoogleRequestDtoFromJson(json);
}
