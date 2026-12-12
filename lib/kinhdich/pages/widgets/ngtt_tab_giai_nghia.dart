import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tang_block.dart';

/// Tab "Giải nghĩa": giải nghĩa các tầng mức quẻ của Ngô Tất Tố.
///
/// [que] là tuỳ chọn: nếu có, hiện thêm "Đoán giải" + "Ý nghĩa quẻ" bản Việt cũ
/// (khung 64 quẻ) — nội dung này sẽ được soát lại ở task dịch sau.
class NgttTabGiaiNghia extends StatelessWidget {
  const NgttTabGiaiNghia({super.key, required this.ngtt, this.que});

  final NgttQue ngtt;
  final Que? que;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (que != null) ...[
          if (!que!.luanGiaiLaPlaceholder) ...[
            Text(
              'Đoán giải (bản Việt tạm)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              que!.luanGiai,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            'Ý nghĩa quẻ (bản Việt tạm)',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            que!.giaiThuong,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
        ],
        // Kiền/Khôn: giaiNghiaQue rỗng trong dữ liệu nguồn — ẩn cả
        // tiêu đề, không để tiêu đề trơ + khoảng trống (S2).
        if (ngtt.giaiNghiaQue.any((t) => t.doan.isNotEmpty)) ...[
          Text('Giải nghĩa Ngô Tất Tố', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          NgttTangBlock(tangs: ngtt.giaiNghiaQue),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
