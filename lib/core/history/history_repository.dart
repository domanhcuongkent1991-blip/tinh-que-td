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
    this.phienBan = HistoryDatabase.phienBanDuLieu,
    this.loiDoc,
  });

  final int id;

  /// Phân loại module: 'kinhdich' | 'tarot' | 'tuvi' | 'kymon'.
  final String phanLoai;

  final DateTime ngayGio;
  final Map<String, dynamic> inputJson;
  final Map<String, dynamic> ketQuaJson;
  final String? ghiChu;

  /// Phiên bản định dạng dữ liệu của bản ghi.
  final int phienBan;

  /// Lỗi đọc bản ghi (JSON hỏng/sai kiểu) — null nếu đọc được.
  /// Bản ghi hỏng vẫn hiện thẻ lỗi để người dùng xem/xóa, không sập danh sách.
  final String? loiDoc;

  bool get hong => loiDoc != null;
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
      version: HistoryDatabase.dbVersion,
      onCreate: (db, _) => HistoryDatabase.createSchema(db),
      onUpgrade: HistoryDatabase.migrate,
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
    return openWithFactory(path: inMemoryDatabasePath, factory: factory);
  }

  /// Mở DB tại [path] bằng [factory] cho sẵn — test nâng cấp DB cũ.
  static Future<HistoryRepository> openWithFactory({
    required String path,
    required DatabaseFactory factory,
  }) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: HistoryDatabase.dbVersion,
        onCreate: (db, _) => HistoryDatabase.createSchema(db),
        onUpgrade: HistoryDatabase.migrate,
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
      'phien_ban': HistoryDatabase.phienBanDuLieu,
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
    final rows = await _db.query(
      'lich_su',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  /// Ghi lại kết quả (dùng để lưu output AI sau khi gọi model).
  /// Trả số dòng đã cập nhật — 0 nghĩa là bản ghi đã bị xóa giữa
  /// chừng; nơi gọi PHẢI kiểm và báo lỗi, không tưởng đã lưu (S14).
  Future<int> updateKetQuaJson(int id, Map<String, dynamic> ketQuaJson) {
    return _db.update(
      'lich_su',
      {'ket_qua_json': jsonEncode(ketQuaJson)},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Đếm bản ghi (lọc theo [phanLoai] nếu có) — cho phân trang lịch sử.
  Future<int> dem({String? phanLoai}) async {
    final rows = await _db.rawQuery(
      phanLoai == null
          ? 'SELECT COUNT(*) AS n FROM lich_su'
          : 'SELECT COUNT(*) AS n FROM lich_su WHERE phan_loai = ?',
      phanLoai == null ? null : [phanLoai],
    );
    return (rows.first['n'] as num?)?.toInt() ?? 0;
  }

  /// Một trang lịch sử (mới nhất trước) — không nạp toàn bộ JSON
  /// của nhiều năm mỗi lần mở màn Lịch sử (S17).
  Future<List<HistoryEntry>> getTrang({
    String? phanLoai,
    required int offset,
    required int limit,
  }) async {
    final rows = await _db.query(
      'lich_su',
      where: phanLoai == null ? null : 'phan_loai = ?',
      whereArgs: phanLoai == null ? null : [phanLoai],
      orderBy: 'ngay_gio DESC, id DESC',
      limit: limit,
      offset: offset,
    );
    return [for (final r in rows) _fromRow(r)];
  }

  /// Ghi chú cho 1 bản ghi.
  Future<void> updateGhiChu(int id, String? ghiChu) async {
    await _db.update(
      'lich_su',
      {'ghi_chu': ghiChu},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Xóa lịch sử — chỉ đúng [phanLoai] nếu có, toàn bộ nếu null.
  Future<void> deleteAll({String? phanLoai}) => _db.delete(
    'lich_su',
    where: phanLoai == null ? null : 'phan_loai = ?',
    whereArgs: phanLoai == null ? null : [phanLoai],
  );

  /// Xóa 1 bản ghi.
  Future<void> delete(int id) =>
      _db.delete('lich_su', where: 'id = ?', whereArgs: [id]);

  HistoryEntry _fromRow(Map<String, Object?> r) {
    final loi = <String>[];
    Map<String, dynamic> docJson(String cot) {
      try {
        final v = jsonDecode(r[cot]! as String);
        if (v is Map<String, dynamic>) return v;
        loi.add('$cot không phải đối tượng JSON');
      } catch (e) {
        loi.add('$cot hỏng: $e');
      }
      return const {};
    }

    DateTime ngayGio;
    try {
      ngayGio = DateTime.parse(r['ngay_gio']! as String);
    } catch (e) {
      loi.add('ngay_gio hỏng: $e');
      ngayGio = DateTime.fromMillisecondsSinceEpoch(0);
    }
    return HistoryEntry(
      id: (r['id'] as num?)?.toInt() ?? 0,
      phanLoai: r['phan_loai'] as String? ?? '',
      ngayGio: ngayGio,
      inputJson: docJson('input_json'),
      ketQuaJson: docJson('ket_qua_json'),
      ghiChu: r['ghi_chu'] as String?,
      phienBan:
          (r['phien_ban'] as num?)?.toInt() ?? HistoryDatabase.phienBanDuLieu,
      loiDoc: loi.isEmpty ? null : loi.join('; '),
    );
  }
}
