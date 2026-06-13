import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_state.freezed.dart';

/// Account actions on [SettingsScreen] (logout, delete).
@freezed
class SettingsState with _$SettingsState {
  const factory SettingsState({@Default(false) bool isLoading, String? error}) =
      _SettingsState;
}
