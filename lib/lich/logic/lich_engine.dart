/// Engine module Lịch — đổi âm↔dương, can chi, hoàng/hắc đạo, trực,
/// giờ hoàng đạo, hướng xuất hành, tuổi xung/hợp, ngày kỵ,
/// Thiên/Nguyệt Đức, lễ, tiết khí, chấm ngày.
///
/// Nguồn dữ liệu/quy ước: `docs/nghien-cuu/du-lieu-module-lich.md`
/// + quyết bổ sung mục 13 của tài liệu đó:
/// - Hạc thần theo bảng lichvansu/Ngọc Hạp; Thiên Đức tháng Mão xét
///   chi Thân; Tài thần bảng lichvansu, nhãn dân gian; tên thần
///   hoàng đạo phổ thông nhất, biến thể trong comment/bảng.
/// - Ngày kỵ theo số ngày âm áp cả tháng nhuận; lễ âm chỉ tháng chính.
/// - Lịch đổi ngày 0:00 (không theo setting Tý của Kỳ Môn).
/// - Không tự suy ngày nghỉ bù/liền kề.
///
/// Âm lịch VN UTC+7 qua gói `vnlunar` (thuật toán Hồ Ngọc Đức);
/// giờ giao tiết khí qua `ephemeris_lite` (dùng lại wrapper
/// [KyMonTietKhi] của Kỳ Môn). Phạm vi năm dương 1900–2100;
/// hiển thị trước 1968 là tính ngược UTC+7, không phải lịch chính
/// thức đương thời (giao diện ghi chú).
library;

import 'package:vnlunar/vnlunar.dart';

import '../../kymon/logic/kymon_tiet_khi.dart';
import '../data/lich_bang.dart';
import '../model/lich_model.dart';

abstract final class LichEngine {
  /// Phạm vi năm dương hỗ trợ.
  static const int namMin = 1900;
  static const int namMax = 2100;

  static const int _utcOffset = 7;

  // ------------------------------------------------------------------
  // Đổi âm ↔ dương
  // ------------------------------------------------------------------

  /// Dương → âm (UTC+7). Chỉ lấy phần ngày của [duong].
  static NgayAm duongSangAm(DateTime duong) {
    final r = convertSolar2Lunar(duong.day, duong.month, duong.year,
        _utcOffset);
    return NgayAm(
      ngay: r[0],
      thang: r[1],
      nam: r[2],
      nhuan: r[3] == 1,
    );
  }

  /// Âm → dương. Trả `null` nếu ngày âm không tồn tại (vd 30 của
  /// tháng 29 ngày, tháng nhuận năm không nhuận) — kiểm khứ hồi vì
  /// `vnlunar` tự tràn sang ngày kế thay vì báo lỗi.
  ///
  /// Không chặn phạm vi 1900–2100 ở hàm này (giỗ tháng Chạp năm âm
  /// 2100 rơi sang dương 2101 vẫn đổi được); giao diện chặn chọn năm.
  static DateTime? amSangDuong(NgayAm am) {
    if (am.ngay < 1 || am.ngay > 30 || am.thang < 1 || am.thang > 12) {
      return null;
    }
    final r = convertLunar2Solar(
        am.ngay, am.thang, am.nam, am.nhuan, _utcOffset);
    if (r[0] == 0 || r[1] == 0 || r[2] == 0) return null;
    final d = DateTime(r[2], r[1], r[0]);
    if (duongSangAm(d) != am) return null;
    return d;
  }

  /// Số ngày (29/30) của một tháng âm; `null` nếu tháng không tồn tại
  /// (tháng nhuận của năm không nhuận tháng đó).
  static int? soNgayThangAm(int nam, int thang, {bool nhuan = false}) {
    final dau = amSangDuong(NgayAm(ngay: 1, thang: thang, nam: nam,
        nhuan: nhuan));
    if (dau == null) return null;
    // Mùng 1 tháng kế: tháng nhuận cùng số (nếu tháng chính có nhuận),
    // không thì tháng số kế tiếp.
    DateTime? ke;
    if (!nhuan) {
      ke = amSangDuong(
          NgayAm(ngay: 1, thang: thang, nam: nam, nhuan: true));
    }
    ke ??= thang < 12
        ? amSangDuong(NgayAm(ngay: 1, thang: thang + 1, nam: nam))
        : amSangDuong(NgayAm(ngay: 1, thang: 1, nam: nam + 1));
    if (ke == null) return null;
    return ke.difference(dau).inDays;
  }

