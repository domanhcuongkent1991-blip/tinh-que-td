import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/kymon_dien_giai_repository.dart';
import '../data/kymon_thap_can_khac_ung.dart';
import '../logic/kymon_controller.dart';
import '../logic/kymon_engine.dart';
import '../logic/kymon_goi_y.dart';
import '../logic/kymon_prompts.dart';
import '../model/kymon_model.dart';
import '../model/kymon_ten.dart';
import '../../core/ai/ai_race_guard.dart';
import '../../core/ai/ai_service.dart';
import '../../core/ai/luan_giai_json.dart';
import '../../core/settings/settings_repository.dart';
import 'cung_chi_tiet_page.dart';
import 'widgets/dich_ma_horse_icon.dart';
import 'widgets/o_cung_kymon.dart';

/// 1 cách cục để hiển thị dưới bàn (đợt 1: chỉ Phục Ngâm / Phản
/// Ngâm). [soCung] null = cách cục toàn bàn (Phản Ngâm — sao/môn
/// đến cung đối diện cung gốc; [ten] khi đó kèm mức, vd
/// "Phản Ngâm (chỉ môn)").
class KyMonCachCucHienThi {
  const KyMonCachCucHienThi({
    required this.ten,
    required this.soCung,
    required this.tomTat,
    required this.catHung,
    this.dienGiai,
  });

  final String ten;
  final int? soCung;
  final String tomTat;

  /// Nhãn truyền thống: "Cát" hoặc "Hung".
  final String catHung;
  final String? dienGiai;

  factory KyMonCachCucHienThi.fromJson(Map<String, dynamic> json) =>
      KyMonCachCucHienThi(
        ten: json['ten'] as String,
        soCung: json['soCung'] as int?,
        tomTat: json['tomTat'] as String,
        catHung: json['catHung'] as String,
        dienGiai: json['dienGiai'] as String?,
      );
}

/// 1 gợi ý hướng / khung giờ để hiển thị (thang điểm tự đề xuất —
/// KHÔNG hiện điểm số ra UI, theo thiết kế §4.5).
class KyMonGoiYHienThi {
  const KyMonGoiYHienThi({required this.tieuDe, required this.giaiThich});

  final String tieuDe;
  final String giaiThich;

  factory KyMonGoiYHienThi.fromJson(Map<String, dynamic> json) =>
      KyMonGoiYHienThi(
        tieuDe: json['tieuDe'] as String,
        giaiThich: json['giaiThich'] as String,
      );
}

/// Màn bàn Kỳ Môn 3×3 (thiết kế §4.1–§4.2).
///
/// Gồm: khối thông tin bàn, dải phiếu đầu bàn gọn (2 dòng, theo mẫu
/// tuvivietnam.vn B7 — phân tích §3.5), bàn 3×3 lưới viền chung
/// mỏng không khe hở (Nam trên), dòng chú giải huy hiệu dưới bàn,
/// cách cục Phục/Phản Ngâm dưới bàn, gợi ý 3 hướng + 3 khung giờ,
/// nút diễn giải AI và nút "Cách lập bàn này". Bấm cung mở bottom
/// sheet chi tiết cung.
///
/// Dữ liệu hiển thị thật được tính từ [ban] khi không truyền tường
/// minh: cách cục từ `cach_cuc.json` ([KyMonCachCucRepository]),
/// gợi ý từ [KyMonGoiY], AI qua [KyMonPrompts] +
/// [LuanGiaiJson.tryParse] + [KyMonController.ghiLuanGiaiAI].
/// Các tham số [cachCuc]/[goiYHuong]/[goiYGio]/[onLuanGiaiAI] chỉ
/// là điểm chèn cho test — truyền vào thì dùng giá trị đó thay
/// cho dữ liệu tính thật.
class BanPage extends ConsumerStatefulWidget {
  const BanPage({
    super.key,
    this.ban,
    this.cachCuc = const [],
    this.goiYHuong = const [],
    this.goiYGio = const [],
    this.onLuanGiaiAI,
  });

