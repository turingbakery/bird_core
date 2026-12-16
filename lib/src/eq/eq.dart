// Getters are used because they can be passed to data
// structures when they are constant functions. This
// is needed* for the communication of maps between isolates.
// * this _was_ needed, new dart versions copy the environment.
// I feel like this getter workaround will be more efficient,
// but I'm not sure.

abstract class Eq<T> {
  bool Function(T e1, T e2) get equals;
}

abstract class Hash<T> {
  int Function(T e) get hash;
}

abstract class EqHash<T> implements Eq<T>, Hash<T> {}

abstract class HasEqHash<SELF> {
  EqHash<SELF> get $self_eq_hash;
}
