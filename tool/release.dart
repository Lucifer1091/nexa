// Prepares a release of one package:
//
//   dart run tool/release.dart nexa_ui 0.2.0
//
// 1. Sets `version:` in packages/<package>/pubspec.yaml.
// 2. Renames the `## Unreleased` heading of its CHANGELOG.md to
//    `## <version>` (the section must exist and list the changes).
// 3. If the new version is outside the caret range other packages use
//    (for example 0.1.x -> 0.2.0), raises their constraint to ^<version>.
//    Those packages need a release too; the script lists them.
//
// It changes files only. It prints the commit and tag commands; pushing the
// tag starts .github/workflows/publish.yml.
import 'dart:io';

void main(List<String> arguments) {
  if (arguments.length != 2) {
    stderr.writeln('Usage: dart run tool/release.dart <package> <version>');
    exitCode = 64;
    return;
  }
  final [name, version] = arguments;
  final semver = RegExp(r'^(\d+)\.(\d+)\.(\d+)(?:[-+][\w.+-]*)?$');
  if (!semver.hasMatch(version)) {
    _fail('"$version" is not a semantic version.');
    return;
  }

  final pubspec = File('packages/$name/pubspec.yaml');
  if (!pubspec.existsSync()) {
    _fail('No package at packages/$name.');
    return;
  }
  final versionLine = RegExp(r'^version: *(\S+)$', multiLine: true);
  final pubspecText = pubspec.readAsStringSync();
  final current = versionLine.firstMatch(pubspecText)?.group(1);
  if (current == null) {
    _fail('${pubspec.path} has no version.');
    return;
  }
  if (_compare(version, current) <= 0) {
    _fail('$version is not newer than the current $current.');
    return;
  }

  final changelog = File('packages/$name/CHANGELOG.md');
  final changelogText = changelog.readAsStringSync();
  final unreleased = RegExp(r'^## Unreleased[ \t]*$', multiLine: true);
  if (!unreleased.hasMatch(changelogText)) {
    _fail(
      '${changelog.path} has no "## Unreleased" section. Add one that lists '
      'the changes in this release.',
    );
    return;
  }

  pubspec.writeAsStringSync(
    pubspecText.replaceFirst(versionLine, 'version: $version'),
  );
  changelog.writeAsStringSync(
    changelogText.replaceFirst(unreleased, '## $version'),
  );

  final dependents = <String>[];
  final constraint = RegExp('^(  $name: *)\\^(\\S+)\$', multiLine: true);
  for (final dir in Directory('packages').listSync().whereType<Directory>()) {
    final file = File('${dir.path}/pubspec.yaml');
    if (!file.existsSync() || dir.path.endsWith('/$name')) continue;
    final text = file.readAsStringSync();
    final match = constraint.firstMatch(text);
    if (match == null || _allows(match.group(2)!, version)) continue;
    file.writeAsStringSync(
      text.replaceFirst(constraint, '${match.group(1)}^$version'),
    );
    dependents.add(dir.uri.pathSegments.lastWhere((s) => s.isNotEmpty));
  }

  stdout
    ..writeln('$name: $current -> $version')
    ..writeln();
  if (dependents.isNotEmpty) {
    stdout
      ..writeln(
        'Raised the $name constraint to ^$version in: '
        '${dependents.join(', ')}.',
      )
      ..writeln('Release those packages after this one.')
      ..writeln();
  }
  stdout
    ..writeln('Next, after reviewing the changes:')
    ..writeln('  flutter pub get')
    ..writeln('  git commit -am "Release $name $version"')
    ..writeln('  git tag $name-v$version')
    ..writeln('  git push origin HEAD $name-v$version');
}

/// Whether `^lower` allows [version], following pub's caret rules.
bool _allows(String lower, String version) {
  final low = _parts(lower);
  final v = _parts(version);
  if (_compare(version, lower) < 0) return false;
  if (low[0] > 0) return v[0] == low[0];
  if (low[1] > 0) return v[0] == 0 && v[1] == low[1];
  return v[0] == 0 && v[1] == 0 && v[2] == low[2];
}

int _compare(String a, String b) {
  final x = _parts(a);
  final y = _parts(b);
  for (var i = 0; i < 3; i++) {
    if (x[i] != y[i]) return x[i].compareTo(y[i]);
  }
  // A pre-release sorts before its release.
  final aPre = a.contains('-');
  final bPre = b.contains('-');
  if (aPre != bPre) return aPre ? -1 : 1;
  return a.compareTo(b);
}

List<int> _parts(String version) =>
    version.split(RegExp('[-+]')).first.split('.').map(int.parse).toList();

void _fail(String message) {
  stderr.writeln(message);
  exitCode = 1;
}
