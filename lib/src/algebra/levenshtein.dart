import 'dart:math' as math;

// TODO remove once I found a good metric.
void main() {
  final a = <String>["final", "id", "eq", "foo", "semicolon"];
  final b = <String>["final", "eq",  "id", "foo", "semicolon"];
  final l = generalized_levenshtein_distance<String>(
    a_length: a.length,
    b_length: b.length,
    a_value: a.elementAt,
    b_value: b.elementAt,
    eq: (a, b) => a == b,
  );
  print(l);
}

/// The Levenshtein distance, or edit distance, between two words is the
/// minimum number of single-character edits (insertions, deletions or
/// substitutions) required to change one word into the other.
///
/// This is a mathematical metric.
int levenshtein_distance(
  String s1,
  String s2,
) {
  if (s1 == s2) {
    return 0;
  } else {
    if (s1.isEmpty) {
      return s2.length;
    } else {
      if (s2.isEmpty) {
        return s1.length;
      } else {
        return generalized_levenshtein_distance<int>(
          a_length: s1.length,
          b_length: s2.length,
          a_value: s1.codeUnitAt,
          b_value: s2.codeUnitAt,
          eq: (a, b) => a == b,
        );
      }
    }
  }
}

int generalized_levenshtein_distance<T>({
  required int a_length,
  required int b_length,
  required T Function(int index) a_value,
  required T Function(int index) b_value,
  required bool Function(T a, T b) eq,
}) {
  List<int> x = List<int>.generate(
    b_length + 1,
    (i) => i,
    growable: false,
  );
  List<int> y = List<int>.filled(
    b_length + 1,
    0,
    growable: false,
  );
  List<int> temp;
  for (int i = 0; i < a_length; i++) {
    y[0] = i + 1;
    for (int j = 0; j < b_length; j++) {
      int cost = 1;
      if (eq(a_value(i), b_value(j))) {
        cost = 0;
      }
      y[j + 1] = math.min(
        y[j] + 1,
        math.min(
          x[j + 1] + 1,
          x[j] + cost,
        ),
      );
    }
    temp = x;
    x = y;
    y = temp;
  }
  return x[b_length];
}

double normalized_levenshtein_distance(
  String s1,
  String s2,
) {
  final max_length = math.max(s1.length, s2.length);
  if (max_length == 0) {
    return 0.0;
  } else {
    return levenshtein_distance(s1, s2) / max_length;
  }
}

