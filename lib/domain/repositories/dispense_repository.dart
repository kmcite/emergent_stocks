import 'dart:async';
import 'dart:developer' show log;

import 'package:emergent_stocks/domain/models/dispense_record.dart';
import 'package:emergent_stocks/domain/models/emergent_stock.dart';
import 'package:emergent_stocks/domain/repositories/stocks_repository.dart';
import 'package:emergent_stocks/services/database.dart';
import 'package:emergent_stocks/utils/collections.dart';
import 'package:emergent_stocks/utils/provider.dart';

final dispenseRepositoryProvider = provider(
  (f) =>
      DispenseRepository(databaseServiceProvider(f), stocksRepositoryProvider(f)),
);

class DispenseRepository {
  DispenseRepository(this._db, this._stocks) {
    _db.watchDispenses().listen(records.set);
  }

  final DatabaseService _db;
  final StocksRepository _stocks;

  final records = listSignal<DispenseRecord>();

  Future<String?> dispense({
    required EmergentStock stock,
    required String patientName,
    required int quantity,
    String notes = '',
  }) async {
    final patient = patientName.trim();
    if (patient.isEmpty) return 'Enter a patient name or identifier.';
    if (quantity <= 0) return 'Quantity must be at least 1.';
    if (stock.count < quantity) {
      return 'Not enough in stock (${stock.count} available).';
    }

    stock.count -= quantity;
    await _stocks.updateStock(stock);

    final record = DispenseRecord()
      ..stockId = stock.id
      ..medicineName = stock.name
      ..strength = stock.strength
      ..patientName = patient
      ..quantity = quantity
      ..notes = notes.trim()
      ..dispensedAtMs = DateTime.now().millisecondsSinceEpoch;

    try {
      await _db.putDispense(record);
      records.set([record, ...records]);
    } catch (e, st) {
      log(
        'Failed to save dispense: $e',
        name: 'DispenseRepository',
        stackTrace: st,
      );
      return 'Could not save the dispense record.';
    }

    return null;
  }

  /// The stock this record was dispensed from, if it still exists.
  EmergentStock? stockFor(DispenseRecord record) {
    for (final s in _stocks.stocks) {
      if (s.id == record.stockId) return s;
    }
    return null;
  }

  /// Edits a record in place; adjusts the linked stock's count by the
  /// quantity delta. Returns an error message, or null on success.
  Future<String?> updateDispense(
    DispenseRecord record, {
    required String patientName,
    required int quantity,
    required String notes,
    required int dispensedAtMs,
  }) async {
    final patient = patientName.trim();
    if (patient.isEmpty) return 'Enter a patient name or identifier.';
    if (quantity <= 0) return 'Quantity must be at least 1.';

    final stock = stockFor(record);
    final delta = quantity - record.quantity;
    if (stock != null && delta > stock.count) {
      return 'Not enough in stock (${stock.count} available).';
    }

    if (stock != null && delta != 0) {
      stock.count -= delta;
      await _stocks.updateStock(stock);
    }

    record
      ..patientName = patient
      ..quantity = quantity
      ..notes = notes.trim()
      ..dispensedAtMs = dispensedAtMs;

    try {
      await _db.putDispense(record);
      _replaceRecord(record);
    } catch (e, st) {
      log(
        'Failed to update dispense: $e',
        name: 'DispenseRepository',
        stackTrace: st,
      );
      return 'Could not save the dispense record.';
    }
    return null;
  }

  /// Deletes a record and returns its units to the linked stock, if present.
  Future<String?> removeDispense(DispenseRecord record) async {
    final stock = stockFor(record);
    if (stock != null) {
      stock.count += record.quantity;
      await _stocks.updateStock(stock);
    }

    try {
      await _db.removeDispense(record.id);
      records.set(records.toList()..removeWhere((r) => r.id == record.id));
    } catch (e, st) {
      log(
        'Failed to delete dispense: $e',
        name: 'DispenseRepository',
        stackTrace: st,
      );
      return 'Could not delete the dispense record.';
    }
    return null;
  }

  void _replaceRecord(DispenseRecord record) {
    final list = records.toList();
    final index = list.indexWhere((r) => r.id == record.id);
    if (index >= 0) list[index] = record;
    records.set(list);
  }

  /// All records, newest first.
  List<DispenseRecord> all() {
    final copy = records.toList()
      ..sort((a, b) => b.dispensedAtMs.compareTo(a.dispensedAtMs));
    return copy;
  }

  int totalDispensedSince(int sinceMs) {
    var total = 0;
    for (final r in records) {
      if (r.dispensedAtMs >= sinceMs) total += r.quantity;
    }
    return total;
  }

  List<DispenseRecord> recent({int limit = 12}) {
    final copy = all();
    if (copy.length <= limit) return copy;
    return copy.sublist(0, limit);
  }
}
