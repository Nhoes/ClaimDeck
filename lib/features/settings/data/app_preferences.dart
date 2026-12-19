import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/reminder_service.dart';

class AppPreferencesState extends Equatable {
  const AppPreferencesState({
    this.themeMode = ThemeMode.system,
    this.localeCode,
    this.remindersEnabled = false,
    this.reminderTime = const TimeOfDay(hour: 10, minute: 0),
  });

  final ThemeMode themeMode;

  /// null = follow the system language.
  final String? localeCode;
  final bool remindersEnabled;
  final TimeOfDay reminderTime;

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  AppPreferencesState copyWith({
    ThemeMode? themeMode,
    String? Function()? localeCode,
    bool? remindersEnabled,
    TimeOfDay? reminderTime,
  }) =>
      AppPreferencesState(
        themeMode: themeMode ?? this.themeMode,
        localeCode: localeCode != null ? localeCode() : this.localeCode,
        remindersEnabled: remindersEnabled ?? this.remindersEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
      );

  @override
  List<Object?> get props =>
      [themeMode, localeCode, remindersEnabled, reminderTime];
}

/// Appearance, language and reminder preferences, persisted locally.
class AppPreferencesCubit extends Cubit<AppPreferencesState> {
  AppPreferencesCubit(this._prefs, this._reminders) : super(_read(_prefs));

  final SharedPreferences _prefs;
  final ReminderService _reminders;

  static const _kTheme = 'pref_theme_mode';
  static const _kLocale = 'pref_locale';
  static const _kReminders = 'pref_reminders_enabled';
  static const _kReminderMinutes = 'pref_reminder_minutes';

  static AppPreferencesState _read(SharedPreferences p) {
    final minutes = p.getInt(_kReminderMinutes) ?? 600;
    return AppPreferencesState(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == p.getString(_kTheme),
        orElse: () => ThemeMode.system,
      ),
      localeCode: p.getString(_kLocale),
      remindersEnabled: p.getBool(_kReminders) ?? false,
      reminderTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _prefs.setString(_kTheme, mode.name);
  }

  Future<void> setLocale(String? code) async {
    emit(state.copyWith(localeCode: () => code));
    if (code == null) {
      await _prefs.remove(_kLocale);
    } else {
      await _prefs.setString(_kLocale, code);
    }
  }

  /// Returns false when the user denied notification permission.
  Future<bool> setRemindersEnabled(
    bool enabled, {
    required String title,
    required String body,
  }) async {
    if (enabled) {
      final granted = await _reminders.requestPermission();
      if (!granted) return false;
      await _reminders.scheduleDaily(state.reminderTime,
          title: title, body: body);
    } else {
      await _reminders.cancel();
    }
    emit(state.copyWith(remindersEnabled: enabled));
    await _prefs.setBool(_kReminders, enabled);
    return true;
  }

  Future<void> setReminderTime(
    TimeOfDay time, {
    required String title,
    required String body,
  }) async {
    emit(state.copyWith(reminderTime: time));
    await _prefs.setInt(_kReminderMinutes, time.hour * 60 + time.minute);
    if (state.remindersEnabled) {
      await _reminders.scheduleDaily(time, title: title, body: body);
    }
  }

  /// Clears preferences (not the device registration) and cancels reminders.
  Future<void> reset() async {
    await _reminders.cancel();
    await Future.wait([
      _prefs.remove(_kTheme),
      _prefs.remove(_kLocale),
      _prefs.remove(_kReminders),
      _prefs.remove(_kReminderMinutes),
    ]);
    emit(const AppPreferencesState());
  }
}
