import 'tuvi_input.dart';
import 'ten_tieng_viet.dart';

/// Cặp can chi: chỉ số can 0 = Giáp…9 = Quý, chi 0 = Tý…11 = Hợi.
typedef CanChi = ({int can, int chi});

/// Tứ hóa.
enum TuHoa { loc, quyen, khoa, ky }

/// Loại sao trên lá số.
enum LoaiSao { chinhTinh, phuTinh, tapDieu, vong }

/// Một ngôi sao trên lá số.
class TuViSao {
  const TuViSao({
    required this.ten,
    required this.loai,
    this.doSong,
    this.tuHoa = const {},
    this.doSongTuHoa = const {},
  });

  /// Tên tiếng Việt của sao.
  final String ten;

  /// Chính tinh / phụ tinh / tạp diệu / sao vòng.
  final LoaiSao loai;

  /// Độ sáng — chỉ 14 chính tinh có.
  final DoSong? doSong;

  /// Các tứ hóa của sao (thường rỗng).
  final Set<TuHoa> tuHoa;

  /// Độ sáng hiển thị kèm từng tứ hóa của sao (thường rỗng).
  ///
  /// Khác [doSong] của sao gốc ở những ô đã quan sát trên web
  /// tuvivietnam.vn; ô chưa biết tạm bằng [doSong] (sao phụ không có độ
  /// sáng gốc thì không có mục). Xem `QuyTacViet.doSongTuHoaDaBiet`.
  final Map<TuHoa, DoSong> doSongTuHoa;

  Map<String, dynamic> toJson() => {
        'ten': ten,
        'loai': loai.name,
        'doSong': doSong?.name,
        'tuHoa': tuHoa.map((t) => t.name).toList(),
        'doSongTuHoa': {
          for (final e in doSongTuHoa.entries) e.key.name: e.value.name,
        },
      };

  factory TuViSao.fromJson(Map<String, dynamic> json) => TuViSao(
        ten: json['ten'] as String,
        loai: LoaiSao.values.byName(json['loai'] as String),
        doSong: json['doSong'] == null
            ? null
            : DoSong.values.byName(json['doSong'] as String),
        tuHoa: ((json['tuHoa'] as List?) ?? const [])
            .map((e) => TuHoa.values.byName(e as String))
            .toSet(),
        // Bản ghi lịch sử cũ chưa có trường này → rỗng, UI tự lùi về
        // độ sáng sao gốc.
        doSongTuHoa: {
          for (final e
              in ((json['doSongTuHoa'] as Map?) ?? const {}).entries)
            TuHoa.values.byName(e.key as String):
                DoSong.values.byName(e.value as String),
        },
      );
}

/// Một cung trên lá số (12 cung, index = chỉ số chi 0 = Tý…11 = Hợi).
class TuViCung {
  const TuViCung({
    required this.chi,
    required this.chiCung,
    required this.can,
    this.laThan = false,
    this.tuanTrung = false,
    this.trietLo = false,
    this.tuoiBatDauDaiVan,
    this.sao = const [],
    this.saoLuu = const [],
    this.thangTieuVan,
    this.chiTieuHan,
  });

  /// Chỉ số chi của cung (0 = Tý … 11 = Hợi) — cũng là index trong list.
  final int chi;

  /// Số thứ tự của cung chức năng tính từ cung Mệnh (0 = Mệnh).
  final int chiCung;

  /// Thiên can của cung (0 = Giáp…9 = Quý).
  final int can;

  /// Cung Thân.
  final bool laThan;

  /// Cung Tuần.
  final bool tuanTrung;

  /// Cung Triệt.
  final bool trietLo;

  /// Tuổi bắt đầu của đại vận rơi vào cung này.
  final int? tuoiBatDauDaiVan;

  /// Các sao trong cung.
  final List<TuViSao> sao;

  /// Sao lưu năm xem trong cung (tên không kèm tiền tố "L.").
  final List<String> saoLuu;

  /// Tháng tiểu vận (lưu nguyệt hạn) rơi vào cung này, 1–12.
  /// Null ở bản ghi lịch sử cũ chưa có trường này.
  final int? thangTieuVan;