  /// Bàn đã lập; null = chưa có bàn (vd mở route trực tiếp).
  final KyMonBan? ban;

  /// Cách cục đợt 1 — rỗng = tự tính thật từ bàn.
  final List<KyMonCachCucHienThi> cachCuc;

  /// 3 hướng + 3 khung giờ tốt nhất — rỗng = tự tính thật từ bàn.
  final List<KyMonGoiYHienThi> goiYHuong;
  final List<KyMonGoiYHienThi> goiYGio;

  /// Callback nút diễn giải AI — null = chạy luồng AI thật.
  final VoidCallback? onLuanGiaiAI;

  @override
  ConsumerState<BanPage> createState() => _BanPageState();
}

class _BanPageState extends ConsumerState<BanPage> {
  /// Mức zoom bàn — nút +/−/đặt lại đơn giản (đợt 1, không chụm 2 ngón).
  double _zoom = 1;

  static const _buocZoom = 1.25;
  static const _zoomMin = 0.8;
  static const _zoomMax = 2.0;

  /// Cách cục tính thật (null = đang nạp `cach_cuc.json`).
  List<KyMonCachCucHienThi>? _cachCucThat;

  /// Gợi ý đã tính cho bàn hiện tại (tính 1 lần/bàn).
  KyMonBan? _banDaTinh;
  List<KyMonGoiYHienThi> _goiYHuongThat = const [];
  List<KyMonGoiYHienThi> _goiYGioThat = const [];

  /// Diễn giải AI đã parse xong (null = chưa gọi / gọi hỏng).
  LuanGiaiJson? _ketQuaAI;
  final _aiGuard = AiRaceGuard();
  bool get _aiDangChay => _aiGuard.dangChay;

  @override
  void initState() {
    super.initState();
    _napCachCucNeuCan();
  }

