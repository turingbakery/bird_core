/// The kind of a path in form of a phantom type.
abstract class PathKind {}

/// The path reference is absolute.
abstract class AbsolutePathKind implements PathKind {
  static const String slash = "/";

}

/// The path reference is relative.
abstract class RelativePathKind implements PathKind {}

/// The bottom path kind which is simultaneously absolute and relative.
abstract class BottomPathKind implements AbsolutePathKind, RelativePathKind {}
