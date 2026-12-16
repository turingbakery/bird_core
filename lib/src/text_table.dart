import 'dart:math' show max;

import 'package:characters/characters.dart';

import 'package:bird_core/eq.dart';

// region table
const TextTableFactoryImpl TextTables = TextTableFactoryImpl();

abstract class TextTable {
  int get rowCount;

  int get columnCount;

  PositionedTextCell? getOrNull(
    int row,
    int column,
  );

  Iterable<String> render();

  String generate();
}

/// TODO It should be possible to easily configure all factory methods or at least override their defaults.
/// TODO Maybe have a config builder that contains defaults and use those defaults, and a custom config builder for each factory method that can be overridden.
class TextTableFactoryImpl {
  const TextTableFactoryImpl();

  TextTableImpl matrix(
    Iterable<List<String>> data,
  ) =>
      deflt(
        TextTableSections.make(
          cellStyle: TextCellStyles.raw(
            borderRight: true,
            borderBottom: true,
            paddingLeft: 1,
            paddingRight: 1,
          ),
          rows: data.map(
            (a) => TextRows.make(
              cells: a.map(TextCells.deflt),
              cellStyle: TextCellStyles.none(),
            ),
          ),
        ),
        borders: TextBorders.rounded(),
      );

  TextTableImpl deflt(
    TextTableSection body, {
    TextBorder borders = const TextBorderAsciiImpl(),
  }) =>
      raw(
        body: body,
        header: null,
        footer: null,
        cellStyle: TextCellStyles.none(),
        tableStyle: const TableStyleImpl(border: true),
        layoutFactory: TextTableLayouts.simple,
        border: borders,
      );

  TextTableImpl deflt_header_body({
    required TextTableSection header,
    required TextTableSection body,
  }) =>
      raw(
        footer: null,
        tableStyle: const TableStyleImpl(border: true),
        body: body,
        header: header,
        cellStyle: TextCellStyles.none(),
        layoutFactory: TextTableLayouts.simple,
        border: TextBorders.ascii(),
      );

  TextTableImpl raw({
    required TextTableSection body,
    required TextTableSection? header,
    required TextTableSection? footer,
    required TextCellStyle cellStyle,
    required TextTableStyle? tableStyle,
    required TextTableLayout Function(PositionedTextCell) layoutFactory,
    required TextBorder border,
  }) =>
      TextTableImpl(
        body: body,
        header: header,
        footer: footer,
        cellStyle: cellStyle,
        tableStyle: tableStyle,
        layoutFactory: layoutFactory,
        border: border,
      );
}

// TODO explicit equality.
class TextTableImpl implements TextTable {
  final TextTableSection body;
  final TextTableSection? header;
  final TextTableSection? footer;
  final TextCellStyle cellStyle;
  final TextTableStyle? tableStyle;
  late List<PositionedTextCell> positionedCells;
  late List<List<PositionedTextCell?>> _cellTable;
  final TextTableLayout Function(PositionedTextCell) layoutFactory;
  final TextBorder border;
  @override
  final int rowCount;
  @override
  late int columnCount;

  TextTableImpl({
    required this.body,
    required this.header,
    required this.footer,
    required this.cellStyle,
    required this.tableStyle,
    required this.layoutFactory,
    required this.border,
  }) : rowCount = (header?.rows.length ?? 0) +
            body.rows.length +
            (footer?.rows.length ?? 0) {
    final rowSpanCarries = IntCounts._();
    final positionedCells = <PositionedTextCell>[];
    final _cellTable = <List<PositionedTextCell?>>[];
    int rowIndex = 0;
    for (final section
        in [header, body, footer].where((element) => element != null)) {
      final sectionStyle = cellStyle.overrideTo(section!.cellStyle);
      for (final row in section.rows) {
        final rowStyle = sectionStyle.overrideTo(row.cellStyle);
        final cellRow = <PositionedTextCell?>[];
        _cellTable.add(cellRow);
        int columnIndex = 0;
        int rawColumnIndex = 0;
        for (final cell in row.cells) {
          // Check for any previous rows' cells whose >1 rowSpan carries them into this row.
          // When found, add them to the current row, pushing remaining cells to the right.
          while (columnIndex < rowSpanCarries.size &&
              rowSpanCarries[columnIndex] > 0) {
            cellRow.add(_cellTable[rowIndex - 1][columnIndex]);
            rowSpanCarries.set(columnIndex, rowSpanCarries[columnIndex] - 1);
            columnIndex++;
          }
          final canonicalStyle = rowStyle.overrideTo(cell.style);
          final positionedCell = PositionedTextCellImpl(
            rowIndex: rowIndex,
            columnIndex: columnIndex,
            cell: cell,
            canonicalStyle: canonicalStyle,
          );
          positionedCells.add(positionedCell);
          final rowSpan = cell.rowSpan;
          assert(
            rowIndex + rowSpan <= rowCount,
            'Cell $rawColumnIndex in row $rowIndex has rowSpan=$rowSpan but table rowCount=$rowCount',
          );
          final rowSpanCarry = rowSpan - 1;
          int count = cell.columnSpan;
          while (count-- > 0) {
            cellRow.add(positionedCell);
            rowSpanCarries.set(columnIndex, rowSpanCarry);
            columnIndex++;
          }
          rawColumnIndex++;
        }
        // Check for any previous rows' cells whose >1 rowSpan carries them into this row.
        // When found, add them to the current row, filling any gaps with null.
        while (columnIndex < rowSpanCarries.size) {
          if (rowSpanCarries[columnIndex] > 0) {
            cellRow.add(_cellTable[rowIndex - 1][columnIndex]);
            rowSpanCarries.set(columnIndex, rowSpanCarries[columnIndex] - 1);
          } else {
            cellRow.add(null);
          }
          columnIndex++;
        }
        rowIndex++;
      }
    }
    columnCount = rowSpanCarries.size;
    this.positionedCells = positionedCells;
    this._cellTable = _cellTable;
  }

  @override
  PositionedTextCell? getOrNull(
    int row,
    int column,
  ) {
    if (row < 0 || column < 0 || row >= _cellTable.length) {
      return null;
    } else {
      final cols = _cellTable[row];
      if (column >= cols.length) {
        return null;
      } else {
        return cols[column];
      }
    }
  }

