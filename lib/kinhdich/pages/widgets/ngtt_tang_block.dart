import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/model/ngtt_que.dart';

/// Hiển thị 1 danh sách tầng giải nghĩa (mức quẻ hoặc mức hào).
///
/// Mỗi tầng = 1 khối: tiêu đề ([NgttTang.ten]) + các đoạn văn ([NgttTang.doan]).
/// Tầng không có đoạn nào thì bỏ qua (không hiện tiêu đề rỗng).
class NgttTangBlock extends StatelessWidget {
  const NgttTangBlock({super.key, required this.tangs});

  final List<NgttTang> tangs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hien = tangs.where((t) => t.doan.isNotEmpty).toList();
    if (hien.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final t in hien) ...[
          if (t.ten.isNotEmpty)
            Text(
              t.ten,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          for (final d in t.doan)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(d, style: theme.textTheme.bodyMedium),
            ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
