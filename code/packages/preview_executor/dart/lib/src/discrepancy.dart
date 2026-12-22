import 'outcome.dart';
import 'preview.dart';

/// A step that did something other than what it said it would.
///
/// This is the check the whole arrangement is for. A preview that nothing
/// verifies is a comment: it describes the code's intention, drifts from it,
/// and nobody finds out. Comparing the claim against the report closes that —
/// and it is the reason a preview is a separate method rather than the same
/// work with its effects switched off, because there would be nothing to
/// compare.
///
/// Two things are compared, and both are things the step chose to promise:
///
/// - the **verb and target** — the claim itself
/// - the **pending values** it named — every one has to arrive
///
/// [Preview.detail] is not compared. It is prose meant for a reader, and prose
/// that reads differently after the fact is not a broken promise.
class Discrepancy {
  const Discrepancy({
    required this.index,
    required this.claimed,
    required this.actual,
    this.missingValues = const [],
  });

  /// Position of the offending step in the list that was performed.
  final int index;

  /// What the step said it would do.
  final Preview claimed;

  /// What it reported doing.
  final Outcome actual;

  /// Values the step named as pending and then did not produce.
  ///
  /// A key that came back `null` is not missing: "there is no url" is an
  /// answer. An absent key is not — it means the step never got to it, and the
  /// step after this one is about to read something that is not there.
  final List<String> missingValues;

  /// Whether the step did something other than what it named.
  bool get actedDifferently =>
      actual.verb != claimed.verb || actual.target != claimed.target;

  /// Why the two do not match, in a form a host can put in front of a person.
  String get message => [
    if (actedDifferently)
      'Step $index said it would "${claimed.verb} ${claimed.target}" '
          'and reported "${actual.verb} ${actual.target}".',
    if (missingValues.isNotEmpty)
      'Step $index named ${missingValues.join(', ')} as known only once it '
          'ran, and came back without ${missingValues.length == 1 ? 'it' : 'them'}.',
  ].join(' ');

  Map<String, dynamic> toJson() => {
    'index': index,
    'claimed': claimed.toJson(),
    'actual': actual.toJson(),
    if (missingValues.isNotEmpty) 'missingValues': missingValues,
    'message': message,
  };

  @override
  String toString() => 'Discrepancy($message)';
}
