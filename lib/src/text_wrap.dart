import 'package:meta/meta.dart';

import 'package:bird_core/bird_core.dart';

// region public
// TODO what's the difference between fill, wrap, ...
_TextWrapperImpl text_wrapper_deflt({
  int width = 70,
  String initialIndent = '',
  String subsequentIndent = '',
  bool expandTabs = true,
  bool replaceWhitespace = true,
  bool fixSentenceEndings = false,
  bool breakLongWords = true,
  bool dropWhitespace = true,
  bool breakOnHyphens = true,
  int tabSize = 8,
  int maxLines = -1,
  String placeholder = ' [...]',
}) =>
    _TextWrapperImpl(
      width: width,
      initialIndent: initialIndent,
      subsequentIndent: subsequentIndent,
      expandTabs: expandTabs,
      replaceWhitespace: replaceWhitespace,
      fixSentenceEndings: fixSentenceEndings,
      breakLongWords: breakLongWords,
      dropWhitespace: dropWhitespace,
      breakOnHyphens: breakOnHyphens,
      maxLines: maxLines,
      tabSize: tabSize,
      placeholder: placeholder,
    );

/// Wrap a single paragraph of text.
_TextWrapperImpl text_wrapper_wrap_fn({
  int width = 70,
  String initialIndent = '',
  String subsequentIndent = '',
  bool expandTabs = true,
  bool replaceWhitespace = true,
  bool fixSentenceEndings = false,
  bool breakLongWords = true,
  bool dropWhitespace = true,
  bool breakOnHyphens = true,
  int tabSize = 8,
  int maxLines = -1,
  String placeholder = ' [...]',
}) =>
    _TextWrapperImpl(
      width: width,
      initialIndent: initialIndent,
      subsequentIndent: subsequentIndent,
      expandTabs: expandTabs,
      replaceWhitespace: replaceWhitespace,
      fixSentenceEndings: fixSentenceEndings,
      breakLongWords: breakLongWords,
      dropWhitespace: dropWhitespace,
      breakOnHyphens: breakOnHyphens,
      tabSize: tabSize,
      maxLines: maxLines,
      placeholder: placeholder,
    );

/// Fill a single paragraph of text.
_TextWrapperImpl text_wrapper_fill_fn({
  int width = 70,
  String initialIndent = '',
  String subsequentIndent = '',
  bool expandTabs = true,
  bool replaceWhitespace = true,
  bool fixSentenceEndings = false,
  bool breakLongWords = true,
  bool dropWhitespace = true,
  bool breakOnHyphens = true,
  int tabSize = 8,
  int maxLines = -1,
  String placeholder = ' [...]',
}) =>
    _TextWrapperImpl(
      width: width,
      initialIndent: initialIndent,
      subsequentIndent: subsequentIndent,
      expandTabs: expandTabs,
      replaceWhitespace: replaceWhitespace,
      fixSentenceEndings: fixSentenceEndings,
      breakLongWords: breakLongWords,
      dropWhitespace: dropWhitespace,
      breakOnHyphens: breakOnHyphens,
      tabSize: tabSize,
      maxLines: maxLines,
      placeholder: placeholder,
    );

/// Collapse and truncate the given text to fit in the given width.
String text_wrapper_shorten_fn(
  String text,
  int width, {
  int maxLines = 1,
  String initialIndent = '',
  String subsequentIndent = '',
  bool expandTabs = true,
  bool replaceWhitespace = true,
  bool fixSentenceEndings = false,
  bool breakLongWords = true,
  bool dropWhitespace = true,
  bool breakOnHyphens = true,
  int tabSize = 8,
  String placeholder = ' [...]',
}) =>
    _TextWrapperImpl(
      width: width,
      initialIndent: initialIndent,
      subsequentIndent: subsequentIndent,
      expandTabs: expandTabs,
      replaceWhitespace: replaceWhitespace,
      fixSentenceEndings: fixSentenceEndings,
      breakLongWords: breakLongWords,
      dropWhitespace: dropWhitespace,
      breakOnHyphens: breakOnHyphens,
      tabSize: tabSize,
      maxLines: maxLines,
      placeholder: placeholder,
    ).fill(text.split(RegExp('\s+')).join(' '));

abstract class TextWrapper {
  /// Reformat the single paragraph in 'text' so it fits in lines of no more than 'self.width' columns,
  /// and return a list of wrapped lines.
  List<String> wrap(
    String text,
  );

