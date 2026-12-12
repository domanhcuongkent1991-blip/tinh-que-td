/// Model 64 quẻ Kinh Dịch — ownership duy nhất (phản biện 5a).
library;

class Que {
  const Que({
    required this.kingWen,
    required this.ten,
    required this.tenHan,
    required this.binary,
    required this.quaiThuong,
    required this.quaiHa,
    required this.giaiThuong,
    required this.giaiImage,
  });

  final int kingWen;
  final String ten;
  final String tenHan;
  final String binary; // 6 ký tự '0'/'1' bottom→top (khớp cột hao nhatnguyet)
  final int quaiThuong; // Tiên Thiên số 1..8
  final int quaiHa;
  final String giaiThuong; // giải thuông tiếng Việt
  final String giaiImage; // Dịch nghĩa Tượng truyện (Ngô Tất Tố)

  // Trường chết `hao`/`luanGiai` đã dọn 12/12/2026 (mục nhỏ 3 báo cáo bug):
  // lời hào nằm ở NgttQue.hao, luận giải tổng hợp không có nguồn được phép.
  // fromJson bỏ qua khóa lạ nên JSON cũ còn 2 khóa này vẫn đọc được.
  factory Que.fromJson(Map<String, dynamic> j) => Que(
        kingWen: j['kingWen'] as int,
        ten: j['ten'] as String,
        tenHan: j['tenHan'] as String,
        binary: j['binary'] as String,
        quaiThuong: j['quaiThuong'] as int,
        quaiHa: j['quaiHa'] as int,
        giaiThuong: j['giaiThuong'] as String,
        giaiImage: j['giaiImage'] as String,
      );
}
