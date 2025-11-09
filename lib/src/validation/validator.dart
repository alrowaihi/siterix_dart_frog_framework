import 'package:dart_frog/dart_frog.dart';

import 'rule.dart';

class ValidationResult {
  final bool isValid;
  final List<String> errors;

  ValidationResult({required this.isValid, required this.errors});
}

class Validator {
  static bool isValidEmail(String email) => RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email);

  static bool isValidPhoneNumber(String phoneNumber) => RegExp(r'^\+?[0-9]{10,15}$').hasMatch(phoneNumber);

  static bool isValidUrl(String url) => RegExp(r'^(https?|ftp)://[^\s/$.?#].[^\s]*$').hasMatch(url);

  static bool isValidPassword(String password) => RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[A-Za-z\d]{8,}$').hasMatch(password);

  static bool isValidUsername(String username) => RegExp(r'^[a-zA-Z0-9_]{3,15}$').hasMatch(username);

  static bool isValidCreditCard(String cardNumber) {
    final cardRegex = RegExp(r'^\d{16}$');
    if (!cardRegex.hasMatch(cardNumber)) return false;

    int sum = 0;
    bool alternate = false;
    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int n = int.parse(cardNumber[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  static Future<ValidationResult> validateRequest(
    RequestContext context,
    List<Rule> rules,
  ) async {
    final request = context.request;
    final errors = <String>[];
    try {
      // if (request.json().toString().isEmpty) {
      //   errors.add('Request body cannot be empty');
      //   return ValidationResult(isValid: errors.isEmpty, errors: errors);
      // }
      final rawBody = await request.body();

      if (rawBody.isEmpty) {
        errors.add('Request body cannot be empty');
        return ValidationResult(isValid: errors.isEmpty, errors: errors);
      }

      final body = await request.json() as Map<String, dynamic>;

      for (final rule in rules) {
        final key = rule.keyName;

        if (!body.containsKey(key)) {
          errors.add('$key is required');
          continue;
        }

        final value = body[key].toString().trim();

        if (rule.type != null) {
          switch (rule.type!) {
            case RuleType.email:
              if (!isValidEmail(value)) {
                errors.add('$key is not a valid email');
              }
              break;
            case RuleType.phone:
              if (!isValidPhoneNumber(value)) {
                errors.add('$key is not a valid phone number');
              }
              break;
            case RuleType.url:
              if (!isValidUrl(value)) {
                errors.add('$key is not a valid URL');
              }
              break;
            case RuleType.password:
              if (!isValidPassword(value)) {
                errors.add('$key is not a valid password');
              }
              break;
            case RuleType.username:
              if (!isValidUsername(value)) {
                errors.add('$key is not a valid username');
              }
              break;
            case RuleType.creditCard:
              if (!isValidCreditCard(value)) {
                errors.add('$key is not a valid credit card number');
              }
              break;
          }
        }

        if (rule.min != null && value.length < rule.min!) {
          errors.add('$key is shorter than minimum length ${rule.min}');
        }

        if (rule.max != null && value.length > rule.max!) {
          errors.add('$key exceeds maximum length ${rule.max}');
        }
      }
    } catch (e) {}
    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }
}