  @override
  Iterable<String> render() {
    final layouts = {
      for (final a in positionedCells) a.cell: layoutFactory(a),
    };
    final columnWidths = List<int>.filled(columnCount, 1);
    final columnBorderWidths = List<int>.filled(columnCount + 1, 0);
    final rowHeights = List<int>.filled(rowCount, 1);
    final rowBorderHeights = List<int>.filled(rowCount + 1, 0);
    for (final positionedCell in positionedCells) {
      final rowIndex = positionedCell.rowIndex;
      final columnIndex = positionedCell.columnIndex;
      final cell = positionedCell.cell;
      final canonicalStyle = positionedCell.canonicalStyle;
      final layout = layouts[cell]!;
      final columnSpan = cell.columnSpan;
      if (columnSpan == 1) {
        final currentWidth = columnWidths[columnIndex];
        final contentWidth = layout.measureWidth();
        if (contentWidth > currentWidth) {
          columnWidths[columnIndex] = contentWidth;
        }
      }
      final rowSpan = cell.rowSpan;
      if (rowSpan == 1) {
        final currentHeight = rowHeights[rowIndex];
        final contentHeight = layout.measureHeight();
        if (contentHeight > currentHeight) {
          rowHeights[rowIndex] = contentHeight;
        }
      }
      if ((columnIndex == 0 && tableStyle?.border == true ||
              canonicalStyle.borderLeft == true) &&
          (columnIndex > 0 || tableStyle?.borderStyle != BorderStyle.Hidden)) {
        columnBorderWidths[columnIndex] = 1;
      }
      if ((columnIndex + columnSpan == columnCount &&
                  tableStyle?.border == true ||
              canonicalStyle.borderRight == true) &&
          (columnIndex + columnSpan < columnCount ||
              tableStyle?.borderStyle != BorderStyle.Hidden)) {
        columnBorderWidths[columnIndex + columnSpan] = 1;
      }
      if ((rowIndex == 0 && tableStyle?.border == true ||
              canonicalStyle.borderTop == true) &&
          (rowIndex > 0 || tableStyle?.borderStyle != BorderStyle.Hidden)) {
        rowBorderHeights[rowIndex] = 1;
      }
      if ((rowIndex + rowSpan == rowCount && tableStyle?.border == true ||
              canonicalStyle.borderBottom == true) &&
          (rowIndex + rowSpan < rowCount ||
              tableStyle?.borderStyle != BorderStyle.Hidden)) {
        rowBorderHeights[rowIndex + rowSpan] = 1;
      }
    }
    final sortedColumnSpanCells =
        positionedCells.where((it) => it.cell.columnSpan > 1).toList()
          ..sort(
            (a, b) =>
                Comparable.compare(a.cell.columnSpan, b.cell.columnSpan),
          );
    int _plus(int a, int b) => a + b;
    for (final positionedCell in sortedColumnSpanCells) {
      final columnIndex = positionedCell.columnIndex;
      final cell = positionedCell.cell;
      final layout = layouts[cell]!;
      final columnSpan = cell.columnSpan;
      final contentWidth = layout.measureWidth();
      final columnSpanIndices = [
        for (int i = columnIndex; i < columnIndex + columnSpan; i++) i
      ];
      final currentSpanColumnWidth =
          columnSpanIndices.map((e) => columnWidths[e]).fold(0, _plus);
      final currentSpanBorderWidth = [
        for (int i = columnIndex; i < columnIndex + columnSpan; i++) i
      ].map((e) => columnBorderWidths[e]).fold(0, _plus);
      final currentSpanWidth = currentSpanColumnWidth + currentSpanBorderWidth;
      final remainingSize = contentWidth - currentSpanWidth;
      if (remainingSize > 0) {
        // TODO change to distribute remaining size proportionally to the existing widths?
        final commonSize = remainingSize ~/ columnSpan;
        final extraSize = remainingSize - (commonSize * columnSpan);
        for (int spanIndex = 0;
            spanIndex < columnSpanIndices.length;
            spanIndex++) {
          final targetColumnIndex = columnSpanIndices[spanIndex];
          final additionalSize = () {
            if (spanIndex < extraSize) {
              return commonSize + 1;
            } else {
              return commonSize;
            }
          }();
          final currentWidth = columnWidths[targetColumnIndex];
          final newWidth = currentWidth + additionalSize;
          columnWidths[targetColumnIndex] = newWidth;
        }
      }
    }
    final sortedRowSpanCells = positionedCells //
        .where((it) => it.cell.rowSpan > 1)
        .toList()
      ..sort((a, b) =>
          Comparable.compare(a.cell.rowSpan, b.cell.rowSpan));
    for (final positionedCell in sortedRowSpanCells) {
      final rowIndex = positionedCell.rowIndex;
      final cell = positionedCell.cell;
      final layout = layouts[cell]!;
      final rowSpan = cell.rowSpan;
      final contentHeight = layout.measureHeight();
      final rowSpanIndices = [
        for (int i = rowIndex; i < rowIndex + rowSpan; i++) i,
      ];
      final currentSpanRowHeight =
          rowSpanIndices.map((it) => rowHeights[it]).fold(0, _plus);
      final currentSpanBorderHeight = [
        for (int i = rowIndex + 1; i < rowIndex + rowSpan; i++)
          rowBorderHeights[i],
      ].fold(0, _plus);
      final currentSpanHeight = currentSpanRowHeight + currentSpanBorderHeight;
      final remainingSize = contentHeight - currentSpanHeight;
      if (remainingSize > 0) {
        // TODO change to distribute remaining size proportionally to the existing widths?
        final commonSize = remainingSize ~/ rowSpan;
        final extraSize = remainingSize - (commonSize * rowSpan);
        int spanIndex = 0;
        for (final targetRowIndex in rowSpanIndices) {
          final additionalSize = () {
            if (spanIndex < extraSize) {
              return commonSize + 1;
            } else {
              return commonSize;
            }
          }();
          final currentHeight = rowHeights[targetRowIndex];
          final newHeight = currentHeight + additionalSize;
          rowHeights[targetRowIndex] = newHeight;
          spanIndex++;
        }
      }
    }
    final tableLefts = List<int>.filled(columnWidths.length + 1, 0);
    int left = 0;
    for (final i in Iterable<int>.generate(columnWidths.length)) {
      tableLefts[i] = left;
      left += columnWidths[i] + columnBorderWidths[i];
    }
    tableLefts[columnWidths.length] = left;
    final tableTops = List<int>.filled(rowHeights.length + 1, 0);
    int top = 0;
    for (final i in Iterable<int>.generate(rowHeights.length)) {
      tableTops[i] = top;
      top += rowHeights[i] + rowBorderHeights[i];
    }
    tableTops[rowHeights.length] = top;
    final surface = TextCanvases.surface(
      left + columnBorderWidths[columnWidths.length],
      top + rowBorderHeights[rowHeights.length],
    );
    for (final rowIndex in Iterable<int>.generate(rowCount + 1)) {
      final rowDrawStartIndex = tableTops[rowIndex];
      for (final columnIndex in Iterable<int>.generate(columnCount + 1)) {
        final positionedCell = getOrNull(rowIndex, columnIndex);
        final cell = positionedCell?.cell;
        final cellCanonicalStyle = positionedCell?.canonicalStyle;
        final previousRowPositionedCell = getOrNull(rowIndex, columnIndex - 1);
        final previousRowCell = previousRowPositionedCell?.cell;
        final previousRowCellCanonicalStyle =
            previousRowPositionedCell?.canonicalStyle;
        final previousColumnPositionedCell =
            getOrNull(rowIndex - 1, columnIndex);
        final previousColumnCell = previousColumnPositionedCell?.cell;
        final previousColumnCellCanonicalStyle =
            previousColumnPositionedCell?.canonicalStyle;
        final columnDrawStartIndex = tableLefts[columnIndex];
        final rowBorderHeight = rowBorderHeights[rowIndex];
        final hasRowBorder = rowBorderHeight != 0;
        final columnBorderWidth = columnBorderWidths[columnIndex];
        final hasColumnBorder = columnBorderWidth != 0;
        if (hasRowBorder && hasColumnBorder) {
          final previousRowColumnPositionedCell =
              getOrNull(rowIndex - 1, columnIndex - 1);
          final previousRowColumnCell = previousRowColumnPositionedCell?.cell;
          final previousRowColumnCellCanonicalStyle =
              previousRowColumnPositionedCell?.canonicalStyle;
          final cornerTopBorder =
              !identical(previousRowColumnCell, previousColumnCell) &&
                  (previousRowColumnCellCanonicalStyle?.borderRight == true ||
                      previousColumnCellCanonicalStyle?.borderLeft == true ||
                      rowIndex > 0 &&
                          (columnIndex == 0 || columnIndex == columnCount) &&
                          tableStyle?.border == true);
          final cornerLeftBorder =
              !identical(previousRowColumnCell, previousRowCell) &&
                  (previousRowColumnCellCanonicalStyle?.borderBottom == true ||
                      previousRowCellCanonicalStyle?.borderTop == true ||
                      columnIndex > 0 &&
                          (rowIndex == 0 || rowIndex == rowCount) &&
                          tableStyle?.border == true);
          final cornerBottomBorder = !identical(previousRowCell, cell) &&
              (previousRowCellCanonicalStyle?.borderRight == true ||
                  cellCanonicalStyle?.borderLeft == true ||
                  rowIndex < rowCount &&
                      (columnIndex == 0 || columnIndex == columnCount) &&
                      tableStyle?.border == true);
          final cornerRightBorder = !identical(previousColumnCell, cell) &&
              (previousColumnCellCanonicalStyle?.borderBottom == true ||
                  cellCanonicalStyle?.borderTop == true ||
                  columnIndex < columnCount &&
                      (rowIndex == 0 || rowIndex == rowCount) &&
                      tableStyle?.border == true);
          if (cornerTopBorder ||
              cornerLeftBorder ||
              cornerBottomBorder ||
              cornerRightBorder) {
            final borderChar = border.get(
              down: cornerBottomBorder,
              up: cornerTopBorder,
              left: cornerLeftBorder,
              right: cornerRightBorder,
            );
            surface.set(rowDrawStartIndex, columnDrawStartIndex, borderChar);
          }
        }
        if (hasColumnBorder &&
            !identical(previousRowCell, cell) &&
            (previousRowCellCanonicalStyle?.borderRight == true ||
                cellCanonicalStyle?.borderLeft == true ||
                (columnIndex == 0 || columnIndex == columnCount) &&
                    tableStyle?.border == true)) {
          final rowDrawEndIndex =
              tableTops[rowIndex + 1]; // Safe given cell != null.
          final borderChar = border.vertical;
          for (final rowDrawIndex in [
            for (int i = rowDrawStartIndex + rowBorderHeight;
                i < rowDrawEndIndex;
                i++)
              i
          ]) {
            surface.set(rowDrawIndex, columnDrawStartIndex, borderChar);
          }
        }
        if (hasRowBorder &&
            !identical(previousColumnCell, cell) &&
            (previousColumnCellCanonicalStyle?.borderBottom == true ||
                cellCanonicalStyle?.borderTop == true ||
                (rowIndex == 0 || rowIndex == rowCount) &&
                    tableStyle?.border == true)) {
          final columnDrawEndIndex =
              tableLefts[columnIndex + 1]; // Safe given cell != null
          final borderChar = border.horizontal;
          for (final columnDrawIndex in [
            for (int i = columnDrawStartIndex + columnBorderWidth;
                i < columnDrawEndIndex;
                i++)
              i
          ]) {
            surface.set(rowDrawStartIndex, columnDrawIndex, borderChar);
          }
        }
      }
    }
    for (final positionedCell in positionedCells) {
      final rowIndex = positionedCell.rowIndex;
      final columnIndex = positionedCell.columnIndex;
      final cell = positionedCell.cell;
      final cellLeft =
          tableLefts[columnIndex] + columnBorderWidths[columnIndex];
      final cellRight = tableLefts[columnIndex + cell.columnSpan];
      final cellTop = tableTops[rowIndex] + rowBorderHeights[rowIndex];
      final cellBottom = tableTops[rowIndex + cell.rowSpan];
      final canvas = surface.clip(cellLeft, cellRight, cellTop, cellBottom);
      final layout = layouts[cell]!;
      layout.draw(canvas);
    }
    return surface.render();
  }

