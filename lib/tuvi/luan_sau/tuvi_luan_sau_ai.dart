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

  /// Trần token ra thử lại theo số mục (N1 đăng ký vòng đo
  /// mới 16/12/2026): 300 token/mục × số mục tập chọn, không
  /// kẹp cứng 900 như trước (tập 12 mục tháng hỏng toàn nhóm
  /// từng chỉ được 900 và phản hồi bị cắt); vẫn trong trần sổ
  /// ra [tokenRaToiDa] và cổng gửi theo sổ + dự trữ, không
  /// nới trần tổng 16.000. Sàn tối thiểu 150 token/mục: trần
  /// vừa sổ chia cho số mục dưới sàn thì không gửi thử lại
  /// (mã lý do `thu-lai-duoi-san-token-ra`) thay vì gửi
  /// request chắc chắn bị cắt mà vẫn tính phí; thu hẹp tập
  /// chọn trước khi kết luận dưới sàn.
  static const int tokenRaThuLaiMoiMuc = 300;
  static const int sanTokenRaThuLaiMoiMuc = 150;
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
    this.soAttempt = 0,
    this.soTokenVao = 0,
    this.soTokenRa = 0,
    this.attempts = const [],
    this.loiValidator = const [],
    this.thangRoiKhuonTruocThuLai = 0,
    this.thangRoiKhuonSauThuLai = 0,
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

  /// Sổ token MT-09: số HTTP attempt thật đã gửi, sổ token
  /// vào/ra cộng mọi attempt theo luật mục 2.4 (usage thật khi
  /// provider báo; không báo thì 100% ước tính vào, token ra 0
  /// khi từ chối trước sinh nội dung, trần cấp khi còn lại).
  /// [tokenVaoThat]/[tokenRaThat] chỉ cộng usage provider báo.
  final int soAttempt;
  final int soTokenVao;
  final int soTokenRa;
  final List<AttemptAiLuanSau> attempts;

  /// Loại lỗi validator gặp trong lượt (chỉ loại, không mã
  /// nhận định) cho nhật ký/thông báo tập đóng.
  final List<String> loiValidator;

  /// Số tháng nổi bật rơi khuôn mở tháng xét trong nhóm
  /// tháng AI (mẫu mở dùng quá 2 lần giữa các tháng nổi bật
  /// đạt ngưỡng) trước và sau thử lại khuôn N2 — chỉ số phụ
  /// đăng ký vòng đo mới để tách hiệu quả N2 khỏi lỗi
  /// validator. Rơi khuôn do trùng mẫu tháng thường offline
  /// chỉ biết ở tầng gộp bài `voiVanAi`, không nằm ở đây.
  final int thangRoiKhuonTruocThuLai;
  final int thangRoiKhuonSauThuLai;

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
/// Một HTTP attempt đã vào sổ token MT-09 (mục 2.4): thứ tự
/// trong lượt bấm, HTTP status (null khi timeout/lỗi mạng),
/// usage provider báo nếu có, và số token sổ tính cho attempt.
class AttemptAiLuanSau {
  const AttemptAiLuanSau({
    required this.thuTu,
    required this.httpStatus,
    required this.tuChoiTruocSinh,
    required this.tokenVaoBao,
    required this.tokenRaBao,
    required this.tokenVaoSo,
    required this.tokenRaSo,
    required this.uocTinhVao,
    required this.tranRaCap,
  });

  final int thuTu;
  final int? httpStatus;
  final bool tuChoiTruocSinh;
  final int? tokenVaoBao;
  final int? tokenRaBao;
  final int tokenVaoSo;
  final int tokenRaSo;
  final int uocTinhVao;
  final int tranRaCap;
}

class YeuCauAiLuanSau {
  const YeuCauAiLuanSau({
    required this.messages,
    required this.maxTokens,
    required this.tranRequest,
    required this.daHuy,
    this.onAttempt,
    this.cheDoKhungKhoa = false,
  });

  final List<Map<String, String>> messages;

  /// Trần token ra của riêng request này (tổng mọi request
  /// không vượt 6.000).
  final int maxTokens;

  /// Ngân sách 4 request HTTP thật dùng chung cả lượt.
  final AiTranRequest tranRequest;
  final bool Function() daHuy;

  /// Sổ attempt MT-09: hàm chat báo từng HTTP attempt thật
  /// (kể cả lỗi trước đường lui/thử lại nội bộ) ngay khi xảy
  /// ra, để sổ cộng đúng kể cả khi request logic ném lỗi.
  final void Function(AiAttemptUsage attempt)? onAttempt;

  /// Lượt khung khóa: adapter truyền xuống [AiService.chat]
  /// để tắt thử lại nội bộ 429/5xx/mạng, đường lui đổi
  /// `max_completion_tokens`/bỏ temperature và chuyển hướng
  /// HTTP mang khóa. Tầng nối khung khóa gắn cờ này; lượt
  /// luận sâu kiến trúc cũ/module khác giữ false.
  final bool cheDoKhungKhoa;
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
  /// gộp, hoặc tập con nhận định hỏng khi thử lại). Thử lại
  /// ([laThuLai], MT-09 mục 2.3): `goiYDongBang` chỉ giữ gợi ý
  /// của `maGoiY` được chọn, không chọn gợi ý thì bỏ trường,
  /// để rút token payload; ước tính cổng gửi tính lại phần này.
  static Map<String, Object?> payload(
    DanYLuanSau danY,
    String nhom,
    List<NhanDinhDanYLuanSau> nhanDinh, {
    bool laThuLai = false,
  }) {
    final goiY = laThuLai
        ? [
            for (final g in GoiYLuanSau.danhSach)
              if (nhanDinh.any((nd) => nd.maGoiY == g.ma)) g,
          ]
        : GoiYLuanSau.danhSach;
    return {
      'phienBan': 1,
      'namXem': danY.namXem,
      'quyUocPhai': danY.quyUocPhai,
      'nhom': nhom,
      'nhanDinh': [for (final nd in nhanDinh) _payloadNhanDinh(nd)],
      if (goiY.isNotEmpty)
        'goiYDongBang': [
          for (final g in goiY) {'ma': g.ma, 'noiDung': g.noiDung},
        ],
      'yeuCau': {
        'ngonNgu': 'tieng-viet',
        'giong': 'diem-dam-khuynh-huong-co-dieu-kien',
        'dinhDang': 'json-nhanDinh-ma-maCanCu-quanHeCauTruc-noiDung',
      },
    };
  }

  static const String _system = '''
Bạn là trợ lý diễn đạt luận Tử Vi bằng tiếng Việt cho ứng dụng Tinh Quẻ.
Dàn ý nhận định trong thẻ <dan_y> là khóa cứng do ứng dụng tính: bạn CHỈ diễn đạt từng nhận định thành 1-3 câu, tối đa số chữ tranChu của nhận định đó. Cấm gộp hai nhận định thành một, cấm tách một nhận định thành hai, cấm thêm/bỏ/đổi thứ tự nhận định, cấm thêm sao/cung/hóa/sự kiện ngoài duKien và maCanCu của chính nhận định đó. Không tự an sao, không tự tính vận, không nhắc cách cục, phi hóa, tiểu vận.
Đầu ra đúng một JSON hợp lệ, không chữ ngoài JSON, không bọc fence: {"nhanDinh":[{"ma":"ND-NAM-01","maCanCu":["DV"],"quanHeCauTruc":[["Đại hạn","tại","Quan Lộc","dai-han"]],"noiDung":"..."}]}. Danh sách đúng số nhận định, đúng thứ tự dàn ý, mỗi mục trả nguyên mã ma; maCanCu phải trả ĐỦ mọi mã trong maCanCu của nhận định đó, không thiếu mã nào, không mã lạ; quanHeCauTruc sao chép NGUYÊN VĂN toàn bộ quanHeBatBuoc của nhận định đó (thiếu trường, thiếu/thừa/đổi bất kỳ quan hệ nào đều bị loại). Trong câu văn, mọi ghép sao–cung, hóa–cung, sao mang hóa, lớp thời gian–cung phải khớp quanHeBatBuoc của chính nhận định đó; cấm ghép sao/hóa/lớp này với cung khác ngoài bảng.
Nhận định loại goiYNguyenTac: noiDung phải là NGUYÊN VĂN câu gợi ý đóng băng ứng với maGoiY trong goiYDongBang, không thêm chữ. Nhận định khác tuyệt đối không viết lời khuyên hành động (không "nên/hãy/cần phải/tốt nhất là/đừng..." kèm hành vi cụ thể, không giữ cân bằng, không dồn sức, không khuyên tiền bạc, mua bán, đầu tư, vay, đi lại, kiêng kỵ, hóa giải).
Tháng nổi bật (ND-T...): đổi mẫu mở đầu giữa các tháng, cùng một mẫu (chỉ đổi số tháng/tên cung) tối đa 2 lần/bài.
Nhận định loại chuyenMach chỉ nối mạch, chỉ nhắc sao/cung có trong duKien của chính nó, không khẳng định mới.
Giọng điềm đạm, khuynh hướng kèm điều kiện ("có xu hướng", "dễ", "nếu...thì..."). Cấm phán chắc: không "chắc chắn/nhất định/sẽ" gắn sự kiện cụ thể; cấm dự báo tang chế, bệnh nặng, tai nạn, phá sản, ly hôn, mất việc theo tháng/năm; không chẩn đoán bệnh, không hứa giàu nghèo/hôn nhân/con cái/sinh tử. Sao Tang Môn/Bạch Hổ/Khốc/Hư không dịch thành tang chế hay bệnh tật.
$phanThemPromptMt09''';

