import 'package:vnlunar/vnlunar.dart';

/// Giới tính — tham số BẮT BUỘC của lá số Tử Vi (nam và nữ lập khác nhau).
enum GioiTinh { nam, nu }

/// Dữ liệu đầu vào để lập lá số Tử Vi.
///
/// Nhập theo **dương lịch** (mặc định) hoặc **âm lịch** (`laAmLich: true`).
/// Múi giờ cố định GMT+7 (Việt Nam) cho toàn app.
class TuViInput {
  TuViInput({
    required this.ngay,
    required this.thang,
    required this.nam,
    required this.gio,
    required this.phut,
    required this.gioiTinh,
    this.laAmLich = false,
    this.thangNhuan = false,
    this.hoTen = '',
    int? namXem,
  }) : namXem = namXem ?? DateTime.now().year {
    _validate();
  }

  /// Ngày (âm lịch nếu [laAmLich], ngày dương lịch thuần).
  final int ngay;

  /// Tháng (âm lịch nếu [laAmLich]).
  final int thang;

  /// Năm (âm lịch nếu [laAmLich]).
  final int nam;

  /// Giờ sinh 0–23.
  final int gio;

  /// Phút sinh 0–59.
  final int phut;

  /// Giới tính — bắt buộc.
  final GioiTinh gioiTinh;

  /// Ngày/tháng/năm nhập là âm lịch hay dương lịch.
  final bool laAmLich;

  /// Tháng nhập là tháng nhuận (chỉ dùng khi [laAmLich]).
  final bool thangNhuan;

  /// Họ tên người xem (tuỳ chọn, dùng cho lịch sử).
  final String hoTen;

  /// Năm xem lá số; mặc định năm hiện tại.
  final int namXem;

  /// Năm sinh dương lịch (dùng để tính tuổi).
  int get namSinhDuong => laAmLich ? _amToDuong().year : nam;

  /// Thời điểm sinh theo **dương lịch**, giờ giữ nguyên (kể cả 23:xx).
  /// Việc đổi ngày cho giờ Tý khuya do [TuViEngine.lap] xử lý qua
  /// cờ `tyMoNgayMoi` (mặc định BẬT: ngày Tý mở ngày mới, khớp
  /// tuvivietnam.vn; can-chi trụ ngày/giờ vẫn theo dương lịch sinh).
  late final DateTime thoiDiemDuong = laAmLich
      ? _amToDuong()
      : DateTime(nam, thang, ngay, gio, phut);

  /// Ngày sinh âm lịch (dùng an sao).
  late final ({int ngay, int thang, int nam, bool nhuan}) ngaySinhAm =
      _tinhNgaySinhAm();

  static const int namMin = 1900;
  static const int namMax = 2199;

  void _validate() {
    if (gio < 0 || gio > 23) {
      throw ArgumentError('Giờ không hợp lệ: $gio (phải 0–23)');
    }
    if (phut < 0 || phut > 59) {
      throw ArgumentError('Phút không hợp lệ: $phut (phải 0–59)');
    }
    // Cả năm âm lẫn năm dương đều trong dải hỗ trợ (S9).
    if (nam < namMin || nam > namMax) {
      throw ArgumentError('Ngoài dải năm hỗ trợ $namMin–$namMax');
    }
    if (!laAmLich) {
      // DateTime tự điều chỉnh ngày không hợp lệ (31/2 → 3/3) nên phải
      // kiểm tra lại sau khi dựng.
      final d = DateTime(nam, thang, ngay);
      if (d.day != ngay || d.month != thang || d.year != nam) {
        throw ArgumentError('Ngày dương lịch không hợp lệ: $ngay/$thang/$nam');
      }
    }
    if (laAmLich) {
      _amToDuong(); // kiểm ngày âm tồn tại (khứ hồi) ngay tại input
    }
    if (namXem < namMin || namXem > namMax) {
      throw ArgumentError('Năm xem ngoài dải hỗ trợ $namMin–$namMax');
    }
    // Năm xem là năm ÂM lịch của lá số: sinh dương đầu năm sau Tết
    // vẫn thuộc năm âm trước (vd 15/01/2027 → năm âm 2026) nên
    // mốc dưới là năm sinh ÂM, không phải năm dương (S9).
    if (namXem < _tinhNgaySinhAm().nam) {
      throw ArgumentError('Năm xem phải từ năm sinh trở đi');
    }
  }

  /// Đổi ngày âm lịch sang dương lịch, có kiểm tra khứ hồi.
  DateTime _amToDuong() {
    final r = convertLunar2Solar(ngay, thang, nam, thangNhuan, 7);
    if (r[0] == 0 || r[1] == 0 || r[2] == 0) {
      throw ArgumentError('Ngày âm lịch không hợp lệ');
    }
    final d = DateTime(r[2], r[1], r[0]);
    // Kiểm tra khứ hồi: chuyển ngược phải ra đúng ngày âm đã nhập.
    final back = convertSolar2Lunar(d.day, d.month, d.year, 7);
    if (back[0] != ngay ||
        back[1] != thang ||
        back[2] != nam ||
        (back[3] == 1) != thangNhuan) {
      throw ArgumentError('Ngày âm lịch không hợp lệ');
    }
    return DateTime(d.year, d.month, d.day, gio, phut);
  }

  ({int ngay, int thang, int nam, bool nhuan}) _tinhNgaySinhAm() {
    if (laAmLich) {
      return (ngay: ngay, thang: thang, nam: nam, nhuan: thangNhuan);
    }
    final r = convertSolar2Lunar(ngay, thang, nam, 7);
    return (ngay: r[0], thang: r[1], nam: r[2], nhuan: r[3] == 1);
  }

  Map<String, dynamic> toJson() => {
    'ngay': ngay,
    'thang': thang,
    'nam': nam,
    'gio': gio,
    'phut': phut,
    'gioiTinh': gioiTinh.name,
    'laAmLich': laAmLich,
    'thangNhuan': thangNhuan,
    'hoTen': hoTen,
    'namXem': namXem,
  };

  factory TuViInput.fromJson(Map<String, dynamic> json) => TuViInput(
    ngay: json['ngay'] as int,
    thang: json['thang'] as int,
    nam: json['nam'] as int,
    gio: json['gio'] as int,
    phut: json['phut'] as int,
    gioiTinh: GioiTinh.values.byName(json['gioiTinh'] as String),
    laAmLich: json['laAmLich'] as bool? ?? false,
    thangNhuan: json['thangNhuan'] as bool? ?? false,
    hoTen: json['hoTen'] as String? ?? '',
    namXem: json['namXem'] as int?,
  );
}
