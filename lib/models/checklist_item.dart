import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:tactile_engine_forgotten_things/models/proof_entry.dart';

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.name,
    required this.category,
    required this.priority,
    required this.iconCodePoint,
    this.isChecked = false,
    this.proofs = const <ProofEntry>[],
  });

  final String id;
  final String name;
  final String category;
  final ItemPriority priority;
  final int iconCodePoint;
  final bool isChecked;
  final List<ProofEntry> proofs;

  ChecklistItem copyWith({
    String? id,
    String? name,
    String? category,
    ItemPriority? priority,
    int? iconCodePoint,
    bool? isChecked,
    List<ProofEntry>? proofs,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      isChecked: isChecked ?? this.isChecked,
      proofs: proofs ?? this.proofs,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'category': category,
      'priority': priority.name,
      'iconCodePoint': iconCodePoint,
      'isChecked': isChecked,
      'proofs': proofs.map((ProofEntry e) => e.toJson()).toList(),
    };
  }

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawProofs = json['proofs'] as List<dynamic>? ?? <dynamic>[];
    return ChecklistItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      priority: ItemPriority.values.firstWhere(
        (ItemPriority e) => e.name == json['priority'],
        orElse: () => ItemPriority.medium,
      ),
      iconCodePoint: json['iconCodePoint'] as int,
      isChecked: json['isChecked'] as bool? ?? false,
      proofs: rawProofs
          .map((dynamic e) => ProofEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
