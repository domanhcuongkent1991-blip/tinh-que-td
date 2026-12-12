/// Model module Lịch — thuần dữ liệu, không tính toán.
///
/// Nguồn bảng/quy ước: `docs/nghien-cuu/du-lieu-module-lich.md`
/// (tra cứu 12/12/2026) + quyết bổ sung xử lý điểm chưa chắc mục 13
/// của tài liệu đó. API đầy đủ: `docs/nghien-cuu/lich-api-lan-a.md`.
///
/// Quy ước chỉ số dùng khắp module: can Giáp=0…Quý=9, chi Tý=0…Hợi=11.
library;

import '../../kymon/model/kymon_model.dart' show TietKhi;

export '../../kymon/model/kymon_model.dart' show TietKhi;

/// Tên 10 thiên can, chỉ số Giáp=0…Quý=9.
const List<String> tenCanLich = [
  'Giáp', 'Ất', 'Bính', 'Đinh', 'Mậu', 'Kỷ', 'Canh', 'Tân', 'Nhâm', 'Quý',
];

/// Tên 12 địa chi (cũng là tên con giáp), chỉ số Tý=0…Hợi=11.
const List<String> tenChiLich = [
  'Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tỵ',
  'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi',
];

/// Một cặp can–chi (một trụ).
class CanChi {
  const CanChi(this.can, this.chi);

  /// Từ số vòng 60 (0 = Giáp Tý … 59 = Quý Hợi).
  factory CanChi.tuChiSo60(int chiSo) =>
      CanChi(chiSo % 10, chiSo % 12);

  /// Chỉ số can 0–9 (Giáp=0).
  final int can;

  /// Chỉ số chi 0–11 (Tý=0).
  final int chi;

  /// Số vòng 60 (Giáp Tý=0). Chỉ hợp lệ khi can/chi cùng chẵn lẻ,
  /// đúng với mọi cặp can–chi thật.
  int get chiSo60 {
    for (var i = can; i < 60; i += 10) {
      if (i % 12 == chi) return i;
    }
    throw StateError('Cặp can–chi không tồn tại: $ten');
  }

  String get tenCan => tenCanLich[can];
  String get tenChi => tenChiLich[chi];

  /// Vd "Kỷ Mùi".
  String get ten => '$tenCan $tenChi';

  @override
  bool operator ==(Object other) =>
      other is CanChi && other.can == can && other.chi == chi;

  @override
  int get hashCode => Object.hash(can, chi);

  @override
  String toString() => ten;
}

/// Ngày âm lịch Việt Nam (UTC+7).
class NgayAm {
  const NgayAm({
    required this.ngay,
    required this.thang,
    required this.nam,
    this.nhuan = false,
  });

  final int ngay;
  final int thang;

  /// Năm âm lịch (đổi tại Tết).
  final int nam;

  /// Thuộc tháng nhuận (tháng nhuận mang số tháng chính liền trước).
  final bool nhuan;

  /// Vd "3/11", "1/6 nhuận".
  String get tenNgan => nhuan ? '$ngay/$thang nhuận' : '$ngay/$thang';

  /// Vd "3/11/2026", "1/6 nhuận/2025".
  String get ten => nhuan ? '$ngay/$thang nhuận/$nam' : '$ngay/$thang/$nam';

  @override
  bool operator ==(Object other) =>
      other is NgayAm &&
      other.ngay == ngay &&
      other.thang == thang &&
      other.nam == nam &&
      other.nhuan == nhuan;

  @override
  int get hashCode => Object.hash(ngay, thang, nam, nhuan);

  @override
  String toString() => ten;
}

/// Thần trong vòng 12 thần hoàng/hắc đạo (dùng cho cả ngày và giờ).
///
/// Tên chính chọn tên phổ thông nhất; biến thể ghi ở [tenKhac]:
/// thần 6 Kim Đường (sách cổ: Bảo Quang, cũng ghi Thiên Đức — dễ
/// nhầm sao Thiên Đức nên không dùng làm tên chính), thần 10
/// Huyền Vũ (Nguyên Vũ), thần 12 Câu Trận (Câu Trần).
class Than12 {
  const Than12(this.ten, {required this.hoangDao, this.tenKhac});

