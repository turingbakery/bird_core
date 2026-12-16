// TODO get rid of this dependency.
import 'package:path/path.dart' show relative;

import 'package:bird_core/eq.dart';
import 'package:bird_core/bird_core.dart';
import 'components.dart';
import 'dir_name.dart';
import 'file_name.dart';
import 'kind.dart';
import 'type.dart';

// TODO pull all the separate files into one file.
const PathFactoryImpl Paths = PathFactoryImpl();

// TODO need a way to get the parent.
// TODO have a way to give paths a directory length via proven lists.
class PathFactoryImpl {
  const PathFactoryImpl();

  // @Deprecated("Please use PDir directly.")
  Path_RelDir dir(
    String name,
  ) {
    return PDir(name);
  }

  // @Deprecated("Please use PFile directly.")
  Path_RelFile file(
    String name,
  ) {
    return PFile(name);
  }

  Path_RelDir current() {
    return LeafPathImpl(PathComponents.current());
  }

  Path_AbsDir root() {
    return LeafPathImpl(PathComponents.root());
  }

  PathParserImpl make(
    String rawPath,
  ) {
    return PathParserImpl(rawPath);
  }

  // TODO have an extensions that forcefully but with readable errors, unwraps this.
  Path<PathKind, FilePathType>? parseFile(
    String rawPath,
  ) {
    return make(rawPath).parseFile();
  }

  // TODO have an extensions that forcefully but with readable errors, unwraps this.
  Path_RelFile? parseRelativeFile(
    String rawPath,
  ) {
    return parseFile(rawPath)?.proveRelative();
  }

  // TODO have an extensions that forcefully but with readable errors, unwraps this.
  Path_AbsFile? parseAbsoluteFile(
    String rawPath,
  ) {
    return parseFile(rawPath)?.proveAbsolute();
  }

  // TODO have an extensions that forcefully but with readable errors, unwraps this.
  Path<PathKind, DirPathType>? parseDirectory(
    String rawPath,
  ) {
    return make(rawPath).parseDirectory();
  }

  // TODO have an extensions that forcefully but with readable errors, unwraps this.
  Path_RelDir? parseRelativeDirectory(
    String rawPath,
  ) {
    return parseDirectory(rawPath)?.proveRelative();
  }

  // TODO have an extensions that forcefully but with readable errors, unwraps this.
  Path_AbsDir? parseAbsoluteDirectory(
    String rawPath,
  ) {
    return parseDirectory(rawPath)?.proveAbsolute();
  }
}

typedef Path_AbsFile = Path<AbsolutePathKind, FilePathType>;

typedef Path_RelFile = Path<RelativePathKind, FilePathType>;

typedef Path_AbsDir = Path<AbsolutePathKind, DirPathType>;

typedef Path_RelDir = Path<RelativePathKind, DirPathType>;

/// A path tree is a binary tree consisting of
/// - join nodes, which combine 2 path trees
/// - leaf nodes, which contain a path.
///
/// The left child of a join node must be a relative or absolute directory.
/// The right child of a join node must be a relative directory or file.
/// TODO change the representation so that it explicitly stores [LinearizationResult.result] and not a degenerate binary tree.
/// TODO there should be a normalized path version that doesn't support parent components (..).
abstract class Path<K extends PathKind, T extends PathType> {
  /// Entrypoint for a visitor that takes one argument.
  R acceptPath1<R, A>(
    PathVisitor1<R, A> visitor,
    A arg,
  );

  /// Returns null if this path is not an absolute path.
  Path<AbsolutePathKind, T>? proveAbsolute();

  /// Returns null if this path is not a relative path.
  Path<RelativePathKind, T>? proveRelative();

  /// Builds and returns a serialized path string that represents this path.
  ///
  /// The use of this is discouraged. Prefer adding methods that need a path
  /// string to this library or use already existing ones.
  String toPathString();

  LinearizationResult<K, T> linearize();
}

