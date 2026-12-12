/// Model nhắc việc / giỗ module Lịch (đợt 2+3, 12/12/2026).
///
/// Quyết đã chốt: nhắc 07:00 mặc định; giỗ nhắc trước 1 ngày; giỗ 30
/// tháng thiếu báo 29; tháng nhuận chỉ tính tháng thường (không lặp
/// ở tháng nhuận); rằm/mùng một/tiết khí tắt sẵn, người dùng tự bật.
///
/// Thuần dữ liệu + JSON round-trip có kiểm tra (ném [FormatException]
/// khi dữ liệu nhập không hợp lệ — dùng cho nhập JSON sao lưu).
library;

/// Trần chống nhập JSON quá khổ (soát bug đợt 2+3): chuỗi sao lưu,
/// số sự kiện, độ dài tên/mã. Vượt trần → [FormatException] tiếng Việt.
const int gioiHanDungLuongJson = 512 * 1024;
const int gioiHanSoSuKien = 200;
const int gioiHanDoDaiTen = 120;
const int gioiHanDoDaiId = 64;

/// Phạm vi năm sự kiện một lần (khớp phạm vi hiển thị lịch 1900–2100).
const int namSuKienToiThieu = 1900;
const int namSuKienToiDa = 2100;

/// Loại sự kiện nhắc.
enum LoaiSuKienLich {
  /// Giỗ theo âm lịch, mỗi năm một lần, tháng chính (không nhuận).
  gioAm('Giỗ (âm lịch)'),

  /// Hằng năm theo dương lịch (sinh nhật, kỷ niệm…).
  hangNamDuong('Hằng năm (dương lịch)'),

  /// Hằng tháng theo âm lịch, chỉ tháng thường.
  hangThangAm('Hằng tháng (âm lịch)'),

  /// Hằng tháng theo dương lịch.
  hangThangDuong('Hằng tháng (dương lịch)'),

  /// Một lần duy nhất theo dương lịch.
  motLan('Một lần (dương lịch)');

  const LoaiSuKienLich(this.nhan);

  /// Nhãn hiển thị.
  final String nhan;

  bool get laAm => this == gioAm || this == hangThangAm;
  bool get canThang => this != hangThangAm && this != hangThangDuong;
  bool get canNam => this == motLan;
}

/// Một sự kiện người dùng tự đặt nhắc.
class SuKienLich {
  SuKienLich({
    required this.id,
    required this.ten,
    required this.loai,
    required this.ngay,
    this.thang = 1,
    this.nam,
    this.gioBao = 7,
    this.phutBao = 0,
    int? nhacTruocNgay,
    this.bat = true,
  }) : nhacTruocNgay = nhacTruocNgay ?? (loai == LoaiSuKienLich.gioAm ? 1 : 0);

  factory SuKienLich.fromJson(Map<String, dynamic> json) {
    final id = _chuoiBatBuoc(json, 'id');
    final ten = _chuoiBatBuoc(json, 'ten');
    final loaiTen = _chuoiBatBuoc(json, 'loai');
    final loai = LoaiSuKienLich.values
        .where((l) => l.name == loaiTen)
        .firstOrNull;
    if (loai == null) {
      throw const FormatException(
        'Một sự kiện trong tệp sao lưu có loại chưa được hỗ trợ. '
        'Hãy kiểm tra lại tệp.',
      );
    }
    final ngay = _soBatBuoc(json, 'ngay');
    final thang = _soTuyChon(json, 'thang') ?? 1;
    final nam = _soTuyChon(json, 'nam');
    final gioBao = _soTuyChon(json, 'gioBao') ?? 7;
    final phutBao = _soTuyChon(json, 'phutBao') ?? 0;
    final nhacTruocNgay = _soTuyChon(json, 'nhacTruocNgay');
    final batRaw = json['bat'];
    if (batRaw != null && batRaw is! bool) {
      throw const FormatException(
        'Một sự kiện trong tệp sao lưu chưa hợp lệ. Hãy kiểm tra lại tệp.',
      );
    }
    final sk = SuKienLich(
      id: id,
      ten: ten,
      loai: loai,
      ngay: ngay,
      thang: thang,
      nam: nam,
      gioBao: gioBao,
      phutBao: phutBao,
      nhacTruocNgay: nhacTruocNgay,
      bat: batRaw as bool? ?? true,
    );
    sk.kiemTraHopLe();
    return sk;
  }

