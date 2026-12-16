import 'character_set.dart';
import 'rec_map.dart';

// region public
AsciiTreeImpl ascii_tree_custom({
  required bool showAllChildren,
  required bool sortTreeResults,
  required AsciiTreeCharacterSet characterSet,
}) {
  return AsciiTreeImpl._(
    show_all_children: showAllChildren,
    sort_tree_results: sortTreeResults,
    character_set: characterSet,
  );
}

AsciiTreeImpl ascii_tree_directory_tree() {
  return const AsciiTreeImpl._(
    show_all_children: false,
    sort_tree_results: true,
    character_set: AsciiTreeCharacterSetAscii,
  );
}

AsciiTreeImpl ascii_tree_raw() {
  return const AsciiTreeImpl._(
    show_all_children: true,
    sort_tree_results: false,
    character_set: AsciiTreeCharacterSetBar,
  );
}

Treenode tn(
  String value, [
  List<Treenode> c = const [],
]) => Treenode(
  value: value,
  children: c,
);

class Treenode {
  final String value;
  final List<Treenode> children;

  const Treenode({
    required this.value,
    this.children = const [],
  });
}

Iterable<String> ascii_tree({
  required Treenode node,
  AsciiTreeCharacterSet character_set = AsciiTreeCharacterSetCondensedAscii,
}) {
  return ascii_tree_general<Treenode>(
    node: node,
    str: (a) => a.value,
    children: (a) => a.children,
    characterSet: character_set,
  );
}

// TODO • maybe the ascii tree use case can be implemented with pretty printers once they understand more.
// TODO   if that's the case, migrate to pretty printers.
// TODO • have a PrettyTree?
// TODO • it would be nice if each entry could know the max width of the whole tree.
// TODO • Have one that tracks cycles.
Iterable<String> ascii_tree_general<N>({
  required N node,
  required String Function(N child) str,
  required Iterable<N> Function(N child) children,
  AsciiTreeCharacterSet characterSet = AsciiTreeCharacterSetCondensedAscii,
}) {
  final params = AsciiTreeParams(
    node: node,
    children: children,
  );
  final ascii = make_ascii_single_line(params);
  final lines = ascii.map(
    (a) => a.convert(
      str(a.content),
      characterSet,
    ),
  );
  return lines;
}
// endregion

// region internal
abstract class AsciiSingleLine<T> {
  /// All the prefixes of this line.
  ///
  /// Contains booleans that if one is
  /// true: it must be drawn as a space. "   "
  /// false: it must be drawn as a space. "|  "
  ///
  /// Prefixes must be converted to symbols and prepended to the line.
  Iterable<bool> get prefix;

  /// null: this is the first line ""
  /// true: this is the last line  "'- "
  /// false: if it is not "|- ".
  ///
  /// This must be appended to the prefix
  bool? get is_last;

  /// The content of this line.
  T get content;

  /// Converts this line to a string ascii tree line the way that one would expect it.
  String convert_prefix(
    AsciiTreeCharacterSet character_set,
  );

  /// Converts this line to a string ascii tree line the way that one would expect it.
  String convert(
    String str,
    AsciiTreeCharacterSet character_set,
  );

  /// Converts this line to a list of items that can be used to construct
  /// an ascii tree that isn't made of strings.
  ///
  /// This is a more general form of [convert].
  Iterable<R> convert_generic<R>(
    GenericAsciiTreeCharacterSet<R> character_set,
  );
}

final class AsciiTreeParams<N> {
  final N node;
  final Children<N> children;
  const AsciiTreeParams({required this.node, required this.children});
}

typedef Children<N> = Iterable<N> Function(N);

Iterable<AsciiSingleLine<N>> make_ascii_single_line<N>(
  AsciiTreeParams<N> params,
) sync* {
  yield AsciiSingleLineImpl(
    prefix: [],
    is_last: null,
    content: params.node,
  );
  // TODO have a lib with (efficient i.e. iterative) recursion schemes and use them.
  Iterable<AsciiSingleLine<N>> recurse(
    N node,
    List<bool> prefix,
    bool is_last,
    bool first,
  ) sync* {
    if (!first) {
      yield AsciiSingleLineImpl(
        prefix: prefix,
        is_last: is_last,
        content: node,
      );
    }
    final _children = params.children(node).toList();
    final _length = _children.length;
    for (int i = 0; i < _length; i++) {
      final a = _children[i];
      yield* recurse(
        a,
        () {
          final newPrefix = prefix.toList();
          if (!first) {
            newPrefix.add(is_last);
          }
          return newPrefix;
        }(),
        i == _length - 1,
        false,
      );
    }
  }

  yield* recurse(
    params.node,
    [],
    false,
    true,
  );
}

