class Rule {
  final String keyName;
  final int? min;
  final int? max;
  final RuleType? type;

  Rule({
    required this.keyName,
    this.min,
    this.max,
    this.type,
  });
}

enum RuleType {
  email,
  phone,
  url,
  password,
  username,
  creditCard,
}
