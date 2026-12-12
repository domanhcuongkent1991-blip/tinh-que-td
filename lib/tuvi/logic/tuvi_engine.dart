import 'package:ziwei_core/ziwei_core.dart';

import '../model/ten_tieng_viet.dart';
import '../model/tuvi_chart.dart';
import '../model/tuvi_input.dart';
import 'quy_tac_viet.dart';

/// Engine Tử Vi — bọc `ziwei_core` (thuần Dart, MPL-2.0) bằng lớp quy tắc
/// Việt đã kiểm trên 12 ca fixture của nhatnguyet (2026-12-05):
/// - giờ Tý (23:00–23:59) đổi sang ngày hôm sau (lối của tuvivietnam.vn) →
///   `RatHourMode.nextDay`; tắt → `RatHourMode.currentDay` (lối nhatnguyet)
/// - tháng nhuận tính như tháng trước                    → `LeapMonthStrategy.asPrevious`
/// - lịch Việt Nam, UTC+7                                 → `CalendarOptions(mode: localAstronomical, utcOffsetMinutes: 420)`
/// - tứ hóa theo lối Việt cho can Canh                   → `ZiweiRuleSelection(sihua: {'geng': 'option2'})`
///
/// Múi giờ cố định GMT+7 cho toàn app.
const int kMuiGioVi = 420; // phút

/// Tạo lá số từ `ziwei_core` theo lối Việt (phần lõi, chưa áp quy tắc Việt).
///
/// [tyMoNgayMoi] = true → giờ Tý 23:00–23:59 đổi sang ngày hôm sau
/// (chuẩn tuvivietnam.vn — nguồn lá số chính thức của app, và cũng là
/// mặc định của `ephemeris_lite`). false → giữ ngày hiện tại (lối nhatnguyet).
///
/// Đã kiểm chứng: `nextDay(05/12/2026 23:30)` cho ra đúng lá số giống
/// `currentDay(06/12/2026 23:30)` — xem `test/tuvi/tuvi_trang_test.dart`.
ZiweiChart lapZiweiCore(
  DateTime duong, {
  required bool nam,
  bool tyMoNgayMoi = true,
}) {
  final zoned = ZonedTime(
    year: duong.year,
    month: duong.month,
    day: duong.day,
    hour: duong.hour,
    minute: duong.minute,
    second: 0,
    offsetMinutes: kMuiGioVi,
  );
  final options = ZiweiOptions(
    gender: nam ? ZiweiGender.male : ZiweiGender.female,
    ratHourMode:
        tyMoNgayMoi ? RatHourMode.nextDay : RatHourMode.currentDay,
    leapMonthStrategy: LeapMonthStrategy.asPrevious,
    calendarOptions: CalendarOptions(
      mode: CalendarMode.localAstronomical,
      utcOffsetMinutes: kMuiGioVi.toDouble(),
    ),
    rules: ZiweiRuleSelection(sihua: const {'geng': 'option2'}),
  );
  return ZiweiChart.fromZonedTime(zoned, options);
}

