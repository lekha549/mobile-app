/// Centralized input validation helpers for Stocka forms.
class InputValidators {
  InputValidators._();

  static String? requiredText(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? nonNegativeInt(String? value, {String fieldName = 'Value'}) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 0) {
      return '$fieldName must be 0 or greater';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty || !text.contains('@') || !text.contains('.')) {
      return 'Enter a valid email address';
    }
    return null;
  }
}
