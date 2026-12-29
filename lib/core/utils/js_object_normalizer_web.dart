import 'dart:js_interop';

dynamic normalizeJsObject(dynamic value) {
  if (value == null) return null;
  try {
    return (value as JSAny?)?.dartify() ?? value;
  } catch (_) {
    return value;
  }
}
