/// Links that wger contributors paste into exercise instructions.
///
/// The API returns descriptions as HTML; the mapper strips the markup, so the
/// URLs arrive here as plain text. Keep extraction pure so it can be tested
/// without widgets or platform plugins.
final RegExp _urlPattern = RegExp(
  "https?://[^\\s<>\"']+",
  caseSensitive: false,
);

/// Returns the unique links in [text], in the order they appear.
///
/// Trailing sentence punctuation is removed from each match so a link at the
/// end of a sentence stays clickable.
List<String> extractVideoLinks(String text) {
  final seen = <String>{};
  final links = <String>[];
  for (final match in _urlPattern.allMatches(text)) {
    final link = _trimTrailingPunctuation(match.group(0) ?? '');
    if (link.isEmpty) {
      continue;
    }
    if (seen.add(link)) {
      links.add(link);
    }
  }
  return links;
}

/// Removes the URLs from [text] and collapses the whitespace they leave behind.
String stripVideoLinks(String text) {
  return text
      .replaceAll(_urlPattern, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

String _trimTrailingPunctuation(String value) {
  var url = value.trim();
  while (url.isNotEmpty) {
    final last = url[url.length - 1];
    if ('.,;:!?'.contains(last)) {
      url = url.substring(0, url.length - 1);
      continue;
    }
    // A closing bracket belongs to the sentence unless the URL opened one.
    if (last == ')' && !url.contains('(')) {
      url = url.substring(0, url.length - 1);
      continue;
    }
    break;
  }
  return url;
}