  @override
  void didUpdateWidget(BanPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ban != oldWidget.ban) {
      _aiGuard.voHieuHoa(); // AI bàn cũ không hiện/lưu sang bàn mới (S13)
      _banDaTinh = null;
      _cachCucThat = null;
      _ketQuaAI = null;
      _napCachCucNeuCan();
    }
  }

  /// Nạp bảng cách cục rồi phát hiện Phục/Phản Ngâm từ bàn.
  /// Lỗi nạp thì ẩn mục cách cục — không chặn xem bàn.
  void _napCachCucNeuCan() {
    final ban = widget.ban;
    if (ban == null || widget.cachCuc.isNotEmpty) return;
    KyMonCachCucRepository.load()
        .then((bang) {
          if (!mounted || !identical(widget.ban, ban)) return;
          setState(() {
            _cachCucThat = [
              for (final (soCung: so, cachCuc: cc, muc: muc)
                  in KyMonCachCucRepository.phatHien(ban, bang))
                KyMonCachCucHienThi(
                  // Phản Ngâm hiện rõ mức: chỉ sao / chỉ môn /
                  // cả sao lẫn môn.
                  ten: muc == null ? cc.ten : '${cc.ten} ($muc)',
                  soCung: so,
                  tomTat: cc.tomTat,
                  // Phục Ngâm (trì trệ, việc lặp lại) và Phản Ngâm
                  // (biến động) đều là chiều bất lợi — truyền thống
                  // cho là hung (xem `cach_cuc.json`).
                  catHung: 'Hung',
                  dienGiai: cc.doan.join('\n\n'),
                ),
            ];
          });
        })
        .catchError((_) {
          if (mounted && identical(widget.ban, ban)) {
            setState(() => _cachCucThat = const []);
          }
        });
  }

  List<KyMonCachCucHienThi> get _cachCuc =>
      widget.cachCuc.isNotEmpty ? widget.cachCuc : (_cachCucThat ?? const []);

  /// Tính gợi ý cho bàn hiện tại (1 lần/bàn).
  void _tinhGoiYNeuCan() {
    final ban = widget.ban;
    if (ban == null || identical(_banDaTinh, ban)) return;
    _banDaTinh = ban;
    _goiYHuongThat = [
      for (final g in KyMonGoiY.goiYPhuongHuong(ban).take(3))
        KyMonGoiYHienThi(
          tieuDe: 'Hướng ${g.huong} (${tenCung(g.soCung)} ${g.soCung})',
          giaiThich: _lyDoKhongDiem(g.lyDo),
        ),
    ];
    _goiYGioThat = [
      for (final k in KyMonGoiY.goiYKhungGio(
        ban.input,
        lapBan: (dt) => KyMonEngine.lap(KyMonInput(thoiDiem: dt)),
      ).take(3))
        KyMonGoiYHienThi(
          tieuDe:
              'Giờ ${tenChi[((k.tu.hour + 1) % 24) ~/ 2]} '
              '(${_hhmm(k.tu)}–${_hhmm(k.den)})',
          // Nối phần ghi chú của lyDo (vd bàn đổi trong khung do
          // giao tiết khí) vào giải thích — bỏ dòng đầu lyDo vì đã
          // trùng tiêu đề + hướng tốt nhất; lược điểm số như gợi ý
          // hướng. Trước đây lyDo bị bỏ nên ghi chú không hiện
          // (bug N1 soát 12/12/2026).
          giaiThich: [
            'Hướng tốt nhất ${k.huongTotNhat}.',
            if (k.lyDo.length > 1) _lyDoKhongDiem(k.lyDo.skip(1).toList()),
          ].join(' '),
        ),
    ];
  }

  List<KyMonGoiYHienThi> get _goiYHuong {
    _tinhGoiYNeuCan();
    return widget.goiYHuong.isNotEmpty ? widget.goiYHuong : _goiYHuongThat;
  }

  List<KyMonGoiYHienThi> get _goiYGio {
    _tinhGoiYNeuCan();
    return widget.goiYGio.isNotEmpty ? widget.goiYGio : _goiYGioThat;
  }

  /// Bỏ các mảnh điểm số "(+2)"/"(−1)" khỏi lý do — thiết kế §4.5:
  /// thang điểm là biến nội bộ để xếp hạng, không hiện điểm số ra UI.
  /// (Prompt AI vẫn giữ nguyên lý do đủ điểm — chỉ UI lược bỏ.)
  static String _lyDoKhongDiem(List<String> lyDo) =>
      lyDo.map((s) => s.replaceAll(RegExp(r' \([+−-]\d+\)'), '')).join('; ');

  static String _hhmm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';

  void _datZoom(double zoom) {
    setState(() => _zoom = zoom.clamp(_zoomMin, _zoomMax));
  }

  @override
  Widget build(BuildContext context) {
    final ban = widget.ban;
    return Scaffold(
      appBar: AppBar(title: const Text('Bàn Kỳ Môn')),
      body: ban == null
          ? _choChuaCoBan(context)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _khoiThongTinBan(context, ban),
                  const SizedBox(height: 12),
                  _hangZoom(context),
                  const SizedBox(height: 8),
                  Text(
                    'Nam trên · Bắc dưới — theo Lạc Thư, ngược bản đồ thường',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _phieuDauBan(context, ban),
                  const SizedBox(height: 8),
                  _ban3x3(context, ban),
                  const SizedBox(height: 6),
                  _chuGiaiHuyHieu(context),
                  const SizedBox(height: 20),
                  _mucKhacUng(context, ban),
                  if (_cachCuc.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _mucCachCuc(context),
                  ],
                  if (_goiYHuong.isNotEmpty || _goiYGio.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _mucGoiY(context),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: _aiDangChay
                              ? null
                              : () => _luanGiaiAI(context),
                          child: _aiDangChay
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Diễn giải AI'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => showCachLapBanDialog(context),
                          child: const Text('Cách lập bàn này'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kNhacRiengTuAI,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (_ketQuaAI != null) ...[
                    const SizedBox(height: 20),
                    _theLuanGiaiAI(context),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            ),
    );
  }

  Widget _choChuaCoBan(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Chưa có bàn để hiển thị.'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text('Về trang lập bàn'),
          ),
        ],
      ),
    ),
  );

  /// Khối thông tin bàn (§1.2): phương pháp, tiết khí + giờ giao tiết,
  /// bát tự, trực phù/sử, không vong 4 cặp, cục, nguyên, múi giờ.
  Widget _khoiThongTinBan(BuildContext context, KyMonBan ban) {
    final gioXem = ban.input.thoiDiem;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _hangThongTin(context, 'Phương pháp', 'Chuyển Bàn – Sách Bổ'),
            _hangThongTin(
              context,
              'Tiết khí',
              '${tenVietTiet(ban.tiet)} '
                  '(giao ${_dinhDangGioPhutGiay(ban.gioGiaoTiet)})',
            ),
            _hangThongTin(context, 'Bát tự', batTu(ban)),
            _hangThongTin(context, 'Không vong', _khongVong(ban)),
            _hangThongTin(context, 'Trực phù', nhanTrucPhu(ban)),
            _hangThongTin(context, 'Trực sử', nhanTrucSu(ban)),
            _hangThongTin(
              context,
              'Cục',
              '${moTaCuc(ban)} · ${tenVietNguyen(ban.nguyen)}',
            ),
            _hangThongTin(
              context,
              'Giờ xem',
              '${_haiChuSo(gioXem.hour)}:${_haiChuSo(gioXem.minute)} '
                  'ngày ${gioXem.day}/${gioXem.month}/${gioXem.year} '
                  '(giờ đồng hồ VN, UTC+7)',
            ),
          ],
        ),
      ),
    );
  }

  String _khongVong(KyMonBan ban) {
    const nhan = ['Năm', 'Tháng', 'Ngày', 'Giờ'];
    final phan = <String>[];
    for (var i = 0; i < ban.khongVong.length && i < 4; i++) {
      final cap = ban.khongVong[i];
      if (cap.length >= 2) {
        phan.add('${nhan[i]} ${tenChi[cap[0]]} ${tenChi[cap[1]]}');
      }
    }
    return phan.join(' · ');
  }

  Widget _hangThongTin(BuildContext context, String nhan, String giaTri) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(nhan, style: TextStyle(color: colors.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(
              giaTri,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hangZoom(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        icon: const Icon(Icons.zoom_out),
        tooltip: 'Thu nhỏ',
        onPressed: () => _datZoom(_zoom / _buocZoom),
      ),
      SizedBox(
        width: 56,
        child: Text(
          '${(_zoom * 100).round()}%',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
      IconButton(
        icon: const Icon(Icons.zoom_in),
        tooltip: 'Phóng to',
        onPressed: () => _datZoom(_zoom * _buocZoom),
      ),
      const SizedBox(width: 8),
      TextButton(onPressed: () => _datZoom(1), child: const Text('Đặt lại')),
    ],
  );

  /// Dải phiếu đầu bàn gọn (phân tích §3.5) — 2 dòng, chữ nhỏ, căn
  /// giữa, ngay trên bàn 3×3, như phiếu đầu của mẫu tuvivietnam.vn:
  /// dòng 1 giờ lập + tiết khí (+ giờ giao tiết, có sẵn trong model)
  /// + cục; dòng 2 nguyên + trực phù/sử + không vong giờ.
  ///
  /// Giữ ngắn: giờ giao tiết chỉ lấy giờ:phút (ngày giao tiết đầy
  /// đủ đã có trong khối thông tin bàn phía trên); trực phù/sử/
  /// không vong dùng ký hiệu ★/◆/○ đúng như dòng chú giải dưới
  /// bàn — không viết dài "Trực phù: … Lạc Cung …" như khối thông
  /// tin. Nếu không vong giờ thiếu dữ liệu thì bỏ đoạn đó thay vì
  /// hiện trống.
  ///
  /// KHÔNG cắt chữ (sửa P0 đối chiếu 12/12/2026): trước đây cả 2
  /// dòng `maxLines: 1` + ellipsis nên máy cỡ chữ lớn bị cắt mất
  /// "Âm Độn Nhất Cục" và "○ Thân Dậu". Nay mỗi dòng được xuống
  /// dòng tự do (không maxLines, không ellipsis) — màn hẹp/cỡ chữ
  /// lớn thì phiếu cao thêm, thông tin luôn hiện đủ. Tên cục ghi
  /// đầy đủ dạng chữ ("Âm Độn Nhất Cục") như bàn mẫu đối chiếu,
  /// không ghi tắt "Âm độn 1 cục" như khối thông tin.
  Widget _phieuDauBan(BuildContext context, KyMonBan ban) {
    final colors = Theme.of(context).colorScheme;
    final gioXem = ban.input.thoiDiem;
    final giao = ban.gioGiaoTiet;
    final dong1 =
        '${_haiChuSo(gioXem.hour)}:${_haiChuSo(gioXem.minute)} · '
        '${gioXem.day}/${gioXem.month}/${gioXem.year} · '
        '${tenVietTiet(ban.tiet)} '
        '(giao ${_haiChuSo(giao.hour)}:${_haiChuSo(giao.minute)}) · '
        '${_tenCucDayDu(ban)}';
    final khongVongGio = _khongVongGio(ban);
    final dong2 =
        '${tenVietNguyen(ban.nguyen)} · '
        '★ ${ban.trucPhuTinh == null ? 'Trực Phù' : tenVietTinh(ban.trucPhuTinh!)} '
        '${ban.cungGio} · '
        '◆ ${_tenMonTrucSuNgan(ban)} Môn ${ban.cungTrucSu}'
        '${khongVongGio.isEmpty ? '' : ' · ○ $khongVongGio'}';
    return Column(
      key: const Key('phieu-dau-ban'),
      children: [
        Text(
          dong1,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          dong2,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
        ),
      ],
    );
  }

  /// Tên cửa trực sử dạng ngắn cho phiếu đầu bàn — cùng ngoại lệ
  /// P = 5 ("Trung Môn") như [nhanTrucSu] trong `kymon_ten.dart`.
  String _tenMonTrucSuNgan(KyMonBan ban) =>
      ban.cungTrucPhu == 5 ? 'Trung' : tenVietMon(ban.trucSuMon);

  /// Tên cục đầy đủ dạng chữ cho phiếu đầu bàn: "Âm Độn Nhất Cục"
  /// … "Dương Độn Cửu Cục" (khối thông tin vẫn ghi tắt "Âm độn 1
  /// cục" qua [moTaCuc]).
  String _tenCucDayDu(KyMonBan ban) {
    const soChu = [
      'Nhất',
      'Nhị',
      'Tam',
      'Tứ',
      'Ngũ',
      'Lục',
      'Thất',
      'Bát',
      'Cửu',
    ];
    final so = ban.cuc >= 1 && ban.cuc <= 9 ? soChu[ban.cuc - 1] : '${ban.cuc}';
    return '${ban.amDan ? 'Âm' : 'Dương'} Độn $so Cục';
  }

  /// Không vong giờ ("Tuất Hợi") — cặp thứ 4 trong [KyMonBan.khongVong].
  String _khongVongGio(KyMonBan ban) {
    if (ban.khongVong.length < 4) return '';
    final cap = ban.khongVong[3];
    if (cap.length < 2) return '';
    return '${tenChi[cap[0]]} ${tenChi[cap[1]]}';
  }

  /// Dòng chú giải huy hiệu dưới bàn (phân tích §3.5): mẫu không có
  /// huy hiệu trên bàn nên người mới không tự hiểu ★◆○ + hình ngựa —
  /// giải thích ngay dưới bàn, cùng ký hiệu với hàng huy hiệu trong
  /// ô cung ([KyMonDauHieuHienThi]). Dịch Mã là hình ngựa vàng
  /// ([DichMaHorseIcon]) nên dòng này là Row trộn Text + icon, không
  /// còn là một Text duy nhất (test cũ kỳ vọng chuỗi có ➤ đã đổi).
  Widget _chuGiaiHuyHieu(BuildContext context) {
    final style = TextStyle(
      fontSize: 11,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    // Wrap thay Row: màn 320dp + cỡ chữ hệ thống lớn thì chú giải
    // xuống dòng thay vì tràn mép phải (đối chiếu 12/12/2026).
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('★ Trực phù · ◆ Trực sử · ○ Không vong · ', style: style),
        const DichMaHorseIcon(kichThuoc: 13),
        Text(' Dịch mã', style: style),
      ],
    );
  }

  Widget _ban3x3(BuildContext context, KyMonBan ban) {
    final thuTu = <CungKyMon>[];
    for (final so in [4, 9, 2, 3, 5, 7, 8, 1, 6]) {
      final cung = ban.cungTheoSo(so);
      if (cung != null) thuTu.add(cung);
    }
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Chiều cao ô tối thiểu 184dp: nội dung ô (làn A — thần 13sp +
        // khối 2 cột 12sp + sao/cung địa 10.5sp + dòng Cầm) cần ~177dp
        // ở 360dp, vượt chiều cao 136dp của tỷ lệ 0.8 cũ → tràn 22–41px.
        // Màn rộng giữ tỷ lệ 0.8; màn hẹp/zoom nhỏ thì giữ chiều cao
        // tối thiểu thay vì bóp ô (cỡ chữ trong ô không đổi theo zoom).
        final rongO = constraints.maxWidth * _zoom / 3;
        final tyLe = rongO / math.max(rongO / 0.8, 184);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: constraints.maxWidth * _zoom,
            // Lưới viền chung mỏng như mẫu (phân tích §3.5): bỏ khe hở
            // giữa các ô (spacing 0) + viền ngoài chung 1px — lấy thêm
            // chiều rộng cho chữ trong ô. Bo tròn từng ô thuộc
            // OCungKyMon (làn A), không sửa ở đây.
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: colors.outline),
              ),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 0,
                  crossAxisSpacing: 0,
                  childAspectRatio: tyLe,
                ),
                itemCount: thuTu.length,
                itemBuilder: (context, i) => OCungKyMon(
                  cung: thuTu[i],
                  onTap: () => showCungChiTietSheet(
                    context,
                    thuTu[i],
                    ban: ban,
                    nhomViec: ban.input.nhomViec,
                    moTaViec: ban.input.moTaViec,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Bảng Thập Can Khắc Ứng dưới bàn như web chuẩn: 8 cung ngoài +
  /// 2 cặp liên quan can giữa (Cầm gửi + trung cung ký Khôn), tên
  /// cách theo hệ sách cổ kèm nhãn cát/bình/hung. Bấm dòng mở chi
  /// tiết cung để xem ý chính.
  Widget _mucKhacUng(BuildContext context, KyMonBan ban) {
    final dong = bangKhacUngCuaBan(
      ban,
      tenCungTheoSo: tenCung,
      tenCanViet: tenViet,
    );
    if (dong.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    Color mauTinh(TinhKhacUng tinh) => switch (tinh) {
      TinhKhacUng.cat => colors.primary,
      TinhKhacUng.binh => colors.onSurfaceVariant,
      TinhKhacUng.hung => colors.error,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thập Can Khắc Ứng',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Cặp can thiên gia can địa từng cung, tên cách theo sách cổ. '
          'Chỉ là nền luận — còn tùy môn, sao, thần cùng cung.',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        for (final d in dong)
          Card(
            child: ListTile(
              title: Text(
                '${tenViet(d.toHop.canThien)} ${tenViet(d.toHop.canDia)}'
                ' — ${d.toHop.tenCach}',
              ),
              subtitle: Text(d.nhanViTri),
              trailing: Text(
                tenTinhKhacUng(d.toHop.tinh),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: mauTinh(d.toHop.tinh),
                ),
              ),
              onTap: () {
                final cung = ban.cungTheoSo(d.soCung);
                if (cung == null) return;
                showCungChiTietSheet(
                  context,
                  cung,
                  ban: ban,
                  nhomViec: ban.input.nhomViec,
                  moTaViec: ban.input.moTaViec,
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _mucCachCuc(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Cách cục', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      for (final cach in _cachCuc)
        Card(
          // Không dùng ListTile: trailing dài ăn hết bề ngang ở
          // 320dp + cỡ chữ 1,3× gây lỗi layout (mục nhỏ 6).
          child: InkWell(
            onTap: () => _xemCachCuc(context, cach),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cach.ten,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          cach.soCung == null
                              ? 'Toàn bàn · ${cach.tomTat}'
                              : 'Cung ${tenCung(cach.soCung!)} '
                                    '${cach.soCung} · ${cach.tomTat}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 96),
                    child: Text(
                      'Truyền thống cho là ${cach.catHung.toLowerCase()}',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  Widget _mucGoiY(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Gợi ý', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(
        'Gợi ý theo thang điểm tự đề xuất — chỉ mang tính tham khảo.',
        style: TextStyle(
          fontStyle: FontStyle.italic,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      if (_goiYHuong.isNotEmpty) ...[
        Text('Hướng tốt:', style: Theme.of(context).textTheme.titleSmall),
        for (final goiY in _goiYHuong) _hangGoiY(context, goiY),
      ],
      if (_goiYGio.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text('Khung giờ tốt:', style: Theme.of(context).textTheme.titleSmall),
        for (final goiY in _goiYGio) _hangGoiY(context, goiY),
      ],
    ],
  );

  Widget _hangGoiY(BuildContext context, KyMonGoiYHienThi goiY) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('•  '),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: [
                TextSpan(
                  text: goiY.tieuDe,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: ' — ${goiY.giaiThich}'),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  /// Thẻ kết quả diễn giải AI đã parse (không bao giờ hiện JSON thô).
  Widget _theLuanGiaiAI(BuildContext context) {
    final kq = _ketQuaAI!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Diễn giải AI',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final muc in kq.mucHienThi) ...[
              Text(muc.nhan, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(muc.noiDung),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _xemCachCuc(
    BuildContext context,
    KyMonCachCucHienThi cach,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          cach.soCung == null
              ? '${cach.ten} — toàn bàn'
              : '${cach.ten} — cung ${tenCung(cach.soCung!)}',
        ),
        content: SingleChildScrollView(
          child: Text(
            '${cach.tomTat}\n\n'
            '${cach.dienGiai ?? 'Diễn giải chi tiết sẽ bổ sung sau khi '
                    'dữ liệu được duyệt.'}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  /// Diễn giải AI — mẫu chống race dùng chung [AiRaceGuard] (S12/S13):
  /// cờ bật đồng bộ trước await; đổi bàn giữa chừng thì kết quả cũ
  /// không hiện lên bàn mới nhưng vẫn lưu vào đúng bản ghi gốc
  /// (id chụp trước khi gọi), kể cả khi đã rời màn. JSON hỏng/cụt
  /// KHÔNG BAO GIỜ hiện thô ra UI.
  Future<void> _luanGiaiAI(BuildContext context) async {
    final cb = widget.onLuanGiaiAI;
    if (cb != null) {
      cb();
      return;
    }
    final ban = widget.ban;
    if (ban == null) return;
    final token = _aiGuard.batDau();
    if (token == null) return;
    if (mounted) setState(() {});
    final ctrl = ref.read(kyMonControllerProvider.notifier);
    final historyId = ctrl.lastHistoryId;
    final cauHoi = ban.input.moTaViec.trim().isNotEmpty
        ? ban.input.moTaViec.trim()
        : ban.input.nhomViec.trim();
    AiService? svc;
    try {
      final settings = await (await SettingsRepository.open()).load();
      if (!settings.hasApiKey) {
        if (mounted) {
          _aiGuard.ketThuc(token);
          if (mounted) setState(() {});
          await _dialogAI(
            'Chưa cấu hình AI',
            'Vào Cài đặt để điền API key, Base URL và model '
                'thì mới gọi được diễn giải AI.',
          );
        }
        return;
      }
      svc = AiService(
        baseUrl: settings.aiBaseUrl,
        apiKey: settings.aiApiKey,
        model: settings.aiModel,
      );
      final raw = await svc.chat(KyMonPrompts.messages(ban, cauHoi));
      final parsed = LuanGiaiJson.tryParse(raw);
      if (parsed == null || parsed.mucHienThi.isEmpty) {
        if (mounted && _aiGuard.conHieuLuc(token)) {
          _aiGuard.ketThuc(token);
          if (mounted) setState(() {});
          await _dialogAI(
            'Không đọc được diễn giải AI',
            'AI trả về nội dung không đúng định dạng — thử lại sau.',
            onThuLai: () => _luanGiaiAI(context),
          );
        }
        return;
      }
      Object? loiLuu;
      try {
        await ctrl.ghiLuanGiaiAITheoId(historyId, raw, cauHoi);
      } catch (e) {
        loiLuu = e;
      }
      if (!mounted || !_aiGuard.conHieuLuc(token)) return;
      setState(() => _ketQuaAI = parsed);
      if (loiLuu != null) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialogAI(
          'Chưa lưu được diễn giải AI',
          'Kết quả AI đang hiện trên màn hình nhưng chưa ghi được '
              'vào lịch sử: $loiLuu',
        );
      }
    } on AiException catch (e) {
      if (mounted && _aiGuard.conHieuLuc(token)) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialogAI(
          'Không gọi được AI',
          e.message,
          onThuLai: () => _luanGiaiAI(context),
        );
      }
    } catch (e) {
      if (mounted && _aiGuard.conHieuLuc(token)) {
        _aiGuard.ketThuc(token);
        if (mounted) setState(() {});
        await _dialogAI('Lỗi không mong đợi', '$e');
      }
    } finally {
      svc?.close();
      _aiGuard.ketThuc(token);
      if (mounted) setState(() {});
    }
  }

  Future<void> _dialogAI(
    String tieuDe,
    String noiDung, {
    Future<void> Function()? onThuLai,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tieuDe),
        content: SingleChildScrollView(child: Text(noiDung)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
          if (onThuLai != null)
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                onThuLai();
              },
              child: const Text('Thử lại'),
            ),
        ],
      ),
    );
  }

  static String _haiChuSo(int n) => n.toString().padLeft(2, '0');

  static String _dinhDangGioPhutGiay(DateTime dt) =>
      '${_haiChuSo(dt.hour)}:${_haiChuSo(dt.minute)}:'
      '${_haiChuSo(dt.second)} ngày ${dt.day}/${dt.month}/${dt.year}';
}

/// Hộp thoại "Cách lập bàn này" — khẩu kính đã chốt. Dùng chung
/// cho trang chủ và trang bàn. (Nhãn cảnh báo 4 ca biên đã gỡ
/// 12/12/2026 sau khi vector V6–V10 đối chiếu khớp 100% — chủ
/// nhân chốt gỡ.)
Future<void> showCachLapBanDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Cách lập bàn này'),
      content: const SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Phương pháp: Chuyển Bàn – Sách Bổ (duy nhất ở đợt 1).'),
            SizedBox(height: 8),
            Text(
              'Giờ xem là giờ đồng hồ Việt Nam (UTC+7), không hiệu chỉnh '
              'theo kinh độ.',
            ),
            SizedBox(height: 8),
            Text('Đổi ngày lúc 23:00 — giờ Tý thuộc ngày mới.'),
            SizedBox(height: 8),
            Text('Trụ năm đổi tại Lập Xuân.'),
            SizedBox(height: 8),
            Text('Bàn đổi mỗi 2 giờ.'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Đóng'),
        ),
      ],
    ),
  );
}