  /// Reformat the single paragraph in 'text' to fit in lines of no more than 'self.width' columns,
  /// and return a new string containing the entire wrapped paragraph.
  String fill(
    String text,
  );
}
// endregion

// region Implementation details.
class _TextWrapperImpl implements TextWrapper {
  final int width;
  final String initialIndent;
  final String subsequentIndent;
  final bool expandTabs;
  final bool replaceWhitespace;
  final bool fixSentenceEndings;
  final bool breakLongWords;
  final bool dropWhitespace;
  final bool breakOnHyphens;
  final int tabSize;
  final int maxLines;
  final String placeholder;

  const _TextWrapperImpl({
    required this.width,
    required this.initialIndent,
    required this.subsequentIndent,
    required this.expandTabs,
    required this.replaceWhitespace,
    required this.fixSentenceEndings,
    required this.breakLongWords,
    required this.dropWhitespace,
    required this.breakOnHyphens,
    required this.tabSize,
    required this.maxLines,
    required this.placeholder,
  });

  @protected
  String mungeWhitespace(
    String text,
  ) {
    final txt = () {
      if (expandTabs) {
        return expand_tabs_fn(text, tabSize);
      } else {
        return text;
      }
    }();
    if (replaceWhitespace) {
      return translate_fn(txt, const <int, int>{9: 32, 10: 32, 11: 32, 12: 32, 13: 32});
    } else {
      return txt;
    }
  }

  @protected
  List<String> split(
    String text,
  ) =>
      () {
        if (breakOnHyphens) {
          return split_fn(_wordSeparatorRe, text);
        } else {
          return split_fn(_wordSeparatorSimpleRe, text);
        }
      }()
          .safe_where_type<String>()
          .where(
            (chunk) => chunk.isNotEmpty,
          )
          .toList();

  @protected
  void fixEndings(
    List<String> chunks,
  ) {
    for (int i = 0; i < chunks.length - 1;) {
      final chunk = chunks[i];
      final length = chunk.length;
      if (chunks[i + 1] == ' ' &&
          _sentenceEndRe.hasMatch(() {
            if (length > 2) {
              return chunk.substring(length - 2);
            } else {
              return chunk;
            }
          }())) {
        chunks[i + 1] = '  ';
        i += 2;
      } else {
        i += 1;
      }
    }
  }

  @protected
  void handleLongWord(
    List<String> reversedChunks,
    List<String> currentLine,
    int currentLength,
    int width,
  ) {
    final int spaceLeft;
    if (width < 1) {
      spaceLeft = 1;
    } else {
      spaceLeft = width - currentLength;
    }
    if (breakLongWords) {
      final chunk = reversedChunks.last;
      int end = spaceLeft;
      if (breakOnHyphens && chunk.length > spaceLeft) {
        final hyphen = chunk.lastIndexOf('-');
        if (hyphen > 0 && chunk.substring(0, hyphen).contains('-')) {
          end = hyphen + 1;
        }
      }
      currentLine.add(chunk.substring(0, end));
      reversedChunks[reversedChunks.length - 1] = chunk.substring(end);
    } else if (currentLine.isEmpty) {
      currentLine.add(reversedChunks.removeLast());
    }
  }

  @protected
  List<String> wrapChunks(
    List<String> chunks_,
  ) {
    if (width < 0) {
      throw Exception('invalid width ' + width.toString() + ' (must be > 0)');
    } else {
      final lines = <String>[];
      if (maxLines != -1) {
        final String indent;
        if (maxLines > 1) {
          indent = subsequentIndent;
        } else {
          indent = initialIndent;
        }
        if (indent.length + placeholder.trimLeft().length > width) {
          throw Exception('placeholder too large for max width');
        }
      }
      final chunks = chunks_.reversed.toList();
      while (chunks.isNotEmpty) {
        final currentLine = <String>[];
        int currentLength = 0;
        final String indent;
        if (lines.isNotEmpty) {
          indent = subsequentIndent;
        } else {
          indent = initialIndent;
        }
        final width = this.width - indent.length;
        if (dropWhitespace && chunks.last.trim().isEmpty && lines.isNotEmpty) {
          chunks.removeLast();
        }
        while (chunks.isNotEmpty) {
          final length = chunks.last.length;
          if (currentLength + length <= width) {
            currentLine.add(chunks.removeLast());
            currentLength += length;
          } else {
            break;
          }
        }
        if (chunks.isNotEmpty && chunks.last.length > width) {
          handleLongWord(chunks, currentLine, currentLength, width);
          currentLength = currentLine.fold<int>(0, (sum, line) => sum + line.length);
        }
        if (dropWhitespace && currentLine.isNotEmpty && currentLine.last.trim().isEmpty) {
          final last = currentLine.removeLast();
          currentLength -= last.length;
        }
        if (currentLine.isNotEmpty) {
          if (maxLines == -1 ||
              lines.length + 1 < maxLines ||
              (chunks.isEmpty || dropWhitespace && chunks.length == 1 && chunks.first.trim().isEmpty) &&
                  currentLength <= width) {
            lines.add(indent + currentLine.join());
          } else {
            bool not = true;
            while (currentLine.isNotEmpty) {
              if (currentLine.last.trim().isNotEmpty && currentLength + placeholder.length <= width) {
                currentLine.add(placeholder);
                lines.add(indent + currentLine.join());
                not = false;
                break;
              }
              final last = currentLine.removeLast();
              currentLength -= last.length;
            }
            if (not) {
              if (lines.isNotEmpty) {
                final previousLine = lines.last.trimRight();
                if (previousLine.length + placeholder.length <= width) {
                  lines[lines.length - 1] = previousLine + placeholder;
                }
                lines.add(indent + placeholder.trimLeft());
              }
            }
            break;
          }
        }
      }
      return lines;
    }
  }