  @override
  bool operator ==(
    Object other,
  ) =>
      identical(this, other) ||
      other is TextTableImpl &&
          runtimeType == other.runtimeType &&
          header == other.header &&
          body == other.body &&
          footer == other.footer &&
          cellStyle == other.cellStyle &&
          tableStyle == other.tableStyle &&
          rowCount == other.rowCount &&
          columnCount == other.columnCount;

  @override
  int get hashCode =>
      header.hashCode ^
      body.hashCode ^
      footer.hashCode ^
      cellStyle.hashCode ^
      tableStyle.hashCode ^
      rowCount.hashCode ^
      columnCount.hashCode;

  @override
  String toString() =>
      'Table{header: $header, body: $body, footer: $footer, cellStyle: $cellStyle, tableStyle: $tableStyle, rowCount: $rowCount, columnCount: $columnCount}';

  @override
  String generate() => render().join("\n");
}

class IntCountsFactory {
  const IntCountsFactory();

  IntCounts make() => IntCounts._();
}

class IntCounts {
  List<int> data = List<int>.filled(10, 0);

  int size = 0;

  IntCounts._();

  int operator [](
    int index,
  ) {
    if (index >= size) {
      return 0;
    } else {
      return data[index];
    }
  }

  void set(
    int index,
    int value,
  ) {
    final newSize = index + 1;
    while (newSize >= data.length) {
      final newData = List<int>.filled(data.length * 2, 0);
      newData.setRange(0, data.length, data);
      data = newData;
    }
    data[index] = value;
    size = max(size, newSize);
  }

  @override
  String toString() => 'IntCounts{data: $data, size: $size}';
}
// endregion

// region borders
const TextBorderFactoryImpl TextBorders = TextBorderFactoryImpl();

abstract class TextBorder {
  String get empty;

  String get down;

  String get up;

  String get vertical;

  String get right;

  String get downAndRight;

  String get upAndRight;

  String get verticalAndRight;

  String get left;

  String get downAndLeft;

  String get upAndLeft;

  String get verticalAndLeft;

  String get horizontal;

  String get downAndHorizontal;

  String get upAndHorizontal;

  String get verticalAndHorizontal;

  String get({
    bool down = false,
    bool up = false,
    bool right = false,
    bool left = false,
  });
}

//
// Private.
//

class TextBorderFactoryImpl {
  const TextBorderFactoryImpl();

  TextBorderThinImpl deflt() => const TextBorderThinImpl();

