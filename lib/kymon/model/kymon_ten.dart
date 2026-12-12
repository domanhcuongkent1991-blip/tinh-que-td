/// Tên tiếng Việt hiển thị cho Kỳ Môn + credit thuật toán
/// (plan Task 4). CHỈ gửi tên tiếng Việt sang AI — không gửi pinyin
/// hay tên enum Latin.
library;

import 'kymon_model.dart';

const String creditThuatToan =
    'Thuật toán: tái tạo theo Chuyển Bàn – Sách Bổ, đối chiếu '
    'tuvivietnam.vn; bảng cục đối chiếu arc119226/qimen_dunjia (MIT).';

/// Tên 10 thiên can (Giáp ẩn — không xuất hiện trực tiếp trên bàn).
const List<String> tenCan = [
  'Giáp',
  'Ất',
  'Bính',
  'Đinh',
  'Mậu',
  'Kỷ',
  'Canh',
  'Tân',
  'Nhâm',
  'Quý',
];

/// Tên 12 địa chi (index 0 = Tý … 11 = Hợi).
const List<String> tenChi = [
  'Tý',
  'Sửu',
  'Dần',
  'Mão',
  'Thìn',
  'Tỵ',
  'Ngọ',
  'Mùi',
  'Thân',
  'Dậu',
  'Tuất',
  'Hợi',
];

String tenViet(ThienCan can) => tenCan[can.index];

String tenVietThan(BatThan than) => switch (than) {
  BatThan.trucPhu => 'Trực Phù',
  BatThan.dangXa => 'Đằng Xà',
  BatThan.thaiAm => 'Thái Âm',
  BatThan.lucHop => 'Lục Hợp',
  BatThan.bachHo => 'Bạch Hổ',
  BatThan.huyenVu => 'Huyền Vũ',
  BatThan.cuuDia => 'Cửu Địa',
  BatThan.cuuThien => 'Cửu Thiên',
};

String tenVietMon(BatMon mon) => switch (mon) {
  BatMon.huu => 'Hưu',
  BatMon.sinh => 'Sinh',
  BatMon.thuong => 'Thương',
  BatMon.doMon => 'Đỗ',
  BatMon.canh => 'Cảnh',
  BatMon.tu => 'Tử',
  BatMon.kinh => 'Kinh',
  BatMon.khai => 'Khai',
};

String tenVietTinh(CuuTinh tinh) => switch (tinh) {
  CuuTinh.thienBong => 'Thiên Bồng',
  CuuTinh.thienNhue => 'Thiên Nhuế',
  CuuTinh.thienXung => 'Thiên Xung',
  CuuTinh.thienPhu => 'Thiên Phụ',
  CuuTinh.thienCam => 'Thiên Cầm',
  CuuTinh.thienTam => 'Thiên Tâm',
  CuuTinh.thienTru => 'Thiên Trụ',
  CuuTinh.thienNham => 'Thiên Nhậm',
  CuuTinh.thienAnh => 'Thiên Anh',
};

String tenVietTiet(TietKhi tiet) => switch (tiet) {
  TietKhi.dongChi => 'Đông Chí',
  TietKhi.tieuHan => 'Tiểu Hàn',
  TietKhi.daiHan => 'Đại Hàn',
  TietKhi.lapXuan => 'Lập Xuân',
  TietKhi.vuThuy => 'Vũ Thủy',
  TietKhi.kinhTrap => 'Kinh Trập',
  TietKhi.xuanPhan => 'Xuân Phân',
  TietKhi.thanhMinh => 'Thanh Minh',
  TietKhi.cocVu => 'Cốc Vũ',
  TietKhi.lapHa => 'Lập Hạ',
  TietKhi.tieuMan => 'Tiểu Mãn',
  TietKhi.mangChung => 'Mang Chủng',
  TietKhi.haChi => 'Hạ Chí',
  TietKhi.tieuThu => 'Tiểu Thử',
  TietKhi.daiThu => 'Đại Thử',
  TietKhi.lapThu => 'Lập Thu',
  TietKhi.xuThu => 'Xử Thử',
  TietKhi.bachLo => 'Bạch Lộ',
  TietKhi.thuPhan => 'Thu Phân',
  TietKhi.hanLo => 'Hàn Lộ',
  TietKhi.suongGiang => 'Sương Giáng',
  TietKhi.lapDong => 'Lập Đông',
  TietKhi.tieuTuyet => 'Tiểu Tuyết',
  TietKhi.daiTuyet => 'Đại Tuyết',
};