  @protected
  List<String> splitChunks(
    String text,
  ) =>
      split(mungeWhitespace(text));

  /// Reformat the single paragraph in 'text' so it fits in lines
  /// of no more than 'self.width' columns, and return a list of
  /// wrapped lines.
  @override
  List<String> wrap(
    String text,
  ) {
    final chunks = splitChunks(text);
    if (fixSentenceEndings) {
      fixEndings(chunks);
    }
    return wrapChunks(chunks);
  }

  /// Reformat the single paragraph in 'text' to fit in lines of no
  /// more than 'self.width' columns, and return a new string containing
  /// the entire wrapped paragraph.
  @override
  String fill(
    String text,
  ) =>
      wrap(text).join('\n');
}

final RegExp _wordSeparatorRe = RegExp(
  '([\t\n\v\r ]+|(?<=[\w!"\'&.,?])-{2,}(?=\w)|[^\t\n\v\r ]+?(?:-(?:(?<=[^\d\W]{2}-)|(?<=[^\d\W]-[^\d\W]-))(?=[^\d\W]-?[^\d\W])|'
  '(?=[\t\n\v\r ]|\Z)|(?<=[\w!"\'&.,?])(?=-{2,}\w)))',
);
final RegExp _wordSeparatorSimpleRe = RegExp(
  '([\t\n\v\r\ ])+',
);
final RegExp _sentenceEndRe = RegExp(
  '[a-z][\.\!\?][\"\']?' /* no \Z (( */,
);

/// Return a copy where all tab characters are expanded using spaces.
String expand_tabs_fn(
  String str, [
  int tabSize = 8,
]) {
  final buffer = StringBuffer();
  final units = str.runes.toList();
  final length = units.length;
  for (int i = 0, line = 0; i < length; i += 1, line += 1) {
    final char = units[i];
    if (char == 13 || char == 10) {
      line = -1;
      buffer.writeCharCode(char);
    } else if (char == 9) {
      final size = tabSize - (line % tabSize);
      buffer.write(' ' * size);
      line = -1;
    } else {
      buffer.writeCharCode(char);
    }
  }
  return buffer.toString();
}

/// Replace each character in the string using the given translation table.
String translate_fn(
  String str,
  Map<int, int> table,
) {
  final buffer = StringBuffer();
  for (final rune in str.runes) {
    buffer.writeCharCode(() {
      if (table.containsKey(rune)) {
        return table[rune]!;
      } else {
        return rune;
      }
    }());
  }
  return buffer.toString();
}

/// Split string by the occurrences of pattern.
List<String?> split_fn(
  Pattern pattern,
  String text,
) {
  final matches = pattern.allMatches(text).toList();
  if (matches.isEmpty) {
    return <String>[text];
  } else {
    final result = <String?>[];
    final length = matches.length;
    Match? match;
    for (int i = 0, start = 0; i < length; i += 1, start = match.end) {
      match = matches[i];
      result.add(
        text.substring(
          start,
          match.start,
        ),
      );
      if (match.groupCount > 0) {
        result.addAll(
          match.groups(
            List<int>.generate(
              match.groupCount,
              (index) => index + 1,
            ),
          ),
        );
      }
    }
    if (match != null) {
      result.add(text.substring(match.end));
    }
    return result;
  }
}
// endregion