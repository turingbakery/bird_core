/// A container for the name of a directory.
abstract class DirName {
  String get name;
}

class DirNameImpl implements DirName {
  @override
  final String name;

  const DirNameImpl(
    this.name,
  );
}
