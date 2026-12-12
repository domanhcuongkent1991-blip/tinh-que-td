/// Engine lập bàn Kỳ Môn Thời gia — pháp Chuyển Bàn – Sách Bổ.
///
/// Thuật toán theo spec 2026-12-05 §7.2 (8 bước chính + quy tắc
/// cung 5), đã đối chiếu 12 vector + B7 trong
/// `test/fixtures/kymon/ban_trang_12.json`.
///
/// Quy ước đã chốt, không hỏi lại:
/// - giờ đồng hồ VN (UTC+7), không hiệu chỉnh kinh độ;
/// - giờ ≥ 23:00 đổi trụ ngày sang hôm sau (Dạ Tý thuộc ngày mới);
/// - trụ năm theo Lập Xuân; Dịch Mã theo chi ngày;
/// - Thiên Cầm theo Thiên Nhuế (cung 2 dịch s1 bước, không cố định
///   ở Khôn 2); can rơi cung 5 gửi cung 2;
/// - nhãn trực phù lấy cung NGUYÊN, nhãn trực sử lấy cung ĐÃ GỬI.
///
/// LƯU Ý về hướng xoay sao/cửa: sao và cửa thiên bàn xoay THUẬN
/// vòng Lộ thư đúng s1/s2 bước ở CẢ hai độn, với
/// s1 = (idx Fky − idx Pky) mod 8, s2 = (idx Zky − idx Pky) mod 8.
/// (Chiều âm/dương đã nằm trong vị trí F/Z/P do địa bàn âm đi
/// nghịch.) Chỉ THẦN bàn mới đổi chiều theo độn: dương thuận,
/// âm nghịch theo vòng Lộ thư. Đã kiểm bằng cả 13 vector.
library;

import '../model/kymon_model.dart';
import 'kymon_bang_cuc.dart';
import 'kymon_tiet_khi.dart';
import 'kymon_truc_su.dart';

/// Can chi (bát tự) — tính nội bộ cho Kỳ Môn, theo công thức đã
/// kiểm bằng vector (JDN + Ngũ Hổ / Ngũ Thử Độn). Không dùng
/// `LunarService` (lối Tử Vi/Mai Hoa khác Kỳ Môn ở mốc đổi ngày
/// 23:00 và trụ năm Lập Xuân).
abstract final class KyMonCanChi {
  /// JDN (giờ Ngọ) của 2000-01-01 — mốc quy đổi can chi ngày.
  static const int _jdnMoc = 2451545;

  /// Trụ ngày của một ngày dương lịch (chỉ lấy phần ngày).
  /// Công thức (JDN + 49) mod 60, 0 = Giáp Tý.
  static Tru truNgay(DateTime ngay) {
    final soNgay = DateTime.utc(
      ngay.year,
      ngay.month,
      ngay.day,
    ).difference(DateTime.utc(2000, 1, 1)).inDays;
    final n = (_jdnMoc + soNgay + 49) % 60;
    return Tru(can: ThienCan.values[n % 10], chi: n % 12);
  }

  /// Trụ giờ theo Ngũ Thử Độn từ can ngày.
  /// Can giờ Tý = Giáp/ Bính/ Mậu/ Canh/ Nhâm theo can ngày
  /// Giáp-Kỷ / Ất-Canh / Bính-Tân / Đinh-Nhâm / Mậu-Quý.
  static Tru truGio(Tru truNgay, int hour) {
    final chiGio = (hour + 1) ~/ 2 % 12;
    const canGioTy = [0, 2, 4, 6, 8];
    final can = (canGioTy[truNgay.can.index % 5] + chiGio) % 10;
    return Tru(can: ThienCan.values[can], chi: chiGio);
  }

  /// Không vong của một trụ: 2 chi thiếu trong tuần của trụ đó.
  static List<int> khongVong(Tru tru) {
    final cu = tru.so60 ~/ 10 * 10;
    return [(cu + 10) % 12, (cu + 11) % 12];
  }

  /// Trụ năm theo Lập Xuân: trước giờ giao Lập Xuân của năm dương
  /// [dt.year] thì lấy năm trước.
  static Tru truNam(DateTime dt, {required DateTime lapXuanCuaNam}) {
    final nam = dt.isBefore(lapXuanCuaNam) ? dt.year - 1 : dt.year;
    final n = (nam - 4) % 60;
    return Tru(can: ThienCan.values[n % 10], chi: n % 12);
  }

