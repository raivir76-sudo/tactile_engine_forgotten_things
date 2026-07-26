import 'package:flutter/material.dart';
import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:tactile_engine_forgotten_things/models/checklist_item.dart';

class ChecklistItemTile extends StatelessWidget {
  const ChecklistItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onCaptureProof,
    required this.onOpenProofs,
  });

  final ChecklistItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onCaptureProof;
  final VoidCallback onOpenProofs;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(IconData(item.iconCodePoint, fontFamily: 'MaterialIcons')),
        title: Text(item.name),
        subtitle: Text('${item.category} • ${item.priority.label}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            IconButton(
              onPressed: onOpenProofs,
              icon: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  const Icon(Icons.verified_user_outlined),
                  if (item.proofs.isNotEmpty)
                    Positioned(
                      right: -8,
                      top: -6,
                      child: CircleAvatar(
                        radius: 8,
                        child: Text(
                          item.proofs.length.toString(),
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: onCaptureProof,
              icon: const Icon(Icons.videocam_outlined),
            ),
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            Checkbox(
              value: item.isChecked,
              onChanged: (_) => onToggle(),
            ),
          ],
        ),
      ),
    );
  }
}
