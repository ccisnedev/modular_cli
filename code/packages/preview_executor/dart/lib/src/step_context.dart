import 'outcome.dart';
import 'step.dart';

/// What a step can see of the steps that ran before it.
///
/// Only backwards: a step may read what has already happened, never what is
/// still to come. That is what makes the list an order rather than a graph, and
/// it is why this package needs no dependency resolution — the author writes
/// the steps in the order they must run, and the order is the dependency.
class StepContext {
  StepContext(this._outcomes);

  final Map<Step, Outcome> _outcomes;

  /// The outcome of [step], which must already have run.
  ///
  /// Looked up by the step object itself rather than by name or index: the
  /// command that built both steps holds both references, so it can hand the
  /// later one a pointer to the earlier. A name would be a second thing to keep
  /// in agreement, and an index breaks the moment a step is inserted.
  Outcome outcomeOf(Step step) {
    final outcome = _outcomes[step];
    if (outcome == null) {
      throw StateError(
        'No outcome for $step. A step can only read the steps before it; '
        'this one either has not run yet or is not in this execution.',
      );
    }
    return outcome;
  }

  /// Whether [step] has run and reported.
  bool hasRun(Step step) => _outcomes.containsKey(step);
}
