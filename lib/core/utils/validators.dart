class Validators {
  Validators._();

  static String? requiredText(String? value, String field) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? age(String? value) {
    final required = requiredText(value, 'Age');
    if (required != null) return required;
    final parsed = int.tryParse(value!);
    if (parsed == null || parsed < 10 || parsed > 100) {
      return 'Age must be between 10 and 100';
    }
    return null;
  }

  static String? weight(String? value) {
    final required = requiredText(value, 'Weight');
    if (required != null) return required;
    final parsed = double.tryParse(value!);
    if (parsed == null || parsed < 20 || parsed > 300) {
      return 'Weight must be between 20 and 300 kg';
    }
    return null;
  }

  static String? height(String? value) {
    final required = requiredText(value, 'Height');
    if (required != null) return required;
    final parsed = int.tryParse(value!);
    if (parsed == null || parsed < 50 || parsed > 250) {
      return 'Height must be between 50 and 250 cm';
    }
    return null;
  }

  static String? positiveNumber(String? value, String field) {
    final required = requiredText(value, field);
    if (required != null) return required;
    final parsed = double.tryParse(value!);
    if (parsed == null || parsed <= 0) {
      return '$field must be greater than zero';
    }
    return null;
  }
}
