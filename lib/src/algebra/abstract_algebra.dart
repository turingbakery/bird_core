import 'dart:math';

import 'jaccard.dart';
import 'levenshtein.dart';

// Typed spaces are generic over the implementation,
// but must have some fixed type for at least one or
// all of its domains.
// region typed spaces
typedef MetricSpace<T> = GMetricSpace<T, num>;

typedef NumericMetricSpace = MetricSpace<num>;

typedef StringMetricSpace = GMetricSpace<String, num>;
// endregion

// region untyped spaces
// region group
/// https://en.wikipedia.org/wiki/Group_(mathematics)
///
/// In mathematics, a group is a set equipped with a binary operation that combines
/// any two elements to form a third element in such a way that four conditions
/// called group axioms are satisfied, namely closure, associativity, identity
/// and invertibility.
abstract class Group<S> implements Monoid<S> {
  S inverse(
      S a,
      S b,
      );
}
// endregion

// region metric space
/// A more general MetricSpace where the
/// return type of the distance function
/// isn't limited to reals.
///
/// https://en.wikipedia.org/wiki/Metric_space
abstract class GMetricSpace<T, R> {
  // TODO does this mean T needs Equality?
  /// • The distance from A to B is zero if
  /// and only if A and B are the same point.
  // TODO what is a generalization of "positive" has lub?
  /// • The distance between two distinct
  /// points is positive.
  // TODO return type needs equality?
  /// • The distance from A to B is the same
  /// as the distance from B to A.
  // TODO return type needs comparison, lattice, order?
  /// • The distance from A to B is less than
  /// or equal to the distance from A to B
  /// via any third point C.
  R metric_fn(
      T from,
      T to,
      );
}
// endregion

// region monoid
/// https://en.wikipedia.org/wiki/Monoid
///
/// In abstract algebra, a branch of mathematics, a monoid is an algebraic
/// structure with a single associative binary operation and an identity element.
abstract class Monoid<S> implements Semigroup<S> {
  S identity();
}
// endregion

// region ordered
abstract class Ordered<R> {
  bool less(
      R a,
      R b,
      );
}
// endregion

// region semigroup
/// https://en.wikipedia.org/wiki/Semigroup
///
/// In mathematics, a semigroup is an algebraic structure consisting
/// of a set together with an associative binary operation.
// TODO generalize to be able to operate on N values of type S.
abstract class Semigroup<S> {
  S operate(
      S a,
      S b,
      );
}
// endregion
// endregion

// Spaces must have an implementation and
// be concrete over all its domains.
// region spaces
// region groups
class GroupNumSumImpl extends NumSumMonoidImpl implements Group<num> {
  const GroupNumSumImpl();

  @override
  num inverse(num a, num b) => a - b;
}
// endregion

// region metrics
/// https://en.wikipedia.org/wiki/Euclidean_distance
class MetricSpace1dEuclideanImpl implements MetricSpace<num> {
  const MetricSpace1dEuclideanImpl();

  @override
  num metric_fn(
      num a,
      num b,
      ) {
    final d = a - b;
    return sqrt(d * d);
  }
}


class MetricSpaceJaccardDistance implements GMetricSpace<String, int> {
  const MetricSpaceJaccardDistance();

  @override
  int metric_fn(
      String from,
      String to,
      ) {
    return jaccard_distance(
      from,
      to,
    );
  }
}

class MetricSpaceLevenshteinImpl implements GMetricSpace<String, int> {
  const MetricSpaceLevenshteinImpl();

  @override
  int metric_fn(
      String from,
      String to,
      ) {
    return levenshtein_distance(
      from,
      to,
    );
  }
}

class MetricSpaceNormalizedLevenshteinImpl implements StringMetricSpace {
  const MetricSpaceNormalizedLevenshteinImpl();

  @override
  double metric_fn(
      String from,
      String to,
      ) {
    return normalized_levenshtein_distance(
      from,
      to,
    );
  }
}
// endregion

// region monoids
class DoubleMaxMonoidImpl implements Monoid<double> {
  const DoubleMaxMonoidImpl();

  @override
  double identity() => 0.0;

  @override
  double operate(
      double a,
      double b,
      ) =>
      max(
        a,
        b,
      );
}

class NumSumMonoidImpl implements Monoid<num> {
  const NumSumMonoidImpl();

  @override
  num identity() => 0.0;

  @override
  num operate(num a, num b) => a + b;
}
// endregion

// region ordered
class OrderedIntImpl implements Ordered<int> {
  const OrderedIntImpl();

  @override
  bool less(
      int a,
      int b,
      ) =>
      a < b;
}

class OrderedNumImpl implements Ordered<num> {
  const OrderedNumImpl();

  @override
  bool less(
      num a,
      num b,
      ) =>
      a < b;
}
// endregion
// endregion