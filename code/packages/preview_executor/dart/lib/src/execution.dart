import 'discrepancy.dart';
import 'outcome.dart';
import 'step_failure.dart';

/// What happened when a list of steps was performed.
///
/// It answers two questions separately, because they fail for different reasons
/// and a host will want to treat them differently:
///
/// - **complete** — did every step get to run? ([failure])
/// - **faithful** — did every step that ran do what it had said it would?
///   ([discrepancies])
///
/// An execution can be complete but unfaithful: everything ran, and something
/// did other than it announced. It can be incomplete but faithful: a step threw,
/// and everything up to it kept its word.
class Execution {
  Execution({
    required List<Outcome> outcomes,
    List<Discrepancy> discrepancies = const [],
    this.failure,
  })  : outcomes = List.unmodifiable(outcomes),
        discrepancies = List.unmodifiable(discrepancies);

  /// What each step that ran did, in the order it ran.
  final List<Outcome> outcomes;

  /// Every step whose outcome contradicted its own preview.
  final List<Discrepancy> discrepancies;

  /// The step that threw, when one did. Null when every step ran.
  final StepFailure? failure;

  /// Whether every step that ran did what it said it would.
  bool get isFaithful => discrepancies.isEmpty;

  /// Whether every step got to run.
  bool get isComplete => failure == null;

  /// The run as data, for a host that renders JSON rather than text.
  Map<String, dynamic> toJson() => {
    'outcomes': outcomes.map((o) => o.toJson()).toList(),
    'faithful': isFaithful,
    'complete': isComplete,
    if (discrepancies.isNotEmpty)
      'discrepancies': discrepancies.map((d) => d.toJson()).toList(),
    if (failure != null) 'failure': failure!.toJson(),
  };
}
