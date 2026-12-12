import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/nav/root_appbar_actions.dart';
import '../../core/theme/app_theme.dart';
import '../logic/dinh_dang_lich.dart';
import '../logic/lich_engine_lan_a.dart';
import '../model/lich_ngay.dart';
import '../widgets/chip_danh_gia.dart';
import 'doi_ngay_dialog.dart';

/// Màn Lịch tháng — màn mở đầu của app, gánh vai trò trang chủ
/// (không có trang chủ riêng, quyết C1 phản biện): thẻ Hôm nay trên
/// đầu, lưới tháng tuần thứ Hai, thẻ tóm tắt ngày chọn dính dưới lưới
/// để chạm ngày là thấy ngay kể cả khi lưới 6 tuần phải cuộn.
///
/// Ô tháng: cao cố định, số dương/âm kẹp textScaler tối đa 1,15 +
/// FittedBox co chữ (bài học ô lưới 320dp + 1,3×), tối đa 2 dấu/ô
/// (●/○ hoàng-hắc đạo + ★ lễ), semantics đọc đủ dương + âm + hoàng/hắc.
class LichThangPage extends StatefulWidget {
  const LichThangPage({
    super.key,
    this.engine = const LichEngineLanA(),
    this.homNay,
  });

  /// Điểm nối engine làn A qua adapter [LichEngineLanA].
  final LichEngine engine;

  /// Ngày "hôm nay" (test ghim ngày cố định; null = ngày thật).
  final DateTime? homNay;

  @override
  State<LichThangPage> createState() => _LichThangPageState();
}

class _LichThangPageState extends State<LichThangPage> {
  late DateTime _homNay;
  late int _namXem;
  late int _thangXem;
  late DateTime _ngayChon;

  @override
  void initState() {
    super.initState();
    final n = widget.homNay ?? DateTime.now();
    _homNay = DateTime(n.year, n.month, n.day);
    _namXem = _homNay.year;
    _thangXem = _homNay.month;
    _ngayChon = _homNay;
  }

  bool get _luiDuoc =>
      _namXem > namToiThieu || (_namXem == namToiThieu && _thangXem > 1);
  bool get _tienDuoc =>
      _namXem < namToiDa || (_namXem == namToiDa && _thangXem < 12);

  void _doiThang(int delta) {
    final m = DateTime(_namXem, _thangXem + delta);
    if (m.year < namToiThieu || m.year > namToiDa) return;
    setState(() {
      _namXem = m.year;
      _thangXem = m.month;
    });
  }

  void _veHomNay() => setState(() {
    _namXem = _homNay.year;
    _thangXem = _homNay.month;
    _ngayChon = _homNay;
  });

  void _chonNgay(LichNgay ngay) {
    final d = ngay.duong;
    // Ô đệm ngoài phạm vi 1900–2100 (vd 1/1/2101 ở lưới 12/2100) chỉ
    // để đủ tuần: chạm không chọn/nhảy tháng/mở chi tiết rỗng trường.
    if (d.year < namToiThieu || d.year > namToiDa) return;
    if (d == _ngayChon) {
      _moChiTiet(d); // chạm lần hai vào ngày đã chọn → chi tiết
      return;
    }
    setState(() {
      _ngayChon = d;
      if (d.month != _thangXem || d.year != _namXem) {
        _namXem = d.year;
        _thangXem = d.month;
      }
    });
  }

  void _moChiTiet(DateTime d) {
    final ma =
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    context.push('/lich/ngay/$ma');
  }

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final homNay = widget.engine.ngay(_homNay);
    final oThang = widget.engine.luoiThang(_namXem, _thangXem);
    final ngayChon = widget.engine.ngay(_ngayChon);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Nhắc việc & giỗ',
            onPressed: () => context.push('/lich/bao'),
          ),
          ...rootAppBarActions(context),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              children: [
                _TheHomNay(ngay: homNay, onTap: () => _moChiTiet(_homNay)),
                const SizedBox(height: 16),
                _ThanhThang(
                  nam: _namXem,
                  thang: _thangXem,
                  luiDuoc: _luiDuoc,
                  tienDuoc: _tienDuoc,
                  onLui: () => _doiThang(-1),
                  onTien: () => _doiThang(1),
                  onHomNay: _veHomNay,
                  onDoiNgay: () => showDoiNgayDialog(
                    context,
                    engine: widget.engine,
                    onMoNgay: _moChiTiet,
                  ),
                ),
                const SizedBox(height: 4),
                _HangThu(),
                GestureDetector(
                  // Vuốt ngang đổi tháng là phụ; nút ‹ › là chính.
                  // Drag ngang không nuốt chạm chọn ngày (tap vẫn thắng
                  // khi không kéo đủ xa).
                  onHorizontalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v < -250 && _tienDuoc) _doiThang(1);
                    if (v > 250 && _luiDuoc) _doiThang(-1);
                  },
                  child: _LuoiThang(
                    oThang: oThang,
                    thangXem: _thangXem,
                    ngayChon: _ngayChon,
                    homNay: _homNay,
                    onChon: _chonNgay,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '● hoàng đạo · ○ hắc đạo · ★ ngày lễ. '
                  'Hoàng/hắc đạo tính theo tháng âm; lịch đổi ngày lúc 0:00. '
                  'Năm $namToiThieu–$namToiDa, giờ Việt Nam (UTC+7).',
                  style: TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    fontSize: 12,
                    color: g.chuPhu,
                  ),
                ),
              ],
            ),
          ),
          _TheTomTatDinh(
            ngay: ngayChon,
            onXemChiTiet: () => _moChiTiet(_ngayChon),
          ),
        ],
      ),
    );
  }
}

