import 'package:flutter/material.dart';
import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:tactile_engine_forgotten_things/models/checklist_item.dart';

class ItemEditorResult {
  const ItemEditorResult({
    required this.name,
    required this.category,
    required this.priority,
    required this.iconCodePoint,
  });

  final String name;
  final String category;
  final ItemPriority priority;
  final int iconCodePoint;
}

class ItemEditorScreen extends StatefulWidget {
  const ItemEditorScreen({
    super.key,
    this.item,
  });

  final ChecklistItem? item;

  @override
  State<ItemEditorScreen> createState() => _ItemEditorScreenState();
}

class _ItemEditorScreenState extends State<ItemEditorScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late ItemPriority _priority;
  late int _iconCodePoint;

  static const List<IconData> _iconOptions = <IconData>[
    Icons.key,
    Icons.account_balance_wallet,
    Icons.badge,
    Icons.medication,
    Icons.backpack,
    Icons.lock,
    Icons.phone_iphone,
    Icons.directions_car,
    Icons.laptop,
    Icons.sports_gymnastics,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _categoryController = TextEditingController(text: widget.item?.category ?? 'Essentials');
    _priority = widget.item?.priority ?? ItemPriority.medium;
    _iconCodePoint = widget.item?.iconCodePoint ?? Icons.key.codePoint;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.trim().isEmpty || _categoryController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and category are required.')),
      );
      return;
    }

    final ItemEditorResult result = ItemEditorResult(
      name: _nameController.text.trim(),
      category: _categoryController.text.trim(),
      priority: _priority,
      iconCodePoint: _iconCodePoint,
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Add Item' : 'Edit Item'),
        actions: <Widget>[
          IconButton(
            onPressed: _save,
            icon: const Icon(Icons.check),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Item name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _categoryController,
            decoration: const InputDecoration(labelText: 'Category'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ItemPriority>(
            value: _priority,
            decoration: const InputDecoration(labelText: 'Priority'),
            items: ItemPriority.values
                .map(
                  (ItemPriority level) => DropdownMenuItem<ItemPriority>(
                    value: level,
                    child: Text(level.label),
                  ),
                )
                .toList(),
            onChanged: (ItemPriority? value) {
              if (value == null) {
                return;
              }
              setState(() {
                _priority = value;
              });
            },
          ),
          const SizedBox(height: 16),
          Text('Icon', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _iconOptions.map((IconData icon) {
              final bool selected = icon.codePoint == _iconCodePoint;
              return ChoiceChip(
                selected: selected,
                label: Icon(icon),
                onSelected: (_) {
                  setState(() {
                    _iconCodePoint = icon.codePoint;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Item'),
          ),
        ],
      ),
    );
  }
}