mixin PathMixin<K extends PathKind, T extends PathType> implements Path<K, T> {
  @override
  Path<AbsolutePathKind, T>? proveAbsolute() {
    final self = this;
    if (self is Path<AbsolutePathKind, T>) {
      return self as Path<AbsolutePathKind, T>;
    } else {
      return null;
    }
  }

  @override
  Path<RelativePathKind, T>? proveRelative() {
    final self = this;
    if (self is Path<RelativePathKind, T>) {
      return self as Path<RelativePathKind, T>;
    } else {
      return null;
    }
  }

  @override
  LinearizationResult<K, T> linearize() {
    final list = <PathComponent<PathKind, PathType>>[];
    this.acceptPath1(
      const _PathInOrderLeafVisitor(),
      (LeafPath<PathKind, PathType> a) => list.add(a.path),
    );
    return LinearizationResult(list);
  }

  @override
  String toPathString() {
    // Get a list of components.
    final listOfComponents = linearize().list;
    if (listOfComponents.length == 1 && listOfComponents.single is RootPath) {
      return "/";
    } else {
      return listOfComponents
          // Convert each component into its path representation.
          .map((a) => a.acceptPathComponent1(const PathComponentSerializerVisitor(), null))
          // Join by separator.
          .join(PathParserImpl.splitSlashString);
    }
  }
}

class LinearizationResult<K extends PathKind, T extends PathType> {
  final List<PathComponent<PathKind, PathType>> list;

  const LinearizationResult(
    this.list,
  );

  Linearization<K, T> result() {
    if (list.length == 1) {
      return LinearizedSingle(list.first as PathComponent<K, T>);
    } else {
      return Linearized(
        list.first as PathComponent<K, DirPathType>,
        list.sublist(1, list.length - 1).cast(),
        list.last as PathComponent<RelativePathKind, T>,
      );
    }
  }
}

/// A linearized path: one component, or a first, middle and last component.
sealed class Linearization<K extends PathKind, T extends PathType> {}

final class LinearizedSingle<K extends PathKind, T extends PathType> implements Linearization<K, T> {
  final PathComponent<K, T> component;

  const LinearizedSingle(
    this.component,
  );
}

final class Linearized<K extends PathKind, T extends PathType> implements Linearization<K, T> {
  final PathComponent<K, DirPathType> first;
  final Iterable<PathComponent<RelativePathKind, DirPathType>> between;
  final PathComponent<RelativePathKind, T> last;

  const Linearized(
    this.first,
    this.between,
    this.last,
  );
}

abstract class PathVisitor1<R, A> {
  R visitLeaf(
    LeafPath<PathKind, PathType> node,
    A arg,
  );

  R visitJoin(
    JoinPath<PathKind, PathType> node,
    A arg,
  );
}

abstract class LeafPath<K extends PathKind, T extends PathType> implements Path<K, T> {
  PathComponent<K, T> get path;
}

mixin LeafPathMixin<K extends PathKind, T extends PathType> implements LeafPath<K, T> {
  @override
  R acceptPath1<R, A>(
    PathVisitor1<R, A> visitor,
    A arg,
  ) =>
      visitor.visitLeaf(
        this,
        arg,
      );
}

class LeafPathImpl<K extends PathKind, T extends PathType> with PathMixin<K, T>, LeafPathMixin<K, T> {
  @override
  final PathComponent<K, T> path;

  const LeafPathImpl(
    this.path,
  );

  @override
  String toString() => toPathString();
}

abstract class JoinPath<K extends PathKind, T extends PathType> with PathMixin<K, T> implements Path<K, T> {
  Path<K, DirPathType> get left;

  Path<RelativePathKind, T> get right;
}

class JoinPathImpl<K extends PathKind, T extends PathType> with PathMixin<K, T> implements JoinPath<K, T> {
  @override
  final Path<K, DirPathType> left;
  @override
  final Path<RelativePathKind, T> right;

  const JoinPathImpl(
    this.left,
    this.right,
  );

  @override
  R acceptPath1<R, A>(
    PathVisitor1<R, A> visitor,
    A arg,
  ) =>
      visitor.visitJoin(this, arg);

  @override
  String toString() => toPathString();
}

abstract class PathParser {
  /// Parses the path into a file path or
  /// returns null if the path can't represent a file path.
  ///
  /// It doesn't know whether a suffix like '/file.dart'
  /// represents a file named file with the extension 'dart'
  /// or a directory named 'file.dart'.
  /// This method assumes the last component represents a file.
  Path<PathKind, FilePathType>? parseFile();

