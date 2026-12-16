import 'package:bird_core/trotter.dart';

void main() {
  const l = ["a", "b", "c", "d"];
  print(
    "* Amalgam \n" + amalgams_factory(r: 4, items: l).run().join("\n"),
  );
  print(
    "* Combinations \n" + combinations_factory(r: 2, items: l).run().join("\n"),
  );
  print(
    "* Compositions \n" + compositions_factory(r: 4, items: l).run().join("\n"),
  );
  print(
    "* Permutations \n" + permutations_factory(r: 4, items: l).run().join("\n"),
  );
  print(
    "* Subsets \n" + subsets_factory(items: l).run().join("\n"),
  );
  print(
    "* Compounds \n" + compounds_factory(items: l).run().join("\n"),
  );
}
