import 'package:emergent_stocks/domain/models/dispense_record.dart';
import 'package:emergent_stocks/domain/repositories/dispense_repository.dart';
import 'package:emergent_stocks/ui/theme/liquid_glass.dart';
import 'package:emergent_stocks/utils/core.dart';
import 'package:emergent_stocks/utils/navigation.dart';
import 'package:flutter/material.dart';

class DeleteDispenseDialog extends SignalConsumer {
  const DeleteDispenseDialog({super.key, required this.record});

  final DispenseRecord record;

  @override
  Widget build(BuildContext context) {
    final dispense = dispenseRepositoryProvider(context);
    final colors = Theme.of(context).colorScheme;
    final stock = dispense.stockFor(record);

    return GlassDialogShell(
      title: 'Delete dispensation?',
      leading: Icon(Icons.delete_outline, color: colors.error),
      onClose: context.pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            '${record.quantity} × ${record.medicineName} → ${record.patientName} '
            'will be removed from the history.'
            '${stock != null ? ' ${record.quantity} units will be added back to stock.' : ''}',
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: context.pop, child: const Text('Keep')),
              const SizedBox(width: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.error.withValues(alpha: 0.85),
                ),
                onPressed: () async {
                  final err = await dispense.removeDispense(record);
                  if (!context.mounted) return;
                  if (err != null) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(err)));
                    return;
                  }
                  context.pop();
                },
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
