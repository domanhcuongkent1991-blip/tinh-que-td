import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/lich/logic/lich_engine.dart';
import 'package:tinhque/lich/model/lich_model.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_offline.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_thang.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';

/// Luận sâu mức A — giao diện 3 lớp (thiết kế luận văn chương
/// phase 1, mục 3 + 6, bản tổng hợp 15/12/2026).
///
/// Lớp 1 "nhìn nhanh" (khối luôn thấy [LuanSauSection.khoaKhoiLuonThay]:
/// nhãn thử nghiệm/kiểm mã, câu khuynh hướng, Thuận nhất/Cần chú ý,
/// dải nhịp 2×6 ô ký tự T/V/Y/!, chú thích, dòng an toàn ngắn khi có
/// "!", hàng nút ẩn/hiện luận tháng + ô nhuận) rồi phần cuộn lớp 1
/// (quy ước + đoạn 3 nhận định). Lớp 2 luận tổng năm. Lớp 3 thẻ
/// 12/13 tháng, mỗi thẻ có nút "Vì sao" mở căn cứ bằng lời.
///
/// Widget chỉ nhận dữ liệu qua model hiển thị tự định nghĩa trong
/// file này ([BaiLuanSau]) — không tự tính nhãn tháng, không gọi AI.
/// Dữ liệu thật do tích hợp mức A cấp: [baiLuanSauTuOffline] map
/// bài offline (engine + thuật toán tháng + dàn ý nhận định) sang
/// model hiển thị, nhãn/nổi bật/lý do/Vì sao lấy nguyên hồ sơ
/// tháng; nút AI + đồng ý endpoint + ước tính chi phí do
/// `luan_sau_noi.dart` nối qua callback/trạng thái của widget này.

/// Nhãn khuynh hướng tháng — ký tự dải nhịp + tên đầy đủ.
/// Phân biệt bằng ký tự + chữ đầy đủ ở thẻ tháng, màu chỉ là phụ.
enum NhanThangLuanSau {
  thuan('T', 'Thuận'),
  thuanNhungVuong('V', 'Thuận nhưng vướng'),
  yen('Y', 'Yên'),
  canThanTrong('!', 'Cần thận trọng');

  const NhanThangLuanSau(this.kyTu, this.tenDayDu);

  /// Ký tự hiện trong ô dải nhịp.
  final String kyTu;

  /// Tên đầy đủ: thẻ tháng + TalkBack đọc nguyên văn.
  final String tenDayDu;
}

/// Một tháng trong lớp 3 (tháng nhuận là một thẻ riêng, [nhuan]).
class ThangLuanSau {
  const ThangLuanSau({
    required this.thangAm,
    required this.nhan,
    required this.cungThang,
    required this.khoangDuongLich,
    required this.noiDung,
    required this.lyDoNhan,
    required this.canCu,
    this.nhuan = false,
    this.noiBat = false,
  });

  /// Số tháng âm lịch 1–12 (tháng nhuận mang số tháng chính).
  final int thangAm;
  final bool nhuan;
  final NhanThangLuanSau nhan;

  /// Tên cung tháng hiển thị cho người đọc, vd "Quan Lộc".
  final String cungThang;

  /// Khoảng dương lịch của tháng âm, vd "3/1/2027 – 31/1/2027".
  final String khoangDuongLich;

  /// Đoạn/câu luận tháng (tháng nổi bật 80–140 chữ, tháng thường
  /// 1–2 câu — trần do làn thuật toán/văn giữ, widget hiện nguyên).
  final String noiDung;

  /// Một câu lý do sinh nhãn, nêu căn cứ (thiết kế mục 3).
  final String lyDoNhan;

  /// Căn cứ bằng lời cho tầng "Vì sao" (không hiện mã thô).
  final List<String> canCu;

  /// Tháng nổi bật (tối đa 4) — thẻ gắn nhãn "Tháng nổi bật".
  final bool noiBat;

  /// Tên tháng đọc cho TalkBack/tiêu đề thẻ.
  String get tenThang => nhuan ? 'Tháng $thangAm nhuận' : 'Tháng $thangAm';
}

