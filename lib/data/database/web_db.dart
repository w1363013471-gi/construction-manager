import 'dart:collection';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';

// Conditional import for web localStorage
import 'web_storage_stub.dart'
    if (dart.library.html) 'web_storage_html.dart';

/// Persistent in-memory database for web (sqflite doesn't support web natively).
/// Data is automatically persisted to localStorage and restored on creation.
class WebDb extends Database {
  final Map<String, List<Map<String, dynamic>>> _tables = {};

  WebDb() {
    _load();
  }

  // ── Persistence ──
  Future<void> _load() async {
    try {
      final json = WebStorage.load(DbStorageKey.key);
      if (json != null) {
        final decoded = jsonDecode(json) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          _tables[entry.key] =
              (entry.value as List).cast<Map<String, dynamic>>().map((e) {
            return Map<String, dynamic>.from(e);
          }).toList();
        }
      }
    } catch (_) {
      // Ignore load errors — start fresh
    }
  }

  void _save() {
    try {
      WebStorage.save(DbStorageKey.key, jsonEncode(_tables));
    } catch (_) {
      // Ignore save errors
    }
  }

  // ── Database core ──
  @override
  String get path => ':web:';
  @override
  bool get isOpen => true;
  @override
  Database get database => this;

  @override
  Future<void> close() async {}

  // ── DatabaseExecutor ──
  @override
  Future<List<Map<String, dynamic>>> query(String table,
      {bool? distinct,
      List<String>? columns,
      String? where,
      List<Object?>? whereArgs,
      String? groupBy,
      String? having,
      String? orderBy,
      int? limit,
      int? offset}) async {
    var rows = List<Map<String, dynamic>>.from(_getTable(table));
    if (where != null && whereArgs != null) {
      rows = _applyWhere(rows, where, whereArgs);
    }
    if (orderBy != null) rows = _applyOrderBy(rows, orderBy);
    if (offset != null) rows = rows.skip(offset).toList();
    if (limit != null) rows = rows.take(limit).toList();
    return rows;
  }

  @override
  Future<int> insert(String table, Map<String, dynamic> values,
      {String? nullColumnHack, ConflictAlgorithm? conflictAlgorithm}) async {
    _getTable(table).add(Map<String, dynamic>.from(values));
    _save();
    return 1;
  }

  @override
  Future<int> update(String table, Map<String, dynamic> values,
      {String? where, List<Object?>? whereArgs,
       ConflictAlgorithm? conflictAlgorithm}) async {
    final t = _getTable(table);
    var count = 0;
    for (var i = 0; i < t.length; i++) {
      if (where == null || _matchesWhere(t[i], where, whereArgs ?? [])) {
        t[i] = {...t[i], ...values};
        count++;
      }
    }
    if (count > 0) _save();
    return count;
  }

  @override
  Future<int> delete(String table,
      {String? where, List<Object?>? whereArgs}) async {
    if (where == null) {
      final count = _getTable(table).length;
      _tables[table] = [];
      _save();
      return count;
    }
    final t = _getTable(table);
    final count =
        t.where((r) => _matchesWhere(r, where!, whereArgs ?? [])).length;
    t.removeWhere((r) => _matchesWhere(r, where!, whereArgs ?? []));
    if (count > 0) _save();
    return count;
  }

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) async {
    if (sql.trim().toUpperCase().startsWith('CREATE TABLE')) {
      final parts = sql.trim().split(RegExp(r'\s+'));
      final name = parts[2];
      if (!_tables.containsKey(name)) {
        _tables[name] = [];
        _save();
      }
    }
  }

  @override
  Future<List<Map<String, dynamic>>> rawQuery(String sql,
      [List<Object?>? arguments]) async {
    final upper = sql.trim().toUpperCase();
    if (upper.contains('SUM(')) {
      final match =
          RegExp(r"SUM\((\w+)\)", caseSensitive: false).firstMatch(sql);
      final tableMatch =
          RegExp(r"FROM\s+(\w+)", caseSensitive: false).firstMatch(sql);
      if (match != null && tableMatch != null) {
        final col = match.group(1)!;
        final tbl = tableMatch.group(1)!;
        final rows = _getTable(tbl);
        var sum = 0.0;
        final resultCol = 'SUM($col)';
        for (final r in rows) {
          final v = r[col] ?? r[col.toLowerCase()];
          if (v is num) sum += v.toDouble();
        }
        return [{resultCol: sum}];
      }
    }
    return [];
  }

  @override
  Future<QueryCursor> queryCursor(String table,
      {bool? distinct,
      List<String>? columns,
      String? where,
      List<Object?>? whereArgs,
      String? groupBy,
      String? having,
      String? orderBy,
      int? limit,
      int? offset,
      int? bufferSize}) async {
    throw UnimplementedError();
  }

  @override
  Future<QueryCursor> rawQueryCursor(String sql, List<Object?>? arguments,
      {int? bufferSize}) async {
    throw UnimplementedError();
  }

  @override
  Future<int> rawInsert(String sql, [List<Object?>? arguments]) async =>
      throw UnimplementedError();

  @override
  Future<int> rawUpdate(String sql, [List<Object?>? arguments]) async => 0;

  @override
  Future<int> rawDelete(String sql, [List<Object?>? arguments]) async => 0;

  @override
  Batch batch() => WebBatch(_tables, _save);

  @override
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action,
      {bool? exclusive}) async {
    final result = await action(WebTransaction(this));
    _save();
    return result;
  }

  @override
  Future<T> readTransaction<T>(Future<T> Function(Transaction txn) action) async {
    return action(WebTransaction(this));
  }

  @override
  Future<T> devInvokeMethod<T>(String method, [dynamic arguments]) async =>
      throw UnimplementedError();

  @override
  Future<T> devInvokeSqlMethod<T>(String method, String sql,
          [dynamic arguments]) async =>
      throw UnimplementedError();

  // ── Helpers ──
  List<Map<String, dynamic>> _getTable(String name) =>
      _tables.putIfAbsent(name, () => []);

  bool _matchesWhere(
      Map<String, dynamic> row, String where, List<Object?> args) {
    var expr = where;
    for (var i = 0; i < args.length; i++) {
      expr = expr.replaceFirst('?', _quoteArg(args[i]));
    }
    for (final e in row.entries) {
      expr = expr.replaceAll(e.key, _quoteArg(e.value));
    }
    final parts = expr.split(RegExp(r'\s+AND\s+', caseSensitive: false));
    for (final part in parts) {
      final trimmed = part.trim();
      final likeMatch =
          RegExp(r"^'(.+)'\s+LIKE\s+'(.+)'$").firstMatch(trimmed);
      if (likeMatch != null) {
        final val = likeMatch.group(1)!;
        final pattern = likeMatch.group(2)!.replaceAll('%', '.*');
        if (!RegExp(pattern, caseSensitive: false).hasMatch(val)) return false;
        continue;
      }
      final eqMatch = RegExp(r"^'(.+)'\s*=\s*'(.+)'$").firstMatch(trimmed);
      if (eqMatch != null) {
        if (eqMatch.group(1) != eqMatch.group(2)) return false;
      }
    }
    return true;
  }

  String _quoteArg(Object? val) {
    if (val == null) return 'NULL';
    return "'$val'";
  }

  List<Map<String, dynamic>> _applyWhere(
      List<Map<String, dynamic>> rows, String where, List<Object?> args) {
    return rows.where((r) => _matchesWhere(r, where, args)).toList();
  }

  List<Map<String, dynamic>> _applyOrderBy(
      List<Map<String, dynamic>> rows, String orderBy) {
    final parts = orderBy.trim().split(RegExp(r'\s+'));
    final col = parts[0];
    final desc = parts.length > 1 && parts[1].toUpperCase() == 'DESC';
    rows.sort((a, b) {
      final av = a[col] ?? '';
      final bv = b[col] ?? '';
      final cmp =
          av is num && bv is num ? av.compareTo(bv) : '$av'.compareTo('$bv');
      return desc ? -cmp : cmp;
    });
    return rows;
  }
}