  /// Tháng nhuận của năm âm [nam] (số tháng), `null` nếu năm không nhuận.
  static int? thangNhuanCuaNam(int nam) {
    for (var thang = 1; thang <= 12; thang++) {
      if (amSangDuong(
              NgayAm(ngay: 1, thang: thang, nam: nam, nhuan: true)) !=
          null) {
        return thang;
      }
    }
    return null;
  }

  // ------------------------------------------------------------------
  // Giỗ (logic thuần)
  // ------------------------------------------------------------------

  /// Điều chỉnh ngày giỗ theo độ dài tháng của năm xét: giỗ ngày 30
  /// gặp tháng 29 ngày thì làm ngày 29; còn lại giữ nguyên.
  /// Hàm thuần, không tra lịch.
  static int dieuChinhNgayGio(int ngayGio, int soNgayCuaThang) =>
      ngayGio > soNgayCuaThang ? soNgayCuaThang : ngayGio;

  /// Ngày dương của giỗ (ngày/tháng âm) trong năm âm [namAm], đã áp
  /// quy tắc 30→29. Giỗ mặc định tháng chính; [nhuan]=true mà năm đó
  /// không nhuận tháng ấy thì rơi về tháng chính. `null` nếu ngày/
  /// tháng giỗ không hợp lệ.
  static DateTime? ngayGioTrongNam({
    required int ngayAm,
    required int thangAm,
    required int namAm,
    bool nhuan = false,
  }) {
    if (ngayAm < 1 || ngayAm > 30 || thangAm < 1 || thangAm > 12) {
      return null;
    }
    var dungNhuan = nhuan;
    var soNgay = soNgayThangAm(namAm, thangAm, nhuan: dungNhuan);
    if (soNgay == null && dungNhuan) {
      dungNhuan = false;
      soNgay = soNgayThangAm(namAm, thangAm);
    }
    if (soNgay == null) return null;
    return amSangDuong(NgayAm(
      ngay: dieuChinhNgayGio(ngayAm, soNgay),
      thang: thangAm,
      nam: namAm,
      nhuan: dungNhuan,
    ));
  }

  // ------------------------------------------------------------------
  // Can chi phụ trợ
  // ------------------------------------------------------------------

  /// Chi giờ của giờ đồng hồ [gio] (0–23): Tý 23–1, Sửu 1–3, …
  /// Lịch đổi ngày 0:00 nên 23:xx vẫn thuộc ngày dương đang xét.
  static int chiGioCuaGio(int gio) => ((gio + 1) ~/ 2) % 12;

  /// Can chi giờ theo Ngũ Thử Độn từ can ngày.
  static CanChi canChiGio(int canNgay, int chiGio) =>
      CanChi((2 * canNgay + chiGio) % 10, chiGio);

  /// Can chi tháng từ can năm + chi tháng (Ngũ Hổ Độn):
  /// can tháng Dần = (2×can năm + 2) mod 10, tiến dần theo chi.
  static CanChi _canChiThang(int canNam, int chiThang) {
    final canDan = (2 * canNam + 2) % 10;
    final lech = (chiThang - 2) % 12; // Dần = 2
    return CanChi((canDan + lech) % 10, chiThang);
  }

  // ------------------------------------------------------------------
  // Tiết khí (cache bảng giao tiết theo năm dương)
  // ------------------------------------------------------------------

  static final Map<int, List<({TietKhi tiet, DateTime giao})>>
      _bangTietCache = {};

  /// 24 tiết giao trong năm dương [nam], xếp theo thời gian.
  static List<({TietKhi tiet, DateTime giao})> _bangTiet(int nam) {
    return _bangTietCache.putIfAbsent(nam, () {
      final ds = [
        for (final tiet in TietKhi.values)
          (tiet: tiet, giao: KyMonTietKhi.gioGiao(tiet, nam)),
      ]..sort((a, b) => a.giao.compareTo(b.giao));
      return ds;
    });
  }