  TextBorderRoundedImpl rounded() => const TextBorderRoundedImpl();

  TextBorderAsciiImpl ascii() => const TextBorderAsciiImpl();

  TextBorderHeavyImpl heavy() => const TextBorderHeavyImpl();

  TextBorderParsedImpl parsed(
    String string,
  ) {
    return from_characters(string);
  }

  TextBorderParsedImpl from_characters(
    String characters,
  ) {
    assert(
      characters.length == 16,
      'Border string must contain exactly 16 characters, but got ${characters.length} in $characters',
    );
    return TextBorderParsedImpl(
      empty: characters[0],
      down: characters[1],
      up: characters[2],
      vertical: characters[3],
      right: characters[4],
      downAndRight: characters[5],
      upAndRight: characters[6],
      verticalAndRight: characters[7],
      left: characters[8],
      downAndLeft: characters[9],
      upAndLeft: characters[10],
      verticalAndLeft: characters[11],
      horizontal: characters[12],
      downAndHorizontal: characters[13],
      upAndHorizontal: characters[14],
      verticalAndHorizontal: characters[15],
    );
  }

  TextBorder raw(
    String empty,
    String down,
    String up,
    String vertical,
    String right,
    String downAndRight,
    String upAndRight,
    String verticalAndRight,
    String left,
    String downAndLeft,
    String upAndLeft,
    String verticalAndLeft,
    String horizontal,
    String downAndHorizontal,
    String upAndHorizontal,
    String verticalAndHorizontal,
  ) {
    return TextBorderParsedImpl(
      empty: empty,
      down: down,
      up: up,
      vertical: vertical,
      right: right,
      downAndRight: downAndRight,
      upAndRight: upAndRight,
      verticalAndRight: verticalAndRight,
      left: left,
      downAndLeft: downAndLeft,
      upAndLeft: upAndLeft,
      verticalAndLeft: verticalAndLeft,
      horizontal: horizontal,
      downAndHorizontal: downAndHorizontal,
      upAndHorizontal: upAndHorizontal,
      verticalAndHorizontal: verticalAndHorizontal,
    );
  }
}

class TextBorderThinImpl with TextBorderGetMixin {
  const TextBorderThinImpl();

  @override
  String get empty => " ";

  @override
  String get down => "╷";

  @override
  String get up => "╵";

  @override
  String get vertical => "│";

  @override
  String get right => "╶";

  @override
  String get downAndRight => "┌";

  @override
  String get upAndRight => "└";

  @override
  String get verticalAndRight => "├";

  @override
  String get left => "╴";

  @override
  String get downAndLeft => "┐";

  @override
  String get upAndLeft => "┘";

  @override
  String get verticalAndLeft => "┤";

  @override
  String get horizontal => "─";

  @override
  String get downAndHorizontal => "┬";

  @override
  String get upAndHorizontal => "┴";

  @override
  String get verticalAndHorizontal => "┼";
}

class TextBorderRoundedImpl with TextBorderGetMixin {
  const TextBorderRoundedImpl();

  @override
  String get empty => " ";

  @override
  String get down => "╷";

  @override
  String get up => "╵";

  @override
  String get vertical => "│";

  @override
  String get right => "╶";

  @override
  String get downAndRight => "╭";

  @override
  String get upAndRight => "╰";

  @override
  String get verticalAndRight => "├";

  @override
  String get left => "╴";

  @override
  String get downAndLeft => "╮";

  @override
  String get upAndLeft => "╯";

  @override
  String get verticalAndLeft => "┤";

  @override
  String get horizontal => "─";

  @override
  String get downAndHorizontal => "┬";

  @override
  String get upAndHorizontal => "┴";

  @override
  String get verticalAndHorizontal => "┼";
}

class TextBorderAsciiImpl with TextBorderGetMixin {
  const TextBorderAsciiImpl();

  @override
  String get empty => " ";

  @override
  String get down => " ";

  @override
  String get up => " ";

  @override
  String get vertical => "|";

  @override
  String get right => " ";

  @override
  String get downAndRight => "+";

  @override
  String get upAndRight => "+";

  @override
  String get verticalAndRight => "+";

  @override
  String get left => " ";

  @override
  String get downAndLeft => "+";

  @override
  String get upAndLeft => "+";

  @override
  String get verticalAndLeft => "+";

  @override
  String get horizontal => "-";

  @override
  String get downAndHorizontal => "+";

  @override
  String get upAndHorizontal => "+";

  @override
  String get verticalAndHorizontal => "+";
}

class TextBorderHeavyImpl with TextBorderGetMixin {
  const TextBorderHeavyImpl();

  @override
  String get empty => " ";

  @override
  String get down => "╹";

  @override
  String get up => "╹";

  @override
  String get vertical => "┃";

  @override
  String get right => "╺";

  @override
  String get downAndRight => "┏";

  @override
  String get upAndRight => "┗";

  @override
  String get verticalAndRight => "┣";

  @override
  String get left => "╸";

  @override
  String get downAndLeft => "┓";

  @override
  String get upAndLeft => "┛";

  @override
  String get verticalAndLeft => "┫";

  @override
  String get horizontal => "━";

  @override
  String get downAndHorizontal => "┳";

  @override
  String get upAndHorizontal => "┻";

  @override
  String get verticalAndHorizontal => "╋";
}

class TextBorderParsedImpl with TextBorderGetMixin implements TextBorder {
  @override
  final String empty;
  @override
  final String down;
  @override
  final String up;
  @override
  final String vertical;
  @override
  final String right;
  @override
  final String downAndRight;
  @override
  final String upAndRight;
  @override
  final String verticalAndRight;
  @override
  final String left;
  @override
  final String downAndLeft;
  @override
  final String upAndLeft;
  @override
  final String verticalAndLeft;
  @override
  final String horizontal;
  @override
  final String downAndHorizontal;
  @override
  final String upAndHorizontal;
  @override
  final String verticalAndHorizontal;

  const TextBorderParsedImpl({
    required this.empty,
    required this.down,
    required this.up,
    required this.vertical,
    required this.right,
    required this.downAndRight,
    required this.upAndRight,
    required this.verticalAndRight,
    required this.left,
    required this.downAndLeft,
    required this.upAndLeft,
    required this.verticalAndLeft,
    required this.horizontal,
    required this.downAndHorizontal,
    required this.upAndHorizontal,
    required this.verticalAndHorizontal,
  });
}