// ── Batch ──
class WebBatch implements Batch {
  final Map<String, List<Map<String, dynamic>>> _tables;
  final void Function() _onChange;
  final List<_BatchOp> _ops = [];

  WebBatch(this._tables, this._onChange);

  @override
  int get length => _ops.length;

  @override
  void insert(String table, Map<String, dynamic> values,
      {String? nullColumnHack, ConflictAlgorithm? conflictAlgorithm}) {
    _ops.add(_BatchOp('insert', table, values: values));
  }

  @override
  void execute(String sql, [List<Object?>? arguments]) {
    _ops.add(_BatchOp('execute', sql, args: arguments));
  }

  @override
  Future<List<Object?>> apply(
      {bool? noResult, bool? continueOnError}) async {
    for (final op in _ops) {
      if (op.type == 'insert') {
        (_tables[op.table] ??= []).add(Map<String, dynamic>.from(op.values!));
      }
    }
    _onChange();
    return [];
  }

  @override
  Future<List<Object?>> commit(
      {bool? exclusive,
      bool? noResult,
      bool? continuation,
      bool? continueOnError}) async {
    return apply(noResult: noResult);
  }

  @override
  void query(String table,
      {bool? distinct,
      List<String>? columns,
      String? where,
      List<Object?>? whereArgs,
      String? groupBy,
      String? having,
      String? orderBy,
      int? limit,
      int? offset}) {}
  @override
  void rawInsert(String sql, [List<Object?>? arguments]) {}
  @override
  void rawQuery(String sql, [List<Object?>? arguments]) {}
  @override
  void rawUpdate(String sql, [List<Object?>? arguments]) {}
  @override
  void rawDelete(String sql, [List<Object?>? arguments]) {}
  @override
  void update(String table, Map<String, dynamic> values,
      {String? where,
      List<Object?>? whereArgs,
      ConflictAlgorithm? conflictAlgorithm}) {}
  @override
  void delete(String table,
      {String? where, List<Object?>? whereArgs}) {}
}

