import 'package:sqflite/sqflite.dart' show Database;

/// Schema + khung nâng cấp bảng lịch sử — dùng chung mọi cách mở DB.
///
/// Phiên bản DB: 1 = bảng gốc; 2 = thêm cột `phien_ban` (phiên bản định
/// dạng dữ liệu của từng bản ghi, mặc định 1) làm nền cho lịch sử Tarot
/// sau này. Nâng cấp từng bước trong [migrate], không xóa dữ liệu cũ.
class HistoryDatabase {
  HistoryDatabase._();

  static const table = 'lich_su';

  /// Phiên bản DB hiện tại.
  static const dbVersion = 2;

  /// Phiên bản định dạng dữ liệu ghi cho bản ghi mới.
  static const phienBanDuLieu = 1;

  /// Tạo schema mới nhất cho DB mới.
  static Future<void> createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phan_loai TEXT NOT NULL,
        ngay_gio TEXT NOT NULL,
        input_json TEXT NOT NULL,
        ket_qua_json TEXT NOT NULL,
        ghi_chu TEXT,
        phien_ban INTEGER NOT NULL DEFAULT $phienBanDuLieu
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_lich_su_ngay_gio ON $table (ngay_gio DESC, id DESC)',
    );
  }

  /// Nâng cấp DB cũ từng bước, giữ nguyên bản ghi.
  static Future<void> migrate(Database db, int oldVersion, int newVersion) async {
    var v = oldVersion;
    if (v < 2 && newVersion >= 2) {
      await db.execute(
        'ALTER TABLE $table ADD COLUMN phien_ban '
        'INTEGER NOT NULL DEFAULT $phienBanDuLieu',
      );
      v = 2;
    }
    if (v != newVersion) {
      throw StateError('Không có đường nâng cấp lịch sử $oldVersion → $newVersion');
    }
  }
}
