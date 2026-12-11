import 'package:caliplan/ui/exercises/exercise_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('extractVideoLinks', () {
    test('extracts a YouTube link without the sentence period', () {
      expect(
        extractVideoLinks(
          'Press overhead. As shown here: '
          'https://www.youtube.com/watch?v=vj2w851ZHRM.',
        ),
        ['https://www.youtube.com/watch?v=vj2w851ZHRM'],
      );
    });

    test('deduplicates repeated links', () {
      expect(
        extractVideoLinks(
          'Watch https://youtu.be/abc123 and again https://youtu.be/abc123.',
        ),
        ['https://youtu.be/abc123'],
      );
    });

    test('keeps multiple links in order', () {
      expect(
        extractVideoLinks(
          'March: https://youtu.be/9RiTlJ6Mmek, '
          'Open: https://youtu.be/ADRlN8-Wfdg, '
          'Cross: https://youtu.be/hGH2sj0Tzu4.',
        ),
        [
          'https://youtu.be/9RiTlJ6Mmek',
          'https://youtu.be/ADRlN8-Wfdg',
          'https://youtu.be/hGH2sj0Tzu4',
        ],
      );
    });

    test('returns an empty list when there is no link', () {
      expect(extractVideoLinks('Lower your chest to the floor.'), isEmpty);
    });

    test('keeps a URL that contains balanced parentheses', () {
      expect(extractVideoLinks('See https://example.com/video_(demo).'), [
        'https://example.com/video_(demo)',
      ]);
    });
  });

  group('stripVideoLinks', () {
    test('removes the link and collapses the whitespace', () {
      expect(
        stripVideoLinks(
          'Press overhead.   As shown here: '
          'https://www.youtube.com/watch?v=vj2w851ZHRM',
        ),
        'Press overhead. As shown here:',
      );
    });

    test('leaves plain instructions untouched', () {
      expect(
        stripVideoLinks('Start in a plank. Lower your chest.'),
        'Start in a plank. Lower your chest.',
      );
    });
  });
}
