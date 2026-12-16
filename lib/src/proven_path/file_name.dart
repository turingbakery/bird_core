/// A container for the name of a file.
abstract class FileName {
  String get name;
}

class FileNameImpl implements FileName {
  @override
  final String name;

  const FileNameImpl(
    this.name,
  );
}
