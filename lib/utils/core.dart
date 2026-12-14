import 'package:flutter/widgets.dart';

// The reactive core: every value is a Source, everything that reacts is a
// ConsumerMixin.
//
// Versions: one global clock stamps every change. A source's version only
// moves when its value actually changed (a Signal skips equal writes), and a
// consumer remembers the version of each source it read. That is how a
// consumer answers "did anything I care about move?" — and why an effect, or
// a widget, is not woken when a value recomputed to an equal result.
//
// Equality: `==` by default. Pass `equals` when a signal holds a rebuilt
// collection on every write (`setEquals`, `listEquals`, `mapEquals` from
// foundation), and an equal write keeps the old version.
//
// Name: Source.name is optional and only used for debugging, which is why it
// shows up in toString and in error messages.

/// Monotonic clock shared by every [Source].
int globalVersion = 0;

/// Consumers currently collecting dependencies, innermost last.
final globalConsumers = <ConsumerMixin>[];

/// A consumer driven by a plain callback, for listeners that do not read
/// through the graph (the router subscribes to its page stack this way).
class Consumer(
  @override final void Function() onNotify,
) with ConsumerMixin;

/// Runs [track] as [consumer], recording every [Source] it reads.
///
/// The dependency set is rebuilt on each run: sources that are no longer read
/// lose their edge and their recorded version.
T track<T>(ConsumerMixin consumer, T Function() track) {
  final previous = consumer.sources.toSet();
  consumer.sources.clear();
  globalConsumers.add(consumer);
  try {
    return track();
  } finally {
    globalConsumers.removeLast();
    for (final source in previous) {
      if (!consumer.sources.contains(source)) {
        source.consumers.remove(consumer);
        consumer.versions.remove(source);
      }
    }
  }
}

/// Something that reads [Source]s and is told when they change.
mixin ConsumerMixin {
  /// Sources read during the last run.
  final sources = <Source>{};

  /// Version each source had when it was last read.
  final versions = <Source, int>{};

  /// Called when a source changed.
  VoidCallback get onNotify;

  /// Drops every dependency, so nothing keeps notifying this consumer.
  void dispose() {
    for (final source in sources) {
      source.consumers.remove(this);
    }
    sources.clear();
    versions.clear();
  }

  /// Reports whether any observed source moved past the recorded version.
  bool get hasChanged {
    if (versions.isEmpty) return true;
    for (final entry in versions.entries) {
      final source = entry.key;
      source.refresh();
      if (source.version != entry.value) return true;
    }
    return false;
  }
}

/// A readable node of the graph.
class Source {
  Source({this.name});

  /// Optional label used by [toString] and in error messages.
  final String? name;

  final consumers = <ConsumerMixin>{};

  /// Version of the last change. Equal versions mean nothing moved.
  int version = ++globalVersion;

  /// Records the read, then hands [payload] back untouched.
  ///
  /// This is the only place an edge is created, so reactive collection
  /// accessors read by wrapping their result: `link(items[i])`.
  T link<T>(T payload) {
    final active = globalConsumers.lastOrNull;
    if (active != null) {
      active.sources.add(this);
      consumers.add(active);
      active.versions[this] = version;
    }
    return payload;
  }

  /// Brings this source up to date before a version comparison. Pushed sources
  /// are always current; override to pull lazily-evaluated values forward.
  void refresh() {}

  /// Publishes a change: stamps a new version and notifies every consumer.
  void notifyListeners() {
    version = ++globalVersion;
    for (final consumer in consumers.toList()) {
      consumer.onNotify();
    }
  }

  /// Subscribes [consumer] without reading anything, so it hears every change.
  VoidCallback subscribe(ConsumerMixin consumer) {
    consumers.add(consumer);
    return () => consumers.remove(consumer);
  }

  @override
  String toString() => name == null ? '$runtimeType' : '$runtimeType($name)';
}

// ─── Primitives ─────────────────────────────────────────────────────────

/// Compares the previous and the next value of a [Signal].
///
/// The default is `==`; pass something looser when the value is rebuilt every
/// time, e.g. `equals: setEquals` for a signal that holds a fresh set.
typedef Equality<T> = bool Function(T previous, T next);

bool _same<T>(T previous, T next) => previous == next;

/// A writable cell.
class Signal<T> extends Source {
  Signal(this._value, {super.name, Equality<T>? equals})
    : _equals = equals ?? _same;

  final Equality<T> _equals;

  T _value;

  T get value => link(_value);

  set value(T newValue) {
    // Equality gate: a write the cell already holds must not invalidate the
    // graph, so a no-op assignment wakes nobody.
    if (_equals(_value, newValue)) return;
    _value = newValue;
    notifyListeners();
  }

  /// Alias for [value], for call sites that read more naturally as state.
  T get state => value;
  set state(T newValue) => value = newValue;

  /// Reads the value and optionally transforms it: `count()` or
  /// `count((current) => current + 1)`.
  T call([T Function(T current)? update]) {
    if (update != null) {
      value = update(value);
    }
    return value;
  }

  void set(T newValue) => value = newValue;
}

// ─── Factories ──────────────────────────────────────────────────────────

Signal<T> signal<T>(T initialValue, {String? name, Equality<T>? equals}) =>
    Signal<T>(initialValue, name: name, equals: equals);

Signal<T?> nullSignal<T>({String? name, Equality<T?>? equals}) =>
    Signal<T?>(null, name: name, equals: equals);

// ─── Widget Consumer ────────────────────────────────────────────────────

/// A [StatelessWidget] whose [build] collects dependencies and rebuilds when
/// they move.
///
/// Only reads made while [build] runs are observed. Lazy children — a
/// `ListView`'s `itemBuilder`, a `FutureBuilder`'s callbacks — run after the
/// build returns, with nothing tracking, so a signal read there is never
/// attributed to an element and nothing would ever rebuild. Read the signal in
/// [build] instead and pass the value down.
abstract class SignalConsumer extends StatelessWidget {
  const SignalConsumer({super.key});

  @override
  Widget build(BuildContext context);

  @override
  StatelessElement createElement() => SignalElement(this);
}

class SignalElement extends StatelessElement with ConsumerMixin {
  SignalElement(super.widget);

  @override
  Widget build() => track(this, super.build);

  @override
  void unmount() {
    dispose();
    super.unmount();
  }

  /// Rebuilds only when a source this element read actually moved. A signal
  /// write that lands on an equal value keeps its version, so the element is
  /// left alone.
  @override
  VoidCallback get onNotify => () {
    if (hasChanged) markNeedsBuild();
  };
}
