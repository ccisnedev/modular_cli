/// The example runs, and says what the README says it says.
///
/// An example nobody executes is documentation that rots quietly. This one is
/// executed by the suite on both systems CI covers.
library;

import 'dart:io';

import 'package:test/test.dart';

void main() {
  group('example/example.dart', () {
    late String output;

    setUpAll(() {
      final result = Process.runSync(
        Platform.resolvedExecutable,
        ['run', 'example/example.dart'],
      );
      expect(result.exitCode, 0, reason: result.stderr.toString());
      output = result.stdout.toString();
    });

    test('previews before it performs', () {
      expect(output.indexOf('Plan'), lessThan(output.indexOf('Applied')));
    });

    test('spells out the value it cannot know yet', () {
      expect(output, contains('number: known once this runs'));
    });

    test('reports the run as complete and faithful', () {
      expect(output, contains('complete: true'));
      expect(output, contains('faithful: true'));
    });

    test('cleans up the workspace it created', () {
      // The capture ends at the temp directory itself: `\w+` stops at the
      // separator before `requisition.md`.
      final match = RegExp(r'(\S*preview_executor_\w+)').firstMatch(output);
      expect(match, isNotNull, reason: 'the example prints its workspace path');

      expect(Directory(match!.group(1)!).existsSync(), isFalse);
    });
  }, timeout: const Timeout(Duration(minutes: 2)));
}
