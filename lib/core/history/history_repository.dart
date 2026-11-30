import 'dart:convert';

import 'package:sqflite/sqflite.dart'
    show
        Database,
        DatabaseFactory,
        OpenDatabaseOptions,
        getDatabasesPath,
        inMemoryDatabasePath,
        openDatabase;

import 'history_database.dart';

/// Một bản ghi lịch sử.
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.phanLoai,
    required this.ngayGio,
    required this.inputJson,
    required this.ketQuaJson,
    this.ghiChu,
  });

  final int id;

  /// Phân loại module: 'kinhdich' | 'tarot' | 'tuvi'.
  final String phanLoai;

  final DateTime ngayGio;
  final Map<String, dynamic> inputJson;
  final Map<String, dynamic> ketQuaJson;
  final String? ghiChu;
}

/// Lưu lịch sử gieo quẻ — SQLite.
///
/// Bảng `lich_su(id INTEGER PK AUTOINCREMENT, phan_loai TEXT, ngay_gio TEXT ISO8601,
/// input_json TEXT, ket_qua_json TEXT, ghi_chu TEXT)`.
class HistoryRepository {
  HistoryRepository._(this._db);

  final Database _db;

  /// Mở DB thật (Android) — đường dẫn chuẩn của sqflite.
  static Future<HistoryRepository> open({String? path}) async {
    final db = await openDatabase(
      path ?? '${await getDatabasesPath()}/tinhque.db',
      version: 1,
      onCreate: (db, _) => HistoryDatabase.createSchema(db),
    );
    return HistoryRepository._(db);
  }

  /// Mở DB in-memory — chỉ dùng cho test.
  ///
  /// [factory] do test truyền vào (`sqflite_common_ffi`) vì package đó là
  /// dev_dependency — `lib/` không được import nó.
  static Future<HistoryRepository> openInMemory({
    required DatabaseFactory factory,
  }) async {
    final db = await factory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => HistoryDatabase.createSchema(db),
      ),
    );
    return HistoryRepository._(db);
  }

  Future<void> close() => _db.close();

  /// Thêm 1 bản ghi — trả về id mới.
  Future<int> add({
    required String phanLoai,
    required DateTime ngayGio,
    required Map<String, dynamic> inputJson,
    required Map<String, dynamic> ketQuaJson,
    String? ghiChu,
  }) {
    return _db.insert('lich_su', {
      'phan_loai': phanLoai,
      'ngay_gio': ngayGio.toIso8601String(),
      'input_json': jsonEncode(inputJson),
      'ket_qua_json': jsonEncode(ketQuaJson),
      'ghi_chu': ghiChu,
    });
  }

  /// Lấy bản ghi — mới nhất trước. Lọc theo [phanLoai] và/hoặc giới hạn [limit].
  Future<List<HistoryEntry>> getAll({String? phanLoai, int? limit}) async {
    final rows = await _db.query(
      'lich_su',
      where: phanLoai == null ? null : 'phan_loai = ?',
      whereArgs: phanLoai == null ? null : [phanLoai],
      orderBy: 'ngay_gio DESC, id DESC',
      limit: limit,
    );
    return [for (final r in rows) _fromRow(r)];
  }

  /// Lấy 1 bản ghi theo id.
  Future<HistoryEntry?> getById(int id) async {
    final rows =
        await _db.query('lich_su', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  /// Ghi lại kết quả (dùng để lưu output AI sau khi gọi model).
  Future<void> updateKetQuaJson(int id, Map<String, dynamic> ketQuaJson) async {
    await _db.update(
      'lich_su',
      {'ket_qua_json': jsonEncode(ketQuaJson)},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Ghi chú cho 1 bản ghi.
  Future<void> updateGhiChu(int id, String? ghiChu) async {
    await _db.update('lich_su', {'ghi_chu': ghiChu},
        where: 'id = ?', whereArgs: [id]);
  }

  /// Xóa toàn bộ lịch sử.
  Future<void> deleteAll() => _db.delete('lich_su');

  /// Xóa 1 bản ghi.
  Future<void> delete(int id) =>
      _db.delete('lich_su', where: 'id = ?', whereArgs: [id]);

  HistoryEntry _fromRow(Map<String, Object?> r) => HistoryEntry(
        id: r['id']! as int,
        phanLoai: r['phan_loai']! as String,
        ngayGio: DateTime.parse(r['ngay_gio']! as String),
        inputJson: jsonDecode(r['input_json']! as String) as Map<String, dynamic>,
        ketQuaJson:
            jsonDecode(r['ket_qua_json']! as String) as Map<String, dynamic>,
        ghiChu: r['ghi_chu'] as String?,
      );
}
