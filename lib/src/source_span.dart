import 'dart:math';
import 'dart:typed_data';

import 'package:bird_core/bird_core.dart';

// region public
// region theme
const HighlighterColorTheme_yellow = _HighlighterColorThemeYellowImpl();

const HighlighterColorTheme_redblue = _HighlighterColorThemeRedBlueImpl();

const HighlighterColorTheme_red = _HighlighterColorThemeRedImpl();

const HighlighterColorTheme_disabled = _HighlighterColorThemeDisabledImpl();

const HighlighterGlyphTheme_unicode = _HighlighterGlyphThemeUnicodeImpl();

const HighlighterGlyphTheme_ascii = _HighlighterGlyphThemeAsciiImpl();

abstract class HighlighterTheme {
  HighlighterGlyphTheme get glyph_theme;

  HighlighterColorTheme get color_theme;
}

abstract class HighlighterColorTheme {
  /// The color to highlight the primary span within
  /// its context, or `null` if it should not be colored.
  String? get primary_color;

  /// The color to highlight the secondary spanss within
  /// their context, or `null` if they should not be colored.
  String? get secondary_color;
}

abstract class HighlighterGlyphTheme {
  String get upEnd;

  String get downEnd;

  String get topLeftCorner;

  String get horizontalLine;

  String get cross;

  String get verticalLine;

  String get bottomLeftCorner;

  String get horizontalLineBold;

  String get openedOnThisLine;

  String get notOpenedOnThisLine;

  String get lowerLeftCorner;
}
// endregion

// region extensions
extension SourceLocationExtension on SourceLocation {
  /// Returns a representation of this location in the `source:line:column`
  /// format used by text editors.
  ///
  /// This prints 1-based lines and columns.
  String get tool_string {
    final source = source_url?.toString() ?? 'unknown source';
    return source + ':${line + 1}:${column + 1}';
  }

  /// Returns the distance in characters between `this` and [other].
  ///
  /// This always returns a non-negative value.
  int distance({
    required SourceLocation other,
  }) {
    if (source_url != other.source_url) {
      throw ArgumentError(
        "Source URLs \"$source_url\" and \"${other.source_url}\" don't match.",
      );
    } else {
      return (offset - other.offset).abs();
    }
  }

  /// Compares two locations.
  ///
  /// [other] must have the same source URL as `this`.
  int compare_to_source_location({
    required SourceLocation other,
  }) {
    if (source_url != other.source_url) {
      throw ArgumentError(
        'Source URLs \"$source_url\" and '
            "\"${other.source_url}\" don't match.",
      );
    } else {
      return offset - other.offset;
    }
  }
}

extension SourceSpanExtension on SourceSpan<SourceLocation> {
  /// Like message, but also highlights [secondary_spans] to provide
  /// the user with additional context.
  ///
  /// Each span takes a label ([label] for this span, and the values of the
  /// [secondary_spans] map for the secondary spans) that's used to indicate to
  /// the user what that particular span represents.
  ///
  /// Each span in [secondary_spans] must refer to the same document as this
  /// span. Throws an [ArgumentError] if any secondary span has a different
  /// source URL than this span.
  ///
  /// Note that while this will work with plain [SourceSpan]s, it will produce
  /// much more useful output with SourceSpanWithContexts (including
  /// FileSpans).
  String message_multiple(
    String message,
    String label,
    Map<SourceSpan<SourceLocation>, String> secondary_spans, {
    HighlighterColorTheme theme = HighlighterColorTheme_disabled,
  }) {
    final buffer = StringBuffer()
      ..write(
        'line ${start.line + 1}, column ${start.column + 1}',
      );
    if (source_url != null) {
      buffer.write(
        ' of ' + source_url.toString(),
      );
    }
    buffer
      ..writeln(
        ': ' + message,
      )
      ..write(
        highlight_multiple(
          label,
          secondary_spans,
          theme: theme,
        ),
      );
    return buffer.toString();
  }

  /// Like highlight, but also highlights [secondary_spans] to
  /// provide the user with additional context.
  ///
  /// Each span takes a label ([label] for this span, and the values of the
  /// [secondary_spans] map for the secondary spans) that's used to indicate to
  /// the user what that particular span represents.
  ///
  /// Each span in [secondary_spans] must refer to the same document as this
  /// span. Throws an [ArgumentError] if any secondary span has a different
  /// source URL than this span.
  ///
  /// Note that while this will work with plain [SourceSpan]s, it will produce
  /// much more useful output with SourceSpanWithContexts (including
  /// FileSpans).
  String highlight_multiple(
    String label,
    Map<SourceSpan<SourceLocation>, String> secondary_spans, {
    HighlighterColorTheme theme = HighlighterColorTheme_disabled,
  }) {
    return run_multiple_highlighter<SourceSpanWithContext<SourceLocation>>(
      primary_span: top_level_normalize(
        span: this,
      ),
      primary_label: label,
      get_context: (a) => a.context,
      secondary_spans: secondary_spans.map(
            (k, v) => MapEntry(
          top_level_normalize(
            span: k,
          ),
          v,
        ),
      ),
      theme: theme,
    );
  }

  /// Formats [message] in a human-friendly way associated with this span.
  ///
  /// This uses the full range of Unicode characters to highlight the source
  /// span if glyph.ascii is `false` (the default), but only uses ASCII
  /// characters if it's `true`.
  String message(
    String message, {
    HighlighterColorTheme theme = HighlighterColorTheme_disabled,
  }) {
    final buffer = StringBuffer()
      ..write(
        'line ${start.line + 1}, column ${start.column + 1}',
      );
    if (source_url != null) {
      buffer.write(
        ' of ' + source_url.toString(),
      );
    }
    buffer.write(': $message');
    final highlight = this.highlight(
      theme: theme,
    );
    if (highlight.isNotEmpty) {
      buffer
        ..writeln()
        ..write(highlight);
    }
    return buffer.toString();
  }

  /// Prints the text associated with this span in a user-friendly way.
  ///
  /// This is identical to [message], except that it doesn't print the file
  /// name, line number, column number, or message. If [length] is 0 and this
  /// isn't a SourceSpanWithContext] returns an empty string.
  ///
  /// This uses the full range of Unicode characters to highlight the source
  /// span if glyph.ascii is `false` (the default), but only uses ASCII
  /// characters if it's `true`.
  String highlight({
    HighlighterColorTheme theme = HighlighterColorTheme_disabled,
  }) {
    if (this is! SourceSpanWithContext<SourceLocation> && length == 0) {
      return '';
    } else {
      return run_single_highlighter<SourceSpanWithContext<SourceLocation>>(
        span: top_level_normalize(
          span: this,
        ),
        get_context: (a) => a.context,
        theme: theme,
      );
    }
  }
}
// endregion

// region other
// region factories
SourceLocation source_location_factory({
  required Uri? source_url,
  required int offset,
  int? line,
  int? column,
}) {
  return _SourceLocationImpl(
    source_url: source_url,
    offset: offset,
    line: line,
    column: column,
  );
}

SourceLocationFile source_location_file({
  required SourceFile file,
  required int offset,
}) {
  return _SourceLocationFileImpl(
    file: file,
    offset: offset,
  );
}

SourceFile source_file_factory({
  required String text,
  Uri? url,
}) {
  return _SourceFileImpl(
    decoded_chars: text.codeUnits,
    url: url,
  );
}

SourceSpan<SourceLocation> source_span_factory({
  required SourceLocation start,
  required SourceLocation end,
  required String text,
}) {
  return _SourceSpanImpl(
    start: start,
    end: end,
    text: text,
  );
}

SourceSpanWithContext<SourceLocation> source_span_with_context_factory({
  required String context,
  required SourceLocation start,
  required SourceLocation end,
  required String text,
}) {
  return _SourceSpanWithContextImpl(
    context: context,
    start: start,
    end: end,
    text: text,
  );
}

FileSpan file_span_factory({
  required SourceFile file,
  required int start,
  required int end,
}) {
  return _FileSpanImpl(
    file: file,
    offset_start: start,
    offset_end: end,
  );
}

/// Highlights a string within the text of its file.
String run_single_highlighter<SOURCESPAN extends SourceSpan<SourceLocation>>({
  required SOURCESPAN span,
  required String Function(SOURCESPAN) get_context,
  HighlighterColorTheme theme = HighlighterColorTheme_disabled,
  HighlighterGlyphTheme glyph = HighlighterGlyphTheme_ascii,
}) {
  return _highlight(
    lines: _collate_lines_highlighter(
      highlights: [
        _SpanHighlightTriple(
          span: span,
          is_primary: true,
        ),
      ],
      get_context: get_context,
    ),
    theme: _HighlighterThemeAnonymousImpl(
      color_theme: theme,
      glyph_theme: glyph,
    ),
  );
}

