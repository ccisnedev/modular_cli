/// Performing runs the steps in the order they were given, and reports what
/// each one did.
library;

import 'package:preview_executor/preview_executor.dart';
import 'package:test/test.dart';

import 'doubles.dart';

void main() {
  group('performing', () {
    test('runs every step', () async {
      final steps = [
        RecordingStep(verb: 'create', target: 'a.txt'),
        RecordingStep(verb: 'create', target: 'b.txt'),
      ];

      await const PreviewExecutor().perform(steps);

      expect(steps.every((s) => s.performed), isTrue);
    });

    test('runs them in the order they were given', () async {
      final order = <String>[];
      final steps = [
        OrderedStep('first', order),
        OrderedStep('second', order),
        OrderedStep('third', order),
      ];

      await const PreviewExecutor().perform(steps);

      expect(order, ['first', 'second', 'third']);
    });

    test('reports the outcome of each step, in the same order', () async {
      final execution = await const PreviewExecutor().perform([
        RecordingStep(verb: 'create', target: 'a.txt'),
        RecordingStep(verb: 'remove', target: 'b.txt'),
      ]);

      expect(execution.outcomes.map((o) => o.verb), ['create', 'remove']);
      expect(execution.outcomes.map((o) => o.target), ['a.txt', 'b.txt']);
    });

    test('of no steps is an empty execution rather than an error', () async {
      final execution = await const PreviewExecutor().perform(const []);

      expect(execution.outcomes, isEmpty);
      expect(execution.isFaithful, isTrue);
      expect(execution.isComplete, isTrue);
    });

    test('hands each step a context', () async {
      final step = RecordingStep(verb: 'create', target: 'a.txt');

      await const PreviewExecutor().perform([step]);

      expect(step.seenContext, isNotNull);
    });
  });

  group('an execution', () {
    test('is faithful and complete when every step did what it said',
        () async {
      final execution = await const PreviewExecutor().perform([
        RecordingStep(verb: 'create', target: 'a.txt'),
      ]);

      expect(execution.isFaithful, isTrue);
      expect(execution.isComplete, isTrue);
      expect(execution.discrepancies, isEmpty);
      expect(execution.failure, isNull);
    });

    test('serialises to JSON so a host can render it as data', () async {
      final execution = await const PreviewExecutor().perform([
        RecordingStep(verb: 'create', target: 'a.txt'),
      ]);

      expect(execution.toJson(), {
        'outcomes': [
          {'verb': 'create', 'target': 'a.txt'},
        ],
        'faithful': true,
        'complete': true,
      });
    });
  });
}

/// A step that appends its name to a shared list when performed, so the order
/// of a run can be asserted rather than inferred.
class OrderedStep implements Step {
  OrderedStep(this.name, this._log);

  final String name;
  final List<String> _log;

  @override
  Preview preview() => Preview(verb: 'run', target: name);

  @override
  Future<Outcome> perform(StepContext context) async {
    _log.add(name);
    return Outcome(verb: 'run', target: name);
  }
}
