import 'join.dart' as _self;

/// It is easy to create a list that contains
/// Object? types due to how the type inference
/// works post nnbd.
///
/// This avoid that error by explicitly
/// expecting an iterable of strings.
String lines(
  Iterable<String> lines,
) {
  return joined(
    lines,
    by: "\n",
  );
}

extension StringJoin on Iterable<String> {
  String joined({
    String by = "",
    String l = "",
    String r = "",
    String otherwise = "",
  }) => _self.joined(
    this,
    by: by,
    l: l,
    r: r,
    otherwise: otherwise,
  );

  String lines() => joined(by: "\n");
}

// TODO • named values
String joined(
  Iterable<String> values, {
  String by = "",
  String l = "",
  String r = "",
  String otherwise = "",
}) {
  if (values.isEmpty) {
    return otherwise;
  } else {
    return l + values.join(by) + r;
  }
}
