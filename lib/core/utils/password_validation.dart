class PasswordValidation {
  static bool hasMinLength(String password) => password.length >= 8;

  static bool hasSpecialChar(String password) =>
      RegExp(r'[^A-Za-z0-9\s]').hasMatch(password);

  static bool isValid(String password) =>
      hasMinLength(password) && hasSpecialChar(password);
}
