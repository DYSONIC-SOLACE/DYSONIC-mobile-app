abstract final class Validators {
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String? value, [String label = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? email(String? value) {
    final empty = required(value, 'Email');
    if (empty != null) return empty;
    if (!_emailRegex.hasMatch(value!.trim())) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    final empty = required(value, 'Password');
    if (empty != null) return empty;
    if (value!.length < 8) return 'Use at least 8 characters';
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if (value != original()) return 'Passwords do not match';
      return null;
    };
  }

  static String? name(String? value) {
    final empty = required(value, 'Name');
    if (empty != null) return empty;
    if (value!.trim().length > 50) return 'Name must be 50 characters or less';
    return null;
  }

  static final _usernameRegex = RegExp(r'^[a-zA-Z0-9_.]{3,20}$');

  /// Stricter rule for creating a password (login keeps using [password]).
  static String? newPassword(String? value) {
    final base = password(value);
    if (base != null) return base;
    if (!value!.contains(RegExp(r'[A-Z]'))) return 'Add an uppercase letter';
    if (!value.contains(RegExp(r'[a-z]'))) return 'Add a lowercase letter';
    if (!value.contains(RegExp(r'\d'))) return 'Add a number';
    if (!value.contains(RegExp(r'[^A-Za-z0-9\s]'))) {
      return 'Add a special character (like ! @ #)';
    }
    return null;
  }

  static String? username(String? value) {
    final empty = required(value, 'Username');
    if (empty != null) return empty;
    if (!_usernameRegex.hasMatch(value!.trim())) {
      return '3–20 characters: letters, numbers, _ or .';
    }
    return null;
  }
}
