import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/kinhdich/kinhdich_controller.dart';
import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/ket_qua_page.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tarot/model/tarot_history.dart';
import 'package:tinhque/tarot/pages/tarot_history_detail_page.dart';
import 'package:tinhque/tuvi/pages/la_so_page.dart';

import 'package:tinhque/kymon/pages/widgets/ky_mon_history_card.dart';

import 'history_provider.dart';
import 'history_repository.dart';

const _loaiLichSu = <String, String>{
  'kinhdich': 'Kinh Dịch',
  'tarot': 'Tarot',
  'tuvi': 'Tử Vi',
  'kymon': 'Kỳ Môn',
};

/// Tab Lịch sử — danh sách lượt gieo đã lưu, mới nhất trước.
class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final phanLoai = ref.watch(historyFilterProvider);
    final listAsync = ref.watch(historyTrangFamily(phanLoai));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Xóa lịch sử mục đang xem',
            onPressed: () => _xoaTat(context, ref, phanLoai),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final entry in _loaiLichSu.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: phanLoai == entry.key,
                    onSelected: (_) => ref
                        .read(historyFilterProvider.notifier)
                        .chon(entry.key),
                  ),
              ],
            ),
          ),
          Expanded(
            child: listAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Không đọc được lịch sử:\n$e',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ),
              data: (trang) => trang.entries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          switch (phanLoai) {
                            'kinhdich' => 'Chưa có lượt gieo nào.\nGieo quẻ xong sẽ tự lưu ở đây.',
                            'tarot' => 'Chưa có lượt rút nào.\nRút và lật bài xong sẽ tự lưu ở đây.',
                            'kymon' => 'Chưa có bàn nào.\nLập bàn Kỳ Môn xong sẽ tự lưu ở đây.',
                            _ => 'Chưa có bản ghi nào ở mục này.',
                          },
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        if (trang.entries.any((e) => e.hong))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: Text(
                              'Có ${trang.entries.where((e) => e.hong).length} '
                              'bản ghi hỏng không đọc được.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount:
                                trang.entries.length + (trang.conNua ? 1 : 0),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, i) {
                              if (i >= trang.entries.length) {
                                return Center(
                                  child: trang.dangTaiThem
                                      ? const Padding(
                                          padding: EdgeInsets.all(12),
                                          child: CircularProgressIndicator(),
                                        )
                                      : OutlinedButton(
                                          onPressed: () => ref
                                              .read(
                                                historyTrangFamily(phanLoai)
                                                    .notifier,
                                              )
                                              .taiThem(),
                                          child: Text(
                                            'Tải thêm (còn '
                                            '${trang.tongSo - trang.entries.length} '
                                            'bản ghi)',
                                          ),
                                        ),
                                );
                              }
                              final entry = trang.entries[i];
                              if (entry.hong) {
                                return _BanGhiHongCard(entry: entry);
                              }
                              final the = switch (entry.phanLoai) {
                                'tuvi' => _TuViCard(entry: entry),
                                'tarot' => _TarotCard(entry: entry),
                                // Mở lại bàn đã lưu, KHÔNG tính lại.
                                'kymon' => KyMonHistoryCard(entry: entry),
                                _ => _HistoryCard(entry: entry),
                              };
                              // Xóa từng bản ghi thường (S16) — có xác nhận.
                              return Row(
                                children: [
                                  Expanded(child: the),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    tooltip: 'Xóa bản ghi này',
                                    onPressed: () =>
                                        _xoaMot(context, ref, phanLoai, entry),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Xóa đúng một bản ghi (S16) sau khi xác nhận.
  Future<void> _xoaMot(
    BuildContext context,
    WidgetRef ref,
    String phanLoai,
    HistoryEntry entry,
  ) async {
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa bản ghi này?'),
        content: const Text(
          'Bản ghi sẽ bị xóa và không thể khôi phục. '
          'Các bản ghi khác không bị ảnh hưởng.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (xacNhan != true) return;
    await ref.read(historyTrangFamily(phanLoai).notifier).xoaMot(entry.id);
  }

  Future<void> _xoaTat(
    BuildContext context,
    WidgetRef ref,
    String phanLoai,
  ) async {
    final repo0 = await ref.read(historyRepositoryProvider.future);
    final soBanGhi = await repo0.dem(phanLoai: phanLoai);
    if (!context.mounted) return;
    final tenMuc = _loaiLichSu[phanLoai] ?? phanLoai;
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xóa lịch sử $tenMuc?'),
        content: Text(
          '$soBanGhi bản ghi $tenMuc sẽ bị xóa và không thể khôi phục. '
          'Các mục khác không bị ảnh hưởng.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (xacNhan != true) return;
    final repo = await ref.read(historyRepositoryProvider.future);
    await repo.deleteAll(phanLoai: phanLoai);
    ref.invalidate(historyListFamily);
    ref.invalidate(historyTrangFamily);
  }
}

/// Thẻ bản ghi hỏng — hiện lỗi, cho xóa đúng bản ghi đó.
class _BanGhiHongCard extends ConsumerWidget {
  const _BanGhiHongCard({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Bản ghi #${entry.id} không đọc được: ${entry.loiDoc}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Xóa bản ghi hỏng',
              onPressed: () async {
                final repo = await ref.read(historyRepositoryProvider.future);
                await repo.delete(entry.id);
                ref.invalidate(historyListFamily);
                ref.invalidate(historyTrangFamily);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 1 dòng lịch sử — tên quẻ + chế độ + thời điểm.
class _HistoryCard extends ConsumerWidget {
  const _HistoryCard({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final allAsync = ref.watch(queAllProvider);

    return allAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      error: (e, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Lỗi nạp dữ liệu quẻ: $e',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
      ),
      data: (all64) {
        final ketQua = _rehydrate(entry, all64);
        if (ketQua == null) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Bản ghi không đọc được (thiếu dữ liệu quẻ).',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          );
        }
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.push(
              context,
              KetQuaPage.route(ketQua, historyId: entry.id),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ketQua.queGoc.ten,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Hào ${ketQua.haoDong} động → ${ketQua.queBien.ten}',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_dinhDang(ketQua.thoiDiem)} • '
                          '${ketQua.cheDo == 'maiHoa' ? 'Mai Hoa theo giờ' : '2 số tùy hứng'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Rehydrate từ JSON — trả null nếu bản ghi hỏng (không làm crash app).
  KetQuaGieo? _rehydrate(HistoryEntry entry, List<Que> all64) {
    try {
      return KetQuaGieo.fromJson(entry.ketQuaJson, all64);
    } catch (_) {
      return null;
    }
  }

  String _dinhDang(DateTime d) =>
      '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
}

/// 1 dòng lịch sử Tử Vi — mở lại lá số đã lưu.
class _TuViCard extends StatefulWidget {
  const _TuViCard({required this.entry});

  final HistoryEntry entry;

  @override
  State<_TuViCard> createState() => _TuViCardState();
}

class _TuViCardState extends State<_TuViCard> {
  // Lập lá một lần khi thẻ sinh ra, không tính lại engine trong
  // build mỗi lần cuộn danh sách dài (S17).
  late final (TuViInput, TuViChart)? _tuVi = _rehydrate();

  HistoryEntry get entry => widget.entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tuVi = _tuVi;
    if (tuVi == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Bản ghi không đọc được (lạ dữ liệu lá số).',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
      );
    }
    final input = tuVi.$1;
    final chart = tuVi.$2;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => LaSoPage(initialInput: input)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      input.hoTen.isEmpty ? 'Lá số Tử Vi' : input.hoTen,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Mệnh ${chart.napAmBanMenh} • ${chart.tenCuc}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_dinhDang(entry.ngayGio)} • '
                      'Năm xem ${input.namXem}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Rehydrate input + lập lại lá — trả null nếu bản ghi hỏng.
  (TuViInput, TuViChart)? _rehydrate() {
    try {
      final input = TuViInput.fromJson(entry.inputJson);
      return (input, TuViEngine.lap(input));
    } catch (_) {
      return null;
    }
  }

  String _dinhDang(DateTime d) =>
      '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
}

/// 1 dòng lịch sử Tarot — mở lại lượt rút đã lưu.
class _TarotCard extends StatelessWidget {
  const _TarotCard({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    LuotRutTarot? luot;
    try {
      luot = LuotRutTarot.fromHistory(
        ngayGio: entry.ngayGio,
        inputJson: entry.inputJson,
        ketQuaJson: entry.ketQuaJson,
      );
    } catch (_) {
      luot = null;
    }
    if (luot == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Bản ghi không đọc được (lạ dữ liệu lượt rút Tarot).',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
      );
    }
    final l = luot;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, TarotHistoryDetailPage.route(l)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l.tenTrai} · ${l.las.length} lá',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.las.map((x) => x.ten).join(' · '),
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_dinhDang(entry.ngayGio)} • '
                      '${l.deckTen.isEmpty ? l.deckId : l.deckTen}'
                      '${l.cauHoi == null || l.cauHoi!.isEmpty ? '' : ' • ${l.cauHoi}'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _dinhDang(DateTime d) =>
      '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
}