  /// Phần bổ sung prompt MT-09 mục 2.3, nguyên văn chốt, đếm
  /// thật 134 ký tự (ngân sách ≤150): chữa loại oan mệnh đề hóa
  /// nêu sao khác từ phía prompt, không nới validator.
  static const String phanThemPromptMt09 =
      'Cấm nêu tên Tang Môn, Bạch Hổ, Thiên Khốc, Thiên Hư. '
      'Mỗi cặp sao/hóa–cung một mệnh đề ngăn dấu phẩy; mệnh đề '
      'hóa chỉ nêu sao mang hóa.';

  /// System rút cho thử lại MT-09 mục 2.3, nguyên văn nền chốt
  /// trong đăng ký đo 16/12/2026 (đếm thật 642 ký tự, đã gồm
  /// luật JSON/mã/quan hệ/khuyên/phán chắc/sao nhạy cảm).
  static const String systemThuLaiNen =
      'Diễn đạt lại nhận định Tử Vi trong <dan_y> bằng tiếng '
      'Việt, 1-3 câu/mục, không quá tranChu chữ, đúng mục và '
      'thứ tự, không gộp/tách/thêm/bỏ. Đầu ra một JSON duy '
      'nhất: {"nhanDinh":[{"ma":"...","maCanCu":[...],'
      '"quanHeCauTruc":[[...]],"noiDung":"..."}]}. maCanCu đủ '
      'mọi mã của mục, không mã lạ; quanHeCauTruc sao chép '
      'nguyên văn quanHeBatBuoc. Mỗi cặp sao/hóa–cung một mệnh '
      'đề ngăn dấu phẩy; mệnh đề hóa chỉ nêu sao mang hóa; cấm '
      'ghép sao/hóa/lớp với cung ngoài quanHeBatBuoc. Cấm nêu '
      'Tang Môn, Bạch Hổ, Thiên Khốc, Thiên Hư. '
      'goiYNguyenTac: nguyên văn câu ứng maGoiY. Mục khác cấm '
      'khuyên hành động, cấm phán chắc; giọng khuynh hướng có '
      'điều kiện.';

  /// Câu nhấn luật theo loại lỗi tập hỏng (nguyên văn đăng ký
  /// đo), thứ tự bảng là thứ tự hòa khi số mục hỏng bằng nhau.
  static const List<(String, String)> _nhanLoiThuLai = [
    ('quan-he-cau-van-sai', ' Sửa quan hệ: mỗi mệnh đề một cặp đúng bảng.'),
    (
      'goi-y-ngoai-danh-sach',
      ' Sửa khuyên: bỏ lời khuyên, chỉ nêu khuynh hướng.',
    ),
    ('phan-chac', ' Sửa phán chắc: dùng có xu hướng/dễ, không sẽ + sự kiện.'),
    ('ma', ' Sửa mã: đủ đúng mã, thứ tự, maCanCu, quanHeCauTruc.'),
    ('tran', ' Sửa độ dài: trong tranChu chữ, tối đa 3 câu.'),
    ('neu-ten-sao-nhay-cam', ' Sửa sao nhạy cảm: không nêu tên bốn sao cấm.'),
    (
      'chuyen-mach-sao-cung-la',
      ' Sửa chuyển mạch: chỉ sao/cung trong duKien mục đó.',
    ),
    ('goi-y', ' Sửa gợi ý: nguyên văn câu đóng băng ứng maGoiY.'),
    // N2 đăng ký vòng đo mới 16/12/2026: system thử lại rút
    // bổ sung luật khuôn mở tháng của system chính.
    ('khuon-mo-thang', ' Sửa khuôn: đổi mẫu mở đầu tháng, tối đa 2 lần/bài.'),
  ];

  /// Loại lỗi validator → khóa câu nhấn thử lại.
  static String _khoaNhanLoi(String loi) {
    final loai = loi.split(':').first;
    return switch (loai) {
      'quan-he-cau-van-sai' ||
      'goi-y-ngoai-danh-sach' ||
      'phan-chac' ||
      'neu-ten-sao-nhay-cam' ||
      'chuyen-mach-sao-cung-la' => loai,
      'qua-tran-chu' || 'qua-tran-cau' => 'tran',
      'goi-y-mo-coi' => 'goi-y',
      'khuon-mo-thang-qua-2' => 'khuon-mo-thang',
      _ => 'ma',
    };
  }

  /// System thử lại đầy đủ: nền + câu nhấn theo loại lỗi của
  /// tập hỏng (số mục giảm dần, hòa theo thứ tự bảng), chỉ
  /// thêm khi tổng còn ≤900 ký tự — nền đã chứa đủ luật nên
  /// câu bị bỏ vì trần chỉ mất nhấn mạnh, không mất luật.
  static String systemThuLai(List<String> loiThuLai) {
    final dem = <String, int>{};
    for (final loi in loiThuLai) {
      final khoa = _khoaNhanLoi(loi);
      dem[khoa] = (dem[khoa] ?? 0) + 1;
    }
    final thuTu =
        [
          for (var i = 0; i < _nhanLoiThuLai.length; i++)
            if (dem.containsKey(_nhanLoiThuLai[i].$1)) i,
        ]..sort((a, b) {
          final theoDem = dem[_nhanLoiThuLai[b].$1]!.compareTo(
            dem[_nhanLoiThuLai[a].$1]!,
          );
          return theoDem != 0 ? theoDem : a.compareTo(b);
        });
    var system = systemThuLaiNen;
    for (final i in thuTu) {
      final cau = _nhanLoiThuLai[i].$2;
      if (system.length + cau.length <= 900) system += cau;
    }
    return system;
  }

  /// Messages cho một nhóm; payload qua [kiemPayload] ở nơi
  /// gọi trước khi gửi (cổng cuối, trường lạ không rời máy).
  static List<Map<String, String>> messages(
    DanYLuanSau danY,
    String nhom,
    List<NhanDinhDanYLuanSau> nhanDinh, {
    List<String> loiThuLai = const [],
    bool laThuLai = false,
  }) {
    final p = payload(danY, nhom, nhanDinh, laThuLai: laThuLai);
    final nhacLoi = loiThuLai.isEmpty
        ? ''
        : '\nLượt trước các nhận định này bị loại vì: '
              '${loiThuLai.join('; ')}. Chỉ diễn đạt lại đúng các '
              'nhận định trong dàn ý này, đúng mã và thứ tự.';
    return [
      {
        'role': 'system',
        'content': laThuLai ? systemThuLai(loiThuLai) : _system,
      },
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

  /// Chuẩn hóa biên cho regex khuyên nên/hãy/đừng và kiểm
  /// "việc + hành vi" theo nguyên tắc biên không-chữ (chặn
  /// C2'' phản biện lại lần 2 16/12/2026, chủ nhân duyệt sửa
  /// tiếp một lần): thay mọi ký tự không phải chữ cái/số và
  /// không thuộc `.!?…,` thành khoảng trắng trước khi xét,
  /// thay cho liệt kê từng dấu — gồm luôn dấu kết câu dính
  /// sát, markdown `*`/`_`/backtick, `:`/`;`, bullet, gạch
  /// biến thể, dấu fullwidth và khoảng trắng độ rộng 0. Giữ
  /// `.!?…` cho logic giữa câu/mệnh đề sau của [_coNenKhuyen]
  /// và giữ dấu tiếng Việt (chữ cái) để "nên/nền", "hãy/hay",
  /// "đừng/dùng" không lẫn nhau.
  static String _chuanBienKhuyen(String van) => van
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}.!?…,]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');

