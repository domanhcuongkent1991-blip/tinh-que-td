import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'history_repository.dart';

/// Repository lịch sử — mở 1 lần, dùng chung toàn app.
final historyRepositoryProvider = FutureProvider<HistoryRepository>((
  ref,
) async {
  final repo = await HistoryRepository.open();
  ref.onDispose(repo.close);
  return repo;
});

/// Số bản ghi mỗi trang lịch sử (S17: không nạp toàn bộ nhiều năm).
const int kLichSuMoiTrang = 50;

/// Danh sách lịch sử của một loại — chỉ TRANG ĐẦU (mới nhất trước),
/// đủ cho thẻ "gần nhất"; màn Lịch sử dùng [historyTrangFamily]
/// để tải thêm từng trang.
final historyListFamily = FutureProvider.family<List<HistoryEntry>, String>((
  ref,
  phanLoai,
) async {
  final repo = await ref.watch(historyRepositoryProvider.future);
  return repo.getTrang(phanLoai: phanLoai, offset: 0, limit: kLichSuMoiTrang);
});

/// Trạng thái phân trang lịch sử của một loại.
class TrangLichSu {
  const TrangLichSu({
    required this.entries,
    required this.tongSo,
    this.dangTaiThem = false,
    int? daNap,
  }) : daNap = daNap ?? entries.length;

  final List<HistoryEntry> entries;
  final int tongSo;
  final bool dangTaiThem;

  /// Số bản ghi đã nạp từ DB (offset trang kế) — khác
  /// entries.length sau khi xóa từng bản ghi: dùng entries.length
  /// làm offset sẽ nhảy mất 1 bản ghi chưa nạp.
  final int daNap;

  bool get conNua => daNap < tongSo;

  TrangLichSu copyWith({
    List<HistoryEntry>? entries,
    int? tongSo,
    bool? dangTaiThem,
    int? daNap,
  }) => TrangLichSu(
    entries: entries ?? this.entries,
    tongSo: tongSo ?? this.tongSo,
    dangTaiThem: dangTaiThem ?? this.dangTaiThem,
    daNap: daNap ?? this.daNap,
  );
}

/// Lịch sử phân trang: nạp trang đầu, [taiThem] nạp trang kế,
/// [xoaMot] xóa đúng một bản ghi (S16) không nạp lại toàn bộ.
class HistoryTrangController extends AsyncNotifier<TrangLichSu> {
  HistoryTrangController(this.phanLoai);

  final String phanLoai;

  @override
  Future<TrangLichSu> build() async {
    final repo = await ref.watch(historyRepositoryProvider.future);
    final tong = await repo.dem(phanLoai: phanLoai);
    final trang = await repo.getTrang(
      phanLoai: phanLoai,
      offset: 0,
      limit: kLichSuMoiTrang,
    );
    return TrangLichSu(entries: trang, tongSo: tong);
  }

  Future<void> taiThem() async {
    final hien = state.value;
    if (hien == null || !hien.conNua || hien.dangTaiThem) return;
    state = AsyncData(hien.copyWith(dangTaiThem: true));
    try {
      final repo = await ref.read(historyRepositoryProvider.future);
      final them = await repo.getTrang(
        phanLoai: phanLoai,
        offset: hien.daNap,
        limit: kLichSuMoiTrang,
      );
      final tong = await repo.dem(phanLoai: phanLoai);
      state = AsyncData(
        TrangLichSu(
          entries: [...hien.entries, ...them],
          tongSo: tong,
          daNap: hien.daNap + them.length,
        ),
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  /// Xóa đúng một bản ghi rồi gỡ khỏi danh sách đang hiện.
  Future<void> xoaMot(int id) async {
    final repo = await ref.read(historyRepositoryProvider.future);
    await repo.delete(id);
    final hien = state.value;
    if (hien != null) {
      state = AsyncData(
        hien.copyWith(
          entries: [
            for (final e in hien.entries)
              if (e.id != id) e,
          ],
          tongSo: hien.tongSo > 0 ? hien.tongSo - 1 : 0,
        ),
      );
    }
    ref.invalidate(historyListFamily(phanLoai));
  }
}

final historyTrangFamily =
    AsyncNotifierProvider.family<HistoryTrangController, TrangLichSu, String>(
      HistoryTrangController.new,
    );

/// Alias cho tab Kinh Dịch (chỉ quan tâm loại 'kinhdich').
final historyListProvider = historyListFamily('kinhdich');

/// Loại đang chọn ở màn Lịch sử.
class HistoryFilter extends Notifier<String> {
  @override
  String build() => 'kinhdich';

  void chon(String phanLoai) => state = phanLoai;
}

final historyFilterProvider = NotifierProvider<HistoryFilter, String>(
  HistoryFilter.new,
);
