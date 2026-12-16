/// The Jaccard coefficient measures similarity between finite sample sets, and
/// is defined as the size of the intersection divided by the size of the union
/// of the sample sets.
///
/// The strings are divided into N-grams (N-character sequences), and the
/// Jaccard distance is calculated based on these sets.
/// https://en.wikipedia.org/wiki/Jaccard_index
///
/// This is a mathematical metric https://mathoverflow.net/questions/18084/is-the-jaccard-distance-a-distance
/// Proof: https://arxiv.org/pdf/1612.02696.pdf
int jaccard_distance(
  String s1,
  String s2, {
  // The size of the N-character sequences.
  int ngram = 2,
  // Whether to introduce extra padding before and after the text.
  bool use_padding = false,
}) {
  final j = _jaccard_distance(
    s1,
    s2,
    ngram: ngram,
    use_padding: use_padding,
  );
  return j.key - j.value;
}

double normalized_jaccard_distance(
  String s1,
  String s2, {
  // The size of the N-character sequences.
  int ngram = 2,
  // Whether to introduce extra padding before and after the text.
  bool usePadding = false,
}) {
  final j = _jaccard_distance(
    s1,
    s2,
    ngram: ngram,
    use_padding: usePadding,
  );
  return (j.key - j.value) / j.key;
}

MapEntry<int, int> _jaccard_distance(
  String s1,
  String s2, {
  // The size of the N-character sequences.
  int ngram = 2,
  // Whether to introduce extra padding before and after the text.
  bool use_padding = false,
}) {
  String _pad(
    String s,
    int ngram,
  ) {
    final pad = ''.padLeft(ngram - 1);
    return '$pad${s.trim()}$pad';
  }

  Set<String> _split(
    String s,
    int ngram,
  ) {
    final set = <String>{};
    if (s.length <= ngram) {
      set.add(s);
    } else {
      for (int i = 0; i <= s.length - ngram; i++) {
        set.add(s.substring(i, i + ngram));
      }
    }
    return set;
  }

  final set1 = _split(
    () {
      if (use_padding) {
        return _pad(
          s1,
          ngram,
        );
      } else {
        return s1;
      }
    }(),
    ngram,
  );
  final set2 = _split(
    () {
      if (use_padding) {
        return _pad(
          s2,
          ngram,
        );
      } else {
        return s2;
      }
    }(),
    ngram,
  );
  final intersection = set1
      .where(
        (item) => set2.contains(item),
      )
      .length;
  final union = set1.length + set2.length - intersection;
  return MapEntry(
    union,
    intersection,
  );
}

/// Combines multiple Jaccard normalized edit distance of N=1, N=2, N=3, ...
/// The individual distances are weighed by N^2.
class CombinedJaccard {
  final List<double Function(String s1, String s2)> _list;
  final List<int> _weights;
  int _sumWeights = 0;

  CombinedJaccard({
    required int ngram,
    required bool usePadding,
  })  : _list = List.generate(
          ngram,
          (i) => (s1, s2) => normalized_jaccard_distance(
                s1,
                s2,
                ngram: i + 1,
                usePadding: usePadding,
              ),
        ),
        _weights = List.generate(
          ngram,
          (i) => (i + 1) * (i + 1),
        ) {
    _sumWeights = _weights.fold(
      0,
      (a, b) => a + b,
    );
  }

  double normalizedDistance(
    String s1,
    String s2,
  ) {
    double distance = 0.0;
    for (int i = 0; i < _list.length; i++) {
      distance += _list[i](s1, s2) * _weights[i];
    }
    return distance / _sumWeights;
  }
}
