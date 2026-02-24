import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'emi_model.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  static const _dbName = 'emi_calculator.db';
  static const _dbVersion = 2;

  static const tableHistory = 'emi_history';

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
CREATE TABLE $tableHistory(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  purpose TEXT NOT NULL,
  principal REAL NOT NULL,
  annualRate REAL NOT NULL,
  tenureMonths INTEGER NOT NULL,
  emi REAL NOT NULL,
  totalInterest REAL NOT NULL,
  totalPayment REAL NOT NULL,
  createdAt INTEGER NOT NULL
)
''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE $tableHistory ADD COLUMN purpose TEXT NOT NULL DEFAULT 'Home Loan'",
          );
        }
      },
    );
  }

  Future<void> insertHistory(EmiModel model) async {
    try{
      final db = await database;
      db.insert(tableHistory, model.toMap());
      print("success  of insertion==>${model.annualRate}");
    }catch(e){
      print("error  of insertion==>${e}");
    }
  }

  Future<List<EmiModel>> getAllHistory() async {
    final db = await database;
    final rows = await db.query(tableHistory, orderBy: 'createdAt DESC');
    return rows.map((e) => EmiModel.fromMap(e)).toList();
  }

  Future<int> deleteHistory(int id) async {
    final db = await database;
    return db.delete(tableHistory, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearHistory() async {
    final db = await database;
    return db.delete(tableHistory);
  }
}