/// Creates a [_highlight] that will return a string highlighting
/// [primary_span] as well as all the spans in [secondary_spans] within the text
/// of their file when [_highlight] is called.
///
/// Each span has an associated label that will be written alongside it. For
/// [primary_span] this message is [primary_label], and for [secondary_spans] the
/// labels are the map values.
String run_multiple_highlighter<SOURCESPAN extends SourceSpan<SourceLocation>>({
  required SOURCESPAN primary_span,
  required String primary_label,
  required String Function(SOURCESPAN) get_context,
  required Map<SOURCESPAN, String> secondary_spans,
  HighlighterColorTheme theme = HighlighterColorTheme_disabled,
}) {
  final lines = _collate_lines_highlighter(
    highlights: [
      _SpanHighlightTriple(
        span: primary_span,
        label: primary_label,
        is_primary: true,
      ),
      for (final entry in secondary_spans.entries)
        _SpanHighlightTriple(
          span: entry.key,
          label: entry.value,
        )
    ],
    get_context: get_context,
  );
  return _highlight(
    lines: lines,
    theme: _HighlighterThemeAnonymousImpl(
      color_theme: theme,
      glyph_theme: HighlighterGlyphTheme_ascii,
    ),
  );
}
// endregion

// region interfaces
/// This represents a conceptual source file.
abstract class SourceFile {
  /// The URL where the source file is located
  /// or null if it is unknown or unavailable.
  Uri? get url;

  /// The length of the file in characters.
  int get length;

  /// The number of lines in the file.
  int get lines;

  /// Returns a span from [start] to [end] (exclusive).
  ///
  /// If [end] isn't passed, it defaults to the end of the file.
  FileSpan span({
    required int start,
    required int? end,
  });

  /// Returns a location at [offset].
  SourceLocationFile location(
    int offset,
  );

  /// Gets the 0-based line corresponding to [offset].
  int get_line(
    int offset,
  );

  /// Gets the 0-based column corresponding to [offset].
  ///
  /// If [line] is passed, it's assumed to be the line containing [offset] and
  /// is used to more efficiently compute the column.
  int get_column(
    int offset, {
    int? line,
  });

  /// Gets the offset for a [line] and [column].
  ///
  /// [column] defaults to 0.
  int get_offset(
    int line, [
    int column,
  ]);

  /// Returns the text of the file from [start] to [end] (exclusive).
  ///
  /// If [end] isn't passed, it defaults to the end of the file.
  String get_text(
    int start, [
    int? end,
  ]);
}

/// A class that describes a single location within a source file.
abstract class SourceLocation {
  /// URL of the source containing this location.
  ///
  /// This may be null, indicating that the source URL is unknown or
  /// unavailable.
  Uri? get source_url;

  /// The 0-based offset of this location in the source.
  int get offset;

  /// The 0-based line of this location in the source.
  int get line;

  /// The 0-based column of this location in the source
  int get column;
}

abstract class SourceLocationFile implements SourceLocation {
  /// The [file] that `this` belongs to.
  SourceFile get file;
}

/// A SourceSpan within a SourceFile.
///
/// Unlike the base SourceSpan, [FileSpan] lazily computes its line and column
/// values based on its offset and the contents of file. SourceSpan.message
/// is also able to provide more context then SourceSpan.message, and
/// SourceSpan.union will return a [FileSpan] if possible.
abstract class FileSpan implements SourceSpanWithContext<SourceLocation> {
  SourceFile get file;

  @override
  SourceLocation get start;

  @override
  SourceLocation get end;

  /// The offset of the beginning of the span.
  int get offset_start;

  /// The offset of the end of the span.
  int get offset_end;
}

/// A class that describes a segment of source text with additional context.
abstract class SourceSpanWithContext<LOCATION> implements SourceSpan<LOCATION> {
  /// Text around the span, which includes the line containing this span.
  String get context;
}

/// A class that describes a segment of source text.
abstract class SourceSpan<LOCATION> {
  /// The start location of this span.
  LOCATION get start;

  /// The end location of this span, exclusive.
  LOCATION get end;

  /// The source text for this span.
  String get text;

  /// The URL of the source (typically a file) of this span.
  ///
  /// This may be null, indicating that the source URL is unknown or
  /// unavailable.
  Uri? get source_url;

  /// The length of this span, in characters.
  int get length;

  /// Creates a new span that's the union of `this` and [other].
  ///
  /// The two spans must have the same source URL and may not be disjoint.
  /// [text] is computed by combining `this.text` and `other.text`.
  SourceSpan<LOCATION> union(
    SourceSpan<LOCATION> other,
  );

  /// Compares two spans.
  ///
  /// [other] must have the same source URL as `this`. This orders spans by
  /// [start] then [length].
  int compare_to_source_span(
    SourceSpan<LOCATION> other,
  );

  /// Returns a span from [start] code units (inclusive) to [end] code units
  /// (exclusive) after the beginning of this span.
  SourceSpan<LOCATION> subspan(
    int start, [
    int? end,
  ]);

  SourceSpan<SourceLocation> make(
    SourceLocation start,
    SourceLocation end,
    String span,
  );
}
// endregion
// endregion
// endregion

// region internal
// region source location
// region regular impl
/// A class that describes a single location within a source file.
///
/// This class should not be extended. Instead, SourceLocationBase should be
/// extended instead.
class _SourceLocationImpl implements SourceLocation {
  @override
  final Uri? source_url;
  @override
  final int offset;
  @override
  final int line;
  @override
  final int column;

  /// Creates a new location indicating [offset] within [source_url].
  ///
  /// [line] and [column] default to assuming the source is a single line. This
  /// means that [line] defaults to 0 and [column] defaults to [offset].
  ///
  /// [source_url] may be either a [String], a [Uri], or `null`.
  _SourceLocationImpl({
    required this.offset,
    required this.source_url,
    int? line,
    int? column,
  })  : line = line ?? 0,
        column = column ?? offset {
    if (offset < 0) {
      throw RangeError(
        'Offset may not be negative, was $offset.',
      );
    } else if (line != null && line < 0) {
      throw RangeError(
        'Line may not be negative, was $line.',
      );
    } else if (column != null && column < 0) {
      throw RangeError(
        'Column may not be negative, was $column.',
      );
    }
  }

  @override
  bool operator ==(
    Object other,
  ) =>
      other is SourceLocation &&
      source_url == other.source_url &&
      offset == other.offset;

  @override
  int get hashCode => (source_url?.hashCode ?? 0) + offset;

  @override
  String toString() => '<$runtimeType: $offset $tool_string>';
}
// endregion

// region file impl
/// A [SourceLocation] within a [SourceFile].
///
/// Unlike the base [SourceLocation], [SourceLocationFile]
/// lazily computes its line and column values based on its
/// offset and the contents of [file].
///
/// A [_SourceLocationFileImpl] can be created using [SourceFile.location].
class _SourceLocationFileImpl implements SourceLocationFile {
  @override
  final SourceFile file;

  @override
  final int offset;

  @override
  Uri? get source_url => file.url;

  @override
  int get line => file.get_line(offset);

  @override
  int get column => file.get_column(offset);

  _SourceLocationFileImpl({
    required this.file,
    required this.offset,
  }) {
    if (offset < 0) {
      throw RangeError(
        'Offset may not be negative, was $offset.',
      );
    } else if (offset > file.length) {
      throw RangeError(
        'Offset $offset must not be greater than the number '
        'of characters in the file, ${file.length}.',
      );
    }
  }

  @override
  bool operator ==(
    Object other,
  ) =>
      other is SourceLocation &&
      source_url == other.source_url &&
      offset == other.offset;

  @override
  int get hashCode => (source_url?.hashCode ?? 0) + offset;

  @override
  String toString() => '<$runtimeType: $offset $tool_string>';
}
// endregion
// endregion

// region source span
// region regular
/// A base class for source spans with [start], [end], and [text] known at
/// construction time.
class _SourceSpanImpl implements SourceSpan<SourceLocation> {
  @override
  final SourceLocation start;
  @override
  final SourceLocation end;
  @override
  final String text;

