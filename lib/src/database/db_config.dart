/// db_config.dart (inside your package)

enum SupportedDatabase { mysql, postgresql }

class DBConfig {
  static final DBConfig _instance = DBConfig._internal();

  factory DBConfig() => _instance;

  DBConfig._internal();

  SupportedDatabase? database;
  String? username;
  String? password;
  String? host;
  int? port;
  String? dbName;

  bool get isComplete =>
      database != null &&
          username != null &&
          password != null &&
          host != null &&
          port != null &&
          dbName != null;
}