/// Toàn bộ bài luận sâu đã sẵn sàng hiển thị (offline hoặc AI đã
/// qua kiểm mã). Trần chuỗi lớp 1 theo thiết kế mục 3: câu khuynh
/// hướng ≤90 ký tự, Thuận nhất/Cần chú ý mỗi mục ≤55 ký tự gồm
/// nhãn — làn cấp dữ liệu giữ trần, widget không cắt chữ.
class BaiLuanSau {
  const BaiLuanSau({
    required this.namXem,
    required this.cauKhuynhHuong,
    required this.thuanNhat,
    this.nhanThuanNhat = 'Thuận nhất',
    required this.canChuY,
    required this.quyUoc,
    required this.doanNhinNhanh,
    required this.doanLuanNam,
    this.canCuNam = const [],
    required this.thang,
  });

  final int namXem;
  final String cauKhuynhHuong;

  /// Phần sau nhãn [nhanThuanNhat] (gồm nhãn ≤55 ký tự).
  final String thuanNhat;

  /// "Thuận nhất" khi năm có tháng Thuận; không có thì
  /// "Đỡ nhất" (không gọi tháng vướng là Thuận).
  final String nhanThuanNhat;

  /// Phần sau nhãn "Cần chú ý:" (gồm nhãn ≤55 ký tự).
  final String canChuY;

  /// Dòng quy ước đầu phần cuộn lớp 1, vd "Lưu nguyệt: Tân Biên
  /// cách 1" — lặp lại ở tầng Vì sao từng tháng.
  final String quyUoc;

  /// Đoạn 3 nhận định phần cuộn lớp 1 (85–145 chữ).
  final String doanNhinNhanh;

  /// Lớp 2: các đoạn luận tổng năm (5 đoạn mạch).
  final List<String> doanLuanNam;

  /// Căn cứ lớp 2 bằng lời theo thứ tự nhận định, cho tầng
  /// "Vì sao — luận tổng năm". Rỗng thì không hiện nút.
  final List<String> canCuNam;

  /// Lớp 3: 12 thẻ tháng, 13 khi năm âm có tháng nhuận (thẻ nhuận
  /// đứng ngay sau tháng chính của nó).
  final List<ThangLuanSau> thang;

  bool get coThangCanThanTrong =>
      thang.any((t) => t.nhan == NhanThangLuanSau.canThanTrong);

  ThangLuanSau? get thangNhuan => thang.where((t) => t.nhuan).firstOrNull;
}

/// Trạng thái nguồn bài luận (thiết kế mục 6: AI lỗi/từ chối/hủy
/// thì hiện bản offline).
enum TrangThaiLuanSau {
  /// Đang hiện bản offline; nút AI kèm ước tính chi phí hiện sẵn.
  offline,

  /// Đang hiện bản AI diễn đạt đã qua kiểm mã căn cứ.
  ai,

  /// Đang chờ AI — hiện tiến trình + nút Hủy.
  dangTai,

  /// AI lỗi/từ chối — hiện bản offline + nút Thử lại.
  loi,

  /// Người dùng đã hủy — hiện bản offline, ghi rõ phần đã gửi có
  /// thể đã tính phí.
  daHuy,
}

/// Ước tính chi phí AI hiện TRƯỚC khi bấm (trần mục 6 sửa sau
/// đo B0 15/12/2026: tối đa 4 request, 10.000 token vào +
/// 6.000 token ra; trần vào cũ 6.000 đã đo vượt thật 13/13 bài).
class UocTinhChiPhiAi {
  const UocTinhChiPhiAi({
    this.soRequestToiDa = 4,
    this.tokenVaoToiDa = 10000,
    this.tokenRaToiDa = 6000,
    this.moTaGia,
  });

  final int soRequestToiDa;
  final int tokenVaoToiDa;
  final int tokenRaToiDa;

  /// Mô tả giá theo nhà cung cấp của người dùng, vd "theo giá gói
  /// API bạn đã cấu hình". Null thì widget ghi mặc định trung tính.
  final String? moTaGia;

