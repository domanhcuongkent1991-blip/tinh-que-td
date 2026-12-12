import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../logic/dinh_dang_lich.dart';
import '../logic/lich_engine_lan_a.dart';
import '../model/lich_ngay.dart';
import '../widgets/chip_danh_gia.dart';
import 'doi_ngay_dialog.dart';

/// Chi tiết một ngày — số ÂM to (mẫu A đã duyệt, quyết C4), dương ở
/// dòng trên. Thứ tự cuộn theo ưu tiên phản biện 2.4: khối ngày + chip
/// hoàng/hắc & 3 mức kèm lý do → giờ hoàng đạo → nên/tránh theo trực →
/// hướng + tuổi xung → kỵ/lễ/tiết khí/Tết → tứ trụ dòng phụ → quy ước.
/// Không có nút đặt lịch báo đợt này (đợt 2 mới có, không vẽ nút chết).
class LichChiTietPage extends StatelessWidget {
  const LichChiTietPage({
    super.key,
    required this.ngayDuong,
    this.engine = const LichEngineLanA(),
    this.bayGio,
  });

  final DateTime ngayDuong;
  final LichEngine engine;

  /// Thời điểm hiện tại để tô giờ hoàng đạo đang chạy (test ghim).
  final DateTime? bayGio;

  @override
  Widget build(BuildContext context) {
    final ngay = engine.ngay(ngayDuong);
    final now = bayGio ?? DateTime.now();
    final laHomNay =
        ngay.duong.year == now.year &&
        ngay.duong.month == now.month &&
        ngay.duong.day == now.day;
    final g = context.giayDo;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết ngày')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // ── Khối ngày: eyebrow dương (nâu phụ, không vàng nghệ) ──
          Text(
            '${tenThu(ngay.duong).toUpperCase()} · '
            '${ngayDuongDayDu(ngay.duong).toUpperCase()}'
            '${laHomNay ? ' · HÔM NAY' : ''}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.bodyFont,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
              color: g.chuPhu,
            ),
          ),
          const SizedBox(height: 4),
          // Số ngày ÂM rất to — dấu ấn lịch vạn niên.
          Semantics(
            label: ngay.nhanAm,
            child: Text(
              '${ngay.amNgay}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.displayFont,
                fontSize: 84,
                height: 1,
                fontWeight: FontWeight.w700,
                color: g.doSon,
              ),
            ),
          ),
          Text(
            'Tháng ${ngay.amThang}${ngay.amNhuan ? ' nhuận' : ''} '
            'năm ${ngay.amNam} âm lịch',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          if (ngay.canChiNgay != null ||
              ngay.canChiThang != null ||
              ngay.canChiNam != null) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (ngay.canChiNgay != null) 'Ngày ${ngay.canChiNgay}',
                if (ngay.canChiThang != null) 'tháng ${ngay.canChiThang}',
                if (ngay.canChiNam != null) 'năm ${ngay.canChiNam}',
                if (ngay.napAmNgay != null) 'nạp âm ${ngay.napAmNgay}',
              ].join(' · '),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: g.chuPhu),
            ),
          ],
          if (ngay.truc != null) ...[
            const SizedBox(height: 2),
            Text(
              'Trực ${ngay.truc}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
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
          if (ngay.lyDoDanhGia.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lý do đánh giá', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    for (final lyDo in ngay.lyDoDanhGia)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• $lyDo',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    Text(
                      'Đánh giá tham khảo theo hoàng/hắc đạo, trực và '
                      'ngày kỵ — không thay xem ngày theo việc cụ thể.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],

          // ── Giờ hoàng đạo ──
          if (ngay.gioHoangDao.isNotEmpty) ...[
            const SizedBox(height: 16),
            _MucTieuDe('Giờ hoàng đạo'),
            const SizedBox(height: 8),
            _LuoiGioHoangDao(
              cacGio: ngay.gioHoangDao,
              laHomNay: laHomNay,
              dangChay: _gioDangChay,
            ),
          ],

          // ── Nên / tránh theo trực ──
          if (ngay.nenLam.isNotEmpty || ngay.nenTranh.isNotEmpty) ...[
            const SizedBox(height: 16),
            _MucTieuDe(
              ngay.truc == null
                  ? 'Việc nên làm / nên tránh (tham khảo)'
                  : 'Theo trực ${ngay.truc} (tham khảo)',
            ),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ngay.nenLam.isNotEmpty) ...[
                      Text(
                        'Nên làm',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: g.xanhTot,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ngay.nenLam.join(' · '),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                    if (ngay.nenTranh.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Nên tránh',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: g.doSon,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ngay.nenTranh.join(' · '),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],

          // ── Hướng xuất hành + tuổi xung/hợp ──
          if (ngay.huongHyThan != null ||
              ngay.huongTaiThan != null ||
              ngay.huongHacThan != null ||
              ngay.tuoiXung.isNotEmpty ||
              ngay.tuoiHop.isNotEmpty) ...[
            const SizedBox(height: 16),
            _MucTieuDe('Hướng xuất hành · tuổi xung hợp'),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ngay.huongHyThan != null)
                      _DongNhan('Hỷ thần', ngay.huongHyThan!),
                    if (ngay.huongTaiThan != null)
                      _DongNhan('Tài thần', ngay.huongTaiThan!),
                    if (ngay.huongHacThan != null)
                      _DongNhan('Hạc thần (kiêng)', ngay.huongHacThan!),
                    if (ngay.tuoiXung.isNotEmpty)
                      _DongNhan(
                        'Tuổi xung (theo chi)',
                        ngay.tuoiXung.join(', '),
                      ),
                    if (ngay.tuoiHop.isNotEmpty)
                      _DongNhan('Tuổi hợp (theo chi)', ngay.tuoiHop.join(', ')),
                  ],
                ),
              ),
            ),
          ],

          // ── Kỵ / lễ / sao ──
          if (ngay.ngayKy.isNotEmpty ||
              ngay.le.isNotEmpty ||
              ngay.saoTot.isNotEmpty ||
              ngay.saoXau.isNotEmpty) ...[
            const SizedBox(height: 16),
            _MucTieuDe('Ngày kỵ · lễ · sao'),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final le in ngay.le)
                      _DongNhan(
                        le.laNgayNghi ? 'Ngày nghỉ lễ' : 'Ngày lễ',
                        le.ten,
                      ),
                    if (ngay.ngayKy.isNotEmpty)
                      _DongNhan('Ngày kỵ dân gian', ngay.ngayKy.join(', ')),
                    if (ngay.saoTot.isNotEmpty)
                      _DongNhan('Sao tốt', ngay.saoTot.join(', ')),
                    if (ngay.saoXau.isNotEmpty)
                      _DongNhan('Sao xấu', ngay.saoXau.join(', ')),
                  ],
                ),
              ),
            ),
          ],

          // ── Tiết khí + đếm ngược Tết ──
          if (ngay.tietKhiHienTai != null ||
              ngay.tietKhiKeTiep != null ||
              ngay.soNgayDenTet != null) ...[
            const SizedBox(height: 16),
            _MucTieuDe('Tiết khí · Tết'),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ngay.tietKhiHienTai != null)
                      _DongNhan('Tiết khí hiện tại', ngay.tietKhiHienTai!),
                    if (ngay.tietKhiKeTiep != null)
                      _DongNhan(
                        'Tiết kế tiếp',
                        ngay.ngayGiaoTietKeTiep == null
                            ? ngay.tietKhiKeTiep!
                            : '${ngay.tietKhiKeTiep} · '
                                  '${ngayDuongNgan(ngay.ngayGiaoTietKeTiep!)}',
                      ),
                    if (ngay.soNgayDenTet != null)
                      _DongNhan(
                        'Đếm ngược Tết',
                        ngay.soNgayDenTet == 0
                            ? 'Hôm nay là mùng 1 Tết'
                            : 'Còn ${ngay.soNgayDenTet} ngày'
                                  '${ngay.ngayDuongTet == null ? '' : ' · Tết ${ngayDuongNgan(ngay.ngayDuongTet!)}'}',
                      ),
                  ],
                ),
              ),
            ),
          ],

          // ── Tứ trụ dòng phụ + quy ước ──
          const SizedBox(height: 16),
          if (ngay.tuTru != null) ...[
            Text(
              'Tứ trụ (năm đổi Lập Xuân): ${ngay.tuTru}',
              style: theme.textTheme.bodyMedium?.copyWith(color: g.chuPhu),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            'Quy ước: hoàng/hắc đạo theo tháng âm, trực theo tháng tiết; '
            'lịch đổi ngày lúc 0:00 (Kỳ Môn đổi 23:00 nên tối muộn hai '
            'tab có thể lệch một ngày). Đánh giá ngày chỉ tham khảo.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Đổi ngày âm ↔ dương'),
            onPressed: () => showDoiNgayDialog(
              context,
              engine: engine,
              ngayDuongBanDau: ngay.duong,
              onMoNgay: (d) => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => LichChiTietPage(ngayDuong: d, engine: engine),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _gioDangChay(GioHoangDao gio) {
    final now = bayGio ?? DateTime.now();
    final phan = gio.khungGio.split('–');
    if (phan.length != 2) return false;
    int? phut(String s) {
      final p = s.trim().split(':');
      if (p.length != 2) return null;
      final h = int.tryParse(p[0]);
      final m = int.tryParse(p[1]);
      return (h == null || m == null) ? null : h * 60 + m;
    }

    final dau = phut(phan[0]);
    final cuoi = phut(phan[1]);
    if (dau == null || cuoi == null) return false;
    final hienTai = now.hour * 60 + now.minute;
    // Giờ Tý 23:00–01:00 vắt qua nửa đêm.
    return cuoi > dau
        ? (hienTai >= dau && hienTai < cuoi)
        : (hienTai >= dau || hienTai < cuoi);
  }
}

class _MucTieuDe extends StatelessWidget {
  const _MucTieuDe(this.tieuDe);

  final String tieuDe;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return Row(
      children: [
        // Vàng nghệ chỉ làm đường kẻ trang trí, không làm chữ.
        Container(width: 18, height: 2.5, color: g.vangNghe),
        const SizedBox(width: 8),
        Expanded(
          child: Text(tieuDe, style: Theme.of(context).textTheme.titleMedium),
        ),
      ],
    );
  }
}

