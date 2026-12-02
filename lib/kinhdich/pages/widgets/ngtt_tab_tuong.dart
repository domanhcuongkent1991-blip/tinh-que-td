import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tang_block.dart';

/// Tab "Tượng": Tượng truyện (dịch nghĩa + các tầng giải nghĩa kèm theo).
///
/// [que] là tuỳ chọn: nếu có, hiện thêm "Tượng quẻ" bản Việt cũ (khung 64 quẻ).
class NgttTabTuong extends StatelessWidget {
  const NgttTabTuong({super.key, required this.ngtt, this.que});

  final NgttQue ngtt;
  final Que? que;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tượng truyện', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        if (ngtt.tuongTruyen.dichNghia.isNotEmpty)
          Text(ngtt.tuongTruyen.dichNghia, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        NgttTangBlock(tangs: ngtt.tuongTruyen.prose),
        if (que != null) ...[
          const SizedBox(height: 16),
          Text('Tượng quẻ (bản Việt tạm)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            que!.giaiImage,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}
