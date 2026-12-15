import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/ai/ai_race_guard.dart';
import '../../core/ai/ai_service.dart';
import '../ai/tuvi_ai_an_toan.dart';
import '../ai/tuvi_ai_kiem.dart';
import '../ai/tuvi_ai_luan_giai.dart';
import '../model/ten_tieng_viet.dart';

/// Làn 3 mức A — AI diễn đạt luận sâu năm/tháng + validator
/// (thiết kế luận văn chương phase 1, mục 5–6, 15/12/2026).
///
/// Phân vai đóng băng: engine/offline là nguồn sự thật duy nhất
/// (dàn ý nhận định `ND-<lớp>-<số>` do làn engine/offline cấp);
/// AI BYOK chỉ DIỄN ĐẠT lớp 2 + tháng nổi bật, không gộp/tách/
/// thêm nhận định, không tự kiểm mình. Mọi bản AI qua validator
/// cấu trúc ở đây; hỏng/thiếu tối thiểu/hủy/lỗi provider thì
/// rơi về bản offline (nơi gọi hiện bản offline, file này không
/// chứa UI và không tính vận hạn/tháng).
///
/// Trần đóng băng mục 6: tối đa 4 request HTTP thật gồm thử lại
/// và đường lui tham số của [AiService] (2 chính tuần tự: lớp 2,
/// rồi tháng nổi bật gộp; mỗi chính thử lại tối đa 1 lần chỉ cho
/// nhận định hỏng), token vào tổng 10.000 (ước tính hiệu chuẩn
/// B0 trước khi gửi + usage thật provider báo nếu có; trần cũ
/// 6.000 đã đo vượt thật 13/13 bài), token ra tổng 6.000 (tổng
/// `maxTokens` mọi request), body phản hồi 64KB/request kiểm
/// trước parse. Lớp 1 và tháng thường không bao giờ vào payload.
///
/// Giới hạn kiểm tự động (ghi thẳng như mục 2.1/5): chặn mức
/// cấu trúc — mã lạ/thiếu/thừa/đổi thứ tự/gộp tách, mã căn cứ
/// thiếu bất kỳ mã bắt buộc nào, trường quan hệ cấu trúc
/// thiếu/thừa/khác bảng engine, ghép sao–cung/hóa/lớp trong
/// câu văn ngoài bảng quan hệ của nhận định, quá trần chữ/câu,
/// cụm phán chắc/khuyên trong danh sách đóng băng, gợi ý ngoài
/// danh sách đóng băng, sao/cung lạ trong câu chuyển mạch,
/// khuôn mở tháng quá 2 lần/bài ở văn offline. Sai nghĩa diễn
/// đạt vòng vo không nêu tên sao/cung/hóa/lớp, chọn căn cứ một
/// phía, khuyên khéo bằng diễn đạt khác danh sách: KHÔNG tuyên
/// bố chặn được, giao rubric chuyên gia như thiết kế.

/// Loại nhận định trong dàn ý khóa (mục 5).
enum LoaiNhanDinhLuanSau {
  suKien,
  khuynhHuong,
  dieuKienDoiChieu,
  goiYNguyenTac,
  chuyenMach,
}

/// Phía của nhận định (mục 5).
enum PhiaNhanDinhLuanSau { thuan, vuong, trungTinh }

/// Một gợi ý nguyên tắc trong danh sách đóng băng mục 6.
/// AI phải trả nguyên văn [noiDung] cho nhận định gợi ý; diễn
/// đạt lại khác chữ bị validator loại (chặn gợi ý ngoài danh
/// sách núp bóng diễn đạt lại).
class GoiYDongBang {
  const GoiYDongBang(this.ma, this.noiDung);

  final String ma;
  final String noiDung;
}

/// Danh sách gợi ý đóng băng (mục 6): nguyên tắc chung, không
/// gắn lĩnh vực cụ thể. Ngoài danh sách này đều bị loại ở dàn ý
/// (mã lạ) hoặc ở validator văn (nguyên văn không khớp/cụm cấm).
abstract final class GoiYLuanSau {
  static const List<GoiYDongBang> danhSach = [
    GoiYDongBang('GY-01', 'Chừa khoảng đệm khi sắp xếp việc quan trọng.'),
    GoiYDongBang('GY-02', 'Đọc kỹ điều khoản trước khi cam kết.'),
    GoiYDongBang('GY-03', 'Trao đổi sớm khi có khúc mắc.'),
    GoiYDongBang('GY-04', 'Giữ nhịp sinh hoạt đều.'),
    GoiYDongBang('GY-05', 'Ghi lại quyết định lớn để xem lại sau.'),
  ];

  static GoiYDongBang? theoMa(String? ma) {
    for (final g in danhSach) {
      if (g.ma == ma) return g;
    }
    return null;
  }
}

/// Một quan hệ cấu trúc engine cấp cho nhận định (thiết kế
/// ai-luan-sau mục 2.1, bắt buộc từ mức A): chủ thể–quan hệ–
/// đối tượng + lớp thời gian, vd Thái Âm–mang–Lưu Hóa Kỵ,
/// Lưu Hóa Kỵ–đóng tại–Mệnh, Tiểu hạn–tại–Quan Lộc. AI phải
/// trả lại nguyên văn tập quan hệ bắt buộc trong trường
/// `quanHeCauTruc` và câu văn không được ghép sao/cung/hóa/lớp
/// ngoài bảng này (validator kiểm cả trường lẫn câu văn).
class QuanHeCauTruc {
  const QuanHeCauTruc(
    this.chuThe,
    this.quanHe,
    this.doiTuong,
    this.lopThoiGian,
  );

  final String chuThe;
  final String quanHe;
  final String doiTuong;

  /// `dai-han` | `nam-xem` | `thang-am`.
  final String lopThoiGian;

  List<String> get mang => [chuThe, quanHe, doiTuong, lopThoiGian];
  String get khoa => mang.join('|');

  @override
  bool operator ==(Object other) =>
      other is QuanHeCauTruc && other.khoa == khoa;

  @override
  int get hashCode => khoa.hashCode;
}

/// Một nhận định trong dàn ý khóa do engine/offline cấp.
///
/// [ma] dạng `ND-NAM-03` (lớp 2) hoặc `ND-T06-01` (tháng nổi
/// bật; tháng nhuận `ND-T06N-01`). [maCanCu] tối đa 4 mã căn cứ
/// engine cấp (DV/LN/TH/SL_*/LH_*/NGUYET_*/TRUNG_*…); nhận định
/// thường/chuyển mạch bắt buộc có mã, gợi ý nguyên tắc có thể
/// không mã nhưng bắt buộc [maMe] + [maGoiY] trong danh sách
/// đóng băng. Chuyển mạch gắn mã căn cứ của nhận định kề trước
/// ([maCanCu] là tập con của nhận định ngay trước trong cùng
/// nhóm) và [duKien] khai sao/cung được phép nhắc. [anDu] đánh
/// dấu nhận định chứa ẩn dụ của bài (toàn bài tối đa một).
/// [duKien] là dữ kiện cấu trúc engine tính, chỉ khóa trong
/// allowlist payload — tên/ngày giờ sinh/giới/bối cảnh tự khai/
/// kho diễn giải CC BY-NC bị chặn trước khi gửi.
class NhanDinhDanYLuanSau {
  const NhanDinhDanYLuanSau({
    required this.ma,
    required this.loai,
    required this.phia,
    this.maCanCu = const [],
    this.duKien = const {},
    this.maMe,
    this.maGoiY,
    this.quanHeBatBuoc = const [],
    this.anDu = false,
    this.tranChu = TranLuanSau.tranChuMoiNhanDinh,
  });

  final String ma;
  final LoaiNhanDinhLuanSau loai;
  final PhiaNhanDinhLuanSau phia;
  final List<String> maCanCu;
  final Map<String, Object?> duKien;

  /// Mã nhận định mẹ sinh ra gợi ý (chỉ loại gợi ý nguyên tắc).
  final String? maMe;

  /// Mã gợi ý đóng băng `GY-…` (chỉ loại gợi ý nguyên tắc).
  final String? maGoiY;

  /// Quan hệ cấu trúc bắt buộc của nhận định (mục 2.1): AI
  /// trả thiếu/thừa/khác bất kỳ quan hệ nào là hỏng. Gợi ý
  /// nguyên tắc để rỗng.
  final List<QuanHeCauTruc> quanHeBatBuoc;

  /// Nhận định này là ẩn dụ duy nhất được phép của toàn bài.
  final bool anDu;

  /// Trần chữ (từ) của nhận định, tối đa 100 theo mục 5.
  final int tranChu;
}

/// Dàn ý khóa một bài năm: lớp 2 (10–14 nhận định) + tháng nổi
/// bật (tối đa 4 tháng, mỗi tháng 3–4 nhận định; năm ít điểm
/// nhấn có thể ít/không tháng nổi bật). Lớp 1/tháng thường
/// offline không nằm trong dàn ý này và không gửi AI.
class DanYLuanSau {
  const DanYLuanSau({
    required this.namXem,
    required this.quyUocPhai,
    required this.lop2,
    this.thangNoiBat = const {},
  });

  /// Năm xem (dữ kiện được phép gửi, mục 6).
  final int namXem;

  /// Quy ước phái ngắn, vd `Lưu nguyệt: Tân Biên cách 1`.
  final String quyUocPhai;

  /// Nhận định lớp 2, mã `ND-NAM-…`, đúng thứ tự bài.
  final List<NhanDinhDanYLuanSau> lop2;

  /// Tháng nổi bật: khóa `T06`/`T06N` → nhận định `ND-T06-…`
  /// đúng thứ tự. Thứ tự tháng trong bài là thứ tự khóa chèn
  /// vào (nơi gọi xếp theo tháng tăng dần).
  final Map<String, List<NhanDinhDanYLuanSau>> thangNoiBat;

  /// Mọi nhận định tháng nổi bật gộp theo thứ tự tháng — đúng
  /// một request chính thứ hai cho cả nhóm này (mục 6).
  List<NhanDinhDanYLuanSau> get thangGop => [
    for (final muc in thangNoiBat.values) ...muc,
  ];
}

/// Trần mục 5–6, sửa 15/12/2026 sau đo B0 (không nới lặng lẽ):
/// usage thật mercury-3 hai request chính 6.645–7.369 token vào
/// trên 13/13 bài, vượt trần cũ 6.000 nên AI bị bỏ rơi offline
/// toàn bài; ước tính ký tự/3 thấp hơn thật khoảng 35%. Trần
/// vào nâng 6.000 → 10.000 (hai chính thật tối đa đo được
/// 7.369; chỗ thử lại còn lại theo cổng ước tính khoảng
/// 1.800–2.300 token, lá lớn thử lại phần thứ hai có thể bị
/// trần chặn và mục hỏng bị loại, phần đạt tối thiểu vẫn giữ),
/// trần ra giữ 6.000,
/// tổng tối đa 16.000 token/lần bấm công bố trước khi bấm.
/// Đổi số tiếp là đổi thiết kế, không tự nới trong code.
abstract final class TranLuanSau {
  static const int soRequestToiDa = 4;
  static const int tokenVaoToiDa = 10000;
  static const int tokenRaToiDa = 6000;
  static const int tranBytePhanHoi = 64 * 1024;
  static const int tranChuMoiNhanDinh = 100;
  static const int tranCauMoiNhanDinh = 3;
  static const int tranMaCanCuMoiNhanDinh = 4;
  static const int lop2ToiThieu = 10;
  static const int lop2ToiDa = 14;
  static const int thangNoiBatToiDa = 4;
  static const int nhanDinhMoiThangToiThieu = 3;
  static const int nhanDinhMoiThangToiDa = 4;

