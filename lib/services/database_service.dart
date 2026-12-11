import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/agenda_item.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ajandam.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE agenda_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            note TEXT,
            dateKey TEXT NOT NULL,
            monthKey TEXT NOT NULL,
            timeText TEXT,
            scope TEXT NOT NULL,
            category TEXT NOT NULL,
            isCompleted INTEGER NOT NULL DEFAULT 0,
            hasReminder INTEGER NOT NULL DEFAULT 0,
            reminderMinutesBefore INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_agenda_date ON agenda_items(dateKey)',
        );
        await db.execute(
          'CREATE INDEX idx_agenda_month ON agenda_items(monthKey)',
        );
      },
    );
  }

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String _formatMonth(int year, int month) {
    return '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
  }

  Future<int> insertItem(AgendaItem item) async {
    final db = await database;
    return db.insert('agenda_items', item.toMap());
  }

  Future<int> updateItem(AgendaItem item) async {
    final db = await database;
    return db.update(
      'agenda_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await database;
    return db.delete(
      'agenda_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<AgendaItem>> getItemsByDate(DateTime date) async {
    final db = await database;
    final key = _formatDate(date);
    final rows = await db.query(
      'agenda_items',
      where: 'dateKey = ?',
      whereArgs: [key],
      orderBy: 'isCompleted ASC, CASE WHEN timeText IS NULL THEN 1 ELSE 0 END, timeText ASC, id DESC',
    );
    return rows.map(AgendaItem.fromMap).toList();
  }

  Future<List<AgendaItem>> getItemsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final startKey = _formatDate(start);
    final endKey = _formatDate(end);
    final rows = await db.query(
      'agenda_items',
      where: 'dateKey BETWEEN ? AND ?',
      whereArgs: [startKey, endKey],
      orderBy: 'dateKey ASC, isCompleted ASC, CASE WHEN timeText IS NULL THEN 1 ELSE 0 END, timeText ASC',
    );
    return rows.map(AgendaItem.fromMap).toList();
  }

  Future<List<AgendaItem>> getMonthlyGoals(int year, int month) async {
    final db = await database;
    final mKey = _formatMonth(year, month);
    final rows = await db.query(
      'agenda_items',
      where: 'monthKey = ? AND scope = ?',
      whereArgs: [mKey, PlanScope.monthly.name],
      orderBy: 'isCompleted ASC, id DESC',
    );
    return rows.map(AgendaItem.fromMap).toList();
  }

  Future<List<AgendaItem>> getItemsByMonth(int year, int month) async {
    final db = await database;
    final mKey = _formatMonth(year, month);
    final rows = await db.query(
      'agenda_items',
      where: 'monthKey = ?',
      whereArgs: [mKey],
      orderBy: 'dateKey ASC, timeText ASC',
    );
    return rows.map(AgendaItem.fromMap).toList();
  }
}