  /// 24 mốc giao tiết trong năm dương [nam], xếp theo thời gian —
  /// dùng cho nhắc tiết khí (báo sáng ngày giao tiết).
  static List<({TietKhi tiet, String ten, DateTime giao})> giaoTietTrongNam(
    int nam,
  ) => [
    for (final muc in _bangTiet(nam))
      (tiet: muc.tiet, ten: tenTietKhi[muc.tiet]!, giao: muc.giao),
  ];

  /// Tiết hiện hành + tiết kế tiếp cho một ngày (ngày giao tiết
  /// thuộc tiết mới — quy ước lịch vạn niên theo ngày).
  static TietKhiNgay _tietKhiCuaNgay(DateTime ngay) {
    final tatCa = [
      ..._bangTiet(ngay.year - 1),
      ..._bangTiet(ngay.year),
      ..._bangTiet(ngay.year + 1),
    ];
    var i = 0;
    for (var j = 0; j < tatCa.length; j++) {
      final giaoNgay = DateTime(
          tatCa[j].giao.year, tatCa[j].giao.month, tatCa[j].giao.day);
      if (!giaoNgay.isAfter(ngay)) i = j;
    }
    final hienHanh = tatCa[i];
    final keTiep = tatCa[i + 1];
    return TietKhiNgay(
      hienHanh: hienHanh.tiet,
      tenHienHanh: tenTietKhi[hienHanh.tiet]!,
      giaoHienHanh: hienHanh.giao,
      laNgayGiaoTiet: hienHanh.giao.year == ngay.year &&
          hienHanh.giao.month == ngay.month &&
          hienHanh.giao.day == ngay.day,
      keTiep: keTiep.tiet,
      tenKeTiep: tenTietKhi[keTiep.tiet]!,
      giaoKeTiep: keTiep.giao,
    );
  }

  /// Chi tháng tiết khí của tiết [tiet]: 12 tiết mở tháng chi
  /// (Lập Xuân→Dần…Tiểu Hàn→Sửu), trung khí thuộc tháng của tiết
  /// liền trước. Enum [TietKhi] bắt đầu từ Đông Chí.
  static int chiThangTietCuaTiet(TietKhi tiet) =>
      (((tiet.index - 3) % 24) ~/ 2 + 2) % 12;

  // ------------------------------------------------------------------
  // Model ngày / tháng
  // ------------------------------------------------------------------

