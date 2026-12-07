import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/invoice.dart';

class InvoiceDb {
  InvoiceDb._();
  static final InvoiceDb instance = InvoiceDb._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final root = await getDatabasesPath();
    _database = await openDatabase(
      p.join(root, 'zghool_invoices.db'),
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE invoices (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          carType TEXT NOT NULL, carModel TEXT NOT NULL, carYear INTEGER NOT NULL,
          clientName TEXT NOT NULL, invoiceDateTime TEXT NOT NULL,
          clientEmail TEXT NOT NULL, customerPhone TEXT NOT NULL,
          plateNumber TEXT NOT NULL, taxPercent REAL NOT NULL,
          parts TEXT NOT NULL, laborPrice REAL NOT NULL, createdAt TEXT NOT NULL
        )
      '''),
    );
    return _database!;
  }

  Future<List<Invoice>> all() async {
    final db = await database;
    final rows = await db.query('invoices', orderBy: 'createdAt DESC, id DESC');
    return rows.map(Invoice.fromMap).toList();
  }

  Future<int> insert(Invoice invoice) async =>
      (await database).insert('invoices', invoice.toMap());

  Future<void> update(Invoice invoice) async {
    await (await database).update('invoices', invoice.toMap(), where: 'id = ?', whereArgs: [invoice.id]);
  }

  Future<void> delete(int id) async {
    await (await database).delete('invoices', where: 'id = ?', whereArgs: [id]);
  }
}