  /// Mã ổn định của sự kiện (không đổi khi sửa nội dung).
  final String id;

  final String ten;
  final LoaiSuKienLich loai;

  /// Ngày trong tháng (âm hoặc dương tùy [loai]), 1–30 âm / 1–31 dương.
  final int ngay;

  /// Tháng 1–12. Loại hằng tháng không dùng trường này.
  final int thang;

  /// Năm dương, chỉ dùng cho [LoaiSuKienLich.motLan].
  final int? nam;

  /// Giờ nhắc trong ngày (mặc định 07:00).
  final int gioBao;
  final int phutBao;

  /// Nhắc trước ngày sự kiện bao nhiêu ngày (giỗ mặc định 1).
  final int nhacTruocNgay;

  final bool bat;

  /// Ném [FormatException] kèm lý do tiếng Việt nếu không hợp lệ.
  void kiemTraHopLe() {
    if (id.trim().isEmpty) {
      throw const FormatException(
        'Một sự kiện trong tệp sao lưu thiếu thông tin nhận diện. '
        'Hãy kiểm tra lại tệp.',
      );
    }
    if (id.length > gioiHanDoDaiId) {
      throw const FormatException(
        'Một sự kiện trong tệp sao lưu có thông tin nhận diện quá '
        'dài. Hãy kiểm tra lại tệp.',
      );
    }
    if (ten.trim().isEmpty) {
      throw const FormatException('Hãy nhập tên sự kiện.');
    }
    if (ten.length > gioiHanDoDaiTen) {
      throw const FormatException(
        'Tên sự kiện quá dài (tối đa $gioiHanDoDaiTen ký tự). '
        'Hãy rút ngắn tên.',
      );
    }
    final ngayMax = loai.laAm ? 30 : 31;
    if (ngay < 1 || ngay > ngayMax) {
      throw FormatException(
        'Ngày của “$ten” phải từ 1 đến $ngayMax. Hãy sửa lại ngày.',
      );
    }
    // Mọi loại đều kiểm tháng 1–12, kể cả hằng tháng không dùng trường
    // này (thang=99 trong JSON nhập từng lọt qua).
    if (thang < 1 || thang > 12) {
      throw FormatException(
        'Tháng của “$ten” phải từ 1 đến 12. Hãy sửa lại tháng.',
      );
    }
    if (loai.canNam) {
      if (nam == null) {
        throw FormatException('Hãy nhập năm cho sự kiện một lần “$ten”.');
      }
      if (nam! < namSuKienToiThieu || nam! > namSuKienToiDa) {
        throw FormatException(
          'Năm của “$ten” phải từ $namSuKienToiThieu đến '
          '$namSuKienToiDa. Hãy sửa lại năm.',
        );
      }
      // Ngày dương phải tồn tại thật (vd 29/2 năm thường là sai).
      final d = DateTime(nam!, thang, ngay);
      if (d.year != nam || d.month != thang || d.day != ngay) {
        throw FormatException(
          'Ngày $ngay/$thang/$nam của “$ten” không tồn tại. '
          'Hãy kiểm tra lại ngày và tháng.',
        );
      }
    }
    if (loai == LoaiSuKienLich.hangNamDuong) {
      // Cho phép 29/2 (năm thường báo 28/2); chặn ngày không bao giờ có
      // như 31/4, 30/2.
      final d = DateTime(2024, thang, ngay); // 2024 là năm nhuận
      if (d.month != thang || d.day != ngay) {
        throw FormatException(
          'Ngày $ngay/$thang của “$ten” không tồn tại. '
          'Hãy kiểm tra lại ngày và tháng.',
        );
      }
    }
    if (gioBao < 0 || gioBao > 23 || phutBao < 0 || phutBao > 59) {
      throw FormatException(
        'Giờ nhắc của “$ten” chưa hợp lệ. Hãy chọn lại giờ nhắc.',
      );
    }
    if (nhacTruocNgay < 0 || nhacTruocNgay > 30) {
      throw FormatException(
        'Số ngày nhắc trước của “$ten” phải từ 0 đến 30. '
        'Hãy chọn lại mức nhắc.',
      );
    }
  }

