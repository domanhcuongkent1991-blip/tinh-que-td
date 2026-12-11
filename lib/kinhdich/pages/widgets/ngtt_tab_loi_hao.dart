import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/widgets/hao_glyph.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tang_block.dart';

/// Tab "Lời hào": mỗi hào là 1 [ExpansionTile] (gọn mặc định).
/// Thứ tự hào 6 → hào 1 từ trên xuống, khớp chiều sơ đồ quẻ;
/// dụng hào (7/8) xếp cuối.
///
/// Nhãn: hào 1..6 → "Hào N"; hào 7/8 (Dụng cửu / Dụng lục) → "Dụng hào".
/// [HaoGlyph] chỉ vẽ cho 6 hào của quẻ — dụng hào không thuộc 6 hào đó.
class NgttTabLoiHao extends StatelessWidget {
  const NgttTabLoiHao({
    super.key,
    required this.ngtt,
    required this.que,
    this.haoDong,
  });

  final NgttQue ngtt;
  final Que que;

  /// Hào động (nếu có) — tô đậm màu primary.
  final int? haoDong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final haoXep = [...ngtt.hao]..sort((a, b) {
        int khoa(NgttHao h) => h.n <= 6 ? h.n : 0;
        return khoa(b).compareTo(khoa(a));
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final h in haoXep)
          ExpansionTile(
            title: Row(
              children: [
                Text(
                  h.n <= 6 ? 'Hào ${h.n}' : 'Dụng hào',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: h.n == haoDong
                        ? theme.colorScheme.primary
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                if (h.n >= 1 && h.n <= 6)
                  HaoGlyph(
                    yang: que.binary[h.n - 1] == '1',
                    dong: h.n == haoDong,
                  ),
                const Spacer(),
                if (h.n > 6)
                  Text(
                    h.ten,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              if (h.dichNghia.isNotEmpty)
                Text(h.dichNghia, style: theme.textTheme.bodyMedium),
              if (h.tuongHao.dichNghia.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Tượng hào',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(h.tuongHao.dichNghia, style: theme.textTheme.bodyMedium),
              ],
              if (h.nghia.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Giải nghĩa',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                NgttTangBlock(tangs: h.nghia),
              ],
              if (h.tuongHao.prose.isNotEmpty)
                NgttTangBlock(tangs: h.tuongHao.prose),
            ],
          ),
      ],
    );
  }
}