  final String ten;
  final bool hoangDao;

  /// Tên gọi khác trong sách/lịch khác, nếu có.
  final String? tenKhac;

  @override
  String toString() => ten;
}

/// Mười hai trực (theo tháng tiết khí).
enum Truc {
  kien('Kiến', 'dựng lên', 'xuất hành, gặp gỡ, khởi đầu nhỏ',
      'động thổ, đào đất, mở kho'),
  tru('Trừ', 'trừ bỏ', 'dọn dẹp, chữa bệnh, giải trừ, xuất hành',
      'ít kiêng riêng'),
  man('Mãn', 'đầy đủ', 'cầu tài, nhập kho, khai trương, ký kết',
      'nhậm chức, uống thuốc (một số bản)'),
  binh('Bình', 'bằng phẳng', 'việc thường, sửa chữa, bồi đắp',
      'việc lớn cần bứt phá (một số bản xếp xấu)'),
  dinh('Định', 'yên định', 'cưới hỏi, ký kết, hội họp, động thổ',
      'kiện tụng, tranh chấp'),
  chap('Chấp', 'nắm giữ', 'khởi công, trồng trọt, chữa bệnh',
      'khai trương, xuất hành xa'),
  pha('Phá', 'phá vỡ', 'phá dỡ, sửa chữa hư hại, chữa bệnh',
      'hầu hết việc lớn (Nguyệt Phá)'),
  nguy('Nguy', 'chênh vênh', 'việc nhỏ tại nhà',
      'leo cao, đi sông nước, việc lớn'),
  thanh('Thành', 'thành tựu', 'cưới hỏi, khai trương, xuất hành, ký kết',
      'kiện tụng'),
  thu('Thu', 'thu về', 'thu hoạch, nhập kho, thu nợ',
      'khởi công, xuất hành, an táng'),
  khai('Khai', 'mở ra', 'khai trương, nhập học, xuất hành, nhậm chức',
      'an táng, động thổ (lệch bản)'),
  be('Bế', 'đóng lại', 'xây tường, lấp hố, đắp đê',
      'khai trương, việc cần mở ra');

  const Truc(this.ten, this.nghia, this.hop, this.kieng);

  final String ten;

  /// Nghĩa rút gọn tự viết (tinh thần chung các sách, nhãn tham khảo).
  final String nghia;

  /// Việc thường hợp (rút gọn, tham khảo).
  final String hop;

  /// Việc thường kiêng (rút gọn, tham khảo).
  final String kieng;
}

/// Tám hướng xuất hành (bát quái hậu thiên).
enum Huong {
  bac('Bắc'),
  dongBac('Đông Bắc'),
  dong('Đông'),
  dongNam('Đông Nam'),
  nam('Nam'),
  tayNam('Tây Nam'),
  tay('Tây'),
  tayBac('Tây Bắc');

  const Huong(this.ten);
  final String ten;
}

/// Một giờ hoàng đạo trong ngày.
class GioHoangDao {
  const GioHoangDao({
    required this.canChi,
    required this.tuGio,
    required this.denGio,
    required this.than,
  });

  /// Can chi của giờ (can theo Ngũ Thử Độn từ can ngày).
  final CanChi canChi;

  /// Giờ bắt đầu (0–23). Giờ Tý: 23.
  final int tuGio;

  /// Giờ kết thúc (0–24). Giờ Tý: 1 (qua nửa đêm).
  final int denGio;

  final Than12 than;

  /// Vd "23–1 giờ", "5–7 giờ".
  String get khungGio => '$tuGio–$denGio giờ';

  @override
  String toString() => '${canChi.ten} $khungGio (${than.ten})';
}

/// Loại ngày kỵ.
enum LoaiNgayKy {
  tamNuong('Tam Nương', nang: false),
  nguyetKy('Nguyệt Kỵ', nang: false),
  duongCong('Dương Công kỵ nhật', nang: true),
  nguyetPha('Nguyệt Phá', nang: true);

  const LoaiNgayKy(this.ten, {required this.nang});

  final String ten;

