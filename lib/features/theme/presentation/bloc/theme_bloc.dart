import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/constants.dart';
import 'theme_event.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeMode> {
  final SharedPreferences sharedPreferences;

  ThemeBloc(this.sharedPreferences) : super(ThemeMode.light) {
    on<ToggleThemeEvent>(_onToggleTheme);
    on<LoadThemeEvent>(_onLoadTheme);
  }

  Future<void> _onToggleTheme(ToggleThemeEvent event, Emitter<ThemeMode> emit) async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await sharedPreferences.setBool(
      AppConstants.keyThemeMode,
      newMode == ThemeMode.dark,
    );
    emit(newMode);
  }

  Future<void> _onLoadTheme(LoadThemeEvent event, Emitter<ThemeMode> emit) async {
    final isDark = sharedPreferences.getBool(AppConstants.keyThemeMode) ?? false;
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
  }
}
