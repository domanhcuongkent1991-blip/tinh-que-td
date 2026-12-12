/// Bảng dữ liệu module Lịch — chép đúng
/// `docs/nghien-cuu/du-lieu-module-lich.md` (mục ghi ở từng bảng)
/// + quyết bổ sung mục 13 của tài liệu đó.
///
/// Chỉ số: can Giáp=0…Quý=9, chi Tý=0…Hợi=11.
library;

import '../model/lich_model.dart';

/// Vòng 12 thần hoàng/hắc đạo (dữ liệu mục 3). Hoàng đạo = thần
/// 1, 2, 5, 6, 8, 11 (chỉ số 0, 1, 4, 5, 7, 10).
///
/// Tên chính = tên phổ thông nhất; biến thể: thần 6 Kim Đường
/// (Bảo Quang; sách cổ ghi Thiên Đức), thần 10 Huyền Vũ (Nguyên Vũ),
/// thần 12 Câu Trận (Câu Trần).
const List<Than12> vong12Than = [
  Than12('Thanh Long', hoangDao: true),
  Than12('Minh Đường', hoangDao: true),
  Than12('Thiên Hình', hoangDao: false),
  Than12('Chu Tước', hoangDao: false),
  Than12('Kim Quỹ', hoangDao: true),
  Than12('Kim Đường', hoangDao: true, tenKhac: 'Bảo Quang'),
  Than12('Bạch Hổ', hoangDao: false),
  Than12('Ngọc Đường', hoangDao: true),
  Than12('Thiên Lao', hoangDao: false),
  Than12('Huyền Vũ', hoangDao: false, tenKhac: 'Nguyên Vũ'),
  Than12('Tư Mệnh', hoangDao: true),
  Than12('Câu Trận', hoangDao: false, tenKhac: 'Câu Trần'),
];

/// Khẩu quyết Thanh Long khởi: chi mốc → chi Thanh Long
/// ("Dần Thân gia Tý, Mão Dậu Dần, Thìn Tuất tầm Thìn, Tỵ Hợi Ngọ,
/// Tý Ngọ lâm Thân, Sửu Mùi Tuất"). Dùng cho ngày (chi mốc = chi
/// tháng âm) và giờ (chi mốc = chi ngày). Công thức rút gọn:
/// (2×chi mốc + 8) mod 12 — kiểm khớp cả 6 cặp khẩu quyết.
int chiThanhLong(int chiMoc) => (2 * chiMoc + 8) % 12;

/// Hỷ thần theo can ngày (dữ liệu mục 6, Hiệp Kỷ quyển 7):
/// hướng + chi giờ Hỷ thần đến. Giáp/Kỷ Đông Bắc giờ Dần;
/// Ất/Canh Tây Bắc giờ Tuất; Bính/Tân Tây Nam giờ Thân;
/// Đinh/Nhâm Nam giờ Ngọ; Mậu/Quý Đông Nam giờ Thìn.
const List<({Huong huong, int chiGio})> hyThanTheoCan = [
  (huong: Huong.dongBac, chiGio: 2), // Giáp — Dần
  (huong: Huong.tayBac, chiGio: 10), // Ất — Tuất
  (huong: Huong.tayNam, chiGio: 8), // Bính — Thân
  (huong: Huong.nam, chiGio: 6), // Đinh — Ngọ
  (huong: Huong.dongNam, chiGio: 4), // Mậu — Thìn
  (huong: Huong.dongBac, chiGio: 2), // Kỷ — Dần
  (huong: Huong.tayBac, chiGio: 10), // Canh — Tuất
  (huong: Huong.tayNam, chiGio: 8), // Tân — Thân
  (huong: Huong.nam, chiGio: 6), // Nhâm — Ngọ
  (huong: Huong.dongNam, chiGio: 4), // Quý — Thìn
];

/// Tài thần theo can ngày (dữ liệu mục 6) — bảng dân gian phổ biến
/// (lichvansu + ngaydep.io khớp nhau), không có trong Hiệp Kỷ.
/// Giao diện ghi nhãn "theo bảng dân gian phổ biến".
const List<Huong> taiThanTheoCan = [
  Huong.dongNam, // Giáp
  Huong.dongNam, // Ất
  Huong.dong, // Bính
  Huong.dong, // Đinh
  Huong.bac, // Mậu
  Huong.nam, // Kỷ
  Huong.tayNam, // Canh
  Huong.tayNam, // Tân
  Huong.tay, // Nhâm
  Huong.tayBac, // Quý
];

