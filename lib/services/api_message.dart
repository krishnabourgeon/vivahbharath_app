import 'dart:convert';

import 'package:async/async.dart';
import 'package:vivahbharath_app/model/error_response_model.dart';
import 'package:vivahbharath_app/services/app_exceptions.dart';

/// The backend's message for a failed request, or null if there isn't one.
///
/// Accepts an [AppException] thrown by `BaseClient` (its message is the raw
/// response body), a decoded body map, or a raw body string. Reads
/// `{"message": "..."}` and `{"errors": {"field": ["..."]}}` bodies.
String? apiMessageOf(Object? source) {
  if (source is AppException) return _fromRaw(source.message);
  if (source is ErrorResponseModel) return _clean(source.errorMessage);
  if (source is Map) return _fromMap(source);
  if (source is String) return _fromRaw(source);
  return null;
}

/// For a response body that came back as a value: when the backend says
/// `success: false`, returns a [Result.error] carrying its message, so callers
/// show it instead of trying to parse the body as a success.
Result? failedResult(dynamic body, String fallback) {
  if (body is Map && body['success'] == false) {
    return Result.error(
        ErrorResponseModel(errorMessage: _fromMap(body) ?? fallback));
  }
  return null;
}

String? _fromRaw(String? raw) {
  if (raw == null) return null;
  final t = raw.trim();
  if (t.isEmpty || t.startsWith('<')) return null; // HTML error page
  try {
    final decoded = jsonDecode(t);
    return decoded is Map ? _fromMap(decoded) : null;
  } catch (_) {
    // Plain text, e.g. "No Internet connection".
    return t.length <= 200 ? t : null;
  }
}

String? _fromMap(Map body) {
  // A field error ("You can send only 3 interests") says more than the
  // generic "Validation failed." that comes with it.
  for (final key in const ['errors', 'error']) {
    final v = body[key];
    if (v is String && v.trim().isNotEmpty) return v.trim();
    if (v is Map) {
      final msgs = [
        for (final x in v.values)
          if (x is List) ...x.whereType<String>() else if (x is String) x,
      ];
      if (msgs.isNotEmpty) return msgs.join('\n');
    }
  }
  return _clean(body['message']);
}

String? _clean(dynamic v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;
