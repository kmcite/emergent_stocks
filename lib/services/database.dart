import 'package:emergent_stocks/domain/models/dispense_record.dart';
import 'package:emergent_stocks/domain/models/emergent_stock.dart';
import 'package:emergent_stocks/utils/provider.dart';
import 'package:shared_database/shared_database.dart';

final databaseServiceProvider = provider((_) => DatabaseService());

/// Local source of truth backed by static [SharedDatabase].
class DatabaseService {
  static const stocksCollection = 'stocks';
  static const dispensesCollection = 'dispenses';

  late final Future<void> _ready = Future.wait([
    SharedDatabase.ensureCollection(stocksCollection),
    SharedDatabase.ensureCollection(dispensesCollection),
  ]);

  Future<String> putStock(EmergentStock stock) async {
    await _ready;
    final id = await SharedDatabase.put(
      stocksCollection,
      stock.toJson(),
      id: stock.id.isEmpty ? null : stock.id,
    );
    stock.id = id;
    return id;
  }

  Future<void> removeStock(String id) async {
    await _ready;
    await SharedDatabase.removeById(stocksCollection, id);
  }

  Stream<List<EmergentStock>> watchStocks() async* {
    await _ready;
    yield* SharedDatabase.watchCollection(stocksCollection).map(
      (records) => [
        for (final record in records)
          EmergentStock.fromJson(record.data, record.id),
      ],
    );
  }

  Future<String> putDispense(DispenseRecord record) async {
    await _ready;
    final id = await SharedDatabase.put(
      dispensesCollection,
      record.toJson(),
      id: record.id.isEmpty ? null : record.id,
    );
    record.id = id;
    return id;
  }

  Future<void> removeDispense(String id) async {
    await _ready;
    await SharedDatabase.removeById(dispensesCollection, id);
  }

  Stream<List<DispenseRecord>> watchDispenses() async* {
    await _ready;
    yield* SharedDatabase.watchCollection(dispensesCollection).map(
      (records) => [
        for (final record in records)
          DispenseRecord.fromJson(record.data, record.id),
      ],
    );
  }
}