mixin TextBorderGetMixin implements TextBorder {
  @override
  String get({
    bool down = false,
    bool up = false,
    bool right = false,
    bool left = false,
  }) {
    if (up & down & left & right) {
      return this.verticalAndHorizontal;
    } else if (up & down & left & !right) {
      return this.verticalAndLeft;
    } else if (up & down & !left & right) {
      return this.verticalAndRight;
    } else if (up & down & !left & !right) {
      return this.vertical;
    } else if (up & !down & left & right) {
      return this.upAndHorizontal;
    } else if (up & !down & left & !right) {
      return this.upAndLeft;
    } else if (up & !down & !left & right) {
      return this.upAndRight;
    } else if (up & !down & !left & !right) {
      return this.up;
    } else if (!up & down & left & right) {
      return this.downAndHorizontal;
    } else if (!up & down & left & !right) {
      return this.downAndLeft;
    } else if (!up & down & !left & right) {
      return this.downAndRight;
    } else if (!up & down & !left & !right) {
      return this.down;
    } else if (!up & !down & left & right) {
      return this.horizontal;
    } else if (!up & !down & left & !right) {
      return this.left;
    } else if (!up & !down & !left & right) {
      return this.right;
    } else if (!up & !down & !left & !right) {
      return this.empty;
    } else {
      throw Exception("Invalid State");
    }
  }
}
// endregion

// region canvas
const TextCanvasFactoryImpl TextCanvases = TextCanvasFactoryImpl();

abstract class TextCanvasFactory {
  TextCanvas surface(
    int width,
    int height,
  );

  TextCanvas clipped({
    required TextCanvas canvas,
    required int left,
    required int right,
    required int top,
    required int bottom,
  });
}

abstract class TextCanvas {
  int get width;

  int get height;

  TextCanvas clip(
    int left,
    int right,
    int top,
    int bottom,
  );

  Iterable<String> render();

  void write(
    int row,
    int column,
    String string,
  );

  void set(
    int? row,
    int? column,
    String char,
  );

  void setCharacter(
    int? row,
    int? column,
    String unicodeChar,
  );
}

//
// Private.
//

class TextCanvasFactoryImpl implements TextCanvasFactory {
  const TextCanvasFactoryImpl();

  @override
  TextCanvas clipped({
    required TextCanvas canvas,
    required int left,
    required int right,
    required int top,
    required int bottom,
  }) =>
      TextCanvasClippedImpl(
        canvas: canvas,
        left: left,
        right: right,
        top: top,
        bottom: bottom,
      );

  @override
  TextCanvas surface(
    int width,
    int height,
  ) =>
      TextCanvasSurfaceImpl(
        List.filled(
          height,
          [for (int i = 0; i < width; i++) ' '].join(''),
        ),
        width,
        height,
      );
}

class TextCanvasSurfaceImpl implements TextCanvas {
  @override
  final int width;
  @override
  final int height;
  final List<String> rowBuilders;

  const TextCanvasSurfaceImpl(
    this.rowBuilders,
    this.width,
    this.height,
  );

  @override
  void setCharacter(
    int? row,
    int? column,
    String unicodeChar,
  ) {
    final writeIndex =
        TableStringExtensions.visualIndex(rowBuilders[row!], column);
    rowBuilders[row] =
        rowBuilders[row].replaceRange(writeIndex, writeIndex + 1, unicodeChar);
  }

  @override
  void write(
    int row,
    int column,
    String string,
  ) {
    var lineIndex = 0;
    for (final line in string.split('\n')) {
      final rowBuilder = rowBuilders[row + lineIndex];
      final writeStartIndex =
          TableStringExtensions.visualIndex(rowBuilder, column);
      final writeEndIndex = TableStringExtensions.visualIndex(
        rowBuilder,
        column + TableStringExtensions.visualCodePointCount(line),
      );
      rowBuilders[row + lineIndex] =
          rowBuilder.replaceRange(writeStartIndex, writeEndIndex, line);
      lineIndex++;
    }
  }

  @override
  void set(
    int? row,
    int? column,
    String char,
  ) {
    assert(
      char.length <= 1,
      "The given string must be a character or empty.",
    );
    setCharacter(row, column, char);
  }

  @override
  TextCanvas clip(
    int left,
    int right,
    int top,
    int bottom,
  ) =>
      TextCanvasClippedImpl(
        canvas: this,
        left: left,
        right: right,
        top: top,
        bottom: bottom,
      );

  @override
  Iterable<String> render() => rowBuilders;
}

class TextCanvasClippedImpl implements TextCanvas {
  final TextCanvas canvas;
  final int left;
  final int right;
  final int top;
  final int bottom;

  const TextCanvasClippedImpl({
    required this.left,
    required this.right,
    required this.top,
    required this.bottom,
    required this.canvas,
  });

  @override
  int get width => right - left;

  @override
  int get height => bottom - top;

  @override
  void set(
    int? row,
    int? column,
    String char,
  ) {
    assert(
      char.length <= 1,
      "The given string must be a character or empty.",
    );
    setCharacter(row, column, char);
  }

  @override
  TextCanvas clip(
    int left,
    int right,
    int top,
    int bottom,
  ) =>
      TextCanvasClippedImpl(
        canvas: this,
        left: left,
        right: right,
        top: top,
        bottom: bottom,
      );

  @override
  void setCharacter(
    int? row,
    int? column,
    String unicodeChar,
  ) =>
      canvas.setCharacter(top + row!, left + column!, unicodeChar);

  @override
  void write(
    int row,
    int column,
    String string,
  ) =>
      canvas.write(
        top + row,
        left + column,
        string,
      );

  @override
  Iterable<String> render() => canvas.render();
}
// endregion

// region cell
abstract class TextCell {
  String get content;

  int get columnSpan;

  int get rowSpan;

  TextCellStyle? get style;
}

extension TextCells on Never {
  static TextCellImpl deflt(
    String content,
  ) =>
      simple(content);

  static TextCellImpl simple(
    String content, {
    int columnSpan = 1,
    int rowSpan = 1,
    TextCellStyle? style,
  }) =>
      raw(
        content: content,
        columnSpan: columnSpan,
        rowSpan: rowSpan,
        style: style,
      );

  static TextCellImpl raw({
    required String content,
    required int columnSpan,
    required int rowSpan,
    required TextCellStyle? style,
  }) =>
      TextCellImpl(
        content,
        columnSpan: columnSpan,
        rowSpan: rowSpan,
        style: style,
      );
}

// TODO explicit equality.
class TextCellImpl implements TextCell {
  @override
  final String content;
  @override
  final int columnSpan;
  @override
  final int rowSpan;
  @override
  final TextCellStyle? style;

  const TextCellImpl(
    this.content, {
    this.style,
    this.columnSpan = 1,
    this.rowSpan = 1,
  });

  @override
  bool operator ==(
    Object other,
  ) =>
      identical(this, other) ||
      other is TextCell &&
          runtimeType == other.runtimeType &&
          content == other.content &&
          columnSpan == other.columnSpan &&
          rowSpan == other.rowSpan &&
          style == other.style;

  @override
  int get hashCode =>
      content.hashCode ^
      columnSpan.hashCode ^
      rowSpan.hashCode ^
      style.hashCode;

  @override
  String toString() =>
      'Cell{content: ' +
      content +
      ', columnSpan: ' +
      columnSpan.toString() +
      ', rowSpan: ' +
      rowSpan.toString() +
      ', style: ' +
      style.toString();
}
// endregion

// region cell style
const TextCellStyleFactoryImpl TextCellStyles = TextCellStyleFactoryImpl();

abstract class TextCellStyleFactory {
  TextCellStyle none();

