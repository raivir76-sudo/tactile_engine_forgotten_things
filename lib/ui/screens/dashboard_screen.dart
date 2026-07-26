import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tactile_engine_forgotten_things/providers/app_provider.dart';
import 'package:tactile_engine_forgotten_things/ui/screens/routine_detail_screen.dart';
import 'package:tactile_engine_forgotten_things/ui/widgets/routine_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _createRoutine(BuildContext context) async {
    final TextEditingController controller = TextEditingController();

    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('New Routine'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'e.g. Leaving Home',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (name == null || name.isEmpty) {
      return;
    }

    await context.read<AppProvider>().addRoutine(name);
  }

  @override
  Widget build(BuildContext context) {
    final AppProvider provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tactile Engine'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createRoutine(context),
        icon: const Icon(Icons.add),
        label: const Text('Routine'),
      ),
      body: provider.routines.isEmpty
          ? const Center(
              child: Text('No routines yet. Create your first routine.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.routines.length,
              itemBuilder: (BuildContext context, int index) {
                final routine = provider.routines[index];
                return RoutineCard(
                  routine: routine,
                  onDelete: () => context.read<AppProvider>().deleteRoutine(routine.id),
                  onOpen: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RoutineDetailScreen(routineId: routine.id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