  /// Creates a new span from [start] to [end] (exclusive) containing [text].
  ///
  /// [start] and [end] must have the same source URL and [start] must come
  /// before [end]. [text] must have a number of characters equal to the
  /// distance between [start] and [end].
  _SourceSpanImpl({
    required this.start,
    required this.end,
    required this.text,
  }) {
    if (end.source_url != start.source_url) {
      throw ArgumentError(
        "Source URLs \"${start.source_url}\" and \"${end.source_url}\" don't match.",
      );
    } else if (end.offset < start.offset) {
      throw ArgumentError(
        'End $end must come after start $start.',
      );
    } else if (text.length != start.distance(other: end)) {
      throw ArgumentError(
        'Text "$text" must be ${start.distance(other: end)} characters long.',
      );
    }
  }

  @override
  SourceSpan<SourceLocation> union(
    SourceSpan<SourceLocation> other,
  ) {
    return _source_span_union(
      self: this,
      other: other,
    );
  }

  @override
  SourceSpan<SourceLocation> subspan(
    int start, [
    int? end,
  ]) {
    return _source_span_subspan(
      self: this,
      start_: start,
      end: end,
    );
  }

  @override
  int compare_to_source_span(
    SourceSpan<SourceLocation> other,
  ) {
    return _source_span_compare(
      this,
      other,
    );
  }

  @override
  Uri? get source_url {
    return start.source_url;
  }

  @override
  int get length {
    return end.offset - start.offset;
  }

  @override
  SourceSpan<SourceLocation> make(
    SourceLocation start,
    SourceLocation end,
    String span,
  ) =>
      source_span_factory(
        start: start,
        end: end,
        text: span,
      );

  @override
  bool operator ==(
    Object other,
  ) =>
      other is SourceSpan && start == other.start && end == other.end;

  @override
  int get hashCode => start.hashCode + (31 * end.hashCode);

  @override
  String toString() => '<$runtimeType: from $start to $end "$text">';
}
// endregion

// region with context impl
class _SourceSpanWithContextImpl
    implements SourceSpanWithContext<SourceLocation> {
  @override
  final String context;
  @override
  final SourceLocation start;
  @override
  final SourceLocation end;
  @override
  final String text;

  /// Creates a new span from [start] to [end] (exclusive)
  /// containing [text], in the given [context].
  /// [start] and [end] must have the same source URL and [start] must come
  /// before [end]. [text] must have a number of characters equal to the
  /// distance between [start] and [end]. [context] must contain [text], and
  /// [text] should start at `start.column` from the beginning of a line in
  /// [context].
  _SourceSpanWithContextImpl({
    required this.start,
    required this.end,
    required this.text,
    required this.context,
  }) {
    if (!context.contains(text)) {
      throw ArgumentError(
        'The context line "$context" must contain "$text".',
      );
    } else {
      if (find_line_start(
            context: context,
            text: text,
            column: start.column,
          ) ==
          null) {
        throw ArgumentError(
          'The span text "$text" must start at column ${start.column + 1} in a line within "$context".',
        );
      }
    }
  }

  @override
  Uri? get source_url => start.source_url;

  @override
  int get length => end.offset - start.offset;

  @override
  SourceSpan<SourceLocation> union(
    SourceSpan<SourceLocation> other,
  ) {
    return _source_span_union(
      self: this,
      other: other,
    );
  }

  @override
  SourceSpan<SourceLocation> subspan(
    int start, [
    int? end,
  ]) {
    return _source_span_subspan(
      self: this,
      start_: start,
      end: end,
    );
  }

  @override
  int compare_to_source_span(
    SourceSpan<SourceLocation> other,
  ) {
    return _source_span_compare(
      this,
      other,
    );
  }

  @override
  SourceSpan<SourceLocation> make(
    SourceLocation start,
    SourceLocation end,
    String span,
  ) {
    return source_span_with_context_factory(
      start: start,
      end: end,
      text: span,
      context: "",
    );
  }

  @override
  bool operator ==(
    Object other,
  ) =>
      other is SourceSpan && start == other.start && end == other.end;

  @override
  int get hashCode => start.hashCode + (31 * end.hashCode);

  @override
  String toString() => '<$runtimeType: from $start to $end "$text">';
}

SourceSpanWithContext<SourceLocation> top_level_normalize({
  required SourceSpan<SourceLocation> span,
}) {
  return _normalize_end_of_line(
    span: _normalize_trailing_newline(
      span: _normalize_newlines(
        span: _normalize_context(
          span: span,
        ),
      ),
    ),
  );
}

/// Normalizes [span] to ensure that it's a [SourceSpanWithContext] whose
/// context actually contains its text at the expected column.
///
/// If it's not already a [SourceSpanWithContext], adjust the start and end
/// locations' line and column fields so that the highlighter can assume they
/// match up with the context.
SourceSpanWithContext<SourceLocation> _normalize_context({
  required SourceSpan<SourceLocation> span,
}) {
  if (span is SourceSpanWithContext<SourceLocation> &&
      find_line_start(
            context: span.context,
            text: span.text,
            column: span.start.column,
          ) !=
          null) {
    return span;
  } else {
    return source_span_with_context_factory(
      start: source_location_factory(
        offset: span.start.offset,
        source_url: span.source_url,
        line: 0,
        column: 0,
      ),
      end: source_location_factory(
        offset: span.end.offset,
        source_url: span.source_url,
        line: _count_code_units(
          string: span.text,
          codeUnit: _$lf,
        ),
        column: _last_line_length(
          text: span.text,
        ),
      ),
      text: span.text,
      context: span.text,
    );
  }
}

/// Returns the number of instances of [codeUnit] in [string].
int _count_code_units({
  required String string,
  required int codeUnit,
}) {
  int count = 0;
  for (final codeUnitToCheck in string.codeUnits) {
    if (codeUnitToCheck == codeUnit) {
      count++;
    }
  }
  return count;
}

/// Normalizes [span] to replace Windows-style newlines with Unix-style
/// newlines.
SourceSpanWithContext<SourceLocation> _normalize_newlines({
  required SourceSpanWithContext<SourceLocation> span,
}) {
  final text = span.text;
  if (!text.contains('\r\n')) {
    return span;
  } else {
    int endOffset = span.end.offset;
    for (int i = 0; i < text.length - 1; i++) {
      if (text.codeUnitAt(i) == _$cr && text.codeUnitAt(i + 1) == _$lf) {
        endOffset--;
      }
    }
    return source_span_with_context_factory(
      start: span.start,
      end: source_location_factory(
        offset: endOffset,
        source_url: span.source_url,
        line: span.end.line,
        column: span.end.column,
      ),
      text: text.replaceAll('\r\n', '\n'),
      context: span.context.replaceAll('\r\n', '\n'),
    );
  }
}

/// Normalizes [span] to remove a trailing newline from `span.context`.
///
/// If necessary, also adjust `span.end` so that it doesn't point past where
/// the trailing newline used to be.
SourceSpanWithContext<SourceLocation> _normalize_trailing_newline({
  required SourceSpanWithContext<SourceLocation> span,
}) {
  if (!span.context.endsWith('\n')) {
    return span;
  } else {
    // If there's a full blank line on the end of [span.context], it's probably
    // significant, so we shouldn't trim it.
    if (span.text.endsWith('\n\n')) {
      return span;
    } else {
      final context = span.context.substring(0, span.context.length - 1);
      String text = span.text;
      SourceLocation start = span.start;
      SourceLocation end = span.end;
      if (span.text.endsWith('\n') && _is_text_at_end_of_context(span: span)) {
        text = span.text.substring(0, span.text.length - 1);
        if (text.isEmpty) {
          end = start;
        } else {
          end = source_location_factory(
            offset: span.end.offset - 1,
            source_url: span.source_url,
            line: span.end.line - 1,
            column: _last_line_length(
              text: context,
            ),
          );
          if (span.start.offset == span.end.offset) {
            start = end;
          } else {
            start = span.start;
          }
        }
      }
      return source_span_with_context_factory(
        start: start,
        end: end,
        text: text,
        context: context,
      );
    }
  }
}

/// Normalizes [span] so that the end location is at the end of a line rather
/// than at the beginning of the next line.
SourceSpanWithContext<SourceLocation> _normalize_end_of_line({
  required SourceSpanWithContext<SourceLocation> span,
}) {
  if (span.end.column != 0) {
    return span;
  } else {
    if (span.end.line == span.start.line) {
      return span;
    } else {
      final text = span.text.substring(
        0,
        span.text.length - 1,
      );
      return source_span_with_context_factory(
        start: span.start,
        end: source_location_factory(
          offset: span.end.offset - 1,
          source_url: span.source_url,
          line: span.end.line - 1,
          column: text.length - text.lastIndexOf('\n') - 1,
        ),
        text: text,
        // If the context also ends with a newline, it's possible that we don't
        // have the full context for that line, so we shouldn't print it at all.
        context: () {
          if (span.context.endsWith('\n')) {
            return span.context.substring(
              0,
              span.context.length - 1,
            );
          } else {
            return span.context;
          }
        }(),
      );
    }
  }
}

