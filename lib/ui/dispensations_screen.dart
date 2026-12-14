import 'package:emergent_stocks/business/dispense_edit_manager.dart';
import 'package:emergent_stocks/domain/models/dispense_record.dart';
import 'package:emergent_stocks/domain/repositories/dispense_repository.dart';
import 'package:emergent_stocks/ui/delete_dispense_dialog.dart';
import 'package:emergent_stocks/ui/dispense_edit_dialog.dart';
import 'package:emergent_stocks/ui/theme/liquid_glass.dart';
import 'package:emergent_stocks/utils/core.dart';
import 'package:emergent_stocks/utils/navigation.dart';
import 'package:flutter/material.dart';

class DispensationsScreen extends SignalConsumer {
  const DispensationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dispense = dispenseRepositoryProvider(context);
    final colors = Theme.of(context).colorScheme;
    final records = dispense.all();

    return GlassScaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to dashboard',
          onPressed: () => router(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dispensations'),
            Text(
              'Full handout history',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
      body: records.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: GlassPanel(
                  padding: const EdgeInsets.all(28),
                  child: Text(
                    'No dispensations recorded yet.',
                    style: TextStyle(
                      color: colors.onSurface.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                for (final record in records)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _RecordTile(record: record),
                  ),
              ],
            ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record});

  final DispenseRecord record;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final when = DateTime.fromMillisecondsSinceEpoch(record.dispensedAtMs);
    final time =
        '${when.year}-${when.month.toString().padLeft(2, '0')}-${when.day.toString().padLeft(2, '0')} '
        '${when.hour.toString().padLeft(2, '0')}:${when.minute.toString().padLeft(2, '0')}';

    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  record.medicineName,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  '${record.quantity} → ${record.patientName}'
                  '${record.strength.isNotEmpty ? ' · ${record.strength}' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (record.notes.isNotEmpty)
                  Text(
                    record.notes,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.outline,
                    ),
                  ),
              ],
            ),
          ),
          Text(time, style: Theme.of(context).textTheme.labelSmall),
          IconButton(
            tooltip: 'Edit',
            onPressed: () {
              dispenseEditProvider(context).loadFrom(record);
              context.pushDialog(DispenseEditDialog(record: record));
            },
            icon: const Icon(Icons.edit_outlined, size: 20),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () =>
                context.pushDialog(DeleteDispenseDialog(record: record)),
            icon: Icon(Icons.delete_outline, size: 20, color: colors.error),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
