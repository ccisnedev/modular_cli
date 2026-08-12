import 'preview.dart';

/// A step that threw instead of reporting an outcome.
///
/// Kept rather than rethrown so the caller still learns what had already
/// happened. A list that stops halfway has left the world in a state somebody
/// has to understand, and an exception carrying nothing but its own message
/// takes the record of that state with it.
class StepFailure {
  const StepFailure({
    required this.index,
    required this.claimed,
    required this.error,
    this.stackTrace,
  });

  /// Position of the step that threw, in the list that was performed.
  final int index;

  /// What that step had said it would do.
  final Preview claimed;

  /// What it threw.
  final Object error;

  final StackTrace? stackTrace;

  String get message =>
      'Step $index failed while it was to "${claimed.verb} '
      '${claimed.target}": $error';

  Map<String, dynamic> toJson() => {
    'index': index,
    'claimed': claimed.toJson(),
    'error': error.toString(),
    'message': message,
  };

  @override
  String toString() => 'StepFailure($message)';
}