  /// Mô tả ngắn cho danh sách, vd "Giỗ (âm lịch) · 15/8 âm · nhắc
  /// trước 1 ngày lúc 07:00".
  String get moTa {
    final ngayThang = switch (loai) {
      LoaiSuKienLich.gioAm => '$ngay/$thang âm lịch',
      LoaiSuKienLich.hangNamDuong => '$ngay/$thang dương lịch',
      LoaiSuKienLich.hangThangAm => 'Ngày $ngay âm hằng tháng',
      LoaiSuKienLich.hangThangDuong => 'Ngày $ngay dương hằng tháng',
      LoaiSuKienLich.motLan => '$ngay/$thang/$nam dương lịch',
    };
    final gio =
        '${gioBao.toString().padLeft(2, '0')}:'
        '${phutBao.toString().padLeft(2, '0')}';
    final nhac = nhacTruocNgay == 0
        ? 'nhắc đúng ngày lúc $gio'
        : 'nhắc trước $nhacTruocNgay ngày lúc $gio';
    return '${loai.nhan} · $ngayThang · $nhac';
  }

  SuKienLich copyWith({
    String? ten,
    LoaiSuKienLich? loai,
    int? ngay,
    int? thang,
    int? nam,
    bool xoaNam = false,
    int? gioBao,
    int? phutBao,
    int? nhacTruocNgay,
    bool? bat,
  }) => SuKienLich(
    id: id,
    ten: ten ?? this.ten,
    loai: loai ?? this.loai,
    ngay: ngay ?? this.ngay,
    thang: thang ?? this.thang,
    nam: xoaNam ? null : (nam ?? this.nam),
    gioBao: gioBao ?? this.gioBao,
    phutBao: phutBao ?? this.phutBao,
    nhacTruocNgay: nhacTruocNgay ?? this.nhacTruocNgay,
    bat: bat ?? this.bat,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ten': ten,
    'loai': loai.name,
    'ngay': ngay,
    'thang': thang,
    if (nam != null) 'nam': nam,
    'gioBao': gioBao,
    'phutBao': phutBao,
    'nhacTruocNgay': nhacTruocNgay,
    'bat': bat,
  };

  @override
  bool operator ==(Object other) =>
      other is SuKienLich &&
      other.id == id &&
      other.ten == ten &&
      other.loai == loai &&
      other.ngay == ngay &&
      other.thang == thang &&
      other.nam == nam &&
      other.gioBao == gioBao &&
      other.phutBao == phutBao &&
      other.nhacTruocNgay == nhacTruocNgay &&
      other.bat == bat;

  @override
  int get hashCode => Object.hash(
    id,
    ten,
    loai,
    ngay,
    thang,
    nam,
    gioBao,
    phutBao,
    nhacTruocNgay,
    bat,
  );

  @override
  String toString() => 'SuKienLich($ten, ${loai.name}, $ngay/$thang)';
}

/// Cấu hình nhắc tự động — mặc định TẮT hết, người dùng tự bật.
class CauHinhBao {
  const CauHinhBao({
    this.baoRam = false,
    this.baoMungMot = false,
    this.baoTietKhi = false,
    this.gioBao = 7,
    this.phutBao = 0,
  });

  factory CauHinhBao.fromJson(Map<String, dynamic> json) {
    bool docBool(String khoa) {
      final v = json[khoa];
      if (v == null) return false;
      if (v is! bool) {
        throw const FormatException(
          'Cấu hình nhắc trong tệp sao lưu chưa hợp lệ. '
          'Hãy kiểm tra lại tệp.',
        );
      }
      return v;
    }

    final gioBao = _soTuyChon(json, 'gioBao') ?? 7;
    final phutBao = _soTuyChon(json, 'phutBao') ?? 0;
    if (gioBao < 0 || gioBao > 23 || phutBao < 0 || phutBao > 59) {
      throw const FormatException(
        'Giờ nhắc tự động trong tệp sao lưu chưa hợp lệ. '
        'Hãy kiểm tra lại tệp.',
      );
    }
    return CauHinhBao(
      baoRam: docBool('baoRam'),
      baoMungMot: docBool('baoMungMot'),
      baoTietKhi: docBool('baoTietKhi'),
      gioBao: gioBao,
      phutBao: phutBao,
    );
  }

