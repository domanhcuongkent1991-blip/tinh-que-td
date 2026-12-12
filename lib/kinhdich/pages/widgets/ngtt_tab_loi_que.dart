import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tang_block.dart';

/// Tab "Lời quẻ": Thoán từ + giải nghĩa thoán từ (đóng mặc định)
/// + Thoán truyện + Văn ngôn. Mục rỗng không hiện tiêu đề.
class NgttTabLoiQue extends StatelessWidget {
  const NgttTabLoiQue({super.key, required this.ngtt});

  final NgttQue ngtt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coGiaiThoan = ngtt.thoanTuProse.any((t) => t.doan.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (ngtt.thoanTu.trim().isNotEmpty) ...[
          const SectionTitle('Thoán từ'),
          const SizedBox(height: 10),
          Text(ngtt.thoanTu, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
        ],
        if (coGiaiThoan)
          ExpansionTile(
            title: Text(
              'Giải nghĩa thoán từ',
              style: theme.textTheme.titleSmall,
            ),
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 8),
            children: [NgttTangBlock(tangs: ngtt.thoanTuProse)],
          ),
        if (ngtt.thoanTruyen.isNotEmpty) ...[
          const SizedBox(height: 20),
          const SectionTitle('Thoán truyện'),
          const SizedBox(height: 10),
          for (final m in ngtt.thoanTruyen) _muc(context, m, 'Thoán truyện'),
        ],
        if (ngtt.vanNgon.isNotEmpty) ...[
          const SizedBox(height: 20),
          const SectionTitle('Văn ngôn'),
          const SizedBox(height: 10),
          for (final m in ngtt.vanNgon) _muc(context, m, 'Văn ngôn'),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _muc(BuildContext context, NgttMuc m, String nhan) {
    final theme = Theme.of(context);
    final tieuDe = m.so > 0 ? '$nhan ${m.so}' : nhan;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tieuDe, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          if (m.dichNghia.isNotEmpty)
            Text(m.dichNghia, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          NgttTangBlock(tangs: m.prose),
        ],
      ),
    );
  }
}
