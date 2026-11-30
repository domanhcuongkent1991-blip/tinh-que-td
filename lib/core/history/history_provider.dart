import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'history_repository.dart';

/// Repository lịch sử — mở 1 lần, dùng chung toàn app.
final historyRepositoryProvider = FutureProvider<HistoryRepository>((ref) async {
  final repo = await HistoryRepository.open();
  ref.onDispose(repo.close);
  return repo;
});

/// Danh sách lịch sử gieo quẻ (mới nhất trước) — refresh được.
final historyListProvider = FutureProvider<List<HistoryEntry>>((ref) async {
  final repo = await ref.watch(historyRepositoryProvider.future);
  return repo.getAll(phanLoai: 'kinhdich');
});