  /// Nhắc sáng ngày rằm (15 âm, tháng thường).
  final bool baoRam;

  /// Nhắc sáng mùng một âm (tháng thường).
  final bool baoMungMot;

  /// Nhắc sáng 07:00 ngày giao tiết khí.
  final bool baoTietKhi;

  final int gioBao;
  final int phutBao;

  bool get coNhacTuDong => baoRam || baoMungMot || baoTietKhi;

  CauHinhBao copyWith({
    bool? baoRam,
    bool? baoMungMot,
    bool? baoTietKhi,
    int? gioBao,
    int? phutBao,
  }) => CauHinhBao(
    baoRam: baoRam ?? this.baoRam,
    baoMungMot: baoMungMot ?? this.baoMungMot,
    baoTietKhi: baoTietKhi ?? this.baoTietKhi,
    gioBao: gioBao ?? this.gioBao,
    phutBao: phutBao ?? this.phutBao,
  );

  Map<String, dynamic> toJson() => {
    'baoRam': baoRam,
    'baoMungMot': baoMungMot,
    'baoTietKhi': baoTietKhi,
    'gioBao': gioBao,
    'phutBao': phutBao,
  };

  @override
  bool operator ==(Object other) =>
      other is CauHinhBao &&
      other.baoRam == baoRam &&
      other.baoMungMot == baoMungMot &&
      other.baoTietKhi == baoTietKhi &&
      other.gioBao == gioBao &&
      other.phutBao == phutBao;

  @override
  int get hashCode =>
      Object.hash(baoRam, baoMungMot, baoTietKhi, gioBao, phutBao);
}

/// Toàn bộ dữ liệu nhắc: sự kiện + cấu hình (đơn vị xuất/nhập JSON).
class DuLieuBao {
  const DuLieuBao({this.suKien = const [], this.cauHinh = const CauHinhBao()});

  factory DuLieuBao.fromJson(Map<String, dynamic> json) {
    final dsRaw = json['suKien'];
    if (dsRaw is! List) {
      throw const FormatException(
        'Tệp sao lưu thiếu danh sách sự kiện. Hãy kiểm tra lại tệp.',
      );
    }
    if (dsRaw.length > gioiHanSoSuKien) {
      throw const FormatException(
        'Quá nhiều sự kiện trong tệp sao lưu '
        '(tối đa $gioiHanSoSuKien). Hãy kiểm tra lại tệp.',
      );
    }
    final suKien = <SuKienLich>[];
    final daThayId = <String>{};
    for (final muc in dsRaw) {
      if (muc is! Map) {
        throw const FormatException(
          'Một sự kiện trong tệp sao lưu chưa hợp lệ. '
          'Hãy kiểm tra lại tệp.',
        );
      }
      final sk = SuKienLich.fromJson(Map<String, dynamic>.from(muc));
      if (!daThayId.add(sk.id)) {
        throw const FormatException(
          'Tệp sao lưu có hai sự kiện trùng nhau. Hãy kiểm tra lại tệp.',
        );
      }
      suKien.add(sk);
    }
    final cauHinhRaw = json['cauHinh'];
    final cauHinh = cauHinhRaw == null
        ? const CauHinhBao()
        : cauHinhRaw is Map
        ? CauHinhBao.fromJson(Map<String, dynamic>.from(cauHinhRaw))
        : throw const FormatException(
            'Cấu hình nhắc trong tệp sao lưu chưa hợp lệ. '
            'Hãy kiểm tra lại tệp.',
          );
    return DuLieuBao(suKien: suKien, cauHinh: cauHinh);
  }

  final List<SuKienLich> suKien;
  final CauHinhBao cauHinh;

  /// Có ít nhất một nhắc đang bật (sự kiện hoặc tự động) hay không —
  /// dùng để xin quyền thông báo khi tạo nhắc đầu tiên.
  bool get coNhacDangBat => cauHinh.coNhacTuDong || suKien.any((sk) => sk.bat);

  Map<String, dynamic> toJson() => {
    'phienBan': 1,
    'suKien': [for (final sk in suKien) sk.toJson()],
    'cauHinh': cauHinh.toJson(),
  };
}