/// Returns the length of the last line in [text], whether or not it ends in a
/// newline.
int _last_line_length({
  required String text,
}) {
  if (text.isEmpty) {
    return 0;
  } else if (text.codeUnitAt(text.length - 1) == _$lf) {
    if (text.length == 1) {
      return 0;
    } else {
      return text.length - text.lastIndexOf('\n', text.length - 2) - 1;
    }
  } else {
    return text.length - text.lastIndexOf('\n') - 1;
  }
}

/// Returns whether [span]'s text runs all the way to the end of its context.
bool _is_text_at_end_of_context({
  required SourceSpanWithContext<SourceLocation> span,
}) {
  return find_line_start(
            context: span.context,
            text: span.text,
            column: span.start.column,
          )! +
          span.start.column +
          span.length ==
      span.context.length;
}
// endregion

// region helpers
int _source_span_compare(
  SourceSpan<SourceLocation> self,
  SourceSpan<SourceLocation> other,
) {
  final result = self.start.compare_to_source_location(
    other: other.start,
  );
  if (result == 0) {
    return self.end.compare_to_source_location(
      other: other.end,
    );
  } else {
    return result;
  }
}

SourceSpan<SourceLocation> _source_span_subspan({
  required SourceSpan<SourceLocation> self,
  required int start_,
  int? end,
}) {
  RangeError.checkValidRange(
    start_,
    end,
    self.length,
  );
  if (start_ == 0 && (end == null || end == self.length)) {
    return self;
  } else {
    final _text = self.text;
    final start_location = self.start;
    int line = start_location.line;
    int column = start_location.column;
    // Adjust [line] and [column] as necessary if the character at [i] in [text]
    // is a newline.
    void consume_code_point(
      int i,
    ) {
      final code_unit = _text.codeUnitAt(i);
      if (code_unit == _$lf ||
          // A carriage return counts as a newline, but only if it's not
          // followed by a line feed.
          (code_unit == _$cr &&
              (i + 1 == _text.length || _text.codeUnitAt(i + 1) != _$lf))) {
        line += 1;
        column = 0;
      } else {
        column += 1;
      }
    }

    for (int i = 0; i < start_; i++) {
      consume_code_point(i);
    }
    final new_start_location = source_location_factory(
      offset: start_location.offset + start_,
      source_url: self.source_url,
      line: line,
      column: column,
    );
    final new_end_location = () {
      if (end == null || end == self.length) {
        return self.end;
      } else if (end == start_) {
        return new_start_location;
      } else {
        for (int i = start_; i < end; i++) {
          consume_code_point(i);
        }
        return source_location_factory(
          offset: start_location.offset + end,
          source_url: self.source_url,
          line: line,
          column: column,
        );
      }
    }();
    return self.make(
      new_start_location,
      new_end_location,
      _text.substring(start_, end),
    );
  }
}

SourceSpan<SourceLocation> _source_span_union({
  required SourceSpan<SourceLocation> self,
  required SourceSpan<SourceLocation> other,
}) {
  if (self.source_url != other.source_url) {
    throw ArgumentError(
      "Source URLs \"${self.source_url}\" and \"${other.source_url}\" don't match.",
    );
  } else {
    final start = _min2<SourceLocation>(
      (a, b) => a.compare_to_source_location(other: b),
      self.start,
      other.start,
    );
    final end = _max2<SourceLocation>(
      (a, b) => a.compare_to_source_location(other: b),
      self.end,
      other.end,
    );
    final begin_span = () {
      if (start == self.start) {
        return self;
      } else {
        return other;
      }
    }();
    final end_span = () {
      if (end == self.end) {
        return self;
      } else {
        return other;
      }
    }();
    if (begin_span.end.compare_to_source_location(
          other: end_span.start,
        ) <
        0) {
      throw ArgumentError(
        'Spans ${self} and $other are disjoint.',
      );
    } else {
      final text = begin_span.text +
          end_span.text.substring(
            begin_span.end.distance(
              other: end_span.start,
            ),
          );
      return self.make(
        start,
        end,
        text,
      );
    }
  }
}

/// Returns the minimum of [obj1] and [obj2] according to
/// [Comparable.compareTo].
T _min2<T>(
  Comparator<T> comparator,
  T obj1,
  T obj2,
) {
  if (comparator(obj1, obj2) > 0) {
    return obj2;
  } else {
    return obj1;
  }
}

/// Returns the maximum of [obj1] and [obj2] according to
/// [Comparable.compareTo].
T _max2<T>(
  Comparator<T> comparator,
  T obj1,
  T obj2,
) {
  if (comparator(obj1, obj2) > 0) {
    return obj1;
  } else {
    return obj2;
  }
}
// endregion
// endregion

// region source file
class _SourceFileImpl implements SourceFile {
  @override
  final Uri? url;

  /// An array of offsets for each line beginning in the file.
  ///
  /// Each offset refers to the first character *after* the newline. If the
  /// source file has a trailing newline, the final offset won't actually be in
  /// the file.
  final List<int> _line_starts;

  /// The code points of the characters in the file.
  final Uint32List _decoded_chars;

  @override
  int get length => _decoded_chars.length;

  @override
  int get lines => _line_starts.length;

  /// The line that the offset fell on the last time [get_line] was called.
  ///
  /// In many cases, sequential calls to getLine() are for nearby, usually
  /// increasing offsets. In that case, we can find the line for an offset
  /// quickly by first checking to see if the offset is on the same line as the
  /// previous result.
  int? _cached_line;

  /// Creates a new source file from a list of decoded code units.
  ///
  /// [url] may be either a [String], a [Uri], or `null`.
  ///
  /// Currently, if [decoded_chars] contains characters larger than `0xFFFF`,
  /// they'll be treated as single characters rather than being split into
  /// surrogate pairs. **This behavior is deprecated**. For
  /// forwards-compatibility, callers should only pass in characters less than
  /// or equal to `0xFFFF`.
  _SourceFileImpl({
    required Iterable<int> decoded_chars,
    required this.url,
  }) : _line_starts  = [0],
       _decoded_chars = Uint32List.fromList(
        decoded_chars.toList(),
      ) {
    for (int i = 0; i < _decoded_chars.length; i++) {
      int c = _decoded_chars[i];
      if (c == _$cr) {
        // Return not followed by newline is treated as a newline
        final j = i + 1;
        if (j >= _decoded_chars.length || _decoded_chars[j] != _$lf) {
          c = _$lf;
        }
      }
      if (c == _$lf) {
        _line_starts.add(i + 1);
      }
    }
  }

  @override
  FileSpan span({
    required int start,
    required int? end,
  }) {
    return file_span_factory(
      file: this,
      start: start,
      end: end ?? length,
    );
  }

  @override
  SourceLocationFile location(
    int offset,
  ) {
    return source_location_file(
      file: this,
      offset: offset,
    );
  }

  @override
  int get_line(
    int offset,
  ) {
    if (offset < 0) {
      throw RangeError(
        'Offset may not be negative, was $offset.',
      );
    } else if (offset > length) {
      throw RangeError(
        'Offset $offset must not be greater than the number of characters in the file, $length.',
      );
    } else {
      if (offset < _line_starts.first) {
        return -1;
      } else if (offset >= _line_starts.last) {
        return _line_starts.length - 1;
      } else if (_is_near_cached_line(offset)) {
        return _cached_line!;
      } else {
        _cached_line = _binary_search(
              offset,
              _line_starts,
            ) -
            1;
        return _cached_line!;
      }
    }
  }

  /// Returns `true` if [offset] is near [_cached_line].
  ///
  /// Checks on [_cached_line] and the next line. If it's on the next line, it
  /// updates [_cached_line] to point to that.
  bool _is_near_cached_line(
    int offset,
  ) {
    if (_cached_line == null) {
      return false;
    } else {
      final cached_line = _cached_line!;
      // See if it's before the cached line.
      if (offset < _line_starts[cached_line]) {
        return false;
      } else {
        // See if it's on the cached line.
        if (cached_line >= _line_starts.length - 1 ||
            offset < _line_starts[cached_line + 1]) {
          return true;
        } else {
          // See if it's on the next line.
          if (cached_line >= _line_starts.length - 2 ||
              offset < _line_starts[cached_line + 2]) {
            _cached_line = cached_line + 1;
            return true;
          } else {
            return false;
          }
        }
      }
    }
  }