// TODO support a mode that allows you to append line by line to logs by having a (... state0, line) -> (... state1, String line) transition function.
class AsciiSingleLineImpl<T> implements AsciiSingleLine<T> {
  @override
  final List<bool> prefix;
  @override
  final bool? is_last;
  @override
  final T content;

  const AsciiSingleLineImpl({
    required this.prefix,
    required this.is_last,
    required this.content,
  });

  @override
  String convert_prefix(
    AsciiTreeCharacterSet characterSet,
  ) => convert_generic(characterSet).join();

  @override
  String convert(
    String str,
    AsciiTreeCharacterSet characterSet,
  ) => convert_prefix(characterSet) + str;

  @override
  Iterable<R> convert_generic<R>(
    GenericAsciiTreeCharacterSet<R> characterSet,
  ) sync* {
    final l = is_last;
    yield* prefix.map((a) {
      if (a) {
        return characterSet.space;
      } else {
        return characterSet.bar;
      }
    });
    if (l != null) {
      yield () {
        if (l) {
          return characterSet.last;
        } else {
          return characterSet.current;
        }
      }();
    }
  }
}

abstract class AsciiTree {
  /// Draws a tree for the given list of files. Given files like:
  ///     example/console_example.dart
  ///     example/main.dart
  ///     example/web copy/web_example.dart
  ///     test/absolute_test.dart
  ///     test/basename_test.dart
  ///     test/relative_test.dart
  ///     test/split_test.dart
  ///     .gitignore
  ///     README.md
  ///     lib/path.dart
  ///     pubspec.yaml
  ///     test/all_test.dart
  ///     test/path_posix_test.dart
  ///     test/path_windows_test.dart
  /// this renders:
  ///     |-- .gitignore
  ///     |-- README.md
  ///     |-- example
  ///     |   |-- console_example.dart
  ///     |   |-- main.dart
  ///     |   '-- web copy
  ///     |       '-- web_example.dart
  ///     |-- lib
  ///     |   '-- path.dart
  ///     |-- pubspec.yaml
  ///     '-- test
  ///         |-- absolute_test.dart
  ///         |-- all_test.dart
  ///         |-- basename_test.dart
  ///         | (1 more...)
  ///         |-- path_windows_test.dart
  ///         |-- relative_test.dart
  ///         '-- split_test.dart
  ///
  /// If [baseDir] is passed, it will be used as the root of the tree.
  /// If showAllChildren is `false`, then directories with more than ten items
  /// will have their contents truncated. Defaults to `false`.
  String fromFiles(
    Iterable<String> files, {
    String? baseDir,
  });

  /// Draws a tree from a nested map. Given a map like:
  ///
  ///     {
  ///       "analyzer": {
  ///         "args": {
  ///           "collection": ""
  ///         },
  ///         "logging": {}
  ///       },
  ///       "barback": {}
  ///     }
  ///
  /// this renders:
  ///
  ///     analyzer
  ///     |-- args
  ///     |   '-- collection
  ///     '---logging
  ///     barback
  ///
  /// Items with no children should have an empty map as the value.
  ///
  /// If showAllChildren is `false`, then directories with more than ten items
  /// will have their contents truncated. Defaults to `false`.
  String fromMap(
    Map<String, Map<dynamic, dynamic>> map,
  );

  String fromRecMap(
    RecMap<String> map,
  );

  String fromRec<T>(
    T root,
    String Function(T) value,
    Iterable<T> Function(T) children,
  );
}

// TODO support character sets that aren't strings.
class AsciiTreeImpl implements AsciiTree {
  static final StringBuffer _shared_buffer = StringBuffer();

  final bool show_all_children;
  final bool sort_tree_results;
  final GenericAsciiTreeCharacterSet<String> character_set;

  const AsciiTreeImpl._({
    required this.show_all_children,
    required this.sort_tree_results,
    required this.character_set,
  });

  @override
  String fromFiles(
    Iterable<String> files, {
    String? baseDir,
  }) {
    final map = RecMaps.filesToRecMap(
      files,
      baseDir,
    );
    return fromRecMap(map);
  }

  @override
  String fromMap(
    Map<String, Map<dynamic, dynamic>> map,
  ) {
    _shared_buffer.clear();
    _draw(_shared_buffer, '', null, map);
    return _shared_buffer.toString();
  }

