import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tactile_engine_forgotten_things/models/app_enums.dart';
import 'package:tactile_engine_forgotten_things/models/proof_entry.dart';

class ProofThumbnail extends StatelessWidget {
  const ProofThumbnail({
    super.key,
    required this.proof,
    required this.onTap,
  });

  final ProofEntry proof;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                child: Icon(
                  proof.type == ProofType.video
                      ? Icons.play_arrow_rounded
                      : Icons.image_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      proof.type == ProofType.video ? 'Video proof' : 'Photo proof',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(DateFormat.yMMMd().add_jm().format(proof.timestamp)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