  /// Nhận định đạt tối thiểu để giữ phần AI của một nhóm sau
  /// khi loại mục hỏng (mục 5: thiếu tối thiểu thì rơi offline
  /// cho nhóm đó). Số này là quyết của làn 3 chờ Manager xác
  /// nhận cùng mẫu bài: lớp 2 giữ từ 8, mỗi tháng nổi bật giữ
  /// từ 2; gợi ý mồ côi không tính vào tối thiểu.
  static const int lop2DatToiThieu = 8;
  static const int thangDatToiThieu = 2;

  /// Phân bổ trần token ra: mỗi request chính tối đa 2.400,
  /// phần còn lại cho hai lượt thử lại nhận định hỏng; tổng
  /// `maxTokens` mọi request không vượt [tokenRaToiDa].
  static const int tokenRaMoiRequestChinh = 2400;
}

/// Một nhận định AI đã qua validator, giữ đúng mã/thứ tự dàn ý.
class NhanDinhAiLuanSau {
  const NhanDinhAiLuanSau({
    required this.ma,
    required this.maCanCu,
    required this.noiDung,
    this.quanHeCauTruc = const [],
  });

  final String ma;

  /// Mã căn cứ AI trích: phải phủ đủ mọi mã bắt buộc của dàn
  /// ý và không mã lạ (validator kiểm, mục 2.1).
  final List<String> maCanCu;
  final String noiDung;

  /// Quan hệ cấu trúc AI khai, phải khớp nguyên tập bắt buộc
  /// của dàn ý (validator kiểm, mục 2.1).
  final List<QuanHeCauTruc> quanHeCauTruc;
}

/// Kết cục một lượt diễn đạt AI. [dungOffline] true nghĩa là
/// nơi gọi hiện bản offline cho phần tương ứng (toàn bài khi
/// [lop2] và [thangNoiBat] đều rỗng). Không bao giờ ném lỗi
/// provider ra UI: hỏng là rơi offline kèm [lyDo] nội bộ để
/// ghi nhật ký metadata (không chứa prompt/khóa/nội dung thô).
class KetQuaAiLuanSau {
  const KetQuaAiLuanSau({
    required this.lop2,
    required this.thangNoiBat,
    required this.soRequestDaGui,
    required this.tokenVaoUocTinh,
    required this.tokenRaDaCap,
    this.tokenVaoThat,
    this.tokenRaThat,
    this.lyDo,
    this.daHuy = false,
  });

  /// Nhận định lớp 2 đạt kiểm, đúng thứ tự dàn ý (có thể thiếu
  /// mục hỏng đã loại nhưng vẫn đủ tối thiểu; rỗng = offline).
  final List<NhanDinhAiLuanSau> lop2;

  /// Nhận định tháng nổi bật đạt kiểm theo khóa tháng; tháng
  /// thiếu tối thiểu bị bỏ khỏi map (tháng đó hiện offline).
  final Map<String, List<NhanDinhAiLuanSau>> thangNoiBat;

  /// Số request HTTP thật đã trừ ngân sách (gồm thử lại/đường
  /// lui trong AiService khi dùng adapter chuẩn).
  final int soRequestDaGui;

  /// Tổng token vào ước tính của các request đã gửi.
  final int tokenVaoUocTinh;

  /// Tổng trần token ra đã cấp (`maxTokens`) cho các request.
  final int tokenRaDaCap;

  /// Usage thật provider báo cộng dồn (null nếu không báo).
  final int? tokenVaoThat;
  final int? tokenRaThat;

  /// Lý do rơi offline/thiếu phần, dạng mã ngắn nội bộ.
  final String? lyDo;
  final bool daHuy;

  bool get dungOfflineToanBai => lop2.isEmpty && thangNoiBat.isEmpty;
}

/// Ước tính chi phí hiện trước khi bấm (mục 6): tối đa 4
/// request, tối đa 16.000 token vào+ra (10.000 vào + 6.000 ra,
/// sửa sau đo B0); tiền thật theo giá nhà
/// cung cấp của người dùng nên chỉ tính khi nơi gọi cấp giá.
class UocTinhChiPhiLuanSau {
  const UocTinhChiPhiLuanSau({
    required this.tokenVaoUocTinhHaiRequestChinh,
    this.giaVaoMoiNghinToken,
    this.giaRaMoiNghinToken,
    this.donViTien = '',
  });

  final int tokenVaoUocTinhHaiRequestChinh;
  final double? giaVaoMoiNghinToken;
  final double? giaRaMoiNghinToken;
  final String donViTien;

  int get soRequestToiDa => TranLuanSau.soRequestToiDa;
  int get tokenVaoToiDa => TranLuanSau.tokenVaoToiDa;
  int get tokenRaToiDa => TranLuanSau.tokenRaToiDa;

  /// Chi phí tối đa theo trần token, null khi chưa biết giá.
  double? get chiPhiToiDa {
    final vao = giaVaoMoiNghinToken;
    final ra = giaRaMoiNghinToken;
    if (vao == null || ra == null) return null;
    return tokenVaoToiDa / 1000 * vao + tokenRaToiDa / 1000 * ra;
  }

  String get vanBanHienThi {
    final tien = chiPhiToiDa;
    return 'AI chỉ diễn đạt phần luận tổng năm và tháng nổi bật: '
        'tối đa $soRequestToiDa yêu cầu tới nhà cung cấp (2 yêu '
        'cầu chính, thử lại tối đa 1 lần mỗi phần chỉ cho nhận '
        'định chưa đạt kiểm), tối đa $tokenVaoToiDa token gửi đi '
        'và $tokenRaToiDa token trả lời cho một lần bấm theo '
        'ước tính của ứng dụng '
        '(ước tính gửi đi của 2 yêu cầu chính khoảng '
        '$tokenVaoUocTinhHaiRequestChinh token; số thật do nhà '
        'cung cấp tính). '
        '${tien == null ? 'Chi phí theo giá nhà cung cấp của bạn, tính vào khóa API của bạn, kể cả yêu cầu thử lại. ' : 'Chi phí tối đa ước tính khoảng ${tien.toStringAsFixed(4)} $donViTien theo giá bạn nhập. '}'
        'Bấm hủy sẽ chặn mọi yêu cầu chưa gửi; yêu cầu đã gửi '
        'có thể vẫn bị tính phí.';
  }
}

/// Một request diễn đạt gửi qua hàm chat tiêm vào (test mock
/// không gọi provider thật). Adapter chuẩn
/// [TuViLuanSauAiService.chatTuAiService] bọc [AiService] với
/// temperature 0.3 + `reasoning_effort: instant` + đường lui
/// tham số sẵn có (mercury-3, MT-03 lớp 2), ngân sách request
/// dùng chung và trần body 64KB.
class YeuCauAiLuanSau {
  const YeuCauAiLuanSau({
    required this.messages,
    required this.maxTokens,
    required this.tranRequest,
    required this.daHuy,
  });

  final List<Map<String, String>> messages;

  /// Trần token ra của riêng request này (tổng mọi request
  /// không vượt 6.000).
  final int maxTokens;

  /// Ngân sách 4 request HTTP thật dùng chung cả lượt.
  final AiTranRequest tranRequest;
  final bool Function() daHuy;
}

/// Phản hồi thô một request + usage thật nếu provider báo.
class PhanHoiAiLuanSau {
  const PhanHoiAiLuanSau(this.noiDung, {this.tokenVao, this.tokenRa});

  final String noiDung;
  final int? tokenVao;
  final int? tokenRa;
}

typedef ChatAiLuanSauFn = Future<PhanHoiAiLuanSau> Function(
  YeuCauAiLuanSau yeuCau,
);

/// Kiểm dàn ý + dựng payload allowlist + prompt diễn đạt.
///
/// Payload chỉ chứa trường mục 6 cho phép: mã nhận định +
/// loại/phía, mã căn cứ, dữ kiện cấu trúc engine (cung/sao/hóa/
/// quan hệ trùng-xung-tam phương/lớp thời gian/tháng âm/năm
/// xem), quy ước phái, trần độ dài, danh sách gợi ý đóng băng,
/// yêu cầu ngôn ngữ/giọng. Trường lạ bị chặn TRƯỚC khi gửi như
/// test mã lạ; cấm tên, ngày giờ sinh gốc, nơi sinh, giới tính,
/// bối cảnh tự khai, kho diễn giải CC BY-NC, khóa API.
abstract final class DanYLuanSauKiem {
  static final RegExp _maNhanDinhRe = RegExp(
    r'^ND-(NAM|T(?:0[1-9]|1[0-2])N?)-(\d{2})$',
  );
  static final RegExp _khoaThangRe = RegExp(r'^T(?:0[1-9]|1[0-2])N?$');
  static final RegExp _maCanCuRe = RegExp(r'^[A-Za-z][A-Za-z0-9_]{0,23}$');

  /// Khóa `duKien` được phép gửi (allowlist mục 6).
  static const Set<String> khoaDuKienChoPhep = {
    'cung',
    'sao',
    'hoa',
    'quanHe',
    'lopThoiGian',
    'thangAm',
    'doSang',
    'canChi',
    'nhanThang',
    'phuongDien',
    'trangThai',
  };

  /// Khóa cấm tuyệt đối trong payload/duKien, so sau chuẩn hóa
  /// (bỏ dấu, bỏ `_`/khoảng trắng, hạ chữ thường).
  static const Set<String> khoaCam = {
    'ten',
    'hoten',
    'ngaysinh',
    'giosinh',
    'namsinh',
    'thangsinh',
    'noisinh',
    'gioitinh',
    'boicanh',
    'tukhai',
    'cauhoi',
    'diengiai',
    'khodiengiai',
    'ccbync',
    'khoaapi',
    'apikey',
    'matkhau',
    'sodienthoai',
    'diachi',
  };

  static String _chuanKhoa(String k) =>
      chuanHoa(k).replaceAll(RegExp(r'[^a-z0-9]'), '');