  TextCellStyle raw({
    int? paddingLeft,
    int? paddingRight,
    int? paddingTop,
    int? paddingBottom,
    bool? borderLeft,
    bool? borderRight,
    bool? borderTop,
    bool? borderBottom,
    TextCellAlignment? alignment,
  });
}

abstract class TextCellStyle {
  int? get paddingLeft;

  int? get paddingRight;

  int? get paddingTop;

  int? get paddingBottom;

  bool? get borderLeft;

  bool? get borderRight;

  bool? get borderTop;

  bool? get borderBottom;

  TextCellAlignment? get alignment;

  /// Changes properties to their non nullable couterparts
  /// in [override] if they are null in this object.
  TextCellStyle overrideTo(
    TextCellStyle? override,
  );
}

//
// Private.
//

class TextCellStyleFactoryImpl implements TextCellStyleFactory {
  const TextCellStyleFactoryImpl();

  @override
  TextCellStyleImpl none() {
    return const TextCellStyleImpl();
  }

  @override
  TextCellStyle raw({
    int? paddingLeft,
    int? paddingRight,
    int? paddingTop,
    int? paddingBottom,
    bool? borderLeft,
    bool? borderRight,
    bool? borderTop,
    bool? borderBottom,
    TextCellAlignment? alignment,
  }) {
    return TextCellStyleImpl(
      paddingLeft: paddingLeft,
      paddingRight: paddingRight,
      paddingTop: paddingTop,
      paddingBottom: paddingBottom,
      borderLeft: borderLeft,
      borderRight: borderRight,
      borderTop: borderTop,
      borderBottom: borderBottom,
      alignment: alignment,
    );
  }
}

// TODO explicit equality.
class TextCellStyleImpl implements TextCellStyle {
  @override
  final int? paddingLeft;
  @override
  final int? paddingRight;
  @override
  final int? paddingTop;
  @override
  final int? paddingBottom;
  @override
  final bool? borderLeft;
  @override
  final bool? borderRight;
  @override
  final bool? borderTop;
  @override
  final bool? borderBottom;
  @override
  final TextCellAlignment? alignment;

  const TextCellStyleImpl({
    this.paddingLeft,
    this.paddingRight,
    this.paddingTop,
    this.paddingBottom,
    this.borderLeft,
    this.borderRight,
    this.borderTop,
    this.borderBottom,
    this.alignment,
  });

  @override
  bool operator ==(
    Object other,
  ) =>
      identical(this, other) ||
      other is TextCellStyle &&
          runtimeType == other.runtimeType &&
          paddingLeft == other.paddingLeft &&
          paddingRight == other.paddingRight &&
          paddingTop == other.paddingTop &&
          paddingBottom == other.paddingBottom &&
          borderLeft == other.borderLeft &&
          borderRight == other.borderRight &&
          borderTop == other.borderTop &&
          borderBottom == other.borderBottom &&
          alignment == other.alignment;

  @override
  int get hashCode =>
      paddingLeft.hashCode ^
      paddingRight.hashCode ^
      paddingTop.hashCode ^
      paddingBottom.hashCode ^
      borderLeft.hashCode ^
      borderRight.hashCode ^
      borderTop.hashCode ^
      borderBottom.hashCode ^
      alignment.hashCode;

  @override
  String toString() =>
      'CellStyle{paddingLeft: $paddingLeft, paddingRight: $paddingRight, paddingTop: $paddingTop, paddingBottom: $paddingBottom, borderLeft: $borderLeft, borderRight: $borderRight, borderTop: $borderTop, borderBottom: $borderBottom, alignment: $alignment}';

  @override
  TextCellStyleImpl overrideTo(
    TextCellStyle? override,
  ) {
    if (override == null) {
      return this;
    } else {
      return TextCellStyleImpl(
        paddingLeft: override.paddingLeft ?? paddingLeft,
        paddingRight: override.paddingRight ?? paddingRight,
        paddingTop: override.paddingTop ?? paddingTop,
        paddingBottom: override.paddingBottom ?? paddingBottom,
        borderLeft: override.borderLeft ?? borderLeft,
        borderRight: override.borderRight ?? borderRight,
        borderTop: override.borderTop ?? borderTop,
        borderBottom: override.borderBottom ?? borderBottom,
        alignment: override.alignment ?? alignment,
      );
    }
  }
}

enum TextCellAlignment {
  TopLeft,
  TopCenter,
  TopRight,
  MiddleLeft,
  MiddleCenter,
  MiddleRight,
  BottomLeft,
  BottomCenter,
  BottomRight,
}
// endregion

// region positioned cell
const PositionedTextCellFactory PositionedTextCells =
    PositionedTextCellFactoryImpl();

abstract class PositionedTextCellFactory {
  PositionedTextCell make({
    required int rowIndex,
    required int columnIndex,
    required TextCell cell,
    required TextCellStyle canonicalStyle,
  });
}

abstract class PositionedTextCell {
  int get rowIndex;

  int get columnIndex;

  TextCell get cell;

  TextCellStyle get canonicalStyle;
}

//
// Private.
//

class PositionedTextCellFactoryImpl implements PositionedTextCellFactory {
  const PositionedTextCellFactoryImpl();

  @override
  PositionedTextCell make({
    required int rowIndex,
    required int columnIndex,
    required TextCell cell,
    required TextCellStyle canonicalStyle,
  }) =>
      PositionedTextCellImpl(
        rowIndex: rowIndex,
        columnIndex: columnIndex,
        cell: cell,
        canonicalStyle: canonicalStyle,
      );
}

class PositionedTextCellImpl implements PositionedTextCell {
  @override
  final int rowIndex;
  @override
  final int columnIndex;
  @override
  final TextCell cell;
  @override
  final TextCellStyle canonicalStyle;

  const PositionedTextCellImpl({
    required this.rowIndex,
    required this.columnIndex,
    required this.cell,
    required this.canonicalStyle,
  });

  @override
  bool operator ==(
    Object other,
  ) =>
      identical(this, other) ||
      other is PositionedTextCell &&
          runtimeType == other.runtimeType &&
          rowIndex == other.rowIndex &&
          columnIndex == other.columnIndex &&
          cell == other.cell &&
          canonicalStyle == other.canonicalStyle;

  @override
  int get hashCode =>
      rowIndex.hashCode ^
      columnIndex.hashCode ^
      cell.hashCode ^
      canonicalStyle.hashCode;

  @override
  String toString() =>
      'PositionedCell{rowIndex: $rowIndex, columnIndex: $columnIndex, cell: $cell, canonicalStyle: $canonicalStyle}';
}
// endregion

// region row
const TextRowFactoryImpl TextRows = TextRowFactoryImpl();

abstract class TextRowFactory {
  TextRow make({
    required Iterable<TextCell> cells,
    required TextCellStyle? cellStyle,
  });
}

abstract class TextRow {
  Iterable<TextCell> get cells;

  TextCellStyle? get cellStyle;
}

//
// Private.
//

class TextRowFactoryImpl implements TextRowFactory {
  const TextRowFactoryImpl();

