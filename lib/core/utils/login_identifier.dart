/// Validates login identifier: email OR JobSahi student ID (II-CC-YY-SSSS or IICCYYSSSS).
class LoginIdentifier {
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp studentIdDashedRegex = RegExp(
    r'^\d{2}-[A-Za-z]{2}-\d{2}-\d{4}$',
  );

  static final RegExp studentIdCompactRegex = RegExp(
    r'^\d{2}[A-Za-z]{2}\d{6}$',
  );

  static String normalize(String value) {
    return value.trim().replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
  }

  static bool isValid(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return false;
    if (emailRegex.hasMatch(trimmed)) return true;

    final normalized = normalize(trimmed);
    return studentIdDashedRegex.hasMatch(trimmed) ||
        studentIdCompactRegex.hasMatch(normalized);
  }

  static bool isStudentId(String value) {
    final trimmed = value.trim();
    final normalized = normalize(trimmed);
    return studentIdDashedRegex.hasMatch(trimmed) ||
        studentIdCompactRegex.hasMatch(normalized);
  }

  static String normalizeStudentId(String value) {
    return normalize(value);
  }
}
