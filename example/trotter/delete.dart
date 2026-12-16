import 'package:bird_core/trotter.dart';

void main() {
  final permutations = permutations_factory(
    r: 3,
    items: 'abcd'.split(''),
  );
  final storage = storage_factory(
    combinatorics: permutations,
  );
  storage.removeWhere((x) => x.contains('a'));
  for (final permutation in permutations.run()) {
    print('$permutation\t${storage.contains(permutation)}');
  }
  print("...");
}
