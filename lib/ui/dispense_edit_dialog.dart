import 'package:emergent_stocks/business/dispense_edit_manager.dart';
import 'package:emergent_stocks/domain/models/dispense_record.dart';
import 'package:emergent_stocks/ui/theme/liquid_glass.dart';
import 'package:emergent_stocks/utils/core.dart';
import 'package:emergent_stocks/utils/navigation.dart';
import 'package:flutter/material.dart';

class DispenseEditDialog extends SignalConsumer {
  const DispenseEditDialog({super.key, required this.record});

  final DispenseRecord record;

  @override
  Widget build(BuildContext context) {
    final edit = dispenseEditProvider(context);
    edit.loadFrom(record);

    final current = edit.record;
    if (current == null) {
      return GlassDialogShell(
        title: 'Not found',
        onClose: context.pop,
        child: Column(
          spacing: 12,
          children: [
            const Text('This dispense record is no longer available.'),
            FilledButton(onPressed: context.pop, child: const Text('Close')),
          ],
        ),
      );
    }

    final when = DateTime.fromMillisecondsSinceEpoch(edit.dispensedAtMs());
    final dateLabel =
        '${when.year}-${when.month.toString().padLeft(2, '0')}-${when.day.toString().padLeft(2, '0')}';

    return GlassDialogShell(
      title: 'Edit dispensation',
      leading: const Icon(Icons.edit_calendar_outlined, size: 28),
      onClose: () => edit.discard(onDiscarded: context.pop),
      child: Column(
        key: ValueKey(current.id),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          GlassTile(
            leading: const Icon(Icons.medication_outlined),
            title: Text(current.medicineName),
            subtitle: current.strength.isEmpty ? null : Text(current.strength),
          ),
          TextFormField(
            initialValue: edit.patientName(),
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Patient name / ID *',
              prefixIcon: Icon(Icons.person_outline),
            ),
            onChanged: edit.patientName.set,
          ),
          TextFormField(
            initialValue: edit.quantity(),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Quantity dispensed *',
              prefixIcon: const Icon(Icons.exposure_outlined),
              errorText: edit.quantityError,
            ),
            onChanged: edit.quantity.set,
          ),
          GlassTile(
            leading: const Icon(Icons.event_outlined),
            title: Text(dateLabel),
            subtitle: const Text('Tap to change the date'),
            onTap: () async {
              final now = DateTime.now();
              final current = DateTime.fromMillisecondsSinceEpoch(
                edit.dispensedAtMs(),
              );
              final picked = await showGlassDatePicker(
                context,
                initialDate: current,
                firstDate: now.subtract(const Duration(days: 365 * 5)),
                lastDate: now.add(const Duration(days: 1)),
                helpText: 'Select dispensation date',
              );
              if (picked == null) return;
              edit.dispensedAtMs.set(
                DateTime(
                  picked.year,
                  picked.month,
                  picked.day,
                  current.hour,
                  current.minute,
                ).millisecondsSinceEpoch,
              );
            },
          ),
          TextFormField(
            initialValue: edit.notes(),
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes',
              prefixIcon: Icon(Icons.notes_outlined),
            ),
            onChanged: edit.notes.set,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => edit.discard(onDiscarded: context.pop),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: edit.isValid
                    ? () async {
                        final err = await edit.save(onSaved: context.pop);
                        if (err != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(err)),
                          );
                        }
                      }
                    : null,
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
