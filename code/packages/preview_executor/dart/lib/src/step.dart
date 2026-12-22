import 'outcome.dart';
import 'preview.dart';
import 'step_context.dart';

/// One unit of work: something that can say what it would do, and then do it.
///
/// A step is the smallest thing worth naming in a preview — one file written,
/// one directory removed, one request sent. Commands are built from ordered
/// lists of them rather than from one method that branches on a dry-run flag,
/// because a flag threaded through the work leaves nothing holding the
/// switched-off pass and the real one to the same behaviour.
///
/// ```dart
/// class WriteFile implements Step {
///   WriteFile(this.path, this.contents);
///   final String path;
///   final String contents;
///
///   @override
///   Preview preview() => File(path).existsSync()
///       ? Preview(verb: 'keep', target: path, detail: 'already exists')
///       : Preview(verb: 'create', target: path);
///
///   @override
///   Future<Outcome> perform(StepContext context) async {
///     if (File(path).existsSync()) {
///       return Outcome(verb: 'keep', target: path);
///     }
///     File(path).writeAsStringSync(contents);
///     return Outcome(verb: 'create', target: path);
///   }
/// }
/// ```
///
/// Note what the example does **not** do: recompute anything the constructor
/// already settled. `contents` was resolved once, when the step was built. That
/// is what keeps the preview and the work describing the same change — the
/// alternative is deriving it twice and hoping the two agree.
abstract class Step {
  /// What this step would do.
  ///
  /// Must change nothing, and must be safe to call more than once — a host may
  /// preview to render for a human and again to render as JSON, and the two
  /// renderings must not disagree.
  ///
  /// Reading is allowed and expected: a step decides between `create` and
  /// `keep` by looking. What it must not do is write.
  Preview preview();

  /// Do it.
  ///
  /// [context] carries the outcomes of the steps that ran before this one, so
  /// a step that depends on a value which could not exist at preview time can
  /// read it rather than guess it.
  Future<Outcome> perform(StepContext context);
}
