import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tactile_engine_forgotten_things/models/checklist_item.dart';
import 'package:tactile_engine_forgotten_things/models/proof_entry.dart';
import 'package:tactile_engine_forgotten_things/providers/app_provider.dart';
import 'package:tactile_engine_forgotten_things/ui/screens/proof_viewer_screen.dart';
import 'package:tactile_engine_forgotten_things/ui/widgets/proof_thumbnail.dart';

class ProofVaultScreen extends StatelessWidget {
  const ProofVaultScreen({
    super.key,
    required this.routineId,
    required this.itemId,
  });

  final String routineId;
  final String itemId;

  @override
  Widget build(BuildContext context) {
    final AppProvider provider = context.watch<AppProvider>();
    final ChecklistItem? item = provider.getItemById(
      routineId: routineId,
      itemId: itemId,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(item == null ? 'Proof Vault' : '${item.name} Proof Vault'),
      ),
      body: item == null
          ? const Center(child: Text('Item not found.'))
          : item.proofs.isEmpty
              ? const Center(
                  child: Text('No proof yet. Capture a photo or video proof first.'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: item.proofs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final ProofEntry proof = item.proofs[index];
                    return ProofThumbnail(
                      proof: proof,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProofViewerScreen(proof: proof),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
