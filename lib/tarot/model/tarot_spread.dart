/// Trải bài Tarot có vị trí — định nghĩa đóng băng trong code.
///
/// Nguồn quy ước: `docs/nghien-cuu/tarot.md` mục 3 và
/// `docs/nghien-cuu/trai-bai-tarot.md`. Vị trí được gán TRƯỚC khi rút:
/// lá thứ i rút ra thuộc vị trí thứ i, không gán nghĩa hậu nghiệm.
/// Đổi tên/thứ tự vị trí của một trải đã phát hành sẽ làm sai lịch sử
/// đã lưu theo `spreadId + positionIndex` — muốn đổi thì tạo id mới.
library;

/// Một vị trí trong trải bài.
class ViTriTraiBai {
  const ViTriTraiBai({required this.ten, required this.yNghia});

  /// Tên vị trí, ví dụ `Tình huống`.
  final String ten;

  /// Câu hỏi vị trí này trả lời — hiển thị kèm nghĩa lá.
  final String yNghia;
}

/// Một cách trải bài: số lá = số vị trí.
class TraiBai {
  const TraiBai({
    required this.id,
    required this.ten,
    required this.moTa,
    required this.viTri,
  });

  /// Định danh ổn định để lưu lịch sử, ví dụ `celtic_cross`.
  final String id;

  /// Tên hiển thị thường dùng, ví dụ `Thập tự Celtic`.
  final String ten;

  /// Tên đầy đủ cho lần nhắc đầu trong màn chọn trải bài.
  /// Thập tự Celtic kèm tên Anh gốc trong ngoặc; các trải khác
  /// trùng [ten]. Sau lần đầu, giao diện dùng [ten].
  String get tenDayDu =>
      id == 'celtic_cross' ? 'Thập tự Celtic (Celtic Cross)' : ten;

  /// Mô tả ngắn: trải này hợp với việc gì.
  final String moTa;
  final List<ViTriTraiBai> viTri;

  int get soLa => viTri.length;
}

/// Bộ trải bài cốt lõi của app (ngoài rút tự do 1–10 lá không vị trí).
const List<TraiBai> kCacTraiBai = [
  TraiBai(
    id: 'mot_la',
    ten: 'Một lá',
    moTa: 'Một lá cho chủ đề/lời nhắc của hôm nay hoặc một câu hỏi gọn.',
    viTri: [
      ViTriTraiBai(
        ten: 'Chủ đề',
        yNghia: 'Điều cốt lõi cần chú ý lúc này là gì?',
      ),
    ],
  ),
  TraiBai(
    id: 'ba_la_hanh_dong',
    ten: 'Ba lá hành động',
    moTa: 'Cho một quyết định cụ thể: tình huống, trở ngại, lời khuyên.',
    viTri: [
      ViTriTraiBai(ten: 'Tình huống', yNghia: 'Việc đang diễn ra thế nào?'),
      ViTriTraiBai(
        ten: 'Trở ngại',
        yNghia: 'Điều gì đang cản hoặc làm khó việc này?',
      ),
      ViTriTraiBai(ten: 'Lời khuyên', yNghia: 'Hướng xử lý nào đáng cân nhắc?'),
    ],
  ),
  TraiBai(
    id: 'ba_la_thoi_gian',
    ten: 'Ba lá thời gian',
    moTa:
        'Nhìn một việc theo dòng thời gian; lá cuối là hướng sắp tới '
        'nếu giữ nguyên đà, không phải tương lai cố định.',
    viTri: [
      ViTriTraiBai(
        ten: 'Quá khứ',
        yNghia: 'Điều gì đã qua nhưng còn ảnh hưởng?',
      ),
      ViTriTraiBai(ten: 'Hiện tại', yNghia: 'Điều cốt lõi đang diễn ra là gì?'),
      ViTriTraiBai(
        ten: 'Hướng sắp tới',
        yNghia: 'Nếu giữ nguyên đà, việc có xu hướng đi tới đâu?',
      ),
    ],
  ),
  TraiBai(
    id: 'celtic_cross',
    ten: 'Thập tự Celtic',
    moTa:
        'Trải lớn 10 lá cho việc phức tạp, nhiều lớp, '
        'đọc theo thứ tự vị trí cố định.',
    viTri: [
      ViTriTraiBai(ten: 'Hiện tại', yNghia: 'Điều cốt lõi đang diễn ra là gì?'),
      ViTriTraiBai(
        ten: 'Điều cản',
        yNghia: 'Điều gì đối nghịch hoặc làm phức tạp điều cốt lõi?',
      ),
      ViTriTraiBai(
        ten: 'Gốc rễ',
        yNghia: 'Nguyên nhân sâu, thói quen cũ hoặc nền tảng ẩn là gì?',
      ),
      ViTriTraiBai(
        ten: 'Quá khứ gần',
        yNghia: 'Điều gì vừa qua nhưng còn ảnh hưởng?',
      ),
      ViTriTraiBai(
        ten: 'Mục tiêu',
        yNghia: 'Điều đang ý thức hướng tới hoặc khả năng tốt nhất là gì?',
      ),
      ViTriTraiBai(
        ten: 'Tương lai gần',
        yNghia: 'Điều gì sắp bước vào trong giai đoạn tới?',
      ),
      ViTriTraiBai(
        ten: 'Bản thân',
        yNghia: 'Người hỏi đang đứng ở đâu và tự nhìn mình thế nào?',
      ),
      ViTriTraiBai(
        ten: 'Môi trường',
        yNghia: 'Người khác và hoàn cảnh bên ngoài tác động ra sao?',
      ),
      ViTriTraiBai(
        ten: 'Hy vọng và nỗi sợ',
        yNghia: 'Điều vừa mong vừa sợ là gì?',
      ),
      ViTriTraiBai(
        ten: 'Kết quả hướng tới',
        yNghia: 'Nếu giữ nguyên đà hiện tại, việc có xu hướng đi tới đâu?',
      ),
    ],
  ),
];

/// Tra trải bài theo [id]; null nếu không có (ví dụ rút tự do).
TraiBai? traiBaiTheoId(String? id) {
  if (id == null) return null;
  for (final t in kCacTraiBai) {
    if (t.id == id) return t;
  }
  return null;
}