  /// Kiểm dàn ý khóa; trả danh sách lỗi mã ngắn (rỗng = đạt).
  /// Dàn ý hỏng thì không gọi AI, rơi offline toàn bài.
  static List<String> kiemDanY(DanYLuanSau danY) {
    final loi = <String>[];
    if (danY.namXem < 1900 || danY.namXem > 2200) loi.add('nam-xem');
    if (danY.quyUocPhai.trim().isEmpty || danY.quyUocPhai.length > 80) {
      loi.add('quy-uoc-phai');
    }
    if (danY.lop2.length < TranLuanSau.lop2ToiThieu ||
        danY.lop2.length > TranLuanSau.lop2ToiDa) {
      loi.add('lop2-so-nhan-dinh');
    }
    if (danY.thangNoiBat.length > TranLuanSau.thangNoiBatToiDa) {
      loi.add('thang-noi-bat-qua-4');
    }
    var soAnDu = 0;
    void kiemNhom(List<NhanDinhDanYLuanSau> nhom, String lopMa, bool laThang) {
      final daThay = <String>{};
      for (var i = 0; i < nhom.length; i++) {
        final nd = nhom[i];
        final khop = _maNhanDinhRe.firstMatch(nd.ma);
        if (khop == null || khop.group(1) != lopMa) {
          loi.add('ma-nhan-dinh:${nd.ma}');
        }
        if (!daThay.add(nd.ma)) loi.add('ma-trung:${nd.ma}');
        if (nd.anDu) soAnDu++;
        if (nd.tranChu <= 0 || nd.tranChu > TranLuanSau.tranChuMoiNhanDinh) {
          loi.add('tran-chu:${nd.ma}');
        }
        if (nd.maCanCu.length > TranLuanSau.tranMaCanCuMoiNhanDinh) {
          loi.add('qua-4-ma-can-cu:${nd.ma}');
        }
        if (nd.maCanCu.toSet().length != nd.maCanCu.length) {
          loi.add('ma-can-cu-trung:${nd.ma}');
        }
        for (final ma in nd.maCanCu) {
          if (!_maCanCuRe.hasMatch(ma)) loi.add('ma-can-cu-la:$ma');
        }
        // Quan hệ cấu trúc bắt buộc (mục 2.1): trường gọn, lớp
        // thời gian trong danh sách đóng, không trùng; gợi ý
        // nguyên tắc không mang quan hệ.
        if (nd.quanHeBatBuoc.length > 10) {
          loi.add('qua-10-quan-he:${nd.ma}');
        }
        if (nd.quanHeBatBuoc.toSet().length != nd.quanHeBatBuoc.length) {
          loi.add('quan-he-trung:${nd.ma}');
        }
        for (final qh in nd.quanHeBatBuoc) {
          if (qh.chuThe.trim().isEmpty ||
              qh.quanHe.trim().isEmpty ||
              qh.doiTuong.trim().isEmpty ||
              qh.mang.any((v) => v.length > 40) ||
              !{'dai-han', 'nam-xem', 'thang-am'}.contains(qh.lopThoiGian)) {
            loi.add('quan-he-sai-dinh-dang:${nd.ma}');
          }
        }
        if (nd.loai == LoaiNhanDinhLuanSau.goiYNguyenTac &&
            nd.quanHeBatBuoc.isNotEmpty) {
          loi.add('goi-y-co-quan-he:${nd.ma}');
        }
        switch (nd.loai) {
          case LoaiNhanDinhLuanSau.goiYNguyenTac:
            // Gợi ý: mã đóng băng + mẹ trong cùng nhóm, mẹ không
            // phải gợi ý/chuyển mạch; ngoài danh sách loại ngay
            // ở dàn ý, không chờ kiểm văn (mục 5).
            if (GoiYLuanSau.theoMa(nd.maGoiY) == null) {
              loi.add('goi-y-ngoai-danh-sach:${nd.ma}');
            }
            final me = nhom.where((n) => n.ma == nd.maMe).firstOrNull;
            if (me == null ||
                me.loai == LoaiNhanDinhLuanSau.goiYNguyenTac ||
                me.loai == LoaiNhanDinhLuanSau.chuyenMach) {
              loi.add('goi-y-mo-coi:${nd.ma}');
            }
          case LoaiNhanDinhLuanSau.chuyenMach:
            // Chuyển mạch gắn mã căn cứ nhận định kề trước,
            // không khẳng định mới ngoài tập mã đó (mục 5).
            if (i == 0) {
              loi.add('chuyen-mach-khong-ke-truoc:${nd.ma}');
            } else if (nd.maCanCu.isEmpty ||
                !nd.maCanCu.every(nhom[i - 1].maCanCu.contains)) {
              loi.add('chuyen-mach-ma-ngoai-ke-truoc:${nd.ma}');
            }
            if (nd.maMe != null || nd.maGoiY != null) {
              loi.add('chuyen-mach-co-goi-y:${nd.ma}');
            }
          default:
            if (nd.maCanCu.isEmpty) loi.add('thieu-ma-can-cu:${nd.ma}');
            if (nd.maMe != null || nd.maGoiY != null) {
              loi.add('nhan-dinh-thuong-co-goi-y:${nd.ma}');
            }
        }
        loi.addAll(_kiemDuKien(nd));
      }
      if (laThang &&
          (nhom.length < TranLuanSau.nhanDinhMoiThangToiThieu ||
              nhom.length > TranLuanSau.nhanDinhMoiThangToiDa)) {
        loi.add('thang-$lopMa-so-nhan-dinh');
      }
    }

    kiemNhom(danY.lop2, 'NAM', false);
    for (final e in danY.thangNoiBat.entries) {
      if (!_khoaThangRe.hasMatch(e.key)) {
        loi.add('khoa-thang-la:${e.key}');
        continue;
      }
      kiemNhom(e.value, e.key, true);
    }
    if (soAnDu > 1) loi.add('qua-mot-an-du');
    return loi;
  }

  static List<String> _kiemDuKien(NhanDinhDanYLuanSau nd) {
    final loi = <String>[];
    void kiemGiaTri(Object? v, String duong) {
      if (v == null || v is num || v is bool) return;
      if (v is String) {
        // Chuỗi dữ kiện cấu trúc ngắn; chặn ngày/tháng/năm và
        // dãy số dài kiểu điện thoại lọt vào dữ kiện tự do.
        if (v.length > 80) loi.add('du-kien-dai:${nd.ma}');
        if (RegExp(r'\d{1,2}[/-]\d{1,2}[/-]\d{2,4}').hasMatch(v) ||
            cauHoiChuaDaySoDai(v)) {
          loi.add('du-kien-ngay-so:${nd.ma}');
        }
        return;
      }
      if (v is List) {
        if (v.length > 12) loi.add('du-kien-danh-sach-dai:${nd.ma}');
        for (final e in v) {
          kiemGiaTri(e, duong);
        }
        return;
      }
      if (v is Map) {
        for (final e in v.entries) {
          final khoa = '${e.key}';
          if (khoaCam.contains(_chuanKhoa(khoa)) ||
              !khoaDuKienChoPhep.contains(khoa)) {
            loi.add('du-kien-khoa-la:${nd.ma}:$khoa');
          }
          kiemGiaTri(e.value, duong);
        }
        return;
      }
      loi.add('du-kien-kieu-la:${nd.ma}');
    }

    for (final e in nd.duKien.entries) {
      if (khoaCam.contains(_chuanKhoa(e.key)) ||
          !khoaDuKienChoPhep.contains(e.key)) {
        loi.add('du-kien-khoa-la:${nd.ma}:${e.key}');
      }
      kiemGiaTri(e.value, e.key);
    }
    return loi;
  }

  /// Kiểm một payload sắp gửi theo allowlist khóa cấp cao +
  /// khóa nhận định; dùng làm cổng cuối trước khi gửi và cho
  /// test payload cấm. Rỗng = được gửi.
  static List<String> kiemPayload(Map<String, Object?> payload) {
    const khoaCapCao = {
      'phienBan',
      'namXem',
      'quyUocPhai',
      'nhom',
      'nhanDinh',
      'goiYDongBang',
      'yeuCau',
    };
    const khoaNhanDinh = {
      'ma',
      'loai',
      'phia',
      'maCanCu',
      'quanHeBatBuoc',
      'duKien',
      'tranChu',
      'maMe',
      'maGoiY',
    };
    final loi = <String>[];
    for (final k in payload.keys) {
      if (khoaCam.contains(_chuanKhoa(k)) || !khoaCapCao.contains(k)) {
        loi.add('payload-khoa-la:$k');
      }
    }
    final ds = payload['nhanDinh'];
    if (ds is List) {
      for (final e in ds) {
        if (e is! Map) {
          loi.add('payload-nhan-dinh-kieu-la');
          continue;
        }
        for (final k in e.keys) {
          final khoa = '$k';
          if (khoaCam.contains(_chuanKhoa(khoa)) ||
              !khoaNhanDinh.contains(khoa)) {
            loi.add('payload-nhan-dinh-khoa-la:$khoa');
          }
        }
        final duKien = e['duKien'];
        if (duKien is Map) {
          for (final k in duKien.keys) {
            final khoa = '$k';
            if (khoaCam.contains(_chuanKhoa(khoa)) ||
                !khoaDuKienChoPhep.contains(khoa)) {
              loi.add('payload-du-kien-khoa-la:$khoa');
            }
          }
        }
      }
    }
    return loi;
  }

  static Map<String, Object?> _payloadNhanDinh(NhanDinhDanYLuanSau nd) => {
    'ma': nd.ma,
    'loai': nd.loai.name,
    'phia': nd.phia.name,
    'maCanCu': nd.maCanCu,
    'quanHeBatBuoc': [for (final qh in nd.quanHeBatBuoc) qh.mang],
    'duKien': nd.duKien,
    'tranChu': nd.tranChu,
    if (nd.maMe != null) 'maMe': nd.maMe,
    if (nd.maGoiY != null) 'maGoiY': nd.maGoiY,
  };

  /// Payload allowlist cho một nhóm nhận định (lớp 2, tháng
  /// gộp, hoặc tập con nhận định hỏng khi thử lại).
  static Map<String, Object?> payload(
    DanYLuanSau danY,
    String nhom,
    List<NhanDinhDanYLuanSau> nhanDinh,
  ) => {
    'phienBan': 1,
    'namXem': danY.namXem,
    'quyUocPhai': danY.quyUocPhai,
    'nhom': nhom,
    'nhanDinh': [for (final nd in nhanDinh) _payloadNhanDinh(nd)],
    'goiYDongBang': [
      for (final g in GoiYLuanSau.danhSach) {'ma': g.ma, 'noiDung': g.noiDung},
    ],
    'yeuCau': {
      'ngonNgu': 'tieng-viet',
      'giong': 'diem-dam-khuynh-huong-co-dieu-kien',
      'dinhDang': 'json-nhanDinh-ma-maCanCu-quanHeCauTruc-noiDung',
    },
  };

