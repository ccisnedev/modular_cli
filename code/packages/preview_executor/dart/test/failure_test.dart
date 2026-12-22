/// A step that throws stops the run, and the run says where it stopped.
///
/// The error is reported rather than rethrown. A list that stops halfway has
/// left the world in a state somebody has to understand, and an exception
/// carrying nothing but its own message takes the record of that state with it.
library;

import 'package:preview_executor/preview_executor.dart';
import 'package:test/test.dart';

import 'doubles.dart';

void main() {
  group('a step that throws', () {
    test('does not let the exception escape the executor', () async {
      // The caller gets a report, not a throw: it has to be able to see what
      // already happened before deciding what the failure is worth.
      final execution = await const PreviewExecutor().perform([_Throws()]);

      expect(execution.isComplete, isFalse);
      expect(execution.failure, isNotNull);
    });

    test('stops the steps after it', () async {
      final after = RecordingStep(verb: 'create', target: 'b.txt');

      await const PreviewExecutor().perform([_Throws(), after]);

      expect(after.performed, isFalse);
    });

    test('keeps the outcomes of the steps that already ran', () async {
      final execution = await const PreviewExecutor().perform([
        RecordingStep(verb: 'create', target: 'a.txt'),
        _Throws(),
        RecordingStep(verb: 'create', target: 'c.txt'),
      ]);

      expect(execution.outcomes, hasLength(1));
      expect(execution.outcomes.single.target, 'a.txt');
    });

    test('records what it was going to do, and what went wrong', () async {
      final execution = await const PreviewExecutor().perform([
        RecordingStep(verb: 'create', target: 'a.txt'),
        _Throws(),
      ]);

      final failure = execution.failure!;
      expect(failure.index, 1);
      expect(failure.claimed.verb, 'send');
      expect(failure.claimed.target, 'the request');
      expect(failure.message, contains('send the request'));
      expect(failure.message, contains('the network went away'));
      expect(failure.stackTrace, isNotNull);
    });

    test('leaves the run unfaithful only if something actually broke its word',
        () async {
      // Failing is not the same as lying. A step that threw made no false
      // claim — it made no claim about the outcome at all.
      final execution = await const PreviewExecutor().perform([_Throws()]);

      expect(execution.isFaithful, isTrue);
      expect(execution.isComplete, isFalse);
    });

    test('carries the failure into the execution JSON', () async {
      final execution = await const PreviewExecutor().perform([_Throws()]);

      final json = execution.toJson();
      expect(json['complete'], isFalse);
      expect((json['failure'] as Map)['index'], 0);
      expect((json['failure'] as Map)['error'], contains('the network'));
    });
  });
}

class _Throws implements Step {
  const _Throws();

  @override
  Preview preview() => const Preview(verb: 'send', target: 'the request');

  @override
  Future<Outcome> perform(StepContext context) async =>
      throw StateError('the network went away');
}
