import 'package:emergent_stocks/domain/models/emergent_stock.dart';
import 'package:emergent_stocks/domain/repositories/dispense_repository.dart';
import 'package:emergent_stocks/domain/repositories/stocks_repository.dart';
import 'package:emergent_stocks/utils/core.dart';
import 'package:emergent_stocks/utils/provider.dart';

final dispenseFormProvider = provider(
  (f) => DispenseFormManager(
    stocksRepositoryProvider(f),
    dispenseRepositoryProvider(f),
  ),
);

class DispenseFormManager(
  final StocksRepository stocks,
  final DispenseRepository dispense,
) {
  final selectedStockId = signal<String?>(null);
  final patientName = signal('');
  final quantity = signal('1');
  final notes = signal('');

  EmergentStock? get selectedStock {
    final id = selectedStockId();
    if (id == null) return null;
    for (final s in stocks.stocks) {
      if (s.id == id) return s;
    }
    return null;
  }

  int? get parsedQuantity {
    final n = int.tryParse(quantity().trim());
    if (n == null || n <= 0) return null;
    return n;
  }

  String? get quantityError {
    if (quantity().trim().isEmpty) return null;
    if (parsedQuantity == null) return 'Enter a whole number greater than 0';
    final stock = selectedStock;
    if (stock != null && parsedQuantity! > stock.count) {
      return 'Only ${stock.count} available';
    }
    return null;
  }

  bool get isValid =>
      selectedStockId() != null &&
      patientName().trim().isNotEmpty &&
      parsedQuantity != null &&
      quantityError == null;

  Future<String?> submit({void Function()? onDone}) async {
    final stock = selectedStock;
    if (stock == null || !isValid) return 'Complete all required fields.';

    final error = await dispense.dispense(
      stock: stock,
      patientName: patientName(),
      quantity: parsedQuantity!,
      notes: notes(),
    );
    if (error != null) return error;

    clear(onCleared: onDone);
    return null;
  }

  void clear({void Function()? onCleared, String? preselectStockId}) {
    patientName.state = '';
    quantity.state = '1';
    notes.state = '';
    selectedStockId.set(preselectStockId);
    onCleared?.call();
  }

  void ensurePreselect(String stockId) {
    if (selectedStockId() == stockId) return;
    selectedStockId.set(stockId);
  }
}
