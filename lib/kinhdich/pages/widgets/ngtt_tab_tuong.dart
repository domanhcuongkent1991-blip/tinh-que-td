import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tang_block.dart';

/// Tab "Tượng": Tượng truyện (dịch nghĩa + các tầng giải nghĩa kèm theo).
///
/// [que] là tuỳ chọn: nếu có, hiện thêm "Tượng quẻ" (khung 64 quẻ).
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
        const SectionTitle('Tượng truyện'),
        const SizedBox(height: 10),
        if (ngtt.tuongTruyen.dichNghia.isNotEmpty)
          Text(ngtt.tuongTruyen.dichNghia, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        NgttTangBlock(tangs: ngtt.tuongTruyen.prose),
        if (que != null) ...[
          const SizedBox(height: 20),
          const SectionTitle('Tượng quẻ'),
          const SizedBox(height: 10),
          Text(que!.giaiImage, style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}
