import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/data_credits/data_credits_page.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/widgets/hao_glyph.dart';

/// Chi tiết 1 quẻ: tượng + đoán giải + ý nghĩa (giaiThuong đã dịch VI ở Task 11).
class QueChiTietPage extends StatelessWidget {
  const QueChiTietPage({super.key, required this.que});

  static Route<QueChiTietPage> route(Que que) =>
      MaterialPageRoute(builder: (_) => QueChiTietPage(que: que));

  final Que que;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(que.ten)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(que.tenHan,
                  style: theme.textTheme.displaySmall
                      ?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Quẻ số ${que.kingWen} • binary ${que.binary}',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Sơ đồ hào tĩnh
          Align(
            child: Column(
              children: [
                // `binary` lưu bottom→top: index 0 = hào 1 (dưới), index 5 = hào 6 (trên).
                // Vẽ từ hào 6 xuống hào 1 → hào n ứng với index (n - 1).
                for (var n = 6; n >= 1; n--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: HaoGlyph(yang: que.binary[n - 1] == '1', dong: false),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text('Tượng', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(que.giaiImage, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),

          Text('Đoán giải', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(que.luanGiai, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),

          Text('Ý nghĩa quẻ (dịch dở — Task 11)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(que.giaiThuong, style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 16),

          if (que.hao.isNotEmpty) ...[
            Text('Lời hào', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            for (final h in que.hao)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('Hào ${h.n}: ${h.text ?? ''}',
                    style: theme.textTheme.bodyMedium),
              ),
          ],
          const SizedBox(height: 24),

          // Miễn trừ trách nhiệm — hiện ở MỌI trang kết quả (spec mục 4)
          const DisclaimerBanner(),
        ],
      ),
    );
  }
}
