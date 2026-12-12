import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/nav/root_appbar_actions.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/giay_do_components.dart';
import '../logic/dinh_dang_lich.dart';
import '../logic/lich_engine_lan_a.dart';
import '../model/lich_ngay.dart';
import 'doi_ngay_dialog.dart';

/// Màn Lịch tháng Hướng 1: tờ lịch hôm nay, lịch tháng trong thẻ giấy,
/// thẻ gọn khi chọn ngày khác hôm nay. Logic chọn ngày/tháng giữ nguyên.
class LichThangPage extends StatefulWidget {
  const LichThangPage({
    super.key,
    this.engine = const LichEngineLanA(),
    this.homNay,
  });

  final LichEngine engine;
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
    if (d.year < namToiThieu || d.year > namToiDa) return;
    if (d == _ngayChon) {
      _moChiTiet(d);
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
    final homNay = widget.engine.ngay(_homNay);
    final oThang = widget.engine.luoiThang(_namXem, _thangXem);
    final ngayChon = widget.engine.ngay(_ngayChon);
    final rong = MediaQuery.sizeOf(context).width;
    final le = rong >= 380 ? 18.0 : 14.0;

    return Scaffold(
      body: Column(
        children: [
          RootHeader(
            title: 'Lịch',
            subtitle: 'Âm lịch · Vạn niên',
            actions: [
              GiayDoIconButton(
                icon: GiayDoIconType.chuong,
                tooltip: 'Nhắc việc & giỗ',
                onPressed: () => context.push('/lich/bao'),
              ),
              ...rootAppBarActions(context),
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(le, 4, le, 18),
              children: [
                _TheHomNay(ngay: homNay, onTap: () => _moChiTiet(_homNay)),
                const SizedBox(height: 14),
                _HangNutChinh(
                  onDoiNgay: () => showDoiNgayDialog(
                    context,
                    engine: widget.engine,
                    onMoNgay: _moChiTiet,
                  ),
                  onDatNhac: () => context.push('/lich/bao'),
                ),
                const SizedBox(height: 16),
                PaperCard(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 14),
                  child: Column(
                    children: [
                      _ThanhThang(
                        nam: _namXem,
                        thang: _thangXem,
                        luiDuoc: _luiDuoc,
                        tienDuoc: _tienDuoc,
                        onLui: () => _doiThang(-1),
                        onTien: () => _doiThang(1),
                        onHomNay: _veHomNay,
                      ),
                      const SizedBox(height: 2),
                      const _HangThu(),
                      const SizedBox(height: 4),
                      GestureDetector(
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
                      const SizedBox(height: 10),
                      const _ChuThichLich(),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Hoàng đạo và hắc đạo tính theo tháng âm. Lịch đổi ngày '
                  'lúc 00:00, giờ Việt Nam (UTC+7), phạm vi năm '
                  '$namToiThieu–$namToiDa.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontSize: 13.5, height: 20 / 13.5),
                ),
              ],
            ),
          ),
          if (_ngayChon != _homNay)
            _TheTomTatDinh(
              ngay: ngayChon,
              onXemChiTiet: () => _moChiTiet(_ngayChon),
            ),
        ],
      ),
    );
  }
}

class _TheHomNay extends StatelessWidget {
  const _TheHomNay({required this.ngay, required this.onTap});

  final LichNgay ngay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final theme = Theme.of(context);
    final canChi = [
      if (ngay.canChiNgay != null) 'Ngày ${ngay.canChiNgay}',
      if (ngay.canChiThang != null) 'tháng ${ngay.canChiThang}',
      if (ngay.canChiNam != null) 'năm ${ngay.canChiNam}',
    ].join(' · ');
    final trangThai = <Widget>[
      if (ngay.hoangDao != null)
        StatusLabel(
          text:
              '${ngay.hoangDao! ? 'Hoàng đạo' : 'Hắc đạo'}'
              '${ngay.thanNgay == null ? '' : ' · ${ngay.thanNgay}'}',
          color: ngay.hoangDao! ? g.xanhTot : g.chuPhuDam,
          filled: ngay.hoangDao!,
        ),
      if (ngay.mucDanhGia != null)
        StatusLabel(
          text: ngay.mucDanhGia!.nhan,
          color: switch (ngay.mucDanhGia!) {
            MucDanhGiaNgay.tot => g.xanhTot,
            MucDanhGiaNgay.binh => g.chuPhuDam,
            MucDanhGiaNgay.xau => g.doSon,
          },
        ),
      if (ngay.le.isNotEmpty)
        StatusLabel(text: ngay.le.map((l) => l.ten).join(', '), color: g.doSon),
    ];

    return HeroPaperCard(
      onTap: onTap,
      semanticLabel:
          'Hôm nay, ${tenThu(ngay.duong)} ${ngayDuongDayDu(ngay.duong)}, '
          '${ngay.nhanAm}. Chạm để xem chi tiết ngày',
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hôm nay · ${tenThu(ngay.duong)} '
                      '${ngayDuongNgan(ngay.duong)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13.5,
                        height: 20 / 13.5,
                        fontWeight: FontWeight.w600,
                        color: g.vangDam,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Ngày ${ngay.amNgay} tháng ${ngay.amThang}'
                      '${ngay.amNhuan ? ' nhuận' : ''} âm lịch',
                      style: theme.textTheme.titleLarge,
                    ),
                    if (canChi.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        canChi,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 15,
                          height: 22 / 15,
                          color: g.chuPhuDam,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 104),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${ngay.amNgay}',
                    style: TextStyle(
                      fontFamily: AppTheme.displayFont,
                      fontSize: 68,
                      height: 0.95,
                      fontWeight: FontWeight.w700,
                      color: g.doSon,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (trangThai.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: trangThai),
          ],
          if (ngay.gioHoangDao.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Giờ hoàng đạo', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final gio in ngay.gioHoangDao)
                  Semantics(
                    label: 'Giờ ${gio.chi}, ${gio.khungGio}',
                    child: ExcludeSemantics(
                      child: StatusLabel(
                        // Đủ khoảng giờ, rút ":00" cho gọn chip
                        // (vd "Tý · 23–01"); semantics ở trên vẫn
                        // đọc đủ "23:00–01:00" (soát 2010 bug 7).
                        text:
                            '${gio.chi} · '
                            '${gio.khungGio.replaceAll(':00', '')}',
                        color: g.vangDam,
                        compact: true,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HangNutChinh extends StatelessWidget {
  const _HangNutChinh({required this.onDoiNgay, required this.onDatNhac});

  final VoidCallback onDoiNgay;
  final VoidCallback onDatNhac;

  @override
  Widget build(BuildContext context) {
    final doiNgay = GiayDoSecondaryButton(
      label: 'Đổi âm – dương',
      icon: GiayDoIconType.doiNgay,
      onPressed: onDoiNgay,
    );
    final datNhac = GiayDoPrimaryButton(
      label: 'Đặt nhắc việc',
      icon: GiayDoIconType.chuong,
      onPressed: onDatNhac,
    );
    final tiLeChu = MediaQuery.textScalerOf(context).scale(1);
    if (tiLeChu >= 1.3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [doiNgay, const SizedBox(height: 10), datNhac],
      );
    }
    return Row(
      children: [
        Expanded(child: doiNgay),
        const SizedBox(width: 12),
        Expanded(child: datNhac),
      ],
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
  });

  final int nam;
  final int thang;
  final bool luiDuoc;
  final bool tienDuoc;
  final VoidCallback onLui;
  final VoidCallback onTien;
  final VoidCallback onHomNay;

  @override
  Widget build(BuildContext context) {
    final truoc = IconButton(
      icon: GiayDoIcon(
        GiayDoIconType.truoc,
        size: 24,
        color: luiDuoc
            ? context.giayDo.nauMuc
            : context.giayDo.chuPhu.withValues(alpha: 0.45),
      ),
      tooltip: 'Tháng trước',
      onPressed: luiDuoc ? onLui : null,
    );
    final sau = IconButton(
      icon: GiayDoIcon(
        GiayDoIconType.sau,
        size: 24,
        color: tienDuoc
            ? context.giayDo.nauMuc
            : context.giayDo.chuPhu.withValues(alpha: 0.45),
      ),
      tooltip: 'Tháng sau',
      onPressed: tienDuoc ? onTien : null,
    );
    // Không FittedBox: phóng chữ phải to thật; tiêu đề tháng
    // xuống tối đa 2 dòng ở màn hẹp/chữ lớn (soát 2010).
    final tieuDe = Text(
      'Tháng $thang · $nam',
      textAlign: TextAlign.center,
      maxLines: 2,
      style: Theme.of(context).textTheme.titleLarge,
    );
    final homNay = TextButton(
      onPressed: onHomNay,
      style: TextButton.styleFrom(
        minimumSize: const Size(68, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: const Text('Hôm nay'),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 330) {
          return Row(
            children: [
              truoc,
              Expanded(child: tieuDe),
              homNay,
              sau,
            ],
          );
        }
        return Column(
          children: [
            Row(
              children: [
                truoc,
                Expanded(child: tieuDe),
                sau,
              ],
            ),
            homNay,
          ],
        );
      },
    );
  }
}

class _ChuThichLich extends StatelessWidget {
  const _ChuThichLich();

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(fontSize: 13.5, height: 20 / 13.5, color: g.chuPhuDam);
    Widget cham(Color mau, {bool rong = false}) => Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: rong ? Colors.transparent : mau,
        shape: BoxShape.circle,
        border: Border.all(color: mau, width: 1.4),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 7,
      runSpacing: 4,
      children: [
        cham(g.xanhTot),
        Text('Hoàng đạo', style: style),
        Text('·', style: style),
        cham(g.chuPhuDam, rong: true),
        Text('Hắc đạo', style: style),
        Text('·', style: style),
        GiayDoIcon(GiayDoIconType.sao, size: 15, color: g.doSon),
        Text('Ngày lễ', style: style),
      ],
    );
  }
}

class _HangThu extends StatelessWidget {
  const _HangThu();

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
                fontSize: 13.5,
                height: 20 / 13.5,
                fontWeight: FontWeight.w600,
                color: i == 6 ? g.doSon : g.chuPhuDam,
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
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisExtent: 58,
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
    final mauDuong = laHomNay
        ? Colors.white
        : !trongThang
        ? g.chuPhu
        : (laChuNhat || coLe)
        ? g.doSon
        : g.nauMuc;
    final mauAm = laHomNay ? Colors.white : g.chuPhuDam;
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
    if (dangChon) sem.write(', đang chọn');

    return Semantics(
      button: true,
      selected: dangChon,
      label: sem.toString(),
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: laHomNay
                  ? g.doSon
                  : dangChon
                  ? g.theChon
                  : null,
              borderRadius: BorderRadius.circular(14),
              border: dangChon && !laHomNay
                  ? Border.all(color: g.vangNghe, width: 1.4)
                  : null,
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${ngay.duong.day}',
                    style: TextStyle(
                      fontFamily: AppTheme.bodyFont,
                      fontSize: 17,
                      height: 1.08,
                      fontWeight: FontWeight.w600,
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
                        fontSize: 12.5,
                        height: 1.08,
                        color: mauAm,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (ngay.hoangDao != null)
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: ngay.hoangDao!
                                  ? (laHomNay ? Colors.white : g.xanhTot)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: laHomNay
                                    ? Colors.white
                                    : ngay.hoangDao!
                                    ? g.xanhTot
                                    : g.chuPhuDam,
                                width: 1.2,
                              ),
                            ),
                          ),
                        if (coLe) ...[
                          const SizedBox(width: 3),
                          GiayDoIcon(
                            GiayDoIconType.sao,
                            size: 11,
                            color: laHomNay ? Colors.white : g.doSon,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TheTomTatDinh extends StatelessWidget {
  const _TheTomTatDinh({required this.ngay, required this.onXemChiTiet});

  final LichNgay ngay;
  final VoidCallback onXemChiTiet;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final dong1 =
        '${hoaChuDau(tenThu(ngay.duong))} ${ngayDuongNgan(ngay.duong)}';
    final dong2 = [
      ngay.nhanAm,
      if (ngay.hoangDao != null) ngay.hoangDao! ? 'Hoàng đạo' : 'Hắc đạo',
      if (ngay.le.isNotEmpty) ngay.le.map((l) => l.ten).join(', '),
    ].join(' · ');
    return Container(
      decoration: BoxDecoration(
        color: g.theNoi,
        border: Border(top: BorderSide(color: g.vienThe)),
        boxShadow: [
          BoxShadow(
            color: g.bongAm,
            blurRadius: 14,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dong1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  dong2,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontSize: 13.5, height: 20 / 13.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GiayDoPrimaryButton(label: 'Chi tiết', onPressed: onXemChiTiet),
        ],
      ),
    );
  }
}
