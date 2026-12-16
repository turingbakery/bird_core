import 'dart:collection';

/// Executes a sort merge join.
Iterable<T> Function<T>({
  required int Function(L, L) outer_order,
  required int Function(R, R) inner_order,
  required int Function(L, R) outer_inner_order,
  required T Function(L, R) emit,
}) sort_merge_join<L, R>({
  required Iterable<L> outer,
  required Iterable<R> inner,
}) {
  return <T>({
    required int Function(L, L) outer_order,
    required int Function(R, R) inner_order,
    required int Function(L, R) outer_inner_order,
    required T Function(L, R) emit,
  }) {
    final sorted_outer = <L>[...outer];
    sorted_outer.sort(outer_order);
    final sorted_inner = <R>[...inner];
    sorted_inner.sort(inner_order);
    return already_sorted_sort_merge_join<L, R>(
      outer: sorted_outer.iterator,
      inner: sorted_inner.iterator,
    )(
      outer_inner_order: outer_inner_order,
      emit: emit,
    );
  };
}

// TODO • try to sort merge join over splay trees for more efficient intersection/union/difference.
// TODO • It would be nice if I could extend this in a zero cost way to track whether the given collections are actually sorted or not.
// TODO   i.e., compare them during the traversal and confirm that a next value is greater or equal than the next one.
// TODO   I could also verify that there are no duplicates.
/// Executes a sort merge join on two already sorted lists.
Iterable<T> Function<T>({
  required int Function(L, R) outer_inner_order,
  required T Function(L, R) emit,
}) already_sorted_sort_merge_join<L, R>({
  required Iterator<L> outer,
  required Iterator<R> inner,
}) {
  return <T>({
    required int Function(L, R) outer_inner_order,
    required T Function(L, R) emit,
  }) sync* {
    final iterator_outer = outer;
    final iterator_inner = inner;
    if (iterator_outer.moveNext() && iterator_inner.moveNext()) {
      final buffer = <R>[];
      statemachine:
      switch (0) {
        base_router:
        case 0:
          final outer_eq_inner = outer_inner_order(
            iterator_outer.current,
            iterator_inner.current,
          );
          if (outer_eq_inner < 0) {
            if (iterator_outer.moveNext()) {
              continue base_router;
            } else {
              break statemachine;
            }
          } else if (outer_eq_inner > 0) {
            if (iterator_inner.moveNext()) {
              continue base_router;
            } else {
              break statemachine;
            }
          } else {
            continue fill_equals;
          }
        fill_equals:
        case 1:
          final cur = iterator_inner.current;
          yield emit(
            iterator_outer.current,
            cur,
          );
          buffer.add(cur);
          if (iterator_inner.moveNext()) {
            final outer_eq_inner = outer_inner_order(
              iterator_outer.current,
              iterator_inner.current,
            );
            if (outer_eq_inner < 0) {
              if (iterator_outer.moveNext()) {
                continue route_buffer;
              } else {
                break statemachine;
              }
            } else if (outer_eq_inner > 0) {
              throw Exception(
                "Unsorted violation",
              );
            } else {
              continue fill_equals;
            }
          } else {
            if (iterator_outer.moveNext()) {
              for (final buffer_value in buffer) {
                final outer_eq_inner = outer_inner_order(
                  iterator_outer.current,
                  buffer_value,
                );
                if (outer_eq_inner < 0) {
                  throw Exception(
                    "Unsorted violation.",
                  );
                } else if (outer_eq_inner > 0) {
                  buffer.clear();
                  break statemachine;
                } else {
                  yield emit(
                    iterator_outer.current,
                    buffer_value,
                  );
                }
              }
              break statemachine;
            } else {
              break statemachine;
            }
          }
        route_buffer:
        case 2:
          final current = iterator_outer.current;
          for (final buffer_value in buffer) {
            final outer_eq_inner = outer_inner_order(
              current,
              buffer_value,
            );
            if (outer_eq_inner < 0) {
              throw Exception(
                "Unsorted violation",
              );
            } else if (outer_eq_inner > 0) {
              buffer.clear();
              continue base_router;
            } else {
              yield emit(
                current,
                buffer_value,
              );
            }
          }
          if (iterator_outer.moveNext()) {
            continue route_buffer;
          } else {
            break statemachine;
          }
      }
    }
  };
}

