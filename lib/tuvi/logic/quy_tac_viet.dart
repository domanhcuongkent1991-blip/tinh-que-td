/// Quy tắc lối Việt cho lá số Tử Vi — lớp phủ lên engine `ziwei_core`.
///
/// Nguồn công thức: nhatnguyet 0.4.0 (MIT) — `tu_vi_du_lieu.py`,
/// `tu_vi_sao_phu_them.py`, `tu_vi_schools.py`. Bảng độ sáng 5 mức và tứ hóa
/// can Canh theo lối Việt đã đối chiếu với fixture 12 ca (2026-12-05).
///
/// `ziwei_core` làm máy tính phần lõi (14 chính tinh, phụ tinh, Tuần/Triệt,
/// đại vận). Lớp này sửa những chỗ `ziwei_core` dùng lối Trung, và tự an
/// các sao mà `ziwei_core` không có.
library;

import '../model/ten_tieng_viet.dart';
import '../model/tuvi_chart.dart';

/// Tứ hóa theo can năm: (Lộc, Quyền, Khoa, Kỵ) — tên tiếng Việt.
///
/// Hàng can Canh theo lối Việt (Thiên Đồng hóa Khoa, Thái Âm hóa Kỵ) — khớp
/// với `ZiweiRuleSelection(sihua: {'geng': 'option2'})` đã dùng ở engine.
const List<(String, String, String, String)> tuHoaTheoCan = [
  ('Liêm Trinh', 'Phá Quân', 'Vũ Khúc', 'Thái Dương'), // Giáp
  ('Thiên Cơ', 'Thiên Lương', 'Tử Vi', 'Thái Âm'), // Ất
  ('Thiên Đồng', 'Thiên Cơ', 'Văn Xương', 'Liêm Trinh'), // Bính
  ('Thái Âm', 'Thiên Đồng', 'Thiên Cơ', 'Cự Môn'), // Đinh
  ('Tham Lang', 'Thái Âm', 'Hữu Bật', 'Thiên Cơ'), // Mậu
  ('Vũ Khúc', 'Tham Lang', 'Thiên Lương', 'Văn Khúc'), // Kỷ
  ('Thái Dương', 'Vũ Khúc', 'Thiên Đồng', 'Thái Âm'), // Canh (lối Việt)
  ('Cự Môn', 'Thái Dương', 'Văn Khúc', 'Văn Xương'), // Tân
  ('Thiên Lương', 'Tử Vi', 'Tả Phù', 'Vũ Khúc'), // Nhâm
  ('Phá Quân', 'Cự Môn', 'Thái Âm', 'Tham Lang'), // Quý
];

