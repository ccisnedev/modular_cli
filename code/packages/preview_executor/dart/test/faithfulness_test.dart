/// A step is held to what it said it would do.
///
/// The preview compared against is the one taken immediately before the step
/// runs — not one the caller took earlier. The question is whether the step
/// kept its word, not how long the caller spent deciding.
library;

import 'package:preview_executor/preview_executor.dart';
import 'package:test/test.dart';

import 'doubles.dart';

void main() {
  group('a step that did other than it said', () {
    test('is reported when the verb differs', () async {
      final execution = await const PreviewExecutor().perform([
        _SaysOneDoesAnother(
          claimed: const Preview(verb: 'create', target: 'a.txt'),
          actual: const Outcome(verb: 'keep', target: 'a.txt'),
        ),
      ]);

      expect(execution.isFaithful, isFalse);
      expect(execution.discrepancies.single.message,
          contains('said it would "create a.txt"'));
      expect(execution.discrepancies.single.message,
          contains('reported "keep a.txt"'));
    });

    test('is reported when the target differs', () async {
      final execution = await const PreviewExecutor().perform([
        _SaysOneDoesAnother(
          claimed: const Preview(verb: 'create', target: 'a.txt'),
          actual: const Outcome(verb: 'create', target: 'b.txt'),
        ),
      ]);

      expect(execution.isFaithful, isFalse);
      expect(execution.discrepancies.single.actedDifferently, isTrue);
    });

    test('does not stop the run', () async {
      // It did do something, and the steps after it may depend on that. Stopping
      // would leave the list half-done with no record of where it stopped.
      final after = RecordingStep(verb: 'create', target: 'b.txt');

      final execution = await const PreviewExecutor().perform([
        _SaysOneDoesAnother(
          claimed: const Preview(verb: 'create', target: 'a.txt'),
          actual: const Outcome(verb: 'keep', target: 'a.txt'),
        ),
        after,
      ]);

      expect(after.performed, isTrue);
      expect(execution.isComplete, isTrue);
      expect(execution.isFaithful, isFalse);
      expect(execution.outcomes, hasLength(2));
    });

    test('is placed by its position in the list', () async {
      final execution = await const PreviewExecutor().perform([
        RecordingStep(verb: 'create', target: 'a.txt'),
        _SaysOneDoesAnother(
          claimed: const Preview(verb: 'create', target: 'b.txt'),
          actual: const Outcome(verb: 'keep', target: 'b.txt'),
        ),
      ]);

      expect(execution.discrepancies.single.index, 1);
    });
  });

  group('a step whose detail changed', () {
    test('is not a discrepancy, because detail is prose', () async {
      final execution = await const PreviewExecutor().perform([
        _SaysOneDoesAnother(
          claimed: const Preview(
            verb: 'create',
            target: 'a.txt',
            detail: 'from the Spanish template',
          ),
          actual: const Outcome(
            verb: 'create',
            target: 'a.txt',
            detail: 'from the English template, no Spanish one was installed',
          ),
        ),
      ]);

      expect(execution.isFaithful, isTrue);
    });
  });
}

/// A step that claims one thing and reports another, on demand.
class _SaysOneDoesAnother implements Step {
  const _SaysOneDoesAnother({required this.claimed, required this.actual});

  final Preview claimed;
  final Outcome actual;

  @override
  Preview preview() => claimed;

  @override
  Future<Outcome> perform(StepContext context) async => actual;
}