/// Thẻ Hôm nay đầu màn Lịch (thay trang chủ riêng).
class _TheHomNay extends StatelessWidget {
  const _TheHomNay({required this.ngay, required this.onTap});

  final LichNgay ngay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.boGocThe),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Eyebrow nâu mực — mẫu A dùng vàng nghệ chữ nhỏ
                    // (2,52:1) vi phạm AA, đã sửa theo phản biện 5.1.
                    Text(
                      'HÔM NAY — ${tenThu(ngay.duong).toUpperCase()} '
                      '${ngayDuongNgan(ngay.duong)}',
                      style: TextStyle(
                        fontFamily: AppTheme.bodyFont,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: g.chuPhu,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ngày ${ngay.amNgay} tháng ${ngay.amThang}'
                      '${ngay.amNhuan ? ' nhuận' : ''} âm lịch',
                      style: theme.textTheme.titleLarge,
                    ),
                    if (ngay.canChiNgay != null ||
                        ngay.canChiThang != null ||
                        ngay.canChiNam != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (ngay.canChiNgay != null)
                            'Ngày ${ngay.canChiNgay}',
                          if (ngay.canChiThang != null)
                            'tháng ${ngay.canChiThang}',
                          if (ngay.canChiNam != null) 'năm ${ngay.canChiNam}',
                        ].join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: g.chuPhu,
                        ),
                      ),
                    ],
                    if (ngay.gioHoangDao.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Giờ tốt: '
                        '${ngay.gioHoangDao.map((h) => h.chi).join(', ')}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: g.nauMuc,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (ngay.hoangDao != null)
                          ChipHoangHacDao(
                            hoangDao: ngay.hoangDao!,
                            thanNgay: ngay.thanNgay,
                          ),
                        if (ngay.mucDanhGia != null)
                          ChipDanhGiaNgay(muc: ngay.mucDanhGia!),
                      ],
                    ),
                  ],
                ),
              ),
              // Số âm to bên phải thẻ — dấu ấn lịch vạn niên.
              Text(
                '${ngay.amNgay}',
                style: TextStyle(
                  fontFamily: AppTheme.displayFont,
                  fontSize: 40,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: g.doSon,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThanhThang extends StatelessWidget {
  const _ThanhThang({
    required this.nam,
    required this.thang,
    required this.luiDuoc,
    required this.tienDuoc,
    required this.onLui,
    required this.onTien,
    required this.onHomNay,
    required this.onDoiNgay,
  });

  final int nam;
  final int thang;
  final bool luiDuoc;
  final bool tienDuoc;
  final VoidCallback onLui;
  final VoidCallback onTien;
  final VoidCallback onHomNay;
  final VoidCallback onDoiNgay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Hai hàng: hàng tháng + hàng nút phụ — một hàng bị bóp tiêu đề
    // về rộng 0 ở 320dp + cỡ chữ 1,3× (đo thật trong test).
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              tooltip: 'Tháng trước',
              onPressed: luiDuoc ? onLui : null,
            ),
            Expanded(
              child: Text(
                'Tháng $thang năm $nam',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              tooltip: 'Tháng sau',
              onPressed: tienDuoc ? onTien : null,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(onPressed: onHomNay, child: const Text('Hôm nay')),
            TextButton.icon(
              onPressed: onDoiNgay,
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: const Text('Đổi âm ↔ dương'),
            ),
          ],
        ),
      ],
    );
  }
}

class _HangThu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Text(
              nhanCotThu[i],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.bodyFont,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: i == 6 ? g.doSon : g.chuPhu,
              ),
            ),
          ),
      ],
    );
  }
}

class _LuoiThang extends StatelessWidget {
  const _LuoiThang({
    required this.oThang,
    required this.thangXem,
    required this.ngayChon,
    required this.homNay,
    required this.onChon,
  });