/// Độ sáng 14 chính tinh theo vị trí Tý…Hợi (nhatnguyet `CHINH_TINH_DIGNITY`).
///
/// Thứ tự dòng theo [keyChinhTinh]:
/// `ziwei, tianji, taiyang, wuqu, tiantong, lianzhen, tianfu, taiyin, tanlang,
/// jumen, tianxiang, tianliang, qisha, pojun`.
const List<List<DoSong>> doSongChinhTinh = [
  [DoSong.binh, DoSong.dac, DoSong.mieu, DoSong.binh, DoSong.vuong, DoSong.mieu, DoSong.mieu, DoSong.dac, DoSong.mieu, DoSong.binh, DoSong.vuong, DoSong.binh], // Tử Vi
  [DoSong.dac, DoSong.dac, DoSong.ham, DoSong.mieu, DoSong.mieu, DoSong.vuong, DoSong.dac, DoSong.dac, DoSong.vuong, DoSong.mieu, DoSong.mieu, DoSong.ham], // Thiên Cơ
  [DoSong.ham, DoSong.dac, DoSong.vuong, DoSong.vuong, DoSong.vuong, DoSong.mieu, DoSong.mieu, DoSong.dac, DoSong.ham, DoSong.ham, DoSong.ham, DoSong.ham], // Thái Dương
  [DoSong.vuong, DoSong.mieu, DoSong.vuong, DoSong.dac, DoSong.mieu, DoSong.ham, DoSong.vuong, DoSong.mieu, DoSong.vuong, DoSong.dac, DoSong.mieu, DoSong.ham], // Vũ Khúc
  [DoSong.vuong, DoSong.ham, DoSong.mieu, DoSong.dac, DoSong.ham, DoSong.dac, DoSong.ham, DoSong.ham, DoSong.mieu, DoSong.ham, DoSong.ham, DoSong.dac], // Thiên Đồng
  [DoSong.vuong, DoSong.dac, DoSong.vuong, DoSong.ham, DoSong.mieu, DoSong.ham, DoSong.vuong, DoSong.dac, DoSong.vuong, DoSong.ham, DoSong.mieu, DoSong.ham], // Liêm Trinh
  [DoSong.mieu, DoSong.binh, DoSong.mieu, DoSong.binh, DoSong.vuong, DoSong.dac, DoSong.mieu, DoSong.dac, DoSong.mieu, DoSong.binh, DoSong.vuong, DoSong.dac], // Thiên Phủ
  [DoSong.vuong, DoSong.dac, DoSong.ham, DoSong.ham, DoSong.ham, DoSong.ham, DoSong.ham, DoSong.dac, DoSong.vuong, DoSong.mieu, DoSong.mieu, DoSong.mieu], // Thái Âm
  [DoSong.ham, DoSong.mieu, DoSong.dac, DoSong.ham, DoSong.vuong, DoSong.ham, DoSong.ham, DoSong.mieu, DoSong.dac, DoSong.ham, DoSong.vuong, DoSong.ham], // Tham Lang
  [DoSong.vuong, DoSong.ham, DoSong.vuong, DoSong.mieu, DoSong.ham, DoSong.ham, DoSong.vuong, DoSong.ham, DoSong.dac, DoSong.mieu, DoSong.ham, DoSong.dac], // Cự Môn
  [DoSong.vuong, DoSong.dac, DoSong.mieu, DoSong.ham, DoSong.vuong, DoSong.dac, DoSong.vuong, DoSong.dac, DoSong.mieu, DoSong.ham, DoSong.vuong, DoSong.dac], // Thiên Tướng
  [DoSong.vuong, DoSong.dac, DoSong.vuong, DoSong.vuong, DoSong.mieu, DoSong.ham, DoSong.mieu, DoSong.dac, DoSong.vuong, DoSong.ham, DoSong.mieu, DoSong.ham], // Thiên Lương
  [DoSong.mieu, DoSong.dac, DoSong.mieu, DoSong.ham, DoSong.ham, DoSong.vuong, DoSong.mieu, DoSong.dac, DoSong.mieu, DoSong.ham, DoSong.ham, DoSong.vuong], // Thất Sát
  [DoSong.mieu, DoSong.vuong, DoSong.ham, DoSong.ham, DoSong.dac, DoSong.ham, DoSong.mieu, DoSong.vuong, DoSong.ham, DoSong.ham, DoSong.dac, DoSong.ham], // Phá Quân
];

/// Key của 14 chính tinh theo thứ tự [doSongChinhTinh].
const List<String> keyChinhTinh = [
  'ziwei',
  'tianji',
  'taiyang',
  'wuqu',
  'tiantong',
  'lianzhen',
  'tianfu',
  'taiyin',
  'tanlang',
  'jumen',
  'tianxiang',
  'tianliang',
  'qisha',
  'pojun',
];

