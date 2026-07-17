import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../entity/trip.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('TripDatabase.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE TripData (
        Trip_ID INTEGER PRIMARY KEY AUTOINCREMENT,
        Trip_Name TEXT NOT NULL,
        Trip_No TEXT UNIQUE NOT NULL,
        Type TEXT NOT NULL,
        Price REAL NOT NULL
      )
    ''');

    for (int i = 1; i <= 10; i++) {
      final defaultTrip = HE180442Trip(
        tripName: 'Default Trip $i',
        tripNo: 'T1000$i',
        type: i % 2 == 0 ? 'Long' : 'Short',
        price: 10.0 + i,
      );
      await db.insert('TripData', defaultTrip.toMap());
    }
  }

  Future<HE180442Trip> create(HE180442Trip trip) async {
    final db = await instance.database;
    final id = await db.insert('TripData', trip.toMap());
    trip.tripID = id;
    return trip;
  }

  Future<List<HE180442Trip>> readAllTrips() async {
    final db = await instance.database;
    const orderBy = 'Price ASC';
    final result = await db.query('TripData', orderBy: orderBy);
    return result.map((json) => HE180442Trip.fromMap(json)).toList();
  }

  Future<int> update(HE180442Trip trip) async {
    final db = await instance.database;
    return db.update(
      'TripData',
      trip.toMap(),
      where: 'Trip_ID = ?',
      whereArgs: [trip.tripID],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'TripData',
      where: 'Trip_ID = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