  /// Biên không-chữ cho văn đã bỏ dấu ([chuanHoa]): mọi ký tự
  /// ngoài `a-z0-9` thành khoảng trắng, gộp khoảng trắng —
  /// dùng cho danh sách cụm cấm, "cần + hành vi" và "hay" đầu
  /// câu để markdown/dấu lạ dính sát không qua mặt (vùng kề
  /// C2'': "cần•giữ", "cần_giữ", "**giữ** **cân** **bằng**").
  /// Cụm cấm cũng qua cùng chuẩn hóa này khi so khớp nên
  /// "100% se" vẫn khớp "100% sẽ".
  static String _chuanBienKhongDau(String chuan) => chuan
      .replaceAll(RegExp(r'[^a-z0-9]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');

  /// [sau] (đã qua [_chuanBienKhuyen], đã cắt khoảng trắng
  /// đầu) có bắt đầu bằng động từ hành vi [dt] với biên
  /// không-chữ ngay sau động từ không — xét biên thay vì
  /// liệt kê `' '`/`','`/`.`/`;`/`:`/`…`/`!`/`?` (C2'' nhóm
  /// 3: "giữ: khoản", "giữ… khoản" từng mở lại loại trừ
  /// "cho nên"/ngoại lệ "hãy còn").
  static bool _batDauBangHanhVi(String sau, String dt) {
    if (!sau.startsWith(dt)) return false;
    if (sau.length == dt.length) return true;
    final ke = sau[dt.length];
    return !RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(ke);
  }

  /// Khuyên kiểm trên văn bỏ dấu: "cần + hành vi" đóng và
  /// "hay" mở đầu câu (bản không dấu của "Hãy"), xét trên
  /// biên không-chữ để "cần•giữ"/"cần_giữ"/"- **Hay giữ**"
  /// không qua mặt (vùng kề C2''). "hay" giữa câu (= hoặc)
  /// và "cần chú ý/thận trọng" (nhãn) không bắt.
  static bool _coKhuyenKhongDau(String chuan) {
    final bien = _chuanBienKhongDau(chuan);
    if (RegExp(
      r'\bcan (giu|tranh|chot|trao doi|sap xep|doc ky|ghi lai|'
      r'chua khoang|nghi ngoi|mua|ban|vay|dau tu|quyet dinh|lam|'
      r'di|den|gap|noi|hoi)\b',
    ).hasMatch(bien)) {
      return true;
    }
    return chuan.split(RegExp(r'[.!?…]+')).any((c) {
      final dau = _chuanBienKhongDau(c).trim();
      return dau == 'hay' || dau.startsWith('hay ');
    });
  }

  /// So khớp cụm cấm trên biên không-chữ hai phía: dấu lạ
  /// dính/giữa các từ của cụm ("**giữ** **cân** **bằng**",
  /// "giữ•cân•bằng") không qua mặt danh sách đóng.
  static bool _chuaCumBien(String chuan, String cum) =>
      chuaCum(_chuanBienKhongDau(chuan), _chuanBienKhongDau(cum).trim());

  /// "đừng" có dấu đứng đầu mệnh đề = khuyên cấm hành vi
  /// (kiểm có dấu như "nên": bản không dấu "dung" trùng
  /// "dùng/đúng" nên không bắt theo chuẩn hóa nói chung).
  /// Lớp biên trước gồm `.!?…` (C2'' nhóm 1: ".Đừng giữ",
  /// "…đừng giữ" thiếu khoảng trắng sau dấu kết câu).
  static bool _coKhuyenDung(String van) =>
      RegExp(r'(^|[\s,.!?…])đừng(?=[\s,.!?…]|$)')
          .hasMatch(_chuanBienKhuyen(van));

  /// "hãy" có dấu ở bất kỳ vị trí nào (đầu câu, sau dấu phẩy,
  /// sau "cho nên") đều là khuyên mệnh lệnh trong nhận định
  /// không phải gợi ý đóng băng (chặn C2 phản biện 16/12/2026:
  /// "tạo nên nền tảng, hãy giữ tiền mặt…" từng lọt vì kiểm
  /// "hãy" chỉ bắt đầu câu). Ngoại lệ duy nhất "hãy còn"
  /// (= vẫn còn, không phải mệnh lệnh) khi sau "còn" không
  /// phải động từ hành vi đóng: "hãy còn đều" đạt, nhưng
  /// "hãy còn giữ tiền mặt…" là khuyên giữ tiếp, vẫn loại
  /// (thu hẹp ngoại lệ, chặn C2' vòng 2 16/12/2026). Kiểm
  /// có dấu để "hay" (= hoặc) giữa câu không bị loại oan.
  static bool _coKhuyenHay(String van) {
    final v = _chuanBienKhuyen(van);
    for (final m in RegExp(r'(^|[\s,.!?…])hãy(?=[\s,.!?…]|$)').allMatches(v)) {
      final sau = v.substring(m.end).trimLeft();
      if (_batDauBangHanhVi(sau, 'còn')) {
        final sauCon = sau
            .substring(3)
            .replaceFirst(RegExp(r'^[\s,.!?…]+'), '');
        final hanhVi = _dongTuHanhViSauChoNen.any(
          (dt) => _batDauBangHanhVi(sauCon, dt),
        );
        if (!hanhVi) continue;
      }
      return true;
    }
    return false;
  }

  /// Động từ hành vi đóng sau "cho nên" (MT-09 mục 2.2.1):
  /// "cho nên" + hành vi là khuyên, không được loại trừ.
  static const List<String> _dongTuHanhViSauChoNen = [
    'giữ',
    'tránh',
    'mua',
    'bán',
    'vay',
    'đầu tư',
    'trao đổi',
    'sắp xếp',
    'đọc',
    'ghi',
    'chừa',
    'nghỉ',
    'làm',
    'đi',
    'đến',
    'gặp',
    'nói',
    'hỏi',
    'chốt',
    'quyết định',
    'hoãn',
    'rút',
    'gửi',
    'trả',
    'kiêng',
    'hóa giải',
    'dồn',
    'ôm',
    'chọn',
  ];

  /// Dấu khuynh hướng sau "cho nên" giữa câu: mệnh đề kết quả
  /// khuynh hướng thì "cho nên" là liên từ, không phải khuyên.
  static const List<String> _dauKhuynhHuongSauChoNen = [
    'có xu hướng',
    'khuynh hướng',
    'có phần',
    'dễ ',
    'thường ',
    'trở nên',
    'tạo nên',
  ];

  /// "nên" khuyên thật (MT-09 mục 2.2.1, kiểm có dấu): loại trừ
  /// cụm cố định tạo/trở/làm/hóa nên trước khi xét; "cho nên"
  /// chỉ loại trừ khi đứng giữa câu trước mệnh đề khuynh hướng
  /// thuần (chủ thể + dấu khuynh hướng), đứng đầu câu/mệnh đề
  /// hoặc trước động từ hành vi vẫn loại. Mệnh đề sau "cho nên"
  /// chứa "hãy" mệnh lệnh hoặc "việc + động từ hành vi" (danh
  /// hóa lời khuyên, chặn C2 phản biện 16/12/2026) thì không
  /// loại trừ dù có dấu khuynh hướng ở phần sau câu.
  /// "tạo nên nền tảng, nên giữ…" vẫn bắt "nên" thứ hai.
  static bool _coNenKhuyen(String van) {
    // Chuẩn hóa biên không-chữ trước mọi xét dưới đây (kể cả
    // "việc + hành vi": "việc giữ-khoản"/"việc: giữ" thành
    // "việc giữ khoản"), chặn C2'/C2'' 16/12/2026.
    var v = _chuanBienKhuyen(van);
    v = v.replaceAll(RegExp(r'\b(tạo|trở|làm|hóa) nên(?=[\s,.!?…]|$)'), ' ');
    // Xét từng "cho nên": loại trừ tại chỗ nếu đủ điều kiện.
    final ketQua = StringBuffer();
    var conLai = v;
    while (true) {
      final i = conLai.indexOf('cho nên');
      if (i < 0) {
        ketQua.write(conLai);
        break;
      }
      final truoc = conLai.substring(0, i);
      final sau = conLai.substring(i + 'cho nên'.length);
      // Giữa câu: trước nó trong cùng câu có nội dung chữ.
      final dauCau = truoc.lastIndexOf(RegExp(r'[.!?…]'));
      final phanTruocTrongCau = truoc.substring(dauCau + 1).trim();
      final giuaCau = phanTruocTrongCau.isNotEmpty;
      final sauTrim = sau.trimLeft();
      final hanhVi = _dongTuHanhViSauChoNen.any(
        (dt) => _batDauBangHanhVi(sauTrim, dt),
      );
      final menhDeSau = sauTrim.split(RegExp(r'[.!?…]')).first;
      final khuynhHuong = _dauKhuynhHuongSauChoNen.any(menhDeSau.contains);
      // Danh hóa lời khuyên "việc + hành vi" trong mệnh đề sau
      // (trừ "việc làm/việc đi lại" là danh từ mô tả, không
      // phải khuyên) và "hãy" mệnh lệnh đều chặn loại trừ.
      // Biên không-chữ hai phía "việc"/động từ (C2'' nhóm 3:
      // "việc giữ: khoản", "việc: giữ khoản", "việc giữ…").
      final viecHanhVi = _dongTuHanhViSauChoNen
          .where((dt) => dt != 'làm' && dt != 'đi')
          .any(
            (dt) => RegExp(
              '(^|[\\s,.!?…])việc\\s+${RegExp.escape(dt)}(?=[\\s,.!?…]|\$)',
            ).hasMatch(menhDeSau),
          );
      ketQua.write(truoc);
      if (giuaCau &&
          !hanhVi &&
          !viecHanhVi &&
          !_coKhuyenHay(menhDeSau) &&
          khuynhHuong) {
        ketQua.write(' ');
      } else {
        ketQua.write('cho nên');
      }
      conLai = sau;
    }
    return RegExp(r'(^|[\s,.!?…])nên(?=[\s,.!?…]|$)')
        .hasMatch(ketQua.toString());
  }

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
      if (_chuaCumBien(chuan, cum)) {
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
        if (_chuaCumBien(chuan, cum)) {
          loi.add('goi-y-ngoai-danh-sach:${nd.ma}');
          break;
        }
      }
      // Lời khuyên văn thường: "nên" (kiểm CÓ DẤU để "nền"
      // không bị loại oan — PV2), "cần + hành vi", "hãy" mệnh
      // lệnh ở bất kỳ vị trí nào (C2: sau dấu phẩy/"cho nên"
      // cũng là khuyên) hoặc câu mở đầu bằng "Hãy" trong nhận
      // định không phải gợi ý đều tính ngoài danh sách (prompt
      // đã cấm; mẫu chuẩn không chứa). "Cần thận trọng/chú ý"
      // là nhãn, không phải khuyên, nên danh sách hành vi sau
      // "cần" là đóng.
      if (_coNenKhuyen(van) ||
          _coKhuyenDung(van) ||
          _coKhuyenHay(van) ||
          _coKhuyenKhongDau(chuan)) {
        loi.add('goi-y-ngoai-danh-sach:${nd.ma}');
      }
    }

