import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  static Database? _database;

  Future<Database> get db async {
    if (_database != null) return _database!;
    _database = await initDb();
    return _database!;
  }

  initDb() async {
    // 1. Definisikan query SQL untuk kedua tabel
    String sqlUsers = 'CREATE TABLE users (id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT, password TEXT)';
    String sqlCatatan = 'CREATE TABLE catatan (id INTEGER PRIMARY KEY AUTOINCREMENT, nominal TEXT NOT NULL, kategori TEXT NOT NULL)';
    
    String path = join(await getDatabasesPath(), 'user_data.db');
    
    return await openDatabase(
      path, 
      version: 1, 
      onCreate: (db, version) async { 
        // 2. Eksekusi pembuatan kedua tabel saat database pertama kali dibuat
        await db.execute(sqlUsers);
        await db.execute(sqlCatatan);
      },
    );
  }

  // ==========================================
  // FUNGSI BAWAAN KAMU (TABEL USERS)
  // ==========================================

  // Fungsi Menyimpan Data ke Database (register)
  Future<int> register(String username, String password) async {
    var dbClient = await db;
    return await dbClient.insert('users', {'username': username, 'password': password});
  }

  // Fungsi Membaca Data/Select dari Database dan Mencocokan (login) 
  Future<bool> checkLogin(String username, String password) async {
  var dbClient = await db;

  var result = await dbClient.rawQuery(
    'SELECT * FROM users WHERE username = ? AND password = ?',
    [username, password],
  );

  return result.isNotEmpty;
}

  // ==========================================
  // FUNGSI TAMBAHAN BARU (TABEL CATATAN)
  // ==========================================

  // 1. Ambil semua data catatan keuangan
  Future<List<Map<String, dynamic>>> getCatatan() async {
    var dbClient = await db;
    return await dbClient.query('catatan', orderBy: 'id DESC');
  }

  // 2. Tambah catatan baru
  Future<int> insertCatatan(String nominal, String kategori) async {
    var dbClient = await db;
    return await dbClient.insert('catatan', {
      'nominal': nominal,
      'kategori': kategori,
    });
  }

  // 3. Edit catatan keuangan
  Future<int> updateCatatan(int id, String nominal, String kategori) async {
    var dbClient = await db;
    return await dbClient.update(
      'catatan',
      {'nominal': nominal, 'kategori': kategori},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 4. Hapus catatan keuangan
  Future<int> deleteCatatan(int id) async {
    var dbClient = await db;
    return await dbClient.delete(
      'catatan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}