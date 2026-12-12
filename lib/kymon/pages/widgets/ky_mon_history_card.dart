/// Card lịch sử Kỳ Môn — mở lại bàn đã lưu, KHÔNG tính lại.
///
/// Rehydrate từ `ketQuaJson` bằng `KyMonBan.fromJson`; bản ghi hỏng
/// thì hiện thẻ lỗi, không làm sập danh sách.
///
/// Điều hướng mặc định: đồng bộ bàn vào controller
/// (`xemLai`, kèm id bản ghi để luận giải AI ghi đúng chỗ) rồi đẩy
/// route `/kymon/ban` với bàn đã lưu. Test truyền [onTap] giả để
/// kiểm tra bấm mà không cần route.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/history/history_repository.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';

import '../../logic/kymon_controller.dart';
import '../../model/kymon_model.dart';
import '../../model/kymon_ten.dart';

class KyMonHistoryCard extends ConsumerStatefulWidget {
  const KyMonHistoryCard({super.key, required this.entry, this.onTap});

  final HistoryEntry entry;

  /// Bấm vào thẻ — mặc định mở `/kymon/ban` với bàn đã lưu.
  final VoidCallback? onTap;

  @override
  ConsumerState<KyMonHistoryCard> createState() => _KyMonHistoryCardState();
}

class _KyMonHistoryCardState extends ConsumerState<KyMonHistoryCard> {
  // Rehydrate một lần, không parse lại JSON mỗi lần build/cuộn (S17).
  late final KyMonBan? _ban = KyMonBan.fromJson(widget.entry.ketQuaJson);

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final theme = Theme.of(context);
    final ban = _ban;
    if (ban == null) {
      return PaperCard(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Bản ghi bàn Kỳ Môn này không đọc được.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: context.giayDo.doSonDam,
          ),
        ),
      );
    }
    final nhomViec = entry.inputJson['nhomViec'];
    final tenViec = nhomViec is String && nhomViec.trim().isNotEmpty
        ? nhomViec.trim()
        : 'Chưa chọn việc';
    return PaperCard(
      padding: const EdgeInsets.all(16),
      onTap:
          widget.onTap ??
          () {
            // Đồng bộ controller trước khi mở — để nút AI trên
            // trang bàn ghi được vào đúng bản ghi này.
            ref
                .read(kyMonControllerProvider.notifier)
                .xemLai(ban, historyId: entry.id);
            context.push('/kymon/ban', extra: ban);
          },
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bàn Kỳ Môn — $tenViec',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${_dinhDang(entry.ngayGio)} · '
                  '${tenVietTiet(ban.tiet)} · ${moTaCuc(ban)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    height: 22 / 15,
                    color: context.giayDo.chuPhuDam,
                  ),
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