  /// Chi của năm mà tiểu hạn đi vào cung này (0 = Tý … 11 = Hợi) —
  /// chữ chi ở chân ô trái theo tuvivietnam.vn. Chỉ phụ thuộc chi năm
  /// sinh + giới tính, không phụ thuộc năm xem. Null ở bản ghi lịch
  /// sử cũ; UI tính lại từ trụ năm + giới tính khi thiếu.
  final int? chiTieuHan;

  Map<String, dynamic> toJson() => {
        'chi': chi,
        'chiCung': chiCung,
        'can': can,
        'laThan': laThan,
        'tuanTrung': tuanTrung,
        'trietLo': trietLo,
        'tuoiBatDauDaiVan': tuoiBatDauDaiVan,
        'sao': sao.map((s) => s.toJson()).toList(),
        'saoLuu': saoLuu,
        'thangTieuVan': thangTieuVan,
        'chiTieuHan': chiTieuHan,
      };

  factory TuViCung.fromJson(Map<String, dynamic> json) => TuViCung(
        chi: json['chi'] as int,
        chiCung: json['chiCung'] as int,
        can: json['can'] as int,
        laThan: json['laThan'] as bool? ?? false,
        tuanTrung: json['tuanTrung'] as bool? ?? false,
        trietLo: json['trietLo'] as bool? ?? false,
        tuoiBatDauDaiVan: json['tuoiBatDauDaiVan'] as int?,
        sao: ((json['sao'] as List?) ?? const [])
            .map((e) => TuViSao.fromJson(e as Map<String, dynamic>))
            .toList(),
        saoLuu: ((json['saoLuu'] as List?) ?? const [])
            .map((e) => e as String)
            .toList(),
        thangTieuVan: json['thangTieuVan'] as int?,
        chiTieuHan: json['chiTieuHan'] as int?,
      );
}

/// Một chặng đại vận.
class DaiVan {
  const DaiVan({
    required this.chi,
    required this.tuoiBatDau,
    required this.tuoiKetThuc,
  });

  /// Chỉ số chi của chặng (0 = Tý…11 = Hợi).
  final int chi;

  /// Tuổi bắt đầu chặng.
  final int tuoiBatDau;

  /// Tuổi kết thúc chặng.
  final int tuoiKetThuc;

  Map<String, dynamic> toJson() => {
        'chi': chi,
        'tuoiBatDau': tuoiBatDau,
        'tuoiKetThuc': tuoiKetThuc,
      };

  factory DaiVan.fromJson(Map<String, dynamic> json) => DaiVan(
        chi: json['chi'] as int,
        tuoiBatDau: json['tuoiBatDau'] as int,
        tuoiKetThuc: json['tuoiKetThuc'] as int,
      );
}

/// Lá số Tử Vi đã lập xong — model mà UI chỉ được dùng.
class TuViChart {
  const TuViChart({
    required this.input,
    required this.ngayAm,
    required this.thangAm,
    required this.namAm,
    required this.thangNhuanAm,
    required this.duongNam,
    required this.cuc,
    required this.tenCuc,
    required this.napAmBanMenh,
    required this.chuMenh,
    required this.chuThan,
    required this.cungMenh,
    required this.cungThan,
    required this.namXem,
    required this.tuoi,
    required this.truNam,
    required this.truThang,
    required this.truNgay,
    required this.truGio,
    required this.cung,
    required this.daiVan,
    required this.daiVanHienTai,
    required this.tuHoaLuu,
  });

  /// Input đã dùng để lập lá.
  final TuViInput input;

  /// Ngày âm lịch.
  final int ngayAm;

  /// Tháng âm lịch.
  final int thangAm;

  /// Năm âm lịch.
  final int namAm;

  /// Tháng âm lịch có nhuận không.
  final bool thangNhuanAm;

  /// Năm dương hay âm (theo can năm).
  final bool duongNam;

  /// Số cục 2…6.
  final int cuc;

  /// Tên cục, ví dụ "Thủy Nhị Cục".
  final String tenCuc;

  /// Mệnh thuộc nạp âm nào, ví dụ "Tích Lịch Hỏa".
  final String napAmBanMenh;

