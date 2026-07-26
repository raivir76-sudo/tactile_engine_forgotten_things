import 'package:tactile_engine_forgotten_things/models/app_enums.dart';

class ProofEntry {
  const ProofEntry({
    required this.id,
    required this.filePath,
    required this.type,
    required this.timestamp,
  });

  final String id;
  final String filePath;
  final ProofType type;
  final DateTime timestamp;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'filePath': filePath,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ProofEntry.fromJson(Map<String, dynamic> json) {
    return ProofEntry(
      id: json['id'] as String,
      filePath: json['filePath'] as String,
      type: ProofType.values.firstWhere(
        (ProofType e) => e.name == json['type'],
        orElse: () => ProofType.image,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