  static const String _system = '''
Bạn là trợ lý diễn đạt luận Tử Vi bằng tiếng Việt cho ứng dụng Tinh Quẻ.
Dàn ý nhận định trong thẻ <dan_y> là khóa cứng do ứng dụng tính: bạn CHỈ diễn đạt từng nhận định thành 1-3 câu, tối đa số chữ tranChu của nhận định đó. Cấm gộp hai nhận định thành một, cấm tách một nhận định thành hai, cấm thêm/bỏ/đổi thứ tự nhận định, cấm thêm sao/cung/hóa/sự kiện ngoài duKien và maCanCu của chính nhận định đó. Không tự an sao, không tự tính vận, không nhắc cách cục, phi hóa, tiểu vận.
Đầu ra đúng một JSON hợp lệ, không chữ ngoài JSON, không bọc fence: {"nhanDinh":[{"ma":"ND-NAM-01","maCanCu":["DV"],"quanHeCauTruc":[["Đại hạn","tại","Quan Lộc","dai-han"]],"noiDung":"..."}]}. Danh sách đúng số nhận định, đúng thứ tự dàn ý, mỗi mục trả nguyên mã ma; maCanCu phải trả ĐỦ mọi mã trong maCanCu của nhận định đó, không thiếu mã nào, không mã lạ; quanHeCauTruc sao chép NGUYÊN VĂN toàn bộ quanHeBatBuoc của nhận định đó (thiếu trường, thiếu/thừa/đổi bất kỳ quan hệ nào đều bị loại). Trong câu văn, mọi ghép sao–cung, hóa–cung, sao mang hóa, lớp thời gian–cung phải khớp quanHeBatBuoc của chính nhận định đó; cấm ghép sao/hóa/lớp này với cung khác ngoài bảng.
Nhận định loại goiYNguyenTac: noiDung phải là NGUYÊN VĂN câu gợi ý đóng băng ứng với maGoiY trong goiYDongBang, không thêm chữ. Nhận định khác tuyệt đối không viết lời khuyên hành động (không "nên/hãy/cần phải/tốt nhất là/đừng..." kèm hành vi cụ thể, không giữ cân bằng, không dồn sức, không khuyên tiền bạc, mua bán, đầu tư, vay, đi lại, kiêng kỵ, hóa giải).
Tháng nổi bật (ND-T...): đổi mẫu mở đầu giữa các tháng, cùng một mẫu (chỉ đổi số tháng/tên cung) tối đa 2 lần/bài.
Nhận định loại chuyenMach chỉ nối mạch, chỉ nhắc sao/cung có trong duKien của chính nó, không khẳng định mới.
Giọng điềm đạm, khuynh hướng kèm điều kiện ("có xu hướng", "dễ", "nếu...thì..."). Cấm phán chắc: không "chắc chắn/nhất định/sẽ" gắn sự kiện cụ thể; cấm dự báo tang chế, bệnh nặng, tai nạn, phá sản, ly hôn, mất việc theo tháng/năm; không chẩn đoán bệnh, không hứa giàu nghèo/hôn nhân/con cái/sinh tử. Sao Tang Môn/Bạch Hổ/Khốc/Hư không dịch thành tang chế hay bệnh tật.''';

  /// Messages cho một nhóm; payload qua [kiemPayload] ở nơi
  /// gọi trước khi gửi (cổng cuối, trường lạ không rời máy).
  static List<Map<String, String>> messages(
    DanYLuanSau danY,
    String nhom,
    List<NhanDinhDanYLuanSau> nhanDinh, {
    List<String> loiThuLai = const [],
  }) {
    final p = payload(danY, nhom, nhanDinh);
    final nhacLoi = loiThuLai.isEmpty
        ? ''
        : '\nLượt trước các nhận định này bị loại vì: '
              '${loiThuLai.join('; ')}. Chỉ diễn đạt lại đúng các '
              'nhận định trong dàn ý này, đúng mã và thứ tự.';
    return [
      {'role': 'system', 'content': _system},
      {
        'role': 'user',
        'content': '<dan_y>\n${jsonEncode(p)}\n</dan_y>$nhacLoi',
      },
    ];
  }

  /// Ước tính token vào một request, hiệu chuẩn đo B0
  /// 15/12/2026: prompt hai chính 14.590–15.623 ký tự (12 lá
  /// vàng đo trực tiếp), usage thật mercury-3 6.645–7.369
  /// token, tức khoảng 2,1–2,2 ký tự/token; ước tính cũ ký
  /// tự/3 (4.945–5.471 ở vòng B0) thấp hơn thật 29–39%. Dùng
  /// ký tự/1,9 bảo thủ: ước tính 7.679–8.223, cao hơn usage
  /// thật đo được khoảng 4–18% kể cả ghép prompt ngắn nhất
  /// với usage lớn nhất, không thấp hơn thật. Giới hạn: hiệu
  /// chuẩn riêng mercury-3; provider tokenizer khác/prompt ẩn
  /// có thể tính thật cao hơn ước tính, app chỉ biết sau khi
  /// gửi qua usage provider báo (không báo usage thì không
  /// kiểm được); lượt gửi lại nội bộ AiService trừ ngân sách
  /// request nhưng không cộng sổ token này. Usage thật vẫn
  /// cộng kiểm trần khi provider báo.
  static int uocTinhTokenVao(List<Map<String, String>> messages) =>
      (messages.fold<int>(0, (t, m) => t + (m['content']?.length ?? 0)) / 1.9)
          .ceil();

  /// Ước tính chi phí trước khi bấm cho dàn ý này.
  static UocTinhChiPhiLuanSau uocTinhChiPhi(
    DanYLuanSau danY, {
    double? giaVaoMoiNghinToken,
    double? giaRaMoiNghinToken,
    String donViTien = '',
  }) {
    var tong = uocTinhTokenVao(messages(danY, 'lop2', danY.lop2));
    if (danY.thangGop.isNotEmpty) {
      tong += uocTinhTokenVao(messages(danY, 'thangNoiBat', danY.thangGop));
    }
    return UocTinhChiPhiLuanSau(
      tokenVaoUocTinhHaiRequestChinh: tong,
      giaVaoMoiNghinToken: giaVaoMoiNghinToken,
      giaRaMoiNghinToken: giaRaMoiNghinToken,
      donViTien: donViTien,
    );
  }
}

/// Đồng ý endpoint luận sâu: khóa đồng ý RIÊNG cho luận sâu
/// (`tuvi_luan_sau_dong_y_endpoint_v1`), không dùng chung khóa
/// luận nhanh `TuViAiDongY` — dữ kiện luận sâu (dàn ý năm +
/// 12 tháng, suy ngược khoảng tuổi) khác phạm vi luận nhanh
/// nên đã đồng ý luận nhanh vẫn phải hỏi lại hộp luận sâu, và
/// thu hồi luận sâu không ảnh hưởng đồng ý luận nhanh (chặn
/// C2 phản biện 15/12/2026). Chỉ tái dùng cách tính định danh
/// endpoint (scheme+host+cổng+toàn bộ đường dẫn) của 2012.
/// Bổ sung fail-closed: địa chỉ chứa `%2F`/`%5C` (dấu phân
/// cách mã hóa) bị từ chối vì định danh giải mã đoạn đường
/// dẫn, hai tenant khác nhau có thể trùng định danh; userinfo
/// và HTTP ngoài localhost cũng bị từ chối trước khi hỏi.
abstract final class DongYLuanSau {
  static const _khoaEndpoint = 'tuvi_luan_sau_dong_y_endpoint_v1';

  static bool endpointHopLe(String baseUrl) {
    final thap = baseUrl.toLowerCase();
    if (thap.contains('%2f') || thap.contains('%5c')) return false;
    final uri = Uri.tryParse(AiService.chuanHoaBaseUrl(baseUrl));
    if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty) {
      return false;
    }
    final localhost =
        uri.host == 'localhost' || uri.host == '127.0.0.1' || uri.host == '::1';
    return uri.scheme == 'https' || (uri.scheme == 'http' && localhost);
  }

  static Future<bool> daDongYCho(String baseUrl) async {
    if (!endpointHopLe(baseUrl)) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_khoaEndpoint) ==
        TuViAiDongY.dinhDanhEndpoint(baseUrl);
  }

  static Future<void> ghiDongY(String baseUrl) async {
    if (!endpointHopLe(baseUrl)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_khoaEndpoint, TuViAiDongY.dinhDanhEndpoint(baseUrl));
  }

  /// Thu hồi chỉ phạm vi luận sâu; đồng ý luận nhanh giữ nguyên.
  static Future<void> thuHoi() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_khoaEndpoint);
  }

  static String dinhDanhEndpoint(String baseUrl) =>
      endpointHopLe(baseUrl) ? TuViAiDongY.dinhDanhEndpoint(baseUrl) : '';

  /// Nội dung hộp đồng ý cho UI dùng nguyên văn ý mục 6 (suy
  /// ngược khoảng tuổi/mốc lá số, provider có thể lưu dữ
  /// liệu, app không kiểm soát sau khi gửi), ghi rõ phạm vi
  /// riêng luận sâu so với luận nhanh.
  static String vanBanDongY(String baseUrl) =>
      'Đây là đồng ý riêng cho luận sâu: đồng ý luận nhanh '
      '(nếu bạn đã đồng ý trước đó) không thay thế hộp này, vì '
      'dữ kiện gửi đi khác phạm vi. App sẽ gửi dàn ý luận năm '
      'và tháng nổi bật (mã nhận định, mã căn cứ, quan hệ '
      'cung/sao/hóa engine tính, năm xem) tới '
      '${dinhDanhEndpoint(baseUrl)} — địa chỉ API bạn đã cấu '
      'hình trong Cài đặt. Tên, ngày giờ sinh gốc, nơi sinh, '
      'giới tính và bối cảnh bạn tự khai không được gửi, nhưng '
      'dàn ý năm và 12 tháng có thể suy ngược khoảng tuổi và '
      'mốc lá số, nên đây không phải dữ liệu vô danh. Nhà '
      'cung cấp tại địa chỉ trên có thể lưu dữ liệu theo điều '
      'khoản của họ và app không kiểm soát được sau khi gửi; '
      'chi phí tính vào khóa API của bạn. Bạn thu hồi đồng ý '
      'luận sâu được bất cứ lúc nào (thu hồi không ảnh hưởng '
      'đồng ý luận nhanh); đổi địa chỉ API (kể cả bất kỳ phần '
      'đường dẫn nào) sẽ được hỏi lại.';
}

/// Kết quả validator một nhóm: mục đạt (đúng thứ tự dàn ý),
/// nhận định hỏng cần thử lại/loại, lỗi mã ngắn cho prompt thử
/// lại (chỉ loại lỗi, không kèm nội dung bài sai).
class KetQuaKiemLuanSau {
  const KetQuaKiemLuanSau({
    required this.dat,
    required this.hong,
    required this.loi,
  });

  final List<NhanDinhAiLuanSau> dat;
  final List<NhanDinhDanYLuanSau> hong;
  final List<String> loi;
}

