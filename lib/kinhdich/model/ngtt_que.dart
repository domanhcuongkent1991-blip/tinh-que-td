/// Model nội dung Ngô Tất Tố (Kinh Dịch) — 1 quẻ.
///
/// Nguồn: `tools/build_ngtt_data.py` sinh 64 file JSON tại
/// `assets/data/kinh_dich/ngtt/que_01.json .. que_64.json`.
///
/// Quy ước: mọi đoạn giải nghĩa đều nằm trong 1 tầng (`NgttTang`), không
/// đoạn nào bị bỏ. `ten` của tầng tự do: "Trình Di", "Chu Hy", "tiên Nho",
/// tên commentator ("Họ Vương"), hoặc "Chưa rõ".
library;

class NgttTang {
  const NgttTang({required this.ten, this.doan = const []});

  /// Tên tầng giải nghĩa.
  final String ten;

  /// Các đoạn prose thuộc tầng này.
  final List<String> doan;

  factory NgttTang.fromJson(Map<String, dynamic> j) => NgttTang(
        ten: j['ten'] as String? ?? '',
        doan: [
          for (final d in (j['doan'] as List? ?? const [])) d as String,
        ],
      );
}

/// 1 mục có số thứ tự (Thoán truyện N / Văn ngôn N).
class NgttMuc {
  const NgttMuc({
    required this.so,
    required this.dichNghia,
    this.prose = const [],
  });

  /// Số thứ tự trong mục; 0 = nguồn không đánh số.
  final int so;

  /// Lời dịch của mục.
  final String dichNghia;

  /// Các tầng giải nghĩa kèm theo.
  final List<NgttTang> prose;

  factory NgttMuc.fromJson(Map<String, dynamic> j) => NgttMuc(
        so: j['so'] as int? ?? 0,
        dichNghia: j['dichNghia'] as String? ?? '',
        prose: [
          for (final t in (j['prose'] as List? ?? const []))
            NgttTang.fromJson(t as Map<String, dynamic>),
        ],
      );
}

/// 1 đoạn "Dịch nghĩa" + các tầng giải nghĩa kèm theo (Tượng truyện / Tượng hào).
class NgttDoan {
  const NgttDoan({this.dichNghia = '', this.prose = const []});

  final String dichNghia;
  final List<NgttTang> prose;

  factory NgttDoan.fromJson(Map<String, dynamic> j) => NgttDoan(
        dichNghia: j['dichNghia'] as String? ?? '',
        prose: [
          for (final t in (j['prose'] as List? ?? const []))
            NgttTang.fromJson(t as Map<String, dynamic>),
        ],
      );
}

/// 1 hào: lời hào + tượng hào + các tầng giải nghĩa.
class NgttHao {
  const NgttHao({
    required this.n,
    required this.ten,
    required this.dichNghia,
    this.nghia = const [],
    this.tuongHao = const NgttDoan(),
  });

  /// 1..6; 7 = Dụng cửu (quẻ 1); 8 = Dụng lục (quẻ 2).
  final int n;

  /// "Sơ cửu" | "Dụng cửu" | "Dụng lục".
  final String ten;

  /// Lời hào, KHÔNG kèm tiền tố "Hào X:".
  final String dichNghia;

  /// Các tầng giải nghĩa của hào.
  final List<NgttTang> nghia;

  /// Tượng hào kèm theo (rỗng nếu nguồn không có).
  final NgttDoan tuongHao;

  factory NgttHao.fromJson(Map<String, dynamic> j) => NgttHao(
        n: j['n'] as int? ?? 0,
        ten: j['ten'] as String? ?? '',
        dichNghia: j['dichNghia'] as String? ?? '',
        nghia: [
          for (final t in (j['nghia'] as List? ?? const []))
            NgttTang.fromJson(t as Map<String, dynamic>),
        ],
        tuongHao: j['tuongHao'] == null
            ? const NgttDoan()
            : NgttDoan.fromJson(j['tuongHao'] as Map<String, dynamic>),
      );
}

/// Nội dung Ngô Tất Tố của 1 quẻ.
class NgttQue {
  const NgttQue({
    required this.kingWen,
    required this.ten,
    required this.thoanTu,
    this.thoanTuProse = const [],
    this.thoanTruyen = const [],
    this.vanNgon = const [],
    this.tuongTruyen = const NgttDoan(),
    this.giaiNghiaQue = const [],
    this.hao = const [],
  });

  /// Số King Wen 1..64.
  final int kingWen;

  /// Tên quẻ ("Kiền", "Khôn", ...).
  final String ten;

  /// Thoán từ — đã nối cả "Thoán từ (tiếp)".
  final String thoanTu;

  /// Các tầng giải nghĩa của Thoán từ.
  final List<NgttTang> thoanTuProse;

  /// Thoán truyện theo số thứ tự.
  final List<NgttMuc> thoanTruyen;

  /// Văn ngôn theo số thứ tự.
  final List<NgttMuc> vanNgon;

  /// Tượng truyện.
  final NgttDoan tuongTruyen;

  /// Giải nghĩa mở đầu (các tầng).
  final List<NgttTang> giaiNghiaQue;

  /// 6 hào (7 cho quẻ 1, 8 cho quẻ 2).
  final List<NgttHao> hao;

  factory NgttQue.fromJson(Map<String, dynamic> j) => NgttQue(
        kingWen: j['kingWen'] as int? ?? 0,
        ten: j['ten'] as String? ?? '',
        thoanTu: j['thoanTu'] as String? ?? '',
        thoanTuProse: [
          for (final t in (j['thoanTuProse'] as List? ?? const []))
            NgttTang.fromJson(t as Map<String, dynamic>),
        ],
        thoanTruyen: [
          for (final m in (j['thoanTruyen'] as List? ?? const []))
            NgttMuc.fromJson(m as Map<String, dynamic>),
        ],
        vanNgon: [
          for (final m in (j['vanNgon'] as List? ?? const []))
            NgttMuc.fromJson(m as Map<String, dynamic>),
        ],
        tuongTruyen: j['tuongTruyen'] == null
            ? const NgttDoan()
            : NgttDoan.fromJson(j['tuongTruyen'] as Map<String, dynamic>),
        giaiNghiaQue: [
          for (final t in (j['giaiNghiaQue'] as List? ?? const []))
            NgttTang.fromJson(t as Map<String, dynamic>),
        ],
        hao: [
          for (final h in (j['hao'] as List? ?? const []))
            NgttHao.fromJson(h as Map<String, dynamic>),
        ],
      );
}
