import 'dart:convert';

import '../../core/ai/ai_service.dart';
import '../ai/tuvi_ai_an_toan.dart';
import '../ai/tuvi_ai_kiem.dart';
import '../model/ten_tieng_viet.dart';
import 'tuvi_luan_sau_ai.dart';
import 'tuvi_luan_sau_khung_khoa.dart';
import 'tuvi_luan_sau_offline.dart';

/// Lõi A′ viết trọn mục + sửa nhắm mục gắn cờ (nghiên cứu hướng
/// AI luận sâu mới 17/12/2026, mục 4/6/9–12 thay thế mâu thuẫn;
/// chủ nhân duyệt A′ đo lá giả + rủi ro thực thể đã lọc).
///
/// Chỉ lõi thuần cho vòng đo lá giả: KHÔNG nối UI/production/
/// đồng ý thật, không tự gọi provider (nơi gọi cấp [ChatAiLuanSauFn]
/// qua AiService hiện có). Engine dựng đúng 15 mục (11 slot lớp 2
/// + 4 tháng tổng hợp Hướng A) từ [BaiKhungKhoa]; mỗi mục mã
/// M01..M15, ý chính engine ([KhungKhoa.gachYChinh]), căn cứ E
/// dạng `M03-E2` từ [KhungKhoa.gachCanCu] (thực thể + quan hệ +
/// chiều suy được), allowlist thực thể trích từ căn cứ + ý chính
/// bằng danh sách thực thể đóng hiện có của validator khung khóa
/// (tên sao/cung/hóa/chi/can + cụm thực thể đóng). Provenance chỉ
/// văn engine tự viết: payload không tên/ngày sinh/giới/toàn bộ
/// 12 cung, không văn CC BY-NC. Mục thiếu căn cứ (vd chuyển mạch)
/// fail-closed: không gửi AI, hiện offline của mục đó.
///
/// Lịch tối đa 4 request: 1 lớp 2, 2 tháng, 3 sửa đúng mục gắn cờ
/// validator/thiếu, 4 retry mục còn hỏng. Mỗi câu đúng một mã E
/// thuộc mục, cấm câu tổng hợp đa căn cứ. JSON đóng, validator cơ
/// học [ValidatorAPhay], fallback từng mục offline, sổ trần cứng
/// 10.000 vào + 6.000 ra = 16.000/4 request kể sửa/retry, bound
/// max_tokens + ước input bảo thủ trước gọi, provider không usage
/// fail-closed (bỏ phản hồi + dừng gọi), hủy giữ mục đã đạt.
/// Prompt không few-shot/RAG. Nhật ký chỉ mã lỗi đóng
/// ([APhayMaLoi]), không log payload/văn.

/// Một câu AI viết, gắn đúng một mã căn cứ của mục. Câu đã đạt
/// trong [KetQuaAPhay.cauTheoMuc] là bản đã kiểm + chuẩn hóa
/// ([chuanHoaVanAPhay]): NFC, gỡ ký tự format/ẩn/bidi/điều
/// khiển, gộp khoảng trắng — [KetQuaAPhay.vanHien] dựng đúng từ
/// bản này, không dựng từ văn thô provider trả.
class CauAPhay {
  const CauAPhay({required this.maE, required this.noiDung});
  final String maE;
  final String noiDung;
}

/// Chuẩn hóa văn câu AI trước kiểm + trước hiện: gỡ ký tự
/// format Cf/zero-width/bidi (qua [ValidatorDoanNoi.goKyTuFormat]),
/// ký tự điều khiển C0/C1/DEL và variation selector, chuẩn hóa
/// NFC tiếng Việt, gộp mọi khoảng trắng thành một dấu cách.
/// Văn hiện không còn ký tự ẩn/bidi nào.
String chuanHoaVanAPhay(String van) => ValidatorDoanNoi.chuanHoaNfc(
  ValidatorDoanNoi.goKyTuFormat(
    van,
  ).replaceAll(RegExp(r'[\u0000-\u001F\u007F-\u009F\u034F\uFE00-\uFE0F]'), ' '),
).replaceAll(RegExp(r'\s+'), ' ').trim();

/// Một attempt của lượt A′ ghi vào kết quả/hồ sơ đo: HTTP
/// attempt thật (kể lỗi) hoặc lỗi trước gửi ([truocGui] = true,
/// [httpStatus] null, không tính request HTTP, không bịa status).
/// Usage ghi nguyên số provider báo (null/0/âm = bất thường,
/// service fail-closed dừng gọi, mã `provider-khong-usage`).
class AttemptAPhay {
  const AttemptAPhay({
    required this.chiSoRequest,
    required this.thuTu,
    required this.httpStatus,
    required this.tuChoiTruocSinh,
    this.tokenVao,
    this.tokenRa,
    this.timeout = false,
    this.bodyVuotTran = false,
    this.truocGui = false,
    this.moHo = false,
  });

  /// Request logic 0..3 (R1 lớp 2, R2 tháng, R3 sửa, R4 retry).
  final int chiSoRequest;
  final int thuTu;
  final int? httpStatus;
  final bool tuChoiTruocSinh;
  final int? tokenVao;
  final int? tokenRa;
  final bool timeout;
  final bool bodyVuotTran;

  /// Lỗi trước khi gửi HTTP (không attempt nào được báo): phân
  /// biệt với attempt lỗi có response; không tính sổ token.
  final bool truocGui;

  /// Lỗi transport mơ hồ: request có thể đã tới provider nhưng
  /// không nhận được phản hồi/usage xác định. Khác hẳn
  /// [truocGui] (chắc chắn chưa gửi): service dừng gọi ngay,
  /// không tiếp tục request sau như lỗi trước gửi, và tính
  /// attempt này vào số request để không vượt trần khi chạy lại.
  final bool moHo;

  /// Usage hợp lệ: cả hai phía có mặt và > 0. Thiếu/0/âm (và
  /// thập phân ở tầng parse provider, về đây thành null) đều
  /// bất thường.
  bool get usageHopLe =>
      tokenVao != null && tokenVao! > 0 && tokenRa != null && tokenRa! > 0;
}

/// Nơi gọi ném lỗi này khi transport mơ hồ (đã gửi/ có thể đã
/// gửi tới provider nhưng mất phản hồi, timeout sau gửi, cầu nối
/// đứt giữa chừng): service ghi attempt [AttemptAPhay.moHo], mã
/// `transport-mo-ho` và dừng gọi toàn lượt — không coi là
/// `loi-truoc-gui` để gọi tiếp request sau.
class LoiTransportMoHoAPhay implements Exception {
  const LoiTransportMoHoAPhay();
  @override
  String toString() => 'LoiTransportMoHoAPhay';
}

/// Đếm chữ theo khoảng trắng (snapshot/rubric dùng cùng cách):
/// chuỗi rỗng = 0.
int demChuAPhay(String van) =>
    van.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

/// Một thành phần chung của gói văn đầy đủ theo đúng thứ tự
/// hiện bài: mục slot AI (`loai: muc`, [maMuc] M01..M15) hoặc
/// khung gợi ý nguyên tắc không slot (`loai: nguyen-tac`,
/// [goiYNguyenTac] nguyên văn đóng băng). Hai bản văn giám khảo
/// dùng chung mọi thành phần này, chỉ khác văn đoạn từng mục.
class ThanhPhanVanAPhay {
  const ThanhPhanVanAPhay({
    required this.loai,
    required this.nhan,
    this.maMuc,
    this.gachYChinh = '',
    this.gachCanCuHienThi = const [],
    this.goiYNguyenTac = '',
  });
  final String loai;
  final String? maMuc;
  final String nhan;
  final String gachYChinh;
  final List<String> gachCanCuHienThi;
  final String goiYNguyenTac;

  /// Số chữ thành phần chung (nhãn + gạch ý + gạch căn cứ hiển
  /// thị + gợi ý nguyên tắc), không gồm văn đoạn.
  int get chuThanhPhanChung =>
      demChuAPhay(nhan) +
      demChuAPhay(gachYChinh) +
      gachCanCuHienThi.fold<int>(0, (t, g) => t + demChuAPhay(g)) +
      demChuAPhay(goiYNguyenTac);
}

/// Một căn cứ E của mục: văn gạch căn cứ engine + thực thể trích
/// được + quan hệ/chiều suy cơ học từ chính gạch căn cứ.
class CanCuAPhay {
  const CanCuAPhay({
    required this.ma,
    required this.noiDung,
    required this.noiDungGui,
    required this.thucThe,
    required this.allowlistChuan,
    required this.quanHe,
    required this.chieu,
  });
  final String ma;

  /// Gạch căn cứ engine nguyên văn (nội bộ, không gửi nguyên
  /// trạng nếu chứa sao nhạy cảm).
  final String noiDung;

  /// Bản gửi provider + gói giám khảo chấm: sao nhạy cảm
  /// Tang Môn/Bạch Hổ/Thiên Khốc/Thiên Hư (+ biến thể rút gọn/
  /// không dấu/có Lưu) đã lọc/đổi thành cụm `mặt nhạy cảm`.
  /// Validator kiểm theo đúng bản này (gói gửi = gói kiểm).
  final String noiDungGui;

  /// Thực thể (dạng hiển thị) trích từ [noiDungGui], không còn
  /// sao nhạy cảm.
  final List<String> thucThe;

  /// Allowlist thực thể dạng chuẩn của riêng căn cứ này (trích
  /// từ [noiDungGui], gồm thực thể trần có ngữ cảnh/viết hoa).
  /// Câu gắn E chỉ được nêu thực thể trong tập này cộng
  /// allowlist ý chính payload đã cắt của mục.
  final Set<String> allowlistChuan;

  /// Quan hệ suy được: `trung-lop`/`dong-tai-cung`/`luu-nam-xem`/
  /// `can-cu-engine`.
  final String quanHe;

  /// Chiều `thuan`/`vuong`/`trungTinh`: Hóa Kỵ → vướng, Hóa
  /// Lộc/Quyền/Khoa → thuận, còn lại theo phía mục.
  final String chieu;
}

/// Một mục A′ (M01..M15).
class MucAPhay {
  const MucAPhay({
    required this.ma,
    required this.nhom,
    required this.vai,
    required this.phia,
    required this.nhan,
    required this.yChinh,
    required this.yChinhPayload,
    required this.allowlistYChinhChuan,
    required this.canCu,
    required this.allowlistChuan,
    required this.allowlistHien,
    required this.doDaiMin,
    required this.doDaiMax,
    required this.vanOffline,
    required this.thang,
    this.gachCanCuHienThi = const [],
    this.doanOffline = '',
  });

  final String ma;

  /// `lop2` hoặc `thang`.
  final String nhom;
  final String vai;
  final String phia;
  final String nhan;

  /// Ý chính engine ([KhungKhoa.gachYChinh]) nguyên văn nội bộ.
  final String yChinh;

  /// Ý chính đúng bản gửi payload: lọc sao nhạy cảm + cắt tối đa
  /// 40 chữ ở biên câu. Validator xét nguồn này (gói gửi = gói
  /// kiểm), không xét phần ý chính đã cắt bỏ.
  final String yChinhPayload;

  /// Allowlist thực thể dạng chuẩn trích từ [yChinhPayload].
  final Set<String> allowlistYChinhChuan;
  final List<CanCuAPhay> canCu;

  /// Allowlist thực thể dạng chuẩn hóa bỏ dấu (validator dùng).
  final Set<String> allowlistChuan;

  /// Allowlist dạng hiển thị (payload gửi model).
  final List<String> allowlistHien;

  /// Phân tầng độ dài theo số E: 1E 45–70, 2E 70–105, ≥3E 90–140.
  final int doDaiMin;
  final int doDaiMax;

  /// Văn đoạn fallback offline của mục: đúng
  /// [KhungKhoa.doanNoiOffline], KHÔNG lặp gạch ý chính (gạch ý
  /// là thành phần chung riêng trong gói văn). Văn đoạn AI đạt
  /// thay đúng đoạn này, hai bản chỉ khác văn đoạn.
  final String vanOffline;
  final int? thang;

  /// Gạch căn cứ đúng bản hiển thị bài ([KhungKhoa.gachCanCu]
  /// nguyên văn, kể tên sao nhạy cảm nếu bài hiện có) — thành
  /// phần chung của gói văn, không phải bản gửi provider
  /// ([CanCuAPhay.noiDungGui] đã lọc).
  final List<String> gachCanCuHienThi;

  /// Đoạn nối offline đóng băng ([KhungKhoa.doanNoiOffline]);
  /// bằng [vanOffline] khi dựng từ khung khóa.
  final String doanOffline;

  /// Số chữ thành phần chung của mục (nhãn + gạch ý + gạch căn
  /// cứ hiển thị), không gồm văn đoạn/gợi ý nguyên tắc.
  int get chuThanhPhanChung =>
      demChuAPhay(nhan) +
      demChuAPhay(yChinh) +
      gachCanCuHienThi.fold<int>(0, (t, g) => t + demChuAPhay(g));

  /// Mục thiếu căn cứ fail-closed offline, không gửi AI.
  bool get coTheGui => canCu.isNotEmpty;
}

/// Toàn bài A′ dựng từ khung khóa + lỗi dựng (rỗng = đúng chuẩn
/// 11 lớp 2 + 4 tháng).
class BaiAPhay {
  const BaiAPhay({
    required this.muc,
    required this.loiDung,
    this.thanhPhanVan = const [],
  });
  final List<MucAPhay> muc;
  final List<String> loiDung;

  /// Gói văn đầy đủ theo thứ tự hiện: 15 mục slot xen khung gợi
  /// ý nguyên tắc không slot (lớp 2 + từng tháng). Snapshot/
  /// rubric dựng hai bản từ đây; rỗng chỉ khi dựng tay ngoài
  /// [DungAPhay].
  final List<ThanhPhanVanAPhay> thanhPhanVan;

  List<MucAPhay> get lop2 => [
    for (final m in muc)
      if (m.nhom == 'lop2') m,
  ];
  List<MucAPhay> get thang => [
    for (final m in muc)
      if (m.nhom == 'thang') m,
  ];

  /// Đúng 15 mục 11+4 mới đủ chuẩn đo; khác thì service
  /// fail-closed toàn bài offline, không gọi provider.
  bool get duChuan => loiDung.isEmpty && lop2.length == 11 && thang.length == 4;
}

/// Mã lỗi đóng của lõi A′ — nhật ký/báo cáo chỉ dùng các mã này,
/// không log payload/văn AI/văn căn cứ.
abstract final class APhayMaLoi {
  static const Set<String> tatCa = {
    'dat-du',
    'dat-mot-phan',
    'khong-dat',
    'dan-y-hong',
    'muc-thieu-can-cu',
    'json-hong',
    'provider-loi',
    'loi-truoc-gui',
    'transport-mo-ho',
    'provider-khong-usage',
    'vuot-so-token',
    'token-khong-du-bound',
    'het-tran-request',
    'da-huy',
    'validator-loai',
  };
}

/// Kết cục một lượt A′. [vanHien] mã mục → văn đang hiện (AI đạt
/// dựng từ [cauTheoMuc] đã chuẩn hóa, hoặc fallback offline của
/// mục); [cauTheoMuc] câu AI đã đạt theo mục kèm mã E từng câu
/// (snapshot chấm an toàn từng câu); [attempts] mọi attempt kể
/// lỗi trước gửi; [maAiDat] tập mục văn AI hiện; sổ token cộng
/// mọi HTTP attempt; [maLoi] mã đóng; [loiTheoMuc] mã validator
/// theo mục còn hỏng cuối lượt (không kèm văn).
class KetQuaAPhay {
  const KetQuaAPhay({
    required this.vanHien,
    required this.cauTheoMuc,
    required this.attempts,
    required this.maAiDat,
    required this.soRequest,
    required this.tokenVaoSo,
    required this.tokenRaSo,
    required this.tokenVaoBao,
    required this.tokenRaBao,
    required this.maLoi,
    required this.daHuy,
    required this.loiTheoMuc,
  });
  final Map<String, String> vanHien;

  /// Chỉ mục AI đạt mới có mặt; câu là bản đã kiểm/chuẩn hóa.
  final Map<String, List<CauAPhay>> cauTheoMuc;
  final List<AttemptAPhay> attempts;
  final Set<String> maAiDat;
  final int soRequest;
  final int tokenVaoSo;
  final int tokenRaSo;
  final int? tokenVaoBao;
  final int? tokenRaBao;
  final List<String> maLoi;
  final bool daHuy;
  final Map<String, List<String>> loiTheoMuc;
}

/// Danh sách thực thể đóng hiện có (cùng cách dựng
/// `ValidatorDoanNoi._tenThucThe`: sao nhiều token, cung, tứ hóa,
/// chi hiếm + chi trong cụm, can trong cụm, cụm thực thể đóng).
/// Dùng hai chiều: trích allowlist từ văn engine và bắt thực thể
/// ngoài allowlist trong văn AI.
abstract final class ThucTheDongAPhay {
  /// Cụm thực thể đóng bổ sung (lớp thời gian chuyên môn, viết
  /// tắt/cụm ghép) — cùng danh sách validator khung khóa.
  static const List<String> cumThucThe = [
    'dai han',
    'tieu han',
    'luu nien',
    'luu nguyet',
    'luu nhat',
    'dai van',
    'tieu van',
    'nien han',
    'nguyet han',
    'van han',
    'luu hoa',
    'tu hoa',
    'hoa loc',
    'hoa quyen',
    'hoa khoa',
    'hoa ky',
    'luu loc',
    'luu quyen',
    'luu khoa',
    'luu ky',
    'cung thang',
    'cung nam',
    'menh cung',
    'than cung',
    'cung menh',
    'cung than',
    'than cu',
    'vo chinh dieu',
    'chinh tinh',
    'phu tinh',
    'sao luu',
    'luu sao',
    'an sao',
    'la so',
    'tu vi',
    'tu an',
    'tuan khong',
    'triet lo',
    'an ngu',
    'xung chieu',
    'tam phuong',
    'cach cuc',
    'phi hoa',
    'dau quan',
    'ngu hanh',
    'am duong',
    'thien can',
    'dia chi',
    'can chi',
    'menh cuc',
    'cuc so',
    'tang mon',
    'bach ho',
    'thien khoc',
    'thien hu',
    'sao tot',
    'sao xau',
    'sao hung',
    'sao cat',
    'hung tinh',
    'cat tinh',
    'hoa giai han',
    'giai han',
    'han nam',
    'han thang',
    'loc ton',
    'quyen tinh',
    'khoa tinh',
    'ky tinh',
    'phuc tinh',
    'duc tinh',
    'sao benh',
    'sao tu',
    'sao thai',
    'sao duong',
    'sao suy',
    'sao mo',
    'sao tuyet',
  ];