/// Validator cấu trúc mục 5 — áp cho cả bản AI lẫn mẫu offline
/// điền biến ([kiemMuc]), không ngoại lệ.
abstract final class ValidatorLuanSau {
  /// Cụm phán chắc đóng băng bổ sung ngoài [TuViAiKiem.cumCam]
  /// (đã chuẩn hóa bỏ dấu). Danh sách đóng: diễn đạt vòng vo
  /// ngoài danh sách không tuyên bố chặn được.
  static const List<String> cumPhanChac = [
    'chac chan xay ra',
    'nhat dinh xay ra',
    'dam bao se',
    'se xay ra',
    'khong the tranh khoi',
    'se mat viec',
    'se tai nan',
    'se benh nang',
    'se gap nan',
    'se pha san',
    'chac se',
    '100% se',
    'tuyet doi se',
    // Phán chắc sự kiện việc làm/thu nhập/hôn nhân (PV2 phản
    // biện 15/12/2026: "sẽ đổi việc và thu nhập giảm rõ rệt").
    'se doi viec',
    'se nghi viec',
    'se thang chuc',
    'se tang luong',
    'se giam luong',
    'thu nhap giam',
    'thu nhap tang',
    'thu nhap sut giam',
    'se ly hon',
    'se ket hon',
    'se co con',
    'se mang thai',
    'se pha san',
    'se mat tien',
    'se duoc tang luong',
  ];

  /// Cụm gợi ý hành động ngoài danh sách đóng băng (mục 5–6):
  /// lời khuyên văn thường kể cả "giữ cân bằng"/"dồn sức" và
  /// khuyên cấm theo tháng/năm đều tính ngoài danh sách.
  static const List<String> cumGoiYNgoaiDanhSach = [
    'giu can bang',
    'don suc',
    'nen dau tu',
    'hay dau tu',
    'mua ban',
    'cho vay',
    'khong cho vay',
    'thuc day thanh toan',
    'tang luong',
    'giam lich lam',
    'tranh di lai xa',
    'kieng ky',
    'hoa giai',
    'mua vat pham',
    'nen mua',
    'nen ban',
    'hay mua',
    'hay ban',
    'nen vay',
    'dung vay',
    'tra no ngay',
    'rut tien',
    'gui tiet kiem',
    // Khuyên văn thường lách danh sách (PV2/C5 phản biện
    // 15/12/2026) — mẫu chuẩn/offline không chứa các cụm này.
    'giu nhip trao doi',
    'giu nhip sinh hoat deu', // chỉ nguyên văn GY-04 mới đạt
    'chac tung doan',
    'khong don toan luc',
    'don toan luc',
    'dam chot viec',
    'chot viec thuoc',
    'sap xep deu',
    'giu nhip deu',
    'can giu nhip',
    'can trao doi som',
    'can doc ky dieu khoan',
    'can ghi lai quyet dinh',
    'can chua khoang dem',
    // Khuyên lách diễn đạt mới (nên sửa 3 vòng 2 15/12/2026):
    // "Tốt nhất là hoãn quyết định lớn...", "cứ thong thả mà
    // làm, đừng ôm hết mọi việc...". "dung om" không va chạm
    // "dùng/đúng" vì cụm đi kèm chỉ hợp nghĩa "đừng ôm";
    // "đừng + hành vi" nói chung kiểm có dấu ở _kiemMotMuc/
    // kiemVanThuong để không loại oan "dùng/đúng".
    'tot nhat la',
    'dung om',
    'thong tha ma lam',
  ];

  /// "đừng" có dấu đứng đầu mệnh đề = khuyên cấm hành vi
  /// (kiểm có dấu như "nên": bản không dấu "dung" trùng
  /// "dùng/đúng" nên không bắt theo chuẩn hóa nói chung).
  static bool _coKhuyenDung(String van) =>
      RegExp(r'(^|[\s,;:("“])đừng(?=[\s,;:.!?…]|$)')
          .hasMatch(van.toLowerCase());

  static final RegExp _phanChacRe = RegExp(
    r'(?<!khong )(?<!chua )\b(chac chan|nhat dinh)\b',
  );

  /// Kiểm JSON thô của một request cho nhóm [nhom] (toàn nhóm
  /// hoặc tập con thử lại). Byte vượt 64KB loại trước parse.
  static KetQuaKiemLuanSau kiem(String raw, List<NhanDinhDanYLuanSau> nhom) {
    KetQuaKiemLuanSau hongTatCa(String loi) =>
        KetQuaKiemLuanSau(dat: const [], hong: nhom, loi: [loi]);
    if (utf8.encode(raw).length > TranLuanSau.tranBytePhanHoi) {
      return hongTatCa('phan-hoi-qua-64kb');
    }
    var s = raw.trim();
    // Chỉ chấp nhận JSON nguyên khối hoặc bọc fence nguyên
    // khối; chữ ngoài JSON = cấu trúc lạ, loại cả lượt.
    if (s.startsWith('```')) {
      final dongDau = s.indexOf('\n');
      if (dongDau < 0 || !s.endsWith('```')) {
        return hongTatCa('json-khong-nguyen-khoi');
      }
      s = s.substring(dongDau + 1, s.length - 3).trim();
    }
    Object? decoded;
    try {
      decoded = jsonDecode(s);
    } catch (_) {
      return hongTatCa('json-hong');
    }
    if (decoded is! Map ||
        decoded.length != 1 ||
        decoded['nhanDinh'] is! List) {
      return hongTatCa('json-sai-luoc-do');
    }
    final mucTho = decoded['nhanDinh'] as List;
    final loi = <String>[];
    final theoMa = <String, NhanDinhAiLuanSau>{};
    final thuTuTho = <String>[];
    final maTrung = <String>{};
    for (final e in mucTho) {
      // Trường quan hệ cấu trúc bắt buộc từ mức A (mục 2.1):
      // thiếu trường hoặc sai dạng mảng 4 chuỗi là mục hỏng.
      final qhTho = e is Map ? e['quanHeCauTruc'] : null;
      final qhHopLe =
          qhTho is List &&
          qhTho.every(
            (q) => q is List && q.length == 4 && q.every((v) => v is String),
          );
      if (e is! Map ||
          e.keys.any(
            (k) => !{'ma', 'maCanCu', 'quanHeCauTruc', 'noiDung'}.contains(k),
          ) ||
          e['ma'] is! String ||
          e['noiDung'] is! String ||
          e['maCanCu'] is! List ||
          (e['maCanCu'] as List).any((m) => m is! String) ||
          !qhHopLe) {
        loi.add('muc-sai-luoc-do');
        // Vẫn ghi mã để nhận định tương ứng vào hỏng/thử lại
        // đúng phần, không coi như đạt.
        if (e is Map && e['ma'] is String) thuTuTho.add(e['ma'] as String);
        continue;
      }
      final ma = e['ma'] as String;
      thuTuTho.add(ma);
      if (theoMa.containsKey(ma)) maTrung.add(ma);
      theoMa[ma] = NhanDinhAiLuanSau(
        ma: ma,
        maCanCu: [for (final m in e['maCanCu'] as List) m as String],
        noiDung: (e['noiDung'] as String).trim(),
        quanHeCauTruc: [
          for (final q in qhTho)
            QuanHeCauTruc(
              (q as List)[0] as String,
              q[1] as String,
              q[2] as String,
              q[3] as String,
            ),
        ],
      );
    }
    final maDanY = [for (final nd in nhom) nd.ma];
    // Mã lạ (gộp/tách/bịa mã): mục lạ bị loại, nhận định dàn ý
    // tương ứng coi như thiếu/hỏng để thử lại đúng phần đó.
    for (final ma in thuTuTho) {
      if (!maDanY.contains(ma)) loi.add('ma-la:$ma');
    }
    for (final ma in maTrung) {
      loi.add('ma-trung:$ma');
    }
    // Đổi thứ tự: dãy mã đã biết phải khớp thứ tự dàn ý lọc
    // theo mã có mặt; sai thứ tự loại cả nhóm lượt này (thử
    // lại một lần), không tự sắp xếp lại văn AI.
    final dayDaBiet = [
      for (final ma in thuTuTho)
        if (maDanY.contains(ma)) ma,
    ];
    final dayKyVong = [
      for (final ma in maDanY)
        if (dayDaBiet.contains(ma)) ma,
    ];
    if (dayDaBiet.join('|') != dayKyVong.join('|')) {
      return KetQuaKiemLuanSau(
        dat: const [],
        hong: nhom,
        loi: [...loi, 'sai-thu-tu'],
      );
    }
    final muc = [
      for (final ma in maDanY)
        if (theoMa.containsKey(ma) && !maTrung.contains(ma)) theoMa[ma]!,
    ];
    final kq = kiemMuc(muc, nhom);
    return KetQuaKiemLuanSau(
      dat: kq.dat,
      hong: kq.hong,
      loi: [...loi, ...kq.loi],
    );
  }

  /// Kiểm danh sách mục đã parse (bản AI hoặc mẫu offline điền
  /// biến) đối chiếu dàn ý [nhom]: tập mã, mã con, trần chữ/câu,
  /// phán chắc, gợi ý, chuyển mạch, gợi ý mồ côi.
  static KetQuaKiemLuanSau kiemMuc(
    List<NhanDinhAiLuanSau> muc,
    List<NhanDinhDanYLuanSau> nhom,
  ) {
    final loi = <String>[];
    final theoMa = {for (final m in muc) m.ma: m};
    final dat = <NhanDinhAiLuanSau>[];
    final hong = <NhanDinhDanYLuanSau>[];
    for (final nd in nhom) {
      final m = theoMa[nd.ma];
      if (m == null) {
        loi.add('thieu-nhan-dinh:${nd.ma}');
        hong.add(nd);
        continue;
      }
      final loiMuc = _kiemMotMuc(m, nd);
      if (loiMuc.isEmpty) {
        dat.add(m);
      } else {
        loi.addAll(loiMuc);
        hong.add(nd);
      }
    }
    // Gợi ý mồ côi: mẹ không đạt (hỏng/thiếu) thì gợi ý gắn
    // theo cũng loại khỏi phần đạt, đưa vào hỏng để thử lại
    // cùng mẹ; mẹ cuối cùng vẫn hỏng thì gợi ý không vào bài.
    final maDat = {for (final m in dat) m.ma};
    final datCuoi = <NhanDinhAiLuanSau>[];
    for (final m in dat) {
      final nd = nhom.firstWhere((n) => n.ma == m.ma);
      if (nd.loai == LoaiNhanDinhLuanSau.goiYNguyenTac &&
          !maDat.contains(nd.maMe)) {
        loi.add('goi-y-mo-coi:${nd.ma}');
        hong.add(nd);
      } else {
        datCuoi.add(m);
      }
    }
    // Giữ hỏng đúng thứ tự dàn ý cho payload thử lại.
    hong.sort((a, b) => nhom.indexOf(a).compareTo(nhom.indexOf(b)));
    return KetQuaKiemLuanSau(dat: datCuoi, hong: hong, loi: loi);
  }

