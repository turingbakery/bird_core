import 'dart:io';

({bool use_color, String reason}) ansi_color_decision() {
  final env = Platform.environment;
  if (env.containsKey('NO_COLOR')) {
    return (use_color: false, reason: 'NO_COLOR is set');
  }
  final force = env['CLICOLOR_FORCE'];
  if (force != null && force != '0') {
    return (use_color: true, reason: 'CLICOLOR_FORCE=$force');
  }
  final clicolor = env['CLICOLOR'];
  if (clicolor == '0') {
    return (use_color: false, reason: 'CLICOLOR=0');
  }
  bool _isLikelyJetBrainsRunConsole({
    required Map<String, String> env,
  }) {
    final xpcServiceName = env['XPC_SERVICE_NAME']?.toLowerCase() ?? '';
    if (xpcServiceName.contains('jetbrains')) return true;
    final cfBundleIdentifier = env['__CFBundleIdentifier']?.toLowerCase() ?? '';
    if (cfBundleIdentifier.contains('jetbrains')) return true;
    final ideaInitialDirectory = env['IDEA_INITIAL_DIRECTORY'];
    if (ideaInitialDirectory != null && ideaInitialDirectory.trim().isNotEmpty) {
      return true;
    }
    return false;
  }
  if (_isLikelyJetBrainsRunConsole(env: env)) {
    return (
      use_color: true,
      reason: 'JetBrains run console detected; enabling ANSI colors by default',
    );
  }
  final term = env['TERM'];
  if (term == 'dumb') {
    return (use_color: false, reason: 'TERM=dumb');
  }
  if (stdout.supportsAnsiEscapes) {
    if (term == null) {
      return (
        use_color: true,
        reason: 'stdout supports ANSI escapes (TERM not set)',
      );
    }
    return (
      use_color: true,
      reason: 'stdout supports ANSI escapes (TERM=$term)',
    );
  }
  if (term == null) {
    return (
      use_color: false,
      reason: 'TERM is not set and stdout does not support ANSI escapes',
    );
  }
  return (
    use_color: false,
    reason: 'stdout does not support ANSI escapes (TERM=$term)',
  );
}