  @override
  TextRow make({
    required Iterable<TextCell> cells,
    required TextCellStyle? cellStyle,
  }) =>
      TextRowImpl(
        cells: cells,
        cellStyle: cellStyle,
      );
}

class TextRowImpl implements TextRow {
  @override
  final Iterable<TextCell> cells;
  @override
  final TextCellStyle? cellStyle;

  const TextRowImpl({
    required this.cells,
    this.cellStyle,
  });

  @override
  bool operator ==(
    Object other,
  ) =>
      identical(this, other) ||
      other is TextRow &&
          runtimeType == other.runtimeType &&
          const IterableEq<TextCell>(EqHashDeflt.ceq)(cells, other.cells) &&
          cellStyle == other.cellStyle;

  @override
  int get hashCode =>
      const IterableHash<TextCell>(EqHashDeflt.chash)(cells) ^
      cellStyle.hashCode;

  @override
  String toString() => 'Row{cells: $cells, cellStyle: $cellStyle}';
}
// endregion

// region section
const TextTableSectionFactoryImpl TextTableSections =
    TextTableSectionFactoryImpl();

abstract class TextTableSectionFactory {
  TextTableSectionImpl make({
    required TextCellStyle? cellStyle,
    required Iterable<TextRow> rows,
  });
}

abstract class TextTableSection {
  Iterable<TextRow> get rows;

  TextCellStyle? get cellStyle;
}

//
// Private.
//

class TextTableSectionFactoryImpl implements TextTableSectionFactory {
  const TextTableSectionFactoryImpl();

  @override
  TextTableSectionImpl make({
    required TextCellStyle? cellStyle,
    required Iterable<TextRow> rows,
  }) =>
      TextTableSectionImpl(
        rows: rows,
        cellStyle: cellStyle,
      );
}

class TextTableSectionImpl implements TextTableSection {
  @override
  final Iterable<TextRow> rows;
  @override
  final TextCellStyle? cellStyle;

  const TextTableSectionImpl({
    required this.rows,
    this.cellStyle,
  });

  @override
  bool operator ==(
    Object other,
  ) =>
      identical(this, other) ||
      other is TextTableSection &&
          runtimeType == other.runtimeType &&
          const IterableEq<TextRow>(EqHashDeflt.ceq)(rows, other.rows) &&
          cellStyle == other.cellStyle;

  @override
  int get hashCode =>
      const IterableHash<TextRow>(EqHashDeflt.chash)(rows) ^ cellStyle.hashCode;

  @override
  String toString() => 'TableSection{rows: $rows, cellStyle: $cellStyle}';
}
// endregion

// region styles
const TableStyleFactoryImpl TableStyles = TableStyleFactoryImpl();

abstract class TableStyleFactory {
  TextTableStyle none();

  TextTableStyle custom({
    bool? border,
    BorderStyle? borderStyle,
  });
}

abstract class TextTableStyle {
  bool? get border;

  BorderStyle? get borderStyle;
}

//
// Private.
//

class TableStyleFactoryImpl {
  const TableStyleFactoryImpl();

  TextTableStyle none() => const TableStyleImpl();

  TextTableStyle custom({
    bool? border,
    BorderStyle? borderStyle,
  }) =>
      TableStyleImpl(
        border: border,
        borderStyle: borderStyle,
      );
}

class TableStyleImpl implements TextTableStyle {
  @override
  final bool? border;
  @override
  final BorderStyle? borderStyle;

  const TableStyleImpl({
    this.border,
    this.borderStyle,
  });

  @override
  bool operator ==(
    Object other,
  ) =>
      identical(this, other) ||
      other is TextTableStyle &&
          runtimeType == other.runtimeType &&
          border == other.border &&
          borderStyle == other.borderStyle;

  @override
  int get hashCode => border.hashCode ^ borderStyle.hashCode;

  @override
  String toString() => 'TableStyle{border: $border, borderStyle: $borderStyle}';
}

// TODO is this needed if border characters are customizable?
enum BorderStyle {
  Hidden,
  Solid,
}
// endregion

// region layout
const TextTableLayoutFactoryImpl TextTableLayouts =
    TextTableLayoutFactoryImpl();

abstract class TextTableLayoutFactory {
  TextTableLayoutSimpleImpl simple(
    PositionedTextCell cell,
  );

  /// Layout that handles characters that are rendered as 2 glyphs wide in monospace fonts
  /// experimental, does not always behave correctly
  TextTableLayoutEmojiAwareImpl emoji(
    PositionedTextCell cell,
  );
}

abstract class TextTableLayout {
  int measureWidth();

  int measureHeight();

  void draw(
    TextCanvas canvas,
  );
}

//
// Private.
//

class TextTableLayoutFactoryImpl implements TextTableLayoutFactory {
  const TextTableLayoutFactoryImpl();

  @override
  TextTableLayoutSimpleImpl simple(
    PositionedTextCell cell,
  ) =>
      TextTableLayoutSimpleImpl(cell);

  @override
  TextTableLayoutEmojiAwareImpl emoji(
    PositionedTextCell cell,
  ) =>
      TextTableLayoutEmojiAwareImpl(cell);
}

class TextTableLayoutSimpleImpl implements TextTableLayout {
  final PositionedTextCell cell;

  const TextTableLayoutSimpleImpl(
    this.cell,
  );

  int get leftPadding => cell.canonicalStyle.paddingLeft ?? 0;

  int get topPadding => cell.canonicalStyle.paddingTop ?? 0;

  @override
  int measureWidth() =>
      leftPadding +
      (cell.canonicalStyle.paddingRight ?? 0) +
      cell.cell.content.split('\n').fold<int>(
            0,
            (p, e) =>
                max(p, TableStringExtensions.visualCodePointCount(e)),
          );

  @override
  int measureHeight() =>
      1 +
      topPadding +
      (cell.canonicalStyle.paddingBottom ?? 0) +
      '\n'.allMatches(cell.cell.content).length;

  @override
  void draw(
    TextCanvas canvas,
  ) {
    final height = measureHeight();
    final alignment =
        cell.canonicalStyle.alignment ?? TextCellAlignment.TopLeft;
    final top = () {
      switch (alignment) {
        case TextCellAlignment.TopLeft:
        case TextCellAlignment.TopCenter:
        case TextCellAlignment.TopRight:
          return topPadding;
        case TextCellAlignment.MiddleLeft:
        case TextCellAlignment.MiddleCenter:
        case TextCellAlignment.MiddleRight:
          return ((canvas.height - height) ~/ 2) + topPadding;
        case TextCellAlignment.BottomLeft:
        case TextCellAlignment.BottomCenter:
        case TextCellAlignment.BottomRight:
          return canvas.height - height + topPadding;
      }
    }();
    var index = 0;
    for (final line in cell.cell.content.split('\n')) {
      final lineWidth = leftPadding +
          (cell.canonicalStyle.paddingRight ?? 0) +
          TableStringExtensions.visualCodePointCount(line);
      final left = () {
        switch (alignment) {
          case TextCellAlignment.TopLeft:
          case TextCellAlignment.MiddleLeft:
          case TextCellAlignment.BottomLeft:
            return leftPadding;
          case TextCellAlignment.TopCenter:
          case TextCellAlignment.MiddleCenter:
          case TextCellAlignment.BottomCenter:
            return ((canvas.width - lineWidth) ~/ 2) + leftPadding;
          case TextCellAlignment.TopRight:
          case TextCellAlignment.MiddleRight:
          case TextCellAlignment.BottomRight:
            return canvas.width - lineWidth + leftPadding;
        }
      }();
      canvas.write(
        top + index,
        left,
        line,
      );
      index++;
    }
  }
}

