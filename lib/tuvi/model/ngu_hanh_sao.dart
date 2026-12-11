/// Ngũ hành của sao, dùng tô màu sao trên lá số theo mẫu 4 đã duyệt
/// (docs/nghien-cuu/mau-la-so/phan-tich-la-mau.md).
///
/// Nguồn đối chiếu:
/// - Màu quan sát trực tiếp trên lá mẫu tuvivietnam.vn 10/9/1991
///   (mẫu 4) — ưu tiên cao nhất khi nguồn sách khác mẫu, vì mục tiêu
///   là học theo lá mẫu. Các chỗ mẫu khác bảng sách: Tham Lang và
///   Thiên Lương mẫu tô Mộc (sách: Tham Lang Thủy Mộc, Thiên Lương
///   Thổ), Hóa Lộc/Hóa Khoa mẫu tô Mộc (sách: Thổ/Thủy), Văn Khúc
///   mẫu tô Thủy (sách: Kim), Thai Phụ mẫu tô Kim (sách: Thổ),
///   Cô Thần/Quả Tú mẫu tô Thổ (một nguồn ghi Hỏa cho Cô Quả).
/// - Bảng ngũ hành sao trong Tử Vi Đẩu Số Toàn Thư (qua bài "Cái lý
///   ngũ hành trong Tử Vi", tuvikieuoanhtran.com) cho sao không có
///   trên lá mẫu.
/// - Sao còn lại (tạp diệu/vòng sao không có trong hai nguồn trên):
///   màu quan sát trên lá mẫu; sao nào không xuất hiện trên lá mẫu
///   và không có trong bảng sách thì ghi rõ ở [saoChuaRoHanh] và
///   tô màu mực đen mặc định, không tự gán hành.
library;

/// Ngũ hành của một sao.
enum NguHanh { moc, hoa, tho, kim, thuy }