  /// Model đầy đủ của một ngày dương. Ném [ArgumentError] nếu ngoài
  /// phạm vi 01/01/1900–31/12/2100.
  static LichNgay ngay(DateTime duong) {
    final d = DateTime(duong.year, duong.month, duong.day);
    if (d.isBefore(DateTime(namMin)) ||
        d.isAfter(DateTime(namMax, 12, 31))) {
      throw ArgumentError(
          'Ngày ngoài phạm vi $namMin–$namMax: ${d.toIso8601String()}');
    }
    final am = duongSangAm(d);

    // Can chi vạn niên.
    final canChiNam = CanChi.tuChiSo60((am.nam - 4) % 60);
    final chiThangAm = (am.thang + 1) % 12; // Giêng=Dần … Chạp=Sửu
    final canChiThang = _canChiThang(canChiNam.can, chiThangAm);
    final jdn = jdFromDate(d.day, d.month, d.year);
    final canChiNgay = CanChi.tuChiSo60((jdn + 49) % 60);

    // Tiết khí + tháng tiết.
    final tietKhi = _tietKhiCuaNgay(d);
    final chiThangTiet = chiThangTietCuaTiet(tietKhi.hienHanh);

    // Can chi tứ trụ: năm đổi Lập Xuân (theo ngày giao), tháng đổi
    // giao tiết (chi tháng tiết).
    final lapXuan = KyMonTietKhi.gioGiao(TietKhi.lapXuan, d.year);
    final lapXuanNgay =
        DateTime(lapXuan.year, lapXuan.month, lapXuan.day);
    final namTuTru = d.isBefore(lapXuanNgay) ? d.year - 1 : d.year;
    final canChiNamTuTru = CanChi.tuChiSo60((namTuTru - 4) % 60);
    final canChiThangTuTru =
        _canChiThang(canChiNamTuTru.can, chiThangTiet);

    // Hoàng/hắc đạo theo tháng âm; giờ hoàng đạo theo chi ngày.
    final than = vong12Than[
        (canChiNgay.chi - chiThanhLong(chiThangAm)) % 12];
    final thanhLongGio = chiThanhLong(canChiNgay.chi);
    final gioHoangDao = <GioHoangDao>[
      for (var chiGio = 0; chiGio < 12; chiGio++)
        if (vong12Than[(chiGio - thanhLongGio) % 12].hoangDao)
          GioHoangDao(
            canChi: canChiGio(canChiNgay.can, chiGio),
            tuGio: (2 * chiGio + 23) % 24,
            denGio: (2 * chiGio + 1) % 24 == 0
                ? 24
                : (2 * chiGio + 1) % 24,
            than: vong12Than[(chiGio - thanhLongGio) % 12],
          ),
    ];

    // Trực theo tháng tiết; Phá = Nguyệt Phá.
    final truc = Truc.values[(canChiNgay.chi - chiThangTiet) % 12];

    // Hướng xuất hành.
    final hy = hyThanTheoCan[canChiNgay.can];
    final tai = taiThanTheoCan[canChiNgay.can];
    Huong? hac;
    for (final doan in hacThanTheoVong60) {
      if (canChiNgay.chiSo60 >= doan.tu &&
          canChiNgay.chiSo60 <= doan.den) {
        hac = doan.huong;
        break;
      }
    }

    // Tuổi xung/hợp theo chi ngày.
    final chiXung = (canChiNgay.chi + 6) % 12;
    final chiLucHop = (13 - canChiNgay.chi) % 12;
    final chiTamHop = [
      for (var c = 0; c < 12; c++)
        if (c != canChiNgay.chi && c % 4 == canChiNgay.chi % 4) c,
    ];

    // Ngày kỵ: theo số ngày âm, áp cả tháng nhuận; Nguyệt Phá theo
    // tháng tiết.
    final ngayKy = <NgayKy>[
      if (ngayTamNuong.contains(am.ngay))
        const NgayKy(LoaiNgayKy.tamNuong,
            'Dân gian kiêng việc lớn'),
      if (ngayNguyetKy.contains(am.ngay))
        const NgayKy(LoaiNgayKy.nguyetKy,
            'Dân gian kiêng đi xa, khởi sự'),
      if ((duongCongTheoThang[am.thang] ?? const []).contains(am.ngay))
        const NgayKy(LoaiNgayKy.duongCong,
            'Dân gian kiêng việc lớn'),
      if (truc == Truc.pha)
        const NgayKy(LoaiNgayKy.nguyetPha,
            'Chi ngày xung chi tháng tiết; sách cổ xếp đại hung '
            'cho việc lớn'),
    ];

    // Thiên/Nguyệt Đức theo tháng tiết.
    bool xetDuc(ODuc o) =>
        (o.can != null && o.can == canChiNgay.can) ||
        (o.chi != null && o.chi == canChiNgay.chi);
    final coThienDuc = xetDuc(thienDucTheoChiThangTiet[chiThangTiet]);
    final coThienDucHop =
        xetDuc(thienDucHopTheoChiThangTiet[chiThangTiet]);
    final coNguyetDuc =
        nguyetDucCanTheoChiThangTiet[chiThangTiet] == canChiNgay.can;
    final coNguyetDucHop =
        nguyetDucHopCanTheoChiThangTiet[chiThangTiet] == canChiNgay.can;

    // Lễ: dương cố định + âm tháng chính; Tết mùng 1–3; Tất niên/
    // Giao thừa = ngày cuối tháng Chạp (mai là mùng 1 Tết).
    final leDuong = leDuongLich[(d.month, d.day)];
    final leAm = am.nhuan ? null : leAmLich[(am.thang, am.ngay)];
    final le = <LeNgay>[
      ?leDuong,
      ?leAm,
      if (!am.nhuan && am.thang == 1 && am.ngay <= 3)
        const LeNgay(
          'Tết Nguyên Đán',
          LoaiLe.nghiLe,
          ghiChu: 'Nghỉ Tết theo thông báo hằng năm',
        ),
      if (!am.nhuan &&
          am.thang == 12 &&
          duongSangAm(d.add(const Duration(days: 1))).ngay == 1 &&
          duongSangAm(d.add(const Duration(days: 1))).thang == 1)
        const LeNgay('Tất niên / Giao thừa', LoaiLe.truyenThong),
    ];

    // Đếm ngược Tết.
    final int soNgayDenTet;
    if (am.ngay == 1 && am.thang == 1 && !am.nhuan) {
      soNgayDenTet = 0;
    } else {
      final tetKe = amSangDuong(
          NgayAm(ngay: 1, thang: 1, nam: am.nam + 1))!;
      soNgayDenTet = tetKe.difference(d).inDays;
    }

    return LichNgay(
      duong: d,
      am: am,
      canChiNam: canChiNam,
      canChiThang: canChiThang,
      canChiNgay: canChiNgay,
      canChiNamTuTru: canChiNamTuTru,
      canChiThangTuTru: canChiThangTuTru,
      than: than,
      truc: truc,
      chiThangTiet: chiThangTiet,
      gioHoangDao: gioHoangDao,
      hyThan: hy.huong,
      gioHyThan: hy.chiGio,
      taiThan: tai,
      hacThan: hac,
      chiTuoiXung: chiXung,
      chiTuoiLucHop: chiLucHop,
      chiTuoiTamHop: chiTamHop,
      ngayKy: ngayKy,
      coThienDuc: coThienDuc,
      coThienDucHop: coThienDucHop,
      coNguyetDuc: coNguyetDuc,
      coNguyetDucHop: coNguyetDucHop,
      le: le,
      tietKhi: tietKhi,
      cham: _chamNgay(
        than: than,
        ngayKy: ngayKy,
        coThienDuc: coThienDuc,
        coThienDucHop: coThienDucHop,
        coNguyetDuc: coNguyetDuc,
        coNguyetDucHop: coNguyetDucHop,
      ),
      soNgayDenTet: soNgayDenTet,
    );
  }