/// Hạc thần theo số vòng 60 của ngày (dữ liệu mục 6, bảng
/// lichvansu khớp Ngọc Hạp 1920 — quyết bổ sung mục 13.1).
/// Đoạn (từ, đến, hướng); `null` = "lên trời", không kỵ hướng.
/// Cấu trúc 4×5 + 4×6 + 16 = 60 ngày.
const List<({int tu, int den, Huong? huong})> hacThanTheoVong60 = [
  (tu: 0, den: 1, huong: Huong.dongNam), // Giáp Tý → Ất Sửu
  (tu: 2, den: 6, huong: Huong.nam), // Bính Dần → Canh Ngọ
  (tu: 7, den: 12, huong: Huong.tayNam), // Tân Mùi → Bính Tý
  (tu: 13, den: 17, huong: Huong.tay), // Đinh Sửu → Tân Tỵ
  (tu: 18, den: 23, huong: Huong.tayBac), // Nhâm Ngọ → Đinh Hợi
  (tu: 24, den: 28, huong: Huong.bac), // Mậu Tý → Nhâm Thìn
  (tu: 29, den: 44, huong: null), // Quý Tỵ → Mậu Thân, lên trời
  (tu: 45, den: 50, huong: Huong.dongBac), // Kỷ Dậu → Giáp Dần
  (tu: 51, den: 55, huong: Huong.dong), // Ất Mão → Kỷ Mùi
  (tu: 56, den: 59, huong: Huong.dongNam), // Canh Thân → Quý Hợi
];

/// Tam Nương: ngày âm 3, 7, 13, 18, 22, 27 (dữ liệu mục 7).
const Set<int> ngayTamNuong = {3, 7, 13, 18, 22, 27};

/// Nguyệt Kỵ: ngày âm 5, 14, 23 (dữ liệu mục 7).
const Set<int> ngayNguyetKy = {5, 14, 23};

/// Dương Công kỵ nhật theo tháng âm → các ngày âm kỵ (dữ liệu mục 7;
/// tháng 7 ngày 1 và 29 theo đa số nguồn).
const Map<int, List<int>> duongCongTheoThang = {
  1: [13],
  2: [11],
  3: [9],
  4: [7],
  5: [5],
  6: [3],
  7: [1, 29],
  8: [27],
  9: [25],
  10: [23],
  11: [21],
  12: [19],
};

/// Một ô Thiên/Nguyệt Đức: xét can ngày ([can]) hoặc chi ngày ([chi]),
/// ô còn lại null.
typedef ODuc = ({int? can, int? chi});

/// Thiên Đức theo chi tháng tiết (dữ liệu mục 8), chỉ số = chi
/// tháng tiết Tý=0…Hợi=11.
/// Tháng Mão sách ghi "Khôn" (phương Tây Nam) — quyết bổ sung
/// mục 13.2: xét chi ngày Thân (hợp Tỵ).
const List<ODuc> thienDucTheoChiThangTiet = [
  (can: null, chi: 5), // Tý — chi Tỵ
  (can: 6, chi: null), // Sửu — can Canh
  (can: 3, chi: null), // Dần — can Đinh
  (can: null, chi: 8), // Mão — Khôn, xét chi Thân
  (can: 8, chi: null), // Thìn — can Nhâm
  (can: 7, chi: null), // Tỵ — can Tân
  (can: null, chi: 11), // Ngọ — chi Hợi
  (can: 0, chi: null), // Mùi — can Giáp
  (can: 9, chi: null), // Thân — can Quý
  (can: null, chi: 2), // Dậu — chi Dần
  (can: 2, chi: null), // Tuất — can Bính
  (can: 1, chi: null), // Hợi — can Ất
];

/// Thiên Đức hợp theo chi tháng tiết (can ngũ hợp của Thiên Đức;
/// ô chi lấy lục hợp chi) — dữ liệu mục 8.
const List<ODuc> thienDucHopTheoChiThangTiet = [
  (can: null, chi: 8), // Tý — chi Thân
  (can: 1, chi: null), // Sửu — can Ất
  (can: 8, chi: null), // Dần — can Nhâm
  (can: null, chi: 5), // Mão — chi Tỵ
  (can: 3, chi: null), // Thìn — can Đinh
  (can: 2, chi: null), // Tỵ — can Bính
  (can: null, chi: 2), // Ngọ — chi Dần
  (can: 5, chi: null), // Mùi — can Kỷ
  (can: 4, chi: null), // Thân — can Mậu
  (can: null, chi: 11), // Dậu — chi Hợi
  (can: 7, chi: null), // Tuất — can Tân
  (can: 6, chi: null), // Hợi — can Canh
];

/// Nguyệt Đức (can ngày) theo chi tháng tiết — dữ liệu mục 8.
/// Theo tam hợp tháng: Dần/Ngọ/Tuất→Bính, Hợi/Mão/Mùi→Giáp,
/// Thân/Tý/Thìn→Nhâm, Tỵ/Dậu/Sửu→Canh.
const List<int> nguyetDucCanTheoChiThangTiet = [
  8, // Tý — Nhâm
  6, // Sửu — Canh
  2, // Dần — Bính
  0, // Mão — Giáp
  8, // Thìn — Nhâm
  6, // Tỵ — Canh
  2, // Ngọ — Bính
  0, // Mùi — Giáp
  8, // Thân — Nhâm
  6, // Dậu — Canh
  2, // Tuất — Bính
  0, // Hợi — Giáp
];