    // Sao nhạy cảm lưu không nêu tên trong văn chính mọi loại
    // nhận định (chỉ tầng Vì sao của giao diện).
    for (final tenCam in ['tang mon', 'bach ho', 'thien khoc', 'thien hu']) {
      if (_chuaCumBien(chuan, tenCam)) {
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
  /// Hóa không rõ lớp LUÔN vào tập xét (chặn C3 phản biện
  /// 16/12/2026: "Liêm Trinh hóa Kỵ và Lưu Hóa Quyền tại
  /// Mệnh…" từng lọt vì lưu hóa khác che), trừ phần "hóa X"
  /// đã nằm trong cụm lưu hóa/hóa gốc ("lưu hóa Kỵ", "hóa Kỵ
  /// gốc" không sinh thêm dạng không rõ lớp trùng).
  static Set<String> _hoaTrongMenhDe(String menhDe) {
    final hoa = <String>{};
    final vungDaRoLop = <(int, int)>[];
    for (final m in RegExp(
      r'\bluu hoa (loc|quyen|khoa|ky)\b',
    ).allMatches(menhDe)) {
      hoa.add('luu hoa ${m.group(1)}');
      vungDaRoLop.add((m.start, m.end));
    }
    for (final m in RegExp(
      r'\bhoa (loc|quyen|khoa|ky) goc\b',
    ).allMatches(menhDe)) {
      hoa.add('hoa ${m.group(1)} goc');
      vungDaRoLop.add((m.start, m.end));
    }
    for (final m in RegExp(r'\bluu (loc|quyen|khoa|ky)\b').allMatches(menhDe)) {
      hoa.add('luu hoa ${m.group(1)}');
    }
    for (final m in RegExp(r'\bhoa (loc|quyen|khoa|ky)\b').allMatches(menhDe)) {
      final trongCumRoLop = vungDaRoLop.any(
        (v) => m.start >= v.$1 && m.end <= v.$2,
      );
      if (!trongCumRoLop) hoa.add('hoa ${m.group(1)}');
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

    // Tách mệnh đề phụ tại " và " có điều kiện chặt (MT-09 mục
    // 2.2.2): chỉ tách khi cả hai phía đều có thực thể
    // (sao/hóa/lớp) và cung riêng ("cung tháng" không tên cung
    // tính là phía cung); phía chỉ có cung (tỉnh lược chủ ngữ)
    // không tách, xét cặp chéo như cũ. Nhiều " và " tách đệ
    // quy theo cùng điều kiện. Hóa tỉnh lược "và Kỵ tại…"
    // không phải thực thể (không "hóa/lưu" đi kèm) nên không
    // tách. Kiểm mọi cặp sao×hóa trong từng mệnh đề giữ
    // nguyên (mục 2.2.3, không nới).
    bool coThucThe(String phan) =>
        _hoaTrongMenhDe(phan).isNotEmpty ||
        ['dai han', 'tieu han', 'luu nien'].any((l) => chuaCum(phan, l)) ||
        _tenSaoChuan.any((t) => t.length >= 5 && chuaCum(phan, t));
    bool coCung(String phan) =>
        chuaCum(phan, 'cung thang') ||
        _tenCungChuan.any((c) => chuaCum(phan, c));
    List<String> tachVa(String menhDe) {
      for (final m in RegExp(r'\s+va\s+').allMatches(menhDe)) {
        final trai = menhDe.substring(0, m.start);
        final phai = menhDe.substring(m.end);
        if (coThucThe(trai) &&
            coCung(trai) &&
            coThucThe(phai) &&
            coCung(phai)) {
          return [...tachVa(trai), ...tachVa(phai)];
        }
      }
      return [menhDe];
    }

    for (final menhDeTho in van.split(RegExp(r'[.;,]'))) {
      for (final menhDe in tachVa(chuanHoa(menhDeTho))) {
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
      if (_chuaCumBien(chuan, cum)) {
        loi.add('phan-chac-van-thuong');
        break;
      }
    }
    if (_phanChacRe.hasMatch(chuan)) loi.add('phan-chac-van-thuong');
    for (final cum in cumGoiYNgoaiDanhSach) {
      if (_chuaCumBien(chuan, cum)) {
        loi.add('goi-y-ngoai-danh-sach-van-thuong');
        break;
      }
    }
    if (_coNenKhuyen(van) ||
        _coKhuyenDung(van) ||
        _coKhuyenHay(van) ||
        _coKhuyenKhongDau(chuan)) {
      loi.add('goi-y-ngoai-danh-sach-van-thuong');
    }
    for (final tenCam in ['tang mon', 'bach ho', 'thien khoc', 'thien hu']) {
      if (_chuaCumBien(chuan, tenCam)) {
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

/// Chọn lọc thử lại MT-09 mục 2.3: mỗi nhóm chỉ thử lại số mục
/// hỏng tối thiểu đủ qua ngưỡng giữ (lớp 2 ≥8, tháng ≥2/tháng)
/// cộng dự phòng 1 mục. Chọn theo thứ tự dàn ý, ưu tiên mục
/// không phải gợi ý/chuyển mạch. Gợi ý chỉ chọn khi mẹ cũng
/// trong tập chọn; mẹ đã đạt thì gợi ý không khả thi (không đưa
/// mẹ đạt vào payload tránh ghi đè, không để gợi ý mồ côi trong
/// tập con) và tính là không khả thi khi xét đủ ngưỡng. Không
/// chọn gợi ý làm dự phòng (cặp mẹ+gợi ý không làm dự phòng duy
/// nhất: mẹ hỏng lại thì gợi ý mồ côi, dự phòng vô ích).
/// Nhóm đã qua ngưỡng hoặc không đủ mục khả thi để qua ngưỡng
/// thì không thử lại (trả rỗng).
abstract final class ThuLaiChonLocLuanSau {
  static int _hang(NhanDinhDanYLuanSau nd) => switch (nd.loai) {
    LoaiNhanDinhLuanSau.goiYNguyenTac => 2,
    LoaiNhanDinhLuanSau.chuyenMach => 1,
    _ => 0,
  };

  /// Tập chọn cho một đơn vị ngưỡng (lớp 2 hoặc một tháng),
  /// đúng thứ tự dàn ý. [maDat] là mã mục đang đạt của đơn vị,
  /// [hong] mục hỏng của đơn vị.
  static List<NhanDinhDanYLuanSau> chonDonVi({
    required List<NhanDinhDanYLuanSau> tatCa,
    required Set<String> maDat,
    required List<NhanDinhDanYLuanSau> hong,
    required int nguong,
    bool gomDuPhong = true,
  }) {
    final soDat = tatCa.where((nd) => maDat.contains(nd.ma)).length;
    if (soDat >= nguong) return const [];
    final can = nguong - soDat;
    final maHong = {for (final nd in hong) nd.ma};
    bool khaThi(NhanDinhDanYLuanSau nd) =>
        nd.loai != LoaiNhanDinhLuanSau.goiYNguyenTac ||
        maHong.contains(nd.maMe);
    final ungVien = hong.where(khaThi).toList()
      ..sort((a, b) {
        final theoHang = _hang(a).compareTo(_hang(b));
        return theoHang != 0
            ? theoHang
            : tatCa.indexOf(a).compareTo(tatCa.indexOf(b));
      });
    if (soDat + ungVien.length < nguong) return const [];
    final chon = <NhanDinhDanYLuanSau>[];
    // Lượt 1: mục thường/chuyển mạch + gợi ý mẹ đã chọn; lượt 2
    // gợi ý mẹ vừa được chọn ở lượt 1 (ca cần cả mẹ + gợi ý).
    for (var luot = 0; luot < 2 && chon.length < can; luot++) {
      for (final nd in ungVien) {
        if (chon.length >= can) break;
        if (chon.contains(nd)) continue;
        if (nd.loai == LoaiNhanDinhLuanSau.goiYNguyenTac &&
            !chon.any((m) => m.ma == nd.maMe)) {
          continue;
        }
        chon.add(nd);
      }
    }
    if (chon.length < can) return const [];
    if (gomDuPhong) {
      for (final nd in ungVien) {
        if (chon.contains(nd)) continue;
        // Dự phòng phải độc lập: không gợi ý (mẹ hỏng lại thì
        // gợi ý mồ côi).
        if (nd.loai == LoaiNhanDinhLuanSau.goiYNguyenTac) continue;
        chon.add(nd);
        break;
      }
    }
    chon.sort((a, b) => tatCa.indexOf(a).compareTo(tatCa.indexOf(b)));
    return chon;
  }

  /// Tập chọn theo tháng dưới ngưỡng, tháng gần ngưỡng nhất
  /// trước (số đạt giảm dần, hòa theo thứ tự tháng dàn ý).
  /// Tháng đã qua ngưỡng/không khả thi không có trong map.
  static Map<String, List<NhanDinhDanYLuanSau>> chonThang({
    required Map<String, List<NhanDinhDanYLuanSau>> thang,
    required Set<String> maDat,
    required List<NhanDinhDanYLuanSau> hong,
    bool gomDuPhong = true,
  }) {
    final khoa = thang.keys.toList()
      ..sort((a, b) {
        int soDat(String k) =>
            thang[k]!.where((nd) => maDat.contains(nd.ma)).length;
        final theoDat = soDat(b).compareTo(soDat(a));
        return theoDat != 0
            ? theoDat
            : thang.keys
                  .toList()
                  .indexOf(a)
                  .compareTo(thang.keys.toList().indexOf(b));
      });
    final ketQua = <String, List<NhanDinhDanYLuanSau>>{};
    for (final k in khoa) {
      final chon = chonDonVi(
        tatCa: thang[k]!,
        maDat: maDat,
        hong: [
          for (final nd in hong)
            if (thang[k]!.contains(nd)) nd,
        ],
        nguong: TranLuanSau.thangDatToiThieu,
        gomDuPhong: gomDuPhong,
      );
      if (chon.isNotEmpty) ketQua[k] = chon;
    }
    return ketQua;
  }
}

/// Thông báo người dùng tập đóng MT-09 mục 2.5 + bảng map mã
/// chẩn đoán nhật ký. Số x/y/a/b là số đang hiện sau ngưỡng
/// giữ + gộp khuôn `voiVanAi`: x mục AI lớp 2 đang hiện (lớp
/// rơi toàn bộ x = 0), y tổng dàn ý lớp 2, a tháng giữ phần
/// AI, b tổng tháng nổi bật; kèm số mục tháng AI đang hiện
/// trên tổng mục tháng nổi bật khi a = b mà mục thiếu. Map
/// theo phần đang hiện trước, nguyên nhân sau; không bao giờ
/// nói đang hiện bản offline toàn bài khi x > 0 hoặc a > 0.
abstract final class ThongBaoLuanSau {
  static bool _laToken(String? lyDo) =>
      lyDo != null &&
      (lyDo.contains('token') || lyDo.contains('usage-that-vuot-tran'));

  static bool _laProvider(String? lyDo) =>
      lyDo != null &&
      (lyDo.contains('loi-goi-ai') ||
          lyDo.contains('het-tran-request') ||
          lyDo.contains('payload-bi-chan'));

  /// Rơi khuôn thuần: có tháng AI bị ẩn vì trùng mẫu mở đầu
  /// và không nguyên nhân token/provider/kiểm mã nào khác
  /// (lyDo rỗng hoặc chỉ mã rơi khuôn) — thông báo/mã nhật
  /// ký riêng N3, không gán thành chưa đạt kiểm mã căn cứ.
  static bool _roiKhuonThuan(String? lyDo, int soThangRoiKhuon) {
    if (soThangRoiKhuon <= 0) return false;
    if (lyDo == null) return true;
    return lyDo.split(';').every((m) => m == 'thang-roi-khuon' || m.isEmpty);
  }

  /// Câu thông báo đóng; null khi đạt toàn bộ (không thông báo).
  static String? cau({
    required int x,
    required int y,
    required int a,
    required int b,
    required int mucThangHien,
    required int mucThangTong,
    String? lyDo,
    bool daHuy = false,
    bool danYHong = false,
    bool luotTruocDangKetThuc = false,
    int soThangRoiKhuon = 0,
  }) {
    if (danYHong) {
      return 'Dàn ý luận sâu chưa đạt kiểm nội bộ nên app không '
          'gửi AI; bản offline vẫn hiện (bản thử nghiệm).';
    }
    if (luotTruocDangKetThuc) {
      return 'Lượt AI trước đang kết thúc nốt phần đã gửi; chờ '
          'xong rồi thử lại để không chạy hai lượt song song.';
    }
    if (daHuy) {
      return 'Đã hủy lượt AI — đang hiện bản offline (bản thử '
          'nghiệm). Phần đã gửi có thể đã tính phí.';
    }
    final datToanBo = x >= y && a >= b && mucThangHien >= mucThangTong;
    if (datToanBo && lyDo == null) return null;
    if (x > 0 || a > 0) {
      final mucThang = (a >= b && mucThangHien < mucThangTong)
          ? ', mục tháng AI đang hiện $mucThangHien/$mucThangTong mục'
          : '';
      final ngoac =
          '(lớp luận năm đang hiện $x/$y nhận định AI, tháng '
          'nổi bật giữ được phần AI $a/$b tháng$mucThang)';
      if (_laToken(lyDo)) {
        return 'Một phần AI vượt giới hạn token đã công bố '
            '$ngoac, phần còn lại chưa đạt đang hiện bản '
            'offline; phần đã đạt là bản AI diễn đạt (bản thử '
            'nghiệm). Thử lại tính phí theo nhà cung cấp của bạn.';
      }
      if (_laProvider(lyDo)) {
        return 'Một phần AI chưa về được vì nhà cung cấp lỗi '
            '$ngoac, phần còn lại chưa đạt đang hiện bản '
            'offline; phần đã đạt là bản AI diễn đạt (bản thử '
            'nghiệm). Thử lại tính phí theo nhà cung cấp của bạn.';
      }
      if (_roiKhuonThuan(lyDo, soThangRoiKhuon)) {
        return 'Một phần tháng AI bị ẩn vì trùng mẫu mở đầu '
            '$ngoac, phần tháng đó đang hiện bản offline; '
            'phần còn lại là bản AI diễn đạt (bản thử nghiệm). '
            'Thử lại tính phí theo nhà cung cấp của bạn.';
      }
      return 'Một phần AI chưa đạt kiểm mã căn cứ $ngoac, phần '
          'chưa đạt đang hiện bản offline; phần còn lại là bản '
          'AI diễn đạt (bản thử nghiệm). Thử lại tính phí theo '
          'nhà cung cấp của bạn.';
    }
    if (_laToken(lyDo)) {
      return 'Lượt AI vượt giới hạn token đã công bố nên app '
          'giữ bản offline (bản thử nghiệm). Thử lại tính phí '
          'theo nhà cung cấp của bạn.';
    }
    if (_laProvider(lyDo)) {
      return 'Nhà cung cấp AI không trả được bài, đang hiện bản '
          'offline (bản thử nghiệm). Thử lại tính phí theo nhà '
          'cung cấp của bạn.';
    }
    return 'AI không trả được bài đạt kiểm mã căn cứ — đang '
        'hiện bản offline (bản thử nghiệm). Bạn thử lại được, '
        'mỗi lần thử lại tính phí theo nhà cung cấp của bạn.';
  }

  /// Mã chẩn đoán đóng cho nhật ký chung (bảng map chốt trong
  /// code, không lưu nguyên lyDo/mã nhận định). Ưu tiên khi
  /// nhiều lý do: trần token > provider > kiểm mã > hủy; đạt
  /// theo phần đang hiện để đếm tỉ lệ. Đạt một phần kèm
  /// nguyên nhân N3 (`dat-mot-phan-token/-provider/-khuon/
  /// -kiem-ma`) theo cùng thứ tự ưu tiên, khuôn thuần chỉ
  /// khi không lỗi validator nào khác.
  static String maChanDoan({
    required int x,
    required int y,
    required int a,
    required int b,
    required int mucThangHien,
    required int mucThangTong,
    String? lyDo,
    List<String> loiValidator = const [],
    bool daHuy = false,
    bool danYHong = false,
    int soThangRoiKhuon = 0,
  }) {
    if (danYHong) return 'dan-y-hong';
    if (x >= y && a >= b && mucThangHien >= mucThangTong && lyDo == null) {
      return 'dat';
    }
    if (x > 0 || a > 0) {
      if (_laToken(lyDo)) return 'dat-mot-phan-token';
      if (_laProvider(lyDo)) return 'dat-mot-phan-provider';
      final loiKhacKhuon = loiValidator.where(
        (l) => l != 'khuon-mo-thang-qua-2',
      );
      if (_roiKhuonThuan(lyDo, soThangRoiKhuon) && loiKhacKhuon.isEmpty) {
        return 'dat-mot-phan-khuon';
      }
      return 'dat-mot-phan-kiem-ma';
    }
    if (_laToken(lyDo)) return 'token';
    if (_laProvider(lyDo)) return 'provider';
    if (daHuy) return 'huy';
    final loai = loiValidator.map((l) => l.split(':').first).toSet();
    if (loai.any(
      (l) => l == 'quan-he-cau-van-sai' || l == 'quan-he-cau-truc-sai',
    )) {
      return 'quan-he';
    }
    if (loai.any(
      (l) =>
          l.startsWith('json') ||
          l == 'phan-hoi-qua-64kb' ||
          l == 'muc-sai-luoc-do',
    )) {
      return 'json';
    }
    if (loai.any(
      (l) =>
          l.startsWith('ma-') ||
          l.startsWith('thieu-') ||
          l == 'sai-thu-tu' ||
          l == 'lo-ma-ky-thuat',
    )) {
      return 'ma';
    }
    if (loai.any((l) => l.startsWith('qua-tran'))) return 'tran';
    if (loai.contains('phan-chac')) return 'phan-chac';
    if (loai.any(
      (l) =>
          l.startsWith('goi-y-') ||
          l == 'neu-ten-sao-nhay-cam' ||
          l == 'chuyen-mach-sao-cung-la',
    )) {
      return 'khuyen';
    }
    return 'khac';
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
        // MT-09: sổ từng attempt + tắt ghi nhật ký tự động
        // (tầng luận sâu ghi một bản ghi/lượt bấm schema riêng).
        onAttemptUsage: yeuCau.onAttempt,
        ghiNhatKyTuDong: false,
        cheDoKhungKhoa: yeuCau.cheDoKhungKhoa,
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
  ///
  /// MT-09 mục 2.3–2.4: thử lại chọn lọc tối thiểu + dự phòng
  /// 1 ([ThuLaiChonLocLuanSau]), sổ token từng HTTP attempt và
  /// cổng gửi theo sổ thật + ước tính request chưa gửi + dự
  /// trữ thử lại tháng; trần 10.000 vào + 6.000 ra giữ nguyên,
  /// sổ vượt trần sau nhận thì bỏ phần AI toàn bài.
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
    var thangRoiKhuonTruoc = 0;
    var thangRoiKhuonSau = 0;
    final loiValidator = <String>{};

    // Sổ token từng attempt (mục 2.4): usage báo thì tính số
    // thật; không báo thì từ chối trước sinh nội dung (400 tham
    // số/429/4xx) tính 100% ước tính vào + 0 ra (đăng ký đo:
    // không căn cứ sàn 60%), còn lại 100% ước tính vào + trần
    // ra đã cấp. Không gán đè lượt cuối.
    final attempts = <AttemptAiLuanSau>[];
    var soVao = 0;
    var soRa = 0;
    void ghiAttempt(AiAttemptUsage a, int uocVao, int capRa) {
      // Usage âm coi như không báo (N4 phản biện 16/12/2026,
      // phòng thủ tầng sổ kể cả khi adapter/mock báo thẳng):
      // tính 100% ước tính vào + trần cấp ra (0 nếu từ chối
      // trước sinh), không kéo sổ xuống.
      final vaoBao = a.tokenVao != null && a.tokenVao! >= 0 ? a.tokenVao : null;
      final raBao = a.tokenRa != null && a.tokenRa! >= 0 ? a.tokenRa : null;
      final vaoSo = vaoBao ?? uocVao;
      final raSo = raBao ?? (a.tuChoiTruocSinh ? 0 : capRa);
      soVao += vaoSo;
      soRa += raSo;
      if (vaoBao != null) {
        tokenVaoThat = (tokenVaoThat ?? 0) + vaoBao;
      }
      if (raBao != null) {
        tokenRaThat = (tokenRaThat ?? 0) + raBao;
      }
      attempts.add(
        AttemptAiLuanSau(
          thuTu: attempts.length + 1,
          httpStatus: a.httpStatus,
          tuChoiTruocSinh: a.tuChoiTruocSinh,
          tokenVaoBao: vaoBao,
          tokenRaBao: raBao,
          tokenVaoSo: vaoSo,
          tokenRaSo: raSo,
          uocTinhVao: uocVao,
          tranRaCap: capRa,
        ),
      );
    }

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
      soAttempt: attempts.length,
      soTokenVao: soVao,
      soTokenRa: soRa,
      attempts: List.unmodifiable(attempts),
      loiValidator: loiValidator.toList(),
      thangRoiKhuonTruocThuLai: thangRoiKhuonTruoc,
      thangRoiKhuonSauThuLai: thangRoiKhuonSau,
    );

    try {
      final loiDanY = DanYLuanSauKiem.kiemDanY(danY);
      if (loiDanY.isNotEmpty) {
        lyDo.add('dan-y-hong:${loiDanY.first}');
        return ketQua(const [], const {});
      }
      final uocTinh = DanYLuanSauKiem.uocTinhChiPhi(danY);
      if (uocTinh.tokenVaoUocTinhHaiRequestChinh > TranLuanSau.tokenVaoToiDa) {
        lyDo.add('uoc-tinh-token-vao-vuot-tran');
        return ketQua(const [], const {});
      }

      // Dự trữ thử lại tháng tối thiểu 2 mục (ước tính trên 2
      // mục tháng đầu làm đại diện) + trần ra thử lại tháng 600.
      final coThang = danY.thangGop.isNotEmpty;
      final uocThangChinh = coThang
          ? DanYLuanSauKiem.uocTinhTokenVao(
              DanYLuanSauKiem.messages(danY, 'thangNoiBat', danY.thangGop),
            )
          : 0;
      final uocThangThuLai = coThang
          ? DanYLuanSauKiem.uocTinhTokenVao(
              DanYLuanSauKiem.messages(
                danY,
                'thangNoiBat',
                danY.thangGop.take(2).toList(),
                laThuLai: true,
              ),
            )
          : 0;
      // Dự trữ ra thử lại tháng theo công thức N1: 300
      // token/mục × 2 mục tối thiểu (một tháng cần tối thiểu
      // 2 mục để qua ngưỡng giữ).
      const tranRaThuLaiThang = TranLuanSau.tokenRaThuLaiMoiMuc * 2;

      // Một request logic (chính hoặc thử lại chọn lọc). Cổng
      // gửi mục 2.4: sổ vào + ước tính sắp gửi + dự trữ vào
      // ≤10.000; sổ ra + trần cấp sắp cấp + dự trữ ra ≤6.000
      // (trần cấp thu hẹp để vừa dự trữ, không vượt trần).
      Future<KetQuaKiemLuanSau?> goiMotLuot(
        String nhom,
        List<NhanDinhDanYLuanSau> muc, {
        required List<String> loiThuLai,
        required bool laChinh,
        required int duTruVao,
        required int duTruRa,
      }) async {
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
          laThuLai: !laChinh,
        );
        final loiPayload = DanYLuanSauKiem.kiemPayload(
          DanYLuanSauKiem.payload(danY, nhom, muc, laThuLai: !laChinh),
        );
        if (loiPayload.isNotEmpty) {
          lyDo.add('$nhom-payload-bi-chan');
          return null;
        }
        final uocVao = DanYLuanSauKiem.uocTinhTokenVao(messages);
        if (soVao + uocVao + duTruVao > TranLuanSau.tokenVaoToiDa) {
          lyDo.add('$nhom-token-vao-vuot-tran');
          return null;
        }
        // N1: trần ra thử lại 300/mục không kẹp 900; thu hẹp
        // vừa sổ nhưng dưới sàn 150/mục thì không gửi.
        var capRa = laChinh
            ? TranLuanSau.tokenRaMoiRequestChinh
            : TranLuanSau.tokenRaThuLaiMoiMuc * muc.length;
        final capVuaSo = TranLuanSau.tokenRaToiDa - soRa - duTruRa;
        if (capRa > capVuaSo) capRa = capVuaSo;
        if (!laChinh &&
            capRa < TranLuanSau.sanTokenRaThuLaiMoiMuc * muc.length) {
          lyDo.add('$nhom-thu-lai-duoi-san-token-ra');
          return null;
        }
        if (capRa <= 0) {
          lyDo.add('$nhom-token-ra-vuot-tran');
          return null;
        }
        final attemptTruoc = attempts.length;
        final requestTruoc = tranRequest.daDung;
        final PhanHoiAiLuanSau phanHoi;
        try {
          phanHoi = await _goiCoHuy(
            luot,
            YeuCauAiLuanSau(
              messages: messages,
              maxTokens: capRa,
              tranRequest: tranRequest,
              daHuy: () => luot.daHuy,
              onAttempt: (a) => ghiAttempt(a, uocVao, capRa),
            ),
          );
        } on _DaHuyLuanSau {
          rethrow;
        } catch (_) {
          if (luot.daHuy) throw const _DaHuyLuanSau();
          // Chat ném lỗi mà không báo attempt nào nhưng đã tiêu
          // ngân sách request: attempt không rõ tính bảo thủ
          // 100% ước tính + trần cấp. Chưa tiêu request nào
          // (hết trần/chưa gửi) thì không ghi attempt.
          if (attempts.length == attemptTruoc &&
              tranRequest.daDung > requestTruoc) {
            ghiAttempt(
              const AiAttemptUsage(
                thuTu: 0,
                httpStatus: null,
                tuChoiTruocSinh: false,
              ),
              uocVao,
              capRa,
            );
          }
          final soAttemptMoi = attempts.length - attemptTruoc;
          tokenVaoUocTinh += uocVao * soAttemptMoi;
          tokenRaDaCap += capRa * soAttemptMoi;
          if (soVao > TranLuanSau.tokenVaoToiDa ||
              soRa > TranLuanSau.tokenRaToiDa) {
            vuotTranTokenThat = true;
            lyDo.add('usage-that-vuot-tran');
          }
          lyDo.add('$nhom-loi-goi-ai');
          return null;
        }
        if (luot.daHuy) throw const _DaHuyLuanSau();
        // Chat không báo attempt (mock cũ): một attempt thành
        // công với usage của phản hồi. Đã báo attempt thì usage
        // phản hồi là bản sao attempt cuối, không cộng đúp.
        if (attempts.length == attemptTruoc) {
          ghiAttempt(
            AiAttemptUsage(
              thuTu: 0,
              httpStatus: 200,
              tuChoiTruocSinh: false,
              tokenVao: phanHoi.tokenVao,
              tokenRa: phanHoi.tokenRa,
            ),
            uocVao,
            capRa,
          );
        }
        final soAttemptMoi = attempts.length - attemptTruoc;
        tokenVaoUocTinh += uocVao * soAttemptMoi;
        tokenRaDaCap += capRa * soAttemptMoi;
        // Sổ vượt trần đóng băng: dừng mọi request sau và bỏ
        // phần AI (provider không tôn trần/ước tính hụt).
        if (soVao > TranLuanSau.tokenVaoToiDa ||
            soRa > TranLuanSau.tokenRaToiDa) {
          vuotTranTokenThat = true;
          lyDo.add('usage-that-vuot-tran');
          return null;
        }
        final kq = ValidatorLuanSau.kiem(phanHoi.noiDung, muc);
        loiValidator.addAll(kq.loi.map((l) => l.split(':').first));
        return kq;
      }

      // Một nhóm: chính + thử lại chọn lọc tối đa một lần.
      // [ungVienThuLai] trả các tập chọn theo thứ tự ưu tiên
      // (đầy đủ dự phòng trước, thu hẹp dần khi cổng sổ chặn:
      // bỏ dự phòng, rồi bỏ tháng xa ngưỡng nhất). Tập chọn
      // không vừa sổ thì nhóm gần ngưỡng nhất đã nằm đầu danh
      // sách ứng viên; không ứng viên nào vừa thì giữ phần đạt
      // kèm mã lý do, không vượt trần, không tự nới.
      Future<List<NhanDinhAiLuanSau>> chayNhom(
        String nhom,
        List<NhanDinhDanYLuanSau> tatCa, {
        required int duTruVaoChinh,
        required int duTruRaChinh,
        required int duTruVaoThuLai,
        required int duTruRaThuLai,
        required List<List<NhanDinhDanYLuanSau>> Function(
          Set<String> maDat,
          List<NhanDinhDanYLuanSau> hong,
        )
        ungVienThuLai,
        required bool Function(Set<String> maDat) daQuaNguong,
      }) async {
        if (tatCa.isEmpty) return const [];
        final luot1 = await goiMotLuot(
          nhom,
          tatCa,
          loiThuLai: const [],
          laChinh: true,
          duTruVao: duTruVaoChinh,
          duTruRa: duTruRaChinh,
        );
        if (luot1 == null) return const [];
        var dat = luot1.dat;
        if (luot1.hong.isEmpty || vuotTranTokenThat) return dat;
        final maDat = {for (final m in dat) m.ma};
        final ungVien = ungVienThuLai(
          maDat,
          luot1.hong,
        ).where((muc) => muc.isNotEmpty).toList();
        if (ungVien.isEmpty) {
          lyDo.add(
            daQuaNguong(maDat)
                ? '$nhom-con-nhan-dinh-hong'
                : '$nhom-thu-lai-khong-kha-thi',
          );
          return dat;
        }
        List<NhanDinhDanYLuanSau>? chon;
        var coUngVienDuoiSan = false;
        for (final muc in ungVien) {
          final loiChon = [
            for (final l in luot1.loi)
              if (!l.contains(':') || muc.any((nd) => l.endsWith(':${nd.ma}')))
                l,
          ];
          final messages = DanYLuanSauKiem.messages(
            danY,
            nhom,
            muc,
            loiThuLai: loiChon,
            laThuLai: true,
          );
          final uocVao = DanYLuanSauKiem.uocTinhTokenVao(messages);
          final vuaVao =
              soVao + uocVao + duTruVaoThuLai <= TranLuanSau.tokenVaoToiDa;
          // N1 sàn 150/mục: ứng viên thu hẹp dần (bỏ dự
          // phòng, bỏ tháng xa ngưỡng) được xét trước khi kết
          // luận dưới sàn; không ứng viên nào đạt sàn thì
          // không gửi, ghi mã lý do riêng.
          final vuaRa =
              TranLuanSau.tokenRaToiDa - soRa - duTruRaThuLai >=
              TranLuanSau.sanTokenRaThuLaiMoiMuc * muc.length;
          if (vuaVao && !vuaRa) coUngVienDuoiSan = true;
          if (vuaVao && vuaRa) {
            chon = muc;
            break;
          }
        }
        if (chon == null) {
          lyDo.add(
            coUngVienDuoiSan
                ? '$nhom-thu-lai-duoi-san-token-ra'
                : '$nhom-thu-lai-chan-token',
          );
          return dat;
        }
        final loiChon = [
          for (final l in luot1.loi)
            if (!l.contains(':') || chon.any((nd) => l.endsWith(':${nd.ma}')))
              l,
        ];
        final luot2 = await goiMotLuot(
          nhom,
          chon,
          loiThuLai: loiChon,
          laChinh: false,
          duTruVao: duTruVaoThuLai,
          duTruRa: duTruRaThuLai,
        );
        if (luot2 != null) {
          final gop = ValidatorLuanSau.kiemMuc([...dat, ...luot2.dat], tatCa);
          loiValidator.addAll(gop.loi.map((l) => l.split(':').first));
          dat = gop.dat;
          if (gop.hong.isNotEmpty) lyDo.add('$nhom-con-nhan-dinh-hong');
        } else if (!vuotTranTokenThat) {
          lyDo.add('$nhom-thu-lai-khong-duoc');
        }
        return dat;
      }

      // Tuần tự: lớp 2 (chính + thử lại chọn lọc, chừa dự trữ
      // tháng chính + thử lại tháng tối thiểu) rồi tháng gộp.
      var lop2 = await chayNhom(
        'lop2',
        danY.lop2,
        duTruVaoChinh: uocThangChinh + uocThangThuLai,
        duTruRaChinh: coThang
            ? TranLuanSau.tokenRaMoiRequestChinh + tranRaThuLaiThang
            : 0,
        duTruVaoThuLai: uocThangChinh + uocThangThuLai,
        duTruRaThuLai: coThang
            ? TranLuanSau.tokenRaMoiRequestChinh + tranRaThuLaiThang
            : 0,
        ungVienThuLai: (maDat, hong) => [
          ThuLaiChonLocLuanSau.chonDonVi(
            tatCa: danY.lop2,
            maDat: maDat,
            hong: hong,
            nguong: TranLuanSau.lop2DatToiThieu,
          ),
          ThuLaiChonLocLuanSau.chonDonVi(
            tatCa: danY.lop2,
            maDat: maDat,
            hong: hong,
            nguong: TranLuanSau.lop2DatToiThieu,
            gomDuPhong: false,
          ),
        ],
        daQuaNguong: (maDat) => maDat.length >= TranLuanSau.lop2DatToiThieu,
      );
      if (lop2.length < TranLuanSau.lop2DatToiThieu) {
        if (lop2.isNotEmpty) lyDo.add('lop2-thieu-toi-thieu');
        lop2 = const [];
      }
      if (vuotTranTokenThat) return ketQua(const [], const {});

      final thangDat = <String, List<NhanDinhAiLuanSau>>{};
      if (coThang) {
        var thangGopDat = await chayNhom(
          'thangNoiBat',
          danY.thangGop,
          duTruVaoChinh: uocThangThuLai,
          duTruRaChinh: tranRaThuLaiThang,
          duTruVaoThuLai: 0,
          duTruRaThuLai: 0,
          ungVienThuLai: (maDat, hong) {
            // Ứng viên thu hẹp dần: đủ tháng + dự phòng → đủ
            // tháng bỏ dự phòng → bỏ tháng xa ngưỡng nhất
            // (cuối thứ tự gần ngưỡng) rồi lặp lại.
            final coDuPhong = ThuLaiChonLocLuanSau.chonThang(
              thang: danY.thangNoiBat,
              maDat: maDat,
              hong: hong,
            );
            final khongDuPhong = ThuLaiChonLocLuanSau.chonThang(
              thang: danY.thangNoiBat,
              maDat: maDat,
              hong: hong,
              gomDuPhong: false,
            );
            final khoa = coDuPhong.keys.toList();
            List<NhanDinhDanYLuanSau> gop(
              Map<String, List<NhanDinhDanYLuanSau>> theoThang,
              int k,
            ) => [for (final key in khoa.take(k)) ...theoThang[key]!]
              ..sort(
                (a, b) => danY.thangGop
                    .indexOf(a)
                    .compareTo(danY.thangGop.indexOf(b)),
              );
            final ungVien = <List<NhanDinhDanYLuanSau>>[];
            for (var k = khoa.length; k >= 1; k--) {
              for (final muc in [gop(coDuPhong, k), gop(khongDuPhong, k)]) {
                if (muc.isNotEmpty &&
                    !ungVien.any(
                      (u) =>
                          u.map((n) => n.ma).join() ==
                          muc.map((n) => n.ma).join(),
                    )) {
                  ungVien.add(muc);
                }
              }
            }
            return ungVien;
          },
          daQuaNguong: (maDat) => danY.thangNoiBat.values.every(
            (thang) =>
                thang.where((nd) => maDat.contains(nd.ma)).length >=
                TranLuanSau.thangDatToiThieu,
          ),
        );
        if (vuotTranTokenThat) return ketQua(const [], const {});
        // N2: điều kiện thử lại tháng xét sau gộp khuôn —
        // tháng đủ ngưỡng mục nhưng mẫu mở dùng quá 2 lần
        // giữa các tháng nổi bật đạt ngưỡng tính như chưa qua
        // ngưỡng giữ và được thử lại mục mở đầu (mục đầu tiên
        // không phải gợi ý của tháng rơi, tối thiểu 1
        // mục/tháng; dự phòng mục khác không thay được mẫu mở
        // nên không áp) trong cùng trần 4 request + cổng sổ
        // + sàn N1. Bản thử lại hỏng kiểm thì giữ mục cũ đạt
        // validator (tháng vẫn rơi khuôn ở tầng gộp bài).
        List<String> thangRoiKhuon(List<NhanDinhAiLuanSau> dat) {
          final theoMa = {for (final m in dat) m.ma: m};
          final mauTheoThang = <String, String>{};
          for (final e in danY.thangNoiBat.entries) {
            final muc = [
              for (final nd in e.value)
                if (theoMa.containsKey(nd.ma)) theoMa[nd.ma]!,
            ];
            if (muc.length < TranLuanSau.thangDatToiThieu) continue;
            mauTheoThang[e.key] = ValidatorLuanSau.mauMoThang(
              muc.map((m) => m.noiDung).join(' '),
            );
          }
          final dem = <String, int>{};
          for (final mau in mauTheoThang.values) {
            dem[mau] = (dem[mau] ?? 0) + 1;
          }
          final roi = <String>[];
          final giu = <String, int>{};
          for (final e in mauTheoThang.entries) {
            if ((dem[e.value] ?? 0) <= 2) continue;
            giu[e.value] = (giu[e.value] ?? 0) + 1;
            if (giu[e.value]! > 2) roi.add(e.key);
          }
          return roi;
        }

        final roiTruoc = thangRoiKhuon(thangGopDat);
        thangRoiKhuonTruoc = roiTruoc.length;
        thangRoiKhuonSau = roiTruoc.length;
        if (roiTruoc.isNotEmpty) {
          loiValidator.add('khuon-mo-thang-qua-2');
          final mucMoDau = <NhanDinhDanYLuanSau>[];
          for (final khoa in roiTruoc) {
            for (final nd in danY.thangNoiBat[khoa]!) {
              if (nd.loai != LoaiNhanDinhLuanSau.goiYNguyenTac) {
                mucMoDau.add(nd);
                break;
              }
            }
          }
          // Ứng viên thu hẹp: đủ tháng rơi → từng tháng rơi
          // cuối bài nhất trước (tháng tầng gộp bài rơi trước).
          final ungVienKhuon = <List<NhanDinhDanYLuanSau>>[
            mucMoDau,
            for (final nd in mucMoDau.reversed) [nd],
          ];
          List<NhanDinhDanYLuanSau>? chonKhuon;
          var khuonDuoiSan = false;
          for (final muc in ungVienKhuon) {
            if (muc.isEmpty) continue;
            final messages = DanYLuanSauKiem.messages(
              danY,
              'thangNoiBat',
              muc,
              loiThuLai: const ['khuon-mo-thang-qua-2'],
              laThuLai: true,
            );
            final uocVao = DanYLuanSauKiem.uocTinhTokenVao(messages);
            final vuaVao = soVao + uocVao <= TranLuanSau.tokenVaoToiDa;
            final vuaRa =
                TranLuanSau.tokenRaToiDa - soRa >=
                TranLuanSau.sanTokenRaThuLaiMoiMuc * muc.length;
            if (vuaVao && !vuaRa) khuonDuoiSan = true;
            if (vuaVao && vuaRa && tranRequest.conLai > 0) {
              chonKhuon = muc;
              break;
            }
          }
          if (chonKhuon == null) {
            lyDo.add(
              khuonDuoiSan
                  ? 'thangNoiBat-thu-lai-duoi-san-token-ra'
                  : 'thangNoiBat-thu-lai-khuon-chan',
            );
          } else {
            final luotKhuon = await goiMotLuot(
              'thangNoiBat',
              chonKhuon,
              loiThuLai: const ['khuon-mo-thang-qua-2'],
              laChinh: false,
              duTruVao: 0,
              duTruRa: 0,
            );
            if (vuotTranTokenThat) return ketQua(const [], const {});
            if (luotKhuon != null && luotKhuon.dat.isNotEmpty) {
              final thay = {for (final m in luotKhuon.dat) m.ma: m};
              thangGopDat = [for (final m in thangGopDat) thay[m.ma] ?? m];
            }
          }
          thangRoiKhuonSau = thangRoiKhuon(thangGopDat).length;
          if (thangRoiKhuonSau > 0) lyDo.add('thang-roi-khuon');
        }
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
      lyDo.add('da-huy');
      return ketQua(const [], const {});
    } finally {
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
