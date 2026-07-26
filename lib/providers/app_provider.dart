import 'package:flutter/material.dart';
import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:tactile_engine_forgotten_things/models/app_settings.dart';
import 'package:tactile_engine_forgotten_things/models/checklist_item.dart';
import 'package:tactile_engine_forgotten_things/models/proof_entry.dart';
import 'package:tactile_engine_forgotten_things/models/routine.dart';
import 'package:tactile_engine_forgotten_things/services/haptics_service.dart';
import 'package:tactile_engine_forgotten_things/services/id_service.dart';
import 'package:tactile_engine_forgotten_things/services/notification_service.dart';
import 'package:tactile_engine_forgotten_things/services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  AppProvider({
    required StorageService storageService,
    required NotificationService notificationService,
    required HapticsService hapticsService,
  })  : _storageService = storageService,
        _notificationService = notificationService,
        _hapticsService = hapticsService;

  final StorageService _storageService;
  final NotificationService _notificationService;
  final HapticsService _hapticsService;

  bool _isLoading = true;
  List<Routine> _routines = <Routine>[];
  AppSettings _settings = const AppSettings();

  bool get isLoading => _isLoading;
  List<Routine> get routines => _routines;
  AppSettings get settings => _settings;

  Routine? getRoutineById(String routineId) {
    for (final Routine routine in _routines) {
      if (routine.id == routineId) {
        return routine;
      }
    }
    return null;
  }

  ChecklistItem? getItemById({
    required String routineId,
    required String itemId,
  }) {
    final Routine? routine = getRoutineById(routineId);
    if (routine == null) {
      return null;
    }

    for (final ChecklistItem item in routine.items) {
      if (item.id == itemId) {
        return item;
      }
    }
    return null;
  }

  Future<void> initialize() async {
    await _storageService.init();
    _settings = await _storageService.loadSettings();
    _routines = await _storageService.loadRoutines();
    await _notificationService.init();
    await _notificationService.scheduleDailyReminder(
      hour: _settings.reminderHour,
      minute: _settings.reminderMinute,
    );
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addRoutine(String name) async {
    _routines = <Routine>[
      ..._routines,
      Routine(id: IdService.next(), name: name.trim(), items: const <ChecklistItem>[]),
    ];
    await _persistRoutines();
  }

  Future<void> deleteRoutine(String routineId) async {
    _routines = _routines.where((Routine r) => r.id != routineId).toList();
    await _persistRoutines();
  }

  Future<void> addItem({
    required String routineId,
    required String name,
    required String category,
    required ItemPriority priority,
    required int iconCodePoint,
  }) async {
    _routines = _routines.map((Routine routine) {
      if (routine.id != routineId) {
        return routine;
      }

      return routine.copyWith(
        items: <ChecklistItem>[
          ...routine.items,
          ChecklistItem(
            id: IdService.next(),
            name: name.trim(),
            category: category.trim(),
            priority: priority,
            iconCodePoint: iconCodePoint,
          ),
        ],
      );
    }).toList();

    await _persistRoutines();
  }

  Future<void> updateItem({
    required String routineId,
    required ChecklistItem updated,
  }) async {
    _routines = _routines.map((Routine routine) {
      if (routine.id != routineId) {
        return routine;
      }

      final List<ChecklistItem> updatedItems = routine.items
          .map((ChecklistItem item) => item.id == updated.id ? updated : item)
          .toList();
      return routine.copyWith(items: updatedItems);
    }).toList();

    await _persistRoutines();
  }

  Future<void> deleteItem({
    required String routineId,
    required String itemId,
  }) async {
    _routines = _routines.map((Routine routine) {
      if (routine.id != routineId) {
        return routine;
      }
      return routine.copyWith(
        items: routine.items.where((ChecklistItem i) => i.id != itemId).toList(),
      );
    }).toList();

    await _persistRoutines();
  }

  Future<void> toggleItemChecked({
    required String routineId,
    required String itemId,
  }) async {
    _routines = _routines.map((Routine routine) {
      if (routine.id != routineId) {
        return routine;
      }

      final List<ChecklistItem> updatedItems = routine.items.map((ChecklistItem item) {
        if (item.id != itemId) {
          return item;
        }
        return item.copyWith(isChecked: !item.isChecked);
      }).toList();

      final bool allChecked =
          updatedItems.isNotEmpty && updatedItems.every((ChecklistItem i) => i.isChecked);

      return routine.copyWith(
        items: updatedItems,
        lastCompletedAt: allChecked ? DateTime.now() : routine.lastCompletedAt,
      );
    }).toList();

    await _hapticsService.pulse(_settings.hapticLevel);
    await _persistRoutines();
  }

  Future<void> attachProof({
    required String routineId,
    required String itemId,
    required String filePath,
    required ProofType type,
  }) async {
    _routines = _routines.map((Routine routine) {
      if (routine.id != routineId) {
        return routine;
      }

      final List<ChecklistItem> updatedItems = routine.items.map((ChecklistItem item) {
        if (item.id != itemId) {
          return item;
        }

        final ProofEntry entry = ProofEntry(
          id: IdService.next(),
          filePath: filePath,
          type: type,
          timestamp: DateTime.now(),
        );

        return item.copyWith(proofs: <ProofEntry>[entry, ...item.proofs]);
      }).toList();

      return routine.copyWith(items: updatedItems);
    }).toList();

    await _hapticsService.pulse(_settings.hapticLevel);
    await _persistRoutines();
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> updateHapticLevel(HapticLevel level) async {
    _settings = _settings.copyWith(hapticLevel: level);
    await _storageService.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> updateReminderTime({
    required int hour,
    required int minute,
  }) async {
    _settings = _settings.copyWith(reminderHour: hour, reminderMinute: minute);
    await _storageService.saveSettings(_settings);
    await _notificationService.scheduleDailyReminder(hour: hour, minute: minute);
    notifyListeners();
  }

  Future<void> _persistRoutines() async {
    await _storageService.saveRoutines(_routines);
    notifyListeners();
  }
}
