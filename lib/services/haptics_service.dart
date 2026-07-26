import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:vibration/vibration.dart';

class HapticsService {
  Future<void> pulse(HapticLevel level) async {
    if (level == HapticLevel.off) {
      return;
    }

    final bool hasVibrator = await Vibration.hasVibrator() ?? false;
    if (!hasVibrator) {
      return;
    }

    switch (level) {
      case HapticLevel.off:
        return;
      case HapticLevel.light:
        await Vibration.vibrate(duration: 30, amplitude: 40);
        return;
      case HapticLevel.heavy:
        await Vibration.vibrate(duration: 65, amplitude: 180);
        return;
    }
  }
}
