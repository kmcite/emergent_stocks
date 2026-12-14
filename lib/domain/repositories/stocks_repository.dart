import 'dart:async';
import 'dart:developer' show log;

import 'package:emergent_stocks/domain/models/emergent_stock.dart';
import 'package:emergent_stocks/services/database.dart';
import 'package:emergent_stocks/utils/collections.dart';
import 'package:emergent_stocks/utils/provider.dart';

final stocksRepositoryProvider = provider(
  (f) => StocksRepository(databaseServiceProvider(f)),
);

class StocksRepository {
  StocksRepository(this._db) {
    _db.watchStocks().listen(stocks.set);
  }

  final DatabaseService _db;

  final stocks = listSignal<EmergentStock>();

  Future<void> putStock(EmergentStock stock) => _save(stock);

  Future<void> updateStock(EmergentStock stock) => _save(stock);

  Future<void> _save(EmergentStock stock) async {
    try {
      await _db.putStock(stock);
      final list = stocks.toList();
      final index = list.indexWhere((s) => s.id == stock.id);
      if (index >= 0) {
        list[index] = stock;
      } else {
        list.add(stock);
      }
      stocks.set(list);
    } catch (e, st) {
      log('Failed to save stock: $e', name: 'StocksRepository', stackTrace: st);
    }
  }

  Future<void> removeStock(EmergentStock stock) async {
    try {
      await _db.removeStock(stock.id);
      stocks.set(
        stocks.toList()..removeWhere((s) => s.id == stock.id),
      );
    } catch (e, st) {
      log(
        'Failed to remove stock: $e',
        name: 'StocksRepository',
        stackTrace: st,
      );
    }
  }
}
