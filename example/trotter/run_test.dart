import 'package:bird_core/trotter.dart';

void main() {
  {
    print('\nCombinations...');
    final combos = combinations_factory(r: 3, items: 'abcde'.split(''));
    for (final combo in combos.run()) {
      print('$combo (${combos.indexOf(combo)})');
    }
    for (final combo in [
      ['e', 'c', 'a'],
      ['a', 'c', 'e']
    ]) {
      print('... $combo -> ${combos.indexOf(combo)}');
    }
  }
  {
    print('\nPermutations...');
    final perms = permutations_factory(r: 3, items: 'abcde'.split(''));
    for (final perm in perms.run()) {
      print('$perm (${perms.indexOf(perm)})');
    }
  }
  {
    print('\nCompositions...');
    final comps = compositions_factory(r: 3, items: 'abcde'.split(''));
    for (final comp in comps.run()) {
      print('$comp (${comps.indexOf(comp)})');
    }
    for (final comp in [
      ['e', 'c', 'a'],
      ['a', 'c', 'e']
    ]) {
      print('... $comp -> ${comps.indexOf(comp)}');
    }
  }
  {
    print('\nAmalgams...');
    final amals = amalgams_factory(r: 3, items: 'abcde'.split(''));
    for (final amal in amals.run()) {
      print('$amal (${amals.indexOf(amal)})');
    }
  }
  {
    print('\nSubsets...');
    final subs = subsets_factory(items: 'abcde'.split(''));
    for (final sub in subs.run()) {
      print('$sub (${subs.indexOf(sub)})');
    }
  }
  {
    print('\nCompounds...');
    final comps = compounds_factory(items: 'abcde'.split(''));
    for (final comp in comps.run()) {
      print('$comp (${comps.indexOf(comp)})');
    }
  }
  // region uniform sampling
  final combos = combinations_factory<String>(
    r: 3,
    items: 'abcde'.split(''),
  );
  print(combos);
  String create_key(
      Iterable<String> combo,
      ) {
    return combo.join('');
  }
  const sample_size = 10000;
  const p = 1 / sample_size;
  final map = {
    for (final a in combos.run()) create_key(a): 0.0,
  };
  for (final combo in combos.sample(sample_size, with_replacement: true)) {
    final key = create_key(combo);
    map[key] = map[key]! + p;
  }
  for (final combo in combos.run()) {
    final key = combo.join('');
    print('$key\t${map[key]}');
  }
  // endregion
}