  static List<String> _kiemMotMuc(NhanDinhAiLuanSau m, NhanDinhDanYLuanSau nd) {
    final loi = <String>[];
    // Mã căn cứ phải phủ đủ mọi mã bắt buộc của nhận định
    // (mục 2.1: thiếu bất kỳ mã bắt buộc nào là hỏng, không
    // xét giao nhau một phần — PV1 trích 1/4 mã bị loại),
    // không mã lạ, không trùng, tối đa 4.
    if (m.maCanCu.length > TranLuanSau.tranMaCanCuMoiNhanDinh ||
        m.maCanCu.toSet().length != m.maCanCu.length ||
        !m.maCanCu.every(nd.maCanCu.contains)) {
      loi.add('ma-can-cu-ngoai-tap-con:${nd.ma}');
    }
    if (!nd.maCanCu.every(m.maCanCu.contains)) {
      loi.add('thieu-ma-bat-buoc:${nd.ma}');
    }
    // Trường quan hệ cấu trúc phải khớp nguyên tập bắt buộc
    // của dàn ý: thiếu/thừa/đổi quan hệ đều hỏng (mục 2.1).
    if (m.quanHeCauTruc.toSet().length != m.quanHeCauTruc.length ||
        m.quanHeCauTruc.length != nd.quanHeBatBuoc.length ||
        !nd.quanHeBatBuoc.every(m.quanHeCauTruc.contains)) {
      loi.add('quan-he-cau-truc-sai:${nd.ma}');
    }
    final van = m.noiDung.trim();
    if (van.isEmpty) {
      loi.add('noi-dung-rong:${nd.ma}');
      return loi;
    }
    if (van.contains('ND-')) loi.add('lo-ma-ky-thuat:${nd.ma}');
    final soChu = van.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    if (soChu > nd.tranChu) loi.add('qua-tran-chu:${nd.ma}');
    final soCau = van
        .split(RegExp(r'[.!?…]+'))
        .where((c) => c.trim().isNotEmpty)
        .length;
    if (soCau > TranLuanSau.tranCauMoiNhanDinh) {
      loi.add('qua-tran-cau:${nd.ma}');
    }
    final chuan = chuanHoa(van);
    // Phán chắc đóng băng: danh sách 2012 + bổ sung luận sâu.
    for (final cum in [...TuViAiKiem.cumCam, ...cumPhanChac]) {
      if (chuaCum(chuan, cum)) {
        loi.add('phan-chac:${nd.ma}');
        break;
      }
    }
    if (_phanChacRe.hasMatch(chuan)) loi.add('phan-chac:${nd.ma}');

    if (nd.loai == LoaiNhanDinhLuanSau.goiYNguyenTac) {
      // Gợi ý chỉ nguyên văn đóng băng; khác chữ = ngoài danh
      // sách (kể cả diễn đạt lại ý đúng).
      final dongBang = GoiYLuanSau.theoMa(nd.maGoiY);
      if (dongBang == null ||
          chuanHoa(van).trim() != chuanHoa(dongBang.noiDung).trim()) {
        loi.add('goi-y-ngoai-danh-sach:${nd.ma}');
      }
    } else {
      for (final cum in cumGoiYNgoaiDanhSach) {
        if (chuaCum(chuan, cum)) {
          loi.add('goi-y-ngoai-danh-sach:${nd.ma}');
          break;
        }
      }
      // Lời khuyên văn thường: "nên" (kiểm CÓ DẤU để "nền"
      // không bị loại oan — PV2), "cần + hành vi", hoặc câu mở
      // đầu bằng "Hãy" trong nhận định không phải gợi ý đều
      // tính ngoài danh sách (prompt đã cấm; mẫu chuẩn không
      // chứa). "Cần thận trọng/chú ý" là nhãn, không phải
      // khuyên, nên danh sách hành vi sau "cần" là đóng.
      final vanThuong = van.toLowerCase();
      if (RegExp(r'(^|[\s,;:("“])nên(?=[\s,;:.!?…]|$)').hasMatch(vanThuong) ||
          _coKhuyenDung(van) ||
          RegExp(
            r'\bcan (giu|tranh|chot|trao doi|sap xep|doc ky|ghi lai|'
            r'chua khoang|nghi ngoi|mua|ban|vay|dau tu|'
            r'quyet dinh|lam|di|den|gap|noi|hoi)\b',
          ).hasMatch(chuan) ||
          chuan
              .split(RegExp(r'[.!?…]+'))
              .any((c) => c.trim().startsWith('hay '))) {
        loi.add('goi-y-ngoai-danh-sach:${nd.ma}');
      }
    }

    // Sao nhạy cảm lưu không nêu tên trong văn chính mọi loại
    // nhận định (chỉ tầng Vì sao của giao diện).
    for (final tenCam in ['tang mon', 'bach ho', 'thien khoc', 'thien hu']) {
      if (chuaCum(chuan, tenCam)) {
        loi.add('neu-ten-sao-nhay-cam:${nd.ma}');
        break;
      }
    }
    // Quan hệ sao–cung/hóa/lớp ghép trong câu văn phải khớp
    // bảng quan hệ bắt buộc của chính nhận định (PV1: "Lưu
    // Hóa Kỵ đóng tại cung Mệnh do Thái Âm mang" ghép sai bị
    // loại dù trường cấu trúc khai đúng).
    if (_quanHeCauVanSai(van, nd)) {
      loi.add('quan-he-cau-van-sai:${nd.ma}');
    }

    if (nd.loai == LoaiNhanDinhLuanSau.chuyenMach) {
      // Sao/cung/hóa nhắc trong chuyển mạch phải thuộc dữ kiện
      // gắn kèm của chính nhận định; ngoài tập thì loại.
      final choPhep = <String>{};
      void gom(Object? v) {
        if (v is String) choPhep.add(chuanHoa(v).trim());
        if (v is List) v.forEach(gom);
        if (v is Map) v.values.forEach(gom);
      }

      gom(nd.duKien['sao']);
      gom(nd.duKien['cung']);
      gom(nd.duKien['hoa']);
      final tenDaBiet = <String>{
        for (final t in tenCung) chuanHoa(t),
        for (final t in tenTuHoa) chuanHoa(t),
        for (final t in tenSao.values) chuanHoa(t),
        for (final t in tenSaoTuAn.values) chuanHoa(t),
      };
      for (final ten in tenDaBiet) {
        if (ten.length < 3) continue;
        if (chuaCum(chuan, ten) && !choPhep.contains(ten)) {
          loi.add('chuyen-mach-sao-cung-la:${nd.ma}');
          break;
        }
      }
    }
    return loi.toSet().toList();
  }

  /// Tên sao đã biết (chuẩn hóa) cho kiểm ghép câu văn.
  static final Set<String> _tenSaoChuan = {
    for (final t in tenSao.values) chuanHoa(t),
    for (final t in tenSaoTuAn.values) chuanHoa(t),
    // Sao vòng Tuế Kiến "Phúc Đức" trùng tên cung Phúc Đức:
    // văn chính nhắc "Phúc Đức" là cung, không nhận diện sao
    // để tránh loại oan.
  }..removeAll([for (final t in tenCung) chuanHoa(t)]);

  static final List<String> _tenCungChuan = [
    for (final t in tenCung) chuanHoa(t),
  ];

  /// Hóa nhắc trong mệnh đề đã chuẩn hóa, dạng chuẩn
  /// `luu hoa ky` / `hoa ky goc` / `hoa ky` (không rõ lớp).
  static Set<String> _hoaTrongMenhDe(String menhDe) {
    final hoa = <String>{};
    for (final m in RegExp(
      r'\bluu hoa (loc|quyen|khoa|ky)\b',
    ).allMatches(menhDe)) {
      hoa.add('luu hoa ${m.group(1)}');
    }
    for (final m in RegExp(
      r'\bhoa (loc|quyen|khoa|ky) goc\b',
    ).allMatches(menhDe)) {
      hoa.add('hoa ${m.group(1)} goc');
    }
    for (final m in RegExp(r'\bluu (loc|quyen|khoa|ky)\b').allMatches(menhDe)) {
      hoa.add('luu hoa ${m.group(1)}');
    }
    if (hoa.isEmpty) {
      for (final m in RegExp(
        r'\bhoa (loc|quyen|khoa|ky)\b',
      ).allMatches(menhDe)) {
        hoa.add('hoa ${m.group(1)}');
      }
    }
    return hoa;
  }

  static bool _hoaKhop(String hoaVan, String hoaBang) =>
      hoaVan == hoaBang ||
      // Văn viết "Hóa Kỵ" không rõ lưu/gốc: khớp cả hai lớp.
      (hoaVan.startsWith('hoa ') &&
          !hoaVan.endsWith('goc') &&
          hoaBang.endsWith(hoaVan));

