/// Model bàn Kỳ Môn Độn Giáp — hợp đồng dữ liệu theo plan Task 4
/// (spec 2026-12-05 §7.1) + thiết kế thống nhất §6.
///
/// Đây là lớp MODEL THUẦN (chỉ dữ liệu + JSON, không tính bàn):
/// engine/bảng cục/tiết khí thuộc làn B. Làn C tạo file này trước
/// vì controller/gợi ý/prompts/lịch sử đều cần kiểu dữ liệu để
/// biên dịch và kiểm thử; làn B giữ nguyên API này khi viết engine
/// (đổi tên trường sẽ làm vỡ controller + lịch sử + test làn C).
library;

/// Bát thần (thần bàn).
enum BatThan {
  trucPhu,
  dangXa,
  thaiAm,
  lucHop,
  bachHo,
  huyenVu,
  cuuDia,
  cuuThien,
}

/// Bát môn (nhân bàn).
///
/// Lưu ý: cửa Đỗ KHÔNG đặt tên `do` được vì `do` là từ khóa Dart —
/// plan Task 4 ghi `do` là sai cú pháp, đổi thành [BatMon.doMon];
/// tên JSON vẫn là `'do'` (xem [batMonJsonTen]/[batMonTuTen]) để
/// khớp fixture và asset diễn giải.
enum BatMon { huu, sinh, thuong, doMon, canh, tu, kinh, khai }

/// Tên JSON của cửa (chỉ Đỗ khác tên enum: `'do'`).
String batMonJsonTen(BatMon m) => m == BatMon.doMon ? 'do' : m.name;

/// Cửa từ tên JSON ('do' → [BatMon.doMon]).
BatMon? batMonTuTen(Object? v) {
  if (v is! String) return null;
  if (v == 'do') return BatMon.doMon;
  for (final m in BatMon.values) {
    if (m.name == v) return m;
  }
  return null;
}

/// Cửu tinh (thiên bàn).
enum CuuTinh {
  thienBong,
  thienNhue,
  thienXung,
  thienPhu,
  thienCam,
  thienTam,
  thienTru,
  thienNham,
  thienAnh,
}

/// Thiên can (Giáp ẩn — không xuất hiện trực tiếp trên bàn).
enum ThienCan { giap, at, binh, dinh, mau, ky, canh, tan, nham, quy }

/// 24 tiết khí.
enum TietKhi {
  dongChi,
  tieuHan,
  daiHan,
  lapXuan,
  vuThuy,
  kinhTrap,
  xuanPhan,
  thanhMinh,
  cocVu,
  lapHa,
  tieuMan,
  mangChung,
  haChi,
  tieuThu,
  daiThu,
  lapThu,
  xuThu,
  bachLo,
  thuPhan,
  hanLo,
  suongGiang,
  lapDong,
  tieuTuyet,
  daiTuyet,
}

/// Tam nguyên (thượng / trung / hạ).
enum Nguyen { thuong, trung, ha }

/// Một trụ can–chi: can là [ThienCan], chi là chỉ số 0–11
/// (0 = Tý … 11 = Hợi).
class Tru {
  const Tru({required this.can, required this.chi});

  final ThienCan can;
  final int chi;

  @override
  bool operator ==(Object other) =>
      other is Tru && other.can == can && other.chi == chi;

  @override
  int get hashCode => Object.hash(can, chi);

  /// Số thứ tự trong vòng 60 (0 = Giáp Tý … 59 = Quý Hợi).
  /// Dùng chung cho bảng cục (phù đầu), trực sử, không vong.
  int get so60 {
    for (var n = 0; n < 60; n++) {
      if (n % 10 == can.index && n % 12 == chi) return n;
    }
    throw StateError('Tru không hợp lệ: can=${can.name}, chi=$chi');
  }

  Map<String, dynamic> toJson() => {'can': can.name, 'chi': chi};

  static Tru? fromJson(Object? v) {
    if (v is! Map) return null;
    final can = _canTuTen(v['can']);
    final chi = v['chi'];
    // Chi 0–11 và cùng tính chẵn/lẻ với can (vòng 60) — ngoài ra
    // là bản ghi hỏng (S8), so60 sẽ ném lỗi khi dùng.
    if (can == null || chi is! int || chi < 0 || chi > 11) return null;
    if (can.index % 2 != chi % 2) return null;
    return Tru(can: can, chi: chi);
  }
}

