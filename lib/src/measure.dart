import 'dart:math';

import 'print.dart';
import 'terminal_colors.dart';

//
// A ┏ start marker is only worth showing if the node actually has nested timing
// lines beneath it. So each start line is DEFERRED: remembered, not printed,
// until a deeper line proves the node has content. If a node's ┗ end arrives
// with its start still pending (nothing deeper printed), it is a leaf and we
// collapse it to a single `╺` line instead of a redundant ┏/┗ pair.
class _PendingStart {
  final int level;
  final String text;
  const _PendingStart(this.level, this.text);
}

final List<_PendingStart> _pending_starts = [];

/// Prints and clears every pending start strictly shallower than [level] (the
/// ancestors of an about-to-print deeper line): they now have proven content.
void _flush_starts_below(int level) {
  var i = 0;
  while (i < _pending_starts.length && _pending_starts[i].level < level) {
    print_string(_pending_starts[i].text);
    i++;
  }
  _pending_starts.removeRange(0, i);
}

/// Defers a ┏ start line at [level]; any shallower ancestors are revealed first.
void _emit_start(int level, String text) {
  _flush_starts_below(level);
  _pending_starts.add(_PendingStart(level, text));
}

/// At a ┗ end: reveals ancestors, then reports whether this node's own start is
/// still pending (true = leaf -> collapse to one line; the start is consumed).
bool _take_collapsible_start(int level) {
  _flush_starts_below(level);
  if (_pending_starts.isNotEmpty && _pending_starts.last.level == level) {
    _pending_starts.removeLast();
    return true;
  }
  return false;
}

T measurePrint<T>(
  String name,
  T Function() action, {
  void Function(Duration)? time,
  bool output = true,
}) {
  return _measure(
    action,
    print: print_string,
    name: name,
    time: time,
    output: output,
    end_marker: "╺",
  );
}

T measurePrintWithStart<T>(
  String name,
  T Function() action, {
  bool verbose = true,
}) {
  final level = _cur_nesting_level;
  if (verbose) {
    // Deferred: revealed only if a nested line prints beneath this node.
    _emit_start(level, _measure_prefix + "┏=== " + _wrap_title(name));
  }
  _cur_nesting_level++;
  return _measure(
    () {
      try {
        return action();
      } finally {
        _cur_nesting_level--;
      }
    },
    print: verbose ? print_string : null,
    name: name,
    end_marker: "┗",
    with_start_level: verbose ? level : null,
  );
}

String get _measure_prefix => "🕑 " + "┃ " * _cur_nesting_level;

T _measure<T>(
  T Function() action, {
  required String end_marker,
  void Function(Duration)? time,
  void Function(String)? print,
  String? name,
  bool output = true,
  int? with_start_level,
}) {
  final parentChildCount = _measure_child_count;
  _measure_child_count = 0;
  final Stopwatch s = Stopwatch();
  s.start();
  final value = action();
  s.stop();
  final isLeaf = _measure_child_count == 0;
  _measure_child_count = parentChildCount + 1;
  final thin_dash = TerminalColors.white("─");
  if (print != null) {
    if (output) {
      final v = s.elapsedMicroseconds / 1000;
      final name_str = name ?? "";
      // Leaf with a still-pending start -> collapse to a single `╺` line.
      final collapsed = with_start_level != null && _take_collapsible_start(with_start_level);
      final head = _measure_prefix + (collapsed ? "╺" : end_marker) + "=== ";
      final head_plain = head + name_str + " ";
      final suffix = _cur_nesting_level == 0 ? " 🌳" : isLeaf ? " 🫧" : "";
      print(
        head + _timing_name(v, name_str) + " " + _timing_pad(head_plain, thin_dash) +
            _duration_color(v, " " + v.toStringAsFixed(5) + " ms" + suffix),
      );
    }
  }
  if (time != null) {
    time(s.elapsed);
  }
  return value;
}

int _cur_nesting_level = 0;

int _measure_child_count = 0;

