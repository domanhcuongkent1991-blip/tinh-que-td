import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/giay_do_components.dart';
import '../logic/dinh_dang_lich.dart';
import '../logic/lich_engine_lan_a.dart';
import '../model/lich_ngay.dart';
import '../widgets/chip_danh_gia.dart';
import 'doi_ngay_dialog.dart';

/// Chi tiết một ngày — Hướng 1 "Giấy dó tinh xảo": thẻ hero số âm to,
/// nhãn hoàng/hắc đạo + mức đánh giá kèm lý do, rồi từng mục trong thẻ
/// giấy (giờ hoàng đạo → nên/tránh theo trực → hướng + tuổi xung hợp →
/// ngày kỵ/lễ/sao → tiết khí/Tết → quy ước). Cuộn được ở 320dp và khi
/// phóng chữ lớn; không đổi dữ liệu/logic lịch.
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
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;
    final chuPhu15 = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 22 / 15,
      color: g.chuPhuDam,
    );
    final chuThich = theme.textTheme.bodySmall?.copyWith(
      fontSize: 13.5,
      height: 20 / 13.5,
    );

    return Scaffold(
      body: Column(
        children: [
          RootHeader(
            title: 'Chi tiết ngày',
            subtitle: laHomNay ? 'Hôm nay' : 'Âm lịch · Vạn niên',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(le, 4, le, 24),
              children: [
                HeroPaperCard(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    children: [
                      Text(
                        '${hoaChuDau(tenThu(ngay.duong))} · '
                        '${ngayDuongDayDu(ngay.duong)}'
                        '${laHomNay ? ' · Hôm nay' : ''}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13.5,
                          height: 20 / 13.5,
                          fontWeight: FontWeight.w600,
                          color: g.vangDam,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Số ngày âm rất to — dấu ấn lịch vạn niên. Co có
                      // kiểm soát như thẻ Hôm nay để phóng chữ 2,0×
                      // không tràn ngang 320dp.
                      Semantics(
                        label: ngay.nhanAm,
                        child: ExcludeSemantics(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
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
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tháng ${ngay.amThang}'
                        '${ngay.amNhuan ? ' nhuận' : ''} '
                        'năm ${ngay.amNam} âm lịch',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      if (ngay.canChiNgay != null ||
                          ngay.canChiThang != null ||
                          ngay.canChiNam != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          [
                            if (ngay.canChiNgay != null)
                              'Ngày ${ngay.canChiNgay}',
                            if (ngay.canChiThang != null)
                              'tháng ${ngay.canChiThang}',
                            if (ngay.canChiNam != null) 'năm ${ngay.canChiNam}',
                            if (ngay.napAmNgay != null)
                              'nạp âm ${ngay.napAmNgay}',
                          ].join(' · '),
                          textAlign: TextAlign.center,
                          style: chuPhu15,
                        ),
                      ],
                      if (ngay.truc != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Trực ${ngay.truc}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                      if (ngay.hoangDao != null || ngay.mucDanhGia != null) ...[
                        const SizedBox(height: 14),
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
                      ],
                    ],
                  ),
                ),

                if (ngay.lyDoDanhGia.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const SectionTitle('Lý do đánh giá'),
                  const SizedBox(height: 10),
                  PaperCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final lyDo in ngay.lyDoDanhGia)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              '• $lyDo',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          'Đánh giá tham khảo theo hoàng đạo, hắc đạo, '
                          'trực và ngày kỵ — không thay việc xem ngày '
                          'theo từng việc cụ thể.',
                          style: chuThich,
                        ),
                      ],
                    ),
                  ),
                ],

                // ── Giờ hoàng đạo ──
                if (ngay.gioHoangDao.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const SectionTitle('Giờ hoàng đạo'),
                  const SizedBox(height: 10),
                  PaperCard(
                    child: _LuoiGioHoangDao(
                      cacGio: ngay.gioHoangDao,
                      laHomNay: laHomNay,
                      dangChay: _gioDangChay,
                    ),
                  ),
                ],

                // ── Nên / tránh theo trực ──
                if (ngay.nenLam.isNotEmpty || ngay.nenTranh.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  SectionTitle(
                    ngay.truc == null
                        ? 'Việc nên làm và nên tránh (tham khảo)'
                        : 'Theo trực ${ngay.truc} (tham khảo)',
                  ),
                  const SizedBox(height: 10),
                  PaperCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (ngay.nenLam.isNotEmpty) ...[
                          Text(
                            'Nên làm',
                            style: theme.textTheme.titleSmall?.copyWith(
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
                          const SizedBox(height: 12),
                          Text(
                            'Nên tránh',
                            style: theme.textTheme.titleSmall?.copyWith(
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
                ],

                // ── Hướng xuất hành + tuổi xung/hợp ──
                if (ngay.huongHyThan != null ||
                    ngay.huongTaiThan != null ||
                    ngay.huongHacThan != null ||
                    ngay.tuoiXung.isNotEmpty ||
                    ngay.tuoiHop.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const SectionTitle('Hướng xuất hành · Tuổi xung hợp'),
                  const SizedBox(height: 10),
                  PaperCard(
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
                          _DongNhan(
                            'Tuổi hợp (theo chi)',
                            ngay.tuoiHop.join(', '),
                          ),
                      ],
                    ),
                  ),
                ],

                // ── Kỵ / lễ / sao ──
                if (ngay.ngayKy.isNotEmpty ||
                    ngay.le.isNotEmpty ||
                    ngay.saoTot.isNotEmpty ||
                    ngay.saoXau.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const SectionTitle('Ngày kỵ · Lễ · Sao'),
                  const SizedBox(height: 10),
                  PaperCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final leNgay in ngay.le)
                          _DongNhan(
                            leNgay.laNgayNghi ? 'Ngày nghỉ lễ' : 'Ngày lễ',
                            leNgay.ten,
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
                ],

                // ── Tiết khí + đếm ngược Tết ──
                if (ngay.tietKhiHienTai != null ||
                    ngay.tietKhiKeTiep != null ||
                    ngay.soNgayDenTet != null) ...[
                  const SizedBox(height: 20),
                  const SectionTitle('Tiết khí · Tết'),
                  const SizedBox(height: 10),
                  PaperCard(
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
                ],

                // ── Tứ trụ + quy ước ──
                const SizedBox(height: 20),
                if (ngay.tuTru != null) ...[
                  Text(
                    'Tứ trụ (năm đổi Lập Xuân): ${ngay.tuTru}',
                    style: chuPhu15,
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  'Quy ước: hoàng đạo và hắc đạo tính theo tháng âm, '
                  'trực tính theo tháng tiết; lịch đổi ngày lúc 00:00. '
                  'Kỳ Môn đổi ngày lúc 23:00 nên tối muộn hai màn có '
                  'thể lệch một ngày. Đánh giá ngày chỉ để tham khảo.',
                  style: chuThich,
                ),
                const SizedBox(height: 16),
                GiayDoSecondaryButton(
                  label: 'Đổi âm – dương',
                  icon: GiayDoIconType.doiNgay,
                  onPressed: () => showDoiNgayDialog(
                    context,
                    engine: engine,
                    ngayDuongBanDau: ngay.duong,
                    onMoNgay: (d) => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            LichChiTietPage(ngayDuong: d, engine: engine),
                      ),
                    ),
                  ),
                ),
              ],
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

/// Dòng nhãn–giá trị; màn hẹp hoặc phóng chữ lớn thì nhãn xếp trên
/// giá trị thay vì bóp cột giá trị.
class _DongNhan extends StatelessWidget {
  const _DongNhan(this.nhan, this.giaTri);

  final String nhan;
  final String giaTri;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final theme = Theme.of(context);
    final nhanStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w600,
      color: g.chuPhuDam,
    );
    final giaTriStyle = theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final xepDoc =
              constraints.maxWidth < 300 ||
              MediaQuery.textScalerOf(context).scale(1) >= 1.3;
          if (xepDoc) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nhan, style: nhanStyle),
                const SizedBox(height: 2),
                Text(giaTri, style: giaTriStyle),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 150, child: Text(nhan, style: nhanStyle)),
              const SizedBox(width: 12),
              Expanded(child: Text(giaTri, style: giaTriStyle)),
            ],
          );
        },
      ),
    );
  }
}

/// Nhãn một giờ hoàng đạo; giờ đang chạy tô đầy kèm chữ "đang chạy",
/// không chỉ dựa vào màu. Nhãn trạng thái, không bấm được.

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
                          ? _NhanGioHoangDao(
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

class _NhanGioHoangDao extends StatelessWidget {
  const _NhanGioHoangDao({required this.gio, required this.dangChay});

  final GioHoangDao gio;
  final bool dangChay;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return Semantics(
      label: 'Giờ ${gio.chi} ${gio.khungGio}${dangChay ? ', đang chạy' : ''}',
      child: ExcludeSemantics(
        child: StatusLabel(
          text: '${gio.chi} ${gio.khungGio}${dangChay ? ' · đang chạy' : ''}',
          color: g.xanhTot,
          filled: dangChay,
        ),
      ),
    );
  }
}