class _DongNhan extends StatelessWidget {
  const _DongNhan(this.nhan, this.giaTri);

  final String nhan;
  final String giaTri;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              nhan,
              style: theme.textTheme.bodyMedium?.copyWith(color: g.chuPhu),
            ),
          ),
          Expanded(child: Text(giaTri, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// Lưới giờ hoàng đạo: 2 cột BẰNG NHAU thật sự (mép dọc thẳng hàng,
/// sửa lỗi máy thật 12/12/2026 — Wrap cũ cho khung rộng theo chữ nên
/// hai cột lệch dọc). Phóng chữ lớn (>1,6×) hoặc khổ rất hẹp thì
/// 1 cột để không cắt giờ; khung cao lên có kiểm soát khi chữ xuống
/// dòng, hai khung cùng hàng cao bằng nhau (IntrinsicHeight).
class _LuoiGioHoangDao extends StatelessWidget {
  const _LuoiGioHoangDao({
    required this.cacGio,
    required this.laHomNay,
    required this.dangChay,
  });

  final List<GioHoangDao> cacGio;
  final bool laHomNay;
  final bool Function(GioHoangDao) dangChay;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, rangBuoc) {
        final tyLeChu = MediaQuery.textScalerOf(context).scale(1);
        final soCot = (rangBuoc.maxWidth < 300 || tyLeChu > 1.6) ? 1 : 2;
        // Table + cột Flex bằng nhau: mép dọc thẳng hàng tuyệt đối,
        // ô cùng hàng cao bằng nhau kể cả khi chữ một ô xuống dòng.
        return Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.fill,
          columnWidths: {
            for (var c = 0; c < soCot; c++) c: const FlexColumnWidth(),
          },
          children: [
            for (var i = 0; i < cacGio.length; i += soCot)
              TableRow(
                children: [
                  for (var c = 0; c < soCot; c++)
                    Padding(
                      padding: EdgeInsets.only(
                        left: c == 0 ? 0 : 4,
                        right: c == soCot - 1 ? 0 : 4,
                        bottom: i + soCot < cacGio.length ? 8 : 0,
                      ),
                      child: i + c < cacGio.length
                          ? _ChipGioTot(
                              gio: cacGio[i + c],
                              dangChay: laHomNay && dangChay(cacGio[i + c]),
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _ChipGioTot extends StatelessWidget {
  const _ChipGioTot({required this.gio, required this.dangChay});

  final GioHoangDao gio;
  final bool dangChay;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return Semantics(
      label: 'Giờ ${gio.chi} ${gio.khungGio}${dangChay ? ', đang chạy' : ''}',
      child: Container(
        alignment: Alignment.center,
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: dangChay ? g.xanhTot : g.the,
          border: Border.all(color: g.xanhTot, width: 1.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${gio.chi} ${gio.khungGio}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.bodyFont,
            fontSize: 13,
            fontWeight: dangChay ? FontWeight.w700 : FontWeight.w600,
            // Trắng trên xanh tốt 6,39:1; xanh trên thẻ 5,92:1.
            color: dangChay
                ? Theme.of(context).colorScheme.onTertiary
                : g.xanhTot,
          ),
        ),
      ),
    );
  }
}
