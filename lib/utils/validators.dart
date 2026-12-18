/// Form validators used by the login screen and the AuthCubit.
///
/// A Flutter validator is a function: it receives the text and returns
/// `null` when the value is fine, or an error message to show under the field.
/// Keeping them here (not inside the widget) makes them easy to unit-test.
class Validators {
  Validators._();

  static String? fullName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your full name';
    if (text.length < 2) return 'Name must be at least 2 characters';
    // Letters from any alphabet (Latin, Cyrillic, ...) count; digits alone do not.
    if (!RegExp(r'\p{L}', unicode: true).hasMatch(text)) {
      return 'Name must contain letters';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your email';
    if (!text.contains('@') || !text.contains('.')) {
      return "Email must contain '@' and '.'";
    }
    // Light structure check: something before '@', and a '.' after it that is
    // neither right next to '@' nor the last character (rejects "@a.b", "a@.com", "a@b.").
    final at = text.indexOf('@');
    final dotAfterAt = text.indexOf('.', at);
    if (at < 1 || dotAfterAt < at + 2 || text.endsWith('.')) {
      return 'Enter a valid email, e.g. name@example.com';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter a password';
    if (text.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please confirm your password';
    if (text != original) return 'Passwords do not match';
    return null;
  }
}
