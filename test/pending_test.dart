/// Some of what a step produces cannot be known before it runs — an issue
/// number, a generated id, a path chosen at download time.
///
/// A preview that stayed silent about those would read as complete when it was
/// not. Naming them is what keeps it honest, and it is what lets the step after
/// read the value instead of guessing it.
library;

import 'package:preview_executor/preview_executor.dart';
import 'package:test/test.dart';

void main() {
  group('a preview', () {
    test('names the values it cannot know until the step has run', () {
      const preview = Preview(
        verb: 'create',
        target: 'issue in ccisnedev/macss',
        pending: ['number', 'url'],
      );

      expect(preview.pending, ['number', 'url']);
    });

    test('carries them into its JSON', () {
      const preview = Preview(
        verb: 'create',
        target: 'issue in ccisnedev/macss',
        pending: ['number'],
      );

      expect(preview.toJson(), {
        'verb': 'create',
        'target': 'issue in ccisnedev/macss',
        'pending': ['number'],
      });
    });

    test('omits the key entirely when it knows everything up front', () {
      const preview = Preview(verb: 'create', target: 'a.txt');

      expect(preview.toJson().containsKey('pending'), isFalse);
    });
  });

  group('performing a step that named pending values', () {
    test('is faithful when it produced every one of them', () async {
      final execution = await const PreviewExecutor().perform([
        _PublishStep(produces: const {'number': 41, 'url': 'https://…/41'}),
      ]);

      expect(execution.isFaithful, isTrue);
      expect(execution.outcomes.single.values['number'], 41);
    });

    test('reports a discrepancy when one never materialised', () async {
      // The step promised a number and came back without one. Nothing else
      // would notice: the verb and the target match, the run "succeeded", and
      // the step after it is about to read a value that is not there.
      final execution = await const PreviewExecutor().perform([
        _PublishStep(produces: const {'url': 'https://…/41'}),
      ]);

      expect(execution.isFaithful, isFalse);
      expect(execution.discrepancies.single.message, contains('number'));
    });

    test('names every value it failed to produce, not just the first',
        () async {
      final execution = await const PreviewExecutor().perform([
        _PublishStep(produces: const {}),
      ]);

      expect(execution.discrepancies.single.message, contains('number'));
      expect(execution.discrepancies.single.message, contains('url'));
    });

    test('accepts a pending value that came back null, because null is an '
        'answer', () async {
      // "There is no url" is a result. Absence of the key is not — it means
      // the step never got round to producing it.
      final execution = await const PreviewExecutor().perform([
        _PublishStep(produces: const {'number': 41, 'url': null}),
      ]);

      expect(execution.isFaithful, isTrue);
    });
  });
}

/// A step whose result is not knowable until it has run: it creates an issue
/// and only then learns its number.
class _PublishStep implements Step {
  const _PublishStep({required this.produces});

  final Map<String, Object?> produces;

  @override
  Preview preview() => const Preview(
        verb: 'create',
        target: 'issue in ccisnedev/macss',
        pending: ['number', 'url'],
      );

  @override
  Future<Outcome> perform(StepContext context) async => Outcome(
        verb: 'create',
        target: 'issue in ccisnedev/macss',
        values: produces,
      );
}