ThienCan? _canTuTen(Object? v) {
  if (v is! String) return null;
  for (final c in ThienCan.values) {
    if (c.name == v) return c;
  }
  return null;
}

T? _enumTuTen<T extends Enum>(List<T> values, Object? v) {
  if (v is! String) return null;
  for (final e in values) {
    if (e.name == v) return e;
  }
  return null;
}

/// Đầu vào lập bàn: thời điểm xem + việc cần hỏi (tùy chọn).
class KyMonInput {
  const KyMonInput({
    required this.thoiDiem,
    this.nhomViec = '',
    this.moTaViec = '',
  });

  /// Thời điểm xem (giờ đồng hồ VN, UTC+7, không hiệu chỉnh kinh độ).
  final DateTime thoiDiem;

  /// Nhóm việc hỏi: Công việc / Tình cảm / Tài chính / Đi lại /
  /// Sức khỏe / Khác (rỗng = không chọn).
  final String nhomViec;

  /// Mô tả tự do, tối đa 500 ký tự (rỗng = không có).
  final String moTaViec;

  Map<String, dynamic> toJson() => {
    'thoiDiem': thoiDiem.toIso8601String(),
    'nhomViec': nhomViec,
    'moTaViec': moTaViec,
  };

  static KyMonInput? fromJson(Object? v) {
    if (v is! Map) return null;
    final thoiDiem = DateTime.tryParse('${v['thoiDiem']}');
    if (thoiDiem == null) return null;
    return KyMonInput(
      thoiDiem: thoiDiem,
      nhomViec: v['nhomViec'] is String ? v['nhomViec'] as String : '',
      moTaViec: v['moTaViec'] is String ? v['moTaViec'] as String : '',
    );
  }
}

/// Một cung trong bàn (8 cung ngoài + trung cung 5).
///
/// Đủ 8 lớp mỗi cung theo thiết kế §6: thần, môn thiên bàn,
/// can thiên bàn, tinh thiên bàn, Thiên Cầm, can địa bàn,
/// tinh địa bàn, môn địa bàn (+ can giữa gửi, dấu hiệu).
class CungKyMon {
  const CungKyMon({
    required this.soCung,
    this.than,
    this.monThienBan,
    this.canThienBan,
    this.tinhThienBan,
    this.coThienCam = false,
    this.canDiaBan,
    this.tinhDiaBan,
    this.monDiaBan,
    this.canGiuaGui,
    this.dauHieu = const [],
  });

  /// Số cung Lạc Thư 1–9 (5 = trung cung).
  final int soCung;

  /// Bát thần đứng ở cung (trung cung không có thần).
  final BatThan? than;

  /// Bát môn thiên bàn + thiên can (nhân bàn động).
  final BatMon? monThienBan;

  /// Thiên can đi theo sao thiên bàn.
  final ThienCan? canThienBan;

  /// Cửu tinh thiên bàn.
  final CuuTinh? tinhThienBan;

  /// Cung này có Thiên Cầm gửi tới không.
  final bool coThienCam;

  /// Can địa bàn (lớp tĩnh).
  final ThienCan? canDiaBan;

  /// Sao địa bàn (bản vị của cung).
  final CuuTinh? tinhDiaBan;

  /// Cửa địa bàn (bản vị của cung).
  final BatMon? monDiaBan;

  /// Can giữa gửi tới cung này (dòng "Cầm \<can\>"), null nếu không có.
  final ThienCan? canGiuaGui;

  /// Dấu hiệu trong cung: 'trucPhu' | 'trucSu' | 'khongVong' |
  /// 'dichMa' | 'phucNgan' | 'phanNgan'…
  final List<String> dauHieu;

  Map<String, dynamic> toJson() => {
    'soCung': soCung,
    'than': than?.name,
    'monThienBan': monThienBan == null ? null : batMonJsonTen(monThienBan!),
    'canThienBan': canThienBan?.name,
    'tinhThienBan': tinhThienBan?.name,
    'coThienCam': coThienCam,
    'canDiaBan': canDiaBan?.name,
    'tinhDiaBan': tinhDiaBan?.name,
    'monDiaBan': monDiaBan == null ? null : batMonJsonTen(monDiaBan!),
    'canGiuaGui': canGiuaGui?.name,
    'dauHieu': dauHieu,
  };

