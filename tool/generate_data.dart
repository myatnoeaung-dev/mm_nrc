// Generates the const Dart datasets in lib/src/core/data/ from the JSON
// files in assets/jsons/.
//
// Run from the package root after editing any JSON dataset:
//
//   dart run tool/generate_data.dart
//
// test/core/data_test.dart fails if the generated files drift from the JSON.

import 'dart:convert';
import 'dart:io';

const _header = '''
// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: assets/jsons/%s.json
// Regenerate with: dart run tool/generate_data.dart
''';

void main() {
  _generate(
    source: 'state',
    output: 'mm_nrc_states.g.dart',
    variable: 'kMmNrcStates',
    type: 'StateDivision',
    import: 'state.dart',
    entry: (m) =>
        'StateDivision('
        'id: ${_s(m['id'])}, '
        'code: ${_s(m['code'])}, '
        'number: Number(en: ${_s(m['number']['en'])}, mm: ${_s(m['number']['mm'])}), '
        'name: Name(en: ${_s(m['name']['en'])}, mm: ${_s(m['name']['mm'])}))',
    extraImports: ['name.dart'],
  );
  _generate(
    source: 'township',
    output: 'mm_nrc_townships.g.dart',
    variable: 'kMmNrcTownships',
    type: 'Township',
    import: 'township.dart',
    entry: (m) =>
        'Township('
        'id: ${_s(m['id'])}, '
        'code: ${_s(m['code'])}, '
        'short: Short(en: ${_s(m['short']['en'])}, mm: ${_s(m['short']['mm'])}), '
        'name: Name(en: ${_s(m['name']['en'])}, mm: ${_s(m['name']['mm'])}), '
        'stateId: ${_s(m['stateId'])}, '
        'stateCode: ${_s(m['stateCode'])})',
    extraImports: ['name.dart'],
  );
  _generate(
    source: 'type',
    output: 'mm_nrc_types.g.dart',
    variable: 'kMmNrcTypes',
    type: 'Types',
    import: 'type.dart',
    entry: (m) =>
        'Types('
        'id: ${_s(m['id'])}, '
        'name: Name(en: ${_s(m['name']['en'])}, mm: ${_s(m['name']['mm'])}))',
    extraImports: ['name.dart'],
  );
}

void _generate({
  required String source,
  required String output,
  required String variable,
  required String type,
  required String import,
  required String Function(dynamic map) entry,
  List<String> extraImports = const [],
}) {
  final data =
      jsonDecode(File('assets/jsons/$source.json').readAsStringSync())
          as List<dynamic>;
  final imports = [...extraImports, import]
    ..sort()
    ..removeWhere((e) => e.isEmpty);
  final buffer = StringBuffer()
    ..write(_header.replaceFirst('%s', source))
    ..writeln()
    ..writeAll(imports.map((i) => "import '../../model/$i';\n"))
    ..writeln()
    ..writeln(
      '/// All [$type] entries from `assets/jsons/$source.json`, '
      'in file order.',
    )
    ..writeln('const List<$type> $variable = [');
  for (final item in data) {
    buffer.writeln('  ${entry(item)},');
  }
  buffer.writeln('];');
  final file = File('lib/src/core/data/$output')
    ..createSync(recursive: true)
    ..writeAsStringSync(buffer.toString());
  stdout.writeln('Wrote ${file.path} (${data.length} entries)');
}

/// Encodes [value] as a single-quoted Dart string literal. Invisible
/// characters (zero-width spaces and joiners, BOM) are written as escapes so
/// they stay visible in review.
String _s(Object? value) {
  final out = StringBuffer("'");
  for (final rune in (value as String).runes) {
    switch (rune) {
      case 0x5C: // backslash
        out.write(r'\\');
      case 0x27: // '
        out.write(r"\'");
      case 0x24: // $
        out.write(r'\$');
      case 0x200B || 0x200C || 0x200D || 0xFEFF:
        out.write('\\u{${rune.toRadixString(16).toUpperCase()}}');
      default:
        out.writeCharCode(rune);
    }
  }
  out.write("'");
  return out.toString();
}
