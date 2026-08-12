/// What a [Step] says it would do, stated before anything runs.
///
/// A preview is a **claim**, not a rehearsal. It is not produced by running the
/// step with its effects switched off — that is the pattern this package exists
/// to replace, because nothing holds the switched-off run and the real one to
/// the same behaviour. It is produced by a separate method, and checked against
/// what the step actually did once it has run.
///
/// ```dart
/// Preview preview() => Preview(
///   verb: 'create',
///   target: 'docs/requisitions/20260811-billing/requisition.md',
///   detail: 'from the Spanish template',
/// );
/// ```
class Preview {
  const Preview({
    required this.verb,
    required this.target,
    this.detail,
    this.pending = const [],
  });

  /// What would be done: `create`, `keep`, `remove`, `record`, `request`.
  ///
  /// Deliberately a free string rather than an enum. The package cannot know
  /// the vocabulary of every domain that will use it, and a closed set would
  /// force `other` — which says less than the word the author wanted.
  final String verb;

  /// What it would be done to. A path, a URL, an identifier — whatever names
  /// the thing in the reader's own terms.
  final String target;

  /// What [verb] and [target] together cannot say. Optional, and prose.
  final String? detail;

  /// Names of the values this step cannot know until it has run.
  ///
  /// An issue number, a generated id, the path a download landed at. A preview
  /// that stayed silent about them would read as complete when it was not, so
  /// they are named instead — the host renders them as *known once this runs*,
  /// and the step is held to producing every one of them.
  ///
  /// This is the one place where a preview is allowed to be incomplete, and it
  /// has to be declared to be allowed.
  final List<String> pending;

  /// The claim as data, for a host that renders JSON rather than text.
  ///
  /// A key with no value is omitted rather than emitted as null: a reader of
  /// the JSON should not have to tell "no detail" apart from "detail: null".
  Map<String, dynamic> toJson() => {
    'verb': verb,
    'target': target,
    if (detail != null) 'detail': detail,
    if (pending.isNotEmpty) 'pending': pending,
  };

  @override
  String toString() =>
      'Preview($verb $target${detail == null ? '' : ' — $detail'})';
}