  /// Chủ Mệnh (sao chủ của cung Mệnh).
  final String chuMenh;

  /// Chủ Thân (sao chủ của cung Thân).
  final String chuThan;

  /// Chỉ số chi của cung Mệnh.
  final int cungMenh;

  /// Chỉ số chi của cung Thân.
  final int cungThan;

  /// Năm xem lá số.
  final int namXem;

  /// Tuổi theo lịch Việt (năm xem − năm sinh âm + 1).
  final int tuoi;

  /// Bốn trụ.
  final CanChi truNam;
  final CanChi truThang;
  final CanChi truNgay;
  final CanChi truGio;

  /// 12 cung, index = chỉ số chi.
  final List<TuViCung> cung;

  /// 12 chặng đại vận.
  final List<DaiVan> daiVan;

  /// Chặng đại vận đang xem (null nếu tuổi không rơi vào chặng nào).
  final DaiVan? daiVanHienTai;

  /// Tứ hóa lưu năm (rỗng khi [namXem] == năm sinh).
  final Map<String, TuHoa> tuHoaLuu;

  Map<String, dynamic> toJson() => {
        'input': input.toJson(),
        'ngayAm': ngayAm,
        'thangAm': thangAm,
        'namAm': namAm,
        'thangNhuanAm': thangNhuanAm,
        'duongNam': duongNam,
        'cuc': cuc,
        'tenCuc': tenCuc,
        'napAmBanMenh': napAmBanMenh,
        'chuMenh': chuMenh,
        'chuThan': chuThan,
        'cungMenh': cungMenh,
        'cungThan': cungThan,
        'namXem': namXem,
        'tuoi': tuoi,
        'truNam': {'can': truNam.can, 'chi': truNam.chi},
        'truThang': {'can': truThang.can, 'chi': truThang.chi},
        'truNgay': {'can': truNgay.can, 'chi': truNgay.chi},
        'truGio': {'can': truGio.can, 'chi': truGio.chi},
        'cung': cung.map((c) => c.toJson()).toList(),
        'daiVan': daiVan.map((d) => d.toJson()).toList(),
        'daiVanHienTai':
            daiVanHienTai?.toJson(),
        'tuHoaLuu': tuHoaLuu.map((k, v) => MapEntry(k, v.name)),
      };

  factory TuViChart.fromJson(Map<String, dynamic> json) {
    CanChi canChi(String k) => (
          can: (json[k] as Map<String, dynamic>)['can'] as int,
          chi: (json[k] as Map<String, dynamic>)['chi'] as int,
        );
    return TuViChart(
      input: TuViInput.fromJson(json['input'] as Map<String, dynamic>),
      ngayAm: json['ngayAm'] as int,
      thangAm: json['thangAm'] as int,
      namAm: json['namAm'] as int,
      thangNhuanAm: json['thangNhuanAm'] as bool,
      duongNam: json['duongNam'] as bool,
      cuc: json['cuc'] as int,
      tenCuc: json['tenCuc'] as String,
      napAmBanMenh: json['napAmBanMenh'] as String,
      chuMenh: json['chuMenh'] as String,
      chuThan: json['chuThan'] as String,
      cungMenh: json['cungMenh'] as int,
      cungThan: json['cungThan'] as int,
      namXem: json['namXem'] as int,
      tuoi: json['tuoi'] as int,
      truNam: canChi('truNam'),
      truThang: canChi('truThang'),
      truNgay: canChi('truNgay'),
      truGio: canChi('truGio'),
      cung: (json['cung'] as List)
          .map((e) => TuViCung.fromJson(e as Map<String, dynamic>))
          .toList(),
      daiVan: (json['daiVan'] as List)
          .map((e) => DaiVan.fromJson(e as Map<String, dynamic>))
          .toList(),
      daiVanHienTai: json['daiVanHienTai'] == null
          ? null
          : DaiVan.fromJson(json['daiVanHienTai'] as Map<String, dynamic>),
      tuHoaLuu: (json['tuHoaLuu'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, TuHoa.values.byName(v as String))),
    );
  }
}
