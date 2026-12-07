import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'history_repository.dart';

/// Repository lịch sử — mở 1 lần, dùng chung toàn app.
final historyRepositoryProvider = FutureProvider<HistoryRepository>((ref) async {
  final repo = await HistoryRepository.open();
  ref.onDispose(repo.close);
  return repo;
});

/// Danh sách lịch sử của một loại ('kinhdich' | 'tuvi' | ...) — mới nhất trước.
final historyListFamily =
    FutureProvider.family<List<HistoryEntry>, String>((ref, phanLoai) async {
  final repo = await ref.watch(historyRepositoryProvider.future);
  return repo.getAll(phanLoai: phanLoai);
});

/// Alias cho tab Kinh Dịch (chỉ quan tâm loại 'kinhdich').
final historyListProvider = historyListFamily('kinhdich');

/// Loại đang chọn ở màn Lịch sử.
class HistoryFilter extends Notifier<String> {
  @override
  String build() => 'kinhdich';

  void chon(String phanLoai) => state = phanLoai;
}

final historyFilterProvider =
    NotifierProvider<HistoryFilter, String>(HistoryFilter.new);
