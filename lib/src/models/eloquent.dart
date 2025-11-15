import 'package:mysql_client_plus/mysql_client_plus.dart';
import 'package:postgres/postgres.dart';

import '../../siterix_dart_frog_framework.dart';
import '../database/database_service.dart';

///
mixin Eloquent {
  ///
  static final DatabaseService db = DatabaseService();

  ///
  String get tableName;

  ///
  Map<String, dynamic> toJson();

  /// Model create function which calls insert function
  Future<bool> create() async {
    return insert(tableName, toJson());
  }

  /// insert function
  static Future<bool> insert(String table, Map<String, dynamic> data) async {
    final columns = data.keys.join(', ');
    final values = data.keys.map((k) => ':$k').join(', ');

    final query = 'INSERT INTO $table ($columns) VALUES ($values)';

    try {
      final result = await db.execute(query, params: data);

      switch(result){
        case IResultSet _: // MySQL or MariaDB
          return result.affectedRows.toInt() == 1;
        case Result _ : // PostgreSQL
          return result.affectedRows.toInt() == 1;
        default:
          return false;
      }


    } catch (e) {
      return false;
    }
  }

  String updateWhereClause() => 'id = ?';

  // static Eloquent updateFirst(String clause) {
  //   return this;
  // }

  /// Model update function which calls static update logic
  Future<bool> update() async {
    return updateRow(tableName, toJson(), updateWhereClause());
  }

  /// Static update function
  static Future<bool> updateRow(String table, Map<String, dynamic> data, String where) async {
    final sets = data.keys.map((k) => '$k = :$k').join(', ');
    final query = 'UPDATE $table SET $sets WHERE $where';

    try {
      final result = await db.execute(query, params: {'id': data['id']});

      switch(result){
        case IResultSet _: // MySQL or MariaDB
          return result.affectedRows.toInt() == 1;
        case Result _ : // PostgreSQL
          return result.affectedRows.toInt() == 1;
        default:
          return false;
      }

    } catch (e) {
      rethrow;
      return false;
    }
  }

  // // Static method to get user by ID
  // dynamic get(int id) {
  //   return 1;
  // }

  /// Instance method to start a query
  EloquentQuery where(String condition) {
    return EloquentQuery().where(condition, tableName);
  }

  /// Instance method to start a query
  EloquentQuery orderBy(List<String> orderByList,{String orderType = 'ASC'}) {
    return EloquentQuery().setTableName(tableName).orderBy(orderByList, orderType: orderType);
  }


  // Instance method to get all users
  static List<dynamic> getAll() {
    return [];
  }
}

class EloquentQuery {
  EloquentQuery({
    this.params,
    this.condition,
    this.tableName,
    this.conditions = const <String>[],
    this.orderByList = const <String>[],
    this.orderType,
  });

  static final DatabaseService db = DatabaseService();
  String? condition;
  List<String> conditions;
  String? tableName;
  Map<String, dynamic>? params;
  List<String> orderByList;
  String? orderType;

  ///
  EloquentQuery setTableName(String tableName) {
    this.tableName = tableName;
    return EloquentQuery(
      condition: condition,
      tableName: this.tableName,
      params: params,
      conditions: conditions,
      orderByList: orderByList,
      orderType: orderType,
    );
  }
  ///
  EloquentQuery where(String condition, String tableName) {
    this.condition = condition;
    this.tableName = tableName;
    return EloquentQuery(
      condition: this.condition,
      tableName: this.tableName,
      params: params,
      conditions: conditions,
      orderByList: orderByList,
      orderType: orderType,
    );
  }

  ///
  EloquentQuery andWhere(String condition) {
    conditions = [...conditions,condition];
    return EloquentQuery(
      condition: this.condition,
      tableName: tableName,
      params: params,
      conditions: conditions,
      orderByList: orderByList,
      orderType: orderType,
    );
  }

  ///
  EloquentQuery paramsData(Map<String, dynamic> params) {
    this.params = params;
    return EloquentQuery(
      condition: condition,
      tableName: tableName,
      params: this.params,
      conditions: conditions,
      orderByList: orderByList,
      orderType: orderType,
    );
  }

  ///
  EloquentQuery orderBy(List<String> orderByList,{String orderType = 'ASC'} ) {
    this.orderByList = orderByList;
    this.orderType = orderType;
    return EloquentQuery(
      condition: condition,
      tableName: tableName,
      params: params,
      conditions: conditions,
      orderByList: this.orderByList,
      orderType: this.orderType,
    );
  }

  // List<dynamic> get() {
  //   if (_condition == null) return Eloquent.getAll();
  //   return Eloquent.getAll().where((u) => true).toList();
  // }

  /// Model get function which calls read function
  Future<List<dynamic>> get() async {
    if (tableName == null) return [];
    // if (_condition == null) return Eloquent.getAll();
    return read(tableName!, condition,conditions,orderByList,orderType, params);
  }

  /// read function
  static Future<List<dynamic>> read(String table, String? condition,List<String> conditions,List<String> orderByList,String? orderType, Map<String, dynamic>? params) async {
    var rows = <dynamic>[];
    var query = 'SELECT * FROM $table ';
    if (condition?.isNotEmpty ?? false) query += 'WHERE $condition ';
    if(conditions.isNotEmpty){
      for(String condition in conditions){
        query += 'AND $condition ';
      }
    }
    if(orderByList.isNotEmpty){
      query += 'ORDER BY ${orderByList.join(',').toString()} ';
      if(orderType != null){
        query += '$orderType ';
      }
    }
    try {
      final result = await db.execute(query, params: params);

      switch(result){
        case IResultSet _: // MySQL or MariaDB
          if (result.numOfRows >= 1) {
            rows = result.rows.map((e) => e.assoc()).toList();
          }
          break;
        case Result _ : // PostgreSQL
          if (result.isNotEmpty) {
            rows = result.map((e) => e.toColumnMap()).toList();
          }
          break;
        default:
          break;
      }

    } catch (e) {
      return [];
    }
    return rows;
  }
}
