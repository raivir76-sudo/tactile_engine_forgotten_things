import 'package:flutter/material.dart';
import 'package:tactile_engine_forgotten_things/models/app_enums.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.hapticLevel = HapticLevel.light,
    this.reminderHour = 8,
    this.reminderMinute = 0,
  });

  final ThemeMode themeMode;
  final HapticLevel hapticLevel;
  final int reminderHour;
  final int reminderMinute;

  AppSettings copyWith({
    ThemeMode? themeMode,
    HapticLevel? hapticLevel,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      hapticLevel: hapticLevel ?? this.hapticLevel,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'themeMode': themeMode.name,
      'hapticLevel': hapticLevel.name,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (ThemeMode e) => e.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      hapticLevel: HapticLevel.values.firstWhere(
        (HapticLevel e) => e.name == json['hapticLevel'],
        orElse: () => HapticLevel.light,
      ),
      reminderHour: json['reminderHour'] as int? ?? 8,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
    );
  }
}