  @override
  int get_column(
    int offset, {
    int? line,
  }) {
    if (offset < 0) {
      throw RangeError('Offset may not be negative, was $offset.');
    } else if (offset > length) {
      throw RangeError(
          'Offset $offset must be not be greater than the number of characters in the file, $length.');
    } else {
      final _line = line ?? get_line(offset);
      if (_line < 0) {
        throw RangeError('Line may not be negative, was $_line.');
      } else if (_line >= lines) {
        throw RangeError(
            'Line $_line must be less than the number of lines in the file, $lines.');
      } else {
        final lineStart = _line_starts[_line];
        if (lineStart > offset) {
          throw RangeError('Line $_line comes after offset $offset.');
        } else {
          return offset - lineStart;
        }
      }
    }
  }

  @override
  int get_offset(
    int line, [
    int column = 0,
  ]) {
    if (line < 0) {
      throw RangeError('Line may not be negative, was $line.');
    } else if (line >= lines) {
      throw RangeError(
          'Line $line must be less than the number of lines in the file, $lines.');
    } else if (column < 0) {
      throw RangeError('Column may not be negative, was $column.');
    } else {
      final result = _line_starts[line] + column;
      if (result > length ||
          (line + 1 < lines && result >= _line_starts[line + 1])) {
        throw RangeError("Line $line doesn't have $column columns.");
      } else {
        return result;
      }
    }
  }

  @override
  String get_text(
    int start, [
    int? end,
  ]) {
    return String.fromCharCodes(
      _decoded_chars.sublist(
        start,
        end,
      ),
    );
  }
}

/// Binary search through [_line_starts] to find the line containing [offset].
///
/// Returns the index of the line in [_line_starts].
int _binary_search(
  int offset,
  List<int> _line_starts,
) {
  int min = 0;
  int max = _line_starts.length - 1;
  while (min < max) {
    final half = min + ((max - min) ~/ 2);
    if (_line_starts[half] > offset) {
      max = half;
    } else {
      min = half + 1;
    }
  }
  return max;
}
// endregion

// region highlighter
/// Collect all the source lines from the contexts of all spans in
/// [highlights], and associates them with the highlights that cover them.
List<_HighlightedSourceFileLine>
_collate_lines_highlighter<SOURCESPAN extends SourceSpan<SourceLocation>>({
  required List<_SpanHighlightTriple<SOURCESPAN>> highlights,
  required String Function(SOURCESPAN) get_context,
}) {
  /// Groups the elements in [values] by the value returned by [key].
  ///
  /// Returns a map from keys computed by [key] to a list of all values for which
  /// [key] returns that key. The values appear in the list in the same relative
  /// order as in [values].
  Map<T, List<S>> _group_by<S, T>(
      Iterable<S> values,
      T Function(S) key,
      ) {
    final map = <T, List<S>>{};
    for (final element in values) {
      (map[key(element)] ??= []).add(element);
    }
    return map;
  }

  final highlights_by_url = _group_by<_SpanHighlightTriple<SOURCESPAN>, Uri?>(
    highlights,
        (highlight) => highlight.span.source_url,
  );
  for (final list in highlights_by_url.values) {
    list.sort(
          (highlight1, highlight2) =>
          highlight1.span.compare_to_source_span(highlight2.span),
    );
  }
  return highlights_by_url.values.expand(
        (highlights_for_file) {
      // First, create a list of all the lines in the current file that we have
      // context for along with their line numbers.
      final lines = <_HighlightedSourceFileLine>[];
      for (final highlight in highlights_for_file) {
        final context = get_context(highlight.span);
        // If [highlight.span.context] contains lines prior to the one
        // [highlight.span.text] appears on, write those first.
        final line_start = find_line_start(
          context: context,
          text: highlight.span.text,
          column: highlight.span.start.column,
        )!;
        final lines_before_span =
            '\n'.allMatches(context.substring(0, line_start)).length;
        final url = highlight.span.source_url;
        int line_number = highlight.span.start.line - lines_before_span;
        for (final line in context.split('\n')) {
          // Only add a line if it hasn't already been added for a previous span.
          if (lines.isEmpty ||
              line_number > lines.last.zero_based_line_number_in_source_file) {
            lines.add(
              _HighlightedSourceFileLine(
                line_text_without_trailing_newline: line,
                zero_based_line_number_in_source_file: line_number,
                url_of_source_file_of_line: url,
                highlights: <_SpanHighlightTriple>[],
              ),
            );
          }
          line_number++;
        }
      }
      // Next, associate each line with each highlights that covers it.
      final active_highlights = <_SpanHighlightTriple>[];
      int highlight_index = 0;
      for (final line in lines) {
        active_highlights.removeWhere(
              (highlight) =>
          highlight.span.source_url != line.url_of_source_file_of_line ||
              highlight.span.end.line <
                  line.zero_based_line_number_in_source_file,
        );
        final old_highlight_length = active_highlights.length;
        for (final highlight in highlights_for_file.skip(highlight_index)) {
          if (highlight.span.start.line >
              line.zero_based_line_number_in_source_file) {
            break;
          }
          if (highlight.span.source_url != line.url_of_source_file_of_line) {
            break;
          }
          active_highlights.add(highlight);
        }
        highlight_index += active_highlights.length - old_highlight_length;
        line.highlights.addAll(active_highlights);
      }
      return lines;
    },
  ).toList();
}

