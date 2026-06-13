import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppThemeMode { light, dark, system }

final appThemeModeProvider =
    NotifierProvider<AppThemeModeNotifier, AppThemeMode>(AppThemeModeNotifier.new);

class AppThemeModeNotifier extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() => AppThemeMode.dark;

  void setThemeMode(AppThemeMode mode) {
    state = mode;
  }
}

/// Converts AppThemeMode to Flutter's ThemeMode for MaterialApp.
ThemeMode themeModeFromApp(AppThemeMode mode) {
  switch (mode) {
    case AppThemeMode.light:
      return ThemeMode.light;
    case AppThemeMode.dark:
      return ThemeMode.dark;
    case AppThemeMode.system:
      return ThemeMode.system;
  }
}