  String get dongUocTinh =>
      'Ước tính trước khi bấm: tối đa $soRequestToiDa lượt gọi, '
      'tối đa ${tokenVaoToiDa + tokenRaToiDa} token vào + ra '
      'theo ước tính của ứng dụng '
      '(${moTaGia ?? 'chi phí theo giá nhà cung cấp của bạn'}). '
      'Hủy chặn lượt chưa gửi; phần đã gửi có thể đã tính phí.';
}

class LuanSauSection extends StatefulWidget {
  const LuanSauSection({
    super.key,
    required this.bai,
    this.trangThai = TrangThaiLuanSau.offline,
    this.thongBaoTrangThai,
    this.uocTinh = const UocTinhChiPhiAi(),
    this.onYeuCauAi,
    this.onHuyAi,
    this.onThuLaiAi,
    this.hienThangBanDau = true,
    this.onDoiHienThang,
    this.khoaNutHienThang = false,
  });

  final BaiLuanSau bai;
  final TrangThaiLuanSau trangThai;

  /// Câu thông báo kèm trạng thái lỗi/hủy (làn AI cấp), vd lý do
  /// provider từ chối. Null thì widget dùng câu mặc định.
  final String? thongBaoTrangThai;
  final UocTinhChiPhiAi uocTinh;

  /// Bấm "Nhờ AI diễn đạt lại". Null = màn này chưa nối AI: nút
  /// hiện nhưng không bấm được, kèm ghi chú.
  final VoidCallback? onYeuCauAi;
  final VoidCallback? onHuyAi;
  final VoidCallback? onThuLaiAi;

  /// Hiện/ẩn phần luận tháng lúc mở (lần đầu vào tính năng hỏi
  /// trước + nhớ lựa chọn là việc của làn nối dữ liệu).
  final bool hienThangBanDau;
  final ValueChanged<bool>? onDoiHienThang;

  /// Khóa nút hiện/ẩn luận tháng (làn nối bật trong lúc đang
  /// nạp lựa chọn đã lưu hoặc thẻ hỏi lần đầu đang hiện, để
  /// lựa chọn bấm tay không bị kết quả nạp ghi đè — nên sửa
  /// 4 vòng 2 15/12/2026).
  final bool khoaNutHienThang;

  /// Khối lớp 1 luôn thấy — mẫu màn đo chiều cao khối này.
  static const khoaKhoiLuonThay = ValueKey('luan-sau-khoi-luon-thay');

  @override
  State<LuanSauSection> createState() => _LuanSauSectionState();
}

class _LuanSauSectionState extends State<LuanSauSection> {
  late bool _hienThang = widget.hienThangBanDau;

  /// Chỉ số thẻ tháng đang mở "Vì sao".
  final _moViSao = <int>{};

  /// Đang mở "Vì sao — luận tổng năm" (lớp 2).
  bool _moViSaoNam = false;

  /// Khóa từng thẻ tháng để bấm ô dải nhịp cuộn tới thẻ.
  final _khoaThe = <int, GlobalKey>{};

  /// Tháng vừa bấm trên dải nhịp — thẻ được viền nhấn.
  int? _thangChon;

  @override
  void didUpdateWidget(LuanSauSection old) {
    super.didUpdateWidget(old);
    if (old.hienThangBanDau != widget.hienThangBanDau) {
      _hienThang = widget.hienThangBanDau;
    }
  }

  void _batTatThang() {
    if (widget.khoaNutHienThang) return;
    setState(() => _hienThang = !_hienThang);
    widget.onDoiHienThang?.call(_hienThang);
  }