class _BatchOp {
  final String type;
  final String table;
  final Map<String, dynamic>? values;
  final List<Object?>? args;
  _BatchOp(this.type, this.table, {this.values, this.args});
}

// ── Transaction ──
class WebTransaction implements Transaction {
  final WebDb _db;
  WebTransaction(this._db);

  @override
  Database get database => _db;

  @override
  Future<List<Map<String, dynamic>>> query(String table,
          {bool? distinct,
          List<String>? columns,
          String? where,
          List<Object?>? whereArgs,
          String? groupBy,
          String? having,
          String? orderBy,
          int? limit,
          int? offset}) =>
      _db.query(table,
          where: where,
          whereArgs: whereArgs,
          orderBy: orderBy,
          limit: limit,
          offset: offset);

  @override
  Future<int> insert(String table, Map<String, dynamic> values,
          {String? nullColumnHack,
          ConflictAlgorithm? conflictAlgorithm}) =>
      _db.insert(table, values);

  @override
  Future<int> update(String table, Map<String, dynamic> values,
          {String? where,
          List<Object?>? whereArgs,
          ConflictAlgorithm? conflictAlgorithm}) =>
      _db.update(table, values,
          where: where,
          whereArgs: whereArgs,
          conflictAlgorithm: conflictAlgorithm);

  @override
  Future<int> delete(String table,
          {String? where, List<Object?>? whereArgs}) =>
      _db.delete(table, where: where, whereArgs: whereArgs);

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) =>
      _db.execute(sql, arguments);

  @override
  Future<List<Map<String, dynamic>>> rawQuery(String sql,
          [List<Object?>? arguments]) =>
      _db.rawQuery(sql, arguments);

  @override
  Future<int> rawInsert(String sql, [List<Object?>? arguments]) =>
      _db.rawInsert(sql, arguments);
  @override
  Future<int> rawUpdate(String sql, [List<Object?>? arguments]) =>
      _db.rawUpdate(sql, arguments);
  @override
  Future<int> rawDelete(String sql, [List<Object?>? arguments]) =>
      _db.rawDelete(sql, arguments);
  @override
  Batch batch() => _db.batch();
  @override
  Future<QueryCursor> queryCursor(String table,
          {bool? distinct,
          List<String>? columns,
          String? where,
          List<Object?>? whereArgs,
          String? groupBy,
          String? having,
          String? orderBy,
          int? limit,
          int? offset,
          int? bufferSize}) =>
      _db.queryCursor(table);
  @override
  Future<QueryCursor> rawQueryCursor(String sql, List<Object?>? arguments,
          {int? bufferSize}) =>
      _db.rawQueryCursor(sql, arguments);
}

/// Storage key for the database JSON blob in localStorage
class DbStorageKey {
  static const String key = 'cm_db_v1';
}
