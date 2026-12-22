/// Previewing states what would happen, and nothing happens.
///
/// This is the property the whole package exists for: a caller can ask the
/// steps what they would do and be certain that asking cost nothing.
library;

import 'package:preview_executor/preview_executor.dart';
import 'package:test/test.dart';

import 'doubles.dart';

void main() {
  group('previewing', () {
    test('returns what each step says it would do, in order', () {
      final previews = const PreviewExecutor().preview([
        RecordingStep(verb: 'create', target: 'a.txt'),
        RecordingStep(verb: 'remove', target: 'b.txt'),
      ]);

      expect(previews.map((p) => p.verb), ['create', 'remove']);
      expect(previews.map((p) => p.target), ['a.txt', 'b.txt']);
    });

    test('performs nothing', () {
      final step = RecordingStep(verb: 'create', target: 'a.txt');

      const PreviewExecutor().preview([step]);

      expect(step.performed, isFalse);
    });

    test('of no steps is empty rather than an error', () {
      expect(const PreviewExecutor().preview(const []), isEmpty);
    });

    test('can be asked twice for the same answer', () {
      // A caller previews to render, and the host may preview again to
      // re-render for a different sink. Neither may cost anything, and the two
      // renderings must not disagree.
      final steps = [RecordingStep(verb: 'create', target: 'a.txt')];
      const executor = PreviewExecutor();

      final first = executor.preview(steps);
      final second = executor.preview(steps);

      expect(first.single.verb, second.single.verb);
      expect(first.single.target, second.single.target);
      expect(steps.single.performed, isFalse);
    });
  });

  group('a preview', () {
    test('carries an optional detail for what the verb cannot say', () {
      const preview = Preview(
        verb: 'create',
        target: 'requisition.md',
        detail: 'from the Spanish template',
      );

      expect(preview.detail, 'from the Spanish template');
    });

    test('serialises to JSON so a host can render it as data', () {
      const preview = Preview(
        verb: 'create',
        target: 'requisition.md',
        detail: 'from the Spanish template',
      );

      expect(preview.toJson(), {
        'verb': 'create',
        'target': 'requisition.md',
        'detail': 'from the Spanish template',
      });
    });

    test('omits the detail it does not have rather than emitting null', () {
      const preview = Preview(verb: 'keep', target: 'issue.yaml');

      expect(preview.toJson(), {'verb': 'keep', 'target': 'issue.yaml'});
    });
  });
}
