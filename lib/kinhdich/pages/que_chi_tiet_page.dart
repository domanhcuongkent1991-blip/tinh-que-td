import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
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
  }) => MaterialPageRoute(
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
  Widget _scroll(Widget child) {
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(le, 16, le, 24),
      child: child,
    );
  }

  @override
  void initState() {
    super.initState();
    _ngtt = NgttLoader.load(widget.que.kingWen);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final que = widget.que;
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;

    return Scaffold(
      body: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            RootHeader(
              title: que.ten,
              subtitle: widget.vaiTro == null
                  ? 'Kinh Dịch · Chi tiết quẻ'
                  : '${widget.vaiTro} · Kinh Dịch',
              onBack: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(le, 4, le, 8),
                      child: HeroPaperCard(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (que.tenHan.trim().isNotEmpty) ...[
                                  Text(
                                    que.tenHan,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(color: g.doSon),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Text(
                                    'Quẻ số ${que.kingWen} trong 64 quẻ',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: 15,
                                      height: 22 / 15,
                                      color: g.chuPhuDam,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Semantics(
                              label:
                                  'Sơ đồ 6 hào của quẻ ${que.ten}'
                                  '${widget.haoDong == null ? '' : ', hào ${widget.haoDong} động'}',
                              child: ExcludeSemantics(
                                child: Column(
                                  children: [
                                    // `binary` lưu dưới→trên: index 0 = hào 1
                                    // (dưới), index 5 = hào 6 (trên). Vẽ từ
                                    // hào 6 xuống hào 1.
                                    for (var n = 6; n >= 1; n--)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 3,
                                        ),
                                        child: HaoGlyph(
                                          yang: que.binary[n - 1] == '1',
                                          dong: widget.haoDong == n,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            if (widget.vaiTro != null) ...[
                              const SizedBox(height: 12),
                              StatusLabel(
                                text: widget.haoDong == null
                                    ? widget.vaiTro!
                                    : '${widget.vaiTro} · Hào '
                                          '${widget.haoDong} động',
                                color: g.doSon,
                              ),
                            ],
                            if (widget.queConLai != null &&
                                widget.vaiTroConLai != null) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: GiayDoSecondaryButton(
                                  label:
                                      'Xem chi tiết '
                                      '${widget.vaiTroConLai!.toLowerCase()}: '
                                      '${widget.queConLai!.ten}',
                                  icon: GiayDoIconType.doiNgay,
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
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabBarDelegate(
                      nenDau: g.nenDau,
                      nenCuoi: g.nenCuoi,
                      vien: g.vienThe,
                      cao:
                          52.0 *
                          MediaQuery.textScalerOf(context)
                              .scale(1)
                              .clamp(1.0, 1.8),
                      tabBar: TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        tabs: const [
                          Tab(text: 'Lời quẻ'),
                          Tab(text: 'Lời hào'),
                          Tab(text: 'Tượng'),
                          Tab(text: 'Giải nghĩa'),
                        ],
                      ),
                    ),
                  ),
                ],
                body: FutureBuilder<NgttQue?>(
                  future: _ngtt,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(le, 48, le, 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 14),
                            Text(
                              'Đang nạp nội dung quẻ…',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 15,
                                height: 22 / 15,
                                color: g.chuPhuDam,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    final ngtt = snap.data;
                    if (ngtt == null) {
                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(le, 16, le, 24),
                        child: const EmptyPaperState(
                          title: 'Chưa có nội dung cho quẻ này',
                          message:
                              'Phần lời quẻ, lời hào và giải nghĩa '
                              'Ngô Tất Tố của quẻ này chưa sẵn sàng. '
                              'Hãy quay lại sau.',
                        ),
                      );
                    }
                    return TabBarView(
                      children: [
                        _scroll(NgttTabLoiQue(ngtt: ngtt)),
                        _scroll(
                          NgttTabLoiHao(
                            ngtt: ngtt,
                            que: que,
                            haoDong: widget.haoDong,
                          ),
                        ),
                        _scroll(NgttTabTuong(ngtt: ngtt, que: que)),
                        _scroll(NgttTabGiaiNghia(ngtt: ngtt, que: que)),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ghim thanh tab dưới thẻ quẻ khi cuộn. Nền giấy đặc (gradient
/// khớp nền màn + đường kẻ đáy): nền trong suốt làm chữ nội dung
/// cuộn phía dưới chồng lên chữ tab, khó đọc (soát 2010).
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  const _TabBarDelegate({
    required this.cao,
    required this.tabBar,
    required this.nenDau,
    required this.nenCuoi,
    required this.vien,
  });

  final double cao;
  final TabBar tabBar;
  final Color nenDau;
  final Color nenCuoi;
  final Color vien;

  @override
  double get minExtent => cao;

  @override
  double get maxExtent => cao;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: cao,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [nenDau, nenCuoi],
        ),
        border: Border(bottom: BorderSide(color: vien)),
      ),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar ||
      oldDelegate.cao != cao ||
      oldDelegate.nenDau != nenDau ||
      oldDelegate.nenCuoi != nenCuoi ||
      oldDelegate.vien != vien;
}