/// Nguyệt Đức hợp (can ngày, ngũ hợp của Nguyệt Đức) theo chi
/// tháng tiết — dữ liệu mục 8.
const List<int> nguyetDucHopCanTheoChiThangTiet = [
  3, // Tý — Đinh
  1, // Sửu — Ất
  7, // Dần — Tân
  5, // Mão — Kỷ
  3, // Thìn — Đinh
  1, // Tỵ — Ất
  7, // Ngọ — Tân
  5, // Mùi — Kỷ
  3, // Thân — Đinh
  1, // Dậu — Ất
  7, // Tuất — Tân
  5, // Hợi — Kỷ
];

/// Lễ cố định theo dương lịch (dữ liệu mục 10): (tháng, ngày) → lễ.
/// Chỉ gắn nhãn ngày lễ cố định, không tự suy nghỉ bù/liền kề.
const Map<(int, int), LeNgay> leDuongLich = {
  (1, 1): LeNgay('Tết Dương lịch', LoaiLe.nghiLe),
  (4, 30): LeNgay('Ngày Chiến thắng', LoaiLe.nghiLe),
  (5, 1): LeNgay('Ngày Quốc tế Lao động', LoaiLe.nghiLe),
  (9, 2): LeNgay(
    'Quốc khánh',
    LoaiLe.nghiLe,
    ghiChu: 'Nghỉ thêm 1 ngày liền kề theo thông báo hằng năm',
  ),
};

/// Lễ theo âm lịch, CHỈ tháng chính (quyết bổ sung mục 13.6):
/// (tháng, ngày) → lễ. Tết Nguyên Đán mùng 1–3 và Tất niên/Giao
/// thừa (ngày cuối tháng Chạp) xử lý riêng trong engine.
const Map<(int, int), LeNgay> leAmLich = {
  (1, 10): LeNgay('Vía Thần Tài', LoaiLe.truyenThong),
  (1, 15): LeNgay('Rằm tháng Giêng (Nguyên Tiêu)', LoaiLe.truyenThong),
  (3, 3): LeNgay('Tết Hàn Thực', LoaiLe.truyenThong),
  (3, 10): LeNgay('Giỗ Tổ Hùng Vương', LoaiLe.nghiLe),
  (4, 15): LeNgay('Lễ Phật Đản', LoaiLe.truyenThong),
  (5, 5): LeNgay('Tết Đoan Ngọ', LoaiLe.truyenThong),
  (7, 7): LeNgay('Thất Tịch', LoaiLe.truyenThong),
  (7, 15): LeNgay('Vu Lan (Rằm tháng Bảy)', LoaiLe.truyenThong),
  (8, 15): LeNgay('Tết Trung Thu', LoaiLe.truyenThong),
  (9, 9): LeNgay('Tết Trùng Cửu', LoaiLe.truyenThong),
  (10, 15): LeNgay('Tết Hạ Nguyên', LoaiLe.truyenThong),
  (12, 23): LeNgay('Ông Công ông Táo', LoaiLe.truyenThong),
};

/// Tên 24 tiết khí theo thứ tự enum [TietKhi] (Đông Chí trước).
const Map<TietKhi, String> tenTietKhi = {
  TietKhi.dongChi: 'Đông Chí',
  TietKhi.tieuHan: 'Tiểu Hàn',
  TietKhi.daiHan: 'Đại Hàn',
  TietKhi.lapXuan: 'Lập Xuân',
  TietKhi.vuThuy: 'Vũ Thủy',
  TietKhi.kinhTrap: 'Kinh Trập',
  TietKhi.xuanPhan: 'Xuân Phân',
  TietKhi.thanhMinh: 'Thanh Minh',
  TietKhi.cocVu: 'Cốc Vũ',
  TietKhi.lapHa: 'Lập Hạ',
  TietKhi.tieuMan: 'Tiểu Mãn',
  TietKhi.mangChung: 'Mang Chủng',
  TietKhi.haChi: 'Hạ Chí',
  TietKhi.tieuThu: 'Tiểu Thử',
  TietKhi.daiThu: 'Đại Thử',
  TietKhi.lapThu: 'Lập Thu',
  TietKhi.xuThu: 'Xử Thử',
  TietKhi.bachLo: 'Bạch Lộ',
  TietKhi.thuPhan: 'Thu Phân',
  TietKhi.hanLo: 'Hàn Lộ',
  TietKhi.suongGiang: 'Sương Giáng',
  TietKhi.lapDong: 'Lập Đông',
  TietKhi.tieuTuyet: 'Tiểu Tuyết',
  TietKhi.daiTuyet: 'Đại Tuyết',
};
