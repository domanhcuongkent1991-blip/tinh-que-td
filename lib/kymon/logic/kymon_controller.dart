/// Controller Kỳ Môn — `AsyncNotifier<KyMonBan?>` theo mẫu KinhdichController.
///
/// Mỗi lần lập bàn xong TỰ LƯU vào lịch sử (`phanLoai: 'kymon'`).
/// `ghiLuanGiaiAI` ghi output AI vào đúng bản ghi của lần lập gần nhất.
///
/// Hàm lập bàn được lấy qua [kyMonLapBanProvider] (mặc định là
/// `KyMonEngine.lap` — Chuyển Bàn – Sách Bổ). Controller không tự
/// tính bàn và không tạo AI client mới — AI dùng `AiService` +
/// settings AI nguyên vẹn ở tầng UI (mẫu Tarot).
library;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/core/history/history_provider.dart';

import '../model/kymon_model.dart';
import 'kymon_engine.dart';

/// Hàm lập bàn: input → bàn đã lập xong.
typedef KyMonLapBan = KyMonBan Function(KyMonInput input);

/// Nguồn hàm lập bàn — mặc định là engine thật (Chuyển Bàn – Sách Bổ).
///
/// Test override provider này bằng hàm giả lập bàn; production không
/// cần override.
final kyMonLapBanProvider = Provider<KyMonLapBan>(
  (ref) => (input) => KyMonEngine.lap(input),
);

/// State bàn Kỳ Môn hiện tại + tự lưu lịch sử.
class KyMonController extends AsyncNotifier<KyMonBan?> {
  /// Id bản ghi lịch sử của lần lập gần nhất — dùng để ghi output AI.
  int? _lastHistoryId;

  /// Id bản ghi lịch sử gần nhất (null nếu chưa lập bàn).
  int? get lastHistoryId => _lastHistoryId;

  /// Lượt lập đang chạy (chống bấm đúp: gọi lại trong lúc đang lập
  /// thì trả về cùng một Future, không lập bàn thứ hai).
  Future<KyMonBan>? _lapDangChay;

  @override
  Future<KyMonBan?> build() async => null; // chưa lập bàn trong phiên

  /// Lập bàn theo [input] rồi tự lưu lịch sử.
  Future<KyMonBan> lapBan(KyMonInput input) {
    final dangChay = _lapDangChay;
    if (dangChay != null) return dangChay;
    final fut = _lapBanThuc(input);
    _lapDangChay = fut;
    return fut.whenComplete(() {
      if (identical(_lapDangChay, fut)) _lapDangChay = null;
    });
  }

  Future<KyMonBan> _lapBanThuc(KyMonInput input) async {
    state = const AsyncLoading<KyMonBan?>();
    final lap = ref.read(kyMonLapBanProvider);
    final ban = lap(input);
    await _luuLichSu(ban);
    state = AsyncData(ban);
    return ban;
  }

  /// Mở lại bàn đã lưu (từ lịch sử) — KHÔNG tính lại.
  void xemLai(KyMonBan ban, {int? historyId}) {
    _lastHistoryId = historyId;
    state = AsyncData(ban);
  }

  /// Ghi diễn giải AI vào đúng bản ghi của lần lập gần nhất.
  ///
  /// Ném [StateError] nếu chưa có bản ghi hoặc bản ghi đã bị xóa —
  /// không đoán bản ghi khác và không nuốt lỗi (mẫu Tarot).
  Future<void> ghiLuanGiaiAI(String noiDung, String cauHoi) async {
    final id = _lastHistoryId;
    if (id == null) {
      throw StateError('Bàn này chưa có bản ghi lịch sử để lưu AI.');
    }
    final repo = await ref.read(historyRepositoryProvider.future);
    final e = await repo.getById(id);
    if (e == null) {
      throw StateError('Bản ghi lịch sử #$id không còn tồn tại.');
    }
    final json = Map<String, dynamic>.from(e.ketQuaJson)
      ..['luanGiaiAI'] = noiDung
      ..['cauHoi'] = cauHoi;
    await repo.updateKetQuaJson(id, json);
    ref.invalidate(historyListFamily('kymon'));
  }

  /// Xóa bàn hiện tại khỏi state (về màn nhập).
  void don() {
    _lastHistoryId = null;
    state = const AsyncData<KyMonBan?>(null);
  }

  /// Tự lưu lịch sử sau khi lập bàn.
  ///
  /// Lỗi ghi DB KHÔNG được làm hỏng cả lượt lập — nuốt lỗi, chỉ log.
  Future<void> _luuLichSu(KyMonBan ban) async {
    try {
      final repo = await ref.read(historyRepositoryProvider.future);
      _lastHistoryId = await repo.add(
        phanLoai: 'kymon',
        ngayGio: ban.input.thoiDiem,
        inputJson: ban.input.toJson(),
        ketQuaJson: ban.toJson(),
      );
      // Làm mới danh sách lịch sử Kỳ Môn.
      ref.invalidate(historyListFamily('kymon'));
    } catch (e) {
      _lastHistoryId = null;
      debugPrint('Lỗi lưu lịch sử Kỳ Môn (lập bàn vẫn thành công): $e');
    }
  }
}

final kyMonControllerProvider =
    AsyncNotifierProvider<KyMonController, KyMonBan?>(KyMonController.new);
