import 'package:sqflite/sqflite.dart';
import 'package:starshot/data/db/app_database.dart';
import 'package:starshot/data/models/user.dart';

class UserDao {
  Future<Database> get _db async => AppDatabase.instance.database;

  Future<int> insertUser(UserModel u) async {
    final db = await _db;
    return db.insert('users', u.toMap());
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await _db;
    final res = await db.query('users', where: 'id=?', whereArgs: [id], limit: 1);
    if (res.isEmpty) return null;
    return UserModel.fromMap(res.first);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await _db;
    final res = await db.query('users', where: 'email=?', whereArgs: [email], limit: 1);
    if (res.isEmpty) return null;
    return UserModel.fromMap(res.first);
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await _db;
    final res = await db.query('users', orderBy: 'fecha_registro DESC');
    return res.map((e) => UserModel.fromMap(e)).toList();
  }

  Future<int> countAdmins() async {
    final db = await _db;
    final res = await db.rawQuery(
      "SELECT COUNT(*) as total FROM users WHERE rol = ?",
      ["admin"],
    );
    final v = res.isNotEmpty ? res.first["total"] : 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  Future<int> updateUser(UserModel u) async {
    final db = await _db;
    return db.update('users', u.toMap(), where: 'id=?', whereArgs: [u.id]);
  }

  Future<int> deleteUser(int id) async {
    final db = await _db;
    return db.delete('users', where: 'id=?', whereArgs: [id]);
  }
}

