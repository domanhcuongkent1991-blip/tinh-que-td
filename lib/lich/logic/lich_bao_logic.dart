/// Logic thuần tính mốc báo + ảnh chụp widget module Lịch.
///
/// Không đụng Flutter/native: đầu vào là sự kiện + cấu hình + thời
/// điểm hiện tại, đầu ra là danh sách [MocBao] (3 năm tới) và JSON
/// ảnh chụp widget ±37 ngày. Quy tắc đã chốt:
/// - Giỗ âm qua [LichEngine.ngayGioTrongNam]: 30 tháng thiếu → 29,
///   chỉ tháng chính (nhuận không lặp).
/// - Hằng tháng âm: kẹp 30→29 khi tháng thiếu, bỏ tháng nhuận.
/// - Hằng năm dương 29/2 → 28/2 năm thường; hằng tháng dương kẹp
///   ngày cuối tháng (31 → 30/28/29 tùy tháng).
/// - Rằm (15 âm) / mùng một âm / giao tiết khí khi bật trong cấu
///   hình, báo sáng giờ cấu hình (mặc định 7:00) đúng ngày.
/// - Chỉ giữ mốc có thời điểm báo ở tương lai.
library;

import 'dart:convert';

import '../model/lich_bao_model.dart';
import '../model/lich_model.dart';
import 'dinh_dang_lich.dart';
import 'lich_engine.dart';

/// Số năm tính mốc báo trước (mỗi lần đồng bộ đặt lại toàn bộ).
const int soNamTinhMoc = 3;

/// Trần số mốc gửi xuống native: Android giới hạn ~500 alarm chờ mỗi
/// app, vượt trần ném SecurityException. Chỉ gửi [tranMocBao] mốc gần
/// nhất; mở app lại đồng bộ tiếp phần sau nên nhắc gần luôn đủ.
const int tranMocBao = 400;

/// Báo bù sau thời điểm người dùng vừa tạo/bật nhắc bao lâu.
const Duration treBaoBu = Duration(minutes: 1);

/// Ảnh chụp widget phủ ±[soNgayMoiChieuAnhChupWidget] ngày quanh hôm
/// nay (tổng 75 ngày): nút ‹ › kẹp ±30 ngày, cộng thêm 7 ngày mỗi
/// chiều để dải tuần T2–CN của ngày ở biên ±30 vẫn đủ 7 ô và sự kiện
/// gần nhất sau ngày biên vẫn tra được (Hướng A, 15/12/2026).
const int soNgayMoiChieuAnhChupWidget = 37;

DateTime _chiNgay(DateTime d) => DateTime(d.year, d.month, d.day);

int _soNgayThangDuong(int nam, int thang) => DateTime(nam, thang + 1, 0).day;

/// Các ngày sự kiện (chỉ phần ngày) của [sk] rơi trong
/// [tuNgay, denNgay] (gồm hai đầu), xếp tăng dần.
///
/// Không xét [SuKienLich.bat] — nơi gọi tự lọc; hàm này dùng chung
/// cho mốc báo, đếm ngược và ảnh chụp widget.
List<DateTime> cacNgaySuKien(
  SuKienLich sk, {
  required DateTime tuNgay,
  required DateTime denNgay,
}) {
  final tu = _chiNgay(tuNgay);
  final den = _chiNgay(denNgay);
  if (den.isBefore(tu)) return const [];
  final ketQua = <DateTime>[];
  void them(DateTime? d) {
    if (d == null) return;
    final ngay = _chiNgay(d);
    if (!ngay.isBefore(tu) && !ngay.isAfter(den)) ketQua.add(ngay);
  }

  switch (sk.loai) {
    case LoaiSuKienLich.gioAm:
      // Năm âm lệch năm dương tối đa 1: quét dư hai đầu rồi lọc.
      for (var namAm = tu.year - 1; namAm <= den.year + 1; namAm++) {
        them(
          LichEngine.ngayGioTrongNam(
            ngayAm: sk.ngay,
            thangAm: sk.thang,
            namAm: namAm,
          ),
        );
      }
    case LoaiSuKienLich.hangNamDuong:
      for (var nam = tu.year; nam <= den.year; nam++) {
        final ngayKep = sk.ngay > _soNgayThangDuong(nam, sk.thang)
            ? _soNgayThangDuong(nam, sk.thang)
            : sk.ngay;
        them(DateTime(nam, sk.thang, ngayKep));
      }
    case LoaiSuKienLich.hangThangAm:
      // Duyệt tháng âm chính liên tiếp; tháng nhuận không xét nên
      // không bao giờ lặp hai lần trong cùng một tháng số.
      final amTu = LichEngine.duongSangAm(tu);
      var nam = amTu.nam;
      var thang = amTu.thang;
      // Trần vòng lặp: số tháng dương trong khoảng + dư 2 đầu.
      final soThangToiDa =
          (den.year - tu.year) * 12 + (den.month - tu.month) + 4;
      for (var i = 0; i < soThangToiDa; i++) {
        final soNgay = LichEngine.soNgayThangAm(nam, thang);
        if (soNgay != null) {
          final ngayKep = sk.ngay > soNgay ? soNgay : sk.ngay;
          them(
            LichEngine.amSangDuong(
              NgayAm(ngay: ngayKep, thang: thang, nam: nam),
            ),
          );
        }
        thang++;
        if (thang > 12) {
          thang = 1;
          nam++;
        }
      }
    case LoaiSuKienLich.hangThangDuong:
      var nam = tu.year;
      var thang = tu.month;
      while (nam < den.year || (nam == den.year && thang <= den.month)) {
        final ngayKep = sk.ngay > _soNgayThangDuong(nam, thang)
            ? _soNgayThangDuong(nam, thang)
            : sk.ngay;
        them(DateTime(nam, thang, ngayKep));
        thang++;
        if (thang > 12) {
          thang = 1;
          nam++;
        }
      }
    case LoaiSuKienLich.motLan:
      if (sk.nam != null) them(DateTime(sk.nam!, sk.thang, sk.ngay));
  }
  ketQua.sort();
  return ketQua;
}

