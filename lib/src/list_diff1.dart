import 'package:bird_core/bird_core.dart';

void main() {
  final nut_mix = ['coconut', 'nut', 'peanut'];
  final tropical = ['kiwi', 'coconut', 'maracuja', 'nut', 'banana'];
  final bowl = nut_mix.toList();
  print_string(
    bowl.toString(),
  );
  final diff = list_diff(
    old: nut_mix,
    fresh: tropical,
  );
  for (final operation in diff) {
    apply_operation(
      op: operation,
      list: bowl,
    );
    print_string(
      operation.toString() + '\n' + bowl.toString(),
    );
  }
}

// region public
/// This algorithm works by filling out a table with the two lists at the axes,
/// where a cell at position (x,y) represents the number of operations needed to
/// get from the first x items of the first list to the first y items of the
/// second one.
///
/// For example, let's say, the old list is `[a, b]` and the new one is
/// `[a, c]`. The following table is created:
///
///   |   a b
/// --+------
///   | 0 1 2
/// a | 1 0 1
/// c | 2 1 2
///
/// As you see, the first row and column are just a sequence of numbers. That's
/// because for each new character, it takes one more deletion to get to the
/// empty list and one more insertion to get from the empty list to the new one.
///
/// All the other cells are filled out using these rules:
///
/// * If the item at index x in the old list and the item at index y in the new
///   list are equal, no operation is needed.
///   That means, the value of the cell left above the current one can just be
///   copied. (If it takes N operations to get from `oldList` to `newList`, it
///   takes the same N operations to get from `[...oldList, item]` to
///   `[...newList, item]`).
/// * Otherwise, we can either _insert_ an item coming from the cell above or
///   _delete_ an item coming from the cell on the left. That translates in
///   aking either the cell above or on the left and adding one operation.
///   The smaller one of those both should be chosen for the shortest possible
///   sequence of operations.
///
/// Implementation details:
/// * For storage efficiency, only the active row of the table is actually
///   saved. Then, the new row is calculated and the original row is replaced
///   with the new one.
/// * Instead of storing just the number of moves, we store the [_Sequence] of
///   operations so that we can later retrace the path we took.
List<Operation<T>> list_diff<T>({
  required List<T> old,
  required List<T> fresh,
  bool Function(T a, T b)? equals,
}) {
  final equality = equals ?? (a, b) => a == b;
  List<_Sequence<T>> row = () {
    final row = <_Sequence<T>>[];
    for (int x = 0; x <= old.length; x++) {
      if (x == 0) {
        row.add(
          _unchanged(
            parent: null,
          ),
        );
      } else {
        row.add(
          _delete(
            parent: row.last,
            item: old[x - 1],
          ),
        );
      }
    }
    return row;
  }();
  for (int y = 0; y < fresh.length; y++) {
    final next_row = <_Sequence<T>>[];
    for (int x = 0; x <= old.length; x++) {
      if (x == 0) {
        next_row.add(
          _insert(
            parent: row[0],
            item: fresh[y],
          ),
        );
      } else if (equality(fresh[y], old[x - 1])) {
        next_row.add(
          _unchanged(
            parent: row[x - 1],
          ),
        );
      } else if (row[x].length < next_row[x - 1].length) {
        next_row.add(
          _insert(
            parent: row[x],
            item: fresh[y],
          ),
        );
      } else {
        next_row.add(
          _delete(
            parent: next_row[x - 1],
            item: old[x - 1],
          ),
        );
      }
    }
    row = next_row;
  }
  return y_combinator<_Sequence<T>, List<Operation<T>?>>(
    (SELF) => (self) {
      final ops = () {
        final p = self.parent;
        if (p == null) {
          return <Operation<T>?>[];
        } else {
          return SELF(p);
        }
      }();
      final index = ops.where(
        (op) {
          if (op == null) {
            return true;
          } else {
            switch (op) {
              case OperationInsert<T>():
                return true;
              case OperationDelete<T>():
                return false;
            }
          }
        },
      ).length -
          1;
      return [
        ...ops,
        switch (self) {
          _SequenceUnchanged<T>() => null,
          _SequenceDelete<T>(:final item) => OperationDelete(
              index: index,
              item: item,
            ),
          _SequenceInsert<T>(:final item) => OperationInsert(
              index: index,
              item: item,
            ),
        },
      ];
    },
  )(row.last)
      .where((op) => op != null)
      .cast<Operation<T>>()
      .toList();
}

// region result
sealed class Operation<T> {
  final int index;
  final T item;

  const Operation({
    required this.index,
    required this.item,
  });
}

final class OperationInsert<T> extends Operation<T> {
  const OperationInsert({
    required super.index,
    required super.item,
  });
}

final class OperationDelete<T> extends Operation<T> {
  const OperationDelete({
    required super.index,
    required super.item,
  });
}

void apply_operation<T>({
  required Operation<T> op,
  required List<T> list,
}) {
  switch (op) {
    case OperationInsert<T>(:final index, :final item):
      list.insert(index, item);
    case OperationDelete<T>(:final index):
      list.removeAt(index);
  }
}
// endregion
// endregion

// region internal
/// A sequence of operations applied onto the old list. In contrast to raw
/// [Operation]s, a [_Sequence] is not index-aware and also supports a type of
/// `null`, indicating that nothing changed.
///
/// The index is derived from how many [_Sequence]s were applied before. This
/// model works quite well: An insertion sequence and an advance the cursor by
/// 1, a deletion sequence doesn't change the cursor.
/// For example, the sequence
/// `_Sequence.delete(_Sequence.unchanged(_Sequence.insert(null, a)), c)`
/// means that given the original list, insert `a` at the beginning (cursor 0).
/// Then the cursor advances to index 1. Leave that unchanged. The cursor
/// advances. Remove the item at index 2.
sealed class _Sequence<T> {
  final _Sequence<T>? parent;
  final int length;

  const _Sequence({
    required this.parent,
    required this.length,
  });
}

final class _SequenceUnchanged<T> extends _Sequence<T> {
  const _SequenceUnchanged({
    required super.parent,
    required super.length,
  });
}

final class _SequenceDelete<T> extends _Sequence<T> {
  final T item;

  const _SequenceDelete({
    required super.parent,
    required this.item,
    required super.length,
  });
}

final class _SequenceInsert<T> extends _Sequence<T> {
  final T item;

  const _SequenceInsert({
    required super.parent,
    required this.item,
    required super.length,
  });
}

_Sequence<T> _insert<T>({
  required _Sequence<T>? parent,
  required T item,
}) {
  return _SequenceInsert(
    parent: parent,
    item: item,
    length: (parent?.length ?? 0) + 1,
  );
}

_Sequence<T> _delete<T>({
  required _Sequence<T>? parent,
  required T item,
}) {
  return _SequenceDelete(
    parent: parent,
    item: item,
    length: (parent?.length ?? 0) + 1,
  );
}

_Sequence<T> _unchanged<T>({
  required _Sequence<T>? parent,
}) {
  return _SequenceUnchanged(
    parent: parent,
    length: parent?.length ?? 0,
  );
}
// endregion
