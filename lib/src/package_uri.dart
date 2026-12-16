import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

// Paths into the packages of a program, resolved with the package config of
// the running program. They work under dart run, dart test and flutter
// test, from any working directory, and need no dart:mirrors. The path of a
// Directory they return ends in `/`.

/// The directory a `package:` URI ending in `/` names, for example
/// `package:json_syntax/` for the `lib/` directory of json_syntax.
Directory package_dir(
  String uri,
) {
  if (!uri.endsWith('/')) {
    throw ArgumentError.value(uri, 'uri', 'A directory URI ends in /');
  }
  return Directory.fromUri(_resolve(uri));
}

/// The file a `package:` URI names, for example
/// `package:gra_compiler_frontend/syntax/gra.gra` for `lib/syntax/gra.gra` of gra_compiler_frontend.
File package_file(
  String uri,
) {
  if (uri.endsWith('/')) {
    throw ArgumentError.value(uri, 'uri', 'A file URI does not end in /');
  }
  return File.fromUri(_resolve(uri));
}

/// The directory of the package [name], the one with its pubspec.yaml, for
/// the files outside its lib/ such as test/ and tool/.
Directory package_root(
  String name,
) {
  final package = _packages()?[name];
  if (package == null) {
    throw StateError('The package config of this program has no package $name.');
  }
  return Directory.fromUri(package.root);
}

/// The closest directory above the package config of this program that holds
/// a file or directory named [child], for example `enclosing_dir_with('.git')`
/// for the root of a repository. Its path ends in `/`.
Directory enclosing_dir_with(
  String child,
) {
  final config = package_config_file();
  if (config == null) {
    throw StateError('The program has no package config. Run it with dart run, dart test or flutter test.');
  }
  for (Directory dir = config.absolute.parent;; dir = dir.parent) {
    if (FileSystemEntity.typeSync('${dir.path}/$child') != FileSystemEntityType.notFound) {
      return Directory.fromUri(Uri.directory(dir.path));
    }
    if (dir.parent.path == dir.path) {
      throw StateError('No directory above ${config.path} holds $child.');
    }
  }
}

Uri _resolve(
  String uri,
) {
  final resolved = resolvePackageUriSync(Uri.parse(uri));
  if (resolved == null) {
    throw StateError('Could not resolve $uri with the package config of this program.');
  }
  return resolved;
}

/// Resolves a `package:` URI to a `file:` URI by finding and parsing
/// the nearest `.dart_tool/package_config.json`.
///
/// This replaces [Isolate.resolvePackageUriSync] which fails to locate
/// the package config in Dart pub workspaces (Dart 3.6+) where the
/// config lives at the workspace root rather than in each sub-package.
Uri? resolvePackageUriSync(Uri uri) {
  if (uri.scheme != 'package') return uri;
  final package = _packages()?[uri.pathSegments.first];
  if (package == null) return null;
  return package.root.resolve(package.lib).resolve(uri.pathSegments.skip(1).join('/'));
}

/// The packages of the package config by name, each with its root URI, which
/// ends in `/`, and its package URI, usually `lib/`. Read once.
Map<String, ({Uri root, String lib})>? _packages() {
  if (_packageCache case final cached?) return cached;
  final configFile = package_config_file();
  if (configFile == null) return null;
  final config = jsonDecode(configFile.readAsStringSync()) as Map<String, Object?>;
  final configDirUri = Uri.directory(configFile.parent.path);
  return _packageCache = {
    for (final package in config['packages']! as List<Object?>)
      if (package case final Map<String, Object?> entry)
        if (entry case {'name': final String name, 'rootUri': final String rootUri})
        name: (
          root: configDirUri.resolve(rootUri.endsWith('/') ? rootUri : '$rootUri/'),
          lib: switch (entry['packageUri']) {
            final String lib => lib,
            _ => 'lib/',
          },
        ),
  };
}

Map<String, ({Uri root, String lib})>? _packageCache;

/// The package config file of the running program, or null when it has none.
File? package_config_file() {
  // Strategy 1: Ask the VM directly where the package config is.
  // This works even when resolvePackageUriSync is broken.
  final vmConfig = _vmPackageConfig();
  if (vmConfig != null && vmConfig.scheme == 'file') {
    final f = File.fromUri(vmConfig);
    if (f.existsSync()) {
      // Ignore deprecated .packages files and fall back to package_config.json.
      if (f.path.endsWith('package_config.json')) return f;
    }
  }
  // Strategy 2: Walk up from the script file location.
  final scriptUri = Platform.script;
  if (scriptUri.scheme == 'file') {
    final scriptFile = File.fromUri(scriptUri);
    // Strategy 2a: When running with `dart run -r` (resident compiler),
    // Platform.script points to a .dill in a temp cache dir. The sibling
    // _options.json contains the --packages= path to the real config.
    if (scriptFile.path.endsWith('.dill')) {
      final optionsFile = File(
        scriptFile.path.substring(0, scriptFile.path.length - '.dill'.length) +
            '_options.json',
      );
      if (optionsFile.existsSync()) {
        final options =
            jsonDecode(optionsFile.readAsStringSync()) as List<dynamic>;
        for (final opt in options) {
          final s = opt as String;
          if (s.startsWith('--packages=')) {
            final f = File(s.substring('--packages='.length));
            if (f.existsSync()) return f;
          }
        }
      }
    }
    final found = _walkUpForConfig(scriptFile.parent);
    if (found != null) return found;
  }
  // Strategy 3: Walk up from the running executable. A Flutter app has no
  // package config of its own, but a debug build lives inside the workspace.
  final fromExecutable = _walkUpForConfig(
    File(Platform.resolvedExecutable).parent,
  );
  if (fromExecutable != null) return fromExecutable;
  // Strategy 4: Walk up from the current working directory.
  return _walkUpForConfig(Directory.current);
}

Uri? _vmPackageConfig() {
  try {
    return Isolate.packageConfigSync;
    // Flutter apps do not support Isolate.packageConfig, and signal that
    // with an Error, so there is no Exception to catch instead.
    // ignore: avoid_catching_errors
  } on UnsupportedError {
    return null;
  }
}

File? _walkUpForConfig(Directory _dir) {
  Directory dir = _dir;
  for (;;) {
    final config = File('${dir.path}/.dart_tool/package_config.json');
    if (config.existsSync()) return config;
    final parent = dir.parent;
    if (parent.path == dir.path) return null;
    dir = parent;
  }
}