/// Lần tới của một sự kiện + số ngày còn lại (0 = hôm nay), cho UI
/// đếm ngược. `null` nếu không còn lần nào (một lần đã qua).
({DateTime ngay, int soNgayConLai})? suKienKeTiep(
  SuKienLich sk, {
  required DateTime bayGio,
}) {
  final homNay = _chiNgay(bayGio);
  // Quét 2 năm tới là đủ cho mọi loại lặp (giỗ/hằng năm ≤ 1 năm nữa).
  final ds = cacNgaySuKien(
    sk,
    tuNgay: homNay,
    denNgay: DateTime(homNay.year + 2, homNay.month, homNay.day),
  );
  if (ds.isEmpty) return null;
  final ngay = ds.first;
  return (ngay: ngay, soNgayConLai: ngay.difference(homNay).inDays);
}

/// Hash FNV-1a 32-bit của chuỗi nguồn → mã mốc dương 31-bit, khác 0.
/// Ổn định giữa các lần chạy/máy (không dùng hashCode của Dart).
int _maMocTuNguon(String nguon) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(nguon)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  final ma = hash & 0x7fffffff;
  return ma == 0 ? 1 : ma;
}

String _noiDungSuKien(SuKienLich sk, DateTime ngaySuKien) {
  final ngayDuong = ngayDuongNgan(ngaySuKien);
  final chiTiet = switch (sk.loai) {
    LoaiSuKienLich.gioAm => '${sk.ngay}/${sk.thang} âm lịch ($ngayDuong)',
    LoaiSuKienLich.hangThangAm => 'ngày ${sk.ngay} âm lịch ($ngayDuong)',
    _ => ngayDuong,
  };
  return switch (sk.nhacTruocNgay) {
    0 => 'Hôm nay: ${sk.ten} — $chiTiet.',
    1 => 'Ngày mai: ${sk.ten} — $chiTiet.',
    _ => 'Còn ${sk.nhacTruocNgay} ngày: ${sk.ten} — $chiTiet.',
  };
}

