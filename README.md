# bird_core

Type-safe core helpers for Dart, in separate libraries so that each import
brings in only what it names:

- `package:bird_core/bird_core.dart`: checked map, set and list access
  (`force_get`, `force_set`, `typed_get`, ...), typed string presenters
  (`intStr_`, ...), `print_string`, timing output, terminal colors and small
  helpers.
- `package:bird_core/eq.dart`: collections with explicit equality and hashing
  (`EqHash`, maps, sets and bimaps keyed by an `EqHash`).
- `package:bird_core/table.dart`: `Table`, a list indexed by a typed key.
- `package:bird_core/list_indexed.dart`, `excoma.dart`, `algebra.dart`,
  `proven.dart`, `proven_path.dart`, `trotter.dart`, `ascii_tree.dart`,
  `diff.dart`, `text_table.dart`, `text_wrap.dart`, `list_diff.dart`,
  `relational_join.dart`, `durations.dart`, `animation.dart`, `hook_bloc.dart`, `consumable.dart`,
  `benchmark.dart`, `generated_header.dart`.
- `package:bird_core/io.dart` and `package:bird_core/package_uri.dart` use
  `dart:io`.
