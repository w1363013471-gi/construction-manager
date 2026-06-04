import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'database_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, DatabaseConstants.dbName);
    return await openDatabase(
      path,
      version: DatabaseConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // ── Projects ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableProjects} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colCommunityName} TEXT NOT NULL,
        ${DatabaseConstants.colBuildingNumber} TEXT NOT NULL DEFAULT '',
        ${DatabaseConstants.colUnitNumber} TEXT DEFAULT '',
        ${DatabaseConstants.colRoomNumber} TEXT NOT NULL DEFAULT '',
        ${DatabaseConstants.colOwnerName} TEXT NOT NULL DEFAULT '',
        ${DatabaseConstants.colOwnerPhone} TEXT DEFAULT '',
        ${DatabaseConstants.colBuildingArea} REAL,
        ${DatabaseConstants.colInteriorArea} REAL,
        ${DatabaseConstants.colStartDate} TEXT,
        ${DatabaseConstants.colExpectedEndDate} TEXT,
        ${DatabaseConstants.colActualEndDate} TEXT,
        ${DatabaseConstants.colStatus} TEXT NOT NULL DEFAULT 'pending',
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL
      )
    ''');

    // ── Workers ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableWorkers} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colName} TEXT NOT NULL,
        ${DatabaseConstants.colPhone} TEXT,
        ${DatabaseConstants.colBankAccount} TEXT,
        ${DatabaseConstants.colTrade} TEXT NOT NULL DEFAULT 'other',
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL
      )
    ''');

    // ── Work Reports ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableWorkReports} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colProjectId} TEXT NOT NULL,
        ${DatabaseConstants.colWorkerId} TEXT NOT NULL,
        ${DatabaseConstants.colTrade} TEXT NOT NULL,
        ${DatabaseConstants.colReportDate} TEXT NOT NULL,
        ${DatabaseConstants.colDescription} TEXT NOT NULL DEFAULT '',
        ${DatabaseConstants.colAmount} REAL NOT NULL DEFAULT 0,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colPhotos} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colProjectId}) REFERENCES ${DatabaseConstants.tableProjects}(${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colWorkerId}) REFERENCES ${DatabaseConstants.tableWorkers}(${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // ── Progress Nodes ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableProgressNodes} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colProjectId} TEXT NOT NULL,
        ${DatabaseConstants.colNodeType} TEXT NOT NULL,
        ${DatabaseConstants.colSortOrder} INTEGER NOT NULL DEFAULT 0,
        ${DatabaseConstants.colStartedAt} TEXT,
        ${DatabaseConstants.colCompletedAt} TEXT,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colPhotos} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colProjectId}) REFERENCES ${DatabaseConstants.tableProjects}(${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // ── Toilet Distances ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableToiletDistances} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colProjectId} TEXT NOT NULL,
        ${DatabaseConstants.colBathroomName} TEXT NOT NULL,
        ${DatabaseConstants.colDistance} REAL,
        ${DatabaseConstants.colPhotos} TEXT,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colProjectId}) REFERENCES ${DatabaseConstants.tableProjects}(${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // ── Material Orders ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableMaterialOrders} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colProjectId} TEXT NOT NULL,
        ${DatabaseConstants.colCategory} TEXT NOT NULL DEFAULT 'other',
        ${DatabaseConstants.colMaterialName} TEXT NOT NULL,
        ${DatabaseConstants.colSpecification} TEXT,
        ${DatabaseConstants.colDimensions} TEXT,
        ${DatabaseConstants.colQuantity} REAL,
        ${DatabaseConstants.colSupplier} TEXT,
        ${DatabaseConstants.colSupplierPhone} TEXT,
        ${DatabaseConstants.colOrderDate} TEXT,
        ${DatabaseConstants.colArrivalDate} TEXT,
        ${DatabaseConstants.colInstallDate} TEXT,
        ${DatabaseConstants.colStatus} TEXT NOT NULL DEFAULT 'pendingMeasure',
        ${DatabaseConstants.colPhotos} TEXT,
        ${DatabaseConstants.colAttachments} TEXT,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colProjectId}) REFERENCES ${DatabaseConstants.tableProjects}(${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // ── Bathroom Fixtures ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableBathroomFixtures} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colProjectId} TEXT NOT NULL,
        ${DatabaseConstants.colFixtureType} TEXT NOT NULL,
        ${DatabaseConstants.colBrand} TEXT,
        ${DatabaseConstants.colModel} TEXT,
        ${DatabaseConstants.colQuantity} INTEGER NOT NULL DEFAULT 1,
        ${DatabaseConstants.colInstallStatus} TEXT,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colProjectId}) REFERENCES ${DatabaseConstants.tableProjects}(${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // ── Photos ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tablePhotos} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colProjectId} TEXT NOT NULL,
        ${DatabaseConstants.colCategory} TEXT NOT NULL,
        ${DatabaseConstants.colLocalPath} TEXT NOT NULL,
        ${DatabaseConstants.colThumbnailPath} TEXT,
        ${DatabaseConstants.colTakenAt} TEXT,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colProjectId}) REFERENCES ${DatabaseConstants.tableProjects}(${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // ── Expenses ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableExpenses} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colProjectId} TEXT NOT NULL,
        ${DatabaseConstants.colCategory} TEXT NOT NULL DEFAULT 'other',
        ${DatabaseConstants.colDescription} TEXT NOT NULL DEFAULT '',
        ${DatabaseConstants.colAmount} REAL NOT NULL DEFAULT 0,
        ${DatabaseConstants.colExpenseDate} TEXT NOT NULL,
        ${DatabaseConstants.colNotes} TEXT,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colProjectId}) REFERENCES ${DatabaseConstants.tableProjects}(${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // ── Todos ──
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableTodos} (
        ${DatabaseConstants.colId} TEXT PRIMARY KEY,
        ${DatabaseConstants.colProjectId} TEXT,
        ${DatabaseConstants.colTitle} TEXT NOT NULL,
        ${DatabaseConstants.colContent} TEXT,
        ${DatabaseConstants.colDueDate} TEXT,
        ${DatabaseConstants.colPriority} INTEGER NOT NULL DEFAULT 1,
        ${DatabaseConstants.colIsCompleted} INTEGER NOT NULL DEFAULT 0,
        ${DatabaseConstants.colCreatedAt} TEXT NOT NULL,
        ${DatabaseConstants.colUpdatedAt} TEXT NOT NULL,
        FOREIGN KEY (${DatabaseConstants.colProjectId}) REFERENCES ${DatabaseConstants.tableProjects}(${DatabaseConstants.colId}) ON DELETE SET NULL
      )
    ''');

    // ── Default progress nodes for new projects ──
    // These are inserted when a project is created via the repository layer
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