String tenVietNguyen(Nguyen nguyen) => switch (nguyen) {
  Nguyen.thuong => 'Thượng Nguyên',
  Nguyen.trung => 'Trung Nguyên',
  Nguyen.ha => 'Hạ Nguyên',
};

/// Tên cung theo số Lạc Thư 1–9.
String tenCung(int so) => switch (so) {
  1 => 'Khảm',
  2 => 'Khôn',
  3 => 'Chấn',
  4 => 'Tốn',
  5 => 'Trung cung',
  6 => 'Càn',
  7 => 'Đoài',
  8 => 'Cấn',
  9 => 'Ly',
  _ => 'Cung $so',
};

/// Phương hướng theo số cung (trung cung không có phương).
String tenHuong(int so) => switch (so) {
  1 => 'Bắc',
  2 => 'Tây Nam',
  3 => 'Đông',
  4 => 'Đông Nam',
  5 => '—',
  6 => 'Tây Bắc',
  7 => 'Tây',
  8 => 'Đông Bắc',
  9 => 'Nam',
  _ => '—',
};

/// Ngũ hành của thiên can: Giáp Ất Mộc, Bính Đinh Hỏa,
/// Mậu Kỷ Thổ, Canh Tân Kim, Nhâm Quý Thủy.
String nguHanhCuaCan(ThienCan can) => switch (can) {
  ThienCan.giap || ThienCan.at => 'Mộc',
  ThienCan.binh || ThienCan.dinh => 'Hỏa',
  ThienCan.mau || ThienCan.ky => 'Thổ',
  ThienCan.canh || ThienCan.tan => 'Kim',
  ThienCan.nham || ThienCan.quy => 'Thủy',
};

/// Can này sinh can kia không (theo ngũ hành của can).
bool canSinhCan(ThienCan sinh, ThienCan duocSinh) {
  const sinhVong = {
    'Mộc': 'Hỏa',
    'Hỏa': 'Thổ',
    'Thổ': 'Kim',
    'Kim': 'Thủy',
    'Thủy': 'Mộc',
  };
  return sinhVong[nguHanhCuaCan(sinh)] == nguHanhCuaCan(duocSinh);
}

/// Can này khắc can kia không (theo ngũ hành của can).
bool canKhacCan(ThienCan khac, ThienCan biKhac) {
  const khacVong = {
    'Mộc': 'Thổ',
    'Thổ': 'Thủy',
    'Thủy': 'Hỏa',
    'Hỏa': 'Kim',
    'Kim': 'Mộc',
  };
  return khacVong[nguHanhCuaCan(khac)] == nguHanhCuaCan(biKhac);
}

/// Nhãn trực phù — DÙNG CUNG NGUYÊN (F = cungGio), không dùng cung đã gửi.
/// Vd: "Trực phù: Thiên Bồng Lạc Cung 6".
String nhanTrucPhu(KyMonBan ban) {
  final tinh = ban.trucPhuTinh == null
      ? 'Trực Phù'
      : tenVietTinh(ban.trucPhuTinh!);
  return 'Trực phù: $tinh Lạc Cung ${ban.cungGio}';
}

/// Nhãn trực sử — DÙNG CUNG ĐÃ GỬI (Z = cungTrucSu, 5 → 2).
/// Vd: "Trực sử: Hưu Môn Lạc Cung 2".
///
/// Ngoại lệ P = 5 (trục rơi trung cung): cửa trực sử gọi là
/// "Trung Môn" (không có cửa bản vị ở cung 5); [KyMonBan.trucSuMon]
/// khi đó ghi cửa bản vị của cung gửi 2 (Tử Môn).
String nhanTrucSu(KyMonBan ban) {
  final tenMon = ban.cungTrucPhu == 5
      ? 'Trung'
      : tenVietMon(ban.trucSuMon);
  return 'Trực sử: $tenMon Môn Lạc Cung ${ban.cungTrucSu}';
}

/// Bát tự 4 trụ dạng "Bính Ngọ / Canh Tý / Kỷ Mùi / Nhâm Thân".
String batTu(KyMonBan ban) {
  String tru(Tru t) => '${tenCan[t.can.index]} ${tenChi[t.chi]}';
  return '${tru(ban.truNam)} / ${tru(ban.truThang)} / '
      '${tru(ban.truNgay)} / ${tru(ban.truGio)}';
}

/// "Âm độn 5 cục" / "Dương độn 1 cục".
String moTaCuc(KyMonBan ban) =>
    '${ban.amDan ? 'Âm' : 'Dương'} độn ${ban.cuc} cục';
