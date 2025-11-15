import 'db_config.dart';
import 'package:mysql_client_plus/mysql_client_plus.dart';
import 'package:postgres/postgres.dart';

class DatabaseService {
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static final DatabaseService _instance = DatabaseService._internal();

  // MySQLConnection? _mysql;
  // PostgreSQLConnection? _pg;

  dynamic _connection;
  bool _initialized = false;



  Future<void> _connect() async {

    final config = DBConfig();

    if (!config.isComplete) {
      throw Exception("Database config is incomplete. Please initialize DBConfig.");
    }

    if (config.database == SupportedDatabase.mysql) {
      _connection = await MySQLConnection.createConnection(
        host: config.host!,
        port: config.port!,
        userName: config.username!,
        password: config.password!,
        databaseName: config.dbName!,
      );
      await _connection!.connect();
      print('✅ MySQL connected');
    } else if (config.database == SupportedDatabase.postgresql) {
      _connection = await Connection.open(
          settings: ConnectionSettings(sslMode :SslMode.disable),
        Endpoint(host:config.host!,
          port:config.port!,
          database:config.dbName!,
          username: config.username!,
          password: config.password!,)
      );
      print('✅ PostgreSQL connected');
    }

    _initialized = true;
  }

  Future<dynamic> execute(String query, {Map<String, dynamic>? params}) async {
    if (!_initialized || _connection == null ) await _connect();

    if (
    (
        _connection is Connection && !_connection!.isOpen) // PostgreSQL
        || (_connection is MySQLConnection && !_connection!.connected) // MySQL or MariaDB
    ) {
      throw Exception("Couldn't connect to database!");
    }

    final db = DBConfig().database;
    switch (db) {
      case SupportedDatabase.mysql:
        return _connection!.execute(query, params);
      case SupportedDatabase.postgresql:
        return _connection!.execute(query, parameters:params);
      case null:
        // TODO: Handle this case.
        throw UnimplementedError();
    }




    // if (db == SupportedDatabase.mysql) {
    //   if (_mysql == null || !_mysql!.connected) throw Exception("MySQL not connected");
    //   return _mysql!.execute(query, params);
    // } else if (db == SupportedDatabase.postgresql) {
    //   if (_pg == null || _pg!.isClosed) throw Exception("PostgreSQL not connected");
    //   return _pg!.query(query, substitutionValues: params);
    // }

    throw Exception("Unsupported database");
  }
}