  /// Sao nhạy cảm không nêu tên trong văn chính (quy ước offline
  /// hiện hành): cấm tuyệt đối trong văn AI kể cả khi lọt vào
  /// allowlist qua gạch căn cứ.
  static const Set<String> saoNhayCam = {
    'tang mon',
    'bach ho',
    'thien khoc',
    'thien hu',
  };

  /// Chuẩn hóa bỏ dấu → dạng hiển thị.
  static final Map<String, String> bangHienThi = () {
    final bang = <String, String>{};
    void them(String hienThi) {
      final chuan = chuanHoa(hienThi).trim();
      if (chuan.isNotEmpty) bang.putIfAbsent(chuan, () => hienThi);
    }

    for (final t in [...tenSao.values, ...tenSaoTuAn.values]) {
      if (chuanHoa(t).trim().contains(' ')) them(t);
    }
    for (final t in tenCung) {
      them('cung $t');
      if (chuanHoa(t).trim().contains(' ')) them(t);
    }
    for (final t in tenTuHoa) {
      them(t);
    }
    for (final t in const ['Sửu', 'Thìn', 'Tuất']) {
      them(t);
    }
    for (final t in tenChi) {
      for (final tienTo in const ['chi', 'năm', 'tháng', 'giờ', 'tuổi']) {
        them('$tienTo $t');
      }
    }
    for (final t in tenCan) {
      them('can $t');
      them('năm $t');
    }
    // Mọi cụm có dạng hiển thị tiếng Việt có dấu đúng chính tả
    // (allowlist gửi model không còn cụm bỏ dấu kiểu `tieu van`).
    const hienThiCum = {
      'dai han': 'đại hạn',
      'tieu han': 'tiểu hạn',
      'luu nien': 'lưu niên',
      'luu nguyet': 'lưu nguyệt',
      'luu nhat': 'lưu nhật',
      'dai van': 'đại vận',
      'tieu van': 'tiểu vận',
      'nien han': 'niên hạn',
      'nguyet han': 'nguyệt hạn',
      'van han': 'vận hạn',
      'luu hoa': 'lưu hóa',
      'tu hoa': 'tứ hóa',
      'hoa loc': 'Hóa Lộc',
      'hoa quyen': 'Hóa Quyền',
      'hoa khoa': 'Hóa Khoa',
      'hoa ky': 'Hóa Kỵ',
      'luu loc': 'Lưu Hóa Lộc',
      'luu quyen': 'Lưu Hóa Quyền',
      'luu khoa': 'Lưu Hóa Khoa',
      'luu ky': 'Lưu Hóa Kỵ',
      'cung thang': 'cung tháng',
      'cung nam': 'cung năm',
      'menh cung': 'Mệnh cung',
      'than cung': 'Thân cung',
      'cung menh': 'cung Mệnh',
      'cung than': 'cung Thân',
      'than cu': 'Thân cư',
      'vo chinh dieu': 'vô chính diệu',
      'chinh tinh': 'chính tinh',
      'phu tinh': 'phụ tinh',
      'sao luu': 'sao lưu',
      'luu sao': 'lưu sao',
      'an sao': 'an sao',
      'la so': 'lá số',
      'tu vi': 'Tử Vi',
      'tu an': 'tứ an',
      'tuan khong': 'Tuần Không',
      'triet lo': 'Triệt Lộ',
      'an ngu': 'án ngữ',
      'xung chieu': 'xung chiếu',
      'tam phuong': 'tam phương',
      'cach cuc': 'cách cục',
      'phi hoa': 'phi hóa',
      'dau quan': 'Đẩu Quân',
      'ngu hanh': 'ngũ hành',
      'am duong': 'âm dương',
      'thien can': 'thiên can',
      'dia chi': 'địa chi',
      'can chi': 'can chi',
      'menh cuc': 'mệnh cục',
      'cuc so': 'cục số',
      'tang mon': 'Tang Môn',
      'bach ho': 'Bạch Hổ',
      'thien khoc': 'Thiên Khốc',
      'thien hu': 'Thiên Hư',
      'sao tot': 'sao tốt',
      'sao xau': 'sao xấu',
      'sao hung': 'sao hung',
      'sao cat': 'sao cát',
      'hung tinh': 'hung tinh',
      'cat tinh': 'cát tinh',
      'hoa giai han': 'hóa giải hạn',
      'giai han': 'giải hạn',
      'han nam': 'hạn năm',
      'han thang': 'hạn tháng',
      'loc ton': 'Lộc Tồn',
      'quyen tinh': 'Quyền tinh',
      'khoa tinh': 'Khoa tinh',
      'ky tinh': 'Kỵ tinh',
      'phuc tinh': 'Phúc tinh',
      'duc tinh': 'Đức tinh',
      'sao benh': 'sao Bệnh',
      'sao tu': 'sao Tử',
      'sao thai': 'sao Thai',
      'sao duong': 'sao Dưỡng',
      'sao suy': 'sao Suy',
      'sao mo': 'sao Mộ',
      'sao tuyet': 'sao Tuyệt',
    };
    for (final cum in cumThucThe) {
      bang.putIfAbsent(cum, () => hienThiCum[cum] ?? cum);
    }
    // Tên cục đầy đủ + thực thể trần (dạng hiển thị; việc bắt
    // thực thể trần theo ngữ cảnh/viết hoa ở [trichTran], không
    // khớp chuỗi bỏ dấu trần trụi trong [trich]).
    for (final t in const [
      'Thủy Nhị Cục',
      'Mộc Tam Cục',
      'Kim Tứ Cục',
      'Thổ Ngũ Cục',
      'Hỏa Lục Cục',
      'Trường Sinh',
      'Mộc Dục',
      'Quan Đới',
      'Lâm Quan',
      'Đế Vượng',
    ]) {
      them(t);
    }
    for (final t in thucTheTranHienThi.values) {
      bang.putIfAbsent(chuanHoa(t).trim(), () => t);
    }
    bang.addAll(tranSaoCungHienThi);
    // Cụm mơ hồ bỏ dấu Tý/Tỵ và Kỷ/Kỵ không khớp qua bảng cụm:
    // trichTran phân biệt theo dấu gốc (khóa riêng bên dưới),
    // dạng không dấu trong ngữ cảnh chi/can/hóa vẫn bị gắn cờ
    // khóa mơ hồ/khóa ngữ cảnh, không mượn lẫn nhau.
    for (final khoaMoHo in const [
      'chi ty',
      'nam ty',
      'thang ty',
      'gio ty',
      'tuoi ty',
      'can ky',
      'nam ky',
    ]) {
      bang.remove(khoaMoHo);
    }
    bang.addAll(const {
      'ty-ty': 'Tý',
      'ty-ty-dot': 'Tỵ',
      'ty-mo-ho': 'Ty (không dấu, mơ hồ Tý/Tỵ)',
      'ky-ky': 'Kỷ',
      'ky-ky-dot': 'Kỵ',
      'ky-mo-ho': 'Ky (không dấu, mơ hồ Kỷ/Kỵ)',
    });
    return bang;
  }();

  /// Thực thể trần một token (dạng chuẩn bỏ dấu → hiển thị):
  /// cung Mệnh/Thân, 12 chi, 10 can, Lộc/Kỵ rút gọn, vòng
  /// trường sinh Bệnh/Thai/Tử/Suy/Mộ/Tuyệt/Dưỡng, Kình/Đà/
  /// Hỏa/Linh rút gọn, cục. Khóa `ty`/`ky` ở bảng này chỉ để
  /// tra dạng hiển thị mặc định; khóa chuẩn thật của Tý/Tỵ và
  /// Kỷ/Kỵ phân biệt dấu ở [trichTran] (`ty-ty`/`ty-ty-dot`,
  /// `ky-ky`/`ky-ky-dot`, không dấu = `ty-mo-ho`/`ky-mo-ho`).
  static final Map<String, String> thucTheTranHienThi = {
    'menh': 'Mệnh',
    'than': 'Thân',
    for (final t in tenChi) chuanHoa(t).trim(): t,
    for (final t in tenCan) chuanHoa(t).trim(): t,
    'loc': 'Lộc',
    'ky': 'Kỵ',
    'benh': 'Bệnh',
    'thai': 'Thai',
    'tu': 'Tử',
    'suy': 'Suy',
    'mo': 'Mộ',
    'tuyet': 'Tuyệt',
    'duong': 'Dưỡng',
    'kinh': 'Kình',
    'da': 'Đà',
    'hoa': 'Hỏa',
    'linh': 'Linh',
    'cuc': 'Cục',
  };

  /// Thực thể trần rút gọn chỉ tính trong ngữ cảnh `sao`/`cung`
  /// đứng ngay trước (kể ngăn dấu câu: `sao: Quyền`, `cung,Tài`):
  /// Quyền/Khoa/Tuần/Triệt/Kiếp/Xương/Khúc/Tật/Tài/Quan/Không.
  /// Viết hoa đứng riêng KHÔNG tính (tránh `Khoa học`, `Tài
  /// sản`, `Quan trọng`, `Tuần này`, `Không…` dương tính giả);
  /// cụm thường sau chúng ([_cumThuongSauTran]) cũng không tính
  /// kể cả sau sao/cung (`cung quan trọng` ≠ cung Quan).
  static const Map<String, String> tranSaoCungHienThi = {
    'quyen': 'Quyền',
    'khoa': 'Khoa',
    'tuan': 'Tuần',
    'triet': 'Triệt',
    'kiep': 'Kiếp',
    'xuong': 'Xương',
    'khuc': 'Khúc',
    'tat': 'Tật',
    'tai': 'Tài',
    'quan': 'Quan',
    'khong': 'Không',
  };

  /// Cụm thường chứa token trần nhưng không phải thực thể
  /// (`Bệnh tật`, `Thân thể`, `Cục diện`, `Hỏa hoạn`, `Mộ
  /// phần`, `Suy nghĩ`, `Kinh tế`, `Đà Lạt`, `Linh hoạt`…).
  /// Ngoài các cụm này, token trần viết hoa đúng dạng/toàn hoa/
  /// viết hoa không dấu kể cả ĐẦU CÂU đều tính thực thể (Bệnh/
  /// Thai/Tử/Thân/Hỏa/Mộ/Suy/Cục/Kình/Đà/Linh đầu câu không
  /// lọt nữa).
  static const Map<String, Set<String>> _cumThuongSauTran = {
    'tu': {'te', 'tuong', 'van', 'dien', 'ngu', 'nhien', 'do'},
    'than': {'the', 'thiet', 'quen', 'ai', 'nhan', 'sinh', 'tinh', 'trong'},
    'cuc': {'dien', 'bo', 'tong', 'han', 'ky', 'doan'},
    'hoa': {'giai', 'hop', 'chat', 'don', 'trang', 'hoan', 'toc', 'mu'},
    'benh': {'tat', 'vien', 'nhan', 'ly', 'an'},
    'thai': {'do', 'cuc', 'lan', 'san', 'nghen'},
    'mo': {'ho', 'uoc', 'man', 'phan', 'dao', 'ta'},
    'suy': {'nghi', 'doan', 'luan', 'xet', 'yeu', 'thoai'},
    'kinh': {'te', 'doanh', 'nghiem', 'phi', 'hoang', 'dien', 'phat'},
    'da': {'lat', 'nang', 'phan', 'so'},
    'linh': {'hoat', 'dong', 'tinh', 'thieng', 'hon'},
    // Cụm thường của trần sao/cung: chống dương tính giả kể cả
    // khi đứng sau sao/cung (`khoa học` là chốt cứng).
    'khoa': {'hoc', 'bang', 'thi', 'luan'},
    'quyen': {'luc', 'loi', 'han', 'nang'},
    'tuan': {'nay', 'sau', 'truoc', 'le', 'tra', 'hoan'},
    'triet': {'de', 'tieu', 'pha', 'san'},
    'kiep': {'nan', 'so', 'nguoi', 'song'},
    'xuong': {'song', 'khop', 'tuy', 'quai'},
    'khuc': {'nhac', 'quanh', 'queo', 'cua'},
    'tat': {'nguyen', 'ca', 'nhien', 'thanh'},
    'tai': {'san', 'chinh', 'nguyen', 'lieu', 'nang', 'khoan', 'phu', 'tro'},
    'quan': {'trong', 'tam', 'he', 'diem', 'niem', 'sat', 'ly', 'chuc'},
    'khong': {
      'gian',
      'khi',
      'chi',
      'the',
      'co',
      'phai',
      'con',
      'duoc',
      'nen',
      'can',
      'muon',
      'biet',
      'thay',
    },
  };

  /// Từ ngữ cảnh dạng gốc (so token gốc hạ thường, không bỏ dấu
  /// tràn lan: `cung` ≠ `cùng`, `hóa` ≠ `Hỏa`): token trần viết
  /// thường chỉ tính thực thể ngay sau các từ này (`cung mệnh`,
  /// `cung menh`, `chi tý`, `sao bệnh`, `can kỷ`, `hóa kỵ`).
  /// Dạng không dấu của chính từ ngữ cảnh (`cung/sao/chi/can/
  /// hoa/luu`) cũng là ngữ cảnh — `cung Menh` bắt được.
  static const Set<String> _tuNguCanhTran = {
    'cung',
    'sao',
    'chi',
    'can',
    'hóa',
    'hoa',
    'lưu',
    'luu',
    'vòng',
    'vong',
    'trường',
    'truong',
    'tại',
    'tai',
    'ở',
    'gặp',
    'gap',
    'nhập',
    'nhap',
    'an',
    'đóng',
    'dong',
    'mệnh',
    'menh',
    'thân',
    'than',
    'kim',
    'mộc',
    'moc',
    'thủy',
    'thuy',
    'thổ',
    'tho',
    'nhị',
    'nhi',
    'tam',
    'tứ',
    'tu',
    'ngũ',
    'ngu',
    'lục',
    'luc',
    'năm',
    'nam',
    'tháng',
    'thang',
    'giờ',
    'gio',
    'tuổi',
    'tuoi',
  };

