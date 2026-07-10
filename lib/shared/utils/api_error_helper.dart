import 'dart:convert';

String sanitizeApiUserMessage(String message, {int? statusCode}) {
  if (message.trim().isEmpty) {
    return genericHttpErrorMessage(statusCode);
  }

  final lower = message.toLowerCase();

  if (lower.contains('<html') ||
      lower.contains('doctype') ||
      lower.contains('checking your browser') ||
      lower.contains('just a moment') ||
      lower.contains('exception')) {
    return genericHttpErrorMessage(statusCode);
  }

  return message;
}

String genericHttpErrorMessage(int? statusCode) {
  switch (statusCode) {
    case 400:
      return 'Bad request';
    case 401:
      return 'Unauthorized';
    case 403:
      return 'Unable to reach server. Please try again.';
    case 404:
      return 'Not found';
    case 500:
      return 'Server error';
    default:
      return 'Something went wrong';
  }
}

String parseUserFacingApiErrorMessage(int? statusCode, dynamic responseData) {
  try {
    if (responseData == null) {
      return genericHttpErrorMessage(statusCode);
    }

    if (responseData is Map<String, dynamic>) {
      return sanitizeApiUserMessage(
        responseData['message']?.toString() ?? '',
        statusCode: statusCode,
      );
    }

    if (responseData is String) {
      final parsed = jsonDecode(responseData);
      if (parsed is Map<String, dynamic>) {
        return sanitizeApiUserMessage(
          parsed['message']?.toString() ?? '',
          statusCode: statusCode,
        );
      }
    }

    return genericHttpErrorMessage(statusCode);
  } catch (_) {
    return genericHttpErrorMessage(statusCode);
  }
}
