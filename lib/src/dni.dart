import 'dart:math';

/// Linearly interpolate between two numbers.
double double_lerp(
  double a,
  double b,
  num t,
) {
  if (t == 0.0) {
    return a;
  } else if (t == 1.0) {
    return b;
  } else {
    return a + (b - a) * t;
  }
}

/// Linearly interpolate between two numbers.
num numLerp(
  num a,
  num b,
  num t,
) {
  if (t == 0.0) {
    return a;
  } else if (t == 1.0) {
    return b;
  } else {
    return a + (b - a) * t;
  }
}

double log10(
  num x,
) =>
    log(x) / ln10;

/// https://www.math10.com/en/algebra/logarithm-log-ln-lg.html
double logBase({
  required num base,
  required num x,
}) =>
    log(x) / log(base);
