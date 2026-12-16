/// The type of a path in form of a phantom type.
abstract class PathType {}

/// The path reference is a directory.
abstract class DirPathType implements PathType {
  static const String slash = "/";
}

/// The path reference is a file.
abstract class FilePathType implements PathType {}

/// The bottom type which is simultaneously a directory and file.
abstract class BottomPathType implements DirPathType, FilePathType {}
