import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tactile_engine_forgotten_things/models/routine.dart';

class RoutineCard extends StatelessWidget {
  const RoutineCard({
    super.key,
    required this.routine,
    required this.onOpen,
    required this.onDelete,
  });

  final Routine routine;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final int checkedCount =
        routine.items.where((item) => item.isChecked).toList().length;
    final int total = routine.items.length;
    final double progress = total == 0 ? 0 : checkedCount / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    routine.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 8),
            Text('$checkedCount / $total completed'),
            if (routine.lastCompletedAt != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                'Last done: ${DateFormat.yMMMd().add_jm().format(routine.lastCompletedAt!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: onOpen,
              icon: const Icon(Icons.playlist_add_check),
              label: const Text('Open Routine'),
            ),
          ],
        ),
      ),
    );
  }
}