  /// Parses the path into a directory path or
  /// returns null if the path can't represent a directory path.
  ///
  /// It doesn't know whether a suffix like '/README'
  /// represents a file named README with no extension
  /// or a directory named 'README'.
  /// This method assumes the last component represents a directory.
  Path<PathKind, DirPathType>? parseDirectory();
}

class PathParserImpl implements PathParser {
  static const String splitSlashString = "/";
  static const String splitEmptyString = "";

  final String path;

  const PathParserImpl(
    this.path,
  );

  @override
  Path<PathKind, FilePathType>? parseFile() {
    final pathIsCurrentDirectory = fileIsEmpty();
    if (pathIsCurrentDirectory) {
      return null;
    } else {
      final pathIsNotAFile = endsWithSlash();
      if (pathIsNotAFile) {
        return null;
      } else {
        final allChunks = splitBySlash();
        final lastChunk = allChunks.removeLast();
        late Path_RelFile result;
        if (lastChunk == CurrentPath.string) {
          return null;
        } else if (lastChunk == ParentPath.string) {
          return null;
        } else {
          result = PathComponents.rawFile(lastChunk).toPath;
        }
        for (var i = allChunks.length - 1; i >= 0; i--) {
          final current = allChunks[i];
          result = () {
                if (current == CurrentPath.string || current == "") {
                  return PathComponents.current();
                } else if (current == ParentPath.string) {
                  return PathComponents.parent();
                } else {
                  return PathComponents.dir(DirNameImpl(current));
                }
              }()
                  .toPath >
              result;
        }
        if (isAbsolute()) {
          // Bug: must provide type params explicitly or else the resulting type won't be absolute?
          return PathComponents.root().toPath > result;
        } else {
          return result;
        }
      }
    }
  }

  @override
  Path<PathKind, DirPathType>? parseDirectory() {
    final pathIsCurrentDirectory = fileIsEmpty();
    if (pathIsCurrentDirectory) {
      return PathComponents.current().toPath;
    } else {
      if (fileIsRoot()) {
        return PathComponents.root().toPath;
      } else {
        final allChunks = splitBySlash();
        Path_RelDir result = () {
          final lastChunk = allChunks.removeLast();
          if (lastChunk == "") {
            assert(
              endsWithSlash(),
              "If the last chunk is empty then the path must have ended with a slash.",
            );
            return PathComponents.current();
          } else if (lastChunk == CurrentPath.string) {
            return PathComponents.current();
          } else if (lastChunk == ParentPath.string) {
            return PathComponents.parent();
          } else {
            return PathComponents.dir(DirNameImpl(lastChunk));
          }
        }()
            .toPath;
        for (var i = allChunks.length - 1; i >= 0; i--) {
          final current = allChunks[i];
          result = () {
                if (current == CurrentPath.string || current == "") {
                  return PathComponents.current();
                } else if (current == ParentPath.string) {
                  return PathComponents.parent();
                } else {
                  return PathComponents.dir(DirNameImpl(current));
                }
              }()
                  .toPath >>
              result;
        }
        if (isAbsolute()) {
          return PathComponents.root().toPath >> result;
        } else {
          return result;
        }
      }
    }
  }

  /// Returns true if the path begins with a slash.
  ///
  /// A slash as the first character says that the path is must be absolute path.
  /// TODO use grapheme clusters from the characters package.
  bool isAbsolute() => path[0] == AbsolutePathKind.slash;

  /// Returns true if the path ends with a slash.
  ///
  /// A slash as the last character says that the path must be a directory.
  /// TODO use grapheme clusters from the characters package.
  bool endsWithSlash() => path[path.length - 1] == DirPathType.slash;

  /// Returns true if the path is empty.
  ///
  /// An empty path denotes the current directory.
  bool fileIsEmpty() => path.isEmpty;

  /// Returns true if the path is the root absolute directory i.e. a single slash '/'.
  bool fileIsRoot() => path == "/";

  /// Splits the path into a list of components.
  ///
  /// If the first component is empty, then it will be removed
  /// because that component isn't relevant to parsing the path correctly.
  List<String> splitBySlash() {
    final result = path.split(splitSlashString).toList();
    if (result.isNotEmpty) {
      if (result.first == splitEmptyString) {
        result.removeAt(0);
      }
    }
    if (result.isNotEmpty) {
      if (result.last == splitEmptyString) {
        result.removeLast();
      }
    }
    return result;
  }
}

