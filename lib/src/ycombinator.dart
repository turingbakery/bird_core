/// A function that makes anonymous recursion with one value argument possible.
B Function(A arg) y_combinator<A, B>(
  B Function(A arg) Function(B Function(A) SELF) fn,
) {
  B result(
    A a,
  ) =>
      fn(result)(a);
  return result;
}

B Function(A1, A2) y_combinator_2<A1, A2, B>(
  B Function(A1 arg1, A2 arg2) Function(B Function(A1, A2) SELF) fn,
) {
  B result(
    A1 a,
    A2 b,
  ) =>
      fn(result)(a, b);
  return result;
}

B Function(A1, A2, A3) y_combinator_3<A1, A2, A3, B>(B Function(A1 arg1, A2 arg2, A3 arg3) Function(B Function(A1, A2, A3) SELF) fn) {
  B result(
    A1 a,
    A2 b,
    A3 c,
  ) =>
      fn(result)(a, b, c);
  return result;
}

B Function(A1, A2, A3, A4) y_combinator_4<A1, A2, A3, A4, B>(B Function(A1 arg1, A2 arg2, A3 arg3, A4 arg4) Function(B Function(A1, A2, A3, A4) SELF) fn) {
  B result(
    A1 a,
    A2 b,
    A3 c,
    A4 d,
  ) =>
      fn(result)(a, b, c, d);
  return result;
}