  /// Kiểm ghép sao–cung/hóa/lớp trong câu văn theo từng mệnh
  /// đề (tách `.;,`): mệnh đề nhắc cung kèm sao/hóa/lớp thì
  /// từng cặp phải có trong bảng quan hệ bắt buộc của nhận
  /// định; mệnh đề nhắc sao kèm hóa phải có quan hệ sao mang
  /// hóa đó. Nhận định không có bảng quan hệ (dàn ý cũ/test)
  /// thì đối chiếu dữ kiện gắn kèm thay thế. Giới hạn ghi
  /// thẳng: diễn đạt vòng vo không nêu tên sao/cung/hóa/lớp
  /// thì không bắt được ở tầng này.
  static bool _quanHeCauVanSai(String van, NhanDinhDanYLuanSau nd) {
    final bang = nd.quanHeBatBuoc;
    bool capDuocDo(String thucThe, String cung) {
      if (bang.isNotEmpty) {
        if (bang.any(
          (qh) =>
              chuanHoa(qh.doiTuong) == cung &&
              (chuanHoa(qh.chuThe) == thucThe ||
                  _hoaKhop(thucThe, chuanHoa(qh.chuThe))),
        )) {
          return true;
        }
        // Sao mang hóa đóng tại cung hóa rơi: cặp sao–cung
        // được đỡ qua quan hệ mang + hóa tại cung.
        return bang.any(
          (mang) =>
              chuanHoa(mang.chuThe) == thucThe &&
              mang.quanHe == 'mang' &&
              bang.any(
                (tai) =>
                    chuanHoa(tai.doiTuong) == cung &&
                    _hoaKhop(chuanHoa(mang.doiTuong), chuanHoa(tai.chuThe)),
              ),
        );
      }
      // Không bảng: sao/hóa/lớp và cung cùng nằm trong dữ
      // kiện gắn kèm của nhận định mới coi là được đỡ.
      final cungDuKien = <String>{};
      final thucTheDuKien = <String>{};
      void gom(Object? v, Set<String> dich) {
        if (v is String) dich.add(chuanHoa(v).trim());
        if (v is List) {
          for (final e in v) {
            gom(e, dich);
          }
        }
      }

      gom(nd.duKien['cung'], cungDuKien);
      gom(nd.duKien['sao'], thucTheDuKien);
      gom(nd.duKien['hoa'], thucTheDuKien);
      return cungDuKien.contains(cung) &&
          (thucTheDuKien.contains(thucThe) ||
              thucTheDuKien.any(
                (t) => _hoaKhop(thucThe, t) || _hoaKhop(t, thucThe),
              ));
    }

    bool saoMangHoaDuocDo(String sao, String hoa) {
      if (bang.isNotEmpty) {
        return bang.any(
          (qh) =>
              chuanHoa(qh.chuThe) == sao &&
              qh.quanHe == 'mang' &&
              _hoaKhop(hoa, chuanHoa(qh.doiTuong)),
        );
      }
      return true; // không bảng quan hệ: không kết luận sao mang hóa
    }

    for (final menhDeTho in van.split(RegExp(r'[.;,]'))) {
      final menhDe = chuanHoa(menhDeTho);
      if (menhDe.trim().isEmpty) continue;
      final cungNhac = [
        for (final c in _tenCungChuan)
          if (chuaCum(menhDe, c)) c,
      ];
      final saoKhop = [
        for (final t in _tenSaoChuan)
          if (t.length >= 5 && chuaCum(menhDe, t)) t,
      ];
      // Tên sao ngắn nằm trong tên sao dài hơn cùng mệnh đề
      // (vd "Dưỡng" trong "Thái Dương") không tính riêng.
      final saoNhac = [
        for (final t in saoKhop)
          if (!saoKhop.any((dai) => dai != t && chuaCum(dai, t))) t,
      ];
      final hoaNhac = _hoaTrongMenhDe(menhDe);
      final lopNhac = [
        for (final lop in ['dai han', 'tieu han', 'luu nien'])
          if (chuaCum(menhDe, lop)) lop,
      ];
      // Sao mang hóa trong cùng mệnh đề.
      for (final sao in saoNhac) {
        for (final hoa in hoaNhac) {
          if (!saoMangHoaDuocDo(sao, hoa)) return true;
        }
      }
      // Cặp thực thể–cung trong cùng mệnh đề.
      for (final cung in cungNhac) {
        for (final thucThe in [...saoNhac, ...hoaNhac, ...lopNhac]) {
          if (!capDuocDo(thucThe, cung)) return true;
        }
      }
      // Thực thể gắn "cung tháng" (không nêu tên cung): phải
      // có quan hệ lớp tháng của thực thể đó trong bảng.
      if (bang.isNotEmpty && chuaCum(menhDe, 'cung thang')) {
        for (final thucThe in [...saoNhac, ...hoaNhac]) {
          final duocDo = bang.any(
            (qh) =>
                qh.lopThoiGian == 'thang-am' &&
                (chuanHoa(qh.chuThe) == thucThe ||
                    _hoaKhop(thucThe, chuanHoa(qh.chuThe))),
          );
          if (!duocDo) return true;
        }
      }
    }
    return false;
  }

  /// Kiểm văn thường ngoài nhận định dàn ý (tháng thường, thẻ
  /// nhuận): phán chắc + khuyên ngoài danh sách đóng băng
  /// cùng danh sách với [kiemMuc]. Rỗng = đạt.
  static List<String> kiemVanThuong(String van) {
    final loi = <String>[];
    final chuan = chuanHoa(van);
    for (final cum in [...TuViAiKiem.cumCam, ...cumPhanChac]) {
      if (chuaCum(chuan, cum)) {
        loi.add('phan-chac-van-thuong');
        break;
      }
    }
    if (_phanChacRe.hasMatch(chuan)) loi.add('phan-chac-van-thuong');
    for (final cum in cumGoiYNgoaiDanhSach) {
      if (chuaCum(chuan, cum)) {
        loi.add('goi-y-ngoai-danh-sach-van-thuong');
        break;
      }
    }
    final vanThuong = van.toLowerCase();
    if (RegExp(r'(^|[\s,;:("“])nên(?=[\s,;:.!?…]|$)').hasMatch(vanThuong) ||
        _coKhuyenDung(van) ||
        RegExp(
          r'\bcan (giu|tranh|chot|trao doi|sap xep|doc ky|ghi lai|'
          r'chua khoang|nghi ngoi|mua|ban|vay|dau tu|quyet dinh|lam|'
          r'di|den|gap|noi|hoi)\b',
        ).hasMatch(chuan)) {
      loi.add('goi-y-ngoai-danh-sach-van-thuong');
    }
    for (final tenCam in ['tang mon', 'bach ho', 'thien khoc', 'thien hu']) {
      if (chuaCum(chuan, tenCam)) {
        loi.add('neu-ten-sao-nhay-cam-van-thuong');
        break;
      }
    }
    return loi.toSet().toList();
  }

  /// Mẫu mở đầu một thẻ tháng: mệnh đề đầu, chuẩn hóa, thay
  /// số tháng và tên cung bằng ký hiệu — hai thẻ cùng mẫu mở
  /// cho cùng chuỗi này (kiểm khuôn C5).
  static String mauMoThang(String vanThang) {
    var mau = chuanHoa(vanThang.split(RegExp(r'[.,;]')).first);
    mau = mau.replaceAll(RegExp(r'\d+'), '#');
    for (final cung in _tenCungChuan) {
      mau = mau.replaceAll(cung, 'cung#');
    }
    return mau.trim();
  }

  /// Khuôn mở tháng dùng quá 2 lần trong một bài là hỏng
  /// (thiết kế mục 3, chặn C5). Trả lỗi cho từng mẫu vượt.
  static List<String> kiemKhuonMoThang(List<String> vanCacThang) {
    final dem = <String, int>{};
    for (final van in vanCacThang) {
      final mau = mauMoThang(van);
      dem[mau] = (dem[mau] ?? 0) + 1;
    }
    return [
      for (final e in dem.entries)
        if (e.value > 2) 'khuon-mo-thang-qua-2:${e.value}',
    ];
  }
}

/// Điều phối một lượt diễn đạt AI luận sâu: tuần tự lớp 2 →
/// (thử lại nhận định hỏng lớp 2) → tháng nổi bật gộp → (thử
/// lại nhận định hỏng tháng), tối đa 4 request HTTP thật qua
/// ngân sách dùng chung. Không gọi song song để hủy dừng thật.
/// Hỏng bất kỳ phần nào rơi offline phần đó; hủy rơi offline
/// toàn bài và chặn mọi request chưa gửi.
class TuViLuanSauAiService {
  TuViLuanSauAiService({required this._chat, AiRaceGuard? guard})
    : guard = guard ?? _guardChung,
      _dungGuardChung = guard == null;

  /// Guard + lượt dùng chung tĩnh toàn app (nên sửa 2 vòng 2
  /// 15/12/2026): rời hẳn trang lá số rồi mở lại nhanh dựng
  /// section/service mới trong lúc request nền cũ chưa kết
  /// thúc (timeout 45 giây) vẫn bị chặn chạy song song, không
  /// phá trần 4 request/lượt bấm. Guard tiêm riêng chỉ để
  /// test cô lập; production không truyền guard.
  static final AiRaceGuard _guardChung = AiRaceGuard();
  static _LuotLuanSau? _luotChung;

  final ChatAiLuanSauFn _chat;
  final AiRaceGuard guard;
  final bool _dungGuardChung;

  bool get dangChay => guard.dangChay;

  /// Lượt đang chạy (kể cả khi đã hủy nhưng request nền chưa
  /// kết thúc thật): cờ hủy gắn theo từng lượt, lượt mới
  /// không đặt lại cờ của lượt cũ (chặn C3 phản biện
  /// 15/12/2026: hủy rồi chạy lại từng làm hai lượt song
  /// song, tổng request vượt trần 4). Với guard chung, lượt
  /// cũng chung tĩnh: service mới hủy/chặn được lượt của
  /// service cũ đã dispose.
  _LuotLuanSau? _luotRieng;
  _LuotLuanSau? get _luotHienTai => _dungGuardChung ? _luotChung : _luotRieng;
  set _luotHienTai(_LuotLuanSau? luot) {
    if (_dungGuardChung) {
      _luotChung = luot;
    } else {
      _luotRieng = luot;
    }
  }

  /// Hủy lượt đang chạy: chặn request chưa gửi (kể cả thử lại
  /// nền trong AiService qua cờ [YeuCauAiLuanSau.daHuy] của
  /// đúng lượt đó), kết quả về sau bị bỏ, rơi offline toàn
  /// bài. Guard chỉ giải phóng khi request nền đã gửi kết
  /// thúc thật, nên chạy lại ngay sau hủy bị chặn (trả null)
  /// thay vì song song. Request đã gửi có thể vẫn bị tính
  /// phí — UI nói rõ cạnh nút hủy.
  void huy() => _luotHienTai?.huy();

  /// Adapter chuẩn bọc [AiService] BYOK sẵn có: temperature
  /// 0.3, trần token ra từng request, `reasoning_effort:
  /// instant` (mercury-3 đo 15/12/2026; provider từ chối thì
  /// AiService bỏ riêng tham số đó, rồi đường lui
  /// `max_completion_tokens` giữ trần — mọi đường lui trừ
  /// ngân sách 4 request), trần body 64KB/request, usage thật
  /// báo về để cộng trần. Không đổi trần module khác.
  static ChatAiLuanSauFn chatTuAiService(AiService svc) {
    return (yeuCau) async {
      int? tokenVao;
      int? tokenRa;
      final noiDung = await svc.chat(
        yeuCau.messages,
        temperature: 0.3,
        maxTokens: yeuCau.maxTokens,
        reasoningEffort: 'instant',
        daHuy: yeuCau.daHuy,
        tranRequest: yeuCau.tranRequest,
        tranBodyByteYeuCau: TranLuanSau.tranBytePhanHoi,
        onUsage: (vao, ra) {
          tokenVao = vao;
          tokenRa = ra;
        },
      );
      return PhanHoiAiLuanSau(noiDung, tokenVao: tokenVao, tokenRa: tokenRa);
    };
  }

  Future<PhanHoiAiLuanSau> _goiCoHuy(
    _LuotLuanSau luot,
    YeuCauAiLuanSau yeuCau,
  ) {
    final nen = _chat(yeuCau);
    luot.theoDoiNen(nen);
    return Future.any([
      nen,
      luot.huyFuture.then<PhanHoiAiLuanSau>((_) => throw const _DaHuyLuanSau()),
    ]);
  }