/// Writes a chunk of text with a particular span highlighted.
String _highlight({
  // The lines to display, including context around the highlighted spans.
  required List<_HighlightedSourceFileLine> lines,
  required HighlighterTheme theme,
}) {

  /// Sets the first `null` element of [list] to [element].
  void _replace_first_null<E>(
      List<E?> list,
      E element,
      ) {
    final index = list.indexOf(null);
    if (index < 0) {
      throw ArgumentError('$list contains no null elements.');
    } else {
      list[index] = element;
    }
  }

  /// Sets the element of [list] that currently contains [element] to `null`.
  void _replace_with_null<E>(
      List<E?> list,
      E element,
      ) {
    final index = list.indexOf(element);
    if (index < 0) {
      throw ArgumentError('$list contains no elements matching $element.');
    } else {
      list[index] = null;
    }
  }

  /// Returns whether [span] covers multiple lines.
  bool _is_multiline(
      SourceSpan<SourceLocation> span,
      ) {
    return span.start.line != span.end.line;
  }

  /// Returns whether all elements of [iter] are the same value, according to
  /// `==`.
  bool _is_all_the_same(
      Iterable<Object?> iter,
      ) {
    if (iter.isEmpty) {
      return true;
    } else {
      final firstValue = iter.first;
      for (final value in iter.skip(1)) {
        if (value != firstValue) {
          return false;
        }
      }
      return true;
    }
  }

  /// Space character.
  const int _$space = 0x20;

  /// "Horizontal Tab" control character, common name.
  const int _$tab = 0x09;

  /// The number of spaces to render for hard tabs that appear in `_span.text`.
  ///
  /// We don't want to render raw tabs, because they'll mess up our character
  /// alignment.
  const int _spaces_per_tab = 4;

  /// Returns whether [lines] contains any adjacent lines from the same source
  /// file that aren't adjacent in the original file.
  bool _contiguous_highlighter(
      List<_HighlightedSourceFileLine> lines,
      ) {
    for (int i = 0; i < lines.length - 1; i++) {
      final thisLine = lines[i];
      final nextLine = lines[i + 1];
      if (thisLine.zero_based_line_number_in_source_file + 1 !=
          nextLine.zero_based_line_number_in_source_file &&
          thisLine.url_of_source_file_of_line ==
              nextLine.url_of_source_file_of_line) {
        return false;
      }
    }
    return true;
  }

  // The buffer to which to write the result.
  final _buffer = StringBuffer();
  // The number of characters before the bar in the sidebar.
  final int _padding_before_sidebar = 1 +
      max<int>(
        // In a purely mathematical world, floor(log10(n)) would give the
        // number of digits in n, but floating point errors render that
        // unreliable in practice.
        (lines.last.zero_based_line_number_in_source_file + 1)
            .toString()
            .length,
        // If [_lines] aren't contiguous, we'll write "..." in place of a
        // line number.
        () {
          if (_contiguous_highlighter(lines)) {
            return 0;
          } else {
            return 3;
          }
        }(),
      );
  // The maximum number of multiline spans that cover any part of a single
  // line in [lines].
  final _max_multiline_spans = lines
      .map(
        (line) => line.highlights
            .where(
              (highlight) => _is_multiline(highlight.span),
            )
            .length,
      )
      .reduce(
        (a, b) => max<int>(
          a,
          b,
        ),
      );
  // Whether [lines] includes lines from multiple different files.
  final _multiple_files = !_is_all_the_same(
    lines.map(
      (line) => line.url_of_source_file_of_line,
    ),
  );
  // Returns the number of hard tabs in [text].
  int _count_tabs(
    String text,
  ) {
    int count = 0;
    for (final char in text.codeUnits) {
      if (char == _$tab) {
        count++;
      }
    }
    return count;
  }

  // Underlines the portion of [line] covered by [span] with repeated instances
  // of [character].
  void _write_underline(
    _HighlightedSourceFileLine line,
    SourceSpan<SourceLocation> span,
    String character,
  ) {
    assert(
      !_is_multiline(span),
      "the given span must not be multiline.",
    );
    assert(
      line.line_text_without_trailing_newline.contains(span.text),
      "The given line must contain the span text.",
    );
    int start_column = span.start.column;
    int end_column = span.end.column;
    // Adjust the start and end columns to account for any tabs that were
    // converted to spaces.
    final tabs_before = _count_tabs(
        line.line_text_without_trailing_newline.substring(0, start_column));
    final tabs_inside = _count_tabs(line.line_text_without_trailing_newline
        .substring(start_column, end_column));
    start_column += tabs_before * (_spaces_per_tab - 1);
    end_column += (tabs_before + tabs_inside) * (_spaces_per_tab - 1);
    _buffer
      ..write(' ' * start_column)
      ..write(
        character *
            max(
              end_column - start_column,
              1,
            ),
      );
  }

  // Write an arrow pointing to column [column] in [line].
  //
  // If the arrow points to a tab character, this will point to the beginning
  // of the tab if [beginning] is `true` and the end if it's `false`.
  void _write_arrow(
    _HighlightedSourceFileLine line,
    int column, {
    bool beginning = true,
  }) {
    final tabs = _count_tabs(
      line.line_text_without_trailing_newline.substring(
          0,
          column +
              (() {
                if (beginning) {
                  return 0;
                } else {
                  return 1;
                }
              }())),
    );
    _buffer
      ..write(
        theme.glyph_theme.horizontalLine *
            (1 + column + tabs * (_spaces_per_tab - 1)),
      )
      ..write('^');
  }

  // Writes a space followed by [label] if [label] isn't `null`.
  void _write_label(
    String? label,
  ) {
    if (label != null) {
      _buffer.write(' $label');
    }
  }

  // Writes a snippet from the source text, converting hard tab characters into
  // plain indentation.
  void _write_text(
    String text,
  ) {
    for (final char in text.codeUnits) {
      if (char == _$tab) {
        _buffer.write(' ' * _spaces_per_tab);
      } else {
        _buffer.writeCharCode(char);
      }
    }
  }

  // Returns whether [text] contains only space or tab characters.
  bool _is_only_whitespace(
    String text,
  ) {
    for (final char in text.codeUnits) {
      if (char != _$space && char != _$tab) {
        return false;
      }
    }
    return true;
  }

  // Colors all text written to [_buffer] during [callback], if colorization is
  // enabled and [color] is not `null`.
  void _colorize(
    void Function() callback, {
    required String? color,
  }) {
    if (theme.color_theme.primary_color != null && color != null) {
      _buffer.write(color);
    }
    callback();
    if (theme.color_theme.primary_color != null && color != null) {
      _buffer.write(ansi_none);
    }
  }

  // Writes a sidebar to [buffer] that includes [line] as the line number if
  // given and writes [end] at the end (defaults to [_glyphs.verticalLine]).
  //
  // If [text] is given, it's used in place of the line number. It can't be
  // passed at the same time as [line].
  void _write_sidebar({
    int? line,
    String? text,
    String? end,
  }) {
    assert(
      line == null || text == null,
      "Either the line or the text can be must be null.",
    );
    // Add 1 to line to convert from computer-friendly 0-indexed line numbers to
    // human-friendly 1-indexed line numbers.
    if (line != null) {
      // ignore: parameter_assignments
      text = (line + 1).toString();
    }
    _colorize(
      () => _buffer
        ..write((text ?? '').padRight(_padding_before_sidebar))
        ..write(end ?? theme.glyph_theme.verticalLine),
      color: HighlighterColorTheme_redblue.secondary_color,
    );
  }

  // Writes the beginning of the file highlight for the file with the given
  // [url].
  void _write_file_start(
    Uri? url,
  ) {
    if (!_multiple_files || url == null) {
      _write_sidebar(end: theme.glyph_theme.downEnd);
    } else {
      _write_sidebar(end: theme.glyph_theme.topLeftCorner);
      _colorize(
        () => _buffer.write((theme.glyph_theme.horizontalLine * 2) + '>'),
        color: HighlighterColorTheme_redblue.secondary_color,
      );
      _buffer.write(' ' + url.toString());
    }
    _buffer.writeln();
  }

  // Writes the post-sidebar highlight bars for [line] according to
  // [highlights_by_column].
  //
  // If [current] is passed, it's the highlight for which an indicator is being
  // written. If it appears in [highlights_by_column], a horizontal line is
  // written from its column to the rightmost column.
  void _write_multiline_highlights(
    _HighlightedSourceFileLine line,
    List<_SpanHighlightTriple?> highlights_by_column, {
    _SpanHighlightTriple? current,
  }) {
    final current_color = () {
      if (current == null) {
        return null;
      } else {
        if (current.is_primary) {
          return theme.color_theme.primary_color;
        } else {
          return theme.color_theme.secondary_color;
        }
      }
    }();
    // Whether we've written a sidebar indicator for opening a new span on this
    // line, and which color should be used for that indicator's rightward line.
    bool opened_on_this_line = false;
    String? opened_on_this_line_color;
    bool found_current = false;
    for (final highlight in highlights_by_column) {
      final start_line = highlight?.span.start.line;
      final end_line = highlight?.span.end.line;
      if (current != null && highlight == current) {
        found_current = true;
        assert(
          start_line == line.zero_based_line_number_in_source_file ||
              end_line == line.zero_based_line_number_in_source_file,
          "the startline or the endline must equal the lines number.",
        );
        _colorize(
          () => _buffer.write(() {
            if (start_line == line.zero_based_line_number_in_source_file) {
              return theme.glyph_theme.topLeftCorner;
            } else {
              return theme.glyph_theme.bottomLeftCorner;
            }
          }()),
          color: current_color,
        );
      } else if (found_current) {
        _colorize(
          () => _buffer.write(
            () {
              if (highlight == null) {
                return theme.glyph_theme.horizontalLine;
              } else {
                return theme.glyph_theme.cross;
              }
            }(),
          ),
          color: current_color,
        );
      } else if (highlight == null) {
        if (opened_on_this_line) {
          _colorize(
            () => _buffer.write(theme.glyph_theme.horizontalLine),
            color: opened_on_this_line_color,
          );
        } else {
          _buffer.write(' ');
        }
      } else {
        _colorize(
          () {
            final vertical = () {
              if (opened_on_this_line) {
                return theme.glyph_theme.cross;
              } else {
                return theme.glyph_theme.verticalLine;
              }
            }();
            if (current != null) {
              _buffer.write(vertical);
            } else if (start_line ==
                line.zero_based_line_number_in_source_file) {
              _colorize(
                () => _buffer.write(() {
                  if (opened_on_this_line) {
                    return theme.glyph_theme.openedOnThisLine;
                  } else {
                    return theme.glyph_theme.notOpenedOnThisLine;
                  }
                }()),
                color: opened_on_this_line_color,
              );
              opened_on_this_line = true;
              opened_on_this_line_color ??= () {
                if (highlight.is_primary) {
                  return theme.color_theme.primary_color;
                } else {
                  return theme.color_theme.secondary_color;
                }
              }();
            } else if (end_line == line.zero_based_line_number_in_source_file &&
                highlight.span.end.column ==
                    line.line_text_without_trailing_newline.length) {
              _buffer.write(() {
                if (highlight.label == null) {
                  return theme.glyph_theme.lowerLeftCorner;
                } else {
                  return vertical;
                }
              }());
            } else {
              _colorize(
                () => _buffer.write(vertical),
                color: opened_on_this_line_color,
              );
            }
          },
          color: () {
            if (highlight.is_primary) {
              return theme.color_theme.primary_color;
            } else {
              return theme.color_theme.secondary_color;
            }
          }(),
        );
      }
    }
  }

  // Writes [text], with text between [startColumn] and [endColumn] colorized in
  // the same way as [_colorize].
  void _write_highlighted_text(
    String text,
    int start_column,
    int end_column, {
    required String? color,
  }) {
    _write_text(
      text.substring(0, start_column),
    );
    _colorize(
      () => _write_text(text.substring(start_column, end_column)),
      color: color,
    );
    _write_text(
      text.substring(end_column, text.length),
    );
  }

  // Writes an indicator for where [highlight] starts, ends, or both below
  // [line].
  //
  // This may either add or remove [highlight] from [highlights_by_column].
  void _write_indicator(
    _HighlightedSourceFileLine line,
    _SpanHighlightTriple highlight,
    List<_SpanHighlightTriple?> highlights_by_column,
  ) {
    final color = () {
      if (highlight.is_primary) {
        return theme.color_theme.primary_color;
      } else {
        return theme.color_theme.secondary_color;
      }
    }();
    if (!_is_multiline(highlight.span)) {
      _write_sidebar();
      _buffer.write(' ');
      _write_multiline_highlights(line, highlights_by_column,
          current: highlight);
      if (highlights_by_column.isNotEmpty) {
        _buffer.write(' ');
      }
      _colorize(
        () {
          _write_underline(
            line,
            highlight.span,
            () {
              if (highlight.is_primary) {
                return '^';
              } else {
                return theme.glyph_theme.horizontalLineBold;
              }
            }(),
          );
          _write_label(highlight.label);
        },
        color: color,
      );
      _buffer.writeln();
    } else if (highlight.span.start.line ==
        line.zero_based_line_number_in_source_file) {
      if (!highlights_by_column.contains(highlight)) {
        _replace_first_null(highlights_by_column, highlight);
        _write_sidebar();
        _buffer.write(' ');
        _write_multiline_highlights(line, highlights_by_column,
            current: highlight);
        _colorize(
          () => _write_arrow(line, highlight.span.start.column),
          color: color,
        );
        _buffer.writeln();
      }
    } else if (highlight.span.end.line ==
        line.zero_based_line_number_in_source_file) {
      final covers_whole_line = highlight.span.end.column ==
          line.line_text_without_trailing_newline.length;
      if (covers_whole_line && highlight.label == null) {
        _replace_with_null(highlights_by_column, highlight);
      } else {
        _write_sidebar();
        _buffer.write(' ');
        _write_multiline_highlights(
          line,
          highlights_by_column,
          current: highlight,
        );
        _colorize(() {
          if (covers_whole_line) {
            _buffer.write(theme.glyph_theme.horizontalLine * 3);
          } else {
            _write_arrow(
              line,
              max(
                highlight.span.end.column - 1,
                0,
              ),
              beginning: false,
            );
          }
          _write_label(highlight.label);
        }, color: color);
        _buffer.writeln();
        _replace_with_null(highlights_by_column, highlight);
      }
    }
  }

  _write_file_start(lines.first.url_of_source_file_of_line);
  // Each index of this list represents a column after the sidebar that could
  // contain a line indicating an active highlight. If it's `null`, that
  // column is empty; if it contains a highlight, it should be drawn for that column.
  final highlights_by_column = List<_SpanHighlightTriple?>.filled(
    _max_multiline_spans,
    null,
  );
  for (int i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (i > 0) {
      final last_line = lines[i - 1];
      if (last_line.url_of_source_file_of_line !=
          line.url_of_source_file_of_line) {
        _write_sidebar(end: theme.glyph_theme.upEnd);
        _buffer.writeln();
        _write_file_start(line.url_of_source_file_of_line);
      } else if (last_line.zero_based_line_number_in_source_file + 1 !=
          line.zero_based_line_number_in_source_file) {
        _write_sidebar(text: '...');
        _buffer.writeln();
      }
    }
    // If a highlight covers the entire first line other than initial
    // whitespace, don't bother pointing out exactly where it begins. Iterate
    // in reverse so that longer highlights (which are sorted after shorter
    // highlights) appear further out, leading to fewer crossed lines.
    for (final highlight in line.highlights.reversed) {
      if (_is_multiline(highlight.span) &&
          highlight.span.start.line ==
              line.zero_based_line_number_in_source_file &&
          _is_only_whitespace(
            line.line_text_without_trailing_newline.substring(
              0,
              highlight.span.start.column,
            ),
          )) {
        _replace_first_null(highlights_by_column, highlight);
      }
    }
    _write_sidebar(line: line.zero_based_line_number_in_source_file);
    _buffer.write(' ');
    _write_multiline_highlights(line, highlights_by_column);
    if (highlights_by_column.isNotEmpty) {
      _buffer.write(' ');
    }
    final primaryIdx = line.highlights.indexWhere(
      (highlight) => highlight.is_primary,
    );
    final primary = () {
      if (primaryIdx == -1) {
        return null;
      } else {
        return line.highlights[primaryIdx];
      }
    }();
    if (primary != null) {
      _write_highlighted_text(
        line.line_text_without_trailing_newline,
        () {
          if (primary.span.start.line ==
              line.zero_based_line_number_in_source_file) {
            return primary.span.start.column;
          } else {
            return 0;
          }
        }(),
        () {
          if (primary.span.end.line ==
              line.zero_based_line_number_in_source_file) {
            return primary.span.end.column;
          } else {
            return line.line_text_without_trailing_newline.length;
          }
        }(),
        color: theme.color_theme.primary_color,
      );
    } else {
      _write_text(line.line_text_without_trailing_newline);
    }
    _buffer.writeln();
    // Always write the primary span's indicator first so that it's right next
    // to the highlighted text.
    if (primary != null) {
      _write_indicator(line, primary, highlights_by_column);
    }
    for (final highlight in line.highlights) {
      if (highlight.is_primary) {
        continue;
      }
      _write_indicator(line, highlight, highlights_by_column);
    }
  }
  _write_sidebar(end: theme.glyph_theme.upEnd);
  return _buffer.toString();
}