  final List<LichNgay> oThang;
  final int thangXem;
  final DateTime ngayChon;
  final DateTime homNay;
  final ValueChanged<LichNgay> onChon;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      // Lề lưới hẹp: trang 16dp + lưới tràn sát lề thẻ — ô ~43dp ở 320dp.
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        // Ô cao cố định không phụ thuộc cỡ chữ hệ thống (kẹp textScaler
        // trong ô) — tháng 6 tuần cao 6×54=324dp, cuộn được, thẻ tóm
        // tắt dính vẫn luôn thấy.
        mainAxisExtent: 54,
      ),
      itemCount: oThang.length,
      itemBuilder: (context, i) {
        final ngay = oThang[i];
        return _ONgay(
          ngay: ngay,
          trongThang: ngay.duong.month == thangXem,
          dangChon: ngay.duong == ngayChon,
          laHomNay: ngay.duong == homNay,
          onTap: () => onChon(ngay),
        );
      },
    );
  }
}

class _ONgay extends StatelessWidget {
  const _ONgay({
    required this.ngay,
    required this.trongThang,
    required this.dangChon,
    required this.laHomNay,
    required this.onTap,
  });

  final LichNgay ngay;
  final bool trongThang;
  final bool dangChon;
  final bool laHomNay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final laChuNhat = ngay.duong.weekday == DateTime.sunday;
    final coLe = ngay.le.isNotEmpty;
    final mauDuong = !trongThang
        ? g.chuPhu
        : (laChuNhat || coLe)
        ? g.doSon
        : g.nauMuc;
    // Mùng 1 âm hiện "1/tháng" để biết tháng âm mới.
    final nhanAm = ngay.amNgay == 1
        ? '1/${ngay.amThang}${ngay.amNhuan ? ' nhuận' : ''}'
        : '${ngay.amNgay}';

    final sem = StringBuffer(
      '${tenThu(ngay.duong)} ${ngayDuongDayDu(ngay.duong)}, ${ngay.nhanAm}',
    );
    if (ngay.hoangDao != null) {
      sem.write(ngay.hoangDao! ? ', hoàng đạo' : ', hắc đạo');
    }
    if (coLe) sem.write(', ${ngay.le.map((l) => l.ten).join(', ')}');
    if (laHomNay) sem.write(', hôm nay');

    return Semantics(
      button: true,
      selected: dangChon,
      label: sem.toString(),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          margin: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            color: dangChon ? g.theChon : null,
            borderRadius: BorderRadius.circular(10),
            border: laHomNay
                ? Border.all(color: g.doSon, width: 1.6)
                : dangChon
                ? Border.all(color: g.vangNghe, width: 1.2)
                : null,
          ),
          // Kẹp tỉ lệ chữ trong ô lưới: cỡ chữ hệ thống 1,3× không làm
          // tràn ô cao cố định; FittedBox co tiếp nếu "1/11 nhuận" dài.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.15,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${ngay.duong.day}',
                  style: TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    fontSize: 16,
                    height: 1.1,
                    fontWeight: laHomNay ? FontWeight.w700 : FontWeight.w600,
                    color: mauDuong,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    nhanAm,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 11,
                      height: 1.1,
                      color: trongThang ? g.chuPhu : g.chuPhu,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                // Hàng dấu tối đa 2: hoàng/hắc + lễ.
                SizedBox(
                  height: 11,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (ngay.hoangDao != null)
                        Text(
                          ngay.hoangDao! ? '●' : '○',
                          style: TextStyle(
                            fontSize: 8,
                            height: 1,
                            color: ngay.hoangDao! ? g.xanhTot : g.chuPhu,
                          ),
                        ),
                      if (coLe)
                        Text(
                          '★',
                          style: TextStyle(
                            fontSize: 9,
                            height: 1,
                            color: g.doSon,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Thẻ tóm tắt ngày chọn dính dưới lưới — luôn trong tầm nhìn.
class _TheTomTatDinh extends StatelessWidget {
  const _TheTomTatDinh({required this.ngay, required this.onXemChiTiet});

  final LichNgay ngay;
  final VoidCallback onXemChiTiet;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: g.the,
        border: Border(top: BorderSide(color: g.vienThe)),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${tenThu(ngay.duong)} ${ngayDuongNgan(ngay.duong)}'
                  ' · ${ngay.nhanAm}',
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (ngay.hoangDao != null)
                      ChipHoangHacDao(
                        hoangDao: ngay.hoangDao!,
                        thanNgay: ngay.thanNgay,
                      ),
                    if (ngay.mucDanhGia != null)
                      ChipDanhGiaNgay(muc: ngay.mucDanhGia!),
                    if (ngay.le.isNotEmpty)
                      Text(
                        '★ ${ngay.le.map((l) => l.ten).join(', ')}',
                        style: TextStyle(
                          fontFamily: AppTheme.bodyFont,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: g.doSon,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: onXemChiTiet,
            child: const Text('Xem chi tiết'),
          ),
        ],
      ),
    );
  }
}