/// Sao không đưa vào lá số.
///
/// - `yinsha`, `tianyue_minor`, `feilian`, `nianjie`, `tianwu`: nhatnguyet
///   không an các sao này (lệch với lối Trung của `ziwei_core`).
/// - `dahao`: nguồn SAI — nhatnguyet đặt Đại Hao ở **vòng Bác Sỹ**
///   (`dahao_boshi12`), đúng vị trí fixture; sao `dahao` đứng riêng của
///   `ziwei_core` là sao khác, không có trên lá số.
/// - Mọi key kết thúc bằng `_jiangqian12`: vòng Tướng Quân — trang mẫu và
///   nhatnguyet không có vòng này.
const Set<String> keyKhongDung = {
  'yinsha',
  'tianyue_minor',
  'feilian',
  'nianjie',
  'tianwu',
  'dahao',
};

/// Các key đánh dấu cung Tuần (không hiện thành sao).
const Set<String> keyTuan = {'xunkong', 'fuxun'};

/// Các key đánh dấu cung Triệt (không hiện thành sao).
const Set<String> keyTriet = {'jiekong', 'fujie'};

/// 12 sao vòng Tràng Sinh của `ziwei_core`.
///
/// Khác với vòng Bác Sỹ (`*_boshi12`) và Thái Tuế (`*_suijian12`), vòng này
/// dùng key trần không đuôi — nên phải liệt kê tường minh, nếu không sẽ rơi
/// xuống nhóm `tapDieu` (đã sửa 2026-12-06).
///
/// Nguồn tên: nhatnguyet `TEN_VONG_TRUONG_SINH` (`tu_vi_du_lieu.py`).
const Set<String> vongTrangSinh = {
  'changsheng', // Tràng Sinh
  'muyu', // Mộc Dục
  'guandai', // Quan Đới
  'linguan', // Lâm Quan
  'diwang', // Đế Vượng
  'shuai', // Suy
  'bing', // Bệnh
  'si', // Tử
  'mu', // Mộ
  'jue', // Tuyệt
  'tai', // Thai
  'yang', // Dưỡng
};

/// Tách giá trị gộp `can << 4 | chi` thành cặp can chi.
CanChi tru(int giaTri) => (can: giaTri >> 4, chi: giaTri & 0xF);

/// Nạp âm bản Mệnh theo can năm và chi năm.
///
/// Nguồn: nhatnguyet `am_lich.py` — `_NAP_AM_GOC` (30 cặp gốc, mỗi cặp chia
/// sẻ với cặp kế tiếp theo cả can và chi), dựng thành bảng 60 tổ hợp.
String napAmBanMenh(int can, int chi) {
  // (can, chi) của 30 cặp gốc → tên nạp âm.
  const goc = <(int, int), String>{
    (0, 0): 'Hải Trung Kim',
    (2, 2): 'Lư Trung Hỏa',
    (4, 4): 'Đại Lâm Mộc',
    (6, 6): 'Lộ Bàng Thổ',
    (8, 8): 'Kiếm Phong Kim',
    (0, 10): 'Sơn Đầu Hỏa',
    (2, 0): 'Giản Hạ Thủy',
    (4, 2): 'Thành Đầu Thổ',
    (6, 4): 'Bạch Lạp Kim',
    (8, 6): 'Dương Liễu Mộc',
    (0, 8): 'Tuyền Trung Thủy',
    (2, 10): 'Ốc Thượng Thổ',
    (4, 0): 'Tích Lịch Hỏa',
    (6, 2): 'Tùng Bách Mộc',
    (8, 4): 'Trường Lưu Thủy',
    (0, 6): 'Sa Trung Kim',
    (2, 8): 'Sơn Hạ Hỏa',
    (4, 10): 'Bình Địa Mộc',
    (6, 0): 'Bích Thượng Thổ',
    (8, 2): 'Kim Bạc Kim',
    (0, 4): 'Phú Đăng Hỏa',
    (2, 6): 'Thiên Hà Thủy',
    (4, 8): 'Đại Trạch Thổ',
    (6, 10): 'Thoa Xuyến Kim',
    (8, 0): 'Tang Đố Mộc',
    (0, 2): 'Đại Khê Thủy',
    (2, 4): 'Sa Trung Thổ',
    (4, 6): 'Thiên Thượng Hỏa',
    (6, 8): 'Thạch Lựu Mộc',
    (8, 10): 'Đại Hải Thủy',
  };
  final c = can % 10;
  final z = chi % 12;
  final ten = goc[(c, z)];
  if (ten != null) return ten;
  // Cặp thứ hai của mỗi nạp âm: can +1, chi +1 (nhatnguyet `_dung_bang_nap_am`).
  for (final entry in goc.entries) {
    if ((entry.key.$1 + 1) % 10 == c && (entry.key.$2 + 1) % 12 == z) {
      return entry.value;
    }
  }
  return '';
}

