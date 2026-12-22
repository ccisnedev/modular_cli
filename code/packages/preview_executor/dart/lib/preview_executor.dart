/// Execute an ordered list of steps, each of which states what it would do
/// before anything runs — and is held to it.
///
/// The engine behind a CLI's `--plan` / `--apply` and an HTTP endpoint's
/// dry-run, with no knowledge of either. It knows three things:
///
/// - [Step] — one unit of work, which can [Step.preview] itself and then
///   [Step.perform] itself
/// - [PreviewExecutor] — asks the steps what they would do, or runs them in
///   order and checks what they did against what they said
/// - [StepContext] — what a step can see of the steps that ran before it
library;

export 'src/discrepancy.dart' show Discrepancy;
export 'src/execution.dart' show Execution;
export 'src/executor.dart' show PreviewExecutor;
export 'src/outcome.dart' show Outcome;
export 'src/preview.dart' show Preview;
export 'src/step.dart' show Step;
export 'src/step_context.dart' show StepContext;
export 'src/step_failure.dart' show StepFailure;