  void _toiTheThang(int chiSo) {
    setState(() => _thangChon = chiSo);
    final ctx = _khoaThe[chiSo]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        alignment: 0.05,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final bai = widget.bai;
    // Cỡ chữ chốt thiết kế mục 3: thân 16sp, nhãn/chú thích/an
    // toàn 14sp; ở phóng 130% dòng thân 28dp, dòng phụ 24dp.
    // Flutter nhân hệ số height theo cỡ chữ đã phóng, nên khối
    // luôn thấy tính hệ số theo textScaler để giữ đúng dòng dp
    // chốt ở ≤130%; phóng >130% giữ tỉ lệ dòng tối thiểu 1,34
    // (phần luôn thấy được cuộn, không thu nhỏ chữ, không cắt).
    final phongChu = MediaQuery.textScalerOf(context).scale(1);
    double heSoDong(double coChu, double dongDp, double tiLeMin) =>
        (dongDp / (coChu * phongChu)).clamp(tiLeMin, dongDp / coChu);
    final thanLuonThay = TextStyle(
      fontSize: 16,
      height: heSoDong(16, 28, 1.34),
    );
    final phuLuonThay = TextStyle(
      fontSize: 14,
      height: heSoDong(14, 24, 1.32),
      color: g.chuPhuDam,
    );
    const than = TextStyle(fontSize: 16, height: 24 / 16);
    final phu = TextStyle(fontSize: 14, height: 20 / 14, color: g.chuPhuDam);

    Widget theoThuTu(double thuTu, Widget con) =>
        Semantics(sortKey: OrdinalSortKey(thuTu), child: con);

    // ── Lớp 1, khối luôn thấy ──────────────────────────────────
    final khoiLuonThay = Column(
      key: LuanSauSection.khoaKhoiLuonThay,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        theoThuTu(
          1,
          Semantics(
            header: true,
            child: Text(
              'Luận sâu — năm ${bai.namXem}',
              style: TextStyle(
                fontSize: 17,
                height: heSoDong(17, 23, 1.3),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        theoThuTu(
          2,
          Text(
            'Thử nghiệm — chưa duyệt chuyên gia · kiểm mã căn cứ',
            style: phuLuonThay.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 2),
        theoThuTu(3, Text(bai.cauKhuynhHuong, style: thanLuonThay)),
        const SizedBox(height: 2),
        theoThuTu(
          4,
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${bai.nhanThuanNhat}: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: g.xanhTot,
                  ),
                ),
                TextSpan(text: bai.thuanNhat),
              ],
            ),
            style: thanLuonThay,
          ),
        ),
        const SizedBox(height: 2),
        theoThuTu(
          5,
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Cần chú ý: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: g.doSonDam,
                  ),
                ),
                TextSpan(text: bai.canChuY),
              ],
            ),
            style: thanLuonThay,
          ),
        ),
        if (_hienThang) ...[
          const SizedBox(height: 4),
          _daiNhip(context),
          const SizedBox(height: 2),
          theoThuTu(
            20,
            Text(
              'T Thuận · V Thuận nhưng vướng · Y Yên · '
              '! Cần thận trọng',
              style: phuLuonThay,
            ),
          ),
          if (bai.coThangCanThanTrong) ...[
            const SizedBox(height: 2),
            theoThuTu(
              21,
              Text(
                'Nhãn ! chỉ nói mặt nhạy cảm hơn, '
                'không dự báo sự kiện.',
                style: phuLuonThay.copyWith(
                  fontWeight: FontWeight.w600,
                  color: g.doSonDam,
                ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: theoThuTu(
                23,
                Semantics(
                  expanded: _hienThang,
                  child: OutlinedButton.icon(
                    onPressed: widget.khoaNutHienThang ? null : _batTatThang,
                    icon: Icon(
                      _hienThang
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                    ),
                    label: Text(
                      _hienThang ? 'Ẩn luận tháng' : 'Hiện luận tháng',
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                  ),
                ),
              ),
            ),
            if (_hienThang && bai.thangNhuan != null) ...[
              const SizedBox(width: 8),
              // Ô nhuận cùng hàng nút ẩn (không phá lưới 2×6) nhưng
              // TalkBack đọc sau tháng 12 theo thứ tự tháng: sortKey
              // 19 nằm sau ô tháng 12 (18), trước chú thích (20).
              SizedBox(
                width: 88,
                height: 48,
                child: _oThang(
                  context,
                  bai.thangNhuan!,
                  bai.thang.indexOf(bai.thangNhuan!),
                  thuTuDoc: 19,
                  nhanO: 'Nhuận ${bai.thangNhuan!.nhan.kyTu}',
                  // 88dp ở phóng 130%: chữ 16sp cắt mất ký tự
                  // nhãn (mẫu màn 130% bắt được), ô nhuận dùng
                  // 14sp đậm vẫn rõ ký tự.
                  coChuO: 14,
                ),
              ),
            ],
          ],
        ),
      ],
    );

    return PaperCard(
      // Đệm ngang 8dp + lề ngoài 8dp ở khổ 360dp cho bề ngang
      // trong thẻ 328dp — đúng ngân sách màn mục 3 (câu khuynh
      // hướng 90 ký tự vừa 3 dòng ở phóng 130%; trong thẻ 308dp
      // như thẻ Luận nhanh thì câu chạm trần thành 4 dòng, khối
      // luôn thấy đo 582dp > trần 560dp).
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          khoiLuonThay,
          // ── Lớp 1, phần cuộn: quy ước + đoạn 3 nhận định ────
          const SizedBox(height: 10),
          Text(bai.quyUoc, style: phu),
          const SizedBox(height: 4),
          Text(bai.doanNhinNhanh, style: than),
          // ── Lớp 2: luận tổng năm ─────────────────────────────
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: const Text(
              'Luận tổng năm',
              style: TextStyle(
                fontSize: 17,
                height: 23 / 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final doan in bai.doanLuanNam) ...[
            const SizedBox(height: 8),
            Text(doan, style: than),
          ],
          if (bai.canCuNam.isNotEmpty) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                expanded: _moViSaoNam,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _moViSaoNam = !_moViSaoNam),
                  icon: Icon(
                    _moViSaoNam ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                  ),
                  label: Text(
                    _moViSaoNam
                        ? 'Thu gọn Vì sao luận tổng năm'
                        : 'Vì sao — luận tổng năm',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
            ),
            if (_moViSaoNam) ...[
              const SizedBox(height: 6),
              Text(
                'Căn cứ luận tổng năm theo thứ tự nhận định:',
                style: phu.copyWith(fontWeight: FontWeight.w700),
              ),
              for (final c in bai.canCuNam)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('• $c', style: phu),
                ),
            ],
          ],
          // ── Trạng thái offline/AI + ước tính chi phí ─────────
          const SizedBox(height: 16),
          _khoiTrangThaiAi(context, phu),
          // ── Lớp 3: thẻ tháng ─────────────────────────────────
          if (_hienThang) ...[
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: const Text(
                'Luận từng tháng',
                style: TextStyle(
                  fontSize: 17,
                  height: 23 / 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (var i = 0; i < bai.thang.length; i++) ...[
              const SizedBox(height: 10),
              _theThang(context, bai.thang[i], i, than, phu),
            ],
          ],
        ],
      ),
    );
  }

  /// Dải nhịp 2 hàng × 6 ô (tháng 1–12; ô nhuận ở hàng nút ẩn).
  /// Mỗi ô ≥48dp cả hai chiều ở khổ 360dp (bề ngang trong thẻ
  /// 328dp: (328 − 5×4) / 6 ≈ 51dp).
  Widget _daiNhip(BuildContext context) {
    final thangChinh = [
      for (var i = 0; i < widget.bai.thang.length; i++)
        if (!widget.bai.thang[i].nhuan) (i, widget.bai.thang[i]),
    ];
    Widget hang(List<(int, ThangLuanSau)> o) => Row(
      children: [
        for (var j = 0; j < o.length; j++) ...[
          if (j > 0) const SizedBox(width: 4),
          Expanded(
            child: SizedBox(
              height: 48,
              child: _oThang(
                context,
                o[j].$2,
                o[j].$1,
                // TalkBack đọc theo thứ tự tháng 1→12 (6..17),
                // ô nhuận 19, chú thích 20, an toàn 21, nút 23.
                thuTuDoc: 5.0 + o[j].$2.thangAm,
                nhanO: '${o[j].$2.thangAm} ${o[j].$2.nhan.kyTu}',
              ),
            ),
          ),
        ],
      ],
    );
    return Column(
      children: [
        hang(thangChinh.take(6).toList()),
        const SizedBox(height: 4),
        hang(thangChinh.skip(6).take(6).toList()),
      ],
    );
  }

  /// Một ô dải nhịp/ô nhuận: số tháng + ký tự nhãn. Phân biệt
  /// không chỉ bằng màu: ký tự khác nhau, "!" nền đậm chữ trắng
  /// viền dày, "V" viền dày màu vàng đậm, "T"/"Y" viền thường.
  Widget _oThang(
    BuildContext context,
    ThangLuanSau thang,
    int chiSo, {
    required double thuTuDoc,
    required String nhanO,
    double coChuO = 16,
  }) {
    final g = context.giayDo;
    final (mauChu, mauNen, mauVien, dayVien) = switch (thang.nhan) {
      NhanThangLuanSau.thuan => (g.xanhTot, g.theNoi, g.xanhTot, 1.2),
      NhanThangLuanSau.thuanNhungVuong => (g.vangDam, g.theNoi, g.vangDam, 2.0),
      NhanThangLuanSau.yen => (g.chuPhuDam, g.theNoi, g.vienDam, 1.2),
      NhanThangLuanSau.canThanTrong => (
        Colors.white,
        g.doSonDam,
        g.doSonDam,
        2.0,
      ),
    };
    final nhanDoc = thang.nhuan
        ? 'Tháng nhuận, chung cung với tháng ${thang.thangAm}, '
              'nhãn ${thang.nhan.tenDayDu}. Bấm để tới thẻ tháng nhuận.'
        : 'Tháng ${thang.thangAm}, ${thang.nhan.tenDayDu}. '
              'Bấm để tới thẻ tháng ${thang.thangAm}.';
    return Semantics(
      sortKey: OrdinalSortKey(thuTuDoc),
      button: true,
      label: nhanDoc,
      onTap: () => _toiTheThang(chiSo),
      child: ExcludeSemantics(
        child: Material(
          color: mauNen,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _toiTheThang(chiSo),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: mauVien, width: dayVien),
              ),
              child: Text(
                nhanO,
                maxLines: 1,
                style: TextStyle(
                  fontSize: coChuO,
                  height: 22 / 16,
                  fontWeight: FontWeight.w700,
                  color: mauChu,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Khối trạng thái offline/AI/đang tải/lỗi/hủy + ước tính chi
  /// phí hiện trước khi bấm (mục 6). Thông báo trạng thái là
  /// liveRegion để TalkBack đọc khi đổi.
  Widget _khoiTrangThaiAi(BuildContext context, TextStyle phu) {
    final g = context.giayDo;
    final trangThai = widget.trangThai;
    final (dongTrangThai, mau) = switch (trangThai) {
      TrangThaiLuanSau.offline => (
        widget.thongBaoTrangThai ?? 'Bản offline trên máy — chưa dùng AI.',
        g.chuPhuDam,
      ),
      TrangThaiLuanSau.ai => (
        widget.thongBaoTrangThai ??
            'Bản AI diễn đạt lại dàn ý offline — đã kiểm mã căn cứ.',
        g.xanhTot,
      ),
      TrangThaiLuanSau.dangTai => (
        'Đang chờ AI diễn đạt… Bản offline vẫn hiện ở trên.',
        g.chuPhuDam,
      ),
      TrangThaiLuanSau.loi => (
        widget.thongBaoTrangThai ??
            'AI không trả được bài — đang hiện bản offline.',
        g.doSonDam,
      ),
      TrangThaiLuanSau.daHuy => (
        widget.thongBaoTrangThai ??
            'Đã hủy lượt AI — đang hiện bản offline. '
                'Phần đã gửi có thể đã tính phí.',
        g.chuPhuDam,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: g.theNoi,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: g.vienThe),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              dongTrangThai,
              style: phu.copyWith(fontWeight: FontWeight.w600, color: mau),
            ),
          ),
          if (trangThai == TrangThaiLuanSau.dangTai) ...[
            const SizedBox(height: 10),
            Semantics(
              label: 'Đang chờ AI diễn đạt',
              child: const LinearProgressIndicator(minHeight: 6),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: widget.onHuyAi,
              icon: const Icon(Icons.close, size: 20),
              label: const Text('Hủy lượt AI'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            ),
          ] else ...[
            const SizedBox(height: 6),
            Text(widget.uocTinh.dongUocTinh, style: phu),
            const SizedBox(height: 10),
            if (trangThai == TrangThaiLuanSau.loi)
              OutlinedButton.icon(
                onPressed: widget.onThuLaiAi ?? widget.onYeuCauAi,
                icon: const Icon(Icons.refresh, size: 20),
                label: const Text('Thử lại với AI'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              )
            else
              FilledButton.icon(
                onPressed: widget.onYeuCauAi,
                icon: const Icon(Icons.auto_awesome_outlined, size: 20),
                label: Text(
                  trangThai == TrangThaiLuanSau.ai
                      ? 'Nhờ AI diễn đạt lại lần nữa'
                      : 'Nhờ AI diễn đạt lại',
                ),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              ),
            if (widget.onYeuCauAi == null &&
                trangThai != TrangThaiLuanSau.loi) ...[
              const SizedBox(height: 6),
              Text(
                'Chưa nối AI ở màn này; bản offline ở trên đọc '
                'được ngay.',
                style: phu,
              ),
            ],
          ],
        ],
      ),
    );
  }

  /// Thẻ một tháng: nhãn + cung tháng + khoảng dương lịch hiện
  /// sẵn, nội dung, lý do nhãn, câu an toàn đầy đủ khi "!", nút
  /// "Vì sao" mở căn cứ bằng lời (+ quy ước lặp lại).
  Widget _theThang(
    BuildContext context,
    ThangLuanSau thang,
    int chiSo,
    TextStyle than,
    TextStyle phu,
  ) {
    final g = context.giayDo;
    final mo = _moViSao.contains(chiSo);
    final mauNhan = switch (thang.nhan) {
      NhanThangLuanSau.thuan => g.xanhTot,
      NhanThangLuanSau.thuanNhungVuong => g.vangDam,
      NhanThangLuanSau.yen => g.chuPhuDam,
      NhanThangLuanSau.canThanTrong => g.doSonDam,
    };
    return Container(
      key: _khoaThe.putIfAbsent(chiSo, GlobalKey.new),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: g.theNoi,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _thangChon == chiSo ? g.vangDam : g.vienThe,
          width: _thangChon == chiSo ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${thang.tenThang} âm lịch — ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: thang.nhan.tenDayDu,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: mauNhan,
                    ),
                  ),
                  if (thang.noiBat)
                    const TextSpan(
                      text: ' · Tháng nổi bật',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                ],
              ),
              style: than,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            thang.nhuan
                ? 'Cung tháng: ${thang.cungThang} '
                      '(tháng nhuận — chung cung với tháng '
                      '${thang.thangAm}) · ${thang.khoangDuongLich}'
                : 'Cung tháng: ${thang.cungThang} · '
                      '${thang.khoangDuongLich}',
            style: phu,
          ),
          const SizedBox(height: 6),
          Text(thang.noiDung, style: than),
          const SizedBox(height: 4),
          Text('Lý do nhãn: ${thang.lyDoNhan}', style: phu),
          if (thang.nhan == NhanThangLuanSau.canThanTrong) ...[
            const SizedBox(height: 6),
            Text(
              'Nhãn này chỉ nói mặt đời sống nhạy cảm hơn trong '
              'tháng, không phải dự báo sự kiện; nếu đang lo âu '
              'nhiều, hãy ưu tiên nghỉ ngơi và chia sẻ với người '
              'tin cậy; nếu có ý nghĩ tự hại, hãy tìm hỗ trợ '
              'chuyên nghiệp hoặc người tin cậy ngay.',
              style: phu.copyWith(color: g.doSonDam),
            ),
          ],
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              expanded: mo,
              child: OutlinedButton.icon(
                onPressed: () => setState(() {
                  mo ? _moViSao.remove(chiSo) : _moViSao.add(chiSo);
                }),
                icon: Icon(
                  mo ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                ),
                label: Text(
                  mo
                      ? 'Thu gọn Vì sao ${thang.tenThang.toLowerCase()}'
                      : 'Vì sao — ${thang.tenThang.toLowerCase()}',
                ),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              ),
            ),
          ),
          if (mo) ...[
            const SizedBox(height: 6),
            Text(
              'Căn cứ của ${thang.tenThang.toLowerCase()}:',
              style: phu.copyWith(fontWeight: FontWeight.w700),
            ),
            for (final c in thang.canCu)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('• $c', style: phu),
              ),
            const SizedBox(height: 4),
            Text(widget.bai.quyUoc, style: phu),
          ],
        ],
      ),
    );
  }
}

