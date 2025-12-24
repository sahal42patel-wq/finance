import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finance_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    try {
      return await openDatabase(
        path,
        version: 5, // Increment to trigger upgrade
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      // Corruption Handling: If opening fails, delete the DB and recreate
      // We assume it's corruption if it fails to open
      await deleteDatabase(path);
      return await openDatabase(
        path,
        version: 5,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    // Amount is now TEXT because it's encrypted string
    const encryptedType = 'TEXT NOT NULL';

    // Users Table
    await db.execute('''
CREATE TABLE users (
  id $idType,
  email $textType,
  name $textType,
  password $textType
)
''');

    // Expenses Table
    await db.execute('''
CREATE TABLE expenses (
  id $idType,
  title $textType,
  amount $encryptedType, 
  date $textType,
  category $textType,
  user_id TEXT,
  receipt_path TEXT
)
''');

    // Goals Table
    await db.execute('''
CREATE TABLE goals (
  id $idType,
  title $textType,
  target_amount $encryptedType,
  saved_amount $encryptedType,
  target_date $textType,
  monthly_contribution $encryptedType,
  user_id TEXT
)
''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 5) {
      // Add receipt_path column if upgrading from older version
      // We are NOT wiping this time, just altering
      try {
        await db.execute('ALTER TABLE expenses ADD COLUMN receipt_path TEXT');
      } catch (e) {
        // Column might already exist if re-running or dev churn, ignore
      }
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
