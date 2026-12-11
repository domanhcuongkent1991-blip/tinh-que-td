import 'package:material_ui/material_ui.dart';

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
///
/// Khi mở từ màn kết quả gieo, [vaiTro] ('Quẻ gốc'/'Quẻ biến'),
/// [haoDong] và [queConLai] giữ ngữ cảnh lượt gieo: hào động được
/// đánh dấu trên sơ đồ + tab Lời hào, và có nút chuyển sang chi tiết
/// quẻ còn lại mà không mất hào động.
class QueChiTietPage extends StatefulWidget {
  const QueChiTietPage({
    super.key,
    required this.que,
    this.vaiTro,
    this.haoDong,
    this.queConLai,
    this.vaiTroConLai,
  });

  static Route<QueChiTietPage> route(
    Que que, {
    String? vaiTro,
    int? haoDong,
    Que? queConLai,
    String? vaiTroConLai,
  }) =>
      MaterialPageRoute(
        builder: (_) => QueChiTietPage(
          que: que,
          vaiTro: vaiTro,
          haoDong: haoDong,
          queConLai: queConLai,
          vaiTroConLai: vaiTroConLai,
        ),
      );

  final Que que;

  /// Vai trò trong lượt gieo: 'Quẻ gốc' hoặc 'Quẻ biến' (null nếu tra cứu thường).
  final String? vaiTro;

  /// Hào động của lượt gieo (1–6), giữ nguyên khi chuyển gốc ↔ biến.
  final int? haoDong;

  /// Quẻ còn lại của lượt gieo để chuyển qua lại.
  final Que? queConLai;
  final String? vaiTroConLai;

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
      appBar: AppBar(
        title: Text(
          widget.vaiTro == null ? que.ten : '${widget.vaiTro}: ${que.ten}',
        ),
      ),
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
            // Sơ đồ hào — luôn thấy, nằm trên TabBar.
            // Hào động của lượt gieo được đánh dấu ở cả quẻ gốc lẫn quẻ biến.
            Align(
              child: Column(
                children: [
                  // `binary` lưu bottom→top: index 0 = hào 1 (dưới), index 5 = hào 6 (trên).
                  // Vẽ từ hào 6 xuống hào 1 → hào n ứng với index (n - 1).
                  for (var n = 6; n >= 1; n--)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: HaoGlyph(
                        yang: que.binary[n - 1] == '1',
                        dong: widget.haoDong == n,
                      ),
                    ),
                ],
              ),
            ),
            if (widget.vaiTro != null) ...[
              const SizedBox(height: 8),
              Text(
                widget.haoDong == null
                    ? widget.vaiTro!
                    : '${widget.vaiTro} • Hào ${widget.haoDong} động',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (widget.queConLai != null && widget.vaiTroConLai != null) ...[
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  QueChiTietPage.route(
                    widget.queConLai!,
                    vaiTro: widget.vaiTroConLai,
                    haoDong: widget.haoDong,
                    queConLai: que,
                    vaiTroConLai: widget.vaiTro,
                  ),
                ),
                icon: const Icon(Icons.swap_horiz),
                label: Text(
                  'Xem chi tiết ${widget.vaiTroConLai!.toLowerCase()}: '
                  '${widget.queConLai!.ten}',
                ),
              ),
            ],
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
                      _scroll(NgttTabLoiHao(
                        ngtt: ngtt,
                        que: que,
                        haoDong: widget.haoDong,
                      )),
                      _scroll(NgttTabTuong(ngtt: ngtt, que: que)),
                      _scroll(NgttTabGiaiNghia(ngtt: ngtt, que: que)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