  @override
  String fromRec<T>(
    T root,
    String Function(T) value,
    Iterable<T> Function(T) children,
  ) {
    _shared_buffer.clear();
    final _children = RecMaps.buildFromRoot(root, value, children);
    _draw2(
      _shared_buffer,
      '',
      null,
      _children,
    );
    return _shared_buffer.toString();
  }

  @override
  String fromRecMap(
    RecMap<String> map,
  ) {
    _shared_buffer.clear();
    _draw2(_shared_buffer, '', null, map);
    return _shared_buffer.toString();
  }

  void _drawLine(
    StringBuffer buffer,
    String prefix,
    bool isLastChild,
    String? name,
  ) {
    // Print lines.
    buffer.write(prefix);
    if (name != null) {
      buffer.write(() {
        if (isLastChild) {
          return character_set.last;
        } else {
          return character_set.current;
        }
      }());
    }
    // Print name.
    buffer.writeln(name);
  }

  String _getPrefix(
    bool isRoot,
    bool isLast,
  ) {
    if (isRoot) {
      return '';
    } else {
      if (isLast) {
        return character_set.space;
      } else {
        return character_set.bar;
      }
    }
  }

  // TODO remove _draw and _draw2 duplication.
  void _draw(
    StringBuffer buffer,
    String prefix,
    String? name,
    Map<String, Map<dynamic, dynamic>> children, {
    bool isLast = false,
  }) {
    // Don't draw a line for the root node.
    if (name != null) {
      _drawLine(buffer, prefix, isLast, name);
    }
    // Recurse to the children.
    final childNames = children.keys.toList();
    if (sort_tree_results) {
      childNames.sort();
    }
    void drawChild(
      bool isLastChild,
      String child,
    ) {
      final childPrefix = _getPrefix(name == null, isLast);
      final _child = children[child];
      if (_child is Map<String, Map>) {
        _draw(buffer, prefix + childPrefix, child, _child, isLast: isLastChild);
      } else {
        throw Exception("Expected child to be Map<String, Map>");
      }
    }

    if (name == null || show_all_children || childNames.length <= 10) {
      // Not too many, so show all the children.
      for (var i = 0; i < childNames.length; i++) {
        drawChild(i == childNames.length - 1, childNames[i]);
      }
    } else {
      // Show the first few.
      drawChild(false, childNames[0]);
      drawChild(false, childNames[1]);
      drawChild(false, childNames[2]);
      // Elide the middle ones.
      buffer.write(prefix);
      buffer.write(_getPrefix(false, isLast));
      buffer.writeln(character_set.bar + "(" + (childNames.length - 6).toString() + ' more...)');
      // Show the last few.
      drawChild(false, childNames[childNames.length - 3]);
      drawChild(false, childNames[childNames.length - 2]);
      drawChild(true, childNames[childNames.length - 1]);
    }
  }

  void _draw2(
    StringBuffer buffer,
    String prefix,
    String? name,
    RecMap<String> children, {
    bool isLast = false,
  }) {
    // Don't draw a line for the root node.
    if (name != null) {
      _drawLine(buffer, prefix, isLast, name);
    }
    // Recurse to the children.
    final childNames = children.map.keys.toList();
    if (sort_tree_results) {
      childNames.sort();
    }
    void drawChild(
      bool isLastChild,
      String child,
    ) {
      final childPrefix = _getPrefix(name == null, isLast);
      _draw2(
        buffer,
        prefix + childPrefix,
        child,
        children.map[child]!,
        isLast: isLastChild,
      );
    }

    if (name == null || show_all_children || childNames.length <= 10) {
      // Not too many, so show all the children.
      for (var i = 0; i < childNames.length; i++) {
        drawChild(i == childNames.length - 1, childNames[i]);
      }
    } else {
      // Show the first few.
      drawChild(false, childNames[0]);
      drawChild(false, childNames[1]);
      drawChild(false, childNames[2]);
      // Elide the middle ones.
      buffer.write(prefix);
      buffer.write(_getPrefix(false, isLast));
      buffer.writeln(character_set.bar + "(" + (childNames.length - 6).toString() + ' more...)');
      // Show the last few.
      drawChild(false, childNames[childNames.length - 3]);
      drawChild(false, childNames[childNames.length - 2]);
      drawChild(true, childNames[childNames.length - 1]);
    }
  }
}
// endregion