/// Bộ lập lá số Tử Vi lối Việt.
abstract final class TuViEngine {
  /// Lập lá số Tử Vi từ [input].
  ///
  /// [tyMoNgayMoi] = true (mặc định) → giờ Tý 23:00–23:59 đổi sang ngày hôm
  /// sau, khớp lá số của tuvivietnam.vn. false → giữ ngày hiện tại (lối
  /// nhatnguyet).
  ///
  /// Ném `ArgumentError` khi [input] không hợp lệ (xem `TuViInput`).
  static TuViChart lap(TuViInput input, {bool tyMoNgayMoi = true}) {
    final zc = lapZiweiCore(
      input.thoiDiemDuong,
      nam: input.gioiTinh == GioiTinh.nam,
      tyMoNgayMoi: tyMoNgayMoi,
    );

    final facts = zc.facts;
    final lunar = facts.lunarDate;
    final ngayAm = lunar.day;
    final thangAm = lunar.month;
    final namAm = lunar.year;
    final thangNhuanAm = lunar.isLeap;

    // Can/chi năm âm (bát tự năm).
    final canNam = (namAm - 4) % 10;
    final chiNam = (namAm - 4) % 12;
    final duongNam = canNam % 2 == 0;

    // Âm/dương nam nữ: +1 = Dương Nam, Âm Nữ (đếm thuận); −1 = Âm Nam, Dương Nữ.
    final gioiSign = input.gioiTinh == GioiTinh.nam ? 1 : -1;
    final amDuongNamNu = gioiSign * (canNam % 2 != 0 ? -1 : 1);

    // Chỉ số chi giờ sinh.
    final gio = zc.placementInput.hourZhiIndex;

    final cuc = [2, 3, 4, 5, 6][zc.anchors.bureau.index];
    final cungMenh = zc.anchors.palacePositions[0];
    final cungThan = zc.bodyPalace;

    // Vị trí sao theo chi, từ ziwei_core.
    final viTriSao = <String, int>{};
    final tuanChis = <int>{};
    final trietChis = <int>{};
    for (final p in zc.palaces) {
      for (final s in zc.getStarsAtBranch(p.branch)) {
        if (keyTuan.contains(s.key)) {
          tuanChis.add(p.branch);
        } else if (keyTriet.contains(s.key)) {
          trietChis.add(p.branch);
        } else {
          viTriSao[s.key] = p.branch;
        }
      }
    }

    // ── Ghi đè vị trí theo lối Việt ───────────────────────────────────
    // Hỏa Tinh / Linh Tinh (nhatnguyet `vi_tri_hoa_linh`).
    final (hoa, linh) =
        QuyTacViet.viTriHoaLinh(chiNam, gio, amDuongNamNu);
    viTriSao['huoxing'] = hoa;
    viTriSao['lingxing'] = linh;

    // Giải Thần = (10 − chi năm) % 12 (nhatnguyet `vi_tri_giai_than`).
    viTriSao['jieshen'] = (10 - chiNam) % 12;

    // Thiên Khôi / Thiên Việt.
    viTriSao['tiankui'] = QuyTacViet.thienKhoiViTri[canNam];
    viTriSao['tianyue'] = QuyTacViet.viTriThienViet(canNam);

    // Thiên Trù: dị bản can Quý — nhatnguyet/Tân Biên 8.28 an Tuất,
    // ziwei_core an Hợi ("sách Trung Hoa"); theo nguồn vector chính (nhatnguyet).
    viTriSao['tianchu'] = QuyTacViet.thienTruViTri[canNam];

    // ── Tự an 12 sao mà ziwei_core không có ────────────────────────────
    // (công thức theo nhatnguyet 0.4.0 — `tu_vi_sao_phu_them.py`,
    //  `tu_vi_lap_so.py`; đã kiểm 144/144 ô khớp fixture 12 ca)
    final locTon = QuyTacViet.locTonViTri[canNam];
    viTriSao['tiangui'] = (4 + gio - (ngayAm - 1) + 1) % 12;
    viTriSao['dauquan'] = (chiNam - (thangAm - 1) + gio) % 12;
    viTriSao['quocan'] = (locTon + 8) % 12;
    viTriSao['duongphu'] = (locTon - 7) % 12;
    viTriSao['tiengiai'] = (8 + thangAm - 1) % 12;
    viTriSao['diagiai'] = (7 + thangAm - 1) % 12;
    viTriSao['tieny'] = (1 + thangAm - 1) % 12;
    viTriSao['tienla'] = 4; // Thiên La luôn ở Thìn
    viTriSao['luunienvantinh'] = QuyTacViet.luuNienVanTinh[canNam];
    viTriSao['luuha'] = QuyTacViet.luuHa[canNam];
    viTriSao['huagai'] = QuyTacViet.hoaCai[chiNam % 4];
    viTriSao['jiesha'] = QuyTacViet.kiepSat[chiNam % 4];
    viTriSao['diavong'] = QuyTacViet.viTriDiaVong;

    // ── Đại vận ────────────────────────────────────────────────────────
    final decades = zc.timeline().getDecades();
    final daiVan = <DaiVan>[];
    for (final d in decades) {
      daiVan.add(DaiVan(
        chi: d.branch,
        tuoiBatDau: d.startAge,
        tuoiKetThuc: d.endAge,
      ));
    }
    final tuoi = input.namXem - namAm + 1;
    DaiVan? daiVanHienTai;
    for (final d in daiVan) {
      if (d.tuoiBatDau <= tuoi && tuoi <= d.tuoiKetThuc) {
        daiVanHienTai = d;
        break;
      }
    }

    // ── Tứ hóa của từng sao (theo can năm sinh) ───────────────────────
    final tuHoaNgan = tuHoaTheoCan[canNam];
    final tuHoaCuaSao = <String, Set<TuHoa>>{};
    void ganTuHoa(String tenSao, TuHoa loai) {
      tuHoaCuaSao.putIfAbsent(tenSao, () => <TuHoa>{}).add(loai);
    }

    ganTuHoa(tuHoaNgan.$1, TuHoa.loc);
    ganTuHoa(tuHoaNgan.$2, TuHoa.quyen);
    ganTuHoa(tuHoaNgan.$3, TuHoa.khoa);
    ganTuHoa(tuHoaNgan.$4, TuHoa.ky);

    // ── Sao lưu năm xem ───────────────────────────────────────────────
    // 9 sao lưu trang mẫu an (đối chiếu lá 10/9/1991 xem 2026, Bính Ngọ):
    // Thái Tuế/Tang Môn/Bạch Hổ theo chi năm xem; Lộc Tồn/Kình/Đà theo
    // can năm xem; Thiên Mã theo tam hợp chi năm xem; Thiên Khốc/Thiên Hư
    // theo chi năm xem. Không an lưu Khôi/Việt/Xương/Khúc (trang mẫu
    // không có). An đủ cả khi năm xem = năm sinh (web tuvivietnam.vn vẫn
    // an 9 sao lưu ở lá 12/12/2026 xem 2026 — đối chiếu 12/12/2026 mục
    // 2.4); chỉ tứ hóa lưu mới để trống khi trùng năm sinh (dưới đây).
    final saoLuuTheoChi = <int, List<String>>{};
    {
      final canXem = (input.namXem + 6) % 10;
      final chiXem = (input.namXem - 4) % 12;
      final locLuu = QuyTacViet.locTonViTri[canXem];
      final viTriLuu = <String, int>{
        'Thái Tuế': chiXem,
        'Tang Môn': (chiXem + 2) % 12,
        'Bạch Hổ': (chiXem + 8) % 12,
        'Lộc Tồn': locLuu,
        'Kình Dương': (locLuu + 1) % 12,
        'Đà La': (locLuu - 1) % 12,
        'Thiên Mã': const [2, 11, 8, 5][chiXem % 4],
        'Thiên Khốc': (6 - chiXem) % 12,
        'Thiên Hư': (6 + chiXem) % 12,
      };
      viTriLuu.forEach((ten, chi) =>
          saoLuuTheoChi.putIfAbsent(chi, () => []).add(ten));
    }

    // ── Tháng tiểu vận (lưu nguyệt hạn) ─────────────────────────────
    // Tân Biên cách 1 (docs/nghien-cuu/tieu-van.md): cung tiểu hạn theo
    // tam hợp chi năm sinh, nam thuận/nữ nghịch theo tuổi âm; coi cung
    // tiểu hạn là tháng Giêng đếm nghịch tới tháng sinh âm (tháng nhuận
    // như tháng trước — thangAm đã theo quy ước đó), coi cung dừng là
    // giờ Tý đếm thuận tới giờ sinh → Tháng 1; tháng sau đi thuận.
    final cungKhoiTieuHan = const [10, 7, 4, 1][chiNam % 4];
    final chieuTieuHan = input.gioiTinh == GioiTinh.nam ? 1 : -1;
    final cungTieuHan =
        (cungKhoiTieuHan + chieuTieuHan * (tuoi - 1)) % 12;
    final chiThang1 = (cungTieuHan - (thangAm - 1) + gio) % 12;
    final thangTieuVanTheoChi = <int, int>{
      for (var k = 1; k <= 12; k++) (chiThang1 + k - 1) % 12: k,
    };

    // Chi chân ô (tuvivietnam.vn): chi năm tiểu hạn đi vào từng cung.
    // Cung khởi ghi chi năm sinh, cung kế ghi chi kế tiếp — nam thuận,
    // nữ nghịch (docs/nghien-cuu/chi-chan-o-tu-vi.md). Không phụ thuộc
    // năm xem: cung ghi đúng chi năm xem là cung tiểu hạn của năm đó.
    int chiTieuHanCuaCung(int chi) =>
        (chiNam + chieuTieuHan * (chi - cungKhoiTieuHan)) % 12;

    // ── Dựng 12 cung ──────────────────────────────────────────────────
    // Cung chức năng: đếm nghịch từ cung Mệnh.
    final cung = List<TuViCung>.generate(12, (chi) {
      final chiCung = (cungMenh - chi + 12) % 12;
      final sao = <TuViSao>[];
      for (final entry in viTriSao.entries) {
        if (entry.value != chi) continue;
        if (keyKhongDung.contains(entry.key)) continue;
        if (entry.key.endsWith('_jiangqian12')) continue;
        final ten = tenSao[entry.key] ?? tenSaoTuAn[entry.key];
        if (ten == null) continue;
        final doSong = QuyTacViet.doSong(entry.key, chi);
        final tuHoaSao = tuHoaCuaSao[ten] ?? const <TuHoa>{};
        sao.add(TuViSao(
          ten: ten,
          loai: _loaiSao(entry.key),
          doSong: doSong,
          tuHoa: tuHoaSao,
          // Độ sáng tứ hóa: ô đã quan sát trên web thì theo web, còn lại
          // tạm theo độ sáng sao gốc (xem QuyTacViet.doSongTuHoaDaBiet và
          // docs/nghien-cuu/bang-do-sang-tu-hoa.md).
          doSongTuHoa: {
            for (final h in tuHoaSao)
              h: ?(QuyTacViet.doSongTuHoaDaBiet(h, chi) ?? doSong),
          },
        ));
      }
      return TuViCung(
        chi: chi,
        chiCung: chiCung,
        can: zc.palaceStems[chi],
        laThan: chi == cungThan,
        tuanTrung: tuanChis.contains(chi),
        trietLo: trietChis.contains(chi),
        tuoiBatDauDaiVan: _tuoiBatDau(daiVan, chi),
        sao: sao,
        saoLuu: saoLuuTheoChi[chi] ?? const [],
        thangTieuVan: thangTieuVanTheoChi[chi],
        chiTieuHan: chiTieuHanCuaCung(chi),
      );
    });

    // ── Tứ hóa lưu năm ────────────────────────────────────────────────
    final tuHoaLuu = <String, TuHoa>{};
    if (input.namXem != namAm) {
      final canXem = (input.namXem + 6) % 10;
      final hang = tuHoaTheoCan[canXem];
      tuHoaLuu[hang.$1] = TuHoa.loc;
      tuHoaLuu[hang.$2] = TuHoa.quyen;
      tuHoaLuu[hang.$3] = TuHoa.khoa;
      tuHoaLuu[hang.$4] = TuHoa.ky;
    }

    // ── 4 trụ ─────────────────────────────────────────────────────────
    final lunarPillars = facts.lunarPillars;
    CanChi canChiOf(int gz) => (can: gz >> 4, chi: gz & 0xF);

    return TuViChart(
      input: input,
      ngayAm: ngayAm,
      thangAm: thangAm,
      namAm: namAm,
      thangNhuanAm: thangNhuanAm,
      duongNam: duongNam,
      cuc: cuc,
      tenCuc: tenCuc(cuc),
      napAmBanMenh: napAmBanMenh(canNam, chiNam),
      chuMenh: tenSao[zc.starCatalog[zc.lifeMaster].key] ?? '',
      chuThan: tenSao[zc.starCatalog[zc.bodyMaster].key] ?? '',
      cungMenh: cungMenh,
      cungThan: cungThan,
      namXem: input.namXem,
      tuoi: tuoi,
      truNam: canChiOf(lunarPillars.year),
      truThang: canChiOf(lunarPillars.month),
      truNgay: canChiOf(lunarPillars.day),
      truGio: canChiOf(lunarPillars.hour),
      cung: cung,
      daiVan: daiVan,
      daiVanHienTai: daiVanHienTai,
      tuHoaLuu: tuHoaLuu,
    );
  }

