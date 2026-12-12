/// Mẫu chống race dùng chung cho luồng diễn giải AI của 3 module
/// (Kinh Dịch / Tarot / Kỳ Môn) — sửa S12/S13 báo cáo bug 12/12/2026.
///
/// Ba luật:
/// 1. [batDau] đặt cờ đang chạy ĐỒNG BỘ, trước mọi `await` (nạp
///    settings…) — bấm đúp nhanh không lọt qua khe hở trước khi cờ bật,
///    không gọi model 2 lần/tốn quota 2 lần.
/// 2. Mỗi lượt chạy mang một token thế hệ. Dữ liệu đổi giữa chừng
///    (rút lượt mới, trộn lại, đổi bàn) thì trang gọi [voHieuHoa]:
///    kết quả cũ không còn [conHieuLuc] nên không hiện lên dữ liệu mới.
///    Việc lưu vào ĐÚNG bản ghi gốc (theo id đã chụp trước khi gọi)
///    vẫn làm — kết quả đã trả tiền không bị bỏ, cũng không ghi nhầm
///    sang bản ghi của dữ liệu mới.
/// 3. [ketThuc] chỉ tắt cờ của đúng lượt đang chạy; lượt đã bị vô
///    hiệu hóa kết thúc cũng tắt cờ để lượt sau gọi được.
class AiRaceGuard {
  int _theHe = 0;
  int? _dangChay;

  /// Có lượt AI đang chạy không (kể cả lượt đã bị vô hiệu hóa hiển thị).
  bool get dangChay => _dangChay != null;

  /// Bắt đầu một lượt: trả token thế hệ, hoặc null nếu đang có lượt
  /// chạy (nơi gọi phải dừng ngay, không gọi model lần hai).
  int? batDau() {
    if (_dangChay != null) return null;
    return _dangChay = ++_theHe;
  }

  /// Token còn hiệu lực hiển thị không (chưa bị [voHieuHoa] / lượt mới).
  bool conHieuLuc(int token) => token == _theHe;

  /// Dữ liệu nền đã đổi: kết quả của lượt đang chạy không được hiện
  /// lên dữ liệu mới nữa. Cờ đang chạy giữ nguyên tới [ketThuc] để
  /// không mở đường gọi model song song.
  void voHieuHoa() => _theHe++;

  /// Kết thúc lượt [token] (thành công hay lỗi đều gọi, trong finally).
  void ketThuc(int token) {
    if (_dangChay == token) _dangChay = null;
  }
}
