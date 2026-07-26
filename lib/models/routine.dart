import 'package:tactile_engine_forgotten_things/models/checklist_item.dart';

class Routine {
  const Routine({
    required this.id,
    required this.name,
    this.items = const <ChecklistItem>[],
    this.lastCompletedAt,
  });

  final String id;
  final String name;
  final List<ChecklistItem> items;
  final DateTime? lastCompletedAt;

  Routine copyWith({
    String? id,
    String? name,
    List<ChecklistItem>? items,
    DateTime? lastCompletedAt,
  }) {
    return Routine(
      id: id ?? this.id,
      name: name ?? this.name,
      items: items ?? this.items,
      lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'items': items.map((ChecklistItem e) => e.toJson()).toList(),
      'lastCompletedAt': lastCompletedAt?.toIso8601String(),
    };
  }

  factory Routine.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems = json['items'] as List<dynamic>? ?? <dynamic>[];
    return Routine(
      id: json['id'] as String,
      name: json['name'] as String,
      items: rawItems
          .map((dynamic e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastCompletedAt: json['lastCompletedAt'] == null
          ? null
          : DateTime.parse(json['lastCompletedAt'] as String),
    );
  }
}