/// Bảng hành của mọi sao app hiển thị trên lá số (chính tinh, phụ
/// tinh, tạp diệu, vòng Bác Sỹ/Thái Tuế, sao tự an, tứ hóa).
/// Sao lưu dùng chung tên sao gốc nên tra cùng bảng này (giao diện
/// tô xám riêng cho sao lưu, không dùng màu hành).
const Map<String, NguHanh> nguHanhSao = {
  // ── 14 chính tinh ────────────────────────────────────────────────
  'Tử Vi': NguHanh.tho,
  'Thiên Cơ': NguHanh.moc,
  'Thái Dương': NguHanh.hoa,
  'Vũ Khúc': NguHanh.kim,
  'Thiên Đồng': NguHanh.thuy,
  'Liêm Trinh': NguHanh.hoa,
  'Thiên Phủ': NguHanh.tho,
  'Thái Âm': NguHanh.thuy,
  'Tham Lang': NguHanh.moc, // mẫu tô Mộc; sách Thủy Mộc
  'Cự Môn': NguHanh.thuy,
  'Thiên Tướng': NguHanh.thuy,
  'Thiên Lương': NguHanh.moc, // mẫu tô Mộc; sách Thổ
  'Thất Sát': NguHanh.kim, // mẫu tô Kim; sách Hỏa
  'Phá Quân': NguHanh.thuy,
  // ── Phụ tinh ─────────────────────────────────────────────────────
  'Tả Phù': NguHanh.tho,
  'Hữu Bật': NguHanh.thuy, // mẫu tô đen; sách Thổ
  'Văn Xương': NguHanh.kim,
  'Văn Khúc': NguHanh.thuy, // mẫu tô đen; sách Kim
  'Thiên Khôi': NguHanh.hoa,
  'Thiên Việt': NguHanh.hoa,
  'Lộc Tồn': NguHanh.tho,
  'Thiên Mã': NguHanh.hoa,
  'Kình Dương': NguHanh.kim,
  'Đà La': NguHanh.kim,
  'Hỏa Tinh': NguHanh.hoa,
  'Linh Tinh': NguHanh.hoa,
  'Địa Không': NguHanh.hoa,
  'Địa Kiếp': NguHanh.hoa,
  // ── Tứ hóa (hiện như sao riêng) ──────────────────────────────────
  'Hóa Lộc': NguHanh.moc, // mẫu tô Mộc; sách Thổ
  'Hóa Quyền': NguHanh.moc,
  'Hóa Khoa': NguHanh.moc, // mẫu tô Mộc; sách Thủy
  'Hóa Kỵ': NguHanh.thuy,
  // ── Tạp diệu ─────────────────────────────────────────────────────
  'Hồng Loan': NguHanh.thuy,
  'Thiên Hỷ': NguHanh.hoa, // mẫu tô đỏ; sách Thủy
  'Thiên Diêu': NguHanh.thuy,
  'Thiên Hình': NguHanh.hoa,
  'Đào Hoa': NguHanh.moc,
  'Tam Thai': NguHanh.tho,
  'Bát Tọa': NguHanh.moc, // mẫu tô xanh lá; sách Thổ
  'Ân Quang': NguHanh.moc, // mẫu tô xanh lá; sách Hỏa
  'Thiên Quý': NguHanh.tho,
  'Thai Phụ': NguHanh.kim, // mẫu tô xám; sách Thổ
  'Phong Cáo': NguHanh.tho,
  'Thiên Tài': NguHanh.tho,
  'Thiên Thọ': NguHanh.tho,
  'Long Trì': NguHanh.thuy,
  'Phượng Các': NguHanh.moc, // mẫu tô xanh lá; sách Mộc Kim
  'Cô Thần': NguHanh.tho,
  'Quả Tú': NguHanh.tho,
  'Thiên Không': NguHanh.hoa, // mẫu tô đỏ
  'Thiên Thương': NguHanh.tho,
  'Thiên Sứ': NguHanh.thuy,
  'Thiên Khốc': NguHanh.thuy, // mẫu tô đen; sách Kim
  'Thiên Hư': NguHanh.thuy,
  'Thiên Quan': NguHanh.hoa,
  'Thiên Phúc': NguHanh.tho,
  'Phá Toái': NguHanh.hoa,
  'Thiên Trù': NguHanh.tho,
  'Giải Thần': NguHanh.moc, // mẫu tô xanh lá
  'Thiên Đức': NguHanh.hoa, // mẫu tô đỏ
  'Nguyệt Đức': NguHanh.moc, // mẫu tô xanh lá
  // ── Vòng Bác Sỹ ──────────────────────────────────────────────────
  'Bác Sỹ': NguHanh.thuy,
  'Lực Sĩ': NguHanh.hoa,
  'Thanh Long': NguHanh.thuy,
  'Tiểu Hao': NguHanh.hoa,
  'Tướng Quân': NguHanh.moc,
  'Tấu Thư': NguHanh.kim,
  'Phi Liêm': NguHanh.hoa,
  'Hỷ Thần': NguHanh.hoa,
  'Bệnh Phù': NguHanh.hoa, // mẫu tô đỏ
  'Đại Hao': NguHanh.hoa,
  'Phục Binh': NguHanh.hoa,
  'Quan Phủ': NguHanh.hoa,
  'Quan Phù': NguHanh.hoa, // vòng Thái Tuế, khác dấu với Quan Phủ
  // ── Vòng Thái Tuế ────────────────────────────────────────────────
  'Thái Tuế': NguHanh.hoa,
  'Thiếu Dương': NguHanh.hoa, // mẫu tô đỏ
  'Tang Môn': NguHanh.moc,
  'Thiếu Âm': NguHanh.thuy, // mẫu tô đen
  'Tử Phù': NguHanh.thuy, // mẫu tô đen
  'Tuế Phá': NguHanh.hoa, // mẫu tô đỏ
  'Long Đức': NguHanh.thuy, // mẫu tô đen
  'Bạch Hổ': NguHanh.kim,
  'Phúc Đức': NguHanh.tho, // mẫu tô cam (sao vòng, không phải cung)
  'Điếu Khách': NguHanh.hoa,
  'Trực Phù': NguHanh.kim, // mẫu tô xám
  // ── Sao app tự an ────────────────────────────────────────────────
  'Lưu Hà': NguHanh.thuy,
  'Quốc Ấn': NguHanh.tho,
  'Đường Phù': NguHanh.tho, // mẫu tô cam
  'Thiên Giải': NguHanh.moc, // mẫu tô xanh lá
  'Địa Giải': NguHanh.tho, // mẫu tô cam
  'Thiên Y': NguHanh.hoa, // mẫu tô đỏ; sách Riêu Y Thủy
  'Thiên La': NguHanh.moc, // mẫu tô xanh lá
  'Lưu Niên Văn Tinh': NguHanh.thuy, // mẫu tô đen
  'Đẩu Quân': NguHanh.tho, // mẫu tô cam
  'Hoa Cái': NguHanh.kim,
  'Kiếp Sát': NguHanh.hoa,
  'Địa Võng': NguHanh.tho,
};

/// Sao app hiển thị nhưng chưa rõ hành từ lá mẫu/bảng sách đã đối
/// chiếu — giao diện tô mực đen mặc định. Hiện không còn sao nào:
/// mọi sao hiển thị đều có trong [nguHanhSao] (test ghim điều này).
const Set<String> saoChuaRoHanh = {};

/// Sao phụ trọng yếu in đậm như lá mẫu (tứ hóa, lục cát, sao trọng
/// yếu); tạp diệu/vòng sao còn lại chữ thường.
const Set<String> saoPhuInDam = {
  'Hóa Lộc',
  'Hóa Quyền',
  'Hóa Khoa',
  'Hóa Kỵ',
  'Tả Phù',
  'Hữu Bật',
  'Văn Xương',
  'Văn Khúc',
  'Thiên Khôi',
  'Thiên Việt',
  'Lộc Tồn',
  'Thiên Mã',
  'Hồng Loan',
  'Thiên Hỷ',
  'Thiên Không',
  'Thiên Hình',
  'Địa Không',
  'Địa Kiếp',
  'Hỏa Tinh',
  'Linh Tinh',
};