  static CungKyMon? fromJson(Object? v) {
    if (v is! Map) return null;
    final soCung = v['soCung'];
    if (soCung is! int || soCung < 1 || soCung > 9) return null;
    return CungKyMon(
      soCung: soCung,
      than: _enumTuTen(BatThan.values, v['than']),
      monThienBan: batMonTuTen(v['monThienBan']),
      canThienBan: _canTuTen(v['canThienBan']),
      tinhThienBan: _enumTuTen(CuuTinh.values, v['tinhThienBan']),
      coThienCam: v['coThienCam'] == true,
      canDiaBan: _canTuTen(v['canDiaBan']),
      tinhDiaBan: _enumTuTen(CuuTinh.values, v['tinhDiaBan']),
      monDiaBan: batMonTuTen(v['monDiaBan']),
      canGiuaGui: _canTuTen(v['canGiuaGui']),
      dauHieu: [
        if (v['dauHieu'] is List)
          for (final e in v['dauHieu'] as List)
            if (e is String) e,
      ],
    );
  }
}

/// Một bàn Kỳ Môn Thời gia đã lập xong (Chuyển Bàn – Sách Bổ).
class KyMonBan {
  const KyMonBan({
    required this.input,
    required this.truNam,
    required this.truThang,
    required this.truNgay,
    required this.truGio,
    required this.khongVong,
    required this.tiet,
    required this.gioGiaoTiet,
    required this.amDan,
    required this.nguyen,
    required this.cuc,
    required this.truc,
    required this.cungTrucPhu,
    required this.cungGio,
    required this.cungTrucSu,
    required this.trucPhuTinh,
    required this.trucSuMon,
    required this.trucSuGui,
    required this.canGiua,
    required this.cung,
  });

  final KyMonInput input;

  /// Bát tự năm / tháng / ngày / giờ.
  final Tru truNam;
  final Tru truThang;
  final Tru truNgay;
  final Tru truGio;

  /// Không vong 4 trụ: mỗi trụ 2 chỉ số chi (0–11).
  final List<List<int>> khongVong;

  /// Tiết khí đang chạy + giờ giao tiết.
  final TietKhi tiet;
  final DateTime gioGiaoTiet;

  /// true = âm độn, false = dương độn.
  final bool amDan;

  final Nguyen nguyen;

  /// Số cục 1–9.
  final int cuc;

  /// Can ẩn của tuần thủ giờ (nghi tuần thủ).
  final ThienCan truc;

  /// P = cung bản vị của trực phù (cung địa bàn chứa can ẩn tuần thủ).
  final int cungTrucPhu;

  /// F = cung địa bàn chứa can giờ (cung NGUYÊN, dùng cho nhãn trực phù).
  final int cungGio;

  /// Z = cung trực sử ĐÃ GỬI (5 → 2; dùng cho nhãn trực sử).
  final int cungTrucSu;

  /// Sao trực phù (null khi trang mẫu ghi tên lạ không đối chiếu được,
  /// vd B1 "Thiên Ấn").
  final CuuTinh? trucPhuTinh;

  /// Cửa trực sử.
  final BatMon trucSuMon;

  /// true nếu trực sử rơi cung 5 và đã gửi sang cung 2.
  final bool trucSuGui;

  /// Can giữa (can địa bàn trung cung).
  final ThienCan canGiua;

  /// 9 cung, index = số cung − 1.
  final List<CungKyMon> cung;

  /// Cung theo số Lạc Thư (1–9), null nếu ngoài phạm vi.
  CungKyMon? cungTheoSo(int so) {
    if (so < 1 || so > 9 || cung.length != 9) return null;
    return cung[so - 1];
  }

