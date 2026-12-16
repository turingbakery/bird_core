/// Reverses a list, or a part of a list, in-place.
List<E> in_place_reverse<E>(
  List<E> elements, [
  int start = 0,
  int? end,
]) {
  final _end = RangeError.checkValidRange(
    start,
    end,
    elements.length,
  );
  for (int i = start, j = _end - 1; i < j; i++, j--) {
    final tmp = elements[i];
    elements[i] = elements[j];
    elements[j] = tmp;
  }
  return elements;
}