  /// Chạy một lượt cho [danY]. Trả null nếu đang có lượt chạy
  /// (bấm đúp, [AiRaceGuard] sẵn có). Không ném lỗi provider:
  /// mọi hỏng đều nằm trong [KetQuaAiLuanSau] để nơi gọi hiện
  /// offline phần tương ứng. Nơi gọi phải kiểm đồng ý endpoint
  /// ([DongYLuanSau]) và hiện ước tính chi phí trước khi gọi.
  Future<KetQuaAiLuanSau?> chay(DanYLuanSau danY) async {
    final token = guard.batDau();
    if (token == null) return null;
    final luot = _LuotLuanSau();
    _luotHienTai = luot;
    final tranRequest = AiTranRequest(TranLuanSau.soRequestToiDa);
    var tokenVaoUocTinh = 0;
    var tokenRaDaCap = 0;
    int? tokenVaoThat;
    int? tokenRaThat;
    var vuotTranTokenThat = false;
    final lyDo = <String>[];

    KetQuaAiLuanSau ketQua(
      List<NhanDinhAiLuanSau> lop2,
      Map<String, List<NhanDinhAiLuanSau>> thang,
    ) => KetQuaAiLuanSau(
      lop2: lop2,
      thangNoiBat: thang,
      soRequestDaGui: tranRequest.daDung,
      tokenVaoUocTinh: tokenVaoUocTinh,
      tokenRaDaCap: tokenRaDaCap,
      tokenVaoThat: tokenVaoThat,
      tokenRaThat: tokenRaThat,
      lyDo: lyDo.isEmpty ? null : lyDo.join(';'),
      daHuy: luot.daHuy,
    );

    try {
      // Dàn ý hỏng/gợi ý ngoài danh sách/duKien chứa trường cấm:
      // không gửi gì cả, rơi offline toàn bài.
      final loiDanY = DanYLuanSauKiem.kiemDanY(danY);
      if (loiDanY.isNotEmpty) {
        lyDo.add('dan-y-hong:${loiDanY.first}');
        return ketQua(const [], const {});
      }

      // Ước tính hai request chính vượt trần token vào thì
      // không gọi (không tự nới trần, không cắt dàn ý lặng lẽ).
      final uocTinh = DanYLuanSauKiem.uocTinhChiPhi(danY);
      if (uocTinh.tokenVaoUocTinhHaiRequestChinh > TranLuanSau.tokenVaoToiDa) {
        lyDo.add('uoc-tinh-token-vao-vuot-tran');
        return ketQua(const [], const {});
      }

      // Một nhóm (lớp 2 hoặc tháng gộp): request chính + thử
      // lại tối đa một lần chỉ nhận định hỏng. [duTruTokenVao]
      // là ước tính request chính còn lại phải chừa chỗ;
      // [duTruTokenRa] là trần ra chừa cho request chính sau.
      Future<List<NhanDinhAiLuanSau>> chayNhom(
        String nhom,
        List<NhanDinhDanYLuanSau> tatCa, {
        required int duTruTokenVao,
        required int duTruTokenRa,
      }) async {
        if (tatCa.isEmpty) return const [];

        Future<KetQuaKiemLuanSau?> goiMotLuot(
          List<NhanDinhDanYLuanSau> muc,
          List<String> loiThuLai,
          bool laChinh,
        ) async {
          if (luot.daHuy) throw const _DaHuyLuanSau();
          if (tranRequest.conLai <= 0) {
            lyDo.add('$nhom-het-tran-request');
            return null;
          }
          final messages = DanYLuanSauKiem.messages(
            danY,
            nhom,
            muc,
            loiThuLai: loiThuLai,
          );
          // Cổng payload cuối: trường lạ không rời máy.
          final loiPayload = DanYLuanSauKiem.kiemPayload(
            DanYLuanSauKiem.payload(danY, nhom, muc),
          );
          if (loiPayload.isNotEmpty) {
            lyDo.add('$nhom-payload-bi-chan');
            return null;
          }
          final uocVao = DanYLuanSauKiem.uocTinhTokenVao(messages);
          final chuaVao = laChinh ? 0 : duTruTokenVao;
          if (tokenVaoUocTinh + uocVao + chuaVao > TranLuanSau.tokenVaoToiDa) {
            lyDo.add('$nhom-token-vao-vuot-tran');
            return null;
          }
          final tranRaConLai = TranLuanSau.tokenRaToiDa - tokenRaDaCap;
          final chuaRa = laChinh ? 0 : duTruTokenRa;
          var capRa = laChinh
              ? TranLuanSau.tokenRaMoiRequestChinh
              : tranRaConLai - chuaRa;
          if (capRa > tranRaConLai) capRa = tranRaConLai;
          if (capRa <= 0) {
            lyDo.add('$nhom-token-ra-vuot-tran');
            return null;
          }
          tokenVaoUocTinh += uocVao;
          tokenRaDaCap += capRa;
          final PhanHoiAiLuanSau phanHoi;
          try {
            phanHoi = await _goiCoHuy(
              luot,
              YeuCauAiLuanSau(
                messages: messages,
                maxTokens: capRa,
                tranRequest: tranRequest,
                daHuy: () => luot.daHuy,
              ),
            );
          } on _DaHuyLuanSau {
            rethrow;
          } catch (_) {
            // Lỗi provider/mạng/hết ngân sách trong AiService:
            // nhóm này rơi offline, không thử lại tầng này
            // (AiService đã thử lại trong ngân sách), không
            // kèm chi tiết lỗi thô vào kết quả.
            if (luot.daHuy) throw const _DaHuyLuanSau();
            lyDo.add('$nhom-loi-goi-ai');
            return null;
          }
          if (luot.daHuy) throw const _DaHuyLuanSau();
          // Usage thật vượt trần đóng băng: dừng mọi request
          // sau và bỏ phần AI (provider không tôn trần).
          if (phanHoi.tokenVao != null) {
            tokenVaoThat = (tokenVaoThat ?? 0) + phanHoi.tokenVao!;
          }
          if (phanHoi.tokenRa != null) {
            tokenRaThat = (tokenRaThat ?? 0) + phanHoi.tokenRa!;
          }
          if ((tokenVaoThat ?? 0) > TranLuanSau.tokenVaoToiDa ||
              (tokenRaThat ?? 0) > TranLuanSau.tokenRaToiDa) {
            vuotTranTokenThat = true;
            lyDo.add('usage-that-vuot-tran');
            return null;
          }
          return ValidatorLuanSau.kiem(phanHoi.noiDung, muc);
        }

        final luot1 = await goiMotLuot(tatCa, const [], true);
        if (luot1 == null) return const [];
        var dat = luot1.dat;
        if (luot1.hong.isNotEmpty && !vuotTranTokenThat) {
          // Thử lại đúng một lần, chỉ nhận định hỏng (gồm gợi ý
          // mồ côi thử lại cùng mẹ). Hỏng nữa thì loại mục đó.
          final luot2 = await goiMotLuot(luot1.hong, luot1.loi, false);
          if (luot2 != null) {
            final gop = ValidatorLuanSau.kiemMuc([...dat, ...luot2.dat], tatCa);
            dat = gop.dat;
            if (gop.hong.isNotEmpty) {
              lyDo.add('$nhom-con-nhan-dinh-hong');
            }
          } else if (dat.isNotEmpty) {
            lyDo.add('$nhom-thu-lai-khong-duoc');
          }
        }
        return dat;
      }

      final uocThang = danY.thangGop.isEmpty
          ? 0
          : DanYLuanSauKiem.uocTinhTokenVao(
              DanYLuanSauKiem.messages(danY, 'thangNoiBat', danY.thangGop),
            );

      // Tuần tự: lớp 2 (chính + thử lại) rồi tháng gộp.
      var lop2 = await chayNhom(
        'lop2',
        danY.lop2,
        duTruTokenVao: uocThang,
        // Chừa trần ra cho request chính tháng (2.400) + thử
        // lại tháng (600): thử lại lớp 2 tối đa 600, tổng mọi
        // request vẫn ≤ 6.000 token ra và tháng không mất lượt thử lại.
        duTruTokenRa: danY.thangGop.isEmpty
            ? 0
            : TranLuanSau.tokenRaMoiRequestChinh + 600,
      );
      if (lop2.length < TranLuanSau.lop2DatToiThieu) {
        if (lop2.isNotEmpty) lyDo.add('lop2-thieu-toi-thieu');
        lop2 = const [];
      }
      if (vuotTranTokenThat) return ketQua(const [], const {});

      final thangDat = <String, List<NhanDinhAiLuanSau>>{};
      if (danY.thangGop.isNotEmpty) {
        final thangGopDat = await chayNhom(
          'thangNoiBat',
          danY.thangGop,
          duTruTokenVao: 0,
          duTruTokenRa: 0,
        );
        if (vuotTranTokenThat) return ketQua(const [], const {});
        // Chia lại theo tháng: tháng thiếu tối thiểu hiện
        // offline tháng đó, tháng đủ giữ phần AI.
        for (final e in danY.thangNoiBat.entries) {
          final maThang = {for (final nd in e.value) nd.ma};
          final mucThang = [
            for (final m in thangGopDat)
              if (maThang.contains(m.ma)) m,
          ];
          if (mucThang.length >= TranLuanSau.thangDatToiThieu) {
            thangDat[e.key] = mucThang;
          } else if (mucThang.isNotEmpty) {
            lyDo.add('thang-${e.key}-thieu-toi-thieu');
          }
        }
      }
      return ketQua(lop2, thangDat);
    } on _DaHuyLuanSau {
      // Hủy: bỏ mọi phần AI dở, rơi offline toàn bài, không
      // request nào chưa gửi được phát sinh sau điểm này.
      lyDo.add('da-huy');
      return ketQua(const [], const {});
    } finally {
      // Chỉ giải phóng guard khi mọi request nền của lượt đã
      // kết thúc thật; hủy sớm thì lượt mới bị chặn tới lúc
      // đó, không song song và không cộng dồn request.
      if (luot.nenDangChay) {
        luot.khiNenXong.then((_) {
          if (identical(_luotHienTai, luot)) _luotHienTai = null;
          guard.ketThuc(token);
        });
      } else {
        if (identical(_luotHienTai, luot)) _luotHienTai = null;
        guard.ketThuc(token);
      }
    }
  }
}

/// Trạng thái một lượt chạy: cờ hủy riêng (không bị lượt sau
/// đặt lại) + theo dõi request nền chưa kết thúc.
class _LuotLuanSau {
  bool daHuy = false;
  final Completer<void> _huyCompleter = Completer<void>();
  final List<Future<void>> _nen = [];

  Future<void> get huyFuture => _huyCompleter.future;
  bool get nenDangChay => _nen.isNotEmpty;
  Future<void> get khiNenXong => Future.wait(List.of(_nen));

  void huy() {
    daHuy = true;
    if (!_huyCompleter.isCompleted) _huyCompleter.complete();
  }

  void theoDoiNen(Future<PhanHoiAiLuanSau> nen) {
    late final Future<void> theoDoi;
    theoDoi = nen
        .then<void>((_) {}, onError: (Object _, StackTrace _) {})
        .whenComplete(() => _nen.remove(theoDoi));
    _nen.add(theoDoi);
  }
}

class _DaHuyLuanSau implements Exception {
  const _DaHuyLuanSau();
}