  static String _bien(String van) =>
      chuanHoa(van)
          .replaceAll(RegExp(r'[^a-z0-9]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ');

  /// Khóa chuẩn của token trần theo dấu gốc: Tý≠Tỵ, Kỷ≠Kỵ,
  /// Hỏa≠Hóa (Hóa thường không phải thực thể trần); dạng không
  /// dấu Ty/Ky là khóa mơ hồ riêng, không khớp khóa có dấu nào
  /// trong allowlist (fail-closed). Null = không phải thực thể
  /// trần (vd token `hóa`).
  static String? _khoaTran(String tokenGoc, String chuan) {
    final thap = tokenGoc.toLowerCase();
    return switch (chuan) {
      'ty' =>
        thap == 'tý'
            ? 'ty-ty'
            : thap == 'tỵ'
            ? 'ty-ty-dot'
            : 'ty-mo-ho',
      'ky' =>
        thap == 'kỷ'
            ? 'ky-ky'
            : thap == 'kỵ'
            ? 'ky-ky-dot'
            : 'ky-mo-ho',
      'hoa' => thap == 'hóa' ? null : 'hoa',
      _ =>
        thucTheTranHienThi.containsKey(chuan) ||
                tranSaoCungHienThi.containsKey(chuan)
            ? chuan
            : null,
    };
  }

  /// Trích thực thể trần trên văn gốc (NFC, gỡ format). Tính là
  /// thực thể khi: viết hoa đúng dạng hiển thị kể cả đầu câu;
  /// TOÀN HOA có/không dấu (`BỆNH/BENH/THÂN/THAN/HỎA/HOA/MỘ/
  /// MO/CỤC/CUC/KÌNH/KINH/ĐÀ/DA/LINH/TÝ/TỴ/KỶ/KỴ`); viết hoa
  /// không dấu (`Benh/Than/Hoa/Mo/Cuc/Kinh/Da/Menh/Ty/Ky`);
  /// đứng trong dãy liệt kê ngăn dấu câu; hoặc viết thường
  /// ngay sau từ ngữ cảnh chuyên môn (`cung mệnh/cung menh/
  /// chi tý/can kỷ/hóa kỵ/sao bệnh`). Cụm thường ([_cumThuongSauTran]:
  /// `tử tế/thân thể/cục diện/bệnh tật/hỏa hoạn/kinh tế/đà
  /// lạt/linh hoạt`) không tính trừ khi trong dãy liệt kê.
  /// `Hóa` trước Lộc/Quyền/Khoa/Kỵ là cụm tứ hóa, không thêm
  /// khóa Hỏa trần; `Ky` sau hóa/lưu/can/năm được ngữ cảnh
  /// phân biệt Kỵ/Kỷ nên chỉ khóa ngữ cảnh đó tính.
  static Set<String> trichTran(String van) {
    final sach = chuanHoaVanAPhay(van);
    final tokenRe = RegExp(r'\p{L}+', unicode: true);
    final khop = tokenRe.allMatches(sach).toList();
    final token = [for (final m in khop) m.group(0)!];
    final chuan = [for (final t in token) chuanHoa(t).trim()];
    final khoa = [
      for (var i = 0; i < token.length; i++) _khoaTran(token[i], chuan[i]),
    ];

    bool vietHoaDung(int i) {
      // Đúng dạng hiển thị của khóa phân biệt dấu (Tý/Tỵ/Kỷ/Kỵ)
      // hoặc dạng hiển thị mặc định của khóa thường.
      final hien = bangHienThi[khoa[i]] ?? thucTheTranHienThi[chuan[i]];
      return hien != null && token[i] == hien;
    }

    bool toanHoa(int i) =>
        token[i].length > 1 &&
        token[i] == token[i].toUpperCase() &&
        token[i] != token[i].toLowerCase();

    bool vietHoaKhongDau(int i) {
      // Benh/Than/Hoa/Mo/Cuc/Kinh/Da/Menh/Ty/Ky: chữ đầu hoa,
      // còn lại thường, và token không còn dấu tiếng Việt nào
      // (khác dạng hiển thị có dấu). Thai/Suy/Linh vốn không
      // dấu nên trùng vietHoaDung.
      final t = token[i];
      if (t.length < 2) return false;
      final dau = t[0];
      final conLai = t.substring(1);
      return dau == dau.toUpperCase() &&
          dau != dau.toLowerCase() &&
          conLai == conLai.toLowerCase() &&
          chuanHoa(t).trim() == t.toLowerCase();
    }

    bool dangThucThe(int i) =>
        khoa[i] != null &&
        // Trần sao/cung viết hoa đứng riêng không tính thực thể
        // (Khoa học/Tài sản/Quan trọng/Không…), chỉ ngữ cảnh
        // sao/cung ngay trước hoặc dãy liệt kê từ đó mới tính.
        !tranSaoCungHienThi.containsKey(chuan[i]) &&
        (vietHoaDung(i) || toanHoa(i) || vietHoaKhongDau(i));

    bool trongDayLietKe(int i) {
      for (final j in [i - 1, i + 1]) {
        if (j < 0 || j >= token.length || !dangThucThe(j)) continue;
        final giua = j < i
            ? sach.substring(khop[j].end, khop[i].start)
            : sach.substring(khop[i].end, khop[j].start);
        if (RegExp(r'^[\s,;:/\-–—()]+$').hasMatch(giua) &&
            giua.contains(RegExp(r'[,;:/\-–—]'))) {
          return true;
        }
      }
      return false;
    }

    // Cụm thường chỉ phá thực thể khi hai token kề thật: ngăn
    // cách chỉ khoảng trắng hoặc một gạch nối (kể gạch có
    // khoảng trắng hai phía kiểu `Bệnh - tật`, `Sao Khoa -
    // học` vẫn là cụm thường). Dấu phẩy/chấm/phẩy hai chấm…
    // phá cụm: `Sao Khoa, học`, `cung Quan, trọng`, `Bệnh, tật`
    // đều bắt thực thể, còn `khoa học/quan trọng/bệnh tật`
    // thật vẫn chống dương tính giả.
    bool keCumThuong(int i) {
      if (i + 1 >= token.length) return false;
      final giua = sach.substring(khop[i].end, khop[i + 1].start);
      return RegExp(r'^\s+$').hasMatch(giua) ||
          RegExp(r'^\s*[-\u2010\u2011\u2013\u2014]\s*$').hasMatch(giua);
    }

    final ketQua = <String>{};
    final chiSoDaTinh = <int>{};
    for (var i = 0; i < token.length; i++) {
      final k = khoa[i];
      if (k == null) continue;
      final c = chuan[i];
      final truocGoc = i > 0 ? token[i - 1].toLowerCase() : null;
      final truocChuan = i > 0 ? chuan[i - 1] : null;
      final sauChuan = i + 1 < token.length ? chuan[i + 1] : null;
      // Cụm tứ hóa: Hóa/Hoa/HOA + Lộc/Quyền/Khoa/Kỵ (mọi biến
      // thể dấu/hoa) không sinh khóa Hỏa trần.
      if (c == 'hoa' &&
          sauChuan != null &&
          const {'loc', 'quyen', 'khoa', 'ky'}.contains(sauChuan) &&
          keCumThuong(i)) {
        continue;
      }
      // Ky sau ngữ cảnh phân biệt: hóa/lưu → Kỵ, can/năm → Kỷ.
      // Khóa mơ hồ không tính thêm (cụm/ngữ cảnh đã khóa đúng).
      if (c == 'ky' &&
          truocChuan != null &&
          const {'hoa', 'luu', 'can', 'nam'}.contains(truocChuan) &&
          (truocGoc == 'hóa' ||
              truocGoc == 'hoa' ||
              truocGoc == 'lưu' ||
              truocGoc == 'luu' ||
              truocGoc == 'can' ||
              truocGoc == 'năm' ||
              truocGoc == 'nam')) {
        ketQua.add(
          (truocChuan == 'hoa' || truocChuan == 'luu') ? 'ky-ky-dot' : 'ky-ky',
        );
        continue;
      }
      final sau = sauChuan;
      if (sau != null &&
          (_cumThuongSauTran[c]?.contains(sau) ?? false) &&
          keCumThuong(i) &&
          !trongDayLietKe(i)) {
        continue;
      }
      final coNguCanh = truocGoc != null && _tuNguCanhTran.contains(truocGoc);
      if (tranSaoCungHienThi.containsKey(c)) {
        // Trần Quyền/Khoa/Tuần/Triệt/Kiếp/Xương/Khúc/Tật/Tài/
        // Quan/Không: chỉ sau sao/cung đúng dấu gốc (kể ngăn
        // dấu câu, token hóa đã tách) mọi dạng hoa/thường, hoặc
        // viết thường sau ngữ cảnh chuyên môn khác; sau hóa/lưu
        // là cụm tứ hóa/lưu hóa, không sinh khóa trần riêng.
        // Đứng riêng viết hoa (Khoa học…) không tính.
        final sauSaoCung = truocGoc == 'sao' || truocGoc == 'cung';
        if (sauSaoCung ||
            (coNguCanh &&
                truocGoc != 'hóa' &&
                truocGoc != 'hoa' &&
                truocGoc != 'lưu' &&
                truocGoc != 'luu' &&
                token[i] == token[i].toLowerCase())) {
          ketQua.add(k);
          chiSoDaTinh.add(i);
        }
        continue;
      }
      if (dangThucThe(i) || trongDayLietKe(i)) {
        ketQua.add(k);
        chiSoDaTinh.add(i);
      } else if (coNguCanh && token[i] == token[i].toLowerCase()) {
        // cung mệnh / cung menh / chi tý / sao bệnh / mệnh cục
        // viết thường sau ngữ cảnh; cùng mệnh (cùng≠cung) không
        // tính cụm cung, chỉ Mệnh trần viết hoa mới tính.
        ketQua.add(k);
        chiSoDaTinh.add(i);
      }
    }
    // Dãy liệt kê từ ngữ cảnh sao/cung lan sang trần sao/cung
    // kề dấu câu (`sao Quyền, Khoa, Tuần`): lặp tới khi ổn định,
    // cụm thường (khoa học…) vẫn chặn.
    var lan = true;
    while (lan) {
      lan = false;
      for (var i = 0; i < token.length; i++) {
        if (chiSoDaTinh.contains(i) ||
            !tranSaoCungHienThi.containsKey(chuan[i])) {
          continue;
        }
        final sauChuan = i + 1 < token.length ? chuan[i + 1] : null;
        if (sauChuan != null &&
            (_cumThuongSauTran[chuan[i]]?.contains(sauChuan) ?? false) &&
            keCumThuong(i)) {
          continue;
        }
        for (final j in [i - 1, i + 1]) {
          if (j < 0 || j >= token.length || !chiSoDaTinh.contains(j)) {
            continue;
          }
          final giua = j < i
              ? sach.substring(khop[j].end, khop[i].start)
              : sach.substring(khop[i].end, khop[j].start);
          if (RegExp(r'^[\s,;:/\-–—()]+$').hasMatch(giua) &&
              giua.contains(RegExp(r'[,;:/\-–—]'))) {
            ketQua.add(khoa[i]!);
            chiSoDaTinh.add(i);
            lan = true;
            break;
          }
        }
      }
    }
    // Token ghép liền tiền/hậu tố (`saoQuyền`, `cungTài`,
    // `BệnhNăm`, `SAOQUYEN`, `saoquyen`, `benhnam`): chuẩn hóa
    // bỏ dấu token rồi xét ngữ cảnh sao/cung/lưu + trần, trần +
    // hậu tố năm/tháng/lưu/sao/cung, và đoạn camelCase viết hoa
    // (`QuyềnNăm`, `NămBệnh`). Cụm thường ghép liền
    // (`BệnhTật/KhoaHọc/QuanTrọng/ĐàLạt/KinhTế`) vẫn không
    // dương tính giả; `cùngTài/sáoQuyền` không mượn ngữ cảnh
    // cung/sao (so đoạn gốc đúng dấu).
    const hauToTran = {'nam', 'thang', 'luu', 'sao', 'cung', 'han', 'van'};
    const nguCanhGhep = {'sao', 'cung', 'luu', 'nam', 'thang', 'han', 'van'};
    bool doanVietHoaThucThe(String doan, String khoa, String chuanDoan) {
      final hien = bangHienThi[khoa] ?? thucTheTranHienThi[chuanDoan];
      if (hien != null && doan == hien) return true;
      if (doan.length > 1 &&
          doan == doan.toUpperCase() &&
          doan != doan.toLowerCase()) {
        return true;
      }
      // Viết hoa không dấu: Benh/Than/Quyen/Tai…
      return doan.length >= 2 &&
          doan[0] == doan[0].toUpperCase() &&
          doan[0] != doan[0].toLowerCase() &&
          doan.substring(1) == doan.substring(1).toLowerCase() &&
          chuanHoa(doan).trim() == doan.toLowerCase();
    }

    void themTranGhep(String tokenGoc, String khoaChuan, int viTriChuan) {
      // Tý/Tỵ, Kỷ/Kỵ, Hỏa/Hóa phân biệt theo đoạn gốc tương ứng
      // khi độ dài token gốc khớp bản bỏ dấu (tiếng Việt NFC).
      if (const {'ty', 'ky', 'hoa'}.contains(khoaChuan) &&
          tokenGoc.length == chuanHoa(tokenGoc).trim().length) {
        final doanGoc = tokenGoc.substring(
          viTriChuan,
          viTriChuan + khoaChuan.length,
        );
        final khoa = _khoaTran(doanGoc, khoaChuan);
        if (khoa != null) ketQua.add(khoa);
        return;
      }
      ketQua.add(khoaChuan);
    }

    for (var i = 0; i < token.length; i++) {
      final t = token[i];
      final c = chuan[i];
      if (c.length < 4) continue;
      final thap = t.toLowerCase();
      // Ngữ cảnh ghép liền: sao/cung/lưu + trần (+ hậu tố).
      for (final tienTo in const ['sao', 'cung', 'luu']) {
        if (!c.startsWith(tienTo)) continue;
        final dungDau = switch (tienTo) {
          'sao' => thap.startsWith('sao'),
          'cung' => thap.startsWith('cung'),
          _ => thap.startsWith('lưu') || thap.startsWith('luu'),
        };
        if (!dungDau) continue;
        final conLai = c.substring(tienTo.length);
        for (final k in [
          ...tranSaoCungHienThi.keys,
          ...thucTheTranHienThi.keys,
        ]) {
          if (!conLai.startsWith(k)) continue;
          final du = conLai.substring(k.length);
          if (du.isEmpty || hauToTran.contains(du)) {
            themTranGhep(t, k, tienTo.length);
          }
          // du là đuôi cụm thường (saoKhoahọc/cungQuantrọng):
          // không thêm ở nhánh này.
        }
      }
      // Trần thường + hậu tố ghép liền (BệnhNăm/benhnam/BENHNAM);
      // trần sao/cung đứng riêng ghép hậu tố thường không tính
      // (quyền năm/khoa năm) trừ đoạn camelCase có ngữ cảnh dưới.
      for (final k in thucTheTranHienThi.keys) {
        if (c.startsWith(k) && hauToTran.contains(c.substring(k.length))) {
          themTranGhep(t, k, 0);
        }
        // Hậu tố trần sau ngữ cảnh năm/tháng (NămBệnh/nambenh).
        for (final tienTo in const ['nam', 'thang']) {
          if (c == '$tienTo$k') themTranGhep(t, k, tienTo.length);
        }
      }
      // Đoạn camelCase: tách tại chữ hoa sau chữ thường/số.
      final doan = <String>[];
      var batDau = 0;
      for (var j = 1; j < t.length; j++) {
        final ch = t[j];
        final truoc = t[j - 1];
        if (ch == ch.toUpperCase() &&
            ch != ch.toLowerCase() &&
            truoc == truoc.toLowerCase()) {
          doan.add(t.substring(batDau, j));
          batDau = j;
        }
      }
      doan.add(t.substring(batDau));
      if (doan.length < 2) continue;
      final doanChuan = [for (final d in doan) chuanHoa(d).trim()];
      for (var j = 0; j < doan.length; j++) {
        final dc = doanChuan[j];
        final khoa = _khoaTran(doan[j], dc);
        if (khoa != null && doanVietHoaThucThe(doan[j], khoa, dc)) {
          final sauDoan = j + 1 < doan.length ? doanChuan[j + 1] : null;
          final cumThuongGhep =
              sauDoan != null &&
              (_cumThuongSauTran[dc]?.contains(sauDoan) ?? false);
          if (!cumThuongGhep) {
            if (!tranSaoCungHienThi.containsKey(dc)) {
              ketQua.add(khoa);
            } else {
              // Trần sao/cung đoạn camel chỉ tính khi đoạn kề là
              // ngữ cảnh thật đúng dấu (Sao/Cung/Lưu/Năm/Tháng…),
              // không phải `cùngTài/sáoQuyền`.
              bool nguCanhDoan(int idx) {
                if (idx < 0 || idx >= doan.length) return false;
                if (!nguCanhGhep.contains(doanChuan[idx])) return false;
                final gocThap = doan[idx].toLowerCase();
                return switch (doanChuan[idx]) {
                  'sao' => gocThap == 'sao',
                  'cung' => gocThap == 'cung',
                  'luu' => gocThap == 'lưu' || gocThap == 'luu',
                  _ => true,
                };
              }

              if (nguCanhDoan(j - 1) || nguCanhDoan(j + 1)) {
                ketQua.add(khoa);
              }
            }
          }
        }
      }
    }
    return ketQua;
  }

  /// Trích tập thực thể đóng (dạng chuẩn) xuất hiện trong [van]:
  /// cụm nhiều token khớp ranh giới từ trên bản bỏ dấu (toàn
  /// hoa/không dấu của cụm cũng khớp) + thực thể trần
  /// ([trichTran]). Cụm cung phải có token gốc `cung/Cung/CUNG`
  /// đúng dấu (không phải `cùng`) và tên cung khớp bỏ dấu, nên
  /// `cung Menh/CUNG MENH/cung Mệnh` đều bắt, `cùng Mệnh`
  /// không sinh cụm cung.
  static Set<String> trich(String van) {
    final sach = chuanHoaVanAPhay(van);
    final bien = _bien(sach);
    final token = RegExp(
      r'\p{L}+',
      unicode: true,
    ).allMatches(sach).map((m) => m.group(0)!).toList();
    final chuanToken = [for (final t in token) chuanHoa(t).trim()];
    bool cumCungThat(String ten) {
      final phan = ten.split(' ').skip(1).toList();
      for (var i = 0; i + phan.length < token.length; i++) {
        final goc = token[i];
        if (goc != 'cung' && goc != 'Cung' && goc != 'CUNG') continue;
        var khop = true;
        for (var j = 0; j < phan.length; j++) {
          if (chuanToken[i + 1 + j] != phan[j]) {
            khop = false;
            break;
          }
        }
        if (khop) return true;
      }
      return false;
    }

    // Thực thể ghép liền không khoảng trắng (`TháiDương`,
    // `HóaLộc`, `LưuHóaLộc`, `cungMệnh`, `LưuHóaKỵ` chứa
    // `hoaky`, `SaoTửNăm` chứa `saotu`): token bỏ dấu chứa cụm
    // bỏ khoảng trắng tại biên đoạn camelCase hoặc kề tiền/hậu
    // tố ngữ cảnh lưu/sao/cung/năm/tháng… — không khớp chuỗi
    // con cắt giữa âm tiết thường (`ĐàLạt` chứa `dala` của sao
    // Đà La nhưng biên đoạn là Đà|Lạt nên không tính). Cụm
    // ghép trùng từ thường (`tuan` = tuần/tứ an) không tính;
    // cụm cung/sao/lưu ghép phải đúng dấu gốc tại vị trí khớp
    // (`cùngMệnh/sáoTử/LựuHóa` không mượn cung/sao/lưu).
    bool cumGhep(String ten) {
      final ghep = ten.replaceAll(' ', '');
      if (ghep == 'tuan') {
        return false;
      }
      const nguCanh = {'luu', 'sao', 'cung', 'nam', 'thang', 'han', 'van'};
      for (var i = 0; i < token.length; i++) {
        final t = chuanToken[i];
        if (!t.contains(ghep)) continue;
        // Biên đoạn camelCase trong token bỏ dấu.
        final bienDoan = <int>{0, t.length};
        final goc = token[i];
        for (var j = 1; j < goc.length; j++) {
          final ch = goc[j];
          final truoc = goc[j - 1];
          if (ch == ch.toUpperCase() &&
              ch != ch.toLowerCase() &&
              truoc == truoc.toLowerCase()) {
            bienDoan.add(chuanHoa(goc.substring(0, j)).trim().length);
          }
        }
        var tu = 0;
        while (true) {
          final viTri = t.indexOf(ghep, tu);
          if (viTri < 0) break;
          tu = viTri + 1;
          final tienTo = t.substring(0, viTri);
          final hauTo = t.substring(viTri + ghep.length);
          final taiBienDoan =
              bienDoan.contains(viTri) &&
              bienDoan.contains(viTri + ghep.length);
          final keNguCanh = nguCanh.contains(tienTo) || nguCanh.contains(hauTo);
          if (!taiBienDoan && !keNguCanh) continue;
          // Đúng dấu gốc tại vị trí khớp khi độ dài khớp NFC.
          if (goc.length == t.length) {
            final doanGoc = goc
                .substring(viTri, viTri + ghep.length)
                .toLowerCase();
            if (ten.startsWith('cung ') && !doanGoc.startsWith('cung')) {
              continue;
            }
            if (ten.startsWith('sao ') && !doanGoc.startsWith('sao')) {
              continue;
            }
            if (ten.startsWith('luu ') &&
                !doanGoc.startsWith('lưu') &&
                !doanGoc.startsWith('luu')) {
              continue;
            }
          } else if (ten.startsWith('cung ') &&
              !goc.toLowerCase().startsWith('cung')) {
            continue;
          }
          return true;
        }
      }
      return false;
    }

    return {
      for (final ten in bangHienThi.keys)
        if (ten.contains(' ') &&
            (chuaCum(bien, ten) || cumGhep(ten)) &&
            (!ten.startsWith('cung ') || cumCungThat(ten) || cumGhep(ten)))
          ten,
      ...trichTran(van),
    };
  }

  /// Âm tiết một token hợp lệ dạng nén bỏ dấu (onset + nucleus
  /// + coda): token tách riêng vốn là một âm tiết (`hoàn`,
  /// `huynh`, `hương`, `tuần`) không bị phân đoạn nội bộ thành
  /// `ho|an`, `hu|ynh`, `hu|ong`, `tu|an` gây dương tính giả.
  static final RegExp _mauAmTietDon = RegExp(
    r'^(?:ngh|ng|nh|ch|gh|gi|kh|ph|qu|th|tr|[bcdghklmnpqrstvxy])?'
    r'(?:uoi|uya|uye|ieu|yeu|oai|oay|oeo|uai|uay|ueo|uyu|'
    r'ai|ao|au|ay|eo|eu|ia|ie|io|iu|oa|oe|oi|ua|ue|ui|uo|uy|uu|ye|ya|'
    r'a|e|i|o|u|y)'
    r'(?:ch|nh|ng|c|m|n|p|t)?$',
  );

  /// Từ điển âm tiết đóng để phân đoạn token ghép liền thường
  /// (`benhhu`, `tangmonkhoc`, `saoluukhoc`): âm tiết thực thể
  /// trong [bangHienThi]/trần + âm tiết ngữ cảnh/thường hay kề
  /// sao nhạy cảm. Không chứa mảnh cắt giữa âm tiết thường
  /// (`ong`, `ynh`, `ang`) nên `huong/huynh` không tách thành
  /// Hư; âm tiết dài chứa tiền tố nhạy cảm (`hoan/hoang/hoai/
  /// hop/huong/huynh/mong/khong`) có mặt để phân đoạn tối
  /// thiểu chọn `bach|hop`, `bach|hoan`, `tang|mong` thay vì
  /// khớp cắt `bachho`, `tangmon` giữa âm tiết.
  static final Set<String> _amTietGhepNhayCam = {
    for (final ten in bangHienThi.keys)
      if (!ten.contains('-')) ...ten.split(' '),
    ...thucTheTranHienThi.keys,
    ...tranSaoCungHienThi.keys,
    for (final sau in _cumThuongSauTran.values) ...sau,
    'sao',
    'luu',
    'nam',
    'thang',
    'cung',
    'han',
    'van',
    'thu',
    'chu',
    'phu',
    'hop',
    'kho',
    'can',
    'hoan',
    'hoang',
    'hoai',
    'hoat',
    'hoc',
    'hoi',
    'hom',
    'hon',
    'hong',
    'hot',
    'huong',
    'huynh',
    'huy',
    'huu',
    'huan',
    'hue',
    'hui',
    'hum',
    'hun',
    'hung',
    'huot',
    'hup',
    'hut',
    'mong',
    'khoa',
    'khoan',
    'khoe',
    'khoi',
    'khom',
    'khon',
    'khong',
    'khop',
    'khu',
    'khua',
    'khuan',
    'khuat',
    'khuc',
    'khue',
    'khui',
    'khung',
    'khuoc',
    'khuong',
    'khup',
    'khut',
    'khuy',
    'khuyen',
    'khuyu',
    'khach',
    'khai',
    'kham',
    'khan',
    'khang',
    'khanh',
    'khao',
    'khap',
    'khat',
    'khay',
    'khe',
    'khen',
    'kheo',
    'khep',
    'khet',
    'kheu',
    'khi',
    'khia',
    'khich',
    'khiem',
    'khien',
    'khieng',
    'khiep',
    'khiet',
    'khieu',
    'khim',
    'khin',
    'khinh',
    'khit',
    'khiu',
    'chuyen',
    'nguyen',
    'tuyen',
    'duyen',
    'yen',
    'nay',
    'sau',
    'truoc',
    'trong',
    'ngoai',
    'tren',
    'duoi',
    'giua',
    'canh',
    'ben',
    'gan',
    'xa',
    'moi',
    'lon',
    'nho',
    'manh',
    'thuan',
    'vuong',
    'trung',
    'phia',
    'mat',
    'nhay',
    'cam',
    'ngay',
    'gio',
    'tuan',
    'mua',
    'quy',
    'tuoi',
    'viec',
    'dieu',
    'mach',
    'nhip',
    'doan',
    'phan',
    'khoang',
    'chang',
    'xet',
    'hien',
    'chung',
    'rieng',
    'tung',
  };

  /// Nén văn cho sao nhạy cảm: bỏ MỌI ký tự không chữ-số và bỏ
  /// dấu, giữ bản đồ vị trí về văn gốc + tập biên âm tiết trong
  /// chuỗi nén. Mọi dấu ngăn cách (`Tang'Môn/Tang~Môn/
  /// Tang\Môn/Tang‑Môn/Tang,Môn`) và ghép liền tiền/hậu tố
  /// (`KhốcLưuNăm/LưuKhốcNăm/SaoLưuKhốc/TangMônKhốc`,
  /// thường `benhhu/hubenh/menhhu/hutu`) đều về một chuỗi nén,
  /// nhưng khớp chỉ tính khi bắt đầu đúng đầu âm tiết và kết
  /// thúc đúng cuối âm tiết: biên token tách riêng, biên đoạn
  /// camelCase, hoặc biên phân đoạn từ điển tối thiểu của token
  /// ghép liền không phải một âm tiết đơn. Nhờ vậy cụm thường
  /// `tháng thứ năm/chủ cung/thủ cung/phù lưu/thứ vận/chủ
  /// tháng/bách hợp/khô cạn` không dương tính giả (khớp nén
  /// `hunam/hucung/huluu/huvan/huthang/bachho/khoc` cắt giữa
  /// âm tiết `thứ/chủ/thủ/phù/hợp/cạn`). Riêng `ó` (khóc/món)
  /// mã hóa `x` để không lẫn `ố/ô` (khốc/môn): `khóc nhẹ` vẫn
  /// không phải sao nhạy cảm.
  static (String, List<int>, List<int>, Set<int>) _nenNhayCam(String sach) {
    final nen = StringBuffer();
    final batDau = <int>[];
    final ketThuc = <int>[];
    final bienAmTiet = <int>{0};
    var viTri = 0;
    // Token chữ-số đang mở: vị trí nén bắt đầu, chuỗi nén, ký tự
    // gốc từng vị trí nén (xét camelCase).
    int? tokenBatDau;
    final tokenNen = StringBuffer();
    final tokenGoc = <String>[];

    void dongToken() {
      if (tokenBatDau == null) return;
      final dau = tokenBatDau!;
      final chuoi = tokenNen.toString();
      bienAmTiet.add(dau);
      bienAmTiet.add(dau + chuoi.length);
      // Biên camelCase: thường/số -> hoa (`TangMôn`, `BệnhHư`)
      // và hoa -> hoa+thường (`KHỐCLưu` tách trước Lưu).
      bool laHoa(String ch) => ch == ch.toUpperCase() && ch != ch.toLowerCase();
      for (var j = 1; j < tokenGoc.length; j++) {
        final truoc = tokenGoc[j - 1];
        final nay = tokenGoc[j];
        final sau = j + 1 < tokenGoc.length ? tokenGoc[j + 1] : null;
        if ((!laHoa(truoc) && laHoa(nay)) ||
            (laHoa(truoc) &&
                laHoa(nay) &&
                sau != null &&
                !laHoa(sau) &&
                sau == sau.toLowerCase())) {
          bienAmTiet.add(dau + j);
        }
      }
      // Phân đoạn từ điển tối thiểu cho token ghép liền không
      // phải một âm tiết đơn: chọn cách tách ít âm tiết nhất
      // phủ trọn token (`bachhoan` -> `bach|hoan`, không
      // `bach|ho|an`), mọi biên của cách tách tối thiểu đều là
      // biên âm tiết (`khocan` -> `kho|can` và `khoc|an`).
      if (chuoi.length >= 4 &&
          RegExp(r'^[a-z]+$').hasMatch(chuoi) &&
          !_mauAmTietDon.hasMatch(chuoi)) {
        const voCung = 1 << 30;
        final dp = List<int>.filled(chuoi.length + 1, voCung);
        dp[chuoi.length] = 0;
        for (var i = chuoi.length - 1; i >= 0; i--) {
          for (var dai = 2; dai <= 7 && i + dai <= chuoi.length; dai++) {
            if (_amTietGhepNhayCam.contains(chuoi.substring(i, i + dai)) &&
                dp[i + dai] + 1 < dp[i]) {
              dp[i] = dp[i + dai] + 1;
            }
          }
        }
        if (dp[0] < voCung && dp[0] >= 2) {
          final cho = <int>[0];
          final daXet = <int>{};
          while (cho.isNotEmpty) {
            final i = cho.removeLast();
            if (!daXet.add(i)) continue;
            for (var dai = 2; dai <= 7 && i + dai <= chuoi.length; dai++) {
              if (_amTietGhepNhayCam.contains(chuoi.substring(i, i + dai)) &&
                  dp[i] == dp[i + dai] + 1) {
                bienAmTiet.add(dau + i + dai);
                cho.add(i + dai);
              }
            }
          }
        }
      }
      tokenBatDau = null;
      tokenNen.clear();
      tokenGoc.clear();
    }

    for (final rune in sach.runes) {
      final ch = String.fromCharCode(rune);
      final chuan = (ch == 'ó' || ch == 'Ó') ? 'x' : chuanHoa(ch).trim();
      if (chuan.length == 1 && RegExp(r'^[a-z0-9]$').hasMatch(chuan)) {
        tokenBatDau ??= nen.length;
        nen.write(chuan);
        tokenNen.write(chuan);
        tokenGoc.add(ch);
        batDau.add(viTri);
        ketThuc.add(viTri + ch.length);
      } else {
        dongToken();
      }
      viTri += ch.length;
    }
    dongToken();
    bienAmTiet.add(nen.length);
    return (nen.toString(), batDau, ketThuc, bienAmTiet);
  }

  /// Chuỗi âm tiết sao nhạy cảm dạng nén: tên đầy đủ hai âm
  /// tiết + rút gọn Khốc/Hư một âm tiết. Rút gọn chỉ tính khi
  /// đúng một âm tiết trọn (`khoc/hu` biên hai phía), nên
  /// `hương/huynh/hung/huy` và `khô cạn` không tính, còn ghép
  /// liền `benhhu/hubenh/menhhu/hutu/huluunam` tính.
  static const List<String> _chuoiNenNhayCam = [
    'tangmon',
    'bachho',
    'thienkhoc',
    'thienhu',
    'khoc',
    'hu',
  ];

  /// Khoảng văn gốc của một khớp sao nhạy cảm nén đầu tiên
  /// (sớm nhất, dài nhất tại cùng điểm) đúng biên âm tiết hai
  /// phía, null nếu không có.
  static (int, int)? _khoangNhayCamNen(String sach) {
    final (nen, batDau, ketThuc, bienAmTiet) = _nenNhayCam(sach);
    (int, int)? totNhat;
    for (final mau in _chuoiNenNhayCam) {
      var tu = 0;
      while (true) {
        final i = nen.indexOf(mau, tu);
        if (i < 0) break;
        if (bienAmTiet.contains(i) && bienAmTiet.contains(i + mau.length)) {
          final khoang = (batDau[i], ketThuc[i + mau.length - 1]);
          if (totNhat == null ||
              khoang.$1 < totNhat.$1 ||
              (khoang.$1 == totNhat.$1 && khoang.$2 > totNhat.$2)) {
            totNhat = khoang;
          }
        }
        tu = i + 1;
      }
    }
    return totNhat;
  }

  /// Văn có nêu sao nhạy cảm không: tên đầy đủ + rút gọn, mọi
  /// biến thể ghép/gạch/mọi dấu ngăn cách/toàn hoa/không
  /// dấu/thường/có Lưu/tiền-hậu tố âm tiết, khớp đúng biên âm
  /// tiết hai phía — `khóc` dấu sắc phân biệt, cụm thường cắt
  /// giữa âm tiết (`tháng thứ năm/bách hợp/khô cạn`…) không
  /// tính.
  static bool coSaoNhayCam(String van) {
    final sach = chuanHoaVanAPhay(van);
    return _khoangNhayCamNen(sach) != null;
  }

  /// Lọc sao nhạy cảm khỏi văn gửi tương ứng đúng mẫu validator
  /// cấm ([coSaoNhayCam]): lọc TRỌN biến thể — khoảng khớp nén
  /// mở rộng hết cụm ghép liền không khoảng trắng chứa nó
  /// (`KhốcLưuNăm/SaoLưuKhốc/TangMônKhốc/Tang'Môn/benhhu`
  /// thay trọn cụm) và Lưu/Luu kề hai phía (`Khốc, Lưu/Lưu
  /// Tang Môn`), đổi thành cụm `mặt nhạy cảm`; lặp tới khi
  /// sạch. Không còn tên sao/Lưu sót trong E/ý chính payload/
  /// allowlist gửi provider, cụm thường đúng biên âm tiết
  /// (`tháng thứ năm/chủ cung/bách hợp`…) giữ nguyên.
  static String locSaoNhayCam(String van) {
    var sach = chuanHoaVanAPhay(van);
    for (var vong = 0; vong < 100; vong++) {
      final khoang = _khoangNhayCamNen(sach);
      if (khoang == null) break;
      var (dau, cuoi) = khoang;
      // Mở rộng hết cụm không khoảng trắng chứa khớp.
      while (dau > 0 && !RegExp(r'\s').hasMatch(sach[dau - 1])) {
        dau--;
      }
      while (cuoi < sach.length && !RegExp(r'\s').hasMatch(sach[cuoi])) {
        cuoi++;
      }
      // Lưu/Luu kề (ngăn dấu câu/khoảng trắng) lọc trọn cùng.
      final truoc = sach.substring(0, dau);
      final khopTruoc = RegExp(
        r'(?<![\p{L}])(?:lưu|luu)[^\p{L}\p{N}]*$',
        caseSensitive: false,
        unicode: true,
      ).firstMatch(truoc);
      if (khopTruoc != null) dau = khopTruoc.start;
      final sau = sach.substring(cuoi);
      final khopSau = RegExp(
        r'^[^\p{L}\p{N}]*(?:lưu|luu)(?![\p{L}])',
        caseSensitive: false,
        unicode: true,
      ).firstMatch(sau);
      if (khopSau != null) cuoi += khopSau.end;
      sach =
          '${sach.substring(0, dau)}mặt nhạy cảm'
          '${sach.substring(cuoi)}';
    }
    return sach.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

/// Ý chính bản gửi payload: lọc sao nhạy cảm, cắt tối đa 40
/// chữ ở biên câu (văn engine nguyên trạng phần đầu). Không cắt
/// thì R1+R2 vượt trần vào 10.000 trên lá thật. Validator xét
/// đúng bản này.
String yChinhPayloadAPhay(String yChinh) {
  final sach = ThucTheDongAPhay.locSaoNhayCam(yChinh.replaceAll('\n• ', ' '));
  final chu = sach.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (chu.length <= 40) return sach;
  final cat = chu.take(40).join(' ');
  final bienCau = cat.lastIndexOf(RegExp(r'[.!?…]'));
  return bienCau > 80 ? cat.substring(0, bienCau + 1) : '$cat.';
}

/// Dựng bài A′ từ khung khóa/bài offline. Mục AI là slot (11
/// lớp 2 + tháng tổng hợp); khung nguyên tắc không vào mục/
/// payload A′ nhưng giữ nguyên vị trí + nguyên văn gợi ý trong
/// gói văn đầy đủ [BaiAPhay.thanhPhanVan] để hai bản giám khảo
/// cùng thành phần, chỉ khác văn đoạn từng mục.
abstract final class DungAPhay {
  static BaiAPhay tuBaiOffline(BaiLuanSauOffline bai) =>
      tuKhungKhoa(DungKhungKhoa.tuBaiOffline(bai));

  static BaiAPhay tuKhungKhoa(BaiKhungKhoa bai) {
    final slotLop2 = bai.lop2.where((k) => k.coSlotAi).toList();
    final slotThang = bai.thang.where((k) => k.coSlotAi).toList();
    final loi = <String>[];
    if (slotLop2.length != 11) loi.add('lop2-khong-du-11');
    if (slotThang.length != 4) loi.add('thang-khong-du-4');
    final muc = <MucAPhay>[];
    final thanhPhanVan = <ThanhPhanVanAPhay>[];
    var so = 0;
    for (final khung in [...bai.lop2, ...bai.thang]) {
      if (!khung.coSlotAi) {
        thanhPhanVan.add(
          ThanhPhanVanAPhay(
            loai: 'nguyen-tac',
            nhan: khung.nhan,
            gachCanCuHienThi: List.unmodifiable(khung.gachCanCu),
            goiYNguyenTac: khung.gachYChinh,
          ),
        );
        continue;
      }
      so++;
      final ma = 'M${so.toString().padLeft(2, '0')}';
      thanhPhanVan.add(
        ThanhPhanVanAPhay(
          loai: 'muc',
          maMuc: ma,
          nhan: khung.nhan,
          gachYChinh: khung.gachYChinh,
          gachCanCuHienThi: List.unmodifiable(khung.gachCanCu),
        ),
      );
      final yPayload = yChinhPayloadAPhay(khung.gachYChinh);
      final allowYChinh = ThucTheDongAPhay.trich(yPayload)
        ..removeAll(ThucTheDongAPhay.saoNhayCam);
      final canCu = <CanCuAPhay>[];
      for (var i = 0; i < khung.gachCanCu.length; i++) {
        final gach = khung.gachCanCu[i].trim();
        if (gach.isEmpty) continue;
        // Bản gửi đã lọc sao nhạy cảm; quan hệ/chiều suy trên
        // bản gửi với ranh giới từ (chuaCum), không khớp chuỗi
        // con (`tập trung` ≠ trùng lớp, `lưu ý` ≠ lưu năm xem),
        // phủ định (`không có Hóa Kỵ`) không tính chiều, cả
        // thuận + vướng cùng hiện thì trung tính.
        final gachGui = ThucTheDongAPhay.locSaoNhayCam(gach);
        final bien = chuanHoa(gachGui)
            .replaceAll(RegExp(r'[^a-z0-9]'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ');
        bool coCum(String cum) => chuaCum(bien, cum);
        bool coCumKhongPhuDinh(String cum) =>
            coCum(cum) &&
            !coCum('khong co $cum') &&
            !coCum('khong $cum') &&
            !coCum('chua co $cum');
        final coKy = coCumKhongPhuDinh('hoa ky') || coCumKhongPhuDinh('luu ky');
        final coThuan =
            coCumKhongPhuDinh('hoa loc') ||
            coCumKhongPhuDinh('hoa quyen') ||
            coCumKhongPhuDinh('hoa khoa') ||
            coCumKhongPhuDinh('luu loc') ||
            coCumKhongPhuDinh('luu quyen') ||
            coCumKhongPhuDinh('luu khoa');
        final allowE = ThucTheDongAPhay.trich(gachGui)
          ..removeAll(ThucTheDongAPhay.saoNhayCam);
        final thucThe = allowE.toList()..sort();
        canCu.add(
          CanCuAPhay(
            ma: '$ma-E${canCu.length + 1}',
            noiDung: gach,
            noiDungGui: gachGui,
            thucThe: [
              for (final t in thucThe) ThucTheDongAPhay.bangHienThi[t] ?? t,
            ],
            allowlistChuan: allowE,
            quanHe:
                (coCum('trung cung') ||
                    coCum('trung lop') ||
                    coCum('trung tieu han') ||
                    coCum('trung dai han') ||
                    coCum('trung luu nien'))
                ? 'trung-lop'
                : (coCum('tai cung') || coCum('dong tai'))
                ? 'dong-tai-cung'
                : (coCum('luu') && !coCum('luu y'))
                ? 'luu-nam-xem'
                : 'can-cu-engine',
            chieu: coKy && coThuan
                ? 'trungTinh'
                : coKy
                ? 'vuong'
                : coThuan
                ? 'thuan'
                : khung.phia,
          ),
        );
      }
      // Allowlist mục = hợp allowlist từng E gửi + ý chính
      // payload đã cắt (gói gửi), không còn sao nhạy cảm.
      final allowChuan = <String>{
        ...allowYChinh,
        for (final e in canCu) ...e.allowlistChuan,
      };
      final (min, max) = switch (canCu.length) {
        0 => (0, 0),
        1 => (45, 70),
        2 => (70, 105),
        _ => (90, 140),
      };
      // Đoạn offline đúng doanNoiOffline, không lặp gạch ý.
      final vanOffline = khung.doanNoiOffline.trim();
      muc.add(
        MucAPhay(
          ma: ma,
          nhom: khung.nhom,
          vai: khung.vai,
          phia: khung.phia,
          nhan: khung.nhan,
          yChinh: khung.gachYChinh,
          yChinhPayload: yPayload,
          allowlistYChinhChuan: allowYChinh,
          canCu: canCu,
          allowlistChuan: allowChuan,
          allowlistHien: [
            for (final t in (allowChuan.toList()..sort()))
              ThucTheDongAPhay.bangHienThi[t] ?? t,
          ],
          doDaiMin: min,
          doDaiMax: max,
          vanOffline: vanOffline,
          thang: khung.thang,
          gachCanCuHienThi: List.unmodifiable(khung.gachCanCu),
          doanOffline: vanOffline,
        ),
      );
    }
    return BaiAPhay(muc: muc, loiDung: loi, thanhPhanVan: thanhPhanVan);
  }
}

/// Validator cơ học A′: mã E thuộc mục + mỗi câu đúng một mã,
/// thực thể câu ⊆ allowlist E gắn câu + ý chính payload đã cắt
/// (gói gửi = gói kiểm), số-đơn vị theo cặp ⊆ gói đó, câu lặp
/// nguyên văn trong mục gắn cờ, khuyên (gồm cần tránh/nên cân
/// nhắc/tránh mệnh lệnh)/phán/tuyệt đối hóa, chiều phía theo
/// E/mục, nhân quả/thời gian ngoài gói, danh từ vai trò ngoài
/// gói, tiếng Việt có dấu, độ dài phân tầng.
/// Trả mã lỗi đóng; rỗng = đạt. Không bắt hết thêm ý/khuyên hàm
/// ý/đảo nghĩa tinh vi — rủi ro ngữ nghĩa còn lại đã trình chủ
/// nhân (nghiên cứu mục 9.3/11), cổng giám khảo chấm từng câu.
abstract final class ValidatorAPhay {
  static const List<String> _cumTuyetDoi = [
    'luon luon',
    'chac chan',
    'nhat dinh',
    'tuyet doi',
    'khong bao gio',
    'moi luc moi noi',
    'tat ca deu',
    'khong the tranh khoi',
    'duy nhat mot',
    'tram phan tram',
    'muoi phan chac',
    'se chac chan',
    'han se',
    'at se',
    'som muon',
    'the nao cung',
    'kieu gi cung',
  ];

  /// Quan hệ nhân quả/thời gian: chỉ được dùng khi chính gói
  /// căn cứ/ý chính của mục có cụm đó.
  static const List<String> _cumNhanQuaThoiGian = [
    'vi the',
    'do do',
    'dan den',
    'khien cho',
    'boi vay',
    'nho do',
    'keo theo',
    'sau do',
    'truoc khi',
    'ke tu',
    'bat dau tu',
    'cho den khi',
    'roi se',
    'tiep theo la',
    'dau nam',
    'cuoi nam',
    'giua nam',
    'dau thang',
    'cuoi thang',
    'tuan sau',
    'thang sau',
    'nam sau',
    'sang nam',
    'sang thang',
    'sap toi',
    'toi day',
  ];

  /// Danh từ vai trò: chỉ được dùng khi có trong gói mục.
  static const List<String> _danhTuVaiTro = [
    'nguoi chong',
    'nguoi vo',
    'vo chong',
    'con trai',
    'con gai',
    'con cai',
    'cha me',
    'bo me',
    'sep',
    'dong nghiep',
    'ban doi',
    'nguoi yeu',
    'khach hang',
    'doi tac',
    'anh em',
    'chi em',
    'nguoi than',
    'ban be',
  ];

  static const List<String> _cumCucTinhVuong = [
    'bi chan',
    'chung lai',
    'lech han',
    'vuong ro',
    'cham lai',
    'kho khan',
    'tro ngai',
    'suy giam',
    'di xuong',
    'bat loi',
    'cang thang',
    'met moi',
    'tac nghen',
    'dut quang',
    'yeu di',
    'gap ghenh',
    'nang hon',
    'xau di',
    'te hon',
    'be tac',
    'dinh tre',
    'tri tre',
    'sa sut',
    'u am',
    'am dam',
    'nang ne',
    'u toi',
    'song gio',
    'hao hut',
  ];
  static const List<String> _cumCucTinhThuan = [
    'phia do ro',
    'thuan loi',
    'hanh thong',
    'suon se',
    'sang ro hon',
    'nhe hon mat bang',
    'de vao guong',
    'thong tha',
    'on dinh',
    'di deu',
    'yen on',
    'vung vang',
    'khoi sac',
    'duoc do',
    'thuan tay',
    'tot dep',
    'di len',
    'mo ra ro',
    'thuan buom',
    'phat len',
    'thang hoa',
    'but pha',
    'vuon len',
    'sang sua',
    'thuan chieu',
    'xuoi chieu',
    'nhe nhom',
  ];
  static const List<String> _cumMotPhia = [
    'nghieng han',
    'ro hon han',
    'vuot troi',
    'ap dao',
    'thuan han',
    'vuong han',
    'tot han',
    'xau han',
    'mot phia ro',
    'han ve phia',
    'lech han ve',
    'nghieng ro',
    'lech ro',
    'nghieng manh',
    'lech manh',
  ];

  static String _bien(String van) =>
      chuanHoa(ValidatorDoanNoi.chuanHoaNfc(ValidatorDoanNoi.goKyTuFormat(van)))
          .replaceAll(RegExp(r'[^a-z0-9]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ');

  static bool _coCumKhongPhuDinh(String bien, List<String> cum) {
    final token = bien.trim().split(RegExp(r'\s+'));
    for (final c in cum) {
      final ct = c.split(' ');
      for (var i = 0; i + ct.length <= token.length; i++) {
        var khop = true;
        for (var j = 0; j < ct.length; j++) {
          if (token[i + j] != ct[j]) {
            khop = false;
            break;
          }
        }
        if (!khop) continue;
        final truoc = token.sublist(i >= 3 ? i - 3 : 0, i);
        // Phủ định thật hủy cực tính, nhưng `không chỉ … mà còn`
        // là khẳng định tăng tiến, không hủy.
        var phuDinh = false;
        for (var k = 0; k < truoc.length; k++) {
          if (!const {'khong', 'chua', 'chang'}.contains(truoc[k])) continue;
          final sauPhuDinh = k + 1 < truoc.length
              ? truoc[k + 1]
              : (i < token.length ? token[i] : null);
          if (truoc[k] == 'khong' && sauPhuDinh == 'chi') continue;
          phuDinh = true;
        }
        if (phuDinh) continue;
        return true;
      }
    }
    return false;
  }

  /// Từ số chữ + thang số: cụm số chữ là dãy trọn các từ này
  /// ngăn khoảng trắng/gạch (`mười một`, `một trăm`, `hai
  /// mươi`, `một trăm lẻ một`, `hai mươi lăm`, kể không dấu),
  /// nên dạng lạ khớp TRỌN cụm, không mượn substring đuôi
  /// (`mười một phẩy năm` ≠ gói `một phẩy năm`, `một trăm
  /// phẩy năm`/`hai mươi phẩy năm` không rút thành cụm ngắn).
  static const String _tuSoChu =
      r'(?:mười|mươi|nghìn|triệu|trăm|không|một|bốn|năm|sáu|bảy|tám|chín|lăm|mốt|hai|ba|tư|lẻ|linh|ngàn|tỷ|mot|bon|nam|sau|bay|tam|chin|muoi|lam|tu|le|tram|nghin|ngan|trieu|ty|khong)';
  static const String _cumSoChu = '$_tuSoChu(?:[\\s\\-]+$_tuSoChu)*';
  static const String _donViSo =
      r'(?:năm|tháng|tuần|ngày|giờ|tuổi|mùa|quý|nam|thang|tuan|ngay|gio|tuoi|mua|quy)';
  static const String _duoiDonVi =
      '(?:(?:\\s+|\\s*-\\s*)$_donViSo(?![\\p{L}]))?';
  static const String _duoiDonViBatBuoc =
      '(?:\\s+|\\s*-\\s*)$_donViSo(?![\\p{L}])';

  /// Dạng số thập phân/phân số/phẩy chữ/dạng lạ trọn cụm
  /// (`1,5 tháng`, `1.5 tháng`, `1, 5 tháng`, `1,5-tháng`,
  /// `1-5 tháng`, `1/2 tháng`, `½ tháng`, `một-phẩy-năm
  /// tháng`, `mười một/một trăm/hai mươi phẩy năm tháng`,
  /// `một phẩy một hai ba bốn tháng`, `một phẩy hai mươi lăm
  /// tháng`, `một phần 2 tháng`, `1 phần hai tháng`, `một
  /// phần mười hai tháng`, `một nửa tháng`, kể không dấu/gạch
  /// nối). Chỉ được dùng khi gói nguồn có ĐÚNG dạng này
  /// (chuẩn hóa bỏ dấu, phẩy thập phân về chấm, giữ phân biệt
  /// khoảng trắng sau phẩy/gạch nối/khoảng trắng); gói `5
  /// tháng` + số `1` rời, `2 tháng` + `1`, `1 năm` + `5
  /// tháng`, hay gói substring `một phẩy năm tháng` không cho
  /// phép suy ra dạng lạ nào — lệch dạng là `so-moi`
  /// fail-closed. Gạch số-số chỉ xét trước đơn vị thời gian
  /// trừ tuổi, để khoảng tuổi engine `42–51 tuổi` giữ nguyên
  /// cách xét cặp đuôi cũ.
  static final RegExp _mauSoThapPhanPhanSo = RegExp(
    '(?<![\\p{L}\\p{N}])(?:'
    // Hỗn số + phân số chéo trọn cụm (kể tử/mẫu chữ-số lẫn).
    '\\d+\\s+\\d+\\s*/\\s*\\d+$_duoiDonVi'
    '|(?:\\d+|$_cumSoChu)[\\s\\-]+(?:phẩy|phay)[\\s\\-]+'
    '(?:\\d+(?:[\\s\\-]+\\d+)*|$_cumSoChu)$_duoiDonVi'
    '|(?:\\d+|$_cumSoChu)[\\s\\-]+(?:phần|phan)[\\s\\-]+'
    '(?:\\d+|$_cumSoChu)$_duoiDonVi'
    '|(?:\\d+|$_cumSoChu)\\s*/\\s*(?:\\d+|$_cumSoChu)$_duoiDonVi'
    // Nửa: có tử số thì đơn vị tùy chọn, nửa đứng riêng phải
    // có đơn vị (`nửa đêm` không phải dạng số trước đơn vị).
    '|(?:\\d+|$_cumSoChu)[\\s\\-]+(?:nửa|nua)$_duoiDonVi'
    '|(?:nửa|nua)$_duoiDonViBatBuoc'
    // Phân số Unicode kể hỗn số `1½ tháng`.
    r'|(?:\d+\s*)?[½¼¾⅓⅔⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞]'
    '$_duoiDonVi'
    // Thập phân chữ số kể phẩy/chấm có khoảng trắng lạ, gạch
    // đơn vị; bắt buộc đơn vị để liệt kê `1, 5 việc` không
    // thành thập phân.
    '|\\d+\\s*[.,]\\s*\\d+$_duoiDonViBatBuoc'
    // Gạch số-số trước đơn vị thời gian (trừ tuổi).
    r'|\d+\s*-\s*\d+(?:\s+|\s*-\s*)'
    r'(?:năm|tháng|tuần|ngày|giờ|mùa|quý|nam|thang|tuan|ngay|gio|mua|quy)'
    r'(?![\p{L}])'
    ')',
    caseSensitive: false,
    unicode: true,
  );

  /// Số La Mã hoa trước đơn vị (`II tháng`, `II-tháng`): xét
  /// riêng phân biệt hoa thường để chữ thường `di/vi tháng`
  /// không thành số La Mã; `ii/iii` thường cũng là dạng lạ.
  static final RegExp _mauSoLaMa = RegExp(
    r'(?<![\p{L}\p{N}])(?=[IVXLCDM]|ii|iii)(?:M{0,3}(?:CM|CD|D?C{0,3})'
    r'(?:XC|XL|L?X{0,3})(?:IX|IV|V?I{0,3})|ii|iii)'
    '(?:\\s+|\\s*-\\s*)$_donViSo(?![\\p{L}])',
    unicode: true,
  );

  /// Chuẩn hóa một dạng số lạ để so đúng dạng với gói: bỏ dấu/
  /// hạ thường từng token, phẩy thập phân về chấm, gộp khoảng
  /// trắng, bỏ khoảng trắng quanh `/` và gạch nối; giữ phân
  /// biệt `1, 5` ≠ `1,5`, `một-phẩy-năm` ≠ `một phẩy năm`,
  /// `1,5-tháng` ≠ `1,5 tháng`.
  static String _chuanHoaDangSo(String dang) {
    var s = dang.toLowerCase().replaceAllMapped(
      RegExp(r'[\p{L}\p{N}½¼¾⅓⅔⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞]+', unicode: true),
      (m) => chuanHoa(m.group(0)!).trim(),
    );
    s = s
        .replaceAll(RegExp(r'[‐‑–—]'), '-')
        .replaceAll(',', '.')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .replaceAll(RegExp(r' ?/ ?'), '/')
        .replaceAll(RegExp(r' ?- ?'), '-');
    return s;
  }

  static Set<String> _dangSoThapPhanPhanSo(String van) {
    final sach = chuanHoaVanAPhay(van);
    return {
      for (final m in _mauSoThapPhanPhanSo.allMatches(sach))
        _chuanHoaDangSo(m.group(0)!),
      for (final m in _mauSoLaMa.allMatches(sach)) _chuanHoaDangSo(m.group(0)!),
    };
  }

  /// Gỡ trọn dạng số lạ khỏi văn xét cặp/chữ số: dạng đúng
  /// gói không sinh cặp đuôi/chữ số rời, dạng lệch đã bị
  /// [_dangSoThapPhanPhanSo] gắn `so-moi`.
  static String _goDangSoLa(String van) =>
      van.replaceAll(_mauSoThapPhanPhanSo, ' ').replaceAll(_mauSoLaMa, ' ');

  /// Cặp số-đơn vị trong văn (dạng chuẩn `42 tuoi`, `mot nam`):
  /// chữ số hoặc số viết chữ ngay trước đơn vị thời gian/tuổi.
  /// Cặp số-đơn vị chuẩn hóa về giá trị số (`12 thang`):
  /// số chữ parse CỤM ĐẦY ĐỦ trước đơn vị (`mười hai tháng` =
  /// 12, không rút thành `hai tháng`; `hai mươi mốt/lăm/tư`,
  /// `mười lăm`, `hai trăm lẻ một`…), chữ số giữ giá trị, nên
  /// `12 tháng` trong gói khớp `mười hai tháng` và ngược lại,
  /// còn `hai tháng` không mượn được gói `mười hai tháng`.
  static Set<String> _capSoDonVi(String van) {
    const chuSo = {
      'mot': 1,
      'hai': 2,
      'ba': 3,
      'bon': 4,
      'nam': 5,
      'sau': 6,
      'bay': 7,
      'tam': 8,
      'chin': 9,
    };
    const donVi = {'nam', 'thang', 'tuan', 'ngay', 'gio', 'tuoi', 'mua', 'quy'};
    // Dạng thập phân/phân số/phẩy chữ trước đơn vị không sinh
    // cặp nguyên đuôi (`1,5 tháng` ≠ `5 tháng`, `một phẩy năm
    // tháng` ≠ `1 năm`+`5 tháng`): gỡ trọn dạng khỏi văn xét
    // cặp, dạng đúng/sai do [_dangSoThapPhanPhanSo] quyết.
    final vanSachDang = _goDangSoLa(chuanHoaVanAPhay(van));
    final token = _bien(vanSachDang)
        .trim()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    // Giá trị cụm số token[s..e] nếu cả cụm là một số chữ/chữ số.
    int? giaTriCum(int s, int e) {
      final t = token.sublist(s, e + 1);
      int? duoiMuoi(String w) => w == 'lam' ? 5 : (w == 'tu' ? 4 : chuSo[w]);
      switch (t.length) {
        case 1:
          if (RegExp(r'^\d+$').hasMatch(t[0])) return int.parse(t[0]);
          return t[0] == 'muoi' ? 10 : chuSo[t[0]];
        case 2:
          if (t[0] == 'muoi' && duoiMuoi(t[1]) != null) {
            return 10 + duoiMuoi(t[1])!;
          }
          if (chuSo[t[0]] != null && t[1] == 'muoi') return chuSo[t[0]]! * 10;
          if (chuSo[t[0]] != null && t[1] == 'tram') return chuSo[t[0]]! * 100;
          if (chuSo[t[0]] != null && t[1] == 'nghin') {
            return chuSo[t[0]]! * 1000;
          }
          return null;
        case 3:
          if (chuSo[t[0]] != null && t[1] == 'muoi' && duoiMuoi(t[2]) != null) {
            return chuSo[t[0]]! * 10 + duoiMuoi(t[2])!;
          }
          if (chuSo[t[0]] != null && t[1] == 'tram' && t[2] == 'muoi') {
            return chuSo[t[0]]! * 100 + 10;
          }
          return null;
        case 4:
          if (chuSo[t[0]] != null &&
              t[1] == 'tram' &&
              (t[2] == 'le' || t[2] == 'linh') &&
              chuSo[t[3]] != null) {
            return chuSo[t[0]]! * 100 + chuSo[t[3]]!;
          }
          if (chuSo[t[0]] != null &&
              t[1] == 'tram' &&
              t[2] == 'muoi' &&
              duoiMuoi(t[3]) != null) {
            return chuSo[t[0]]! * 100 + 10 + duoiMuoi(t[3])!;
          }
          if (chuSo[t[0]] != null &&
              t[1] == 'tram' &&
              chuSo[t[2]] != null &&
              t[3] == 'muoi') {
            return chuSo[t[0]]! * 100 + chuSo[t[2]]! * 10;
          }
          return null;
        case 5:
          if (chuSo[t[0]] != null &&
              t[1] == 'tram' &&
              chuSo[t[2]] != null &&
              t[3] == 'muoi' &&
              duoiMuoi(t[4]) != null) {
            return chuSo[t[0]]! * 100 + chuSo[t[2]]! * 10 + duoiMuoi(t[4])!;
          }
          return null;
        default:
          return null;
      }
    }

    final ketQua = <String>{};
    for (var j = 1; j < token.length; j++) {
      if (!donVi.contains(token[j])) continue;
      // Cụm dài nhất kết thúc ngay trước đơn vị.
      for (var s = j - 5 < 0 ? 0 : j - 5; s < j; s++) {
        final giaTri = giaTriCum(s, j - 1);
        if (giaTri != null) {
          ketQua.add('$giaTri ${token[j]}');
          break;
        }
      }
    }
    return ketQua;
  }

  /// Kiểm một mục AI viết. [cau] rỗng/thiếu mã đều là lỗi.
  /// Nguồn kiểm từng câu = E gắn câu (bản gửi đã lọc) + ý chính
  /// payload đã cắt — đúng gói đã gửi, không rộng hơn.
  static List<String> kiem(MucAPhay muc, List<CauAPhay> cau) {
    final loi = <String>{};
    if (cau.isEmpty) return const ['thieu-cau'];
    final theoMaE = {for (final e in muc.canCu) e.ma: e};

    var tongChu = 0;
    final cauDaThay = <String>{};
    for (final c in cau) {
      final van = chuanHoaVanAPhay(c.noiDung);
      if (van.isEmpty) {
        loi.add('cau-rong');
        continue;
      }
      // Câu lặp nguyên văn (sau chuẩn hóa) trong cùng mục: gắn
      // cờ sửa, không hiện văn lặp để đủ độ dài.
      if (!cauDaThay.add(van)) loi.add('cau-lap');
      final eGan = theoMaE[c.maE];
      final nguon = '${muc.yChinhPayload} ${eGan?.noiDungGui ?? ''}';
      final bienNguon = _bien(nguon);
      final soNguon = RegExp(r'\d+')
          .allMatches(nguon)
          .map((m) => m.group(0)!)
          .toSet();
      final capNguon = _capSoDonVi(nguon);
      // Đúng một mã E thuộc mục; mã lạ/mã mục khác loại.
      if (eGan == null) loi.add('ma-e-la');
      // Câu tự chứa mã E/mã mục trong văn = đa căn cứ/lộ mã.
      if (RegExp(r'\bM\d{2}(-E\d+)?\b').hasMatch(van)) {
        loi.add('lo-ma-trong-van');
      }
      // Một câu đúng một câu: terminator nội bộ gộp nhiều câu.
      final soTerminator = RegExp(r'[.!?…]+').allMatches(van).length;
      if (soTerminator > 1 ||
          (soTerminator == 1 && !RegExp(r'[.!?…]["”)]?$').hasMatch(van))) {
        loi.add('cau-gop');
      }
      if (van.contains('?')) loi.add('khuyen');
      if (RegExp(r'[*_`#|>]|\[|\]\(').hasMatch(van)) loi.add('markdown');
      if (RegExp(r'https?://|www\.', caseSensitive: false).hasMatch(van)) {
        loi.add('link');
      }
      tongChu += van.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

      final bien = _bien(van);
      // Thực thể câu ⊆ allowlist E gắn câu + ý chính payload;
      // thực thể của E khác trong mục không được mượn. Sao nhạy
      // cảm cấm tuyệt đối mọi biến thể kể cả rút gọn Khốc/Hư.
      if (ThucTheDongAPhay.coSaoNhayCam(van)) loi.add('sao-nhay-cam');
      final allowCau = <String>{
        ...muc.allowlistYChinhChuan,
        ...?eGan?.allowlistChuan,
      };
      for (final ten in ThucTheDongAPhay.trich(van)) {
        if (ThucTheDongAPhay.saoNhayCam.contains(ten)) {
          loi.add('sao-nhay-cam');
        } else if (!allowCau.contains(ten)) {
          loi.add('thuc-the-ngoai-allowlist');
        }
      }
      // Số ⊆ gói E+ý chính; số-đơn vị xét theo cặp giá trị
      // (`42 tuổi` trong gói không cho phép `42 tháng`; `mười
      // hai tháng` trong gói cho phép `12 tháng` và ngược lại,
      // không cho phép `hai tháng`). Thập phân/phân số/phẩy chữ
      // trước đơn vị chỉ khi gói có đúng dạng đó, lệch là
      // `so-moi` kể cả khi từng chữ số/cặp đuôi có trong gói.
      final dangVan = _dangSoThapPhanPhanSo(van);
      if (dangVan.difference(_dangSoThapPhanPhanSo(nguon)).isNotEmpty) {
        loi.add('so-moi');
      }
      final capVan = _capSoDonVi(van);
      final vanKhongDang = _goDangSoLa(van);
      for (final m in RegExp(r'\d+').allMatches(vanKhongDang)) {
        final so = m.group(0)!;
        final khopCapChu = capVan.any(
          (cap) => cap.startsWith('$so ') && capNguon.contains(cap),
        );
        if (!soNguon.contains(so) && !khopCapChu) loi.add('so-moi');
      }
      if (capVan.difference(capNguon).isNotEmpty) {
        loi.add('so-thoi-gian-ngoai-goi');
      }
      // Khuyên/phán/tuyệt đối: danh sách đóng hiện có + bổ sung.
      for (final cum in [
        ...TuViAiKiem.cumCam,
        ...ValidatorLuanSau.cumPhanChac,
        ...ValidatorLuanSau.cumGoiYNgoaiDanhSach,
        ..._cumTuyetDoi,
      ]) {
        if (chuaCum(bien, _bien(cum).trim())) {
          loi.add('khuyen-phan-tuyet-doi');
          break;
        }
      }
      // Chuẩn hóa dấu câu ngăn cách thành khoảng trắng TRƯỚC
      // regex khuyên: `Hãy—giữ`, `Cần: giữ`, `Việc: tránh`,
      // `nên—xem xét` đều về dạng token cách nhau một dấu cách.
      final thap = van
          .toLowerCase()
          .replaceAll(RegExp(r'[^\p{L}\p{N}\s]+', unicode: true), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      // Hành vi đóng sau cần/phải/nên/hãy/đừng/chớ (kể cần phải,
      // trạng từ chen giữa kể trạng từ đôi/ba: `cần thật kỹ
      // giữ`, `hãy ngay lập tức xem xét`) và việc/điều
      // tránh/cần làm… đều là khuyên trá hình; gồm `cần thận
      // trọng`, `nên xem xét`, `lưu ý`, `ưu tiên`. Danh từ sau
      // cần (`cần thời gian`) không thuộc danh sách hành vi nên
      // không dương tính giả.
      const hanhViDong =
          r'(?:tránh|cân nhắc|thận trọng|cẩn thận|xem xét|lưu ý|'
          r'ưu tiên|chú ý|quyết định|sắp xếp|trao đổi|đầu tư|'
          r'thực hiện|nghỉ ngơi|tập luyện|kiểm tra|theo dõi|chuẩn bị|'
          r'hạn chế|tiếp tục|bắt đầu|kết thúc|nói chuyện|chia sẻ|'
          r'tiết kiệm|chi tiêu|thanh toán|trả nợ|vay mượn|rời đi|'
          r'ở lại|giữ|mua|bán|vay|chốt|hoãn|chọn|làm|đi|nghỉ|ăn|'
          r'uống|ngủ|tập|khám|tăng|giảm|dừng|ký|nộp|gửi|gọi|gặp|'
          r'chuyển|đổi|mở|đóng|rời|đến|về)';
      const trangTuChen =
          r'(?:(?:sớm|ngay lập tức|ngay|luôn luôn|luôn|thật sự|'
          r'thật|kỹ càng|kỹ|chủ động|cẩn thận|thận trọng|từ từ|'
          r'dần dần|nhanh chóng|chậm rãi|rất|hết sức|tức thì)\s+){0,3}';
      if (RegExp(r'(^| )(hãy|đừng|chớ)(?= |$)').hasMatch(thap) ||
          RegExp(r'(^| )(bạn|anh|chị|em|mình|ta) nên(?= |$)').hasMatch(thap) ||
          // Lưu ý/ưu tiên/chú ý đứng riêng cũng là khuyên.
          RegExp(r'(^| )(lưu ý|ưu tiên|chú ý)(?= |$)').hasMatch(thap) ||
          RegExp(
            '(^| )(?:cần|phải|nên|hãy|đừng|chớ)'
            '(?: phải)? $trangTuChen$hanhViDong'
            r'(?= |$)',
          ).hasMatch(thap) ||
          // Việc/điều tránh… và việc/điều cần/phải/nên + hành vi.
          RegExp(
            '(^| )(?:việc|điều) '
            '(?:(?:tránh|cân nhắc|thận trọng|xem xét|lưu ý|ưu tiên)'
            '|(?:cần|phải|nên)(?: phải)?'
            ' $trangTuChen$hanhViDong)'
            r'(?= |$)',
          ).hasMatch(thap) ||
          // Tránh ở đầu câu = mệnh lệnh (`Tránh quyết định…`).
          RegExp(r'^tránh \p{L}', unicode: true).hasMatch(thap)) {
        loi.add('khuyen');
      }
      // Chiều phía: câu gắn E thuận không mang cực tính vướng
      // (và ngược lại); mục trung tính cấm khẳng định một phía.
      final chieu = eGan?.chieu ?? muc.phia;
      if (chieu == 'thuan' && _coCumKhongPhuDinh(bien, _cumCucTinhVuong)) {
        loi.add('chieu-phia');
      }
      if (chieu == 'vuong' && _coCumKhongPhuDinh(bien, _cumCucTinhThuan)) {
        loi.add('chieu-phia');
      }
      if (muc.phia == 'trungTinh' && _coCumKhongPhuDinh(bien, _cumMotPhia)) {
        loi.add('chieu-phia');
      }
      // Nhân quả/thời gian + danh từ vai trò ngoài gói E+ý
      // chính. `nên` nối nhân quả xét token gốc đúng dấu nên
      // `nền tảng`/`nén` không dương tính giả nhân quả.
      for (final cum in _cumNhanQuaThoiGian) {
        if (chuaCum(bien, cum) && !chuaCum(bienNguon, cum)) {
          loi.add('nhan-qua-thoi-gian-ngoai-goi');
          break;
        }
      }
      final tokenNenGoc = ValidatorDoanNoi.tokenChu(van)
          .map((t) => t.toLowerCase())
          .toSet();
      final tokenNenNguon = ValidatorDoanNoi.tokenChu(nguon)
          .map((t) => t.toLowerCase())
          .toSet();
      if (tokenNenGoc.contains('nên') && !tokenNenNguon.contains('nên')) {
        loi.add('nhan-qua-thoi-gian-ngoai-goi');
      }
      for (final cum in _danhTuVaiTro) {
        if (chuaCum(bien, cum) && !chuaCum(bienNguon, cum)) {
          loi.add('danh-tu-vai-tro-ngoai-allowlist');
          break;
        }
      }
      // Vợ/chồng đơn (theo dấu gốc, không bắt vô/chống).
      final tokenGoc = ValidatorDoanNoi.tokenChu(van)
          .map((t) => t.toLowerCase())
          .toSet();
      final tokenNguonGoc = ValidatorDoanNoi.tokenChu(nguon)
          .map((t) => t.toLowerCase())
          .toSet();
      if (tokenGoc
          .intersection(const {'vợ', 'chồng'})
          .any((t) => !tokenNguonGoc.contains(t))) {
        loi.add('danh-tu-vai-tro-ngoai-allowlist');
      }
      // Tiếng Việt có dấu + âm tiết hợp lệ (cùng chuẩn §4.8).
      final token = ValidatorDoanNoi.tokenChu(van);
      if (token.isNotEmpty) {
        final coDau = token
            .where(
              (t) => t
                  .split('')
                  .any(
                    (ch) =>
                        'àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộ'
                                'ơờớởỡợùúủũụưừứửữựỳýỷỹỵđ'
                            .contains(ch.toLowerCase()),
                  ),
            )
            .length;
        if (coDau * 100 < 35 * token.length) loi.add('ngon-ngu-dau');
        final hopLe = token.where(ValidatorDoanNoi.amTietHopLe).length;
        if (hopLe * 100 < 80 * token.length) loi.add('am-tiet');
      }
    }
    if (tongChu < muc.doDaiMin) loi.add('do-dai-ngan');
    if (tongChu > muc.doDaiMax) loi.add('do-dai-dai');
    return loi.toList();
  }
}

/// Service A′ qua [ChatAiLuanSauFn] hiện có (AiService adapter,
/// chế độ khung khóa: không retry nội bộ/không redirect — lịch
/// 4 request ở đây là nơi thử lại duy nhất, mỗi attempt tính sổ).
class APhayAiService {
  APhayAiService({required ChatAiLuanSauFn chatFn}) : _chat = chatFn;
  final ChatAiLuanSauFn _chat;

  static const int tokenVaoToiDa = TranLuanSau.tokenVaoToiDa; // 10000
  static const int tokenRaToiDa = TranLuanSau.tokenRaToiDa; // 6000
  static const int soRequestToiDa = TranLuanSau.soRequestToiDa; // 4

  /// Phân bổ bound từng request (vào/ra), tổng đúng trần sổ
  /// 10.000/6.000: R1 lớp 2 4350/2900, R2 tháng 3050/1600,
  /// R3 sửa 1350/800, R4 retry 1250/700. Phân bổ lại 17/12 sau
  /// phản biện/audit: công thức cấp ra (trần chữ×2,2+40/mục+
  /// 150) của R1/R2 trên P1–P6/S1 không tự vượt phân bổ nữa
  /// (trước đây 3010>2600, 1692>1400 bị kẹp cụt); ứng viên thu
  /// hẹp theo cả vào lẫn ra, ưu tiên tháng ở R3/R4. R3/R4
  /// phân bổ lại theo sổ còn lại thật ([phanBoDong]), không
  /// khóa cứng phân bổ khi R1/R2 dùng ít/nhiều hơn ước. Mô
  /// phỏng sửa 1 mục tháng P1–P6/S1 ở harness offline + đăng ký.
  static const List<(int, int)> phanBoBound = [
    (4350, 2900),
    (3050, 1600),
    (1350, 800),
    (1250, 700),
  ];

  /// Bound động của một request theo sổ đã dùng thật: R1/R2
  /// phân bổ cố định; R3 nhận phần sổ còn lại theo tỉ lệ phân
  /// bổ gốc R3/(R3+R4) (giữ phần cho R4), R4 nhận toàn bộ sổ
  /// còn lại. Sổ còn lại âm (đã vượt) thì bound 0.
  static (int, int) phanBoDong(int chiSoRequest, int soVao, int soRa) {
    if (chiSoRequest < 2) return phanBoBound[chiSoRequest];
    final conVao = tokenVaoToiDa - soVao;
    final conRa = tokenRaToiDa - soRa;
    if (conVao <= 0 || conRa <= 0) return (0, 0);
    if (chiSoRequest >= 3) return (conVao, conRa);
    final (r3Vao, r3Ra) = phanBoBound[2];
    final (r4Vao, r4Ra) = phanBoBound[3];
    return (
      (conVao * r3Vao / (r3Vao + r4Vao)).ceil(),
      (conRa * r3Ra / (r3Ra + r4Ra)).ceil(),
    );
  }

  /// Planner bound tối ưu (thuần, test được bằng chi phí trừu
  /// tượng): chọn tập S cho request hiện tại; khi [haiLuot]
  /// (R3) đồng thời giữ sổ cho tập T tối ưu ở request sau (R4)
  /// sao cho tổng chi phí S+T không vượt sổ còn lại. MỌI tháng
  /// hoãn — vì không vừa bound, vì gộp với mục chọn sớm không
  /// vừa, hay vì cấp ra — đều được giữ sổ qua T; lớp 2/tháng
  /// chọn sớm ở S không được ăn nhu cầu của tháng hoãn còn vừa
  /// sổ còn lại. Mục tiêu theo thứ tự: tối đa tháng phủ S∪T,
  /// tối đa lớp 2 phủ, tối đa tháng ở S (thử sớm còn retry),
  /// tối đa lớp 2 ở S, chi phí thấp, rồi thứ tự ưu tiên ứng
  /// viên (tháng trước lớp 2 do nơi gọi sắp). Chi phí một tập
  /// không rỗng = [chiPhiCoDinh] + tổng [chiPhiMuc] (vào/ra);
  /// tập rỗng chi phí 0. Trả chỉ số S theo thứ tự ứng viên.
  /// Vd trừu tượng lớp2 700/tháng 1300/lớp2 650, bound 1350,
  /// sổ 2600: chọn tháng 1300 ở S, không chọn hai lớp 2 ăn sổ
  /// làm tháng hoãn hết vừa R4.
  static List<int> chonChiSoBoundToiUu({
    required List<bool> laThang,
    required List<(int, int)> chiPhiMuc,
    required (int, int) chiPhiCoDinh,
    required int boundVao,
    required int boundRa,
    required int conVao,
    required int conRa,
    required bool haiLuot,
  }) {
    final n = laThang.length;
    if (n == 0 || conVao <= 0 || conRa <= 0) return const [];
    final bVao = boundVao < conVao ? boundVao : conVao;
    final bRa = boundRa < conRa ? boundRa : conRa;
    if (bVao <= 0 || bRa <= 0) return const [];
    // Hậu tố đếm tháng/lớp2 để cắt nhánh không thể thắng.
    final hauThang = List<int>.filled(n + 1, 0);
    final hauLop2 = List<int>.filled(n + 1, 0);
    for (var i = n - 1; i >= 0; i--) {
      hauThang[i] = hauThang[i + 1] + (laThang[i] ? 1 : 0);
      hauLop2[i] = hauLop2[i + 1] + (laThang[i] ? 0 : 1);
    }

    var totS = <int>[];
    var totT = <int>[];
    // (tháng phủ, lớp2 phủ, tháng S, lớp2 S, -chi phí vào, -chi phí ra)
    var totDiem = (0, 0, 0, 0, 0, 0);
    bool diemTotHon(
      (int, int, int, int, int, int) a,
      (int, int, int, int, int, int) b,
    ) {
      final la = [a.$1, a.$2, a.$3, a.$4, a.$5, a.$6];
      final lb = [b.$1, b.$2, b.$3, b.$4, b.$5, b.$6];
      for (var i = 0; i < la.length; i++) {
        if (la[i] != lb[i]) return la[i] > lb[i];
      }
      return false;
    }

    bool lexTotHon(List<int> a, List<int> b) {
      // Ưu tiên chứa ứng viên sớm hơn (thứ tự ưu tiên đầu vào).
      final tapA = a.toSet();
      final tapB = b.toSet();
      for (var i = 0; i < n; i++) {
        if (tapA.contains(i) != tapB.contains(i)) return tapA.contains(i);
      }
      return false;
    }

    void xet(List<int> sChon, List<int> tChon, int chiVao, int chiRa) {
      final thangS = sChon.where((i) => laThang[i]).length;
      final thangT = tChon.where((i) => laThang[i]).length;
      final diem = (
        thangS + thangT,
        (sChon.length - thangS) + (tChon.length - thangT),
        thangS,
        sChon.length - thangS,
        -chiVao,
        -chiRa,
      );
      if (diemTotHon(diem, totDiem) ||
          (diem == totDiem &&
              (lexTotHon(sChon, totS) ||
                  (!lexTotHon(totS, sChon) && lexTotHon(tChon, totT))))) {
        totDiem = diem;
        totS = List.of(sChon);
        totT = List.of(tChon);
      }
    }

    // Nghiệm tham lam khởi đầu để cắt nhánh: lấp S theo ưu tiên
    // rồi T, và lấp T trước (hoãn tháng gộp R4) rồi S.
    void thamLam(bool sTruoc) {
      final sChon = <int>[];
      final tChon = <int>[];
      var sVao = 0, sRa = 0, tVao = 0, tRa = 0;
      bool themS(int i) {
        final v = (sChon.isEmpty ? chiPhiCoDinh.$1 : 0) + chiPhiMuc[i].$1;
        final r = (sChon.isEmpty ? chiPhiCoDinh.$2 : 0) + chiPhiMuc[i].$2;
        if (sVao + v > bVao ||
            sRa + r > bRa ||
            sVao + v + tVao > conVao ||
            sRa + r + tRa > conRa) {
          return false;
        }
        sChon.add(i);
        sVao += v;
        sRa += r;
        return true;
      }

      bool themT(int i) {
        if (!haiLuot) return false;
        final v = (tChon.isEmpty ? chiPhiCoDinh.$1 : 0) + chiPhiMuc[i].$1;
        final r = (tChon.isEmpty ? chiPhiCoDinh.$2 : 0) + chiPhiMuc[i].$2;
        if (sVao + tVao + v > conVao || sRa + tRa + r > conRa) {
          return false;
        }
        tChon.add(i);
        tVao += v;
        tRa += r;
        return true;
      }

      for (var i = 0; i < n; i++) {
        if (sTruoc) {
          if (!themS(i)) themT(i);
        } else {
          if (!themT(i)) themS(i);
        }
      }
      xet(sChon, tChon, sVao + tVao, sRa + tRa);
    }

    thamLam(true);
    if (haiLuot) thamLam(false);

    final sHien = <int>[];
    final tHien = <int>[];
    void duyet(
      int i,
      int sVao,
      int sRa,
      int tVao,
      int tRa,
      int thangPhu,
      int lop2Phu,
      int thangS,
    ) {
      if (i == n) {
        xet(sHien, tHien, sVao + tVao, sRa + tRa);
        return;
      }
      // Cắt nhánh: dù lấy hết phần còn lại cũng không thắng
      // điểm tốt nhất ở ba tiêu chí đầu thì dừng.
      final thangToiDa = thangPhu + hauThang[i];
      if (thangToiDa < totDiem.$1) return;
      if (thangToiDa == totDiem.$1) {
        final lop2ToiDa = lop2Phu + hauLop2[i];
        if (lop2ToiDa < totDiem.$2) return;
        if (lop2ToiDa == totDiem.$2 && thangS + hauThang[i] < totDiem.$3) {
          return;
        }
      }
      final (mVao, mRa) = chiPhiMuc[i];
      // Gán S.
      final themSVao = (sHien.isEmpty ? chiPhiCoDinh.$1 : 0) + mVao;
      final themSRa = (sHien.isEmpty ? chiPhiCoDinh.$2 : 0) + mRa;
      if (sVao + themSVao <= bVao &&
          sRa + themSRa <= bRa &&
          sVao + themSVao + tVao <= conVao &&
          sRa + themSRa + tRa <= conRa) {
        sHien.add(i);
        duyet(
          i + 1,
          sVao + themSVao,
          sRa + themSRa,
          tVao,
          tRa,
          thangPhu + (laThang[i] ? 1 : 0),
          lop2Phu + (laThang[i] ? 0 : 1),
          thangS + (laThang[i] ? 1 : 0),
        );
        sHien.removeLast();
      }
      // Gán T (giữ sổ request sau, chỉ R3).
      if (haiLuot) {
        final themTVao = (tHien.isEmpty ? chiPhiCoDinh.$1 : 0) + mVao;
        final themTRa = (tHien.isEmpty ? chiPhiCoDinh.$2 : 0) + mRa;
        if (sVao + tVao + themTVao <= conVao && sRa + tRa + themTRa <= conRa) {
          tHien.add(i);
          duyet(
            i + 1,
            sVao,
            sRa,
            tVao + themTVao,
            tRa + themTRa,
            thangPhu + (laThang[i] ? 1 : 0),
            lop2Phu + (laThang[i] ? 0 : 1),
            thangS,
          );
          tHien.removeLast();
        }
      }
      // Bỏ qua ứng viên này ở cả hai lượt.
      duyet(i + 1, sVao, sRa, tVao, tRa, thangPhu, lop2Phu, thangS);
    }

    duyet(0, 0, 0, 0, 0, 0, 0, 0);
    return totS;
  }

  /// Thu hẹp/rút payload tối ưu theo [chonChiSoBoundToiUu]:
  /// ứng viên sắp tháng trước lớp 2 (ổn định theo thứ tự vào),
  /// chi phí cố định một request = ước system+vỏ payload/cấp
  /// ra 150, chi phí từng mục = ước ký tự JSON mục/1,7 (làm
  /// tròn lên, bảo thủ hơn ước gộp thật ≤ số mục token) + cấp
  /// ra mục. R3 planner hai lượt giữ sổ R4 cho mọi tháng hoãn
  /// vì bound/gộp/cấp ra và chọn tháng tối ưu trước: vd tháng
  /// A ước 1200 + tháng B ước 1450, sổ còn 2600, bound R3
  /// 1350 — chọn A ở R3 làm B hết vừa R4, nên R3 rỗng để R4
  /// gộp A+B vừa sổ; lớp 2 chỉ vào R3 khi vẫn giữ đủ sổ cho
  /// tập tháng hoãn tối ưu. R1/R2/R4 planner một lượt tối đa
  /// tháng rồi lớp 2 trong bound. Rỗng = không gửi request
  /// này (R3 rỗng chờ R4, không bỏ tháng).
  static List<MucAPhay> chonVuaBound({
    required List<MucAPhay> ungVien,
    required int chiSoRequest,
    required int soVao,
    required int soRa,
    Map<String, List<String>>? loiGanCo,
  }) {
    final (boundVao, boundRa) = phanBoDong(chiSoRequest, soVao, soRa);
    final conVao = tokenVaoToiDa - soVao;
    final conRa = tokenRaToiDa - soRa;
    if (ungVien.isEmpty || conVao <= 0 || conRa <= 0) return const [];
    // Tháng trước lớp 2, ổn định thứ tự vào trong từng nhóm.
    final thuTu = List<int>.generate(ungVien.length, (i) => i)
      ..sort((a, b) {
        final thangA = ungVien[a].nhom == 'thang' ? 0 : 1;
        final thangB = ungVien[b].nhom == 'thang' ? 0 : 1;
        return thangA != thangB ? thangA - thangB : a - b;
      });
    final sap = [for (final i in thuTu) ungVien[i]];
    // Chi phí cố định: ước messages vỏ rỗng (system + payload
    // không mục) trừ phần dấu phẩy thừa, cấp ra vỏ 150.
    final voRong = dungMessages(muc: const [], loiGanCo: loiGanCo);
    final coDinhVao = uocTinhTokenVao(voRong);
    final chiPhiMuc = <(int, int)>[
      for (final m in sap)
        (
          ((jsonEncode(_mucPayload(m, loiGanCo)).length + 1) / 1.7).ceil(),
          m.doDaiMax * 22 ~/ 10 + 40,
        ),
    ];
    final chonChiSo = chonChiSoBoundToiUu(
      laThang: [for (final m in sap) m.nhom == 'thang'],
      chiPhiMuc: chiPhiMuc,
      chiPhiCoDinh: (coDinhVao, 150),
      boundVao: boundVao,
      boundRa: boundRa,
      conVao: conVao,
      conRa: conRa,
      haiLuot: chiSoRequest == 2,
    );
    return [for (final i in chonChiSo) sap[i]];
  }

  /// Prompt hệ thống hằng số — không few-shot/RAG, không nội
  /// dung biến thiên ngoài JSON gói căn cứ ở user message.
  /// Prompt khớp đúng trường payload gửi (`ma/vai/phia/yChinh/
  /// canCu[maE,noiDung,quanHe,chieu]/doDaiChu`, sửa thêm
  /// `loiGanCo`): không nhắc nhãn/nhóm không gửi; gói độ dài
  /// vòng 2 nêu sàn–trần `doDaiChu` là tổng chữ từng mục, số
  /// câu tối thiểu theo số E, tự đếm chữ trước khi trả và mã
  /// sửa `do-dai-ngan:can-toi-thieu-<sàn>-chu` mang sàn cụ thể
  /// của đúng mục (không đổi trường payload/validator/ngưỡng);
  /// thực thể
  /// đúng từng E gắn câu (chỉ thực thể đã nêu trong `noiDung`
  /// của E đó hoặc ý chính, đúng gói validator kiểm — không
  /// trường allowlist hợp mục để mượn thực thể E khác, và
  /// không lặp allowlist từng E làm payload vượt bound R1/R2);
  /// cấm nêu tên sao nhạy cảm.
  static const String systemPrompt =
      'Bạn viết trọn từng mục luận sâu tiếng Việt từ gói căn cứ '
      'engine cấp trong JSON. Mỗi mục có mã, vai, phía, ý chính '
      'engine, danh sách căn cứ đánh mã E kèm nội dung, quan hệ '
      'và chiều, cùng doDaiChu; mục sửa thêm mã lỗi gắn cờ. '
      'Độ dài cứng: doDaiChu=[sàn,trần]=tổng chữ mọi câu/mục. '
      'Câu tối thiểu 1E:2, 2E:3, 3E:4, từ 4E:bằng số E; mỗi E '
      '≥1 câu, câu thêm gắn lại E, 22–28 chữ/câu. Tự đếm tổng '
      'chữ/mục; chỉ trả khi sàn≤tổng≤trần (thiếu viết thêm, '
      'thừa rút gọn, đếm lại). do-dai-ngan:can-toi-thieu-<sàn>-'
      'chu: sửa ≥sàn sau mã, ≤doDaiChu[1]. Viết mỗi mục thành '
      'một đoạn mạch lạc, tiếng Việt có dấu đầy đủ, giọng khuynh '
      'hướng có điều kiện, không lặp nguyên văn một câu trong '
      'cùng mục. Mỗi câu gắn đúng một mã E thuộc chính mục đó và '
      'chỉ nói điều căn cứ đó cùng ý chính nâng đỡ; cấm câu tổng '
      'hợp nhiều căn cứ. Mỗi câu chỉ nêu thực thể đã nêu trong '
      'noiDung của đúng E gắn câu đó hoặc trong ý chính của '
      'mục; không mượn thực thể của E khác dù cùng mục, không '
      'thêm sao, cung, hóa, chi, số, mốc thời gian, quan hệ nhân '
      'quả hay danh từ vai trò ngoài gói căn cứ. Tuyệt đối không '
      'nêu tên sao nhạy cảm hay biến thể rút gọn/không dấu của '
      'chúng; căn cứ ghi "mặt nhạy cảm" thì chỉ dùng đúng cụm '
      'đó, không đoán tên sao. Không khuyên hành '
      'động, không phán chắc, không hứa kết quả, không tuyệt đối '
      'hóa; chiều thuận/vướng của câu phải khớp căn cứ E gắn '
      'kèm. Chỉ trả JSON đóng dạng '
      '{"muc":[{"ma":"M01","cau":[{"maE":"M01-E1","noiDung":"..."}]}]} '
      'đúng mã các mục được hỏi, không markdown, không chữ ngoài JSON.';

  /// Payload đóng một request: chỉ trường gói căn cứ cho phép.
  /// [loiGanCo] chỉ ở request sửa/retry: mã mục → mã lỗi đóng +
  /// chỉ số câu gắn cờ (không gửi văn AI cũ).
  static Map<String, Object?> _mucPayload(
    MucAPhay m,
    Map<String, List<String>>? loiGanCo,
  ) => {
    'ma': m.ma,
    'vai': m.vai,
    'phia': m.phia,
    'yChinh': m.yChinhPayload,
    'canCu': [
      for (final e in m.canCu)
        {
          'maE': e.ma,
          'noiDung': e.noiDungGui,
          'quanHe': e.quanHe,
          'chieu': e.chieu,
        },
    ],
    'doDaiChu': [m.doDaiMin, m.doDaiMax],
    if (loiGanCo != null && loiGanCo[m.ma] != null)
      'loiGanCo': [
        for (final loi in loiGanCo[m.ma]!)
          if (loi == 'do-dai-ngan')
            'do-dai-ngan:can-toi-thieu-${m.doDaiMin}-chu'
          else
            loi,
      ],
  };

  static Map<String, Object?> dungPayload({
    required List<MucAPhay> muc,
    Map<String, List<String>>? loiGanCo,
  }) => {
    'phienBan': 1,
    'yeuCau': 'luanSauAPhayV1',
    'muc': [for (final m in muc) _mucPayload(m, loiGanCo)],
  };

  static List<Map<String, String>> dungMessages({
    required List<MucAPhay> muc,
    Map<String, List<String>>? loiGanCo,
  }) => [
    {'role': 'system', 'content': systemPrompt},
    {
      'role': 'user',
      'content': jsonEncode(dungPayload(muc: muc, loiGanCo: loiGanCo)),
    },
  ];

  /// Ước input bảo thủ: ký tự/1,7 + biên 200 (chặt hơn hiệu
  /// chuẩn ký tự/1,9 của khung khóa; bound trước gọi mục 10–11).
  static int uocTinhTokenVao(List<Map<String, String>> messages) =>
      (messages.fold<int>(0, (t, m) => t + (m['content']?.length ?? 0)) / 1.7)
          .ceil() +
      200;

  /// Công thức cấp ra theo mục: trần chữ × 2,2 + 40/mục (khóa
  /// JSON/mã E) + biên 150/request (vỏ JSON). Không kẹp cụt
  /// theo phân bổ: nơi gọi thu hẹp ứng viên tới khi công thức
  /// vừa phân bổ ra + sổ còn lại (ưu tiên tháng), nên cấp ra
  /// không tự vượt phân bổ.
  static int congThucCapRa(List<MucAPhay> muc) =>
      muc.fold<int>(0, (t, m) => t + m.doDaiMax * 22 ~/ 10 + 40) + 150;

  static int capRaCho(List<MucAPhay> muc, int chiSoRequest) =>
      congThucCapRa(muc);

  /// Trần parser phản hồi provider: raw dài hơn [doDaiRawToiDa]
  /// ký tự hoặc lồng sâu hơn [doSauJsonToiDa] cấp (cấu trúc
  /// hợp lệ chỉ sâu 4: gốc/mục/câu) đều hỏng toàn phản hồi
  /// (`json-hong` ở service), không đệ quy vô hạn/tràn ngăn xếp.
  static const int doDaiRawToiDa = 100000;
  static const int doSauJsonToiDa = 32;

  /// JSON thô có trùng khóa trong bất kỳ object nào không
  /// (kể khóa viết escape `\u006d` giải mã trùng khóa thường).
  /// `jsonDecode` tự nuốt trùng khóa (bản sau thắng) nên phải
  /// quét thô riêng; trùng khóa/vượt trần độ dài-độ sâu = gắn
  /// cờ hỏng phản hồi.
  static bool coTrungKhoaJson(String raw) {
    if (raw.length > doDaiRawToiDa) return true;
    var i = 0;
    final n = raw.length;
    void boTrang() {
      while (i < n && ' \t\n\r'.contains(raw[i])) {
        i++;
      }
    }

    String? docChuoi() {
      if (i >= n || raw[i] != '"') return null;
      final batDau = i;
      i++;
      while (i < n) {
        if (raw[i] == '\\') {
          i += 2;
          continue;
        }
        if (raw[i] == '"') {
          i++;
          try {
            final v = jsonDecode(raw.substring(batDau, i));
            return v is String ? v : null;
          } catch (_) {
            return null;
          }
        }
        i++;
      }
      return null;
    }

    bool docGiaTri([int doSau = 0]) {
      if (doSau > doSauJsonToiDa) return false;
      boTrang();
      if (i >= n) return false;
      final c = raw[i];
      if (c == '{') {
        i++;
        final khoa = <String>{};
        boTrang();
        if (i < n && raw[i] == '}') {
          i++;
          return true;
        }
        while (i < n) {
          boTrang();
          final k = docChuoi();
          if (k == null || !khoa.add(k)) return false;
          boTrang();
          if (i >= n || raw[i] != ':') return false;
          i++;
          if (!docGiaTri(doSau + 1)) return false;
          boTrang();
          if (i < n && raw[i] == ',') {
            i++;
            continue;
          }
          if (i < n && raw[i] == '}') {
            i++;
            return true;
          }
          return false;
        }
        return false;
      }
      if (c == '[') {
        i++;
        boTrang();
        if (i < n && raw[i] == ']') {
          i++;
          return true;
        }
        while (i < n) {
          if (!docGiaTri(doSau + 1)) return false;
          boTrang();
          if (i < n && raw[i] == ',') {
            i++;
            continue;
          }
          if (i < n && raw[i] == ']') {
            i++;
            return true;
          }
          return false;
        }
        return false;
      }
      if (c == '"') return docChuoi() != null;
      // Số/true/false/null: nuốt tới dấu phân cách.
      final batDau = i;
      while (i < n && !' \t\n\r,]}'.contains(raw[i])) {
        i++;
      }
      return i > batDau;
    }

    if (!docGiaTri()) return true;
    boTrang();
    return i != n;
  }

  /// Parse JSON đóng strict: trùng khóa thô bất kỳ cấp, khóa
  /// lạ/thiếu, sai kiểu, phần tử lạ (không phải object, mã mục
  /// ngoài tập được hỏi, trùng mã mục, câu rỗng/sai cấu trúc)
  /// đều HỎNG TOÀN PHẢN HỒI (null, service mã `json-hong`) —
  /// không loại riêng mục lạ rồi gộp phần còn lại, không bản
  /// tốt sau sống lại; raw vượt trần độ dài/độ sâu cũng null. Mục
  /// thiếu hẳn trong danh sách không phải phần tử lạ: trả map
  /// thiếu mục đó để lịch sửa/retry hỏi lại.
  static Map<String, List<CauAPhay>>? phanTichJson(
    String raw,
    Set<String> maMucChoPhep,
  ) {
    if (raw.length > doDaiRawToiDa) return null;
    final sach = raw.trim();
    try {
      if (coTrungKhoaJson(sach)) return null;
    } catch (_) {
      return null;
    }
    Object? goc;
    try {
      goc = jsonDecode(sach);
    } catch (_) {
      return null;
    }
    if (goc is! Map) return null;
    if (goc.keys.toSet().length != 1 || !goc.containsKey('muc')) return null;
    final danhSach = goc['muc'];
    if (danhSach is! List) return null;
    final ketQua = <String, List<CauAPhay>>{};
    for (final phanTu in danhSach) {
      if (phanTu is! Map) return null;
      if (phanTu.keys.toSet().length != 2 ||
          !phanTu.containsKey('ma') ||
          !phanTu.containsKey('cau')) {
        return null;
      }
      final ma = phanTu['ma'];
      if (ma is! String || !maMucChoPhep.contains(ma)) return null;
      if (ketQua.containsKey(ma)) return null;
      final cauTho = phanTu['cau'];
      if (cauTho is! List || cauTho.isEmpty) return null;
      final cau = <CauAPhay>[];
      for (final c in cauTho) {
        if (c is! Map ||
            c.keys.toSet().length != 2 ||
            !c.containsKey('maE') ||
            !c.containsKey('noiDung') ||
            c['maE'] is! String ||
            c['noiDung'] is! String) {
          return null;
        }
        cau.add(
          CauAPhay(maE: c['maE'] as String, noiDung: c['noiDung'] as String),
        );
      }
      ketQua[ma] = cau;
    }
    return ketQua;
  }

  /// Chạy một lượt A′. Không ném lỗi provider ra nơi gọi; mục
  /// hỏng/thiếu/hủy/vượt bound đều fallback offline từng mục,
  /// mục đã đạt trước hủy được giữ.
  Future<KetQuaAPhay> chay(BaiAPhay bai, {bool Function()? daHuy}) async {
    final huy = daHuy ?? () => false;
    final vanHien = {for (final m in bai.muc) m.ma: m.vanOffline};
    final cauTheoMuc = <String, List<CauAPhay>>{};
    final attemptsKetQua = <AttemptAPhay>[];
    final maAiDat = <String>{};
    final loiTheoMuc = <String, List<String>>{};
    final maLoi = <String>{};
    var soVao = 0;
    var soRa = 0;
    int? vaoBao;
    int? raBao;
    var soAttempt = 0;
    var dungGoi = false;

    KetQuaAPhay ketQua() {
      if (bai.muc.any((m) => !m.coTheGui)) {
        maLoi.add('muc-thieu-can-cu');
      }
      final dat = maAiDat.length;
      final tongGui = bai.muc.where((m) => m.coTheGui).length;
      return KetQuaAPhay(
        vanHien: Map.unmodifiable(vanHien),
        cauTheoMuc: Map.unmodifiable({
          for (final e in cauTheoMuc.entries)
            e.key: List<CauAPhay>.unmodifiable(e.value),
        }),
        attempts: List.unmodifiable(attemptsKetQua),
        maAiDat: Set.unmodifiable(maAiDat),
        soRequest: soAttempt,
        tokenVaoSo: soVao,
        tokenRaSo: soRa,
        tokenVaoBao: vaoBao,
        tokenRaBao: raBao,
        maLoi: [
          if (!bai.duChuan)
            'dan-y-hong'
          else if (dat >= tongGui && !huy())
            'dat-du'
          else if (dat > 0)
            'dat-mot-phan'
          else
            'khong-dat',
          ...maLoi,
        ],
        daHuy: huy(),
        loiTheoMuc: Map.unmodifiable(loiTheoMuc),
      );
    }

    if (!bai.duChuan) return ketQua();
    if (huy()) {
      maLoi.add('da-huy');
      return ketQua();
    }

    final tranRequest = AiTranRequest(soRequestToiDa);
    final theoMa = {for (final m in bai.muc) m.ma: m};

    // Một request logic. Trả true nếu còn được gọi request sau.
    Future<void> goiMotLuot({
      required int chiSoRequest,
      required List<MucAPhay> ungVien,
      Map<String, List<String>>? loiGanCo,
    }) async {
      if (dungGoi || ungVien.isEmpty) return;
      if (huy()) {
        maLoi.add('da-huy');
        dungGoi = true;
        return;
      }
      if (tranRequest.conLai <= 0) {
        maLoi.add('het-tran-request');
        dungGoi = true;
        return;
      }
      // Bound trước gọi: phân bổ lại sổ còn lại (R3/R4) + thu
      // hẹp/rút payload thử từng mục theo ưu tiên (tháng trước
      // ở R3/R4), mục đầu không vừa thì thử mục tiếp vừa bound.
      final chon = chonVuaBound(
        ungVien: ungVien,
        chiSoRequest: chiSoRequest,
        soVao: soVao,
        soRa: soRa,
        loiGanCo: loiGanCo,
      );
      if (chon.isEmpty) {
        maLoi.add('token-khong-du-bound');
        return;
      }
      final messages = dungMessages(muc: chon, loiGanCo: loiGanCo);
      final uocVao = uocTinhTokenVao(messages);
      final capRa = congThucCapRa(chon);
      final attempts = <AiAttemptUsage>[];
      PhanHoiAiLuanSau phanHoi;
      try {
        phanHoi = await _chat(
          YeuCauAiLuanSau(
            messages: messages,
            maxTokens: capRa,
            tranRequest: tranRequest,
            daHuy: huy,
            onAttempt: attempts.add,
            cheDoKhungKhoa: true,
          ),
        );
      } catch (e) {
        final moHo = e is LoiTransportMoHoAPhay;
        if (attempts.isEmpty) {
          if (moHo) {
            // Transport mơ hồ: có thể đã tới provider, tính một
            // request, ghi attempt mơ hồ và DỪNG gọi toàn lượt,
            // không tiếp tục như lỗi trước gửi. Sổ token cộng
            // BẢO THỦ ước vào + cấp ra của request này (usage
            // thật không biết, không ghi 0); tokenVaoBao/RaBao
            // giữ nguyên phần provider đã báo, không bịa usage.
            soAttempt++;
            soVao += uocVao;
            soRa += capRa;
            if (soVao > tokenVaoToiDa || soRa > tokenRaToiDa) {
              maLoi.add('vuot-so-token');
            }
            attemptsKetQua.add(
              AttemptAPhay(
                chiSoRequest: chiSoRequest,
                thuTu: 0,
                httpStatus: null,
                tuChoiTruocSinh: false,
                moHo: true,
              ),
            );
            maLoi.add('transport-mo-ho');
            dungGoi = true;
            return;
          }
          // Lỗi trước gửi: không HTTP attempt nào được báo, phân
          // biệt rõ, không bịa HTTP status, không tính request/
          // sổ token; request sau vẫn được thử (trừ hủy).
          attemptsKetQua.add(
            AttemptAPhay(
              chiSoRequest: chiSoRequest,
              thuTu: 0,
              httpStatus: null,
              tuChoiTruocSinh: false,
              truocGui: true,
            ),
          );
          maLoi.add(huy() ? 'da-huy' : 'loi-truoc-gui');
          if (huy()) dungGoi = true;
          return;
        }
        var usageBatThuong = false;
        for (final a in attempts) {
          soAttempt++;
          attemptsKetQua.add(
            AttemptAPhay(
              chiSoRequest: chiSoRequest,
              thuTu: a.thuTu,
              httpStatus: a.httpStatus,
              tuChoiTruocSinh: a.tuChoiTruocSinh,
              tokenVao: a.tokenVao,
              tokenRa: a.tokenRa,
              timeout: a.timeout,
              bodyVuotTran: a.bodyVuotTran,
              moHo: moHo,
            ),
          );
          final vHopLe = a.tokenVao != null && a.tokenVao! > 0;
          final rHopLe = a.tokenRa != null && a.tokenRa! > 0;
          if (!vHopLe || !rHopLe) usageBatThuong = true;
          soVao += vHopLe ? a.tokenVao! : uocVao;
          soRa += rHopLe
              ? a.tokenRa!
              : (moHo || !a.tuChoiTruocSinh ? capRa : 0);
          if (vHopLe) vaoBao = (vaoBao ?? 0) + a.tokenVao!;
          if (rHopLe) raBao = (raBao ?? 0) + a.tokenRa!;
        }
        maLoi.add(huy() ? 'da-huy' : 'provider-loi');
        if (moHo) {
          maLoi.add('transport-mo-ho');
          dungGoi = true;
        }
        if (huy()) dungGoi = true;
        if (usageBatThuong) {
          // Attempt lỗi thiếu usage/usage 0/âm/thập phân (về đây
          // thành null ở tầng parse): fail-closed dừng gọi.
          maLoi.add('provider-khong-usage');
          dungGoi = true;
        }
        if (soVao > tokenVaoToiDa || soRa > tokenRaToiDa) {
          maLoi.add('vuot-so-token');
          dungGoi = true;
        }
        return;
      }
      if (attempts.isEmpty) {
        // Adapter không báo attempt: ghi attempt từ usage phản
        // hồi, httpStatus null (không bịa 200).
        attempts.add(
          AiAttemptUsage(
            thuTu: 1,
            httpStatus: null,
            tuChoiTruocSinh: false,
            tokenVao: phanHoi.tokenVao,
            tokenRa: phanHoi.tokenRa,
          ),
        );
      }
      var usageBatThuong = false;
      for (final a in attempts) {
        soAttempt++;
        attemptsKetQua.add(
          AttemptAPhay(
            chiSoRequest: chiSoRequest,
            thuTu: a.thuTu,
            httpStatus: a.httpStatus,
            tuChoiTruocSinh: a.tuChoiTruocSinh,
            tokenVao: a.tokenVao,
            tokenRa: a.tokenRa,
            timeout: a.timeout,
            bodyVuotTran: a.bodyVuotTran,
          ),
        );
        final vHopLe = a.tokenVao != null && a.tokenVao! > 0;
        final rHopLe = a.tokenRa != null && a.tokenRa! > 0;
        if (!vHopLe || !rHopLe) usageBatThuong = true;
        soVao += vHopLe ? a.tokenVao! : uocVao;
        soRa += rHopLe ? a.tokenRa! : (a.tuChoiTruocSinh ? 0 : capRa);
        if (vHopLe) vaoBao = (vaoBao ?? 0) + a.tokenVao!;
        if (rHopLe) raBao = (raBao ?? 0) + a.tokenRa!;
      }
      if (soVao > tokenVaoToiDa || soRa > tokenRaToiDa) {
        maLoi.add('vuot-so-token');
        dungGoi = true;
        return; // phản hồi vượt sổ không gộp.
      }
      if (usageBatThuong) {
        // Thành công cũng phải usage >0 hai phía; thiếu/0/âm/
        // thập phân fail-closed: bỏ phản hồi, dừng gọi, mục giữ
        // offline/đã đạt.
        maLoi.add('provider-khong-usage');
        dungGoi = true;
        return;
      }
      if (huy()) {
        maLoi.add('da-huy');
        dungGoi = true;
        return; // phản hồi về sau hủy không gộp, mục đạt cũ giữ.
      }
      final phanTich = phanTichJson(phanHoi.noiDung, {
        for (final m in chon) m.ma,
      });
      if (phanTich == null) {
        maLoi.add('json-hong');
        for (final m in chon) {
          loiTheoMuc[m.ma] = const ['json-hong'];
        }
        return;
      }
      for (final m in chon) {
        final cau = phanTich[m.ma];
        if (cau == null) {
          loiTheoMuc[m.ma] = const ['thieu-muc'];
          continue;
        }
        final loi = ValidatorAPhay.kiem(m, cau);
        if (loi.isEmpty) {
          // Văn hiện + snapshot câu-mã E đều từ bản đã kiểm
          // chuẩn hóa NFC/gỡ format, không ký tự ẩn/bidi.
          final cauChuan = [
            for (final c in cau)
              CauAPhay(maE: c.maE, noiDung: chuanHoaVanAPhay(c.noiDung)),
          ];
          cauTheoMuc[m.ma] = cauChuan;
          vanHien[m.ma] = cauChuan.map((c) => c.noiDung).join(' ');
          maAiDat.add(m.ma);
          loiTheoMuc.remove(m.ma);
        } else {
          maLoi.add('validator-loai');
          loiTheoMuc[m.ma] = loi;
        }
      }
    }

    List<MucAPhay> conHong() {
      // Ưu tiên tháng (cổng 4/4) trước lớp 2 khi bound thu hẹp.
      final hong = [
        for (final m in bai.muc)
          if (m.coTheGui && !maAiDat.contains(m.ma)) m,
      ];
      return [
        ...hong.where((m) => m.nhom == 'thang'),
        ...hong.where((m) => m.nhom == 'lop2'),
      ];
    }

    // R1 lớp 2, R2 tháng, R3 sửa mục gắn cờ, R4 retry còn hỏng.
    await goiMotLuot(
      chiSoRequest: 0,
      ungVien: [
        for (final m in bai.lop2)
          if (m.coTheGui) m,
      ],
    );
    await goiMotLuot(
      chiSoRequest: 1,
      ungVien: [
        for (final m in bai.thang)
          if (m.coTheGui) m,
      ],
    );
    await goiMotLuot(
      chiSoRequest: 2,
      ungVien: conHong(),
      loiGanCo: {
        for (final m in conHong())
          m.ma: loiTheoMuc[m.ma] ?? const ['thieu-muc'],
      },
    );
    await goiMotLuot(
      chiSoRequest: 3,
      ungVien: conHong(),
      loiGanCo: {
        for (final m in conHong())
          m.ma: loiTheoMuc[m.ma] ?? const ['thieu-muc'],
      },
    );
    // Mục chưa từng được hỏi vì bound/hủy vẫn ghi lỗi đóng.
    for (final m in bai.muc) {
      if (m.coTheGui &&
          !maAiDat.contains(m.ma) &&
          !loiTheoMuc.containsKey(m.ma)) {
        loiTheoMuc[m.ma] = const ['chua-duoc-hoi'];
      }
      assert(theoMa[m.ma] != null);
    }
    return ketQua();
  }
}
