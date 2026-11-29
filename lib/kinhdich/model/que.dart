/// Model 64 quẻ Kinh Dịch — ownership duy nhất (phản biện 5a).
library;

class Hao {
  const Hao({required this.n, this.text});

  /// Số hào 1..6 (bottom→top). Dụng hào Càn/Khôn dùng n = 7/8 (phase 2).
  final int n;
  final String? text;
}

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
    required this.luanGiai,
    required this.hao,
  });

  final int kingWen;
  final String ten;
  final String tenHan;
  final String binary; // 6 ký tự '0'/'1' bottom→top (khớp cột hao nhatnguyet)
  final int quaiThuong; // Tiên Thiên số 1..8
  final int quaiHa;
  final String giaiThuong; // placeholder EN Baynes — Task 11 dịch VI
  final String giaiImage; // VI tạm từ nhatnguyet tuong — Task 11 soát
  final String luanGiai; // VI từ tinix — Task 11 soát
  final List<Hao> hao;

  factory Que.fromJson(Map<String, dynamic> j) => Que(
        kingWen: j['kingWen'] as int,
        ten: j['ten'] as String,
        tenHan: j['tenHan'] as String,
        binary: j['binary'] as String,
        quaiThuong: j['quaiThuong'] as int,
        quaiHa: j['quaiHa'] as int,
        giaiThuong: j['giaiThuong'] as String,
        giaiImage: j['giaiImage'] as String,
        luanGiai: j['luanGiai'] as String,
        hao: [
          for (final h in (j['hao'] as List? ?? const []))
            Hao(n: h['n'] as int, text: h['text'] as String?),
        ],
      );
}