/// Colors a timing string by duration on a LOGARITHMIC scale, green (fast) →
/// yellow → red (slow), using 24-bit color. Absolute fixed cutoffs made an
/// 800 ms step and a 33 ms step look the same once both cleared the old 200 ms
/// "red" threshold; log scaling keeps relative differences visible across the
/// whole range of a multi-second run.
/// (r, g, b) for a duration in milliseconds on a LOGARITHMIC scale, green
/// (fast) → yellow → red (slow). Shared by the terminal timing color and the
/// timing-graph node fill so both use the exact same transition.
(int, int, int) durationRgb(double ms) {
  const lo = 1.0; // ms and faster -> full green
  const hi = 1000.0; // ms and slower -> full red
  final clamped = ms < lo
      ? lo
      : ms > hi
          ? hi
          : ms;
  final t = (log(clamped) - log(lo)) / (log(hi) - log(lo));
  int channel(double x) => (255 * (x < 0 ? 0 : (x > 1 ? 1 : x))).round();
  // green(0,255,0) at t=0 -> yellow(255,255,0) at t=0.5 -> red(255,0,0) at t=1.
  return (channel(2 * t), channel(2 * (1 - t)), 0);
}

String _duration_color(double ms, String text) {
  final (r, g, b) = durationRgb(ms);
  return TerminalColors.rgb(text, r, g, b);
}

/// Fades a node name to dim grey when its timing is fast (< 5ms, i.e. "didn't
/// take long"), so that the names of nodes that actually took time stand out.
/// Otherwise returns the name in the default color.
String _timing_name(double ms, String name) =>
    ms < 5.0 ? TerminalColors.rgb(name, 90, 90, 90) : name;

/// A ┏ wrap-title line carries no timing (just a group header), so its title is
/// rendered near-black to recede behind the actual timed lines beneath it.
String _wrap_title(String name) => TerminalColors.rgb(name, 70, 70, 70);

/// The dash padding [padRight] would append to fill [head] to 95 cols, computed
/// on the PLAIN (uncolored) head so that coloring the name (zero-width ANSI)
/// does not shift the alignment.
String _timing_pad(String head, String dash) => head.padRight(95, dash).substring(head.length);

/// Prints a single measurement line for an ALREADY-measured [duration]
/// (post-hoc), matching [measurePrintWithStart]'s prefix, padding and
/// (logarithmic) color. Used to render fold / worklist sub-step timings in the
/// same visual system as regular nodes. A post-hoc box is atomic (nothing prints
/// between its own start and end), so it always renders as one collapsed `╺`
/// line -- but it is still content beneath any enclosing deferred build node,
/// whose ┏ we reveal first. [extra_nesting] adds depth below the current live
/// nesting level.
void printMeasuredBox(
  String name,
  Duration duration, {
  int extra_nesting = 0,
}) {
  final level = _cur_nesting_level + extra_nesting;
  final prefix = "🕑 " + "┃ " * level;
  final v = duration.inMicroseconds / 1000;
  _flush_starts_below(level);
  final thin_dash = TerminalColors.white("─");
  final head = prefix + "╺=== ";
  final head_plain = head + name + " ";
  print_string(
    head + _timing_name(v, name) + " " + _timing_pad(head_plain, thin_dash) +
        _duration_color(v, " " + v.toStringAsFixed(5) + " ms 🫧"),
  );
}

/// Post-hoc GROUP wrapper for a run of [printMeasuredBox] children (e.g. one
/// fold-element's sub-node timings). [printMeasuredWrapperStart] defers a ┏
/// header for [name] at `_cur_nesting_level + extra_nesting`; it is revealed by
/// the shared deferred-start machinery only once a deeper child line prints
/// beneath it. Children are then printed one level deeper (extra_nesting + 1).
void printMeasuredWrapperStart(String name, {int extra_nesting = 0}) {
  final level = _cur_nesting_level + extra_nesting;
  _emit_start(level, "🕑 " + "┃ " * level + "┏=== " + _wrap_title(name));
}

/// Closes the group opened by [printMeasuredWrapperStart] at the same
/// [extra_nesting], printing a ┗ line carrying the element's [total]. If no
/// child printed beneath it (start still pending), it collapses to one `╺` line.
void printMeasuredWrapperEnd(String name, Duration total, {int extra_nesting = 0}) {
  final level = _cur_nesting_level + extra_nesting;
  final v = total.inMicroseconds / 1000;
  final collapsed = _take_collapsible_start(level);
  final prefix = "🕑 " + "┃ " * level;
  final thin_dash = TerminalColors.white("─");
  final head = prefix + (collapsed ? "╺" : "┗") + "=== ";
  final head_plain = head + name + " ";
  print_string(
    head + _timing_name(v, name) + " " + _timing_pad(head_plain, thin_dash) +
        _duration_color(v, " " + v.toStringAsFixed(5) + " ms 🫧"),
  );
}
