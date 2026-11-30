import 'package:sqflite/sqflite.dart' show Database;

/// Schema bảng lịch sử — dùng chung cho mọi cách mở DB (thật / in-memory).
class HistoryDatabase {
  HistoryDatabase._();

  static const table = 'lich_su';

  /// Tạo bảng `lich_su` — schema chốt ở plan Task 9.
  static Future<void> createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phan_loai TEXT NOT NULL,
        ngay_gio TEXT NOT NULL,
        input_json TEXT NOT NULL,
        ket_qua_json TEXT NOT NULL,
        ghi_chu TEXT
      )
    ''');
    // Truy vấn lịch sử luôn theo thời điểm giảm dần.
    await db.execute(
      'CREATE INDEX idx_lich_su_ngay_gio ON $table (ngay_gio DESC, id DESC)',
    );
  }
}
