/// A step reads what the steps before it produced — never what is still to
/// come.
///
/// This is what makes an ordered list sufficient, and a dependency graph
/// unnecessary: the author writes the steps in the order they must run, and
/// the order *is* the dependency.
library;

import 'package:preview_executor/preview_executor.dart';
import 'package:test/test.dart';

import 'doubles.dart';

void main() {
  group('a step', () {
    test('reads a value produced by a step before it', () async {
      final publish = RecordingStep(
        verb: 'create',
        target: 'issue',
        values: const {'number': 41},
      );
      final record = _ReadsFrom(publish, key: 'number');

      await const PreviewExecutor().perform([publish, record]);

      expect(record.read, 41);
    });

    test('is refused a step that has not run yet', () async {
      final later = RecordingStep(verb: 'create', target: 'b.txt');
      final earlier = _ReadsFrom(later, key: 'number');

      final execution = await const PreviewExecutor().perform([
        earlier,
        later,
      ]);

      // Reading forwards is a mistake in the ordering, and it surfaces as one:
      // the step throws, and the run stops with the reason recorded.
      expect(execution.isComplete, isFalse);
      expect(execution.failure!.error, isA<StateError>());
      expect(later.performed, isFalse);
    });

    test('is refused a step that is not in this execution at all', () async {
      final stranger = RecordingStep(verb: 'create', target: 'elsewhere');
      final reader = _ReadsFrom(stranger, key: 'number');

      final execution = await const PreviewExecutor().perform([reader]);

      expect(execution.failure!.error, isA<StateError>());
    });
  });

  group('a context', () {
    test('says whether a step has run', () async {
      final first = RecordingStep(verb: 'create', target: 'a.txt');
      final second = _AsksWhetherRan(about: first);

      await const PreviewExecutor().perform([first, second]);

      expect(second.answer, isTrue);
    });

    test('says a step it has never seen has not run', () async {
      final stranger = RecordingStep(verb: 'create', target: 'elsewhere');
      final asker = _AsksWhetherRan(about: stranger);

      await const PreviewExecutor().perform([asker]);

      expect(asker.answer, isFalse);
    });
  });
}

/// A step that reads one value from the outcome of another.
class _ReadsFrom implements Step {
  _ReadsFrom(this.source, {required this.key});

  final Step source;
  final String key;

  /// What was read, once this has run.
  Object? read;

  @override
  Preview preview() => const Preview(verb: 'record', target: 'issue.yaml');

  @override
  Future<Outcome> perform(StepContext context) async {
    read = context.outcomeOf(source).values[key];
    return const Outcome(verb: 'record', target: 'issue.yaml');
  }
}

/// A step that asks the context whether another step has run.
class _AsksWhetherRan implements Step {
  _AsksWhetherRan({required this.about});

  final Step about;

  bool? answer;

  @override
  Preview preview() => const Preview(verb: 'check', target: 'the run');

  @override
  Future<Outcome> perform(StepContext context) async {
    answer = context.hasRun(about);
    return const Outcome(verb: 'check', target: 'the run');
  }
}