/// Tính mốc báo trong [soNam] năm tới kể từ [bayGio]: sự kiện đang
/// bật + nhắc tự động theo cấu hình. Chỉ mốc tương lai, xếp theo thời
/// điểm báo, cắt còn [tranMocBao] mốc gần nhất gửi native; mã mốc ổn
/// định và không trùng nhau.
///
/// Báo bù (mục soát bug): sự kiện trong [baoBuChoSuKienId] (vừa
/// tạo/sửa/bật/nhập ở lần lưu này) hoặc nhắc tự động khi
/// [baoBuTuDong] (vừa bật) mà giờ nhắc kỳ gần nhất đã qua nhưng ngày
/// sự kiện chưa qua thì sinh một mốc bù lúc [bayGio] + [treBaoBu]
/// thay vì mất nhắc kỳ này. Đồng bộ thường (mở app) không truyền hai
/// tham số này nên không báo lặp.
List<MocBao> tinhMocBao({
  required List<SuKienLich> suKien,
  required CauHinhBao cauHinh,
  required DateTime bayGio,
  int soNam = soNamTinhMoc,
  Set<String> baoBuChoSuKienId = const {},
  bool baoBuTuDong = false,
}) {
  final homNay = _chiNgay(bayGio);
  // Hạn cuối: hết ngày cùng ngày sau [soNam] năm (kẹp 29/2 → 28/2).
  final namHan = homNay.year + soNam;
  final ngayHan = homNay.day > _soNgayThangDuong(namHan, homNay.month)
      ? _soNgayThangDuong(namHan, homNay.month)
      : homNay.day;
  final hanCuoi = DateTime(namHan, homNay.month, ngayHan, 23, 59, 59);
  // Ngày sự kiện có thể ở sau hạn một chút nếu nhắc trước dài; quét
  // dư 31 ngày rồi lọc theo thời điểm báo.
  final denNgayQuet = hanCuoi.add(const Duration(days: 31));

  // (nguon, tieuDe, noiDung, thoiGian, ngayMo, choPhepBu, khoaBu)
  // trước khi gán mã. khoaBu gom các kỳ của cùng một nguồn để chỉ bù
  // một mốc gần nhất cho mỗi nguồn.
  final tho = <(String, String, String, DateTime, DateTime, bool, String)>[];

  for (final sk in suKien) {
    if (!sk.bat) continue;
    for (final ngaySuKien in cacNgaySuKien(
      sk,
      tuNgay: homNay,
      denNgay: denNgayQuet,
    )) {
      final ngayBao = ngaySuKien.subtract(Duration(days: sk.nhacTruocNgay));
      tho.add((
        'sk|${sk.id}|${maNgay(ngaySuKien)}|truoc${sk.nhacTruocNgay}',
        sk.ten,
        _noiDungSuKien(sk, ngaySuKien),
        DateTime(
          ngayBao.year,
          ngayBao.month,
          ngayBao.day,
          sk.gioBao,
          sk.phutBao,
        ),
        ngaySuKien,
        baoBuChoSuKienId.contains(sk.id),
        'sk|${sk.id}',
      ));
    }
  }

  if (cauHinh.baoRam || cauHinh.baoMungMot) {
    final amTu = LichEngine.duongSangAm(homNay);
    var nam = amTu.nam;
    var thang = amTu.thang;
    final soThangToiDa = soNam * 12 + 4;
    for (var i = 0; i < soThangToiDa; i++) {
      if (cauHinh.baoMungMot) {
        final d = LichEngine.amSangDuong(
          NgayAm(ngay: 1, thang: thang, nam: nam),
        );
        if (d != null) {
          tho.add((
            'mungmot|$nam-$thang',
            'Mùng một âm lịch',
            'Hôm nay là mùng 1 tháng $thang âm lịch '
                '(${ngayDuongNgan(d)}).',
            DateTime(d.year, d.month, d.day, cauHinh.gioBao, cauHinh.phutBao),
            d,
            baoBuTuDong,
            'mungmot',
          ));
        }
      }
      if (cauHinh.baoRam) {
        final d = LichEngine.amSangDuong(
          NgayAm(ngay: 15, thang: thang, nam: nam),
        );
        if (d != null) {
          tho.add((
            'ram|$nam-$thang',
            'Rằm âm lịch',
            'Hôm nay là ngày rằm tháng $thang âm lịch '
                '(${ngayDuongNgan(d)}).',
            DateTime(d.year, d.month, d.day, cauHinh.gioBao, cauHinh.phutBao),
            d,
            baoBuTuDong,
            'ram',
          ));
        }
      }
      thang++;
      if (thang > 12) {
        thang = 1;
        nam++;
      }
    }
  }

  if (cauHinh.baoTietKhi) {
    for (var nam = homNay.year; nam <= hanCuoi.year; nam++) {
      for (final muc in LichEngine.giaoTietTrongNam(nam)) {
        final ngayGiao = _chiNgay(muc.giao);
        final gioGiao =
            '${muc.giao.hour.toString().padLeft(2, '0')}:'
            '${muc.giao.minute.toString().padLeft(2, '0')}';
        tho.add((
          'tiet|${muc.tiet.name}|$nam',
          'Tiết khí ${muc.ten}',
          'Hôm nay giao tiết ${muc.ten} lúc $gioGiao.',
          DateTime(
            ngayGiao.year,
            ngayGiao.month,
            ngayGiao.day,
            cauHinh.gioBao,
            cauHinh.phutBao,
          ),
          ngayGiao,
          baoBuTuDong,
          'tiet',
        ));
      }
    }
  }

  // Lọc mốc tương lai trong hạn; mốc được phép bù mà giờ nhắc đã qua
  // nhưng ngày sự kiện chưa qua (ngayMo >= hôm nay) thì dời thành mốc
  // bù ngay sau bayGio — mỗi nguồn chỉ bù kỳ gần nhất một mốc.
  final daBu = <String>{};
  final hopLe = <(String, String, String, DateTime, DateTime, bool)>[];
  final thoSapXep = [...tho]
    ..sort((a, b) {
      final theoNgayMo = a.$5.compareTo(b.$5);
      return theoNgayMo != 0 ? theoNgayMo : a.$4.compareTo(b.$4);
    });
  for (final m in thoSapXep) {
    if (m.$4.isAfter(bayGio)) {
      if (!m.$4.isAfter(hanCuoi)) {
        hopLe.add((m.$1, m.$2, m.$3, m.$4, m.$5, false));
      }
    } else if (m.$6 && !m.$5.isBefore(homNay) && daBu.add(m.$7)) {
      hopLe.add((m.$1, m.$2, m.$3, bayGio.add(treBaoBu), m.$5, true));
    }
  }
  hopLe.sort((a, b) {
    final theoGio = a.$4.compareTo(b.$4);
    return theoGio != 0 ? theoGio : a.$1.compareTo(b.$1);
  });

  // Trần alarm Android: chỉ giữ tranMocBao mốc gần nhất.
  final guiNative = hopLe.take(tranMocBao);

  // Gán mã: hash nguồn; trùng mã (hiếm) thì dò tuyến tính +1 theo
  // thứ tự đã sắp xếp — vẫn xác định, không trùng trong một lần đặt.
  final daDung = <int>{};
  final ketQua = <MocBao>[];
  for (final m in guiNative) {
    var ma = _maMocTuNguon(m.$1);
    while (daDung.contains(ma)) {
      ma = ma >= 0x7ffffffe ? 1 : ma + 1;
    }
    daDung.add(ma);
    ketQua.add(
      MocBao(
        id: ma,
        tieuDe: m.$2,
        noiDung: m.$3,
        thoiGian: m.$4,
        ngayMo: m.$5,
        nguon: m.$1,
        baoBu: m.$6,
      ),
    );
  }
  return ketQua;
}