  /// Chấm ngày 3 mức — quy tắc minh bạch (xem [MucChamNgay]):
  /// hoàng đạo + không kỵ = Tốt; hắc đạo hoặc kỵ nặng = Xấu;
  /// hoàng đạo + kỵ dân gian nhẹ = Bình thường.
  static ChamNgay _chamNgay({
    required Than12 than,
    required List<NgayKy> ngayKy,
    required bool coThienDuc,
    required bool coThienDucHop,
    required bool coNguyetDuc,
    required bool coNguyetDucHop,
  }) {
    final coKyNang = ngayKy.any((k) => k.nang);
    final muc = (!than.hoangDao || coKyNang)
        ? MucChamNgay.xau
        : (ngayKy.isEmpty ? MucChamNgay.tot : MucChamNgay.binh);
    final lyDo = <String>[
      than.hoangDao
          ? 'Hoàng đạo (${than.ten})'
          : 'Hắc đạo (${than.ten})',
      if (coThienDuc) 'Có sao Thiên Đức',
      if (coThienDucHop) 'Có sao Thiên Đức hợp',
      if (coNguyetDuc) 'Có sao Nguyệt Đức',
      if (coNguyetDucHop) 'Có sao Nguyệt Đức hợp',
      for (final k in ngayKy) 'Vướng ${k.ten} — ${k.moTa.toLowerCase()}',
    ];
    return ChamNgay(muc, lyDo);
  }

  /// Toàn bộ ngày của một tháng dương, theo thứ tự ngày 1→cuối tháng.
  /// Tuần bắt đầu thứ Hai: giao diện tự đệm ô trống theo
  /// `thang(...).first.thu` (thứ Hai=1). Ném [ArgumentError] nếu
  /// năm ngoài 1900–2100 hoặc tháng ngoài 1–12.
  static List<LichNgay> thang(int nam, int thang) {
    if (nam < namMin || nam > namMax || thang < 1 || thang > 12) {
      throw ArgumentError('Tháng ngoài phạm vi: $thang/$nam');
    }
    final soNgay = DateTime(nam, thang + 1, 0).day;
    return [
      for (var ngay = 1; ngay <= soNgay; ngay++)
        LichEngine.ngay(DateTime(nam, thang, ngay)),
    ];
  }
}
