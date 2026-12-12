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

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';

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
    final phanLoai = ref.watch(historyFilterProvider);
    final listAsync = ref.watch(historyTrangFamily(phanLoai));
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RootHeader(
              title: 'Lịch sử',
              subtitle: 'Kinh Dịch · Tarot · Tử Vi · Kỳ Môn',
              onBack: Navigator.canPop(context)
                  ? () => Navigator.maybePop(context)
                  : null,
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined),
                  tooltip: 'Xóa lịch sử mục đang xem',
                  onPressed: () => _xoaTat(context, ref, phanLoai),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(le, 2, le, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in _loaiLichSu.entries)
                      ChoiceChip(
                        label: Text(entry.value),
                        labelStyle: const TextStyle(
                          fontFamily: AppTheme.bodyFont,
                          fontSize: 15,
                          height: 22 / 15,
                          fontWeight: FontWeight.w600,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        selected: phanLoai == entry.key,
                        onSelected: (_) => ref
                            .read(historyFilterProvider.notifier)
                            .chon(entry.key),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: listAsync.when(
                loading: () => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 14),
                      Text(
                        'Đang nạp lịch sử…',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                error: (e, _) => SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(le, 8, le, 24),
                  child: EmptyPaperState(
                    title: 'Chưa đọc được lịch sử',
                    message:
                        'Đã xảy ra lỗi khi đọc dữ liệu đã lưu. '
                        'Hãy bấm Thử lại.',
                    action: GiayDoPrimaryButton(
                      label: 'Thử lại',
                      onPressed: () =>
                          ref.invalidate(historyTrangFamily(phanLoai)),
                    ),
                  ),
                ),
                data: (trang) => trang.entries.isEmpty
                    ? SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(le, 8, le, 24),
                        child: EmptyPaperState(
                          title: 'Chưa có bản ghi',
                          message: switch (phanLoai) {
                            'kinhdich' =>
                              'Chưa có lượt gieo nào.\n'
                                  'Gieo quẻ xong sẽ tự lưu ở đây.',
                            'tarot' =>
                              'Chưa có lượt rút nào.\n'
                                  'Rút và lật bài xong sẽ tự lưu ở đây.',
                            'tuvi' =>
                              'Chưa có lá số nào.\n'
                                  'Lập lá số xong sẽ tự lưu ở đây.',
                            'kymon' =>
                              'Chưa có bàn nào.\n'
                                  'Lập bàn Kỳ Môn xong sẽ tự lưu ở đây.',
                            _ => 'Chưa có bản ghi nào ở mục này.',
                          },
                        ),
                      )
                    : Column(
                        children: [
                          if (trang.entries.any((e) => e.hong))
                            Padding(
                              padding: EdgeInsets.fromLTRB(le, 0, le, 10),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: StatusLabel(
                                  text:
                                      'Có ${trang.entries.where((e) => e.hong).length} '
                                      'bản ghi hỏng không đọc được',
                                  color: context.giayDo.doSon,
                                ),
                              ),
                            ),
                          Expanded(
                            child: ListView.separated(
                              padding: EdgeInsets.fromLTRB(le, 0, le, 24),
                              itemCount:
                                  trang.entries.length + (trang.conNua ? 1 : 0),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, i) {
                                if (i >= trang.entries.length) {
                                  return Center(
                                    child: trang.dangTaiThem
                                        ? const Padding(
                                            padding: EdgeInsets.all(12),
                                            child: CircularProgressIndicator(),
                                          )
                                        : GiayDoSecondaryButton(
                                            label:
                                                'Tải thêm (còn '
                                                '${trang.tongSo - trang.entries.length} '
                                                'bản ghi)',
                                            onPressed: () => ref
                                                .read(
                                                  historyTrangFamily(phanLoai)
                                                      .notifier,
                                                )
                                                .taiThem(),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: the),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      tooltip: 'Xóa bản ghi này',
                                      onPressed: () => _xoaMot(
                                        context,
                                        ref,
                                        phanLoai,
                                        entry,
                                      ),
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
        content: const SingleChildScrollView(
          child: Text(
            'Bản ghi sẽ bị xóa và không thể khôi phục. '
            'Các bản ghi khác không bị ảnh hưởng.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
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
        content: SingleChildScrollView(
          child: Text(
            '$soBanGhi bản ghi $tenMuc sẽ bị xóa và không thể khôi phục. '
            'Các mục khác không bị ảnh hưởng.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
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
    return PaperCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Bản ghi này không đọc được. Bạn có thể xóa bản ghi hỏng '
              'này, các bản ghi khác không bị ảnh hưởng.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.giayDo.doSonDam,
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
      loading: () => const PaperCard(
        padding: EdgeInsets.all(16),
        child: SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (e, _) => PaperCard(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Chưa nạp được dữ liệu quẻ cho bản ghi này.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: context.giayDo.doSonDam,
          ),
        ),
      ),
      data: (all64) {
        final ketQua = _rehydrate(entry, all64);
        if (ketQua == null) {
          return PaperCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Bản ghi không đọc được (thiếu dữ liệu quẻ).',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.giayDo.doSonDam,
              ),
            ),
          );
        }
        return PaperCard(
          padding: const EdgeInsets.all(16),
          onTap: () => Navigator.push(
            context,
            KetQuaPage.route(ketQua, historyId: entry.id),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ketQua.queGoc.ten, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Hào ${ketQua.haoDong} động → ${ketQua.queBien.ten}',
                      style: _chuPhu15(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_dinhDang(ketQua.thoiDiem)} · '
                      '${ketQua.cheDo == 'maiHoa' ? 'Mai Hoa theo giờ' : 'Hai số tùy hứng'}',
                      style: _chuPhu15(context),
                    ),
                  ],
                ),
              ),
              GiayDoIcon(
                GiayDoIconType.sau,
                size: 22,
                color: context.giayDo.chuPhuDam,
              ),
            ],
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
      return PaperCard(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Bản ghi lá số này không đọc được.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: context.giayDo.doSonDam,
          ),
        ),
      );
    }
    final input = tuVi.$1;
    final chart = tuVi.$2;
    return PaperCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LaSoPage(initialInput: input)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  input.hoTen.isEmpty ? 'Lá số Tử Vi' : input.hoTen,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Mệnh ${chart.napAmBanMenh} · ${chart.tenCuc}',
                  style: _chuPhu15(context),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_dinhDang(entry.ngayGio)} · '
                  'Năm xem ${input.namXem}',
                  style: _chuPhu15(context),
                ),
              ],
            ),
          ),
          GiayDoIcon(
            GiayDoIconType.sau,
            size: 22,
            color: context.giayDo.chuPhuDam,
          ),
        ],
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
      return PaperCard(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Bản ghi lượt rút Tarot này không đọc được.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: context.giayDo.doSonDam,
          ),
        ),
      );
    }
    final l = luot;
    return PaperCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.push(context, TarotHistoryDetailPage.route(l)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l.tenTrai} · ${l.las.length} lá',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l.las.map((x) => x.ten).join(' · '),
                  style: _chuPhu15(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${_dinhDang(entry.ngayGio)} · '
                  '${l.deckTen.isEmpty ? l.deckId : l.deckTen}'
                  '${l.cauHoi == null || l.cauHoi!.isEmpty ? '' : ' · ${l.cauHoi}'}',
                  style: _chuPhu15(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          GiayDoIcon(
            GiayDoIconType.sau,
            size: 22,
            color: context.giayDo.chuPhuDam,
          ),
        ],
      ),
    );
  }

  String _dinhDang(DateTime d) =>
      '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
}

/// Chữ phụ 15/22 cho dòng thông tin trong thẻ lịch sử.
TextStyle? _chuPhu15(BuildContext context) => Theme.of(context)
    .textTheme
    .bodyMedium
    ?.copyWith(fontSize: 15, height: 22 / 15, color: context.giayDo.chuPhuDam);