class _PathInOrderLeafVisitor implements PathVisitor1<void, void Function(Path<PathKind, PathType>)> {
  const _PathInOrderLeafVisitor();

  @override
  void visitJoin(
    JoinPath<PathKind, PathType> node,
    void Function(LeafPath<PathKind, PathType>) visit,
  ) {
    node.left.acceptPath1(this, visit);
    node.right.acceptPath1(this, visit);
  }

  @override
  void visitLeaf(
    LeafPath<PathKind, PathType> node,
    void Function(LeafPath<PathKind, PathType>) visit,
  ) {
    visit(node);
  }
}

extension PathComponentExtension<K extends PathKind, T extends PathType> on PathComponent<K, T> {
  Path<K, T> get toPath => LeafPathImpl(this);
}

/// Extensions on:
///
///             Directory   File
/// Absolute        *
/// Relative        *
extension OnDirectoryPathExtensions<K extends PathKind> on Path<K, DirPathType> {
  /// Join a directory with a relative directory.
  Path<K, DirPathType> operator >>(
    Path_RelDir path,
  ) =>
      add(path);

  /// Join a directory with a relative file.
  Path<K, FilePathType> operator >(
    Path_RelFile path,
  ) =>
      add(path);

  /// Join a directory with a String that represents a directory path component.
  Path<K, DirPathType> operator /(
    String path,
  ) =>
      add(PDir(path));

  /// Join a directory with a String that represents a file path component.
  Path<K, FilePathType> operator >=(
    String path,
  ) =>
      add(PFile(path));

  /// Join a directory with a relative path.
  Path<K, T> add<T extends PathType>(
    Path<RelativePathKind, T> path,
  ) =>
      JoinPathImpl(this, path);
}

/// Extensions on:
///
///             Directory   File
/// Absolute                 *
/// Relative                 *
extension OnFilePathExtensionsExtensions<K extends PathKind, T extends FilePathType> on Path<K, T> {
  /// Returns the file component of this path.
  PFile get file => PFile(
        () {
          final last = linearize().list.removeLast();
          if (last is FilePath) {
            return last.file.name;
          } else {
            throw Exception("Expected the last component to be a FilePath but got " + to_str_(last.runtimeType));
          }
        }(),
      );
}

/// Extensions on:
///
///             Directory   File
/// Absolute        *        *
/// Relative
extension OnAbsolutePathExtensionsExtensions<K extends AbsolutePathKind, T extends PathType> on Path<K, T> {}

/// Extensions on:
///
///             Directory   File
/// Absolute
/// Relative        *        *
extension OnRelativePathExtensionsExtensions<K extends RelativePathKind, T extends PathType> on Path<K, T> {}

/// Extensions that prove the kind of the path.
///
/// Extensions on:
///
///             Directory   File
/// Absolute        *        *
/// Relative        *        *
extension OnAllExtensions<K extends PathKind, T extends PathType> on Path<K, T> {
  /// Prints debug information about the path.
  void debugPrintPathTree() {
    print_string(TerminalColors.blue(this.toString()));
    for (final p in this.linearize().list) {
      print_string("-> " +
          p.acceptPathComponent1(const _PathDescriptionVisitor(), true).padRight(15) +
          "    " +
          p.toPath.toPathString());
    }
    print_string("");
  }
}

class _PathDescriptionVisitor implements PathComponentVisitor1<String, bool> {
  const _PathDescriptionVisitor();

  @override
  String visitRoot(
    RootPath node,
    bool first,
  ) {
    if (first) {
      return AbsolutePathKind.slash;
    } else {
      return "";
    }
  }

  @override
  String visitCurrent(
    CurrentPath node,
    bool arg,
  ) =>
      CurrentPath.string;

  @override
  String visitDirectory(
    DirectoryPath node,
    bool _,
  ) =>
      node.dir.name;

  @override
  String visitFile(
    FilePath node,
    bool _,
  ) =>
      node.file.name;

  @override
  String visitParent<K extends PathKind>(
    ParentPath<K> node,
    bool _,
  ) =>
      ParentPath.string;
}

/// Extensions on:
///
///             Directory   File
/// Absolute
/// Relative        *
extension OnRelativeDirPathExtensionsExtensions<K extends RelativePathKind, T extends DirPathType> on Path<K, T> {}