/// Ảnh chụp widget: ±[soNgayMoiChieu] ngày quanh hôm nay (mặc định
/// ±37, tổng 75 ngày) cho widget tờ lịch 4×2 + 2×2, nút ‹ › kẹp ±30,
/// dải tuần khi kéo 4×3 và sự kiện gần nhất.
///
/// Định dạng JSON (hợp đồng với làn native):
/// `{"capNhat": "ISO 8601", "ngay": [{ngay, thu, thuNgan, soNgay,
/// thangNam, duong, duongNgan, am, amNgay, amChu, amDayDu, canChi,
/// canChiThang, tietKhi, hoangDao, than, cham, gioTot, gioTotNgan,
/// suKien, suKienGan}]}` trong đó `ngay` là `yyyy-MM-dd`,
/// `thu` vd "thứ Bảy", `soNgay` là số ngày dương trong tháng (số rất
/// lớn trên tờ lịch), `thangNam` vd "Tháng 12 · 2026" (dòng đầu
/// tờ lịch), `duong` vd "12/12/2026", `duongNgan` vd "12/12",
/// `am` vd "4/11" ("1/6 nhuận" nếu tháng nhuận), `amNgay` là số ngày
/// âm cho dải tuần, `amChu` vd "4 tháng Một" ("1 tháng Sáu nhuận"
/// nếu tháng nhuận — nhãn nhuận luôn hiện), `amDayDu` vd
/// "Âm lịch 4 tháng 11", `canChi`/`canChiThang` vd "Canh Thân"/
/// "Kỷ Hợi", `tietKhi` vd "Đại tuyết", `than` vd "Thanh Long",
/// `cham` là nhãn chấm ngày ("Tốt"/"Bình thường"/"Xấu"),
/// `gioTot` (khóa hợp đồng native, không hiển thị) nối đủ 6 giờ
/// hoàng đạo dạng ngắn bằng " · " vd
/// "Tý 23–1 · Thìn 7–9", `gioTotNgan` chỉ tên chi vd
/// "Tý · Sửu · Thìn · Tỵ · Mùi · Tuất" cho dải giờ đáy 4×2,
/// `suKien` là tên các sự kiện đang bật rơi vào ngày đó nối bằng
/// " · " hoặc rỗng, `suKienGan` là sự kiện đang bật gần nhất SAU
/// ngày đó trong ảnh chụp dạng "Tên — còn N ngày" hoặc rỗng.
///
/// Ngày ngoài phạm vi engine 1900–2100 bị bỏ khỏi ảnh chụp (chỉ xảy
/// ra sát hai đầu phạm vi); phía native thiếu mục nào thì hiện
/// "Mở Tinh Quẻ để cập nhật" cho ngày đó.
Map<String, dynamic> anhChupWidget({
  required List<SuKienLich> suKien,
  required DateTime bayGio,
  int soNgayMoiChieu = soNgayMoiChieuAnhChupWidget,
}) {
  final homNay = _chiNgay(bayGio);
  final tuNgay = homNay.subtract(Duration(days: soNgayMoiChieu));
  final denNgay = homNay.add(Duration(days: soNgayMoiChieu));

  final suKienTheoNgay = <String, List<String>>{};
  for (final sk in suKien) {
    if (!sk.bat) continue;
    for (final d in cacNgaySuKien(sk, tuNgay: tuNgay, denNgay: denNgay)) {
      suKienTheoNgay.putIfAbsent(maNgay(d), () => []).add(sk.ten);
    }
  }

  // Ngày sự kiện tăng dần để tra sự kiện gần nhất sau từng ngày.
  final ngaySuKien = suKienTheoNgay.keys.toList()..sort();
  String suKienGanSau(DateTime d) {
    for (final khoa in ngaySuKien) {
      final ngaySk = DateTime.parse(khoa);
      if (!ngaySk.isAfter(d)) continue;
      final con = ngaySk.difference(d).inDays;
      final ten = suKienTheoNgay[khoa]!.first;
      return '$ten — còn $con ngày';
    }
    return '';
  }

  const tenThangAm = [
    'Giêng', 'Hai', 'Ba', 'Tư', 'Năm', 'Sáu',
    'Bảy', 'Tám', 'Chín', 'Mười', 'Một', 'Chạp',
  ];
  final dsNgay = <Map<String, dynamic>>[];
  for (var i = -soNgayMoiChieu; i <= soNgayMoiChieu; i++) {
    final d = homNay.add(Duration(days: i));
    if (d.year < LichEngine.namMin || d.year > LichEngine.namMax) continue;
    final n = LichEngine.ngay(d);
    dsNgay.add({
      'ngay': maNgay(d),
      'thu': tenThu(d),
      'thuNgan': switch (d.weekday) {
        DateTime.monday => 'T2',
        DateTime.tuesday => 'T3',
        DateTime.wednesday => 'T4',
        DateTime.thursday => 'T5',
        DateTime.friday => 'T6',
        DateTime.saturday => 'T7',
        _ => 'CN',
      },
      'soNgay': d.day,
      'thangNam': 'Tháng ${d.month} · ${d.year}',
      'duong': ngayDuongNgan(d),
      'duongNgan': '${d.day}/${d.month}',
      'am': n.am.tenNgan,
      'amNgay': n.am.ngay,
      'amChu':
          '${n.am.ngay} tháng ${tenThangAm[n.am.thang - 1]}'
          '${n.am.nhuan ? ' nhuận' : ''}',
      'amDayDu':
          'Âm lịch ${n.am.ngay} tháng ${n.am.thang}'
          '${n.am.nhuan ? ' nhuận' : ''}',
      'canChi': n.canChiNgay.ten,
      'canChiThang': n.canChiThang.ten,
      'tietKhi': n.tietKhi.tenHienHanh,
      'hoangDao': n.hoangDao,
      'than': n.than.ten,
      'cham': n.cham.muc.nhan,
      'gioTot': [
        for (final gio in n.gioHoangDao)
          '${gio.canChi.tenChi} ${gio.tuGio}–${gio.denGio}',
      ].join(' · '),
      'gioTotNgan': [for (final gio in n.gioHoangDao) gio.canChi.tenChi]
          .join(' · '),
      'suKien': (suKienTheoNgay[maNgay(d)] ?? const []).join(' · '),
      'suKienGan': suKienGanSau(d),
    });
  }
  return {'capNhat': bayGio.toIso8601String(), 'ngay': dsNgay};
}

/// [anhChupWidget] dạng chuỗi JSON gửi qua kênh native.
String anhChupWidgetJson({
  required List<SuKienLich> suKien,
  required DateTime bayGio,
  int soNgayMoiChieu = soNgayMoiChieuAnhChupWidget,
}) => jsonEncode(
  anhChupWidget(suKien: suKien, bayGio: bayGio, soNgayMoiChieu: soNgayMoiChieu),
);
