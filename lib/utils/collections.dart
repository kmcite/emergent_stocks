import 'dart:collection';

import 'core.dart';

class ListSignal<E> extends Signal<List<E>> with ListMixin<E> {
  ListSignal([List<E>? initial]) : super(initial ?? <E>[]);

  @override
  int get length => link(value.length);

  @override
  set length(int newValue) {
    if (value.length != newValue) {
      value.length = newValue;
      notifyListeners();
    }
  }

  @override
  E operator [](int index) => link(value[index]);

  @override
  void operator []=(int index, E newValue) {
    if (value[index] != newValue) {
      value[index] = newValue;
      notifyListeners();
    }
  }

  @override
  void add(E element) {
    value.add(element);
    notifyListeners();
  }

  @override
  void addAll(Iterable<E> iterable) {
    if (iterable.isNotEmpty) {
      value.addAll(iterable);
      notifyListeners();
    }
  }

  @override
  bool remove(Object? element) {
    final removed = value.remove(element);
    if (removed) {
      notifyListeners();
    }
    return removed;
  }

  @override
  void clear() {
    if (value.isNotEmpty) {
      value.clear();
      notifyListeners();
    }
  }
}

final listSignal = ListSignal.new;
