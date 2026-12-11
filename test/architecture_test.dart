import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// "Screens never import the data layer", checked on every test run.
void main() {
  test('presentation and domain never import the data layer', () {
    final offenders = <String>[];
    for (final layer in ['presentation', 'domain']) {
      final files = Directory('lib/features')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) => f.path.contains('/$layer/') && f.path.endsWith('.dart'),
          );
      for (final file in files) {
        for (final line in file.readAsLinesSync()) {
          if (line.startsWith('import') && line.contains('/data/')) {
            offenders.add('${file.path}: $line');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
