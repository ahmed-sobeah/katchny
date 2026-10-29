class EmailValidation {
  static bool isValid(String email) {
    return RegExp(r'^[\w\-.+]+@([\w\-]+\.)+[\w\-]{2,}$').hasMatch(email.trim());
  }
}