// // The Identity combinator is the simplest combinator of all, it is a function which takes a single argument and returns that argument.
// final T Function<T>(T) i_combinator = //
//     <T>(final a) => a;
//
// // The Kestrel is a function which takes two arguments and returns the first argument.
// final A Function<B>(B) Function<A>(A) kestrel_comb = //
//     <A>(final a) => <B>(final b) => a;
//
// // The Kite is a function which takes two arguments and returns the second argument.
// final B Function<B>(B) Function<A>(A) kite_comb = //
//     <A>(final A a) => <B>(final b) => b;
//
// // The Cardinal is a function which takes another function, who has 2 arguments, and flips those arguments.
// final R Function(B, A) Function<R, A, B>(R Function(A, B)) cardinal_comb =
//     <R, A, B>(final fn) => (final b, final a) => fn(a, b);
//
// // The Mockingbird combinator takes a function and applies it to itself.
// final R Function<R, F extends R Function(F a)>(F) mockingbird_comb = //
//     <R, F extends R Function(F a)>(final fn) => fn(fn);
//
// // The bluebird combinator takes three arguments, and calls the first argument with the result of calling the second argument with the third.
// final R Function(B) Function<B>(A Function(B)) Function<A, R>(R Function(A)) bluebird_comb = //
//     <A, R>(final a) => <B>(final b) => (final c) => a(b(c));
//
// // The thrush combinator takes two arguments, and calls the second with the first.
// final R Function<R>(R Function(A)) Function<A>(A) trush_comb = //
//     <A>(final a) => <R>(final b) => b(a);
//
// // The vireo combinator takes three arguments, and calls the third with the first and second.
// final R Function<R>(R Function(B) Function(A)) Function<B>(B) Function<A>(A) vireo_comb = //
//     <A>(final a) => <B>(final b) => <R>(final c) => c(a)(b);
//
// // The blackbird combinator composes a binary function (a function which takes two arguments) with a unary function.
// final R2 Function(B) Function(A) Function<A, B>(R1 Function(B) Function(A)) Function<R2, R1>(R2 Function(R1))
//     blackbird_comb = //
//     <R2, R1>(final f) => <A, B>(final g) => (final a) => (final b) => f(g(a)(b));
//
// // ?
// // final blackbirdViaBluebird = bluebirdComb(bluebirdComb)(bluebirdComb);
//
// // https://en.wikipedia.org/wiki/SKI_combinator_calculus
// // https://github.com/ngzhian/ski
//
// // https://www.willtaylor.blog/combinators-and-church-encoding-in-javscript/
// class Combinators {
//   /// Identity
//   static final I = (
//     final Any a,
//   ) =>
//       a;
//
//   /// Kestrel
//   static final K = (
//     final Any a,
//   ) =>
//       (final Any b) => a;
//
//   /// Kite
//   static final KI = (
//     final Any a,
//   ) =>
//       (final Any b) => b;
//
//   /// Cardinal
//   static final C = (
//     final Function f,
//   ) =>
//       (final Any a) => (final Any b) => f(b)(a);
//
//   /// Mockingbird
//   static final M = (
//     final Any Function(Any) f,
//   ) =>
//       f(f);
//
//   static final Y = <A, B>(
//     final B Function(A) Function(Any Function(A)) h,
//   ) =>
//       ((final B Function(A) Function(Function) f) => f(f))(
//         (final g) => h(
//           (final n) => g(g)(n),
//         ),
//       );
//
//   static final True = K;
//
//   static final False = KI;
//
//   static final not = C;
//
//   static final Function ifThenElse = I;
//
//   static final Function or = M;
//
//   static final and = (final Function p) => (final Any q) => p(q)(p);
//
//   static final equals = (final Function p) => (final Function q) => p(q)(not(q));
//
//   /// Bluebird
//   static final B = (final Function f) => (final Function g) => (final Any a) => f(g(a));
//
//   /// Thrush
//   static final TH = (final Any a) => (final Function b) => b(a);
//
//   /// Vireo
//   static final V = (final Any a) => (final Any b) => (final Function f) => f(a)(b);
//
//   /// Blackbird
//   static final BL = (final Function f) => (final Function g) => (final Any a) => (final Any b) => f(g(a)(b));
//
//   static final BL2 = (final Function f) => B(B)(B);
//
//   static final succ = (final Function n) => (final Function f) => f(n(f));
//
//   static final succ2 = (final Function n) => (final Function f) => B(f)(n(f) as Function);
//
//   static final zero = (final Function f) => (final Any a) => a;
//
//   static final one = (final Function f) => (final Any a) => f(a);
//
//   static final one2 = succ(zero);
//
//   static final two = (final Function f) => (final Any a) => f(f(a));
//
//   static final two2 = succ(one);
//
//   static final three = (final Function f) => (final Any a) => f(f(f(a)));
//
//   static final three2 = succ(two);
//
//   static final four = (final Function f) => (final Any a) => f(f(f(f(a))));
//
//   static final four2 = succ(three);
//
//   static final five = (final Function f) => (final Any a) => f(f(f(f(f(a)))));
//
//   static final five2 = succ(four);
//
//   static final add = (final Function n) => (final Any k) => n(succ)(k);
//
//   // TODO visualise lambda calculus in a tree.
//   // TODO look into typed lambda calculus.
//   // TODO tree dsl with keys for bound variables?
//   static void test() {
//     print(toDartBool(not(True))); // false
//     print(toDartBool(not(False))); // true
//     print(ifThenElse(True)('It was true')('It was false')); // It was true
//     print(ifThenElse(False)('It was true')('It was false')); // It was false
//     print(toDartBool(or(True)(True))); // true
//     print(toDartBool(or(False)(True))); // true
//     print(toDartBool(or(True)(False))); // true
//     print(toDartBool(or(False)(False))); // false
//     print(toDartBool(and(True)(True))); // true
//     print(toDartBool(and(False)(True))); // false
//     print(toDartBool(and(True)(False))); // false
//     print(toDartBool(and(False)(False))); // false
//     print(toDartBool(equals(True)(True))); // true
//     print(toDartBool(equals(False)(True))); // false
//     print(toDartBool(equals(True)(False))); // false
//     print(toDartBool(equals(False)(False))); // true
//     final add3 = (final dynamic x) => x + 3;
//     final double = (final dynamic x) => x * 2;
//     final doubleThenAdd3 = B(add3)(double);
//     print(doubleThenAdd3(5)); // 13
//     final pair = V;
//     final fst =
//         (final Function a) => a(K); // Kestrel is a function which takes 2 arguments and selects the first.
//     final snd =
//         (final Function a) => a(KI); // Kite is a function which takes 2 arguments and selects the second.
//     final myPair = pair(3)(4);
//     print(fst(myPair)); // 3
//     print(snd(myPair)); // 4
//     final _add = (final dynamic a) => (final dynamic b) => a + b;
//     final doublee = (final dynamic a) => a * 2;
//     final addThenDouble = BL(doublee)(_add);
//     print(addThenDouble(4)(7)); // 22;
//     print(toDartInt(three)); // 3
//     print(toDartInt(five)); // 5
//     // TODO fails.
//     // print(toDartInt(add(one)(one))); // 2
//     // print(toDartInt(add(three)(five))); // 8;
//     // TODO multiplication
//     // TODO powers/exponentiation
//     // TODO pred function and subtraction
//     // TODO comparison
//   }
// }
//
// void main() {
//   Combinators.test();
// }
//
// bool toDartBool(
//   final Any f,
// ) =>
//     (f as Function?)!(true)(false) as bool;
//
// int toDartInt(
//   final Any f,
// ) =>
//     (f as Function?)!((final dynamic a) => a + 1)(0) as int;
//
// typedef Any = dynamic;
