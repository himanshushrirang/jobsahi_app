/// Validates login identifier: email OR JobSahi student ID (II-CC-YY-SSSS).
class LoginIdentifier {
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp studentIdRegex = RegExp(
    r'^\d{2}-[A-Za-z]{2}-\d{2}-\d{4}$',
  );

  static bool isValid(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return false;
    return emailRegex.hasMatch(trimmed) || studentIdRegex.hasMatch(trimmed);
  }

  static bool isStudentId(String value) {
    return studentIdRegex.hasMatch(value.trim());
  }
}