class _HighlightedSourceFileLine {
  final String line_text_without_trailing_newline;
  final int zero_based_line_number_in_source_file;
  final Uri? url_of_source_file_of_line;

  /// All highlights that cover any portion of this line, in source span order.
  ///
  /// This is populated after the initial line is created.
  final List<_SpanHighlightTriple<SourceSpan<SourceLocation>>> highlights;

  const _HighlightedSourceFileLine({
    required this.line_text_without_trailing_newline,
    required this.zero_based_line_number_in_source_file,
    required this.url_of_source_file_of_line,
    required this.highlights,
  });

  @override
  String toString() =>
      '$zero_based_line_number_in_source_file: "$line_text_without_trailing_newline" (${highlights.join(', ')})';
}

/// Information about how to highlight a single section of a source file.
class _SpanHighlightTriple<SOURCESPAN extends SourceSpan<SourceLocation>> {
  /// The section of the source file to highlight.
  ///
  /// This is normalized to make it easier for [_highlight] to work with.
  final SOURCESPAN span;

  /// Whether this is the primary span in the highlight.
  ///
  /// The primary span is highlighted with a different character and colored
  /// differently than non-primary spans.
  final bool is_primary;

  /// The label to include inline when highlighting [span].
  ///
  /// This helps distinguish clarify what each highlight means when multiple are
  /// used in the same message.
  final String? label;

  const _SpanHighlightTriple({
    required this.span,
    this.label,
    this.is_primary = false,
  });

  @override
  String toString() {
    final buffer = StringBuffer();
    if (is_primary) {
      buffer.write('primary ');
    }
    buffer.write(
      '${span.start.line}:${span.start.column}-${span.end.line}:${span.end.column}',
    );
    if (label != null) {
      buffer.write(' ($label)');
    }
    return buffer.toString();
  }
}

// Visible for testing
const String ansi_none = '\u001b[0m';
// endregion

// region file span
/// This is split into a separate class so that `is _FileSpan` checks can be run
/// to make certain operations more efficient. If we used `is FileSpan`, that
/// would break if external classes implemented the interface.
class _FileSpanImpl implements FileSpan {
  @override
  final SourceFile file;
  @override
  final int offset_start;
  @override
  final int offset_end;

