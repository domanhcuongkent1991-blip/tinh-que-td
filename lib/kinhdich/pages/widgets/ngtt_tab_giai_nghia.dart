import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tang_block.dart';

/// Tab "Giải nghĩa": giải nghĩa các tầng mức quẻ của Ngô Tất Tố.
///
/// [que] là tuỳ chọn: nếu có, hiện thêm "Ý nghĩa quẻ" (khung 64 quẻ)
/// trước phần giải nghĩa Ngô Tất Tố.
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
          const SectionTitle('Ý nghĩa quẻ'),
          const SizedBox(height: 10),
          Text(que!.giaiThuong, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 20),
        ],
        // Kiền/Khôn: giaiNghiaQue rỗng trong dữ liệu nguồn — ẩn cả
        // tiêu đề, không để tiêu đề trơ + khoảng trống (S2).
        if (ngtt.giaiNghiaQue.any((t) => t.doan.isNotEmpty)) ...[
          const SectionTitle('Giải nghĩa Ngô Tất Tố'),
          const SizedBox(height: 10),
          NgttTangBlock(tangs: ngtt.giaiNghiaQue),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