  /// Trụ tháng theo tiết khí đang chạy (chi theo tiết, can theo
  /// Ngũ Hổ Độn từ can năm).
  static Tru truThang(Tru truNam, TietKhi tiet) {
    // Tiết lẻ mở tháng mới; tiết chẵn (trung khí) giữ tháng của
    // tiết lẻ trước. j = -1 (Đông Chí) coi là 23 (Đại Tuyết).
    var j = tiet.index.isOdd ? tiet.index : tiet.index - 1;
    if (j == -1) j = 23;
    final chiThang = ((j + 1) % 24) ~/ 2;
    final can = (2 * truNam.can.index + 2 + (chiThang - 2) % 12) % 10;
    return Tru(can: ThienCan.values[can], chi: chiThang);
  }
}

/// Cách lập bàn — tách riêng để sau này thêm Phi Bàn mà không sửa
/// engine chính (spec §7.1). Đợt 1 chỉ có [ChuyenBanSachBo].
abstract class CachLapBan {
  const CachLapBan();
  KyMonBan lap(KyMonInput input);
}

/// Pháp Chuyển Bàn – Sách Bổ (tháo bù, định nguyên theo phù đầu).
class ChuyenBanSachBo extends CachLapBan {
  const ChuyenBanSachBo();

  /// Vòng Lộ thư thuận (thứ tự xoay sao/cửa/thần, không có cung 5).
  static const List<int> loThu = [1, 8, 3, 4, 9, 2, 7, 6];

  /// Thứ tự bày địa bàn: Mậu, Kỷ, Canh, Tân, Nhâm, Quý, Đinh,
  /// Bính, Ất (Lục Nghi thuận, Tam Kỳ nghịch về thứ tự can).
  static const List<ThienCan> thuTuDiaBan = [
    ThienCan.mau,
    ThienCan.ky,
    ThienCan.canh,
    ThienCan.tan,
    ThienCan.nham,
    ThienCan.quy,
    ThienCan.dinh,
    ThienCan.binh,
    ThienCan.at,
  ];

  /// Sao bản vị theo cung (trung cung 5 = Thiên Cầm, không nằm
  /// trong vòng xoay).
  static const Map<int, CuuTinh> tinhBanVi = {
    1: CuuTinh.thienBong,
    2: CuuTinh.thienNhue,
    3: CuuTinh.thienXung,
    4: CuuTinh.thienPhu,
    6: CuuTinh.thienTam,
    7: CuuTinh.thienTru,
    8: CuuTinh.thienNham,
    9: CuuTinh.thienAnh,
  };

  /// Cửa bản vị theo cung (trung cung 5 không có cửa riêng).
  static const Map<int, BatMon> monBanVi = {
    1: BatMon.huu,
    2: BatMon.tu,
    3: BatMon.thuong,
    4: BatMon.doMon,
    6: BatMon.khai,
    7: BatMon.kinh,
    8: BatMon.sinh,
    9: BatMon.canh,
  };

  /// Thứ tự bát thần (cùng một dãy cả hai độn, chỉ đổi chiều đặt).
  static const List<BatThan> thuTuThan = [
    BatThan.trucPhu,
    BatThan.dangXa,
    BatThan.thaiAm,
    BatThan.lucHop,
    BatThan.bachHo,
    BatThan.huyenVu,
    BatThan.cuuDia,
    BatThan.cuuThien,
  ];

  /// Cung chứa một địa chi (Tý 1, Sửu/Dần 8, Mão 3, Thìn/Tỵ 4,
  /// Ngọ 9, Mùi/Thân 2, Dậu 7, Tuất/Hợi 6).
  static const List<int> cungCuaChi = [1, 8, 8, 3, 4, 4, 9, 2, 2, 7, 6, 6];

  /// Cung Dịch Mã theo chi ngày (Thân/Tý/Thìn→Dần, Dần/Ngọ/Tuất→
  /// Thân, Tỵ/Dậu/Sửu→Hợi, Hợi/Mão/Mùi→Tỵ), tra thẳng theo chi
  /// ngày 0–11 (Tý…Hợi): [8, 6, 2, 4, 8, 6, 2, 4, 8, 6, 2, 4].
  static const List<int> cungDichMaTheoChiNgay = [
    8,
    6,
    2,
    4,
    8,
    6,
    2,
    4,
    8,
    6,
    2,
    4,
  ];

