import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:tactile_engine_forgotten_things/providers/app_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickReminderTime(BuildContext context) async {
    final AppProvider provider = context.read<AppProvider>();
    final TimeOfDay initial = TimeOfDay(
      hour: provider.settings.reminderHour,
      minute: provider.settings.reminderMinute,
    );

    final TimeOfDay? selected = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (selected == null) {
      return;
    }

    await provider.updateReminderTime(
      hour: selected.hour,
      minute: selected.minute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppProvider provider = context.watch<AppProvider>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: const <ButtonSegment<ThemeMode>>[
            ButtonSegment<ThemeMode>(value: ThemeMode.light, label: Text('Light')),
            ButtonSegment<ThemeMode>(value: ThemeMode.dark, label: Text('Dark')),
            ButtonSegment<ThemeMode>(value: ThemeMode.system, label: Text('System')),
          ],
          selected: <ThemeMode>{provider.settings.themeMode},
          onSelectionChanged: (Set<ThemeMode> selection) {
            provider.updateThemeMode(selection.first);
          },
        ),
        const SizedBox(height: 24),
        Text('Haptics', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        DropdownButtonFormField<HapticLevel>(
          value: provider.settings.hapticLevel,
          decoration: const InputDecoration(labelText: 'Feedback intensity'),
          items: HapticLevel.values
              .map(
                (HapticLevel value) => DropdownMenuItem<HapticLevel>(
                  value: value,
                  child: Text(value.label),
                ),
              )
              .toList(),
          onChanged: (HapticLevel? value) {
            if (value == null) {
              return;
            }
            provider.updateHapticLevel(value);
          },
        ),
        const SizedBox(height: 24),
        Text('Reminders', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.alarm),
          title: const Text('Daily checklist reminder'),
          subtitle: Text(
            '${provider.settings.reminderHour.toString().padLeft(2, '0')}:${provider.settings.reminderMinute.toString().padLeft(2, '0')}',
          ),
          trailing: OutlinedButton(
            onPressed: () => _pickReminderTime(context),
            child: const Text('Change'),
          ),
        ),
      ],
    );
  }
}
