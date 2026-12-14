import 'package:emergent_stocks/domain/models/dispense_record.dart';
import 'package:emergent_stocks/domain/repositories/dispense_repository.dart';
import 'package:emergent_stocks/utils/core.dart';
import 'package:emergent_stocks/utils/provider.dart';

final dispenseEditProvider = provider(
  (f) => DispenseEditManager(dispenseRepositoryProvider(f)),
);

class DispenseEditManager(
  final DispenseRepository dispense,
) {
  final recordId = nullSignal<String>(name: 'dispenseEditId');
  final patientName = signal('');
  final quantity = signal('');
  final notes = signal('');
  final dispensedAtMs = signal(0);

  DispenseRecord? get record {
    final id = recordId();
    if (id == null) return null;
    for (final r in dispense.records) {
      if (r.id == id) return r;
    }
    return null;
  }

  void loadFrom(DispenseRecord r) {
    if (recordId() == r.id) return;
    recordId.set(r.id);
    patientName.set(r.patientName);
    quantity.set(r.quantity.toString());
    notes.set(r.notes);
    dispensedAtMs.set(r.dispensedAtMs);
  }

  int? get parsedQuantity {
    final n = int.tryParse(quantity().trim());
    if (n == null || n <= 0) return null;
    return n;
  }

  String? get quantityError {
    if (quantity().trim().isEmpty) return null;
    if (parsedQuantity == null) return 'Enter a whole number greater than 0';
    final r = record;
    if (r == null) return null;
    final stock = dispense.stockFor(r);
    if (stock != null) {
      final max = stock.count + r.quantity;
      if (parsedQuantity! > max) return 'Only $max available';
    }
    return null;
  }

  bool get isValid =>
      recordId() != null &&
      patientName().trim().isNotEmpty &&
      parsedQuantity != null &&
      quantityError == null;

  Future<String?> save({void Function()? onSaved}) async {
    final r = record;
    if (r == null || !isValid) return 'This record is no longer available.';

    final error = await dispense.updateDispense(
      r,
      patientName: patientName(),
      quantity: parsedQuantity!,
      notes: notes(),
      dispensedAtMs: dispensedAtMs(),
    );
    if (error != null) return error;

    recordId.set(null);
    onSaved?.call();
    return null;
  }

  void discard({void Function()? onDiscarded}) {
    recordId.set(null);
    onDiscarded?.call();
  }
}