  static int _idxLoThu(int cung) => loThu.indexOf(cung);

  static int _dichCungSo(int cung, int buoc, bool amDan) {
    final dich = amDan ? -buoc : buoc;
    return ((cung - 1 + dich) % 9) + 1;
  }

  @override
  KyMonBan lap(KyMonInput input) {
    final dt = input.thoiDiem;

    // Bước 1 — chuẩn hóa thời gian + bát tự.
    // Giờ ≥ 23:00: Dạ Tý thuộc ngày mới → trụ ngày lấy hôm sau.
    final ngayXem = dt.hour >= 23
        ? DateTime(dt.year, dt.month, dt.day).add(const Duration(days: 1))
        : DateTime(dt.year, dt.month, dt.day);
    final truNgay = KyMonCanChi.truNgay(ngayXem);
    final truGio = KyMonCanChi.truGio(truNgay, dt.hour);
    final tiet = KyMonTietKhi.hienHanh(dt);
    final lapXuan = KyMonTietKhi.gioGiao(TietKhi.lapXuan, dt.year);
    final truNam = KyMonCanChi.truNam(dt, lapXuanCuaNam: lapXuan);
    final truThang = KyMonCanChi.truThang(truNam, tiet.tiet);
    final khongVong = [
      KyMonCanChi.khongVong(truNam),
      KyMonCanChi.khongVong(truThang),
      KyMonCanChi.khongVong(truNgay),
      KyMonCanChi.khongVong(truGio),
    ];

    // Bước 2 — âm/dương độn, nguyên, cục.
    final amDan = KyMonBangCuc.amDan(tiet.tiet);
    final nguyen = KyMonBangCuc.nguyen(truNgay);
    final cuc = KyMonBangCuc.cuc(tiet.tiet, nguyen);

    // Bước 3 — địa bàn can: Mậu ở cung = số cục, đi qua cung số
    // (dương tăng, âm giảm). Can rơi cung 5 = can giữa.
    final diaBanCan = List<ThienCan?>.filled(10, null);
    for (var i = 0; i < thuTuDiaBan.length; i++) {
      diaBanCan[_dichCungSo(cuc, i, amDan)] = thuTuDiaBan[i];
    }
    final canGiua = diaBanCan[5]!;

    // Bước 4 — trục / trực phù / trực sử gốc.
    final truc = KyMonTrucSu.truc(truGio);
    final cungTrucPhu = diaBanCan.indexOf(truc);
    final cungTrucPhuKy = KyMonTrucSu.gui(cungTrucPhu);
    final trucPhuTinh = cungTrucPhu == 5
        ? CuuTinh.thienCam
        : tinhBanVi[cungTrucPhu]!;
    // P = 5: trực sử gọi "Trung Môn"; trường trucSuMon ghi cửa
    // bản vị của cung gửi 2 (Tử Môn) — nhãn lấy từ `nhanTrucSu`.
    final trucSuMon = monBanVi[cungTrucPhuKy]!;

    // Bước 5 — cung can giờ F (can Giáp → dùng nghi tuần thủ).
    final cungGio = truGio.can == ThienCan.giap
        ? cungTrucPhu
        : diaBanCan.indexOf(truGio.can);
    final cungGioKy = KyMonTrucSu.gui(cungGio);

    // Bước 6 — cung trực sử Z = P đi g' bước qua cung số.
    final gPrime = KyMonTrucSu.gioTrongCuc(truGio);
    final cungTrucSuNguyen = KyMonTrucSu.viTri(
      cungGoc: cungTrucPhu,
      buoc: gPrime,
      amDan: amDan,
    );
    final cungTrucSu = KyMonTrucSu.gui(cungTrucSuNguyen);
    final trucSuGui = cungTrucSuNguyen == 5;

    // Bước 7 — thiên bàn sao + can: xoay thuận vòng Lộ thư s1 bước.
    final s1 = (_idxLoThu(cungGioKy) - _idxLoThu(cungTrucPhuKy)) % 8;
    final tinhThien = List<CuuTinh?>.filled(10, null);
    final canThien = List<ThienCan?>.filled(10, null);
    for (final goc in loThu) {
      final dich = loThu[(_idxLoThu(goc) + s1) % 8];
      tinhThien[dich] = tinhBanVi[goc]!;
      canThien[dich] = diaBanCan[goc];
    }

    // Bước 8 — thiên bàn cửa: xoay thuận vòng Lộ thư s2 bước.
    final s2 = (_idxLoThu(cungTrucSu) - _idxLoThu(cungTrucPhuKy)) % 8;
    final monThien = List<BatMon?>.filled(10, null);
    for (final goc in loThu) {
      final dich = loThu[(_idxLoThu(goc) + s2) % 8];
      monThien[dich] = monBanVi[goc]!;
    }

    // Bước 9 — thần bàn: từ cung F đã gửi, dương thuận / âm nghịch.
    final than = List<BatThan?>.filled(10, null);
    final huongThan = amDan ? -1 : 1;
    for (var i = 0; i < thuTuThan.length; i++) {
      final cung = loThu[(_idxLoThu(cungGioKy) + huongThan * i) % 8];
      than[cung] = thuTuThan[i];
    }

    // Bước 10 — dấu hiệu: trực phù (F đã gửi), trực sử (Z đã gửi),
    // không vong (theo tuần giờ), dịch mã (theo chi ngày).
    final dauHieu = List<List<String>>.generate(10, (_) => []);
    dauHieu[cungGioKy].add('trucPhu');
    dauHieu[cungTrucSu].add('trucSu');
    for (final chiVong in khongVong[3]) {
      // Tuất + Hợi (hoặc Thìn + Tỵ) cùng rơi một cung → chỉ ghi 1 lần.
      final cung = cungCuaChi[chiVong];
      if (!dauHieu[cung].contains('khongVong')) {
        dauHieu[cung].add('khongVong');
      }
    }
    dauHieu[cungDichMaTheoChiNgay[truNgay.chi]].add('dichMa');

    // Thiên Cầm theo Thiên Nhuế: cung của sao Nhuế trên thiên bàn
    // (= cung 2 dịch s1 bước), kèm dòng "Cầm <can giữa>".
    final cungThienCam = tinhThien.indexOf(CuuTinh.thienNhue);

    final cung = <CungKyMon>[
      for (var so = 1; so <= 9; so++)
        CungKyMon(
          soCung: so,
          than: than[so],
          monThienBan: monThien[so],
          canThienBan: canThien[so],
          tinhThienBan: tinhThien[so],
          coThienCam: so == cungThienCam,
          canDiaBan: diaBanCan[so],
          tinhDiaBan: so == 5 ? null : tinhBanVi[so],
          monDiaBan: monBanVi[so],
          canGiuaGui: so == cungThienCam ? canGiua : null,
          dauHieu: dauHieu[so],
        ),
    ];

    return KyMonBan(
      input: input,
      truNam: truNam,
      truThang: truThang,
      truNgay: truNgay,
      truGio: truGio,
      khongVong: khongVong,
      tiet: tiet.tiet,
      gioGiaoTiet: tiet.giao,
      amDan: amDan,
      nguyen: nguyen,
      cuc: cuc,
      truc: truc,
      cungTrucPhu: cungTrucPhu,
      cungGio: cungGio,
      cungTrucSu: cungTrucSu,
      trucPhuTinh: trucPhuTinh,
      trucSuMon: trucSuMon,
      trucSuGui: trucSuGui,
      canGiua: canGiua,
      cung: cung,
    );
  }
}

abstract final class KyMonEngine {
  /// Năm dương lịch hỗ trợ (plan Task 5).
  static const int namMin = 1900;
  static const int namMax = 2199;

  /// Lập bàn Kỳ Môn Thời gia theo pháp [cach]
  /// (mặc định Chuyển Bàn – Sách Bổ).
  ///
  /// Ném [ArgumentError] khi năm ngoài dải 1900–2199.
  static KyMonBan lap(
    KyMonInput input, {
    CachLapBan cach = const ChuyenBanSachBo(),
  }) {
    final nam = input.thoiDiem.year;
    if (nam < namMin || nam > namMax) {
      throw ArgumentError('Ngoài dải năm hỗ trợ 1900–2199');
    }
    return cach.lap(input);
  }
}
