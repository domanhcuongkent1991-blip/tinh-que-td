/// Model hiển thị module Lịch (làn B giao diện, 12/12/2026).
///
/// ĐIỂM NỐI ENGINE LÀN A: engine thật ở `lib/lich/lich.dart` (API:
/// `docs/nghien-cuu/lich-api-lan-a.md`), nối qua adapter
/// `LichEngineLanA` (lib/lich/logic/lich_engine_lan_a.dart). Giao diện
/// chỉ phụ thuộc [LichEngine] + [LichNgay] dưới đây — đổi engine chỉ
/// sửa adapter, không sửa widget.
///
/// Quy ước đã chốt (phản biện + dữ liệu module Lịch):
/// - Hoàng/hắc đạo theo THÁNG ÂM; trực/thần sát theo tháng tiết.
/// - Lịch vạn niên đổi ngày 0:00 (không theo mốc 23:00 của Kỳ Môn),
///   can chi vạn niên là hệ chính, tứ trụ (năm đổi Lập Xuân) dòng phụ.
/// - Chấm ngày 3 mức kèm lý do, không điểm số, kèm dòng "tham khảo".
/// - Phạm vi năm 1900–2100, UTC+7.
library;

/// Mức đánh giá ngày: Tốt / Bình thường / Xấu (kèm lý do).
enum MucDanhGiaNgay {
  tot('Tốt'),
  binh('Bình thường'),
  xau('Xấu');

  const MucDanhGiaNgay(this.nhan);

  /// Nhãn chip hiển thị.
  final String nhan;
}

/// Một giờ hoàng đạo trong ngày.
class GioHoangDao {
  const GioHoangDao({required this.chi, required this.khungGio});

  /// Tên chi của giờ, vd "Thìn".
  final String chi;

  /// Khung giờ đồng hồ, vd "07:00–09:00".
  final String khungGio;
}

/// Một ngày lễ/truyền thống rơi vào ngày đang xem.
class LeNgay {
  const LeNgay({required this.ten, this.laNgayNghi = false});

  final String ten;

  /// true = ngày nghỉ lễ chính thức; false = lễ truyền thống/kỷ niệm.
  /// (Tách nhãn "ngày lễ" bền khỏi "ngày nghỉ" theo năm — phản biện 8.4.)
  final bool laNgayNghi;
}

/// Toàn bộ trường hiển thị của một ngày. Trường nào engine chưa cấp thì
/// để null/rỗng — giao diện tự ẩn mục tương ứng, không hiện số giả.
class LichNgay {
  const LichNgay({
    required this.duong,
    required this.amNgay,
    required this.amThang,
    required this.amNam,
    this.amNhuan = false,
    this.canChiNgay,
    this.canChiThang,
    this.canChiNam,
    this.napAmNgay,
    this.tuTru,
    this.hoangDao,
    this.thanNgay,
    this.truc,
    this.mucDanhGia,
    this.lyDoDanhGia = const [],
    this.gioHoangDao = const [],
    this.nenLam = const [],
    this.nenTranh = const [],
    this.huongHyThan,
    this.huongTaiThan,
    this.huongHacThan,
    this.tuoiXung = const [],
    this.tuoiHop = const [],
    this.tietKhiHienTai,
    this.tietKhiKeTiep,
    this.ngayGiaoTietKeTiep,
    this.ngayKy = const [],
    this.le = const [],
    this.saoTot = const [],
    this.saoXau = const [],
    this.soNgayDenTet,
    this.ngayDuongTet,
  });

  /// Ngày dương lịch (chỉ phần ngày, giờ 0:00).
  final DateTime duong;

  final int amNgay;
  final int amThang;
  final int amNam;

  /// Ngày thuộc tháng nhuận.
  final bool amNhuan;

  /// Can chi hệ vạn niên (năm đổi Tết, tháng đổi mùng 1 âm).
  final String? canChiNgay;
  final String? canChiThang;
  final String? canChiNam;
  final String? napAmNgay;

  /// Dòng tứ trụ phụ (năm đổi Lập Xuân) — hiện khi khác hệ chính,
  /// kèm nhãn mốc trong giao diện.
  final String? tuTru;

  /// true = hoàng đạo, false = hắc đạo (theo tháng âm), null = chưa có.
  final bool? hoangDao;

  /// Thần của ngày trong vòng 12 thần, vd "Thanh Long".
  final String? thanNgay;

  /// Trực của ngày (12 trực, theo tháng tiết), vd "Kiến".
  final String? truc;

  final MucDanhGiaNgay? mucDanhGia;

  /// Lý do của mức đánh giá (minh bạch, không điểm số).
  final List<String> lyDoDanhGia;

  final List<GioHoangDao> gioHoangDao;

  /// Việc nên/kiêng theo trực (nhãn nguồn "Theo trực … (tham khảo)").
  final List<String> nenLam;
  final List<String> nenTranh;

  final String? huongHyThan;
  final String? huongTaiThan;

  /// Hướng Hạc thần (hướng kiêng).
  final String? huongHacThan;

  /// Tuổi xung/hợp theo chi của ngày.
  final List<String> tuoiXung;
  final List<String> tuoiHop;

  final String? tietKhiHienTai;
  final String? tietKhiKeTiep;
  final DateTime? ngayGiaoTietKeTiep;

  /// Ngày kỵ dân gian (Tam Nương, Nguyệt Kỵ, Dương Công…).
  final List<String> ngayKy;

  final List<LeNgay> le;
  final List<String> saoTot;
  final List<String> saoXau;

  /// Đếm ngược tới Tết (mùng 1 âm năm tới) + ngày dương của Tết đó.
  final int? soNgayDenTet;
  final DateTime? ngayDuongTet;

  bool get laHomNay {
    final n = DateTime.now();
    return duong.year == n.year && duong.month == n.month && duong.day == n.day;
  }

  /// Nhãn âm lịch đầy đủ, vd "24 tháng 10 âm lịch" / "1 tháng 6 nhuận âm lịch".
  String get nhanAm =>
      '$amNgay tháng $amThang${amNhuan ? ' nhuận' : ''} âm lịch';
}

/// Giao diện engine lịch mà màn hình Lịch dùng — điểm nối làn A.
abstract interface class LichEngine {
  /// Dữ liệu một ngày dương lịch.
  LichNgay ngay(DateTime duong);

  /// Dữ liệu mọi ô của lưới tháng [thang]/[nam] dương lịch, tuần bắt đầu
  /// thứ Hai, gồm ngày đệm đầu/cuối tháng kề (42 ô tối đa, bội số của 7).
  List<LichNgay> luoiThang(int nam, int thang);

  /// Đổi âm → dương. Trả null nếu ngày âm không tồn tại
  /// (vd 30 tháng thiếu, tháng nhuận không có trong năm đó).
  DateTime? amSangDuong(int ngay, int thang, int nam, {bool nhuan = false});
}
