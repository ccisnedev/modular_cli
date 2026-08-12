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
/// Not every difference is one. [Preview.detail] is prose meant for a reader,
/// and prose that reads differently after the fact is not a broken promise. The
/// verb and the target are the claim.
class Discrepancy {
  const Discrepancy({
    required this.index,
    required this.claimed,
    required this.actual,
  });

  /// Position of the offending step in the list that was performed.
  final int index;

  /// What the step said it would do.
  final Preview claimed;

  /// What it reported doing.
  final Outcome actual;

  /// Why the two do not match, in a form a host can put in front of a person.
  String get message =>
      'Step $index said it would "${claimed.verb} ${claimed.target}" '
      'and reported "${actual.verb} ${actual.target}".';

  Map<String, dynamic> toJson() => {
    'index': index,
    'claimed': claimed.toJson(),
    'actual': actual.toJson(),
    'message': message,
  };

  @override
  String toString() => 'Discrepancy($message)';
}