// TODO • try to sort merge join over splay trees for more efficient intersection/union/difference.
// TODO • It would be nice if I could extend this in a zero cost way to track whether the given collections are actually sorted or not.
// TODO   i.e., compare them during the traversal and confirm that a next value is greater or equal than the next one.
// TODO   I could also verify that there are no duplicates.
/// Executes a sort merge join on two already sorted lists.
void already_sorted_sort_merge_join_fn<L, R>({
  required MyIterator<L> outer,
  required MyIterator<R> inner,
  required int Function(L, R) outer_inner_order,
  required void Function(L, R) emit,
}) {
  final iterator_outer = outer;
  final iterator_inner = inner;
  if (iterator_outer.moveNext() && iterator_inner.moveNext()) {
    final buffer = <R>[];
    statemachine:
    switch (0) {
      base_router:
      case 0:
        final outer_eq_inner = outer_inner_order(
          iterator_outer.current,
          iterator_inner.current,
        );
        if (outer_eq_inner < 0) {
          if (iterator_outer.moveNext()) {
            continue base_router;
          } else {
            break statemachine;
          }
        } else if (outer_eq_inner > 0) {
          if (iterator_inner.moveNext()) {
            continue base_router;
          } else {
            break statemachine;
          }
        } else {
          continue fill_equals;
        }
      fill_equals:
      case 1:
        final cur = iterator_inner.current;
        emit(
          iterator_outer.current,
          cur,
        );
        buffer.add(cur);
        if (iterator_inner.moveNext()) {
          final outer_eq_inner = outer_inner_order(
            iterator_outer.current,
            iterator_inner.current,
          );
          if (outer_eq_inner < 0) {
            if (iterator_outer.moveNext()) {
              continue route_buffer;
            } else {
              break statemachine;
            }
          } else if (outer_eq_inner > 0) {
            throw Exception(
              "Unsorted violation",
            );
          } else {
            continue fill_equals;
          }
        } else {
          if (iterator_outer.moveNext()) {
            for (final buffer_value in buffer) {
              final outer_eq_inner = outer_inner_order(
                iterator_outer.current,
                buffer_value,
              );
              if (outer_eq_inner < 0) {
                throw Exception(
                  "Unsorted violation.",
                );
              } else if (outer_eq_inner > 0) {
                buffer.clear();
                break statemachine;
              } else {
                emit(
                  iterator_outer.current,
                  buffer_value,
                );
              }
            }
            break statemachine;
          } else {
            break statemachine;
          }
        }
      route_buffer:
      case 2:
        final current = iterator_outer.current;
        for (final buffer_value in buffer) {
          final outer_eq_inner = outer_inner_order(
            current,
            buffer_value,
          );
          if (outer_eq_inner < 0) {
            throw Exception(
              "Unsorted violation",
            );
          } else if (outer_eq_inner > 0) {
            buffer.clear();
            continue base_router;
          } else {
            emit(
              current,
              buffer_value,
            );
          }
        }
        if (iterator_outer.moveNext()) {
          continue route_buffer;
        } else {
          break statemachine;
        }
    }
  }
}

abstract class MyIterator<X> {
  bool moveNext();

  X get current;
}

class MyIteratorIterator<X> implements MyIterator<X> {
  final Iterator<X> l;

  MyIteratorIterator(this.l);

  @override
  bool moveNext() => l.moveNext();

  @override
  X get current => l.current;
}

class MyIteratorList<X> implements MyIterator<X> {
  final List<X> list;
  int cursor;

  MyIteratorList(
    this.list,
  ) : cursor = -1;

  @override
  bool moveNext() {
    final next = cursor + 1;
    if (next < list.length) {
      cursor = next;
      return true;
    } else {
      return false;
    }
  }

  @override
  X get current {
    return list[cursor];
  }
}

class MyIteratorSplayTreeMap<K extends Object, V> implements MyIterator<MapEntry<K, V>> {
  final SplayTreeMap<K, V> list;
  K? cursor;

  MyIteratorSplayTreeMap(
    this.list,
  ) : cursor = null;

  @override
  bool moveNext() {
    final c = cursor;
    if (c == null) {
      final next = list.firstKey();
      cursor = next;
      return next != null;
    } else {
      final next = list.firstKeyAfter(c);
      if (next != null) {
        cursor = next;
        return true;
      } else {
        return false;
      }
    }
  }

  @override
  MapEntry<K, V> get current => MapEntry(cursor!, list[cursor!]!);
}