  _FileSpanImpl({
    required this.file,
    required this.offset_start,
    required this.offset_end,
  }) {
    if (offset_end < offset_start) {
      throw ArgumentError(
        'End $offset_end must come after start $offset_start.',
      );
    } else if (offset_end > file.length) {
      throw RangeError(
        'End $offset_end must not be greater than the number '
        'of characters in the file, ${file.length}.',
      );
    } else if (offset_start < 0) {
      throw RangeError(
        'Start may not be negative, was $offset_start.',
      );
    }
  }

  @override
  SourceSpan<SourceLocation> make(
    SourceLocation start,
    SourceLocation end,
    String span,
  ) {
    return source_span_factory(
      start: start,
      end: end,
      text: span,
    );
  }

  @override
  Uri? get source_url => file.url;

  @override
  int get length => offset_end - offset_start;

  @override
  SourceLocationFile get start {
    return source_location_file(
      file: file,
      offset: offset_start,
    );
  }

  @override
  SourceLocationFile get end {
    return source_location_file(
      file: file,
      offset: offset_end,
    );
  }

  @override
  String get text => file.get_text(
        offset_start,
        offset_end,
      );

  @override
  String get context {
    final endLine = file.get_line(offset_end);
    final endColumn = file.get_column(offset_end);
    int? endOffset;
    if (endColumn == 0 && endLine != 0) {
      // If [end] is at the very beginning of the line, the span covers the
      // previous newline, so we only want to include the previous line in the
      // context...
      if (length == 0) {
        // ...unless this is a point span, in which case we want to include the
        // next line (or the empty string if this is the end of the file).
        if (endLine == file.lines - 1) {
          return '';
        } else {
          return file.get_text(
            file.get_offset(endLine),
            file.get_offset(endLine + 1),
          );
        }
      } else {
        endOffset = offset_end;
      }
    } else if (endLine == file.lines - 1) {
      // If the span covers the last line of the file, the context should go all
      // the way to the end of the file.
      endOffset = file.length;
    } else {
      // Otherwise, the context should cover the full line on which [end]
      // appears.
      endOffset = file.get_offset(endLine + 1);
    }
    return file.get_text(
      file.get_offset(
        file.get_line(
          offset_start,
        ),
      ),
      endOffset,
    );
  }

  @override
  int compare_to_source_span(
    SourceSpan<SourceLocation> other,
  ) {
    if (other is FileSpan) {
      final result = offset_start.compareTo(
        other.offset_start,
      );
      if (result == 0) {
        return offset_end.compareTo(
          other.offset_end,
        );
      } else {
        return result;
      }
    } else {
      return _source_span_compare(
        this,
        other,
      );
    }
  }

  @override
  SourceSpan<SourceLocation> union(
    SourceSpan<SourceLocation> other,
  ) {
    if (other is! FileSpan) {
      return _source_span_union(
        self: this,
        other: other,
      );
    } else {
      if (offset_start > other.offset_end ||
          other.offset_start > offset_end) {
        throw ArgumentError(
          'Spans $this and $other are disjoint.',
        );
      } else {
        return expand_file_span(
          this,
          other,
        );
      }
    }
  }

  @override
  bool operator ==(
    Object other,
  ) {
    if (other is! FileSpan) {
      return super == other;
    } else {
      return offset_start == other.offset_start &&
          offset_end == other.offset_end &&
          source_url == other.source_url;
    }
  }

  @override
  int get hashCode => start.hashCode + (31 * end.hashCode);

  @override
  String toString() => '<$runtimeType: from $start to $end "$text">';

  @override
  FileSpan subspan(
    int start, [
    int? end,
  ]) {
    RangeError.checkValidRange(
      start,
      end,
      length,
    );
    if (start == 0 && (end == null || end == length)) {
      return this;
    } else {
      return file.span(
        start: offset_start + start,
        end: () {
          if (end == null) {
            return offset_end;
          } else {
            return offset_start + end;
          }
        }(),
      );
    }
  }
}

/// Returns a new span that covers both `this` and [other].
///
/// Unlike union, [other] may be disjoint from `this`. If it is, the text
/// between the two will be covered by the returned span.
// Visible for testing.
FileSpan expand_file_span(
  FileSpan self,
  FileSpan other,
) {
  if (self.source_url != other.source_url) {
    throw ArgumentError(
      'Source URLs \"' +
          to_str_(self.source_url) +
          '\" and '
              " \"" +
          to_str_(other.source_url) +
          "\" don't match.",
    );
  } else {
    final start = min(self.offset_start, other.offset_start);
    final end = max(self.offset_end, other.offset_end);
    return file_span_factory(
      file: self.file,
      start: start,
      end: end,
    );
  }
}
// endregion

// region styles
// region symbols
class _HighlighterGlyphThemeUnicodeImpl implements HighlighterGlyphTheme {
  const _HighlighterGlyphThemeUnicodeImpl();

  @override
  String get bottomLeftCorner => "└";

  @override
  String get cross => "┼";

  @override
  String get downEnd => "╷";

  @override
  String get horizontalLine => "─";

  @override
  String get horizontalLineBold => "━";

  @override
  String get topLeftCorner => "┌";

  @override
  String get upEnd => "╵";

  @override
  String get verticalLine => "│";

  @override
  String get openedOnThisLine => "┬";

  @override
  String get notOpenedOnThisLine => "┌";

  @override
  String get lowerLeftCorner => "└";
}

class _HighlighterGlyphThemeAsciiImpl implements HighlighterGlyphTheme {
  const _HighlighterGlyphThemeAsciiImpl();

  @override
  String get bottomLeftCorner => "'";

  @override
  String get cross => "+";

  @override
  String get downEnd => ",";

  @override
  String get horizontalLine => "-";

  @override
  String get horizontalLineBold => "=";

  @override
  String get topLeftCorner => ",";

  @override
  String get upEnd => "'";

  @override
  String get verticalLine => "|";

  @override
  String get notOpenedOnThisLine => "/";

  @override
  String get openedOnThisLine => "/";

  @override
  String get lowerLeftCorner => "\\";
}
// endregion

// region colors
class _HighlighterColorThemeYellowImpl implements HighlighterColorTheme {
  const _HighlighterColorThemeYellowImpl();

  @override
  String get primary_color => '\u001b[33m';

  @override
  Null get secondary_color => null;
}

class _HighlighterColorThemeRedBlueImpl implements HighlighterColorTheme {
  const _HighlighterColorThemeRedBlueImpl();

  @override
  String get primary_color => '\u001b[31m';

  @override
  String get secondary_color => '\u001b[34m';
}

class _HighlighterColorThemeRedImpl implements HighlighterColorTheme {
  const _HighlighterColorThemeRedImpl();

  @override
  String get primary_color => '\u001b[31m';

  @override
  Null get secondary_color => null;
}

class _HighlighterColorThemeDisabledImpl implements HighlighterColorTheme {
  const _HighlighterColorThemeDisabledImpl();

  @override
  Null get primary_color => null;

  @override
  Null get secondary_color => null;
}

class _HighlighterThemeAnonymousImpl implements HighlighterTheme {
  @override
  final HighlighterGlyphTheme glyph_theme;
  @override
  final HighlighterColorTheme color_theme;

  const _HighlighterThemeAnonymousImpl({
    required this.glyph_theme,
    required this.color_theme,
  });
}
// endregion
// endregion

// region util
/// "Carriage return" control character.
const int _$cr = 0x0D;

/// "Line feed" control character.
const int _$lf = 0x0A;

/// Finds a line in [context] containing [text] at the specified [column].
///
/// Returns the index in [context] where that line begins, or null if none
/// exists.
// Visible for testing.
int? find_line_start({
  required String context,
  required String text,
  required int column,
}) {
  // If the text is empty, we just want to find the first line that has at least
  // [column] characters.
  if (text.isEmpty) {
    int beginningOfLine = 0;
    for (;;) {
      final index = context.indexOf(
        '\n',
        beginningOfLine,
      );
      if (index == -1) {
        if (context.length - beginningOfLine >= column) {
          return beginningOfLine;
        } else {
          return null;
        }
      } else {
        if (index - beginningOfLine >= column) {
          return beginningOfLine;
        }
        beginningOfLine = index + 1;
      }
    }
  }
  int index = context.indexOf(text);
  while (index != -1) {
    // Start looking before [index] in case [text] starts with a newline.
    final lineStart = () {
      if (index == 0) {
        return 0;
      } else {
        return context.lastIndexOf(
              '\n',
              index - 1,
            ) +
            1;
      }
    }();
    final textColumn = index - lineStart;
    if (column == textColumn) {
      return lineStart;
    } else {
      index = context.indexOf(
        text,
        index + 1,
      );
    }
  }
  return null;
}
// endregion
// endregion
