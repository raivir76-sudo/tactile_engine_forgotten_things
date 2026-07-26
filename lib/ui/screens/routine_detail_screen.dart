import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tactile_engine_forgotten_things/models/checklist_item.dart';
import 'package:tactile_engine_forgotten_things/models/routine.dart';
import 'package:tactile_engine_forgotten_things/providers/app_provider.dart';
import 'package:tactile_engine_forgotten_things/ui/screens/capture_proof_screen.dart';
import 'package:tactile_engine_forgotten_things/ui/screens/item_editor_screen.dart';
import 'package:tactile_engine_forgotten_things/ui/screens/proof_vault_screen.dart';
import 'package:tactile_engine_forgotten_things/ui/widgets/checklist_item_tile.dart';

class RoutineDetailScreen extends StatelessWidget {
  const RoutineDetailScreen({
    super.key,
    required this.routineId,
  });

  final String routineId;

  Future<void> _createItem(BuildContext context) async {
    final ItemEditorResult? result = await Navigator.of(context).push<ItemEditorResult>(
      MaterialPageRoute<ItemEditorResult>(
        builder: (_) => const ItemEditorScreen(),
      ),
    );

    if (result == null) {
      return;
    }

    await context.read<AppProvider>().addItem(
          routineId: routineId,
          name: result.name,
          category: result.category,
          priority: result.priority,
          iconCodePoint: result.iconCodePoint,
        );
  }

  Future<void> _editItem(
    BuildContext context,
    ChecklistItem item,
  ) async {
    final ItemEditorResult? result = await Navigator.of(context).push<ItemEditorResult>(
      MaterialPageRoute<ItemEditorResult>(
        builder: (_) => ItemEditorScreen(item: item),
      ),
    );

    if (result == null) {
      return;
    }

    await context.read<AppProvider>().updateItem(
          routineId: routineId,
          updated: item.copyWith(
            name: result.name,
            category: result.category,
            priority: result.priority,
            iconCodePoint: result.iconCodePoint,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final AppProvider provider = context.watch<AppProvider>();
    final Routine? routine = provider.getRoutineById(routineId);

    if (routine == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Routine')),
        body: const Center(child: Text('Routine not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(routine.name),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createItem(context),
        icon: const Icon(Icons.add),
        label: const Text('Item'),
      ),
      body: routine.items.isEmpty
          ? const Center(
              child: Text('No items yet. Add an item to start checking.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: routine.items.length,
              itemBuilder: (BuildContext context, int index) {
                final ChecklistItem item = routine.items[index];
                return Dismissible(
                  key: ValueKey<String>('${routine.id}_${item.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete_outline),
                  ),
                  onDismissed: (_) {
                    context.read<AppProvider>().deleteItem(
                          routineId: routine.id,
                          itemId: item.id,
                        );
                  },
                  child: ChecklistItemTile(
                    item: item,
                    onToggle: () {
                      context.read<AppProvider>().toggleItemChecked(
                            routineId: routine.id,
                            itemId: item.id,
                          );
                    },
                    onEdit: () => _editItem(context, item),
                    onCaptureProof: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CaptureProofScreen(
                            routineId: routine.id,
                            itemId: item.id,
                          ),
                        ),
                      );
                    },
                    onOpenProofs: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProofVaultScreen(
                            routineId: routine.id,
                            itemId: item.id,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
