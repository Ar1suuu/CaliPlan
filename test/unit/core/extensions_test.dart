import 'package:caliplan/core/extensions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlainText.stripHtml', () {
    test('removes paragraph and list tags', () {
      const raw =
          '<p>Keep your <strong>core</strong> tight.</p>'
          '<ol><li>Lower slowly</li><li>Push up</li></ol>';

      final text = raw.stripHtml();

      expect(text, 'Keep your core tight. Lower slowly Push up');
      expect(text.contains('<'), isFalse);
    });

    test('decodes common entities and collapses whitespace', () {
      const raw = '  <p>Push&nbsp;up &amp; breathe</p>\n\n';

      expect(raw.stripHtml(), 'Push up & breathe');
    });

    test('leaves plain text unchanged', () {
      expect('Already plain'.stripHtml(), 'Already plain');
    });
  });
}