  /// Kỵ nặng: Nguyệt Phá (sách cổ, đại hung việc lớn) và Dương Công
  /// kỵ nhật. Tam Nương/Nguyệt Kỵ là kỵ dân gian nhẹ hơn.
  /// Phân tầng này dùng cho chấm ngày 3 mức (xem [MucChamNgay]).
  final bool nang;
}

/// Một dấu kỵ của ngày kèm mô tả ngắn.
class NgayKy {
  const NgayKy(this.loai, this.moTa);

  final LoaiNgayKy loai;
  final String moTa;

  String get ten => loai.ten;
  bool get nang => loai.nang;

  @override
  String toString() => ten;
}

/// Loại nhãn lễ.
enum LoaiLe {
  /// Nghỉ lễ chính thức (Điều 112 Bộ luật Lao động 2019).
  nghiLe('Ngày nghỉ lễ'),

  /// Lễ truyền thống, không nghỉ.
  truyenThong('Ngày lễ truyền thống');

  const LoaiLe(this.ten);
  final String ten;
}

/// Một nhãn lễ của ngày. Không tự suy ngày nghỉ bù/liền kề —
/// phần phụ thuộc thông báo hằng năm ghi ở [ghiChu].
class LeNgay {
  const LeNgay(this.ten, this.loai, {this.ghiChu});

  final String ten;
  final LoaiLe loai;
  final String? ghiChu;

  @override
  String toString() => ten;
}

/// Chấm ngày 3 mức, quy tắc minh bạch (ghi cả trong tài liệu API):
///
/// - [tot]: hoàng đạo và không vướng kỵ nào.
/// - [xau]: hắc đạo, hoặc vướng kỵ nặng (Nguyệt Phá/Dương Công).
/// - [binh]: còn lại — hoàng đạo nhưng vướng kỵ dân gian nhẹ
///   (Tam Nương/Nguyệt Kỵ).
///
/// Kèm [ChamNgay.lyDo] từng yếu tố; giao diện kèm dòng "tham khảo",
/// không điểm 0–100.
enum MucChamNgay {
  tot('Tốt'),
  binh('Bình thường'),
  xau('Xấu, nên kỵ');

  const MucChamNgay(this.nhan);
  final String nhan;
}

/// Kết quả chấm ngày kèm lý do từng yếu tố.
class ChamNgay {
  const ChamNgay(this.muc, this.lyDo);

  final MucChamNgay muc;

  /// Lý do dạng câu ngắn, vd "Hoàng đạo (Thanh Long)",
  /// "Vướng Tam Nương (dân gian kiêng việc lớn)",
  /// "Có sao Thiên Đức". Yếu tố tốt ghi trước, kỵ ghi sau.
  final List<String> lyDo;
}

/// Thông tin tiết khí quanh một ngày.
class TietKhiNgay {
  const TietKhiNgay({
    required this.hienHanh,
    required this.tenHienHanh,
    required this.giaoHienHanh,
    required this.laNgayGiaoTiet,
    required this.keTiep,
    required this.tenKeTiep,
    required this.giaoKeTiep,
  });

  /// Tiết đang chạy trong ngày (ngày giao tiết thuộc tiết mới).
  final TietKhi hienHanh;
  final String tenHienHanh;

  /// Giờ giao của tiết hiện hành (giờ đồng hồ VN, UTC+7).
  final DateTime giaoHienHanh;

  /// Ngày này là ngày giao tiết hiện hành.
  final bool laNgayGiaoTiet;

  /// Tiết kế tiếp và giờ giao của nó.
  final TietKhi keTiep;
  final String tenKeTiep;
  final DateTime giaoKeTiep;
}

/// Model đầy đủ của một ngày dương lịch — đầu ra chính của engine.
class LichNgay {
  const LichNgay({
    required this.duong,
    required this.am,
    required this.canChiNam,
    required this.canChiThang,
    required this.canChiNgay,
    required this.canChiNamTuTru,
    required this.canChiThangTuTru,
    required this.than,
    required this.truc,
    required this.chiThangTiet,
    required this.gioHoangDao,
    required this.hyThan,
    required this.gioHyThan,
    required this.taiThan,
    required this.hacThan,
    required this.chiTuoiXung,
    required this.chiTuoiLucHop,
    required this.chiTuoiTamHop,
    required this.ngayKy,
    required this.coThienDuc,
    required this.coThienDucHop,
    required this.coNguyetDuc,
    required this.coNguyetDucHop,
    required this.le,
    required this.tietKhi,
    required this.cham,
    required this.soNgayDenTet,
  });

