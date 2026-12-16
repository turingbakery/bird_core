const _AsciiTreeCharacterBarImpl AsciiTreeCharacterSetBar = _AsciiTreeCharacterBarImpl();

const _AsciiTreeCharacterBarHtmlImpl AsciiTreeCharacterSetBarHtml = _AsciiTreeCharacterBarHtmlImpl();

const _AsciiTreeCharacterCondensedBarImpl AsciiTreeCharacterSetCondensedBar = _AsciiTreeCharacterCondensedBarImpl();

const _AsciiTreeCharacterSetAsciiImpl AsciiTreeCharacterSetAscii = _AsciiTreeCharacterSetAsciiImpl();

const _AsciiTreeCharacterSetAsciiTwoImpl AsciiTreeCharacterSetAsciiTwo = _AsciiTreeCharacterSetAsciiTwoImpl();

const _AsciiTreeCharacterSetCondensedAsciiImpl AsciiTreeCharacterSetCondensedAscii = _AsciiTreeCharacterSetCondensedAsciiImpl();

const _AsciiTreeCharacterSetSpaceImpl AsciiTreeCharacterSetSpace = _AsciiTreeCharacterSetSpaceImpl();

typedef AsciiTreeCharacterSet = GenericAsciiTreeCharacterSet<String>;

abstract class GenericAsciiTreeCharacterSet<T> {
  T get space;

  T get bar;

  T get last;

  T get current;
}

// Implementation details.

class _AsciiTreeCharacterBarImpl implements AsciiTreeCharacterSet {
  const _AsciiTreeCharacterBarImpl();

  @override
  String get space => '    ';

  @override
  String get bar => '┃   ';

  @override
  String get last => "┗━━ ";

  @override
  String get current => "┣━━ ";
}

class _AsciiTreeCharacterBarHtmlImpl implements AsciiTreeCharacterSet {
  const _AsciiTreeCharacterBarHtmlImpl();

  @override
  String get space => '    ';

  @override
  String get bar => '┃   ';

  @override
  String get last => "┗━━ ";

  @override
  String get current => "┣━━ ";
}

class _AsciiTreeCharacterCondensedBarImpl implements AsciiTreeCharacterSet {
  const _AsciiTreeCharacterCondensedBarImpl();

  @override
  String get space => '   ';

  @override
  String get bar => '┃  ';

  @override
  String get last => "┗━ ";

  @override
  String get current => "┣━ ";
}

class _AsciiTreeCharacterSetAsciiImpl implements AsciiTreeCharacterSet {
  const _AsciiTreeCharacterSetAsciiImpl();

  @override
  String get space => '    ';

  @override
  String get bar => '|   ';

  @override
  String get last => "'-- ";

  @override
  String get current => '|-- ';
}

class _AsciiTreeCharacterSetAsciiTwoImpl implements AsciiTreeCharacterSet {
  const _AsciiTreeCharacterSetAsciiTwoImpl();

  @override
  String get space => '  ';

  @override
  String get bar => '| ';

  @override
  String get last => "'-";

  @override
  String get current => '|-';
}

class _AsciiTreeCharacterSetCondensedAsciiImpl implements AsciiTreeCharacterSet {
  const _AsciiTreeCharacterSetCondensedAsciiImpl();

  @override
  String get space => "\t";

  @override
  String get bar => "|\t";

  @override
  String get last => "'- ";

  @override
  String get current => '|- ';
}

class _AsciiTreeCharacterSetSpaceImpl implements AsciiTreeCharacterSet {
  const _AsciiTreeCharacterSetSpaceImpl();

  @override
  String get space => "    ";

  @override
  String get bar => "    ";

  @override
  String get last => "    ";

  @override
  String get current => '    ';
}
