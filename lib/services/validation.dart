class Validation {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _phone = RegExp(r'^[+()\-\d\s]{7,20}$');

  static String? requiredText(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label is required' : null;

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    return _email.hasMatch(value.trim()) ? null : 'Enter a valid email address';
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone is required';
    return _phone.hasMatch(value.trim()) ? null : 'Enter a valid phone number';
  }

  static String? year(String? value, int currentYear) {
    final parsed = int.tryParse(value ?? '');
    if (parsed == null) return 'Enter a valid year';
    return parsed >= 1990 && parsed <= currentYear
        ? null
        : 'Year must be between 1990 and $currentYear';
  }

  static String? nonNegativeAmount(String? value, String label) {
    final amount = double.tryParse(value ?? '');
    if (amount == null) return 'Enter a valid $label';
    return amount >= 0 ? null : '$label cannot be negative';
  }
}
