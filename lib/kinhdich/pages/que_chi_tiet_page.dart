import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/data_credits/data_credits_page.dart';
import 'package:tinhque/kinhdich/data/ngtt_loader.dart';
import 'package:tinhque/kinhdich/model/ngtt_que.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/widgets/hao_glyph.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tab_giai_nghia.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tab_loi_hao.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tab_loi_que.dart';
import 'package:tinhque/kinhdich/pages/widgets/ngtt_tab_tuong.dart';

/// Màn chi tiết 1 quẻ — 4 tab nội dung Ngô Tất Tố:
/// Lời quẻ / Lời hào / Tượng / Giải nghĩa.
class QueChiTietPage extends StatefulWidget {
  const QueChiTietPage({super.key, required this.que});

  static Route<QueChiTietPage> route(Que que) =>
      MaterialPageRoute(builder: (_) => QueChiTietPage(que: que));

  final Que que;

  @override
  State<QueChiTietPage> createState() => _QueChiTietPageState();
}

class _QueChiTietPageState extends State<QueChiTietPage> {
  late final Future<NgttQue?> _ngtt;

  /// Bọc nội dung tab (dạng Column) vào vùng cuộn.
  Widget _scroll(Widget child) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      );

  @override
  void initState() {
    super.initState();
    _ngtt = NgttLoader.load(widget.que.kingWen);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final que = widget.que;

    return Scaffold(
      appBar: AppBar(title: Text(que.ten)),
      body: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(que.tenHan,
                      style: theme.textTheme.displaySmall
                          ?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Quẻ số ${que.kingWen} • binary ${que.binary}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
                ],
              ),
            ),
            // Sơ đồ hào tĩnh — luôn thấy, nằm trên TabBar.
            Align(
              child: Column(
                children: [
                  // `binary` lưu bottom→top: index 0 = hào 1 (dưới), index 5 = hào 6 (trên).
                  // Vẽ từ hào 6 xuống hào 1 → hào n ứng với index (n - 1).
                  for (var n = 6; n >= 1; n--)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child:
                          HaoGlyph(yang: que.binary[n - 1] == '1', dong: false),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const TabBar(
              tabs: [
                Tab(text: 'Lời quẻ'),
                Tab(text: 'Lời hào'),
                Tab(text: 'Tượng'),
                Tab(text: 'Giải nghĩa'),
              ],
            ),
            Expanded(
              child: FutureBuilder<NgttQue?>(
                future: _ngtt,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final ngtt = snap.data;
                  if (ngtt == null) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Chưa có nội dung Ngô Tất Tố cho quẻ này.'),
                      ),
                    );
                  }
                  return TabBarView(
                    children: [
                      _scroll(NgttTabLoiQue(ngtt: ngtt)),
                      _scroll(NgttTabLoiHao(ngtt: ngtt, que: que)),
                      _scroll(NgttTabTuong(ngtt: ngtt, que: que)),
                      _scroll(NgttTabGiaiNghia(ngtt: ngtt, que: que)),
                    ],
                  );
                },
              ),
            ),
            // Miễn trừ trách nhiệm — hiện ở MỌI trang kết quả (spec mục 4)
            const DisclaimerBanner(),
          ],
        ),
      ),
    );
  }
}