/// Map bài offline thật sang model hiển thị: nhãn, tháng nổi
/// bật, lý do nhãn và căn cứ Vì sao lấy nguyên hồ sơ thuật toán
/// tháng; khoảng dương lịch đổi từ lịch âm năm xem.
BaiLuanSau baiLuanSauTuOffline(BaiLuanSauOffline bai) {
  String khoangDuong(int thang, {bool nhuan = false}) {
    final dau = LichEngine.amSangDuong(
      NgayAm(ngay: 1, thang: thang, nam: bai.namXem, nhuan: nhuan),
    );
    final soNgay = LichEngine.soNgayThangAm(bai.namXem, thang, nhuan: nhuan);
    if (dau == null || soNgay == null) return 'chưa đổi được lịch';
    final cuoi = dau.add(Duration(days: soNgay - 1));
    String d(DateTime x) => '${x.day}/${x.month}/${x.year}';
    return '${d(dau)} – ${d(cuoi)}';
  }

  NhanThangLuanSau nhanHienThi(NhanThang nhan) => switch (nhan) {
    NhanThang.thuan => NhanThangLuanSau.thuan,
    NhanThang.thuanNhungVuong => NhanThangLuanSau.thuanNhungVuong,
    NhanThang.yen => NhanThangLuanSau.yen,
    NhanThang.canThanTrong => NhanThangLuanSau.canThanTrong,
  };

  return BaiLuanSau(
    namXem: bai.namXem,
    cauKhuynhHuong: bai.cauKhuynhHuong,
    thuanNhat: bai.thuanNhat,
    nhanThuanNhat: bai.nhanThuanNhat,
    canChuY: bai.canChuY,
    quyUoc: bai.quyUoc,
    doanNhinNhanh: bai.doanNhinNhanh,
    doanLuanNam: bai.doanLuanNam,
    canCuNam: bai.canCuLop2,
    thang: [
      for (final t in bai.thang)
        ThangLuanSau(
          thangAm: t.hoSo.thang,
          nhuan: t.hoSo.laThangNhuan,
          nhan: nhanHienThi(t.hoSo.nhan),
          cungThang: t.hoSo.tenCung,
          khoangDuongLich: khoangDuong(
            t.hoSo.thang,
            nhuan: t.hoSo.laThangNhuan,
          ),
          noiDung: t.noiDung,
          lyDoNhan: t.hoSo.cauLyDo,
          canCu: t.canCuViSao,
          noiBat: t.hoSo.noiBat,
        ),
    ],
  );
}

/// Bài luận sâu offline thật từ lá số (engine + thuật toán
/// tháng + dàn ý nhận định). Ném [StateError] khi bản ghi lá cũ
/// thiếu dữ kiện lưu nguyệt — nơi gọi hiện thông báo lập lại lá.
BaiLuanSau baiLuanSauOfflineTuLaSo(TuViChart chart) =>
    baiLuanSauTuOffline(TuViLuanSauOffline.dung(chart));