/// Một mốc báo cụ thể gửi xuống native (hợp đồng kênh
/// `com.tinhque.tinhque/lich_bao`, phương thức `datLichBao`).
class MocBao {
  const MocBao({
    required this.id,
    required this.tieuDe,
    required this.noiDung,
    required this.thoiGian,
    required this.ngayMo,
    required this.nguon,
    this.baoBu = false,
  });

  /// Mã mốc ổn định, không trùng trong một lần đặt (hash chuỗi nguồn).
  final int id;

  final String tieuDe;
  final String noiDung;

  /// Thời điểm báo (giờ địa phương của máy).
  final DateTime thoiGian;

  /// Ngày sự kiện (chỉ phần ngày) — bấm thông báo mở chi tiết ngày này.
  final DateTime ngayMo;

  /// Chuỗi nguồn sinh [id], giữ để truy vết/test.
  final String nguon;

  /// Mốc báo bù: giờ nhắc gốc đã qua lúc người dùng vừa tạo/bật sự
  /// kiện mà ngày sự kiện chưa qua → báo ngay sau đó ít phút thay vì
  /// mất nhắc kỳ này. Chỉ sinh ở lần lưu đó, đồng bộ thường không bù
  /// (tránh báo lặp mỗi lần mở app).
  final bool baoBu;

  /// Dạng map gửi qua MethodChannel đúng hợp đồng làn native.
  Map<String, dynamic> toChannelMap() => {
    'id': id,
    'tieuDe': tieuDe,
    'noiDung': noiDung,
    'thoiGianMs': thoiGian.millisecondsSinceEpoch,
    'ngayMo': maNgay(ngayMo),
  };

  @override
  bool operator ==(Object other) =>
      other is MocBao &&
      other.id == id &&
      other.tieuDe == tieuDe &&
      other.noiDung == noiDung &&
      other.thoiGian == thoiGian &&
      other.ngayMo == ngayMo &&
      other.nguon == nguon &&
      other.baoBu == baoBu;

  @override
  int get hashCode =>
      Object.hash(id, tieuDe, noiDung, thoiGian, ngayMo, nguon, baoBu);

  @override
  String toString() => 'MocBao($id, $tieuDe, $thoiGian)';
}

/// Đọc ngày mở app từ thông báo/widget/deep link: chỉ nhận đúng
/// `yyyy-MM-dd`, ngày phải tồn tại thật và năm trong 1900–2100.
/// Sai định dạng/ngày không có (vd 2026-02-29) → null, nơi gọi bỏ qua
/// thay vì nhảy tới ngày lạ.
DateTime? docNgayMo(String? chuoi) {
  if (chuoi == null) return null;
  final khop = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(chuoi);
  if (khop == null) return null;
  final nam = int.parse(khop.group(1)!);
  final thang = int.parse(khop.group(2)!);
  final ngay = int.parse(khop.group(3)!);
  if (nam < namSuKienToiThieu || nam > namSuKienToiDa) return null;
  final d = DateTime(nam, thang, ngay);
  if (d.year != nam || d.month != thang || d.day != ngay) return null;
  return d;
}

/// Mã ngày `yyyy-MM-dd` (hợp đồng native + route chi tiết ngày).
String maNgay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String _chuoiBatBuoc(Map<String, dynamic> json, String khoa) {
  final v = json[khoa];
  if (v is! String || v.trim().isEmpty) {
    throw const FormatException(
      'Một sự kiện trong tệp sao lưu thiếu thông tin bắt buộc. '
      'Hãy kiểm tra lại tệp.',
    );
  }
  return v;
}

int _soBatBuoc(Map<String, dynamic> json, String khoa) {
  final v = _soTuyChon(json, khoa);
  if (v == null) {
    throw const FormatException(
      'Một sự kiện trong tệp sao lưu thiếu thông tin bắt buộc. '
      'Hãy kiểm tra lại tệp.',
    );
  }
  return v;
}

int? _soTuyChon(Map<String, dynamic> json, String khoa) {
  final v = json[khoa];
  if (v == null) return null;
  if (v is int) return v;
  if (v is num && v == v.roundToDouble()) return v.toInt();
  throw const FormatException(
    'Một sự kiện trong tệp sao lưu có số chưa hợp lệ. '
    'Hãy kiểm tra lại tệp.',
  );
}
