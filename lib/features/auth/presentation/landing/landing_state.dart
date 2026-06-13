import 'package:freezed_annotation/freezed_annotation.dart';

part 'landing_state.freezed.dart';

@freezed
class LandingState with _$LandingState {
  const factory LandingState({@Default(false) bool isLoading, String? error}) =
      _LandingState;
}
