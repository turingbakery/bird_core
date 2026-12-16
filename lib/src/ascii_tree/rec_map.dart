import 'package:path/path.dart';

/// A mutable, recursive map.
///
/// Can be used to model problems such as directory trees.
abstract class RecMap<K> {
  Map<K, RecMap<K>> get map;
}

abstract class RecAssocMapBase<VALUE, KEY> implements RecMap<KEY> {
  @override
  Map<KEY, RecAssocMap<VALUE, KEY>> get map;
}

abstract class RecAssocMap<VALUE, KEY> implements RecAssocMapBase<VALUE, KEY> {
  VALUE get value;

  @override
  Map<KEY, RecAssocMap<VALUE, KEY>> get map;
}

abstract class RecMaps {
  static RecMap<String> empty() => RecMapImpl._({});

  static RecAssocMapBase<K, String> filesToRecMapGeneral<K>(
    Iterable<K> files,
    String Function(K) toStr,
  ) {
    final root = RecAssocMapBaseImpl<K, String>._({});
    for (final file in files) {
      final path = toStr(file);
      RecAssocMapBase<K, String> directory = root;
      for (final part in split(path)) {
        directory = directory.map.putIfAbsent(part, () => RecAssocMapImpl<K, String>._(file, {}));
      }
    }
    return root;
  }

  static RecMap<String> filesToRecMap(
    Iterable<String> files,
    String? baseDir,
  ) {
    final root = RecMapImpl<String>._({});
    for (String file in files) {
      if (baseDir != null) {
        file = relative(file, from: baseDir);
      }
      RecMapImpl<String> directory = root;
      for (final part in split(file)) {
        directory = directory.map.putIfAbsent(part, () => RecMapImpl<String>._({}));
      }
    }
    return root;
  }

  static RecMap<String> buildFromRoot<T>(
    T root,
    String Function(T) value,
    Iterable<T> Function(T) children,
  ) {
    RecMapImpl<String> buildFrom(
      Iterable<T> roots,
    ) => //
        RecMapImpl._(
          Map.fromEntries(
            roots.map((k) => MapEntry(value(k), buildFrom(children(k)))),
          ),
        );
    return buildFrom([root]);
  }
}

class RecMapImpl<K> implements RecMap<K> {
  @override
  final Map<K, RecMapImpl<K>> map;

  RecMapImpl._(
    this.map,
  ); // Not const because map needs to be mutable.
}

class RecAssocMapImpl<K, V> implements RecAssocMap<K, V> {
  @override
  final K value;
  @override
  final Map<V, RecAssocMapImpl<K, V>> map;

  // Not const because map needs to be mutable.
  RecAssocMapImpl._(
    this.value,
    this.map,
  );
}

class RecAssocMapBaseImpl<K, V> implements RecAssocMapBase<K, V> {
  @override
  final Map<V, RecAssocMapImpl<K, V>> map;

  // Not const because map needs to be mutable.
  RecAssocMapBaseImpl._(
    this.map,
  );
}
