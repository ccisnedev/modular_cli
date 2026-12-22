/// Test doubles shared across the suite.
///
/// They are here rather than repeated per file so that a change to the [Step]
/// contract breaks one place, not six.
library;

import 'package:preview_executor/preview_executor.dart';

/// A step that records whether it was performed, and reports doing exactly
/// what it said it would.
class RecordingStep implements Step {
  RecordingStep({
    required this.verb,
    required this.target,
    this.detail,
    this.values = const {},
  });

  final String verb;
  final String target;
  final String? detail;

  /// What this step publishes for later steps to read.
  final Map<String, Object?> values;

  /// Whether [perform] has been called.
  bool performed = false;

  /// The context [perform] was given, kept for assertions.
  StepContext? seenContext;

  @override
  Preview preview() => Preview(verb: verb, target: target, detail: detail);

  @override
  Future<Outcome> perform(StepContext context) async {
    performed = true;
    seenContext = context;
    return Outcome(
      verb: verb,
      target: target,
      detail: detail,
      values: values,
    );
  }
}