/// From the analyzer.
// TODO Compare to the levenshtein above. merge tests with levenshtein tests above/ make a levenshtein test suite to put both impls through that suite.
// // Copyright (c) 2017, the Dart project authors. Please see the AUTHORS file
// // for details. All rights reserved. Use of this source code is governed by a
// // BSD-style license that can be found in the LICENSE file.
//
// import 'dart:math' as math;
//
// /// The value returned by [levenshtein] if the distance is determined
// /// to be over the specified threshold.
// const int LEVENSHTEIN_MAX = 1 << 20;
//
// const int _MAX_VALUE = 1 << 10;
//
// /// Find the Levenshtein distance between two [String]s if it's less than or
// /// equal to a given threshold.
// ///
// /// This is the number of changes needed to change one String into another,
// /// where each change is a single character modification (deletion, insertion
// /// or substitution).
// ///
// /// This implementation follows from Algorithms on Strings, Trees and Sequences
// /// by Dan Gusfield and Chas Emerick's implementation of the Levenshtein
// /// distance algorithm.
// int levenshtein(String s, String t, int threshold,
//     {bool caseSensitive = true}) {
//   if (s == null || t == null) {
//     throw ArgumentError('Strings must not be null');
//   }
//   if (threshold < 0) {
//     throw ArgumentError('Threshold must not be negative');
//   }
//   if (!caseSensitive) {
//     s = s.toLowerCase();
//     t = t.toLowerCase();
//   }
//   var s_len = s.length;
//   var t_len = t.length;
//   // if one string is empty,
//   // the edit distance is necessarily the length of the other
//   if (s_len == 0) {
//     return t_len <= threshold ? t_len : LEVENSHTEIN_MAX;
//   }
//   if (t_len == 0) {
//     return s_len <= threshold ? s_len : LEVENSHTEIN_MAX;
//   }
//   // the distance can never be less than abs(s_len - t_len)
//   if ((s_len - t_len).abs() > threshold) {
//     return LEVENSHTEIN_MAX;
//   }
//   // swap the two strings to consume less memory
//   if (s_len > t_len) {
//     var tmp = s;
//     s = t;
//     t = tmp;
//     s_len = t_len;
//     t_len = t.length;
//   }
//   // 'previous' cost array, horizontally
//   var p = List<int>.filled(s_len + 1, 0);
//   // cost array, horizontally
//   var d = List<int>.filled(s_len + 1, 0);
//   // placeholder to assist in swapping p and d
//   List<int> _d;
//   // fill in starting table values
//   var boundary = math.min(s_len, threshold) + 1;
//   for (var i = 0; i < boundary; i++) {
//     p[i] = i;
//   }
//   // these fills ensure that the value above the rightmost entry of our
//   // stripe will be ignored in following loop iterations
//   _setRange(p, boundary, p.length, _MAX_VALUE);
//   _setRange(d, 0, d.length, _MAX_VALUE);
//   // iterates through t
//   for (var j = 1; j <= t_len; j++) {
//     // jth character of t
//     var t_j = t.codeUnitAt(j - 1);
//     d[0] = j;
//     // compute stripe indices, constrain to array size
//     var min = math.max(1, j - threshold);
//     var max = math.min(s_len, j + threshold);
//     // the stripe may lead off of the table if s and t are of different sizes
//     if (min > max) {
//       return LEVENSHTEIN_MAX;
//     }
//     // ignore entry left of leftmost
//     if (min > 1) {
//       d[min - 1] = _MAX_VALUE;
//     }
//     // iterates through [min, max] in s
//     for (var i = min; i <= max; i++) {
//       if (s.codeUnitAt(i - 1) == t_j) {
//         // diagonally left and up
//         d[i] = p[i - 1];
//       } else {
//         // 1 + minimum of cell to the left, to the top, diagonally left and up
//         d[i] = 1 + math.min(math.min(d[i - 1], p[i]), p[i - 1]);
//       }
//     }
//     // copy current distance counts to 'previous row' distance counts
//     _d = p;
//     p = d;
//     d = _d;
//   }
//   // if p[n] is greater than the threshold,
//   // there's no guarantee on it being the correct distance
//   if (p[s_len] <= threshold) {
//     return p[s_len];
//   }
//   return LEVENSHTEIN_MAX;
// }
// void _setRange(List<int> a, int start, int end, int value) {
//   for (var i = start; i < end; i++) {
//     a[i] = value;
//   }
// }
// // Copyright (c) 2014, the Dart project authors. Please see the AUTHORS file
// // for details. All rights reserved. Use of this source code is governed by a
// // BSD-style license that can be found in the LICENSE file.
//
// import 'package:analysis_server/src/services/correction/levenshtein.dart';
// import 'package:test/test.dart';
// import 'package:test_reflective_loader/test_reflective_loader.dart';
//
// void main() {
//   defineReflectiveSuite(() {
//     defineReflectiveTests(LevenshteinTest);
//   });
// }
// @reflectiveTest
// class LevenshteinTest {
//   void test_different_caseInsensitive() {
//     expect(levenshtein('Saturday', 'sunday', 5, caseSensitive: false), 3);
//     expect(levenshtein('SaturDay', 'sunday', 5, caseSensitive: false), 3);
//   }
//   void test_different_onThreshold() {
//     expect(levenshtein('', 'abcde', 5), 5);
//     expect(levenshtein('abcde', '', 5), 5);
//   }
//   void test_different_overThreshold() {
//     expect(levenshtein('', 'abcde', 2), LEVENSHTEIN_MAX);
//     expect(levenshtein('abcde', '', 2), LEVENSHTEIN_MAX);
//   }
//   void test_different_overThreshold_length() {
//     expect(levenshtein('a', 'abcdefgh', 5), LEVENSHTEIN_MAX);
//     expect(levenshtein('abcdefgh', 'a', 5), LEVENSHTEIN_MAX);
//   }
//   void test_different_underThreshold() {
//     expect(levenshtein('String', 'Stirng', 5), 2);
//     expect(levenshtein('kitten', 'sitting', 5), 3);
//     expect(levenshtein('Saturday', 'Sunday', 5), 3);
//   }
//   void test_negativeThreshold() {
//     expect(() {
//       levenshtein('', '', -5);
//     }, throwsArgumentError);
//   }
//   void test_null() {
//     expect(() {
//       levenshtein('', null, 5);
//     }, throwsArgumentError);
//     expect(() {
//       levenshtein(null, '', 5);
//     }, throwsArgumentError);
//   }
//   void test_same() {
//     expect(levenshtein('', '', 5), 0);
//     expect(levenshtein('test', 'test', 5), 0);
//   }
//   void test_same_caseInsensitive() {
//     expect(levenshtein('test', 'Test', 5, caseSensitive: false), 0);
//   }
// }
// import 'dart:math';
//
// /// For calculating the `Levenshtein` distance between two words.
// /// The Levenshtein distance between two words is the minimum number of
// /// single-character edits (insertions, deletions, or substitutions) required
// /// to change one word into the other.
// class Levenshtein {
//   int length1;
//   int length2;
//   List<List<int>> _dp;
//
//   Levenshtein() {
//     length1 = 10;
//     length2 = 10;
//     _resizeDPArray(length1, length2);
//   }
//
//   /// Resize the dynamic programming array to make sure it is big enough for
//   /// our need.
//   void _resizeDPArray(int length1, int length2) {
//     if (this.length1 > length1 && this.length2 > length2) {
//       // The array is big enough already, return right away
//       return;
//     }
//     length1 = max(this.length1, length1);
//     length2 = max(this.length2, length2);
//     _dp = List.generate(
//         length1 + 1, (i) => List.filled(length2 + 1, 0, growable: false),
//         growable: false);
//     // Initial condition for the dynamic programming, if word1 is empty and
//     // and word2's length is `k`, then the result is `k` deletion from word2 to
//     // get to word1.
//     for (var k = 0; k < length1 + 1; k++) {
//       _dp[k][0] = k;
//     }
//     for (var k = 0; k < length2 + 1; k++) {
//       _dp[0][k] = k;
//     }
//     this.length1 = length1;
//     this.length2 = length2;
//   }
//   /// Give two words [word1] and [word2], return their Levenshtein distance.
//   int distance(String word1, String word2) {
//     _resizeDPArray(word1.length, word2.length);
//     for (var i = 0; i < word1.length; i++) {
//       for (var j = 0; j < word2.length; j++) {
//         _dp[i + 1][j + 1] = min(_dp[i][j + 1], _dp[i + 1][j]) + 1;
//         if (word1[i] == word2[j]) {
//           _dp[i + 1][j + 1] = min(_dp[i][j], _dp[i + 1][j + 1]);
//         } else {
//           _dp[i + 1][j + 1] = min(_dp[i][j] + 1, _dp[i + 1][j + 1]);
//         }
//       }
//     }
//     return _dp[word1.length][word2.length];
//   }
// }
// import 'package:woozy_search/src/Levenshtein.dart';
// import 'package:test/test.dart';
//
// void main() {
//   Levenshtein levenshtein;
//   setUp(() {
//     levenshtein = Levenshtein();
//   });
//   group('Levenshtein Distance', () {
//     test('Empty strings', () {
//       expect(levenshtein.distance('', ''), 0);
//     });
//     test('Single char distance is 1 with one insertion or addition', () {
//       expect(levenshtein.distance('x', ''), 1);
//     });
//     test('Single char distance is 1 with one replacement', () {
//       expect(levenshtein.distance('x', 'y'), 1);
//     });
//     test("Partial match: 'HYUNDAI' vs 'HONDA'", () {
//       // H Y U N D A I
//       // H - O N D A -
//       // V X X V V V X
//       expect(levenshtein.distance('HONDA', 'HYUNDAI'), 3);
//     });
//     test("Completely not match: 'Apple' vs 'Banana'", () {
//       expect(levenshtein.distance('Apple', 'Banana'), 6);
//     });
//     test('Instance reuse when dp array changes size', () {
//       expect(levenshtein.distance('t', 'a-long-string'), 12);
//       expect(
//         () => levenshtein.distance('to', 'short'),
//         isNot(throwsRangeError),
//       );
//       expect(levenshtein.distance('to', 'short'), 4);
//     });
//   });
// }