  static int? _tuoiBatDau(List<DaiVan> daiVan, int chi) {
    for (final d in daiVan) {
      if (d.chi == chi) return d.tuoiBatDau;
    }
    return null;
  }

  /// Xếp loại sao theo nhóm trong catalog `ziwei_core`.
  static LoaiSao _loaiSao(String key) {
    if (keyChinhTinh.contains(key)) return LoaiSao.chinhTinh;
    const phuTinh = {
      'zuofu', 'youbi', 'wenchang', 'wenqu', 'tiankui', 'tianyue', 'lucun',
      'tianma', 'qingyang', 'tuoluo', 'huoxing', 'lingxing', 'dikong', 'dijie',
    };
    if (phuTinh.contains(key)) return LoaiSao.phuTinh;
    // Vòng Tràng Sinh 12: key KHÔNG có đuôi `_boshi12`/`_suijian12` (khác 2 vòng
    // kia) — nên phải liệt kê tường minh, nếu không rơi xuống `tapDieu`.
    if (vongTrangSinh.contains(key)) return LoaiSao.vong;
    if (key.endsWith('_boshi12') ||
        key.endsWith('_suijian12') ||
        key.endsWith('_jiangqian12')) {
      return LoaiSao.vong;
    }
    // 12 sao tự an: nhatnguyet xếp tất cả là "phu-tinh" (kể cả Hoa Cái,
    // Kiếp Sát, Lưu Hà, Địa Võng — nguồn `nhom_cua_phu_tinh`).
    if (tenSaoTuAn.containsKey(key)) return LoaiSao.phuTinh;
    return LoaiSao.tapDieu;
  }
}
