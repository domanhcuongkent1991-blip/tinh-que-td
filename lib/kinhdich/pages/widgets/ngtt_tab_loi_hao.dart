import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/app_theme.dart';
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
    final g = context.giayDo;
    final haoXep = [...ngtt.hao]
      ..sort((a, b) {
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
                Flexible(
                  child: Text(
                    h.n <= 6
                        ? 'Hào ${h.n}${h.n == haoDong ? ' · động' : ''}'
                        : 'Dụng hào',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: h.n == haoDong ? g.doSon : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (h.n >= 1 && h.n <= 6)
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: HaoGlyph(
                          yang: que.binary[h.n - 1] == '1',
                          dong: h.n == haoDong,
                          width: 96,
                          height: 12,
                        ),
                      ),
                    ),
                  ),
                if (h.n > 6)
                  Flexible(
                    child: Text(
                      h.ten,
                      textAlign: TextAlign.right,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        height: 22 / 15,
                        color: g.chuPhuDam,
                      ),
                    ),
                  ),
              ],
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              if (h.dichNghia.isNotEmpty)
                Text(h.dichNghia, style: theme.textTheme.bodyMedium),
              if (h.tuongHao.dichNghia.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Tượng hào', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(h.tuongHao.dichNghia, style: theme.textTheme.bodyMedium),
              ],
              if (h.nghia.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Giải nghĩa', style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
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
