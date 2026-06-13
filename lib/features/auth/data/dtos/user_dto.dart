import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/auth_user.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

@freezed
class UserDto with _$UserDto {
  const UserDto._();

  const factory UserDto({
    required String id,
    String? email,
    @Default(false) @JsonKey(name: 'email_verified') bool emailVerified,
    String? name,
    @JsonKey(name: 'picture_url') String? pictureUrl,
    @Default('USD') String currency,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);

  AuthUser toDomain() => AuthUser(
    id: id,
    email: email,
    emailVerified: emailVerified,
    name: name,
    pictureUrl: pictureUrl,
    currency: currency,
  );
}