  Map<String, dynamic> toJson() => {
    'input': input.toJson(),
    'truNam': truNam.toJson(),
    'truThang': truThang.toJson(),
    'truNgay': truNgay.toJson(),
    'truGio': truGio.toJson(),
    'khongVong': khongVong,
    'tiet': tiet.name,
    'gioGiaoTiet': gioGiaoTiet.toIso8601String(),
    'amDan': amDan,
    'nguyen': nguyen.name,
    'cuc': cuc,
    'truc': truc.name,
    'cungTrucPhu': cungTrucPhu,
    'cungGio': cungGio,
    'cungTrucSu': cungTrucSu,
    'trucPhuTinh': trucPhuTinh?.name,
    'trucSuMon': batMonJsonTen(trucSuMon),
    'trucSuGui': trucSuGui,
    'canGiua': canGiua.name,
    'cung': [for (final c in cung) c.toJson()],
  };

  static KyMonBan? fromJson(Object? v) {
    if (v is! Map) return null;
    try {
      final input = KyMonInput.fromJson(v['input']);
      final truNam = Tru.fromJson(v['truNam']);
      final truThang = Tru.fromJson(v['truThang']);
      final truNgay = Tru.fromJson(v['truNgay']);
      final truGio = Tru.fromJson(v['truGio']);
      final tiet = _enumTuTen(TietKhi.values, v['tiet']);
      final gioGiaoTiet = DateTime.tryParse('${v['gioGiaoTiet']}');
      final nguyen = _enumTuTen(Nguyen.values, v['nguyen']);
      final cuc = v['cuc'];
      final truc = _canTuTen(v['truc']);
      final cungTrucPhu = v['cungTrucPhu'];
      final cungGio = v['cungGio'];
      final cungTrucSu = v['cungTrucSu'];
      final trucSuMon = batMonTuTen(v['trucSuMon']);
      final canGiua = _canTuTen(v['canGiua']);
      final cungRaw = v['cung'];
      if (input == null ||
          truNam == null ||
          truThang == null ||
          truNgay == null ||
          truGio == null ||
          tiet == null ||
          gioGiaoTiet == null ||
          nguyen == null ||
          cuc is! int ||
          truc == null ||
          cungTrucPhu is! int ||
          cungGio is! int ||
          cungTrucSu is! int ||
          trucSuMon == null ||
          canGiua == null ||
          cungRaw is! List) {
        return null;
      }
      final cung = <CungKyMon>[];
      for (final e in cungRaw) {
        final c = CungKyMon.fromJson(e);
        if (c == null) return null;
        cung.add(c);
      }
      if (cung.length != 9) return null;
      // Đủ đúng 9 cung 1–9 không trùng; sắp theo số cung để
      // cungTheoSo (theo vị trí mảng) không lấy nhầm (S8).
      cung.sort((a, b) => a.soCung.compareTo(b.soCung));
      for (var i = 0; i < 9; i++) {
        if (cung[i].soCung != i + 1) return null;
      }
      bool cungHopLe(int n) => n >= 1 && n <= 9;
      if (cuc < 1 ||
          cuc > 9 ||
          !cungHopLe(cungTrucPhu) ||
          !cungHopLe(cungGio) ||
          !cungHopLe(cungTrucSu)) {
        return null;
      }
      final khongVong = <List<int>>[];
      if (v['khongVong'] is List) {
        for (final cap in v['khongVong'] as List) {
          if (cap is! List || cap.length != 2) return null;
          final a = cap[0];
          final b = cap[1];
          if (a is! int || b is! int || a < 0 || a > 11 || b < 0 || b > 11) {
            return null;
          }
          khongVong.add([a, b]);
        }
      }
      return KyMonBan(
        input: input,
        truNam: truNam,
        truThang: truThang,
        truNgay: truNgay,
        truGio: truGio,
        khongVong: khongVong,
        tiet: tiet,
        gioGiaoTiet: gioGiaoTiet,
        amDan: v['amDan'] == true,
        nguyen: nguyen,
        cuc: cuc,
        truc: truc,
        cungTrucPhu: cungTrucPhu,
        cungGio: cungGio,
        cungTrucSu: cungTrucSu,
        trucPhuTinh: _enumTuTen(CuuTinh.values, v['trucPhuTinh']),
        trucSuMon: trucSuMon,
        trucSuGui: v['trucSuGui'] == true,
        canGiua: canGiua,
        cung: cung,
      );
    } catch (_) {
      return null;
    }
  }
}
