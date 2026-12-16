// TODO material colors.
// region tc
const tc = TC();

const tcfg = TCFG();

const tcbg = TCBG();

class TC {
  const TC();

  final TCFG fg = tcfg;

  final TCBG bg = tcbg;

  String bold(String text) => TerminalColors.bold(text);

  String rgb(String text, int r, int g, int b) => TerminalColors.rgb(text, r, g, b);
}

class TCFG {
  const TCFG();

  String red(String text) => TerminalColors.red(text);
  String green(String text) => TerminalColors.green(text);
  String yellow(String text) => TerminalColors.yellow(text);
  String black(String text) => TerminalColors.black(text);
  String blue(String text) => TerminalColors.blue(text);
  String magenta(String text) => TerminalColors.magenta(text);
  String cyan(String text) => TerminalColors.cyan(text);
  String white(String text) => TerminalColors.white(text);
  String bblack(String text) => TerminalColors.brightBlack(text);
  String bred(String text) => TerminalColors.brightRed(text);
  String bgreen(String text) => TerminalColors.brightGreen(text);
  String byellow(String text) => TerminalColors.brightYellow(text);
  String bblue(String text) => TerminalColors.brightBlue(text);
  String bmagenta(String text) => TerminalColors.brightMagenta(text);
  String bcyan(String text) => TerminalColors.brightCyan(text);
  String bwhite(String text) => TerminalColors.brightWhite(text);
}

class TCBG {
  const TCBG();

  String black(String text) => TerminalColors.backgroundBlack(text);
  String red(String text) => TerminalColors.backgroundRed(text);
  String green(String text) => TerminalColors.backgroundGreen(text);
  String blue(String text) => TerminalColors.backgroundBlue(text);
  String cyan(String text) => TerminalColors.backgroundCyan(text);
  String yellow(String text) => TerminalColors.backgroundYellow(text);
  String magenta(String text) => TerminalColors.backgroundMagenta(text);
  String white(String text) => TerminalColors.backgroundWhite(text);
  String bblack(String text) => TerminalColors.backgroundBrightBlack(text);
  String bred(String text) => TerminalColors.backgroundBrightRed(text);
  String bgreen(String text) => TerminalColors.backgroundBrightGreen(text);
  String byellow(String text) => TerminalColors.backgroundBrightYellow(text);
  String bblue(String text) => TerminalColors.backgroundBrightBlue(text);
  String bmagenta(String text) => TerminalColors.backgroundBrightMagenta(text);
  String bcyan(String text) => TerminalColors.backgroundBrightCyan(text);
  String bwhite(String text) => TerminalColors.backgroundBrightWhite(text);
}
// endregion

// region static
abstract class TerminalColors {
  static String red(
    String text,
  ) =>
      '\x1b[31m' + text + '\x1b[0m';

  static String green(
    String text,
  ) =>
      '\x1b[32m' + text + '\x1b[0m';

  static String yellow(
    String text,
  ) =>
      '\x1b[33m' + text + '\x1b[0m';

  static String black(
    String text,
  ) =>
      '\x1b[30m' + text + '\x1b[0m';

  static String blue(
    String text,
  ) =>
      '\x1b[34m' + text + '\x1b[0m';

  static String magenta(
    String text,
  ) =>
      '\x1b[35m' + text + '\x1b[0m';

  static String cyan(
    String text,
  ) =>
      '\x1b[36m' + text + '\x1b[0m';

  static String white(
    String text,
  ) =>
      '\x1b[37m' + text + '\x1b[0m';

  static String brightBlack(
    String text,
  ) =>
      '\x1b[30;1m' + text + '\x1b[0m';

  static String brightRed(
    String text,
  ) =>
      '\x1b[31;1m' + text + '\x1b[0m';

  static String brightGreen(
    String text,
  ) =>
      '\x1b[32;1m' + text + '\x1b[0m';

  static String brightYellow(
    String text,
  ) =>
      '\x1b[33;1m' + text + '\x1b[0m';

  static String brightBlue(
    String text,
  ) =>
      '\x1b[34;1m' + text + '\x1b[0m';

  static String brightMagenta(
    String text,
  ) =>
      '\x1b[35;1m' + text + '\x1b[0m';

  static String rgb(
    String text,
    int r,
    int g,
    int b,
  ) =>
      '\x1b[38;2;$r;$g;${b}m' + text + '\x1b[0m';

  static String brightCyan(
    String text,
  ) =>
      '\x1b[36;1m' + text + '\x1b[0m';

  static String brightWhite(
    String text,
  ) =>
      '\x1b[37;1m' + text + '\x1b[0m';

  static String backgroundBlack(
    String text,
  ) =>
      '\x1b[40m' + text + '\x1b[0m';

  static String backgroundRed(
    String text,
  ) =>
      '\x1b[41m' + text + '\x1b[0m';

  static String backgroundGreen(
    String text,
  ) =>
      '\x1b[42m' + text + '\x1b[0m';

  static String backgroundYellow(
    String text,
  ) =>
      '\x1b[43m' + text + '\x1b[0m';

  static String backgroundBlue(
    String text,
  ) =>
      '\x1b[44m' + text + '\x1b[0m';

  static String backgroundMagenta(
    String text,
  ) =>
      '\x1b[45m' + text + '\x1b[0m';

  static String backgroundCyan(
    String text,
  ) =>
      '\x1b[46m' + text + '\x1b[0m';

  static String backgroundWhite(
    String text,
  ) =>
      '\x1b[47m' + text + '\x1b[0m';

  static String backgroundBrightBlack(
    String text,
  ) =>
      '\x1b[100m' + text + '\x1b[0m';

  static String backgroundBrightRed(
    String text,
  ) =>
      '\x1b[101m' + text + '\x1b[0m';

  static String backgroundBrightGreen(
    String text,
  ) =>
      '\x1b[102m' + text + '\x1b[0m';

  static String backgroundBrightYellow(
    String text,
  ) =>
      '\x1b[103m' + text + '\x1b[0m';

  static String backgroundBrightBlue(
    String text,
  ) =>
      '\x1b[104m' + text + '\x1b[0m';

  static String backgroundBrightMagenta(
    String text,
  ) =>
      '\x1b[105m' + text + '\x1b[0m';

  static String backgroundBrightCyan(
    String text,
  ) =>
      '\x1b[106m' + text + '\x1b[0m';

  static String backgroundBrightWhite(
    String text,
  ) =>
      '\x1b[107m' + text + '\x1b[0m';

  static String bold(
    String text,
  ) =>
      '\x1b[1m' + text + '\x1b[0m';
}
// endregion
