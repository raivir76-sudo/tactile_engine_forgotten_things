import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:tactile_engine_forgotten_things/models/app_settings.dart';
import 'package:tactile_engine_forgotten_things/models/checklist_item.dart';
import 'package:tactile_engine_forgotten_things/models/routine.dart';
import 'package:tactile_engine_forgotten_things/services/id_service.dart';

class StorageService {
  static const String _boxName = 'tactile_engine_box';
  static const String _routinesKey = 'routines_v1';
  static const String _settingsKey = 'settings_v1';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(_boxName);
  }

  Future<List<Routine>> loadRoutines() async {
    final Box<String> box = Hive.box<String>(_boxName);
    final String? raw = box.get(_routinesKey);
    if (raw == null || raw.isEmpty) {
      return _defaultRoutines();
    }

    final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((dynamic e) => Routine.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveRoutines(List<Routine> routines) async {
    final Box<String> box = Hive.box<String>(_boxName);
    final String encoded = jsonEncode(
      routines.map((Routine e) => e.toJson()).toList(),
    );
    await box.put(_routinesKey, encoded);
  }

  Future<AppSettings> loadSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return const AppSettings();
    }
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  List<Routine> _defaultRoutines() {
    return <Routine>[
      Routine(
        id: IdService.next(),
        name: 'Leaving Home',
        items: <ChecklistItem>[
          ChecklistItem(
            id: IdService.next(),
            name: 'Keys',
            category: 'Essentials',
            priority: ItemPriority.high,
            iconCodePoint: 0xe318,
          ),
          ChecklistItem(
            id: IdService.next(),
            name: 'Wallet',
            category: 'Essentials',
            priority: ItemPriority.high,
            iconCodePoint: 0xe59c,
          ),
          ChecklistItem(
            id: IdService.next(),
            name: 'Phone',
            category: 'Essentials',
            priority: ItemPriority.high,
            iconCodePoint: 0xe0b0,
          ),
        ],
      ),
      Routine(
        id: IdService.next(),
        name: 'Work Trip',
        items: <ChecklistItem>[
          ChecklistItem(
            id: IdService.next(),
            name: 'Passport',
            category: 'Travel',
            priority: ItemPriority.high,
            iconCodePoint: 0xe539,
          ),
          ChecklistItem(
            id: IdService.next(),
            name: 'Medication',
            category: 'Health',
            priority: ItemPriority.medium,
            iconCodePoint: 0xf48f,
          ),
        ],
      ),
    ];
  }
}
