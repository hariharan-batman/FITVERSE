import 'dart:convert';

/// Best-effort JSON decoder that tolerates small formatting mistakes.
dynamic decodeLenientJson(String source) {
  try {
    return jsonDecode(source);
  } on FormatException {
    final sanitized = _sanitizeJson(source);
    return jsonDecode(sanitized);
  }
}

String _sanitizeJson(String source) {
  var text = source.trim();

  if (text.startsWith('\uFEFF')) {
    text = text.substring(1);
  }

  text = text
      .replaceAll('\u201c', '"')
      .replaceAll('\u201d', '"')
      .replaceAll('\u2018', "'")
      .replaceAll('\u2019', "'");

  // Remove trailing commas before object/array closes.
  text = text.replaceAll(RegExp(r',\s*([}\]])'), r'$1');

  return text;
}
