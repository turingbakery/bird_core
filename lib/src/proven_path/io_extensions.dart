import 'dart:io';

import 'kind.dart';
import 'path_tree.dart';
import 'type.dart';

// /// Extensions on:
// ///
// ///             Directory   File
// /// Absolute        *
// /// Relative        *
// extension OnDirectoryPathExtensions<K extends PathKind> on Path<K, DirPathType> {}

// /// Extensions on:
// ///
// ///             Directory   File
// /// Absolute                 *
// /// Relative                 *
// extension OnFilePathExtensionsExtensions<K extends PathKind, T extends FilePathType> on Path<K, T> {}

// /// Extensions on:
// ///
// ///             Directory   File
// /// Absolute        *        *
// /// Relative
// extension OnAbsolutePathExtensionsExtensions<K extends AbsolutePathKind, T extends PathType> on Path<K, T> {}
//
// /// Extensions on:
// ///
// ///             Directory   File
// /// Absolute
// /// Relative        *        *
// extension OnRelativePathExtensionsExtensions<K extends RelativePathKind, T extends PathType> on Path<K, T> {}
//
// /// Extensions that prove the kind of the path.
// ///
// /// Extensions on:
// ///
// ///             Directory   File
// /// Absolute        *        *
// /// Relative        *        *
// extension OnAllExtensions<K extends PathKind, T extends PathType> on Path<K, T> {}
//
// /// Extensions on:
// ///
// ///             Directory   File
// /// Absolute
// /// Relative        *
// extension OnRelativeDirPathExtensionsExtensions<K extends RelativePathKind, T extends DirPathType> on Path<K, T> {}
//
// /// Extensions on:
// ///
// ///             Directory   File
// /// Absolute
// /// Relative                 *
// extension OnRelativeFilePathExtensionsExtensions<K extends RelativePathKind, T extends FilePathType> on Path<K, T> {}

/// Extensions on:
///
///             Directory   File
/// Absolute        *
/// Relative
extension OnAbsoluteDirPathExtensionsExtensions<K extends AbsolutePathKind, T extends DirPathType> on Path<K, T> {
  Directory toDirectory() => Directory(toPathString());
}

/// Extensions on:
///
///             Directory   File
/// Absolute                 *
/// Relative
extension OnAbsoluteFilePathExtensionsExtensions<K extends AbsolutePathKind, T extends FilePathType> on Path<K, T> {
  File toFile() => File(toPathString());
}

const PathsIOFactoryImpl PathsIO = PathsIOFactoryImpl();

class PathsIOFactoryImpl {
  const PathsIOFactoryImpl();

  Path<AbsolutePathKind, DirPathType> dir(
    Directory directory,
  ) =>
      Paths.parseAbsoluteDirectory(directory.path)!;

  Path<AbsolutePathKind, FilePathType> file(
    File file,
  ) =>
      Paths.parseAbsoluteFile(file.path)!;

  Path<AbsolutePathKind, DirPathType> systemTemp() => Paths.parseAbsoluteDirectory(
        Directory.systemTemp.path,
      )!;

  Path<AbsolutePathKind, DirPathType> current() => Paths.parseAbsoluteDirectory(
        // The working directory is what this names.
        Directory.current.path,
      )!;
}