/// Quy tắc Việt cho Tử Vi — toàn static.
abstract final class QuyTacViet {
  /// Vị trí khởi Hỏa Tinh và Linh Tinh theo chi năm (nhatnguyet `khoi_hoa_linh`).
  static (int, int) khoiHoaLinh(int chiNam) {
    final r = chiNam % 4;
    if (r == 2) return (1, 3);
    if (r == 0) return (2, 10);
    if (r == 1) return (3, 10);
    return (9, 10);
  }

  /// Vị trí Hỏa Tinh, Linh Tinh theo lối Việt.
  ///
  /// `amDuongNamNu` = +1 (Dương Nam, Âm Nữ) đếm Hỏa thuận, Linh nghịch;
  /// −1 (Âm Nam, Dương Nữ) ngược lại (nhatnguyet `vi_tri_hoa_linh`).
  static (int, int) viTriHoaLinh(int chiNam, int gio, int amDuongNamNu) {
    final (kh, kl) = khoiHoaLinh(chiNam);
    final s = amDuongNamNu < 0 ? -1 : 1;
    return ((kh + s * gio) % 12, (kl - s * gio) % 12);
  }

  /// Vị trí Thiên Khôi theo can năm (nhatnguyet `THIEN_KHOI_VI_TRI`).
  static const List<int> thienKhoiViTri = [1, 0, 11, 11, 1, 0, 6, 6, 3, 3];

  /// Vị trí Thiên Việt = (8 − vị trí Thiên Khôi) % 12.
  static int viTriThienViet(int can) => (8 - thienKhoiViTri[can]) % 12;

  /// Vị trí Lộc Tồn theo can năm (nhatnguyet `LOC_TON_VI_TRI`).
  static const List<int> locTonViTri = [2, 3, 5, 6, 5, 6, 8, 9, 11, 0];

  /// Vị trí Lưu Niên Văn Tinh theo can năm (nhatnguyet — bảng riêng).
  static const List<int> luuNienVanTinh = [5, 6, 8, 9, 8, 9, 11, 0, 2, 3];

  /// Vị trí Thiên Trù theo can năm (nhatnguyet `THIEN_TRU_VI_TRI`,
  /// Tân Biên 8.28 — can Quý ở Tuất; ziwei_core dùng dị bản "Trung Hoa",
  /// can Quý ở Hợi).
  static const List<int> thienTruViTri = [5, 6, 0, 5, 6, 8, 2, 6, 9, 10];

  /// Vị trí Lưu Hà theo can năm (nhatnguyet `LUU_HA_VI_TRI`).
  ///
  /// Trang mẫu CÓ an Lưu Hà (ảnh lá mẫu 08/08/2008: Lưu Hà ở cung Tỵ, cùng
  /// ô Lộc Tồn) và nhatnguyet có ở 12/12 ca fixture.
  static const List<int> luuHa = [9, 10, 7, 4, 5, 6, 8, 3, 11, 2];

  /// Vị trí Hoa Cái theo chi năm (nhatnguyet `vi_tri_hoa_cai`).
  static const List<int> hoaCai = [4, 1, 10, 7];

