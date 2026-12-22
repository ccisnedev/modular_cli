/// What a [Step] actually did, reported after it ran.
///
/// It is shaped like [Preview] on purpose: the two are compared, field by
/// field, and a step that did something other than what it claimed is reported
/// rather than passed over.
class Outcome {
  const Outcome({
    required this.verb,
    required this.target,
    this.detail,
    this.values = const {},
  });

  /// What was done. Compared against the preview's verb.
  final String verb;

  /// What it was done to. Compared against the preview's target.
  final String target;

  /// What [verb] and [target] together cannot say. Not compared — it is prose,
  /// and prose that differs is not a broken promise.
  final String? detail;

  /// What this step publishes for the steps after it.
  ///
  /// This is how a value that could not exist at preview time — an issue
  /// number, a generated id, a downloaded path — reaches the step that needs
  /// it, without that step guessing or recomputing.
  final Map<String, Object?> values;

  /// The report as data, for a host that renders JSON rather than text.
  Map<String, dynamic> toJson() => {
    'verb': verb,
    'target': target,
    if (detail != null) 'detail': detail,
    if (values.isNotEmpty) 'values': values,
  };

  @override
  String toString() =>
      'Outcome($verb $target${detail == null ? '' : ' — $detail'})';
}
