enum ItemPriority { low, medium, high }

enum ProofType { image, video }

enum HapticLevel { off, light, heavy }

extension ItemPriorityLabel on ItemPriority {
  String get label {
    switch (this) {
      case ItemPriority.low:
        return 'Low';
      case ItemPriority.medium:
        return 'Medium';
      case ItemPriority.high:
        return 'High';
    }
  }
}

extension HapticLevelLabel on HapticLevel {
  String get label {
    switch (this) {
      case HapticLevel.off:
        return 'Off';
      case HapticLevel.light:
        return 'Light';
      case HapticLevel.heavy:
        return 'Heavy';
    }
  }
}