  /// Vị trí Kiếp Sát theo chi năm (nhatnguyet `vi_tri_kiep_sat`).
  static const List<int> kiepSat = [5, 2, 11, 8];

  /// Địa Võng luôn ở Tuất (nhatnguyet `VI_TRI_DIA_VONG`).
  static const int viTriDiaVong = 10;

  /// Độ sáng của 1 chính tinh tại cung [chi].
  static DoSong? doSong(String key, int chi) {
    final i = keyChinhTinh.indexOf(key);
    if (i < 0) return null;
    return doSongChinhTinh[i][chi];
  }

  /// Độ sáng tứ hóa theo chi đóng — bảng ĐẦY ĐỦ 48 ô (4 hóa × 12 chi),
  /// quan sát trực tiếp trên lá tuvivietnam.vn.
  ///
  /// Căn cứ: 8 ô từ lá 12/12/2026 + lá mẫu 10/9/1991, cộng 12 lá đối
  /// chiếu lập 12/12/2026 phủ 40 ô còn lại (lá 7–12 lập lại chụp ảnh đối
  /// chiếu chi góc ô, khớp 24/24). Tổng 56 quan sát, 48/48 ô, không mâu
  /// thuẫn; 7 ô quan sát ≥2 lần khác sao gốc vẫn cùng chữ (vd Kỵ Dậu (H)
  /// Văn Xương/Liêm Trinh, Khoa Tỵ (Đ) Văn Khúc/Vũ Khúc) — cơ
  /// chế hóa × chi đứng vững. Chi tiết:
  /// `docs/nghien-cuu/bang-do-sang-tu-hoa.md`,
  /// `docs/nghien-cuu/doi-chieu-do-sang-tu-hoa-ket-qua-web.md`,
  /// `docs/nghien-cuu/doi-chieu-do-sang-tu-hoa-phan-tich.md`.
  ///
  /// Web KHÔNG lấy độ sáng sao gốc (vd Liêm Trinh (V) nhưng Hóa Kỵ (H)
  /// cùng ô Thân) và bảng đắc/hãm tứ hóa trong sách phổ biến không khớp
  /// — đây là quy ước riêng của tuvivietnam.vn, app theo web làm chuẩn.
  /// Ký hiệu (B) = Bình hiển thị đúng như web.
  static DoSong doSongTuHoa(TuHoa hoa, int chi) =>
      _doSongTuHoa[hoa.index][chi];

  /// Bảng độ sáng tứ hóa theo Tý…Hợi, dòng theo thứ tự [TuHoa.values]
  /// (Lộc, Quyền, Khoa, Kỵ).
  static const List<List<DoSong>> _doSongTuHoa = [
    // Lộc:   Tý      Sửu     Dần     Mão     Thìn    Tỵ      Ngọ     Mùi     Thân    Dậu     Tuất    Hợi
    [DoSong.ham, DoSong.dac, DoSong.vuong, DoSong.binh, DoSong.vuong, DoSong.dac, DoSong.ham, DoSong.binh, DoSong.dac, DoSong.ham, DoSong.vuong, DoSong.ham],
    // Quyền
    [DoSong.ham, DoSong.dac, DoSong.vuong, DoSong.vuong, DoSong.binh, DoSong.binh, DoSong.binh, DoSong.vuong, DoSong.dac, DoSong.ham, DoSong.vuong, DoSong.binh],
    // Khoa
    [DoSong.binh, DoSong.dac, DoSong.vuong, DoSong.vuong, DoSong.vuong, DoSong.dac, DoSong.dac, DoSong.vuong, DoSong.dac, DoSong.ham, DoSong.vuong, DoSong.binh],
    // Kỵ
    [DoSong.ham, DoSong.dac, DoSong.ham, DoSong.ham, DoSong.dac, DoSong.ham, DoSong.ham, DoSong.dac, DoSong.ham, DoSong.ham, DoSong.dac, DoSong.ham],
  ];
}