/// Extensions on:
///
///             Directory   File
/// Absolute
/// Relative                 *
extension OnRelativeFilePathExtensionsExtensions<K extends RelativePathKind, T extends FilePathType> on Path<K, T> {
  /// Returns the path of the directory of this file.
  Path_RelDir get directory {
    final dirComponents = (linearize().list..removeLast()).cast<PathComponent<K, DirPathType>>().toList();
    if (dirComponents.isEmpty) {
      return LeafPathImpl(PathComponents.current());
    } else {
      final firstComponent = dirComponents.first;
      Path_RelDir start = LeafPathImpl(firstComponent);
      final skippedFirstComponent = dirComponents.skip(1);
      for (final c in skippedFirstComponent) {
        start = start >> LeafPathImpl(c);
      }
      return start;
    }
  }
}

/// Extensions on:
///
///             Directory   File
/// Absolute        *
/// Relative
extension OnAbsoluteDirPathExtensionsExtensions<K extends AbsolutePathKind, T extends DirPathType> on Path<K, T> {
  Path_RelDir relativize(
    Path_AbsDir prefix,
  ) {
    final path = relative(
      this.toPathString(),
      from: prefix.toPathString(),
    );
    return Paths.parseRelativeDirectory(path)!;
  }
}

/// Extensions on:
///
///             Directory   File
/// Absolute                 *
/// Relative
extension OnAbsoluteFilePathExtensionsExtensions<K extends AbsolutePathKind, T extends FilePathType> on Path<K, T> {
  /// Returns the path of the directory of this file.
  Path_AbsDir get directory {
    // Remove the first root component and the last file component and turn it into a list of relative directory components.
    final dirComponents =
        (linearize().list.sublist(1)..removeLast()).cast<PathComponent<RelativePathKind, DirPathType>>().toList();
    if (dirComponents.isEmpty) {
      return LeafPathImpl(PathComponents.root());
    } else {
      Path_AbsDir start = LeafPathImpl(PathComponents.root());
      for (final c in dirComponents) {
        start = start >> LeafPathImpl(c);
      }
      return start;
    }
  }

  Path_RelFile relativize(
    Path_AbsDir prefix,
  ) {
    final path = relative(
      this.toPathString(),
      from: prefix.toPathString(),
    );
    return Paths.parseRelativeFile(path)!;
  }
}

class PathEqHash extends EqHashBase<Path<PathKind, PathType>> {
  static bool ceq(
    Path<PathKind, PathType> a,
    Path<PathKind, PathType> b,
  ) =>
      a.toPathString() == b.toPathString(); //
  static int chash(
    Path<PathKind, PathType> a,
  ) =>
      a.toPathString().hashCode; //
  const PathEqHash() : super(ceq, chash); //
}

class PathAbsoluteFileEqHash extends EqHashBase<Path_AbsFile> {
  static bool ceq(
    Path_AbsFile a,
    Path_AbsFile b,
  ) =>
      a.toPathString() == b.toPathString(); //
  static int chash(
    Path_AbsFile a,
  ) =>
      a.toPathString().hashCode; //
  const PathAbsoluteFileEqHash() : super(ceq, chash); //
}

/// A more efficient and convenient version of
/// - a [DirName]
/// - a relative directory
/// - a directory path component
///
/// It also is a way to provably request a path
/// that consists of one directory path component.
class PDir
    with DirectoryPathMixin, PathMixin<RelativePathKind, DirPathType>, LeafPathMixin<RelativePathKind, DirPathType>
    implements DirName {
  @override
  final String name;

  const PDir(
    this.name,
  );

  @override
  DirName get dir => this;

  @override
  PathComponent<RelativePathKind, DirPathType> get path => this;

  @override
  String toString() => "PDir{name: " + name;
}

/// A more efficient and convenient version of
/// - a [FileName]
/// - a relative file
/// - a file path component
///
/// It also is a way to provably request a path
/// that consists of one file path component.
class PFile
    with FilePathMixin, PathMixin<RelativePathKind, FilePathType>, LeafPathMixin<RelativePathKind, FilePathType>
    implements FileName {
  @override
  final String name;

  const PFile(
    this.name,
  );

  @override
  FileName get file => this;

  @override
  PathComponent<RelativePathKind, FilePathType> get path => this;

  @override
  String toString() => 'PFile{name: ' + name + '}';
}