class TextTableLayoutEmojiAwareImpl implements TextTableLayout {
  static const String zeroWidthJoiner = '\u200D';

  final PositionedTextCell cell;

  const TextTableLayoutEmojiAwareImpl(
    this.cell,
  );

  int get leftPadding => cell.canonicalStyle.paddingLeft ?? 0;

  int get topPadding => cell.canonicalStyle.paddingTop ?? 0;

  @override
  int measureWidth() =>
      leftPadding +
      (cell.canonicalStyle.paddingRight ?? 0) +
      cell.cell.content.split('\n').fold<int>(
            0,
            (p, e) => max(
                p, CharactersExtensions.visualLength(e, withWideChars: true)),
          );

  @override
  int measureHeight() =>
      1 +
      topPadding +
      (cell.canonicalStyle.paddingBottom ?? 0) +
      '\n'.allMatches(cell.cell.content).length;

  @override
  void draw(
    TextCanvas canvas,
  ) {
    final height = measureHeight();
    final alignment =
        cell.canonicalStyle.alignment ?? TextCellAlignment.TopLeft;
    final top = () {
      switch (alignment) {
        case TextCellAlignment.TopLeft:
        case TextCellAlignment.TopCenter:
        case TextCellAlignment.TopRight:
          return topPadding;
        case TextCellAlignment.MiddleLeft:
        case TextCellAlignment.MiddleCenter:
        case TextCellAlignment.MiddleRight:
          return ((canvas.height - height) ~/ 2) + topPadding;
        case TextCellAlignment.BottomLeft:
        case TextCellAlignment.BottomCenter:
        case TextCellAlignment.BottomRight:
          return canvas.height - height + topPadding;
      }
    }();
    var index = 0;
    for (final line in cell.cell.content.split('\n')) {
      final lineWidth = leftPadding +
          (cell.canonicalStyle.paddingRight ?? 0) +
          CharactersExtensions.visualLength(line, withWideChars: true);
      final left = () {
        switch (alignment) {
          case TextCellAlignment.TopLeft:
          case TextCellAlignment.MiddleLeft:
          case TextCellAlignment.BottomLeft:
            return leftPadding;
          case TextCellAlignment.TopCenter:
          case TextCellAlignment.MiddleCenter:
          case TextCellAlignment.BottomCenter:
            return ((canvas.width - lineWidth) ~/ 2) + leftPadding;
          case TextCellAlignment.TopRight:
          case TextCellAlignment.MiddleRight:
          case TextCellAlignment.BottomRight:
            return canvas.width - lineWidth + leftPadding;
        }
      }();
      final emojiCount = CharactersExtensions.wideCharCount(line);
      final correctedLine =
          line + [for (var i = 0; i < emojiCount; i++) zeroWidthJoiner].join();
      canvas.write(top + index, left, correctedLine);
      index++;
    }
  }
}
// endregion

// region string extensions
abstract class TableStringExtensions {
  static final RegExp ansiColorEscape = RegExp(
    '\u001B' r'\[\d+(;\d+)*m',
  );

  static int visualIndex(
    String self,
    int? index,
  ) {
    int currentIndex = 0;
    int? remaining = index;
    for (;;) {
      final match = ansiColorEscape.firstMatch(
        self.substring(currentIndex),
      );
      if (match == null) {
        break;
      }
      final jump = codePointCount(
        self,
        startIndex: currentIndex,
        endIndex: match.start + currentIndex,
      );
      if (jump > remaining!) {
        break;
      } else {
        remaining -= jump;
        currentIndex = match.end + currentIndex;
      }
    }
    final runes = Runes(self);
    while (remaining! > 0) {
      final codePoint = runes.elementAt(currentIndex);
      currentIndex += () {
        if (codePoint >= 65536) {
          return 2;
        } else {
          return 1;
        }
      }();
      remaining--;
    }
    return currentIndex;
  }

  static int codePointCount(
    String self, {
    int startIndex = 0,
    int? endIndex,
  }) =>
      Runes(
        self.substring(startIndex, endIndex),
      ).length;

  static int visualCodePointCount(
    String self,
  ) {
    // Fast path: no escapes.
    final firstEscape = self.indexOf('\u001B');
    if (firstEscape == -1) {
      return codePointCount(self);
    } else {
      var currentIndex = firstEscape;
      var count = codePointCount(
        self,
        endIndex: firstEscape,
      );
      for (;;) {
        final match = ansiColorEscape.firstMatch(self.substring(currentIndex));
        if (match == null) {
          break;
        } else {
          count += codePointCount(
            self,
            startIndex: currentIndex,
            endIndex: match.start + currentIndex,
          );
          currentIndex = match.end + currentIndex;
        }
      }
      return count += codePointCount(
        self,
        startIndex: currentIndex,
      );
    }
  }
}
// endregion

// region characters extension
abstract class CharactersExtensions {
  static int visualLength(
    String self, {
    bool withWideChars = false,
  }) =>
      Characters(_stripAnsi(self)).length +
      (() {
        if (withWideChars) {
          return wideCharCount(self);
        } else {
          return 0;
        }
      }());

  static int wideCharCount(
    String self,
  ) =>
      Characters(self)
          .where(
            (char) => isFullWidth(char) || isSurrogatePair(char),
          )
          .length;

  /// Check if the string contains any full-width chars.
  static bool isFullWidth(
    String str,
  ) =>
      RegExp(
        r'[^\u0020-\u007E\uFF61-\uFF9F\uFFA0-\uFFDC\uFFE8-\uFFEE0-9a-zA-Z]',
      ).hasMatch(str);

  /// Check if the string contains any surrogate pairs chars.
  static bool isSurrogatePair(
    String str,
  ) =>
      RegExp(r'[\uD800-\uDBFF][\uDC00-\uDFFF]').hasMatch(str);

  static const String _ansiPattern =
      '[\\u001B\\u009B][[\\]()#;?]*(?:(?:(?:[a-zA-Z\\d]*(?:;[-a-zA-Z\\d\\/#&.:=?%@~_]*)*)?\\u0007)|(?:(?:\\d{1,4}(?:;\\d{0,4})*)?[\\dA-PR-TZcf-ntqry=><~]))';

  static final RegExp _ansiRegex = RegExp(
    _ansiPattern,
    multiLine: true,
    unicode: true,
  );

  static String _stripAnsi(
    String self,
  ) =>
      self.replaceAll(_ansiRegex, '');
}
// endregion