  /// Ngày dương lịch (chỉ phần ngày, giờ 0:00). Lịch đổi ngày 0:00,
  /// không theo mốc 23:00 Tý của Kỳ Môn.
  final DateTime duong;

  final NgayAm am;

  /// Can chi vạn niên (hệ chính): năm đổi Tết, tháng đổi mùng 1 âm
  /// (tháng nhuận mang can chi tháng chính cùng số), ngày đổi 0:00.
  final CanChi canChiNam;
  final CanChi canChiThang;
  final CanChi canChiNgay;

  /// Can chi tứ trụ (dòng phụ): năm đổi Lập Xuân, tháng đổi giao tiết.
  /// Giao diện hiện dòng phụ khi khác hệ vạn niên ([tuTruKhacVanNien]).
  final CanChi canChiNamTuTru;
  final CanChi canChiThangTuTru;

  bool get tuTruKhacVanNien =>
      canChiNamTuTru != canChiNam || canChiThangTuTru != canChiThang;

  /// Thần hoàng/hắc đạo của ngày, theo tháng ÂM (đã chốt).
  final Than12 than;
  bool get hoangDao => than.hoangDao;

  /// Trực của ngày, theo tháng TIẾT KHÍ (sách cổ).
  final Truc truc;

  /// Chi của tháng tiết khí đang chạy (Tý=0…Hợi=11) — mốc tính trực,
  /// Nguyệt Phá, Thiên/Nguyệt Đức.
  final int chiThangTiet;

  /// 6 giờ hoàng đạo, xếp theo thứ tự trong ngày bắt đầu từ giờ Tý.
  final List<GioHoangDao> gioHoangDao;

  /// Hướng Hỷ thần (theo can ngày, sách cổ) + chi giờ Hỷ thần đến.
  final Huong hyThan;
  final int gioHyThan;

  /// Hướng Tài thần (bảng dân gian phổ biến — giao diện ghi nhãn đó).
  final Huong taiThan;

  /// Hướng Hạc thần (hướng kiêng theo vòng 60 ngày, bảng
  /// lichvansu/Ngọc Hạp). `null` = 16 ngày "lên trời", không kỵ hướng.
  final Huong? hacThan;

  /// Chi tuổi xung ngày (lục xung), tuổi lục hợp, hai tuổi tam hợp.
  final int chiTuoiXung;
  final int chiTuoiLucHop;
  final List<int> chiTuoiTamHop;

  String get tenTuoiXung => tenChiLich[chiTuoiXung];
  String get tenTuoiLucHop => tenChiLich[chiTuoiLucHop];
  List<String> get tenTuoiTamHop =>
      [for (final c in chiTuoiTamHop) tenChiLich[c]];

  /// Các dấu kỵ của ngày (rỗng nếu không kỵ). Ngày kỵ theo số ngày âm
  /// áp cả tháng nhuận.
  final List<NgayKy> ngayKy;

  /// Sao Thiên Đức / Thiên Đức hợp / Nguyệt Đức / Nguyệt Đức hợp
  /// (theo tháng tiết khí).
  final bool coThienDuc;
  final bool coThienDucHop;
  final bool coNguyetDuc;
  final bool coNguyetDucHop;

  /// Nhãn lễ (nghỉ chính thức + truyền thống chính). Lễ âm lịch chỉ
  /// hiện ở tháng chính, không lặp ở tháng nhuận.
  final List<LeNgay> le;

  /// Mùng một / rằm (dấu riêng, không phải lễ).
  bool get laMungMot => am.ngay == 1;
  bool get laRam => am.ngay == 15;

  final TietKhiNgay tietKhi;

  /// Chấm ngày 3 mức kèm lý do.
  final ChamNgay cham;

  /// Số ngày đến Tết Nguyên Đán kế tiếp (0 nếu hôm nay là mùng 1 Tết).
  final int soNgayDenTet;

  /// Thứ trong tuần theo Dart: thứ Hai=1 … Chủ nhật=7.
  int get thu => duong.weekday;
}
