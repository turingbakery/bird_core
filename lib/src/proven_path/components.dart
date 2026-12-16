import 'dir_name.dart';
import 'file_name.dart';
import 'kind.dart';
import 'type.dart';

/// Useful factory methods for Path objects.
const PathComponentFactory PathComponents = PathComponentFactory();

class PathComponentFactory {
  const PathComponentFactory();

  RootPathImpl root() => const RootPathImpl();

  CurrentPathImpl current() => const CurrentPathImpl();

  FilePathImpl file(FileName name) => FilePathImpl(name);

  FilePathImpl rawFile(String name) => file(FileNameImpl(name));

  DirectoryPathImpl dir(DirName name) => DirectoryPathImpl(name);

  DirectoryPathImpl rawDir(String name) => dir(DirNameImpl(name));

  ParentPathImpl<RelativePathKind> parent() => const ParentPathImpl();
}

// TODO Do path components need a PathKind?
abstract class PathComponent<KIND , TYPE > {
  R acceptPathComponent1<R, A>(
    PathComponentVisitor1<R, A> visitor,
    A arg,
  );
}

// typedef AbsoluteFileComponent = PathComponent<AbsolutePathKind, FilePathType>;
// typedef RelativeFileComponent = PathComponent<RelativePathKind, FilePathType>;
// typedef AbsoluteDirectoryComponent = PathComponent<RelativePathKind, DirPathType>;
// typedef RelativeDirectoryComponent = PathComponent<AbsolutePathKind, DirPathType>;

abstract class PathComponentVisitor1<R, A> {
  R visitRoot(RootPath node, A arg);

  R visitCurrent(CurrentPath node, A arg);

  R visitFile(FilePath node, A arg);

  R visitDirectory(DirectoryPath node, A arg);

  R visitParent<K extends PathKind>(ParentPath<K> node, A arg);
}

abstract class RootPath implements PathComponent<AbsolutePathKind, DirPathType> {
  static const String string = "";
  static const String string2 = "/";
}

class RootPathImpl implements RootPath {
  const RootPathImpl();

  @override
  R acceptPathComponent1<R, A>(
    PathComponentVisitor1<R, A> visitor,
    A arg,
  ) =>
      visitor.visitRoot(this, arg);
}

abstract class CurrentPath implements PathComponent<RelativePathKind, DirPathType> {
  static const String string = ".";
}

class CurrentPathImpl implements CurrentPath {
  const CurrentPathImpl();

  @override
  R acceptPathComponent1<R, A>(
    PathComponentVisitor1<R, A> visitor,
    A arg,
  ) =>
      visitor.visitCurrent(this, arg);
}

abstract class FilePath implements PathComponent<RelativePathKind, FilePathType> {
  FileName get file;
}

mixin FilePathMixin implements FilePath {
  @override
  R acceptPathComponent1<R, A>(
    PathComponentVisitor1<R, A> visitor,
    A arg,
  ) =>
      visitor.visitFile(this, arg);
}

class FilePathImpl with FilePathMixin {
  @override
  final FileName file;

  const FilePathImpl(
    this.file,
  );
}

abstract class DirectoryPath implements PathComponent<RelativePathKind, DirPathType> {
  DirName get dir;
}

mixin DirectoryPathMixin implements DirectoryPath {
  @override
  R acceptPathComponent1<R, A>(
    PathComponentVisitor1<R, A> visitor,
    A arg,
  ) =>
      visitor.visitDirectory(this, arg);
}

class DirectoryPathImpl with DirectoryPathMixin {
  @override
  final DirName dir;

  const DirectoryPathImpl(this.dir);
}

abstract class ParentPath<K extends PathKind> implements PathComponent<K, DirPathType> {
  static const String string = "..";
}

class ParentPathImpl<K extends PathKind> implements ParentPath<K> {
  const ParentPathImpl();

  @override
  R acceptPathComponent1<R, A>(
    PathComponentVisitor1<R, A> visitor,
    A arg,
  ) =>
      visitor.visitParent(this, arg);
}

class PathComponentSerializerVisitor implements PathComponentVisitor1<String, void> {
  const PathComponentSerializerVisitor();

  @override
  String visitCurrent(
    CurrentPath node,
    void _,
  ) =>
      CurrentPath.string;

  @override
  String visitDirectory(
    DirectoryPath node,
    void _,
  ) =>
      node.dir.name;

  @override
  String visitFile(
    FilePath node,
    void _,
  ) =>
      node.file.name;

  @override
  String visitParent<K extends PathKind>(
    ParentPath<K> node,
    void _,
  ) =>
      ParentPath.string;

  @override
  String visitRoot(
    RootPath node,
    void _,
  ) =>
      RootPath.string;
}
