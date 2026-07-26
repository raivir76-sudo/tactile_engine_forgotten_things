import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:flutter/services.dart';

class HapticsService {
  Future<void> pulse(HapticLevel level) async {
    if (level == HapticLevel.off) {
      return;
    }

    switch (level) {
      case HapticLevel.off:
        return;
      case HapticLevel.light:
        await HapticFeedback.lightImpact();
        return;
      case HapticLevel.heavy:
        await HapticFeedback.heavyImpact();
        return;
    }
  }
}
