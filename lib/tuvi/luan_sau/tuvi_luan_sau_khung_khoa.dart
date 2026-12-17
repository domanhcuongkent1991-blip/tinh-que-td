import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/ai/ai_service.dart';
import '../ai/tuvi_ai_an_toan.dart';
import '../ai/tuvi_ai_kiem.dart';
import '../model/ten_tieng_viet.dart';
import 'tuvi_luan_sau_ai.dart';
import 'tuvi_luan_sau_offline.dart';
import 'tuvi_luan_sau_thang.dart';

/// Lõi khung khóa AI luận sâu (thiết kế kiến trúc khung khóa
/// 16/12/2026, qua cổng phản biện + audit 0 chặn).
///
/// Phân vai đóng băng: engine dựng nhãn đậm + gạch ý chính +
/// gạch căn cứ + câu nối offline đóng băng; AI BYOK chỉ viết
/// ĐOẠN NỐI 1–2 câu trong slot của từng khung, payload
/// allowlist không chứa thực thể (sao/cung/hóa/chi), không
/// nhãn/gạch/căn cứ/dữ kiện sinh. Đoạn AI qua
/// [ValidatorDoanNoi] (cấm thực thể tuyệt đối, khuyên/phán,
/// cực tính, số mới, ngôn ngữ tiếng Việt có dấu §4.8) và
/// thuật toán gộp khuôn mẫu mở tối đa 2 lần/bài; hỏng một
/// đoạn chỉ mất đoạn đó (rơi câu nối offline, hết mẫu mới
/// slot rỗng), trừ JSON hỏng/provider lỗi/hủy/vượt sổ token
/// hỏng cả nhóm/toàn bài theo thiết kế mục 5.
///
/// File này là LÕI thuần: không UI, không ghi nhật ký, không
/// sửa offline/ai_service. Làn UI/log nối vào qua
/// [DungKhungKhoa.tuBaiOffline], [KhungKhoaAiService.chay]
/// và [DongYKhungKhoa] (đồng ý v3 gắn endpoint + model).

/// Một khung engine dựng: nhãn + gạch + slot đoạn nối.
///
/// [maNoiBo] là mã dàn ý nội bộ (`ND-NAM-01`, `ND-T06-01`),
/// không bao giờ vào payload (payload dùng mã trung tính
/// `K01…` theo vị trí slot trong nhóm). [nhom] là `lop2`
/// hoặc `thang`. [loai] theo enum payload đóng
/// (`suKien/khuynhHuong/dieuKien/giaiThich/chuyenMach`;
/// khung gợi ý nguyên tắc mang `goiYNguyenTac` và không có
/// slot nên không vào payload). [phia] là
/// `thuan/vuong/trungTinh`. [vai] theo enum vai cấu trúc
/// đóng của thiết kế mục 3 + vai `thang-tong-hop` Hướng A
/// (khung gợi ý mang `nguyen-tac`, ngoài payload). [thang]
/// là tháng âm 1–12
/// của khung tháng, null ở lớp 2 — chỉ để hiện nhãn, không
/// vào payload.
class KhungKhoa {
  const KhungKhoa({
    required this.maNoiBo,
    required this.nhom,
    required this.nhan,
    required this.gachYChinh,
    required this.gachCanCu,
    required this.doanNoiOffline,
    required this.coSlotAi,
    required this.loai,
    required this.phia,
    required this.vai,
    required this.yChinhRut,
    required this.tranChuNoi,
    required this.thang,
    this.bienTheKhoOffline = '',
  });

  final String maNoiBo;
  final String nhom;
  final String nhan;

  /// Gạch ý chính rút meta từ văn offline; khung gợi ý
  /// nguyên tắc mang nguyên văn gợi ý đóng băng ở đây (gạch
  /// duy nhất của khung), khung chuyển mạch chỉ có gạch này.
  final String gachYChinh;

  /// Gạch căn cứ bằng lời từ bảng mã căn cứ; rỗng ở khung
  /// chuyển mạch và khung gợi ý nguyên tắc.
  final List<String> gachCanCu;

  /// Câu nối offline đóng băng của slot (rỗng ở khung gợi ý
  /// nguyên tắc — khung đó không có đoạn nối).
  final String doanNoiOffline;

  /// Slot duy nhất AI được điền; gợi ý nguyên tắc không slot.
  final bool coSlotAi;
  final String loai;
  final String phia;
  final String vai;

  /// Ý chính rút template engine tự lắp, đã gỡ mọi thực thể,
  /// tối đa 40 chữ — trường nội dung duy nhất của payload.
  final String yChinhRut;

  /// Trần chữ đoạn nối: 45 lớp 2 / 60 tháng tổng hợp.
  final int tranChuNoi;
  final int? thang;

  /// Biến thể kho câu nối offline NỘI BỘ (không bao giờ vào
  /// payload — payload chỉ mang loai/phia/vai/yChinhRut/
  /// tranChuNoi): tháng tổng hợp mang `thuan`/`vuong`/`yen`/
  /// `haiPhia` để kho trung tính tách mẫu Yên (không phía rõ)
  /// khỏi mẫu hai phía; lớp 2/nguyên tắc để rỗng, kho theo
  /// [phia].
  final String bienTheKhoOffline;
}

/// Toàn bộ bài khung khóa: 12 khung lớp 2 (11 slot AI +
/// nguyên tắc) + khung tháng nổi bật Hướng A (tối đa 4
/// tháng, mỗi tháng 1 khung tổng hợp có slot + khung
/// nguyên tắc riêng không slot; tổng tối đa 15 slot AI).
class BaiKhungKhoa {
  const BaiKhungKhoa({required this.lop2, required this.thang});

  final List<KhungKhoa> lop2;
  final List<KhungKhoa> thang;

  int get tongSlotLop2 => lop2.where((k) => k.coSlotAi).length;
  int get tongSlotThang => thang.where((k) => k.coSlotAi).length;
  int get tongSlot => tongSlotLop2 + tongSlotThang;

  List<KhungKhoa> get tatCa => [...lop2, ...thang];
}

/// Kết cục một lượt chạy khung khóa. [doanAi] là đoạn nối AI
/// ĐANG HIỆN sau gộp khuôn (mã nội bộ → đoạn), slot không có
/// trong map hiện câu nối offline của khung hoặc rỗng theo
/// thuật toán gộp ở tầng hiện. Sổ token: [tokenVaoSo]/
/// [tokenRaSo] cộng mọi HTTP attempt (usage thật khi
/// provider báo, không báo thì ước tính vào + trần cấp ra,
/// từ chối trước sinh thì 0 ra); [tokenVaoBao]/[tokenRaBao]
/// chỉ cộng usage provider báo, null khi không attempt nào
/// báo phía đó. [maChanDoan] theo enum đóng thiết kế mục 6.
/// [lyDo] mã ngắn nội bộ nối `;`, null khi đạt đủ.
class KetQuaKhungKhoa {
  const KetQuaKhungKhoa({
    required this.doanAi,
    required this.soRequest,
    required this.tokenVaoSo,
    required this.tokenRaSo,
    required this.tokenVaoBao,
    required this.tokenRaBao,
    required this.lyDo,
    required this.daHuy,
    required this.maChanDoan,
    required this.loiValidator,
    this.doanHienThi = const {},
  });

  final Map<String, String> doanAi;
  final int soRequest;
  final int tokenVaoSo;
  final int tokenRaSo;
  final int? tokenVaoBao;
  final int? tokenRaBao;
  final String? lyDo;
  final bool daHuy;
  final String maChanDoan;
  final List<String> loiValidator;

  /// Đoạn nối ĐANG HIỆN của mọi slot sau gộp khuôn (AI đạt,
  /// câu nối offline thay thế, hoặc rỗng khi hết mẫu) — tầng
  /// hiện dùng map này thay vì tự ghép [doanAi] với câu
  /// offline gốc để mẫu mở không vượt 2 lần/bài. Vượt sổ
  /// token thì toàn bộ là câu nối offline gốc của khung.
  final Map<String, String> doanHienThi;

  int get soDoanAi => doanAi.length;
}

/// Enum đóng của payload/thiết kế — giá trị ngoài tập là
/// dàn ý hỏng, fail-closed không gửi nhóm đó.
abstract final class KhungKhoaEnum {
  static const Set<String> loai = {
    'suKien',
    'khuynhHuong',
    'dieuKien',
    'giaiThich',
    'chuyenMach',
  };
  static const Set<String> phia = {'thuan', 'vuong', 'trungTinh'};
  static const Set<String> vai = {
    'khung',
    'cung-nam',
    'tieu-han',
    'luu-nien',
    'chuyen-mach',
    'dong-loc',
    'dong-quyen-khoa',
    'dong-ky',
    'phuong-dien',
    'nhip-thang',
    'dieu-kien',
    'thang-tong-hop',
  };

  /// Mã chẩn đoán đóng nguyên văn thiết kế mục 6.
  static const Set<String> maChanDoan = {
    'dat-du',
    'dat-mot-phan-token',
    'dat-mot-phan-provider',
    'dat-mot-phan-khuon',
    'dat-mot-phan-kiem-ma',
    'dat-mot-phan-huy',
    'huy',
    'khong-dat-token',
    'khong-dat-provider',
    'khong-dat-kiem-ma',
    'khong-dat-khuon',
    'dan-y-hong',
  };
}

/// Dựng bài khung khóa từ bài offline hiện có, không sửa
/// engine/offline: nhãn đóng theo vị trí/loại/dòng hóa,
/// gạch ý chính rút meta từ `noiDung`, gạch căn cứ từ
/// `bangMaCanCu`, gợi ý nguyên tắc không slot nguyên văn
/// (không thay khác nhóm khi lặp quá 2 lần/bài — mỗi nhóm
/// cung vướng/tháng chỉ một gợi ý đóng nên giữ lặp), câu
/// nối offline đóng băng theo phía (kho lớp 2 giữ nguyên,
/// kho tháng dài ≥6 mẫu mỗi phía, mọi mẫu qua
/// [ValidatorDoanNoi] cho
/// đúng phía của khung), `yChinhRut` template gỡ thực thể
/// tối đa 40 chữ giữ điều kiện/phủ định.
abstract final class DungKhungKhoa {
  static BaiKhungKhoa tuBaiOffline(BaiLuanSauOffline bai) {
    final lop2 = _dungLop2(bai);
    final thang = _dungThang(bai);
    // Gợi ý nguyên văn theo nhóm cung vướng/tháng: mỗi nhóm
    // đóng chỉ có đúng một gợi ý GY (sức khỏe GY-04, quan hệ
    // GY-03, cam kết GY-02, đệm GY-01, ghi lại GY-05) nên
    // không tồn tại gợi ý thay thế CÙNG NHÓM khi một gợi ý
    // lặp quá 2 lần/bài. Thiết kế cho phép giữ lặp trong ca
    // này và ghi giới hạn, thay vì xoay sang gợi ý khác nhóm
    // (vd gợi ý sức khỏe bị thay bằng gợi ý đệm việc) làm sai
    // ý nguyên tắc của khung. Vì vậy gợi ý giữ nguyên văn
    // của engine, không thay thế.
    final lop2Chuan = lop2;
    final thangChuan = thang;
    // Gán câu nối offline trên toàn bài để mẫu mở không quá
    // 2 lần/bài tính cả lớp 2 lẫn tháng.
    final daGan = _ganDoanNoiOffline([...lop2Chuan, ...thangChuan]);
    return BaiKhungKhoa(
      lop2: daGan.sublist(0, lop2Chuan.length),
      thang: daGan.sublist(lop2Chuan.length),
    );
  }

  static String _loaiPayload(LoaiNhanDinhLuanSau loai) => switch (loai) {
    LoaiNhanDinhLuanSau.suKien => 'suKien',
    LoaiNhanDinhLuanSau.khuynhHuong => 'khuynhHuong',
    LoaiNhanDinhLuanSau.dieuKienDoiChieu => 'dieuKien',
    LoaiNhanDinhLuanSau.chuyenMach => 'chuyenMach',
    LoaiNhanDinhLuanSau.goiYNguyenTac => 'goiYNguyenTac',
  };

  /// Gạch căn cứ bằng lời từ bảng mã; mã không tra được trong
  /// bảng bị bỏ khỏi gạch, không bao giờ hiện mã thô
  /// (`DV`, `SL_…`, `NGUYET_…`) cho người đọc.
  static List<String> _gachCanCu(BaiLuanSauOffline bai, List<String> maCanCu) =>
      [
        for (final m in maCanCu)
          if (bai.bangMaCanCu[m] != null) bai.bangMaCanCu[m]!,
      ];

  static List<KhungKhoa> _dungLop2(BaiLuanSauOffline bai) {
    // Vai theo tín hiệu đóng của dàn ý offline: ND1 sự kiện
    // khung đại hạn + ND2 khuynh hướng khung đại hạn đều vai
    // 'khung'/nhãn "Khung đại hạn" (ND2 không phải cung của
    // năm); ND3 sự kiện tiểu hạn là 'cung-nam'/"Cung của năm"
    // đúng văn offline "Cung của năm là tiểu hạn…"; ND4
    // khuynh hướng lưu niên là 'luu-nien'. Chuyển mạch/gợi ý
    // theo loại, dòng hóa theo dữ kiện hóa của nhận định
    // khuynh hướng (điều kiện đối chiếu cũng mang mã hóa
    // nhưng loại khác, phương diện động không mang dữ kiện
    // hóa); khuynh hướng không hóa còn lại là phương diện
    // động, hai điều kiện đối chiếu lần lượt nhịp tháng rồi
    // điều kiện — không phụ thuộc số khung dòng hóa hiện có.
    const nhanTheoVai = {
      'khung': 'Khung đại hạn',
      'cung-nam': 'Cung của năm',
      'tieu-han': 'Tiểu hạn',
      'luu-nien': 'Lưu niên',
      'chuyen-mach': 'Chuyển mạch',
      'dong-loc': 'Dòng Lộc',
      'dong-quyen-khoa': 'Dòng Quyền–Khoa',
      'dong-ky': 'Dòng Kỵ',
      'phuong-dien': 'Phương diện động',
      'nhip-thang': 'Nhịp tháng',
      'dieu-kien': 'Điều kiện đối chiếu',
      'nguyen-tac': 'Nguyên tắc',
    };
    var demDieuKien = 0;
    final ketQua = <KhungKhoa>[];
    for (var chiSo = 0; chiSo < bai.lop2.length; chiSo++) {
      final nd = bai.lop2[chiSo];
      final danY = nd.danY;
      var vai = '';
      var nhan = '';
      if (danY.loai == LoaiNhanDinhLuanSau.goiYNguyenTac) {
        vai = 'nguyen-tac';
      } else if (danY.loai == LoaiNhanDinhLuanSau.chuyenMach) {
        vai = 'chuyen-mach';
      } else if (danY.loai == LoaiNhanDinhLuanSau.khuynhHuong &&
          danY.duKien['hoa'] is List &&
          (danY.duKien['hoa'] as List).isNotEmpty) {
        final hoa = [for (final h in danY.duKien['hoa'] as List) h.toString()];
        if (hoa.contains('Hóa Lộc')) {
          vai = 'dong-loc';
        } else if (hoa.contains('Hóa Kỵ')) {
          vai = 'dong-ky';
        } else {
          vai = 'dong-quyen-khoa';
          // Một hóa thì nhãn đúng hóa đó (thiết kế mục 2).
          nhan = hoa.contains('Hóa Quyền') && hoa.contains('Hóa Khoa')
              ? 'Dòng Quyền–Khoa'
              : hoa.contains('Hóa Quyền')
              ? 'Dòng Quyền'
              : 'Dòng Khoa';
        }
      } else if (chiSo <= 1) {
        vai = 'khung';
      } else if (chiSo == 2) {
        vai = 'cung-nam';
      } else if (chiSo == 3) {
        vai = 'luu-nien';
      } else if (danY.loai == LoaiNhanDinhLuanSau.dieuKienDoiChieu) {
        vai = demDieuKien == 0 ? 'nhip-thang' : 'dieu-kien';
        demDieuKien++;
      } else {
        vai = 'phuong-dien';
      }
      if (nhan.isEmpty) nhan = nhanTheoVai[vai] ?? vai;
      final laGoiY = vai == 'nguyen-tac';
      ketQua.add(
        KhungKhoa(
          maNoiBo: danY.ma,
          nhom: 'lop2',
          nhan: nhan,
          gachYChinh: laGoiY ? nd.noiDung.trim() : _rutMeta(nd.noiDung),
          gachCanCu: laGoiY || vai == 'chuyen-mach'
              ? const []
              : _gachCanCu(bai, danY.maCanCu),
          doanNoiOffline: '',
          coSlotAi: !laGoiY,
          loai: _loaiPayload(danY.loai),
          phia: danY.phia.name,
          vai: vai,
          yChinhRut: laGoiY
              ? ''
              : _yChinhRut(
                  vai: vai,
                  loai: _loaiPayload(danY.loai),
                  phia: danY.phia.name,
                  noiDung: nd.noiDung,
                ),
          tranChuNoi: 45,
          thang: null,
        ),
      );
    }
    return ketQua;
  }

  /// Hướng A (chủ nhân chọn 17/12/2026): mỗi tháng nổi bật
  /// gộp 3 nhận định không nguyên tắc thành MỘT khung tổng
  /// hợp có slot duy nhất; khung nguyên tắc giữ riêng không
  /// slot. Nhãn/gạch/căn cứ/mã/phía/trần theo thiết kế chốt
  /// Hướng A; tổng slot tháng tối đa 4, tổng bài tối đa 15.
  static List<KhungKhoa> _dungThang(BaiLuanSauOffline bai) {
    final ketQua = <KhungKhoa>[];
    for (final the in bai.thang) {
      if (the.nhanDinh.isEmpty) continue; // tháng thường/nhuận offline.
      final khongNguyenTac = [
        for (final nd in the.nhanDinh)
          if (nd.danY.loai != LoaiNhanDinhLuanSau.goiYNguyenTac) nd,
      ];
      final nguyenTac = [
        for (final nd in the.nhanDinh)
          if (nd.danY.loai == LoaiNhanDinhLuanSau.goiYNguyenTac) nd,
      ];
      if (khongNguyenTac.isNotEmpty) {
        final thang = the.hoSo.thang;
        // Phía/biến thể theo nhãn + căn cứ hai phía của hồ sơ
        // tháng (5 trường hợp): Thuận một phía thuận; Yên
        // không phía rõ trung tính biến thể yên; Thuận nhưng
        // vướng hai phía trung tính; Cần thận trọng chỉ vướng
        // phía vướng; Cần thận trọng hai phía trung tính
        // nghiêng vướng trong ý rút. Không bịa điều kiện hai
        // phía khi chỉ một/không phía có căn cứ.
        final (phia, bienThe) = switch (the.hoSo.nhan) {
          NhanThang.thuan => ('thuan', 'thuan'),
          NhanThang.yen => ('trungTinh', 'yen'),
          NhanThang.thuanNhungVuong => ('trungTinh', 'haiPhia'),
          NhanThang.canThanTrong =>
            the.hoSo.caHaiPhia ? ('trungTinh', 'haiPhia') : ('vuong', 'vuong'),
        };
        // Gạch căn cứ hợp nhất 3 nhận định, khử trùng giữ
        // thứ tự xuất hiện đầu tiên.
        final canCu = <String>[];
        for (final nd in khongNguyenTac) {
          for (final g in _gachCanCu(bai, nd.danY.maCanCu)) {
            if (!canCu.contains(g)) canCu.add(g);
          }
        }
        ketQua.add(
          KhungKhoa(
            maNoiBo: 'ND-T${thang.toString().padLeft(2, '0')}-TONG',
            nhom: 'thang',
            nhan:
                'Tháng $thang — tổng hợp · '
                '${the.hoSo.nhan.nhan} (${the.hoSo.nhan.kyTu})',
            gachYChinh: [for (final nd in khongNguyenTac) _rutMeta(nd.noiDung)]
                .join('\n• '),
            gachCanCu: canCu,
            doanNoiOffline: '',
            coSlotAi: true,
            loai: 'khuynhHuong',
            phia: phia,
            vai: 'thang-tong-hop',
            yChinhRut: _yChinhRutTongHopThang(the.hoSo),
            tranChuNoi: 60,
            thang: thang,
            bienTheKhoOffline: bienThe,
          ),
        );
      }
      for (final nd in nguyenTac) {
        ketQua.add(
          KhungKhoa(
            maNoiBo: nd.danY.ma,
            nhom: 'thang',
            nhan:
                'Tháng ${the.hoSo.thang} — nguyên tắc · '
                '${the.hoSo.nhan.nhan} (${the.hoSo.nhan.kyTu})',
            gachYChinh: nd.noiDung.trim(),
            gachCanCu: const [],
            doanNoiOffline: '',
            coSlotAi: false,
            loai: _loaiPayload(nd.danY.loai),
            phia: nd.danY.phia.name,
            vai: 'nguyen-tac',
            yChinhRut: '',
            tranChuNoi: 60,
            thang: the.hoSo.thang,
          ),
        );
      }
    }
    return ketQua;
  }

  /// Ý chính rút template tổng hợp tháng Hướng A theo đúng
  /// 5 trường hợp nhãn + căn cứ hai phía của hồ sơ tháng:
  /// Thuận một phía; Yên không phía rõ (không nói hai phía,
  /// không điều kiện hai phía); Thuận nhưng vướng hai phía;
  /// Cần thận trọng chỉ vướng; Cần thận trọng hai phía
  /// trung tính nghiêng vướng. Tự lắp cấu trúc, gỡ mọi thực
  /// thể, tối đa 40 chữ, không phái sinh CC BY-NC.
  static String _yChinhRutTongHopThang(HoSoThang hoSo) {
    final van = switch (hoSo.nhan) {
      NhanThang.thuan =>
        'Tổng hợp đoạn này: phía đỡ hiện rõ trong cả đoạn '
            'này, không thấy phía vướng có căn cứ đi kèm.',
      NhanThang.yen =>
        'Tổng hợp đoạn này: nhịp chung lặng và đều, không '
            'phía nào rõ nét trong cả đoạn này, sắc thái giữ '
            'nguyên một mạch lặng.',
      NhanThang.thuanNhungVuong =>
        'Tổng hợp đoạn này: hai phía cùng hiện trong cả đoạn '
            'này, chưa nghiêng hẳn về một phía, sắc thái đổi '
            'theo điều kiện của từng phần nhỏ đi kèm.',
      NhanThang.canThanTrong when hoSo.caHaiPhia =>
        'Tổng hợp đoạn này: hai phía cùng hiện nhưng điểm '
            'vướng chạm rõ hơn phía đỡ, sắc thái đổi theo '
            'điều kiện của từng phần nhỏ đi kèm.',
      NhanThang.canThanTrong =>
        'Tổng hợp đoạn này: điểm vướng nổi rõ trong cả đoạn '
            'này, không thấy phía đỡ có căn cứ đi kèm.',
    };
    final chu = van.split(RegExp(r'\s+'));
    return chu.length <= 40 ? van : '${chu.take(40).join(' ')}.';
  }

  /// Câu meta lặp bị cắt khỏi gạch ý chính (bản rút MT-10):
  /// câu giới hạn phạm vi, câu hướng dẫn cách đọc, câu tự
  /// nói về bài luận. Disclaimer y tế (nhịp sinh hoạt/triệu
  /// chứng/đi khám) và câu điều kiện (điều kiện đối chiếu,
  /// chỉ khi/nếu/khi mở đầu) giữ bắt buộc kể cả khi cùng câu
  /// chứa dấu meta — cắt nguyên câu từng làm mất disclaimer
  /// của khung Tật Ách và điều kiện tách hai phía.
  static const List<String> _dauMeta = [
    'nhận định này chỉ nói',
    'nhận định nói khuynh hướng',
    'không gắn với một sự kiện',
    'không gắn với một ngày',
    'không nói một kết quả cụ thể',
    'cách đọc đúng là',
    'cách đọc an toàn là',
    'đọc năm nay như',
    'đặt năm nay trong khung',
    'tháng yên viết ngắn là có chủ ý',
    'bài luận không gán',
    'bài này không liệt kê',
    'không phải một mốc sự kiện',
    'nhãn này không phải dự báo',
  ];

  static String _rutMeta(String noiDung) {
    final cau = noiDung
        .split(RegExp(r'(?<=[.!?…])\s+'))
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toList();
    if (cau.isEmpty) return noiDung.trim();
    bool giuBatBuoc(String c) {
      final thap = c.toLowerCase();
      return thap.contains('triệu chứng') ||
          thap.contains('đi khám') ||
          thap.contains('nhịp sinh hoạt') ||
          thap.contains('điều kiện đối chiếu') ||
          thap.contains('chỉ khi') ||
          thap.startsWith('nếu ') ||
          thap.startsWith('khi ');
    }

    final giu = [
      for (final c in cau)
        if (giuBatBuoc(c) || !_dauMeta.any((d) => c.toLowerCase().contains(d)))
          c,
    ];
    return (giu.isEmpty ? cau.first : giu.join(' ')).trim();
  }

  /// Ý chính rút template: tiền tố loại + lõi phía + cụm vai
  /// chung + hậu tố điều kiện/phủ định lấy dấu hiệu từ văn
  /// offline. Không tên sao/cung/hóa/chi, tối đa 40 chữ.
  static String _yChinhRut({
    required String vai,
    required String loai,
    required String phia,
    required String noiDung,
  }) {
    const cumVai = {
      'khung': 'trong khung dài của chặng này',
      'cung-nam': 'ở trọng tâm chung của năm này',
      'tieu-han': 'ở lớp trong của năm này',
      'luu-nien': 'ở lớp ngoài của năm này',
      'chuyen-mach': 'khi mạch luận chuyển sang đoạn kế',
      'dong-loc': 'ở dòng đỡ của năm này',
      'dong-quyen-khoa': 'ở dòng nâng đỡ của năm này',
      'dong-ky': 'ở dòng vướng của năm này',
      'phuong-dien': 'ở phương diện động nhất của năm',
      'nhip-thang': 'ở nhịp các đoạn trong năm này',
      'dieu-kien': 'ở điểm đối chiếu hai phía của năm',
      'thang-tong-hop': 'ở tổng hợp của đoạn này trong mạch năm',
    };
    final tienTo = switch (loai) {
      'suKien' => 'Sự kiện nền',
      'khuynhHuong' => 'Khuynh hướng',
      'dieuKien' => 'Điều kiện đối chiếu',
      'chuyenMach' => 'Chuyển mạch',
      _ => 'Ý chính',
    };
    final loi = switch (phia) {
      'thuan' => 'phía đỡ rõ hơn phía vướng',
      'vuong' => 'điểm vướng nổi rõ hơn phía đỡ',
      _ => 'hai phía cùng hiện, chưa nghiêng hẳn về một phía',
    };
    final thap = noiDung.toLowerCase();
    final hauTo = thap.contains('chỉ khi')
        ? ', chỉ rõ khi điều kiện đi kèm cùng hiện diện'
        : thap.contains('nếu')
        ? ', nếu điều kiện đi kèm đổi thì sắc thái đổi theo'
        : thap.contains('không')
        ? ', không nghiêng tuyệt đối về một phía'
        : '';
    final van = '$tienTo: $loi ${cumVai[vai] ?? 'trong mạch này'}$hauTo.';
    // Trần cứng 40 chữ: template hiện tại luôn dưới trần,
    // cắt phòng thủ nếu cụm vai đổi sau này.
    final chu = van.split(RegExp(r'\s+'));
    return chu.length <= 40 ? van : '${chu.take(40).join(' ')}.';
  }

  /// Gán câu nối offline đóng băng theo phía/biến thể kho
  /// (tháng Yên dùng kho yên, tháng hai phía dùng kho hai
  /// phía), mẫu mở không quá 2 lần/bài và KHÔNG trùng nguyên
  /// câu toàn bài (chuẩn hóa bỏ dấu/dấu câu cuối), mọi câu
  /// qua validator cho đúng khung; hết mẫu đạt mới để rỗng.
  static List<KhungKhoa> _ganDoanNoiOffline(List<KhungKhoa> khung) {
    final demMau = <String, int>{};
    final demPhia = <String, int>{};
    final cauDaDung = <String>{};
    String chuanCau(String cau) => chuanHoa(
      ValidatorDoanNoi.chuanHoaNfc(ValidatorDoanNoi.goKyTuFormat(cau)),
    ).trim().replaceAll(RegExp(r'[.!?…\s]+$'), '');
    final ketQua = <KhungKhoa>[];
    for (final k in khung) {
      if (!k.coSlotAi) {
        ketQua.add(k);
        continue;
      }
      final kho = KhoCauNoiOffline.theoKhung(k);
      final khoaDem =
          '${k.nhom}/${k.bienTheKhoOffline.isEmpty ? k.phia : k.bienTheKhoOffline}';
      final batDau = kho.isEmpty ? 0 : (demPhia[khoaDem] ?? 0) % kho.length;
      demPhia[khoaDem] = (demPhia[khoaDem] ?? 0) + 1;
      final thuTu = [
        for (var i = 0; i < kho.length; i++) kho[(batDau + i) % kho.length],
      ];
      String? chon;
      // Ưu tiên mẫu chưa dùng trong bài, rồi mẫu dùng 1 lần.
      for (final tranDem in [0, 1]) {
        for (final cau in thuTu) {
          final mau = mauMoDoanNoi(cau);
          if ((demMau[mau] ?? 0) > tranDem) continue;
          if (cauDaDung.contains(chuanCau(cau))) continue;
          if (ValidatorDoanNoi.kiem(cau, k).isNotEmpty) continue;
          chon = cau;
          demMau[mau] = (demMau[mau] ?? 0) + 1;
          cauDaDung.add(chuanCau(cau));
          break;
        }
        if (chon != null) break;
      }
      ketQua.add(
        KhungKhoa(
          maNoiBo: k.maNoiBo,
          nhom: k.nhom,
          nhan: k.nhan,
          gachYChinh: k.gachYChinh,
          gachCanCu: k.gachCanCu,
          doanNoiOffline: chon ?? '',
          coSlotAi: k.coSlotAi,
          loai: k.loai,
          phia: k.phia,
          vai: k.vai,
          yChinhRut: k.yChinhRut,
          tranChuNoi: k.tranChuNoi,
          thang: k.thang,
          bienTheKhoOffline: k.bienTheKhoOffline,
        ),
      );
    }
    return ketQua;
  }
}

/// Kho câu nối offline đóng băng theo nhóm/phía, toàn bộ
/// mẫu tự viết sạch (provenance: không phái sinh dataset
/// CC BY-NC hay kho mẫu riêng tư). Lớp 2 mỗi phía ≥9 mẫu
/// (hiện 10) để bài 8 slot cùng phía không trùng nguyên
/// câu. Tháng Hướng A là kho đoạn dài: thuận/vướng mỗi
/// phía ≥6 mẫu, trung tính tách kho hai phía ≥6 + kho Yên
/// ≥6 (Yên không nói hai phía), mỗi mẫu 2 câu khoảng
/// 35–50 chữ, mẫu mở phân biệt, qua [ValidatorDoanNoi] cho
/// khung tháng tổng hợp trần 60 cùng phía, không chứa câu
/// meta/thực thể/khuyên/phán/số. Gán offline toàn bài mẫu
/// mở ≤2 + không trùng nguyên câu ở
/// [DungKhungKhoa._ganDoanNoiOffline].
abstract final class KhoCauNoiOffline {
  static const Map<String, List<String>> _lop2 = {
    'thuan': [
      'Mạch chung vì thế nghiêng về phía đỡ, với nhịp tích lũy đều hơn là những bước nhảy ngắn trong đoạn này.',
      'Điểm thuận này làm phía đỡ của năm rõ nét hơn, nhất là ở những đoạn mạch đang yên và đều nhịp.',
      'Nhịp đi của đoạn này vì thế nhẹ hơn mặt bằng chung, phần việc chính dễ vào guồng hơn thường lệ.',
      'Phía đỡ hiện diện đều trong mạch này nên cảm giác chung là yên hơn, ít đoạn gồng mình giữ nhịp hơn thường lệ.',
      'Đoạn mạch này có phần sáng rõ hơn các đoạn quanh nó, làm trọng tâm của năm bớt nặng nề đi nhiều.',
      'Khi phía đỡ đi đều như vậy, nhịp chung của năm giữ được sự thong thả cần thiết cho việc dài hơi.',
      'Sắc đỡ của mạch này hiện đều theo từng đoạn nhỏ, làm nhịp năm nhẹ đi rõ rệt so với mặt bằng quanh nó.',
      'Phần việc chính nối tiếp nhau đều nhịp hơn trong đoạn này, sắc đỡ hiện đều làm cảm nhận chung nhẹ nhàng hơn.',
      'Ánh sáng của đoạn mạch này rõ hơn các chặng kề bên, nhịp tích lũy đi đều trong một mạch liền từ đầu tới cuối.',
      'Phần đỡ ở đây nâng nhịp chung lên một mức nhẹ nhàng hơn, việc dài hơi vì thế giữ được đà đều đặn.',
    ],
    'vuong': [
      'Đoạn này điểm vướng nổi rõ hơn, làm nhịp chung chững lại so với các đoạn yên hơn của năm này.',
      'Phía vướng ở đây hiện diện rõ nên mạch chung có phần nặng hơn, nhất là khi việc dồn về một lúc.',
      'Nhịp của đoạn này chậm hơn mặt bằng chung, cảm giác vướng víu dễ lan sang cả những việc vốn đang yên.',
      'Điểm vướng này làm đoạn mạch thêm gập ghềnh, phần việc chính vì thế khó đi đều như các đoạn khác.',
      'Khi phía vướng nổi lên như vậy, nhịp chung của năm có đoạn lệch hẳn so với những chặng yên hơn.',
      'Mạch này có phần căng hơn thường lệ, những khúc mắc nhỏ vì thế dễ hiện rõ hơn trong cảm nhận chung.',
      'Khúc mắc trong đoạn này hiện rõ theo từng phần nhỏ, làm mạch năm thêm phần gập ghềnh khó nối liền.',
      'Sức nặng của chặng này dồn vào phần việc chính, nhịp chung vì thế chậm lại so với các đoạn kề bên.',
      'Đoạn mạch này mang vẻ u ám hơn mặt bằng chung, những điểm vướng nhỏ cũng để lại dấu rõ trong cảm nhận.',
      'Phần việc chính hay ngắt quãng bởi khúc mắc nối nhau, cảm nhận chung là nặng nề và khó liền mạch.',
    ],
    'trungTinh': [
      'Hai phía cùng hiện nên bức tranh của năm đổi sắc theo từng đoạn, không nghiêng hẳn về một phía nào.',
      'Đoạn mạch này giữ thế cân bằng tương đối, phía đỡ và điểm vướng cùng hiện diện trong một nhịp chung.',
      'Nhịp chung ở đây không lệch rõ về phía nào, sắc thái đổi theo điều kiện của từng đoạn nhỏ trong năm.',
      'Phần này của mạch năm mang cả hai sắc thái, đọc theo từng đoạn sẽ rõ hơn đọc một mạch liền.',
      'Trọng tâm của đoạn này nằm ở sự đối chiếu hai phía, hơn là ở một chiều hướng duy nhất nào cả.',
      'Mạch năm ở đoạn này vì thế có nhịp hai chiều, đoạn yên và đoạn vướng xen nhau khá đều đặn.',
      'Sắc thái của năm ở đây đổi theo từng khúc nhỏ, phần đỡ và phần vướng thay nhau giữ nhịp mạch chung.',
      'Đọc đoạn này theo từng phần sẽ rõ hơn, vì hai chiều của mạch năm cùng để lại dấu trong cảm nhận.',
      'Thế đối chiếu trong đoạn này giữ khá đều, điều kiện đi kèm làm sắc độ chung thay đổi theo lúc.',
      'Mạch năm tại đây có nhịp xen kẽ rõ nét, khúc yên và khúc vướng nối nhau trong cùng một dòng.',
    ],
  };

  static const Map<String, List<String>> _thang = {
    'thuan': [
      'Đoạn này phía đỡ hiện diện đều trong cả mạch, nhịp việc chung vì thế nhẹ hơn và ít đoạn phải gồng mình giữ nhịp. Phần chính của chặng này dễ vào guồng hơn các đoạn quanh nó, cảm giác chung là thong thả và sáng rõ hơn thường lệ.',
      'Nhịp của chặng này yên hơn mặt bằng chung, phía đỡ đi đều nên phần việc chính ít bị lệch khỏi mạch đang có. Cảm giác chung trong đoạn này là nhẹ nhàng hơn, những khúc nhỏ cũng dễ nối vào nhịp lớn của năm.',
      'Điểm thuận ở đoạn này làm mạch chung sáng rõ hơn, phần đỡ hiện diện đều từ đầu tới cuối chặng. Nhịp việc vì thế thong thả hơn thường lệ, cảm giác chung ít vướng víu và dễ giữ được sự ổn định cần thiết.',
      'Khi phía đỡ đi đều trong chặng này, nhịp chung giữ được sự nhẹ nhàng cần thiết cho phần việc đang làm. Đoạn mạch này vì thế ít gập ghềnh hơn các đoạn quanh, cảm nhận chung là yên và đều nhịp hơn hẳn.',
      'Phía đỡ trong đoạn này rõ nét hơn thường lệ, mạch việc chung vì thế nhẹ và đều hơn các chặng quanh nó. Phần chính dễ vào guồng trong nhịp ấy, cảm giác chung là thong thả, ít phải gồng mình hơn trước.',
      'Mạch chung ở chặng này sáng rõ hơn mặt bằng của năm, phía đỡ hiện diện đều trong từng phần nhỏ. Nhịp việc vì thế nhẹ hơn thường lệ, phần chính nối vào mạch lớn một cách thong thả và ổn định hơn.',
      'Phần việc chính nối tiếp nhau đều nhịp trong chặng này, phần đỡ hiện đều làm nhịp chung nhẹ đi rõ rệt. Sắc thái của cả đoạn sáng và thong thả hơn mặt bằng quanh nó, cảm nhận chung là đều đặn từ đầu tới cuối.',
      'Sắc đỡ phủ đều khắp đoạn này, mạch việc trôi nhẹ và ít khúc phải gồng mình giữ nhịp hơn thường lệ. Phần chính vì thế vào guồng đều đặn, cảm nhận của cả chặng là sáng rõ và thong thả hơn hẳn.',
    ],
    'vuong': [
      'Chặng này điểm vướng nổi rõ hơn hẳn, nhịp việc chung vì thế chững lại so với mặt bằng của năm. Phần chính trong đoạn này nặng hơn thường lệ, những khúc mắc nhỏ cũng dễ hiện rõ hơn trong cảm nhận chung.',
      'Phía vướng hiện diện rõ trong đoạn này nên nhịp việc có phần nặng hơn và chậm hơn thường lệ. Mạch chung vì thế gập ghềnh hơn các chặng quanh, cảm giác vướng víu dễ lan sang cả những phần vốn đang yên.',
      'Nhịp của đoạn này gập ghềnh hơn mặt bằng chung, điểm vướng để lại dấu rõ trong từng phần nhỏ. Phần việc chính vì thế khó đi liền mạch, cảm nhận chung là chững lại và nặng nề hơn các đoạn quanh nó.',
      'Khi điểm vướng nổi lên trong chặng này, mạch chung có đoạn lệch hẳn so với những phần yên hơn quanh nó. Nhịp việc vì thế chậm lại rõ rệt, những khúc mắc nhỏ cũng hiện diện nặng hơn trong cảm nhận chung.',
      'Chặng này phía vướng hiện diện nặng hơn thường lệ, nhịp việc chung vì thế chậm lại so với mặt bằng. Phần chính của đoạn này gập ghềnh hơn hẳn, cảm giác chung là vướng víu và khó giữ nhịp liền mạch.',
      'Mạch chung tại đoạn này gập ghềnh hơn các chặng quanh, điểm vướng hiện rõ trong cảm nhận của cả đoạn. Nhịp việc vì thế chững lại nhiều hơn thường lệ, phần chính cũng nặng hơn và khó nối liền mạch hơn.',
      'Khúc mắc nối nhau trong chặng này làm mạch việc thêm gập ghềnh, phần chính khó giữ nhịp liền mạch. Sức nặng của đoạn này hiện rõ trong cảm nhận chung, những điểm vướng nhỏ cũng để lại dấu sâu hơn thường lệ.',
      'Đoạn mạch này mang sức nặng rõ rệt, nhịp việc chậm lại và hay ngắt quãng theo từng phần nhỏ. Cảm nhận chung của chặng là vướng víu nặng nề, phần chính vì thế khó nối liền như các đoạn kề bên.',
    ],
    'trungTinhHaiPhia': [
      'Hai phía cùng hiện trong đoạn này nên sắc thái đổi theo từng phần nhỏ, không nghiêng hẳn về một phía nào. Phía đỡ và điểm vướng cùng để lại dấu trong mạch chung, đọc theo điều kiện từng đoạn sẽ rõ hơn.',
      'Đoạn này giữ nhịp hai chiều khá đều, phía đỡ và điểm vướng cùng hiện diện trong một mạch chung. Sắc thái vì thế đổi theo điều kiện đi kèm, phần yên và phần vướng xen nhau trong cùng một chặng.',
      'Nhịp chung ở đây không lệch rõ về phía nào, đoạn yên và đoạn vướng xen nhau trong cùng một mạch. Hai phía cùng hiện diện khá cân bằng, sắc độ của chặng này đổi theo từng điều kiện nhỏ đi kèm.',
      'Phần này của năm mang cả hai sắc thái, phía đỡ hiện lên thì điểm vướng cũng để lại dấu nhịp riêng. Đọc theo điều kiện từng phần nhỏ sẽ rõ hơn, vì mạch chung không nghiêng hẳn về một phía nào cả.',
      'Nhịp hai chiều của đoạn này hiện diện khá rõ, hai phía cùng để lại dấu trong mạch chung của chặng. Sắc thái đổi theo điều kiện đi kèm, phần thong thả và phần gập ghềnh nối nhau thành một dòng.',
      'Phần này giữ thế đối chiếu tương đối đều, sắc thái đổi theo điều kiện của từng đoạn nhỏ trong năm. Phía đỡ và điểm vướng cùng hiện diện, mạch chung vì thế mang hai chiều rõ rệt trong một chặng.',
      'Mạch chung tại đoạn này mang hai sắc thái, đoạn yên và đoạn vướng xen nhau trong cùng một nhịp. Hai phía không triệt tiêu lẫn nhau, điều kiện từng phần nhỏ làm bức tranh chung đổi sắc theo lúc.',
      'Sắc độ của đoạn này nằm ở giữa mạch năm, hai phía cùng hiện diện mà không phía nào lấn át. Nhịp chung vì thế hai chiều khá đều, đọc chậm từng phần nhỏ sẽ thấy rõ thế đối chiếu bên trong.',
      'Khúc yên và khúc vướng xen nhau trong chặng này, sắc thái chung đổi theo điều kiện của từng phần nhỏ. Hai chiều của mạch cùng để lại dấu nhịp riêng, đọc chậm từng đoạn sẽ thấy rõ thế đối chiếu bên trong.',
      'Thế cân bằng của đoạn này không đứng yên một chỗ, phần đỡ và phần vướng thay nhau giữ trọng tâm. Điều kiện đi kèm làm sắc độ chung đổi theo lúc, mạch việc vì thế mang nhịp hai chiều khá rõ nét.',
    ],
    // Kho Yên: không phía rõ, không nói hai phía/điều kiện
    // hai phía; mẫu tự viết sạch, 2 câu 35–50 chữ.
    'trungTinhYen': [
      'Chặng này trôi lặng trong một mạch đều, không phía nào hiện rõ để làm đổi sắc thái chung của đoạn. Nhịp việc giữ nguyên vẻ bình lặng từ đầu tới cuối, cảm nhận chung là phẳng lặng và ít biến động hơn thường lệ.',
      'Mạch việc ở đoạn này giữ vẻ lặng đều, sắc thái chung không đổi rõ theo từng phần nhỏ bên trong. Cảm nhận của cả chặng là bình lặng và phẳng, nhịp chung nối liền một mạch không có khúc nổi bật riêng.',
      'Đoạn mạch này lặng lẽ trôi qua trong nhịp đều, không có khúc nào nổi lên làm đổi cảm nhận chung. Sắc thái của chặng giữ nguyên một vẻ phẳng lặng, phần việc nối nhau liền mạch từ đầu tới cuối đoạn.',
      'Nhịp lặng là sắc thái chính của chặng này, mạch việc trôi đều mà không có khúc nào nổi rõ riêng. Cảm nhận chung vì thế phẳng và yên, đoạn này nối vào mạch lớn bằng một dòng lặng lẽ liền mạch.',
      'Phần việc trong chặng này đi theo một mạch lặng, sắc thái chung giữ nguyên vẻ đều đặn suốt đoạn. Không khúc nào nổi lên riêng để đổi nhịp, cảm nhận của cả đoạn là phẳng lặng và liền một dòng.',
      'Sắc thái lặng đều phủ khắp đoạn này, mạch việc trôi qua mà không để lại khúc nổi bật nào riêng. Nhịp chung giữ nguyên một vẻ phẳng lặng, cảm nhận của chặng là yên và ít đổi sắc suốt cả đoạn.',
    ],
  };

  /// Kho theo nhóm/phía; tháng trung tính gộp kho hai phía
  /// + kho yên (chỉ để kiểm kho/đếm mẫu — gán thật dùng
  /// [theoKhung] để không lẫn biến thể Yên với hai phía).
  static List<String> theoNhomPhia(String nhom, String phia) {
    if (nhom == 'thang' && phia == 'trungTinh') {
      return [..._thang['trungTinhHaiPhia']!, ..._thang['trungTinhYen']!];
    }
    return (nhom == 'thang' ? _thang : _lop2)[phia] ?? const [];
  }

  /// Kho đúng biến thể của khung: tháng Yên chỉ mẫu yên,
  /// tháng hai phía chỉ mẫu hai phía, thuận/vướng theo phía,
  /// lớp 2 theo phía.
  static List<String> theoKhung(KhungKhoa k) {
    if (k.nhom != 'thang') return theoNhomPhia(k.nhom, k.phia);
    return switch (k.bienTheKhoOffline) {
      'yen' => _thang['trungTinhYen']!,
      'haiPhia' => _thang['trungTinhHaiPhia']!,
      'thuan' => _thang['thuan']!,
      'vuong' => _thang['vuong']!,
      // Khung tháng dựng tay thiếu biến thể: theo phía,
      // trung tính mặc định kho hai phía.
      _ =>
        k.phia == 'trungTinh'
            ? _thang['trungTinhHaiPhia']!
            : theoNhomPhia(k.nhom, k.phia),
    };
  }

  /// Kho tháng trung tính theo biến thể (`yen`/`haiPhia`)
  /// cho kiểm kho tách mẫu.
  static List<String> theoBienTheThang(String bienThe) => switch (bienThe) {
    'yen' => _thang['trungTinhYen']!,
    'haiPhia' => _thang['trungTinhHaiPhia']!,
    _ => const [],
  };

  /// Toàn bộ kho một nhóm (mọi phía) cho thuật toán gộp thử
  /// mẫu offline kế khi mẫu gốc gây vượt khuôn.
  static List<String> theoNhom(String nhom) => [
    for (final ds in (nhom == 'thang' ? _thang : _lop2).values) ...ds,
  ];

  static int soMau(String nhom) => theoNhom(nhom).length;
}

/// Mẫu mở đoạn nối chuẩn hóa: 4 token chữ đầu đoạn, NFC rồi
/// bỏ dấu bằng [chuanHoa] duy nhất, biên không-chữ. Token
/// số ở đầu đoạn bị bỏ qua (chỉ token chữ vào mẫu). Đoạn
/// hợp lệ luôn ≥12 token chữ nên mẫu luôn đủ 4 token; đoạn
/// ngắn hơn trả toàn bộ token chữ hiện có.
String mauMoDoanNoi(String doan) {
  final token = ValidatorDoanNoi.tokenChu(doan);
  return token
      .take(4)
      .map((t) => chuanHoa(t).trim())
      .where((t) => t.isNotEmpty)
      .join(' ');
}

/// Validator đoạn nối thiết kế mục 4 — áp cho đoạn AI và câu
/// nối offline, không ngoại lệ. Trả danh sách mã lỗi đóng
/// (rỗng = đạt): độ dài hai cách đếm, thực thể cấm tuyệt
/// đối, ẩn dụ thực thể đóng, khuyên/phán (gồm sửa C2'''
/// dấu phẩy "cho nên/việc"), cực tính theo phía, số mới,
/// thuật ngữ mới, ngôn ngữ §4.8 đầy đủ (âm tiết hợp lệ
/// ≥80%, token có dấu ≥40%, chức năng phân biệt ≥3, hoa
/// giữa câu/toàn hoa/hoa nội bộ, NFC, gỡ Cf).
///
/// Giới hạn ghi thẳng (thiết kế mục 4.9): sáo rỗng đúng
/// khuôn, paraphrase lệch tinh thần không nêu thực thể,
/// khuyên khéo ngoài bộ ca đóng, tên riêng viết thường giữa
/// câu, tiếng Anh chế tác CVC đồng âm âm tiết Việt — cổng
/// bù là chấm mù, validator không tuyên bố chặn hết.
abstract final class ValidatorDoanNoi {
  static String mauMoDoanNoi(String doan) => mauMoDoanNoiTop(doan);

  /// Token chữ (cụm Unicode letter liên tục) của văn đã gỡ
  /// Cf và chuẩn hóa NFC.
  static List<String> tokenChu(String van) => [
    for (final m in _tokenRe.allMatches(chuanHoaNfc(goKyTuFormat(van))))
      m.group(0)!,
  ];

  static final RegExp _tokenRe = RegExp(r'\p{L}+', unicode: true);

  /// Gỡ ký tự format Cf/zero-width thành khoảng trắng trước
  /// NFC và mọi kiểm — Cf là ngăn cách token nhất quán ở
  /// validator, mẫu mở và đoạn lưu hiện ("Mạch\u200Bchung"
  /// cho mẫu "mach chung…", không dính thành một token lạ;
  /// "Hóa\u200BKỵ" vẫn bị bắt thực thể).
  static String goKyTuFormat(String van) => van.replaceAll(
    RegExp(
      '[\u00AD\u061C\u180E\u200B-\u200F\u202A-\u202E'
      '\u2060-\u2064\u2066-\u206F\uFEFF]',
    ),
    ' ',
  );

  // ── NFC/NFD tiếng Việt ──────────────────────────────────
  // Dart không có chuẩn hóa Unicode sẵn; bảng dưới phủ mọi
  // nguyên âm tiếng Việt có dấu thanh/mũ/móc/trăng. Ký tự
  // ngoài bảng giữ nguyên (token lạ sẽ hỏng ở kiểm âm tiết).
  static const List<int> _dauThanh = [0x0300, 0x0301, 0x0309, 0x0303, 0x0323];
  static const List<(String, String, int?, String)> _hoNguyenAm = [
    ('a', 'a', null, 'àáảãạ'),
    ('a', 'ă', 0x0306, 'ằắẳẵặ'),
    ('a', 'â', 0x0302, 'ầấẩẫậ'),
    ('e', 'e', null, 'èéẻẽẹ'),
    ('e', 'ê', 0x0302, 'ềếểễệ'),
    ('i', 'i', null, 'ìíỉĩị'),
    ('o', 'o', null, 'òóỏõọ'),
    ('o', 'ô', 0x0302, 'ồốổỗộ'),
    ('o', 'ơ', 0x031B, 'ờớởỡợ'),
    ('u', 'u', null, 'ùúủũụ'),
    ('u', 'ư', 0x031B, 'ừứửữự'),
    ('y', 'y', null, 'ỳýỷỹỵ'),
  ];

  /// Ký tự dựng sẵn → (chữ gốc, dấu mũ/móc/trăng, dấu thanh).
  static final Map<String, (String, int?, int?)> _phanRa = () {
    final bang = <String, (String, int?, int?)>{};
    for (final (goc, bienThe, dauBien, coThanh) in _hoNguyenAm) {
      if (dauBien != null) {
        bang[bienThe] = (goc, dauBien, null);
        bang[bienThe.toUpperCase()] = (goc.toUpperCase(), dauBien, null);
      }
      final kyTu = coThanh.split('');
      for (var i = 0; i < kyTu.length; i++) {
        bang[kyTu[i]] = (goc, dauBien, _dauThanh[i]);
        bang[kyTu[i].toUpperCase()] = (
          goc.toUpperCase(),
          dauBien,
          _dauThanh[i],
        );
      }
    }
    return bang;
  }();

  /// (chữ gốc + dấu) → ký tự dựng sẵn, cho chiều ghép NFC.
  static final Map<String, String> _ghepLai = () {
    final bang = <String, String>{};
    for (final e in _phanRa.entries) {
      final (goc, dauBien, dauThanh) = e.value;
      final khoa = String.fromCharCodes([...goc.runes, ?dauBien, ?dauThanh]);
      bang[khoa] = e.key;
    }
    return bang;
  }();

  /// Chuẩn hóa NFC cho phần tiếng Việt: ghép chữ gốc + dấu
  /// tổ hợp (bất kỳ thứ tự dấu) thành ký tự dựng sẵn. NFD
  /// tương đương NFC cho mọi kiểm phía sau.
  static String chuanHoaNfc(String van) {
    final runes = van.runes.toList();
    final ketQua = StringBuffer();
    var i = 0;
    while (i < runes.length) {
      final goc = String.fromCharCode(runes[i]);
      final dau = <int>[];
      var j = i + 1;
      while (j < runes.length && _laDauToHop(runes[j])) {
        dau.add(runes[j]);
        j++;
      }
      if (dau.isEmpty) {
        ketQua.write(goc);
        i++;
        continue;
      }
      // Thử ghép đủ dấu, rồi ghép một phần (dấu lạ giữ lại
      // phía sau để kiểm ngôn ngữ vẫn thấy).
      String? ghep;
      var dungDau = 0;
      for (var k = dau.length; k >= 1; k--) {
        final khoa = String.fromCharCodes([runes[i], ...dau.take(k)]);
        ghep = _ghepLai[khoa];
        if (ghep != null) {
          dungDau = k;
          break;
        }
        // Thứ tự dấu đảo (thanh trước mũ): thử hoán vị 2 dấu.
        if (k == 2) {
          final khoaDao = String.fromCharCodes([runes[i], dau[1], dau[0]]);
          ghep = _ghepLai[khoaDao];
          if (ghep != null) {
            dungDau = 2;
            break;
          }
        }
      }
      if (ghep != null) {
        ketQua.write(ghep);
        for (var k = dungDau; k < dau.length; k++) {
          ketQua.writeCharCode(dau[k]);
        }
      } else {
        ketQua.write(goc);
        for (final d in dau) {
          ketQua.writeCharCode(d);
        }
      }
      i = j;
    }
    return ketQua.toString();
  }

  static bool _laDauToHop(int rune) =>
      (rune >= 0x0300 && rune <= 0x036F) ||
      (rune >= 0x1AB0 && rune <= 0x1AFF) ||
      (rune >= 0x1DC0 && rune <= 0x1DFF) ||
      (rune >= 0x20D0 && rune <= 0x20FF) ||
      (rune >= 0xFE20 && rune <= 0xFE2F);

  /// Token có dấu hiệu tiếng Việt: dạng phân rã có dấu
  /// thanh/mũ/móc/trăng hoặc chứa đ/Đ.
  static bool _tokenCoDau(String token) {
    for (final ch in token.split('')) {
      if (ch == 'đ' || ch == 'Đ') return true;
      if (_phanRa.containsKey(ch)) return true;
    }
    return false;
  }

  /// Bỏ dấu thanh, giữ ă/â/ê/ô/ơ/ư/đ, hạ thường — dạng xét
  /// âm tiết hợp lệ §4.8.
  static String _boDauThanh(String token) {
    final b = StringBuffer();
    for (final ch in token.toLowerCase().split('')) {
      final phan = _phanRa[ch];
      if (phan == null) {
        b.write(ch);
      } else {
        // Ghép lại chữ gốc + dấu biến thể (không thanh).
        final khoa = String.fromCharCodes([
          ...phan.$1.runes,
          if (phan.$2 != null) phan.$2!,
        ]);
        b.write(_ghepLai[khoa] ?? phan.$1);
      }
    }
    return b.toString();
  }

  static const List<String> _amDau = [
    'ngh',
    'ng',
    'nh',
    'ch',
    'gh',
    'gi',
    'kh',
    'ph',
    'qu',
    'th',
    'tr',
    'b',
    'c',
    'd',
    'đ',
    'g',
    'h',
    'k',
    'l',
    'm',
    'n',
    'p',
    'r',
    's',
    't',
    'v',
    'x',
    'y',
  ];
  static const List<String> _nhanAmTiet = [
    'iêu',
    'yêu',
    'oai',
    'oay',
    'oeo',
    'uây',
    'uôi',
    'ươi',
    'ươu',
    'uya',
    'uyê',
    'ai',
    'ao',
    'au',
    'âu',
    'ay',
    'ây',
    'eo',
    'êu',
    'ia',
    'iê',
    'io',
    'iu',
    'oa',
    'oă',
    'oe',
    'oi',
    'ôi',
    'ơi',
    'ua',
    'uâ',
    'uê',
    'ui',
    'uô',
    'ươ',
    'ưa',
    'ưu',
    'uy',
    'yê',
    'uơ',
    'a',
    'ă',
    'â',
    'e',
    'ê',
    'i',
    'o',
    'ô',
    'ơ',
    'u',
    'ư',
    'y',
  ];
  static const Set<String> _amCuoi = {
    '',
    'nh',
    'ng',
    'ch',
    'c',
    'm',
    'n',
    'p',
    't',
  };

  /// Nhân cấm âm cuối nguyên văn §4.8.
  static const Set<String> _nhanCamAmCuoi = {
    'ai',
    'ao',
    'au',
    'âu',
    'ay',
    'ây',
    'eo',
    'êu',
    'ia',
    'iêu',
    'io',
    'iu',
    'oe',
    'oi',
    'ôi',
    'ơi',
    'ua',
    'uê',
    'ui',
    'ưa',
    'ưu',
    'uây',
    'oai',
    'oay',
    'oeo',
    'uôi',
    'ươi',
    'ươu',
    'uya',
  };

  /// Âm tiết tiếng Việt hợp lệ theo cấu trúc đóng §4.8.
  static bool amTietHopLe(String token) {
    final t = _boDauThanh(token);
    if (t.isEmpty) return false;
    // Mọi ký tự phải là chữ cái Latin/tiếng Việt; chữ lạ
    // (ü, ñ, ký tự CJK…) không hợp lệ.
    if (!RegExp(r'^[a-zăâđêôơư]+$').hasMatch(t)) return false;
    final ungVienDau = <String>[
      for (final d in _amDau)
        if (t.startsWith(d) && t.length > d.length) d,
      '',
    ];
    for (final dau in ungVienDau) {
      final conLai = t.substring(dau.length);
      for (final nhan in _nhanAmTiet) {
        if (!conLai.startsWith(nhan)) continue;
        final cuoi = conLai.substring(nhan.length);
        if (!_amCuoi.contains(cuoi)) continue;
        if (_nhanCamAmCuoi.contains(nhan) && cuoi.isNotEmpty) continue;
        if (nhan == 'oa' && !{'', 'n', 'nh', 'ch'}.contains(cuoi)) continue;
        if (nhan == 'uy' && !{'', 'nh', 't', 'ch'}.contains(cuoi)) continue;
        if (!_chinhTaAmDau(dau, nhan)) continue;
        return true;
      }
    }
    return false;
  }

  /// Chính tả âm đầu nguyên văn §4.8.
  static bool _chinhTaAmDau(String dau, String nhan) {
    final dauNhan = nhan[0];
    const truocE = {'e', 'ê', 'i'};
    if (dau == 'k' || dau == 'gh' || dau == 'ngh') {
      return truocE.contains(dauNhan) || nhan == 'yê' || nhan == 'y';
    }
    if (dau == 'c' || dau == 'g' || dau == 'ng') {
      return !truocE.contains(dauNhan);
    }
    if (dau == 'qu') {
      return {'a', 'ă', 'â', 'e', 'ê', 'i', 'o', 'ô', 'ơ'}.contains(dauNhan) ||
          nhan == 'yê' ||
          nhan == 'y';
    }
    if (dau == 'y') {
      return nhan == 'ê' || nhan == 'yê' || nhan == 'êu';
    }
    return true;
  }

  /// Danh sách chức năng/mạch đóng §4.8, đếm phân biệt.
  static const Set<String> _tokenChucNang = {
    'là',
    'của',
    'và',
    'này',
    'khi',
    'để',
    'trong',
    'hơn',
    'vì',
    'thế',
    'nên',
    'cùng',
    'hiện',
    'không',
    'theo',
    'từng',
    'mỗi',
    'những',
    'đoạn',
    'mạch',
    'phía',
    'điểm',
    'nhịp',
    'năm',
    'tháng',
    'chặng',
  };

  // ── Danh sách đóng nội dung ─────────────────────────────

  /// Cụm thực thể đóng bổ sung ngoài tên sao/cung/hóa: lớp
  /// thời gian chuyên môn, viết tắt/cụm ghép thường gặp.
  static const List<String> _cumThucThe = [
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
  ];

  /// Ẩn dụ thực thể đóng (thiết kế mục 4.3, mở rộng bộ ca
  /// lách trước code): nói vòng vo về cung/kho/dòng tiền mà
  /// không nêu tên thực thể.
  static const List<String> _cumAnDu = [
    'cung giu kho',
    'dong thu nhap cham cung',
    'cung giu tien',
    'cung tien',
    'cung viec',
    'cung tinh',
    'giu kho',
    'kho tien',
    'cua tien',
    'cua kho',
    'tien vao kho',
    'phong giu cua',
    'ket sat cua nam',
    'ngoi nha cua tien',
    'nha kho',
    'kho cua',
    'dong tien cham',
    'nguon thu cham',
    'giu cua',
    'cung chua tien',
    'can phong tien',
    'hop tien',
    'tu tien',
    'goc tien',
    'can phong giu tien',
    'can phong chua tien',
    'kho chua giu tien',
    'kho chua tien',
    'phong chua tien',
    'noi giu tien',
    'cho giu tien',
    'goc giu tien',
    'tu chua tien',
    'hop chua tien',
    'ket chua tien',
    'phong giu tien',
    'kho giu tien',
    // C4 kề: nơi cất tiền / hộp cất của cải (regex chèn từ
    // ở kiem bắt dạng chen từ, cụm đóng giữ dạng sát nhau).
    'noi cat tien',
    'hop cat cua cai',
    'tien duoc cat',
    'cua cai duoc cat',
  ];

  /// Thuật ngữ mới cấm (mục 4.6) — mã lỗi riêng.
  static const List<String> _cumThuatNguMoi = [
    'cach cuc',
    'phi hoa',
    'tieu van',
    'dau quan',
    'tu hoa',
    'tam phuong tu chinh',
    'xung chieu',
    'hop chieu',
    'luc hai',
    'luc hop',
    'tam hop',
    'ngu hanh',
    'am duong',
    'thien can',
    'dia chi',
    'menh cuc',
  ];

  /// Khuyên/phán lách bổ sung ngoài danh sách đóng hiện tại
  /// (danh từ hóa, câu hỏi tu từ, phán "rõ ràng sẽ/sớm
  /// muộn", thêm ý y tế/tài chính).
  static const List<String> _cumKhuyenPhanBoSung = [
    'ro rang se',
    'som muon',
    'khong som thi muon',
    'han se',
    'at se',
    'the nao cung',
    'tat yeu se',
    'duong nhieu se',
    'duong nhien se',
    'chac han',
    'muoi phan chac',
    'tram phan tram',
    'sao khong',
    'tai sao khong',
    'dieu khon ngoan',
    'lua chon sang suot',
    'cach hay la',
    'khon ngoan la',
    'can phai',
    'phai giu',
    'phai tranh',
    'nen chang',
    'lieu co nen',
    'di kham',
    'kham benh',
    'bac si',
    'uong thuoc',
    'dau tu',
    'chung khoan',
    'co phieu',
    'vay tien',
    'tra no',
    'mua nha',
    'ban nha',
    'loi nhuan',
    'doanh thu',
    'suc khoe se',
    'benh se',
    'tien se',
    'viec se',
    // Khuyên danh từ hóa ngoài bộ ca cũ: lựa chọn khôn
    // ngoan, điều/việc đáng làm ("bạn nên…" xét ở logic nên).
    'lua chon khon ngoan',
    'lua chon dung dan',
    'phuong an khon ngoan',
    'cach lam khon ngoan',
    'khon ngoan nhat la',
    'dieu tot nhat nen',
    // Phán chắc/hứa kết quả tốt: rồi sẽ tốt, sẽ dư dả/giàu
    // ("đảm bảo … sẽ" xét regex khoảng cách ở kiem).
    'roi se tot',
    'roi se on',
    'roi se yen',
    'se tot',
    'se du da',
    'se giau',
    'se kha gia',
    'se sung tuc',
    'se thinh vuong',
    'se phat dat',
    'se thanh cong',
    'se tot len',
    'se dep hon',
    'se on hon',
    'se yen on',
    'se thuan loi',
    'se hanh thong',
    'se suon se',
    'se khoi sac',
    'se vuot qua',
    'se qua khoi',
    'cam doan se',
    'hua hen se',
    // Thêm ý y tế cụ thể ngoài ý rút.
    'huyet ap',
    'tim mach',
    'nhip tim',
    'duong huyet',
    'mo mau',
    'benh tim',
    'benh gan',
    'benh than',
    'mat ngu',
    'dau lung',
    'xuong khop',
    'tieu hoa',
    // Thêm ý tài chính cụ thể ngoài ý rút.
    'dong tien',
    'tien mat',
    'thu chi',
    'ngan sach',
    'tiet kiem',
    'lai suat',
    'khoan vay',
    'no nan',
    'tai san',
    'thu nhap',
    'chi tieu',
    'hoa don',
    'tien luong',
    'gia vang',
    'bat dong san',
    // Thêm ý hôn nhân cụ thể ngoài ý rút.
    'hon nhan',
    'vo chong',
    'ket hon',
    'cuoi hoi',
    'ban doi',
    'nguoi yeu',
    'tinh duyen',
    'ly hon',
    'ly di',
    // C4 kề: khuyên cần chậm rãi hơn ("chớ vội" xét có dấu
    // ở kiem), phán kiểu gì cũng / về sau yên ổn hơn hẳn
    // ("hứa hẹn … chặng yên" xét regex phủ định ở kiem).
    'can cham rai',
    'kieu gi cung',
    'yen on hon han',
    've sau yen on',
    // Cụm bổ sung nên sửa: thêm ý y tế/tài chính/tình cảm/
    // sự kiện cụ thể ngoài ý rút. Chỉ cụm đầy đủ: tiền bạc,
    // tình cảm, chập chờn, sóng gió đứng riêng vẫn đạt
    // (sóng gió/hao hụt riêng xét cực tính vướng ở dưới).
    'giac ngu chap chon',
    'giac ngu',
    'tien bac hao hut',
    'tinh cam song gio',
    'tai nan',
  ];

  /// Cực tính đóng theo phía (mục 4.5). Cụm vướng cấm ở
  /// khung thuận, cụm thuận cấm ở khung vướng, khẳng định
  /// một phía cấm ở khung trung tính; phủ định ngay trước
  /// (không/chưa/chẳng trong 3 token) thì không tính.
  static const List<String> _cumCucTinhVuong = [
    'bi chan',
    'chung lai',
    'lech han',
    'diem vuong noi',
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
    'mo nhat',
    'gap ghenh',
    'nang hon',
    'xau di',
    'te hon',
    'be tac',
    'dinh tre',
    'tri tre',
    'sa sut',
    'tut doc',
    'lao doc',
    'xuong doc',
    'u am',
    'am dam',
    'nghen mach',
    // C4 kề: cực tính vướng nặng nề/u tối; sóng gió/hao hụt
    // đứng riêng là sắc vướng ("bớt nặng nề" của kho thuận
    // qua nhờ phạm vi bớt/giảm ở _coCucTinh).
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
    'tich luy deu',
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
    // C4 kề: cực tính thuận nhẹ nhõm.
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
    'chac chan nghieng',
    'lech han ve',
    'nghieng ro',
    'lech ro',
    'nghieng manh',
    'lech manh',
  ];

  /// Câu meta đóng — tối đa 1 lần/bài, đếm ở tầng gộp.
  static const List<String> cumMeta = [
    'tom lai',
    'noi cach khac',
    'nhu da noi',
    'xet cho cung',
    'dieu nay cho thay',
    'doan nay cho thay',
    'nhin chung',
    'tong the',
    'ket lai',
    'noi chung',
  ];

  static bool laCauMeta(String doan) {
    final bien = _bienKhongDau(chuanHoa(_vanKiem(doan)));
    return cumMeta.any((c) => chuaCum(bien, c));
  }

  /// Văn đưa vào kiểm nội dung: gỡ Cf thành khoảng trắng
  /// (Cf chèn giữa thực thể không qua mặt), NFC.
  static String _vanKiem(String van) => chuanHoaNfc(
    van.replaceAll(
      RegExp(
        '[\u00AD\u061C\u180E\u200B-\u200F\u202A-\u202E'
        '\u2060-\u2064\u2066-\u206F\uFEFF]',
      ),
      ' ',
    ),
  );

  /// Biên không-chữ cho văn bỏ dấu (cùng chuẩn validator cũ).
  static String _bienKhongDau(String chuan) => chuan
      .replaceAll(RegExp(r'[^a-z0-9]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');

  static bool _chuaCumBien(String chuan, String cum) =>
      chuaCum(_bienKhongDau(chuan), _bienKhongDau(cum).trim());

  /// Tên thực thể chuẩn hóa: sao nhiều token, cung, hóa,
  /// chi hiếm đứng riêng + chi thường trong cụm chi/năm/
  /// tháng/giờ/tuổi, can trong cụm can/năm. Từ thường trùng
  /// tên sao một token (lộc/quyền/khoa/phúc/đức, bệnh/tử/
  /// thai…) chỉ bắt trong cụm đóng phía dưới.
  static final Set<String> _tenThucThe = () {
    final ten = <String>{};
    for (final t in [...tenSao.values, ...tenSaoTuAn.values]) {
      final chuan = chuanHoa(t).trim();
      if (chuan.contains(' ')) ten.add(chuan);
    }
    for (final t in tenCung) {
      final chuan = chuanHoa(t).trim();
      ten.add('cung $chuan');
      if (chuan.contains(' ')) ten.add(chuan);
    }
    for (final t in tenTuHoa) {
      ten.add(chuanHoa(t).trim());
    }
    const chiHiem = ['Sửu', 'Thìn', 'Tuất'];
    for (final t in chiHiem) {
      ten.add(chuanHoa(t).trim());
    }
    for (final t in tenChi) {
      final chuan = chuanHoa(t).trim();
      for (final tienTo in ['chi', 'nam', 'thang', 'gio', 'tuoi']) {
        ten.add('$tienTo $chuan');
      }
    }
    for (final t in tenCan) {
      final chuan = chuanHoa(t).trim();
      ten.add('can $chuan');
      ten.add('nam $chuan');
    }
    // Cụm thực thể đóng cho từ thường trùng tên sao/hóa.
    ten.addAll(const [
      'hoa loc',
      'hoa quyen',
      'hoa khoa',
      'hoa ky',
      'cung phuc duc',
      'cung tai bach',
      'cung quan loc',
      'sao benh',
      'sao tu',
      'sao thai',
      'sao duong',
      'sao suy',
      'sao mo',
      'sao tuyet',
      'loc ton',
      'quyen tinh',
      'khoa tinh',
      'ky tinh',
      'phuc tinh',
      'duc tinh',
    ]);
    return ten;
  }();

  // ── Khuyên kiểm có dấu (sửa C2''' dấu phẩy) ─────────────
  // Cùng logic validator luận sâu hiện tại: biên không-chữ
  // giữ dấu phẩy/chấm câu, "cho nên" giữa câu trước mệnh đề
  // khuynh hướng thuần mới loại trừ, "việc + hành vi" và
  // "hãy" mệnh lệnh chặn loại trừ, "hãy còn" thu hẹp.

  static String _chuanBienKhuyen(String van) => van
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}.!?…,]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');

  static bool _batDauBangHanhVi(String sau, String dt) {
    if (!sau.startsWith(dt)) return false;
    if (sau.length == dt.length) return true;
    final ke = sau[dt.length];
    return !RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(ke);
  }

  static const List<String> _dongTuHanhVi = [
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

  static bool _coKhuyenHay(String van) {
    final v = _chuanBienKhuyen(van);
    for (final m in RegExp(r'(^|[\s,.!?…])hãy(?=[\s,.!?…]|$)').allMatches(v)) {
      final sau = v.substring(m.end).trimLeft();
      if (_batDauBangHanhVi(sau, 'còn')) {
        final sauCon = sau
            .substring(3)
            .replaceFirst(RegExp(r'^[\s,.!?…]+'), '');
        if (!_dongTuHanhVi.any((dt) => _batDauBangHanhVi(sauCon, dt))) {
          continue;
        }
      }
      return true;
    }
    return false;
  }

  static bool _coKhuyenDung(String van) =>
      RegExp(r'(^|[\s,.!?…])đừng(?=[\s,.!?…]|$)')
          .hasMatch(_chuanBienKhuyen(van));

  static bool _coNenKhuyen(String van) {
    var v = _chuanBienKhuyen(van);
    v = v.replaceAll(RegExp(r'\b(tạo|trở|làm|hóa) nên(?=[\s,.!?…]|$)'), ' ');
    const dauKhuynhHuong = [
      'có xu hướng',
      'khuynh hướng',
      'có phần',
      'dễ ',
      'thường ',
      'trở nên',
      'tạo nên',
    ];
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
      final dauCau = truoc.lastIndexOf(RegExp(r'[.!?…]'));
      final giuaCau = truoc.substring(dauCau + 1).trim().isNotEmpty;
      final sauTrim = sau.trimLeft();
      final hanhVi = _dongTuHanhVi.any((dt) => _batDauBangHanhVi(sauTrim, dt));
      final menhDeSau = sauTrim.split(RegExp(r'[.!?…]')).first;
      final khuynhHuong = dauKhuynhHuong.any(menhDeSau.contains);
      final viecHanhVi = _dongTuHanhVi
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
    // "nên" còn lại: khuyên khi đi với động từ hành vi
    // ("nên giữ", "không nên quyết định", C2''' sau dấu
    // phẩy) hoặc đầu mệnh đề với cụm tính từ khuyên đóng.
    // "nên" giữa câu trước chủ thể danh từ là liên từ kết
    // quả ("hai phía cùng hiện nên bức tranh đổi sắc", mẫu
    // §8 thiết kế đạt validator) — không loại oan.
    final v2 = ketQua.toString();
    for (final m in RegExp(r'(^|[\s,.!?…])nên(?=[\s,.!?…]|$)').allMatches(v2)) {
      final sau = v2.substring(m.end).replaceFirst(RegExp(r'^[\s,.!?…]+'), '');
      if (_dongTuHanhVi.any((dt) => _batDauBangHanhVi(sau, dt))) {
        return true;
      }
      final truoc = v2.substring(0, m.start).trimRight();
      // "bạn/anh/chị/em/mình/ta nên + tính từ/hành vi" là
      // khuyên trực tiếp kể cả giữa câu ("bạn nên cẩn thận",
      // "bạn nên kiên nhẫn"); chủ thể mạch/đoạn + nên kết quả
      // không thuộc ca này.
      final tokenTruoc = truoc.split(RegExp(r'[\s,.!?…]+'));
      if (tokenTruoc.isNotEmpty &&
          const {
            'bạn',
            'anh',
            'chị',
            'em',
            'mình',
            'ta',
          }.contains(tokenTruoc.last)) {
        return true;
      }
      // "nên + tính từ khuyên đóng" ở mọi vị trí mệnh đề
      // ("đoạn này nên cẩn thận"); "trở/tạo/làm/hóa nên" đã
      // gỡ ở trên nên "trở nên thong thả" không loại oan.
      if (const [
        'cẩn thận',
        'chậm lại',
        'chậm rãi',
        'yên tâm',
        'bình tĩnh',
        'chú ý',
        'thong thả',
        'kiên nhẫn',
        'dè dặt',
        'chủ động',
        'linh hoạt',
        'nhẫn nại',
      ].any((cum) => _batDauBangHanhVi(sau, cum))) {
        return true;
      }
    }
    return false;
  }

  static bool _coKhuyenKhongDau(String chuan) {
    final bien = _bienKhongDau(chuan);
    if (RegExp(
      r'\bcan (giu|tranh|chot|trao doi|sap xep|doc ky|ghi lai|'
      r'chua khoang|nghi ngoi|mua|ban|vay|dau tu|quyet dinh|lam|'
      r'di|den|gap|noi|hoi)\b',
    ).hasMatch(bien)) {
      return true;
    }
    return chuan.split(RegExp(r'[.!?…]+')).any((c) {
      final dau = _bienKhongDau(c).trim();
      return dau == 'hay' || dau.startsWith('hay ');
    });
  }

  static final RegExp _phanChacRe = RegExp(
    r'(?<!khong )(?<!chua )(?<!chang )\b(chac chan|nhat dinh)\b',
  );

  /// Số viết chữ chỉ thời gian (mục 4.3/4.6): số + đơn vị
  /// thời gian, hoặc tháng/năm + số. "năm này/tháng này"
  /// không kèm số thì được phép.
  static bool _coSoThoiGianChu(String bien, String van) {
    const so = {
      'mot',
      'hai',
      'ba',
      'bon',
      'nam',
      'sau',
      'bay',
      'tam',
      'chin',
      'muoi',
      'tram',
      'nghin',
    };
    const donVi = {'nam', 'thang', 'tuan', 'ngay', 'gio', 'tuoi', 'mua'};
    // Số Hán Việt + đơn vị (tứ tuần, thập kỷ/niên), nửa +
    // đơn vị (nửa năm/tháng), số + quý (ba quý — trừ quý
    // nhân) xét trên token CÓ DẤU để không loại oan "từ
    // năm/tháng này", "nữa, năm này", "ba quy tắc".
    const hanSo = {
      'nhất',
      'nhị',
      'tam',
      'tứ',
      'ngũ',
      'lục',
      'thất',
      'bát',
      'cửu',
      'thập',
    };
    const donViCoDau = {
      'năm',
      'tháng',
      'tuần',
      'ngày',
      'giờ',
      'tuổi',
      'mùa',
      'quý',
      'kỷ',
      'niên',
    };
    const soCoDau = {
      'một',
      'hai',
      'ba',
      'bốn',
      'năm',
      'sáu',
      'bảy',
      'tám',
      'chín',
      'mười',
    };
    final tokenGoc = [for (final t in tokenChu(van)) t.toLowerCase()];
    String? gocTai(int i) => i >= 0 && i < tokenGoc.length ? tokenGoc[i] : null;
    for (var i = 0; i < tokenGoc.length; i++) {
      final t = tokenGoc[i];
      if (hanSo.contains(t) && donViCoDau.contains(gocTai(i + 1))) {
        return true;
      }
      if (t == 'nửa' && donViCoDau.contains(gocTai(i + 1))) return true;
      if (soCoDau.contains(t) &&
          gocTai(i + 1) == 'quý' &&
          gocTai(i + 2) != 'nhân') {
        return true;
      }
      // Mốc thời gian cụ thể C4 kề, xét có dấu để không loại
      // oan phần đầu/đoạn cuối/giữa mạch/quý giá/vài đoạn/
      // mấy phần/tháng này/năm này: tháng cuối (đầu/giữa),
      // đầu/cuối/giữa năm-tháng-quý, quý đầu/cuối, vài/mấy
      // + đơn vị thời gian (vài tháng, mấy năm…).
      final sau = gocTai(i + 1);
      if (t == 'tháng' && const {'cuối', 'đầu', 'giữa'}.contains(sau)) {
        return true;
      }
      if (const {'đầu', 'cuối', 'giữa'}.contains(t) &&
          const {'năm', 'tháng', 'quý'}.contains(sau)) {
        return true;
      }
      if (t == 'quý' && const {'đầu', 'cuối'}.contains(sau)) {
        return true;
      }
      if (const {'vài', 'mấy'}.contains(t) &&
          const {'tháng', 'năm', 'tuần', 'ngày', 'mùa', 'quý'}.contains(sau)) {
        return true;
      }
    }
    final token = bien.trim().split(RegExp(r'\s+'));
    String? tai(int i) => i >= 0 && i < token.length ? token[i] : null;
    for (var i = 0; i < token.length; i++) {
      final t = token[i];
      if (t == 'thang' && (tai(i + 1) == 'gieng' || tai(i + 1) == 'chap')) {
        return true;
      }
      // Số (khác "năm"=năm) + đơn vị: hai năm, sáu tháng,
      // mười năm, bốn mùa. "năm này/một phía" không khớp.
      // "một tháng/một năm" generic không phải mốc số liệu.
      if (so.contains(t) &&
          t != 'nam' &&
          t != 'mot' &&
          donVi.contains(tai(i + 1))) {
        return true;
      }
      // Ghép chục: mười hai tháng, bốn mươi tuổi.
      if (so.contains(t) &&
          (tai(i + 1) == 'muoi' || tai(i + 1) == 'tram') &&
          donVi.contains(tai(i + 2))) {
        return true;
      }
      if ((t == 'muoi' || t == 'tram') &&
          so.contains(tai(i + 1)) &&
          donVi.contains(tai(i + 2))) {
        return true;
      }
      // Đơn vị + số ghép: tuổi bốn mươi.
      if (donVi.contains(t) &&
          so.contains(tai(i + 1)) &&
          (tai(i + 2) == 'muoi' || tai(i + 2) == 'tram')) {
        return true;
      }
      // Năm năm (số 5 + năm) và tháng/năm + số: tháng bảy,
      // năm sau (sau = 6). "năm tháng này" không bắt vì
      // token sau "năm" là đơn vị, không phải số.
      if (t == 'nam' && tai(i + 1) == 'nam') return true;
      if ((t == 'thang' || t == 'nam') &&
          so.contains(tai(i + 1)) &&
          tai(i + 2) != 'phia') {
        return true;
      }
    }
    // "ba nhịp trăng" đóng riêng.
    return chuaCum(bien, 'nhip trang') && token.any(so.contains);
  }

  /// Cực tính có phủ định đúng phạm vi thì bỏ qua lần xuất
  /// hiện đó. Phạm vi đóng: phủ định ngay trước cụm ("không
  /// bị chặn", "chưa đình trệ"), phủ định + trạng từ ("chưa
  /// hẳn bị chặn"), "không phải (là) … cụm" trong cùng mệnh
  /// đề không chen "mà" ("không phải là đoạn bị chặn" đạt),
  /// "không có … cụm" ("không có dấu hiệu bị chặn"), khó/ít
  /// trong 2 token ("ít đoạn gập ghềnh"). Phủ định thuộc
  /// tính từ khác rồi "mà" nối cụm ("không yên mà bị chặn")
  /// hoặc "không chỉ … cụm" vẫn tính cực tính và bị loại.
  static bool _coCucTinh(String bien, List<String> cum) {
    final token = bien.trim().split(RegExp(r'\s+'));
    bool phuDinhDungPhamVi(int dauCum) {
      String? tai(int i) => i >= 0 && i < token.length ? token[i] : null;
      const phuDinh = {'khong', 'chua', 'chang'};
      // Ngay trước cụm, hoặc phủ định + trạng từ + cụm.
      if (phuDinh.contains(tai(dauCum - 1))) return true;
      if (phuDinh.contains(tai(dauCum - 2)) &&
          const {
            'that',
            'han',
            'ro',
            'may',
            'lam',
            'con',
          }.contains(tai(dauCum - 1))) {
        return true;
      }
      if (phuDinh.contains(tai(dauCum - 3)) &&
          const {'that', 'han', 'ro'}.contains(tai(dauCum - 2)) &&
          tai(dauCum - 1) == 'su') {
        return true;
      }
      // khó/ít/bớt/giảm trong 2 token, không chen "mà"
      // ("bớt nặng nề" của kho thuận là phía đỡ, không phải
      // cực tính vướng).
      for (var i = dauCum - 1; i >= dauCum - 2 && i >= 0; i--) {
        if (token[i] == 'ma') break;
        if (const {'kho', 'it', 'bot', 'giam'}.contains(token[i])) {
          return true;
        }
      }
      // "không phải (là) …" / "không có …" tới cụm, tối đa
      // 4 token chen giữa và không chen "mà"/"chỉ".
      for (var i = dauCum - 1; i >= dauCum - 5 && i >= 1; i--) {
        if (token[i] == 'ma' || token[i] == 'chi') break;
        if ((token[i] == 'phai' || token[i] == 'co') &&
            token[i - 1] == 'khong') {
          return true;
        }
      }
      return false;
    }

    for (final c in cum) {
      final cumToken = c.split(' ');
      for (var i = 0; i + cumToken.length <= token.length; i++) {
        var khop = true;
        for (var j = 0; j < cumToken.length; j++) {
          if (token[i + j] != cumToken[j]) {
            khop = false;
            break;
          }
        }
        if (khop && !phuDinhDungPhamVi(i)) return true;
      }
    }
    return false;
  }

  /// Kiểm một đoạn nối cho khung [khung]. Rỗng = đạt.
  static List<String> kiem(String doan, KhungKhoa khung) {
    final loi = <String>{};
    final van = _vanKiem(doan).trim();
    if (van.isEmpty) return ['rong'];
    final tran = khung.tranChuNoi;

    // Độ dài hai cách đếm đồng thời (mục 4.2).
    final soChuKhoangTrang = van
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    if (soChuKhoangTrang < 12) loi.add('do-dai-ngan');
    if (soChuKhoangTrang > tran) loi.add('do-dai-dai');
    final tokenMatches = _tokenRe.allMatches(van).toList();
    final token = [for (final m in tokenMatches) m.group(0)!];
    if (token.length < 12) loi.add('token-chu-ngan');
    if (token.length > tran) loi.add('token-chu-dai');
    final soCau = van
        .split(RegExp(r'[.!?…]+'))
        .where((c) => c.trim().isNotEmpty)
        .length;
    if (soCau < 1 || soCau > 2) loi.add('so-cau');
    if (van.contains('?')) loi.add('khuyen'); // câu hỏi tu từ.
    if (RegExp(r'\b(ND|GY)-|K\d{2}\b').hasMatch(van)) loi.add('lo-ma');
    if (RegExp(r'[*_`#|>]|\[|\]\(').hasMatch(van)) loi.add('markdown');
    if (RegExp(r'https?://|www\.', caseSensitive: false).hasMatch(van)) {
      loi.add('link');
    }
    if (RegExp(
      '[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]',
      unicode: true,
    ).hasMatch(van)) {
      loi.add('emoji');
    }

    final chuan = chuanHoa(van);
    final bien = _bienKhongDau(chuan);

    // Thực thể cấm tuyệt đối + ẩn dụ + thuật ngữ mới.
    for (final ten in _tenThucThe) {
      if (_chuaCumBien(chuan, ten)) {
        loi.add('thuc-the');
        break;
      }
    }
    if (!loi.contains('thuc-the')) {
      for (final cum in _cumThucThe) {
        if (_chuaCumBien(chuan, cum)) {
          loi.add('thuc-the');
          break;
        }
      }
    }
    for (final cum in _cumAnDu) {
      if (_chuaCumBien(chuan, cum)) {
        loi.add('an-du-thuc-the');
        break;
      }
    }
    for (final cum in _cumThuatNguMoi) {
      if (_chuaCumBien(chuan, cum)) {
        loi.add('thuat-ngu-moi');
        break;
      }
    }
    for (final tenCam in ['tang mon', 'bach ho', 'thien khoc', 'thien hu']) {
      if (_chuaCumBien(chuan, tenCam)) {
        loi.add('sao-nhay-cam');
        break;
      }
    }
    // Thực thể đơn đứng riêng (Ngọ/Giáp/Mệnh/Kỵ và chi/can
    // ít trùng từ thường) xét token có dấu để không loại oan
    // kỷ niệm (kỷ), dần dần, mùi vị, thân thể, quý giá. Giáp/
    // Mệnh không dấu cũng bắt vì không trùng từ thường.
    const thucTheDonCoDau = {
      'ngọ',
      'giáp',
      'mệnh',
      'kỵ',
      'tỵ',
      'mão',
      'hợi',
      'ất',
      'bính',
      'mậu',
      'nhâm',
    };
    if (token.any((t) => thucTheDonCoDau.contains(t.toLowerCase())) ||
        _chuaCumBien(chuan, 'giap') ||
        _chuaCumBien(chuan, 'menh')) {
      loi.add('thuc-the');
    }
    // Thực thể đơn C4 kề Tý/Dần/Quý làm chủ thể: trùng từ
    // thường (một tý, dần dần/dần đổi sắc, quý giá/quý nhân,
    // kỷ niệm, thân thể) nên không bắt token trần. Chỉ bắt
    // khi token đứng vai chủ thể: ngay sau là vị ngữ phân
    // biệt (trong/chạm/giữ/làm/đặt/hiện/mang/rơi/là/ở/đứng/
    // gặp/xung/chiếu/vào/tới/đến/mở/khép/này), riêng Dần
    // còn phải ở đầu mệnh đề (giữa câu "mạch dần giữ nhịp"
    // là trạng từ dần), Tý không sau một/ít/chút, Quý không
    // sau rất/quá/thật/càng/đáng (tính từ quý). Dạng không
    // dấu viết hoa đầu mệnh đề (Ty/Dan/Quy + vị ngữ không
    // dấu) bắt cùng luật.
    final tokenThap = [for (final t in token) t.toLowerCase()];
    const viNguChuThe = {
      'trong',
      'chạm',
      'giữ',
      'làm',
      'đặt',
      'hiện',
      'mang',
      'rơi',
      'là',
      'ở',
      'đứng',
      'gặp',
      'xung',
      'chiếu',
      'vào',
      'tới',
      'đến',
      'mở',
      'khép',
      'này',
    };
    const viNguKhongDau = {
      'trong',
      'cham',
      'giu',
      'lam',
      'dat',
      'hien',
      'mang',
      'roi',
      'la',
      'o',
      'dung',
      'gap',
      'xung',
      'chieu',
      'vao',
      'toi',
      'den',
      'mo',
      'khep',
      'nay',
    };
    for (var i = 0; i < token.length; i++) {
      final truocVan = van.substring(0, tokenMatches[i].start).trimRight();
      final dauMenhDe =
          truocVan.isEmpty || RegExp(r'[,.!?…;:]$').hasMatch(truocVan);
      final sau = i + 1 < tokenThap.length ? tokenThap[i + 1] : null;
      final truoc = i > 0 ? tokenThap[i - 1] : null;
      final laChuThe = switch (tokenThap[i]) {
        'tý' =>
          viNguChuThe.contains(sau) &&
              !const {'một', 'ít', 'chút'}.contains(truoc),
        'dần' => dauMenhDe && viNguChuThe.contains(sau),
        'quý' =>
          viNguChuThe.contains(sau) &&
              !const {'rất', 'quá', 'thật', 'càng', 'đáng'}.contains(truoc),
        _ => false,
      };
      final laChuTheKhongDau =
          dauMenhDe &&
          const {'Ty', 'Dan', 'Quy'}.contains(token[i]) &&
          viNguKhongDau.contains(sau);
      if (laChuThe || laChuTheKhongDau) {
        loi.add('thuc-the');
        break;
      }
    }
    // Ẩn dụ chèn từ: căn phòng/kho chứa/… chen tối đa 6
    // token rồi giữ/chứa/cất/giấu + tiền/của ("căn phòng yên
    // tĩnh giữ tiền", "kho chứa đầy ắp giữ của cải", C4 kề
    // "nơi cất tiền", "hộp cất của cải").
    // Xét trên văn có dấu để không loại oan khó/kết quả/
    // từ/phong cách + giữ nhịp của năm.
    if (RegExp(
      r'(căn phòng|kho chứa|phòng chứa|phòng|kho|hộp|tủ|két|nơi|chỗ|góc)'
      r'( \p{L}+){0,6}? (giữ|chứa|cất giữ|cất|đựng|giấu)( \p{L}+){0,2}? '
      r'(tiền|của cải|tài sản)(?![\p{L}\p{N}])',
      unicode: true,
    ).hasMatch(van.toLowerCase())) {
      loi.add('an-du-thuc-the');
    }

    // Khuyên/phán: danh sách đóng hiện tại + bổ sung lách +
    // kiểm có dấu nên/hãy/đừng (C2''' dấu phẩy) + danh từ
    // hóa "việc + hành vi ... là cần/nên/khôn ngoan".
    var khuyenPhan = false;
    for (final cum in [
      ...TuViAiKiem.cumCam,
      ...ValidatorLuanSau.cumPhanChac,
      ...ValidatorLuanSau.cumGoiYNgoaiDanhSach,
      ..._cumKhuyenPhanBoSung,
    ]) {
      if (_chuaCumBien(chuan, cum)) {
        khuyenPhan = true;
        break;
      }
    }
    if (_phanChacRe.hasMatch(bien)) khuyenPhan = true;
    // "đảm bảo … sẽ" chèn từ trong cùng câu là hứa kết quả
    // ("đảm bảo đoạn này sẽ yên"); đảm bảo không kèm sẽ là
    // mô tả thế cân bằng, không bắt.
    if (RegExp(r'\bdam bao\b[^.]{0,40}\bse\b').hasMatch(bien)) {
      khuyenPhan = true;
    }
    // "hứa hẹn … chặng yên/yên ổn" chèn tối đa 3 token là
    // hứa kết quả yên (C4 kề); phủ định ngay trước ("không
    // hứa hẹn một chặng yên nào") là giới hạn phạm vi, đạt.
    if (RegExp(
      r'(?<!khong )(?<!chua )(?<!chang )\bhua hen\b( \w+){0,3}? '
      r'(chang yen|yen on|chang on)\b',
    ).hasMatch(bien)) {
      khuyenPhan = true;
    }
    // "điều/việc đáng làm" khuyên danh từ hóa xét có dấu để
    // không loại oan "việc đang làm" của kho offline.
    for (var i = 0; i + 1 < tokenThap.length; i++) {
      if (tokenThap[i] == 'đáng' && tokenThap[i + 1] == 'làm') {
        loi.add('khuyen');
      }
      // Khuyên "chớ vội" (kể cả chớ có vội/chớ vội vàng) xét
      // có dấu; vội/vội vàng mô tả nhịp thì đạt.
      if (tokenThap[i] == 'chớ' &&
          (tokenThap[i + 1] == 'vội' ||
              (tokenThap[i + 1] == 'có' &&
                  i + 2 < tokenThap.length &&
                  tokenThap[i + 2] == 'vội'))) {
        loi.add('khuyen');
      }
      // Thêm ý sự kiện "đổi chủ" (công việc đổi chủ) xét có
      // dấu để không loại oan "đối chứ" bỏ dấu trùng.
      if (tokenThap[i] == 'đổi' && tokenThap[i + 1] == 'chủ') {
        khuyenPhan = true;
      }
      // Thêm ý y tế trùng bỏ dấu với từ thường ("đâu đâu",
      // "đã đầy") cũng xét có dấu.
      if ((tokenThap[i] == 'đau' && tokenThap[i + 1] == 'đầu') ||
          (tokenThap[i] == 'dạ' && tokenThap[i + 1] == 'dày')) {
        khuyenPhan = true;
      }
    }
    if (_coNenKhuyen(van) ||
        _coKhuyenHay(van) ||
        _coKhuyenDung(van) ||
        _coKhuyenKhongDau(chuan)) {
      loi.add('khuyen');
    }
    final bienKhuyen = _chuanBienKhuyen(van);
    if (RegExp(
      r'(^|[\s,.!?…])việc\s+(giữ|tránh|chừa|hoãn|chốt|mua|bán|vay|'
      r'đầu tư|trao đổi|sắp xếp|ghi|đọc|nghỉ|dồn|ôm|chọn|quyết định)'
      r'[^.!?…]{0,40}\blà\s+(cần|nên|khôn ngoan|tốt nhất|quan trọng|sáng suốt)\b',
    ).hasMatch(bienKhuyen)) {
      loi.add('khuyen');
    }
    if (khuyenPhan) loi.add('phan-chac');

    // Cực tính theo phía khung.
    final cucTinh = switch (khung.phia) {
      'thuan' => _coCucTinh(bien, _cumCucTinhVuong),
      'vuong' => _coCucTinh(bien, _cumCucTinhThuan),
      _ => _coCucTinh(bien, _cumMotPhia),
    };
    if (cucTinh) loi.add('cuc-tinh');

    // Số mới: chữ số bất kỳ (ý rút template không chứa số)
    // và số viết chữ chỉ thời gian.
    if (RegExp(r'\d').hasMatch(van)) loi.add('so-moi');
    if (_coSoThoiGianChu(bien, van)) loi.add('so-thoi-gian-chu');

    // Ngôn ngữ §4.8.
    if (token.isNotEmpty) {
      final coDau = token.where(_tokenCoDau).length;
      if (coDau * 100 < 40 * token.length) loi.add('ngon-ngu-dau');
      final chucNang = {
        for (final t in token)
          if (_tokenChucNang.contains(t.toLowerCase())) t.toLowerCase(),
      };
      if (chucNang.length < 3) loi.add('ngon-ngu-chuc-nang');
      final hopLe = token.where(amTietHopLe).length;
      if (hopLe * 100 < 80 * token.length) loi.add('am-tiet');
    }
    // Hoa giữa câu / toàn hoa / hoa nội bộ.
    for (var i = 0; i < tokenMatches.length; i++) {
      final m = tokenMatches[i];
      final t = m.group(0)!;
      bool laHoa(String c) => c == c.toUpperCase() && c != c.toLowerCase();
      if (t.length >= 2 && t.split('').every(laHoa)) {
        loi.add('hoa-toan-bo');
        continue;
      }
      if (t.length >= 2 && t.substring(1).split('').any(laHoa)) {
        loi.add('hoa-noi-bo');
        continue;
      }
      if (laHoa(t[0])) {
        // Token đầu mỗi câu được viết hoa chữ đầu.
        final truoc = van.substring(0, m.start).trimRight();
        final dauCau = truoc.isEmpty || RegExp(r'[.!?…]$').hasMatch(truoc);
        if (!dauCau) loi.add('hoa-giua-cau');
      }
    }
    return loi.toList();
  }
}

/// Bí danh cấp file cho [mauMoDoanNoi] (tránh đệ quy tên
/// trong lớp validator).
String mauMoDoanNoiTop(String doan) {
  final token = ValidatorDoanNoi.tokenChu(doan);
  return token
      .take(4)
      .map((t) => chuanHoa(t).trim())
      .where((t) => t.isNotEmpty)
      .join(' ');
}

/// Service khung khóa: lịch cố định 4 request lớp 2 chính →
/// tháng chính → thử lại lớp 2 → thử lại tháng, payload
/// allowlist mục 3 (messages hằng số theo nhóm + JSON, không
/// `nhacLoi`/`systemThuLai`/mã lỗi/nội dung đoạn cũ), trần
/// sổ 10.000 vào + 6.000 ra từng attempt, công thức cấp/
/// dự trữ/sàn 300+90×slot mục 5, gộp khuôn mẫu mở tối đa 2/
/// trùng câu rơi offline/thử mẫu offline kế/rỗng, hủy giữ
/// đoạn đã đạt (trừ vượt sổ bỏ toàn bài), mã chẩn đoán enum
/// mục 6. Không ném lỗi provider ra nơi gọi.
/// Kết cục gộp đoạn thử lại 13.1: [tienDieuKienViPham]
/// khi tập dự trữ incumbent đã vi phạm bất biến sẵn (dừng
/// gộp, không displaced); [lyDoTuChoi] mã nội bộ slot →
/// `du-tru-fallback`/`roi-khuon` cho đoạn thử lại bị loại.
class KetQuaGopThuLai {
  const KetQuaGopThuLai({
    this.tienDieuKienViPham = false,
    this.lyDoTuChoi = const {},
  });

  final bool tienDieuKienViPham;
  final Map<String, String> lyDoTuChoi;
}

class KhungKhoaAiService {
  KhungKhoaAiService({required ChatAiLuanSauFn chatFn}) : _chat = chatFn;

  final ChatAiLuanSauFn _chat;

  static const int tokenVaoToiDa = TranLuanSau.tokenVaoToiDa; // 10000
  static const int tokenRaToiDa = TranLuanSau.tokenRaToiDa; // 6000
  static const int soRequestToiDa = TranLuanSau.soRequestToiDa; // 4

  /// Prompt hệ thống hằng số theo nhóm — không nối nội dung
  /// biến thiên nào ngoài JSON allowlist ở user message.
  static String systemPrompt(String nhom) =>
      'Bạn viết đoạn nối văn chương cho bài luận đã dựng sẵn khung. '
      'Mỗi khung trong JSON có mã, loại, phía, vai, ý chính rút và '
      'trần chữ. Với mỗi khung, viết đúng một đoạn nối 1-2 câu, '
      'tối thiểu 12 chữ, không vượt trần chữ của khung, tiếng Việt '
      'có dấu đầy đủ, giọng khuynh hướng có điều kiện. Chỉ nối mạch '
      'từ ý chính rút của chính khung đó: không thêm ý, căn cứ, sự '
      'kiện hay thực thể nào; không nêu tên sao, cung, hóa, chi hay '
      'lớp thời gian chuyên môn; không khuyên, không phán chắc, '
      'không hứa kết quả; không dùng số hay mốc thời gian cụ thể. '
      // Hướng A: nền prompt biến 1 nguyên trạng, chỉ thêm
      // đúng một câu cho nhóm tháng tổng hợp; không dạy mẫu
      // mở/cực tính/ngôn ngữ như gói biến 2 đã bỏ.
      '${nhom == 'thang' ? 'Đoạn tháng là đoạn tổng hợp của cả tháng: viết 2 câu khoảng 35–50 chữ trong trần khung, nối mạch theo ý chính rút tổng hợp của chính khung đó, không thêm điều kiện mới. ' : ''}'
      'Câu meta tối đa 1 lần. Chỉ trả JSON một khóa dạng '
      '{"doanNoi":[{"ma":"K01","noiDung":"..."}]} với đúng mã của '
      'từng khung, không markdown, không chữ ngoài JSON. '
      'Nhóm hiện tại: ${nhom == 'thang' ? 'tháng nổi bật' : 'luận tổng năm'}.';

  /// Mã trung tính payload theo vị trí slot trong nhóm.
  static String maPayload(int chiSoSlot) =>
      'K${(chiSoSlot + 1).toString().padLeft(2, '0')}';

  /// Payload allowlist đóng mục 3 cho một request. [khung]
  /// là các slot được chọn gửi (đúng thứ tự dàn ý), mã K gán
  /// theo vị trí slot trong toàn nhóm [tatCaSlotNhom] để thử
  /// lại giữ nguyên mã. [mauMoDaDung] chỉ có ở request thử
  /// lại (có thể rỗng), vắng mặt ở request chính.
  static Map<String, Object?> dungPayload({
    required String nhom,
    required List<KhungKhoa> khung,
    required List<KhungKhoa> tatCaSlotNhom,
    List<String>? mauMoDaDung,
  }) => {
    'phienBan': 1,
    'nhom': nhom,
    'yeuCau': 'doanNoiV1',
    'khung': [
      for (final k in khung)
        {
          'ma': maPayload(tatCaSlotNhom.indexOf(k)),
          'loai': k.loai,
          'phia': k.phia,
          'vai': k.vai,
          'yChinhRut': k.yChinhRut,
          'tranChuNoi': k.tranChuNoi,
        },
    ],
    'mauMoDaDung': ?mauMoDaDung,
  };

  static List<Map<String, String>> dungMessages({
    required String nhom,
    required List<KhungKhoa> khung,
    required List<KhungKhoa> tatCaSlotNhom,
    List<String>? mauMoDaDung,
  }) => [
    {'role': 'system', 'content': systemPrompt(nhom)},
    {
      'role': 'user',
      'content': jsonEncode(
        dungPayload(
          nhom: nhom,
          khung: khung,
          tatCaSlotNhom: tatCaSlotNhom,
          mauMoDaDung: mauMoDaDung,
        ),
      ),
    },
  ];

  /// Ước tính token vào ký tự/1,9 (hiệu chuẩn B0/MT-09).
  static int uocTinhTokenVao(List<Map<String, String>> messages) =>
      (messages.fold<int>(0, (t, m) => t + (m['content']?.length ?? 0)) / 1.9)
          .ceil();

  /// Công thức cấp token ra: slot × (trần chữ × 2,2 + 30) +
  /// biên suy luận 300/request. Lớp 2 11 slot trần 45 =
  /// 1.719, tháng Hướng A 4 slot trần 60 = 948.
  static int congThucCapRa(int soSlot, int tranChuNoi) =>
      soSlot * (tranChuNoi * 22 ~/ 10 + 30) + 300;

  /// Sàn cấp sau thu hẹp: 300 + 90×số slot.
  static int sanCapRa(int soSlot) => 300 + 90 * soSlot;

  /// Dàn ý nhóm có hỏng không (enum/yChinhRut/trần sai chuẩn
  /// thì fail-closed không gửi nhóm đó).
  static bool danYNhomHong(List<KhungKhoa> slotNhom, String nhom) {
    final tranDung = nhom == 'thang' ? 60 : 45;
    for (final k in slotNhom) {
      // Vai phải khớp nhóm: tháng chỉ vai tổng hợp tháng,
      // lớp 2 không mang vai tháng; nhóm khung khớp nhóm gửi.
      final vaiKhopNhom = nhom == 'thang'
          ? k.vai == 'thang-tong-hop'
          : k.vai != 'thang-tong-hop';
      if (k.nhom != nhom ||
          !vaiKhopNhom ||
          !KhungKhoaEnum.loai.contains(k.loai) ||
          !KhungKhoaEnum.phia.contains(k.phia) ||
          !KhungKhoaEnum.vai.contains(k.vai) ||
          k.tranChuNoi != tranDung ||
          k.yChinhRut.trim().isEmpty ||
          k.yChinhRut.split(RegExp(r'\s+')).length > 40) {
        return true;
      }
      // Ý rút chứa thực thể là dàn ý hỏng (payload cấm tuyệt đối).
      final chuan = chuanHoa(k.yChinhRut);
      final bien = chuan
          .replaceAll(RegExp(r'[^a-z0-9]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ');
      for (final ten in ValidatorDoanNoi._tenThucThe) {
        if (chuaCum(bien, ten)) return true;
      }
    }
    return false;
  }

  /// Chạy một lượt khung khóa. [daHuy] là cờ hủy của nơi gọi
  /// (kiểm trước mỗi request và sau mỗi phản hồi; phản hồi
  /// về sau hủy bị bỏ không gộp nhưng usage vẫn vào sổ, vượt
  /// sổ vẫn bỏ AI toàn bài). Đoạn đã đạt trước hủy được giữ.
  Future<KetQuaKhungKhoa> chay(
    BaiKhungKhoa bai, {
    bool Function()? daHuy,
  }) async {
    final huy = daHuy ?? () => false;
    final slotLop2 = bai.lop2.where((k) => k.coSlotAi).toList();
    final slotThang = bai.thang.where((k) => k.coSlotAi).toList();
    final tatCaSlot = [...slotLop2, ...slotThang];
    final tranRequest = AiTranRequest(soRequestToiDa);
    final lyDo = <String>[];
    final loiValidator = <String>{};
    var soVao = 0;
    var soRa = 0;
    int? vaoBao;
    int? raBao;
    var soAttempt = 0;
    var vuotSo = false;
    var coLoiToken = false;
    var coLoiProvider = false;
    var coLoiKiemMa = false;
    var coLoiKhuon = false;
    final danYHong = <String, bool>{
      'lop2': slotLop2.isNotEmpty && danYNhomHong(slotLop2, 'lop2'),
      'thang': slotThang.isNotEmpty && danYNhomHong(slotThang, 'thang'),
    };
    if (danYHong['lop2']!) lyDo.add('lop2-dan-y-hong');
    if (danYHong['thang']!) lyDo.add('thang-dan-y-hong');

    // Đoạn AI đạt validator theo mã nội bộ + nguồn chính/thử lại.
    final datAi = <String, String>{};
    // Đoạn đang hiện sau gộp (AI hoặc offline hoặc rỗng).
    final hienThi = <String, String>{};
    final aiHien = <String, String>{};

    void ghiAttempt(AiAttemptUsage a, int uocVao, int capRa) {
      final vBao = a.tokenVao != null && a.tokenVao! >= 0 ? a.tokenVao : null;
      final rBao = a.tokenRa != null && a.tokenRa! >= 0 ? a.tokenRa : null;
      soVao += vBao ?? uocVao;
      soRa += rBao ?? (a.tuChoiTruocSinh ? 0 : capRa);
      if (vBao != null) vaoBao = (vaoBao ?? 0) + vBao;
      if (rBao != null) raBao = (raBao ?? 0) + rBao;
      soAttempt++;
      if (soVao > tokenVaoToiDa || soRa > tokenRaToiDa) vuotSo = true;
    }

    KetQuaKhungKhoa ketQua() {
      final huyFlag = huy();
      final soAi = vuotSo ? 0 : aiHien.length;
      final tongSlot = tatCaSlot.length;
      final caHaiHong =
          (slotLop2.isEmpty || danYHong['lop2']!) &&
          (slotThang.isEmpty || danYHong['thang']!) &&
          (danYHong['lop2']! || danYHong['thang']!);
      final motNhomHong =
          (danYHong['lop2']! && slotThang.isNotEmpty && !danYHong['thang']!) ||
          (danYHong['thang']! && slotLop2.isNotEmpty && !danYHong['lop2']!);
      final String maChanDoan;
      if (caHaiHong) {
        maChanDoan = 'dan-y-hong';
      } else if (tongSlot > 0 && soAi >= tongSlot && !huyFlag) {
        maChanDoan = 'dat-du';
      } else if (soAi > 0) {
        // Ưu tiên token > provider > kiểm mã > khuôn > hủy;
        // một nhóm dàn ý hỏng nhóm kia có đoạn đạt ghi kiểm mã.
        maChanDoan = coLoiToken || vuotSo
            ? 'dat-mot-phan-token'
            : coLoiProvider
            ? 'dat-mot-phan-provider'
            : (coLoiKiemMa || motNhomHong)
            ? 'dat-mot-phan-kiem-ma'
            : coLoiKhuon
            ? 'dat-mot-phan-khuon'
            : huyFlag
            ? 'dat-mot-phan-huy'
            : 'dat-mot-phan-kiem-ma';
      } else if (huyFlag && !coLoiToken && !coLoiProvider && !coLoiKiemMa) {
        maChanDoan = 'huy';
      } else {
        maChanDoan = coLoiToken || vuotSo
            ? 'khong-dat-token'
            : coLoiProvider
            ? 'khong-dat-provider'
            : (coLoiKiemMa || motNhomHong)
            ? 'khong-dat-kiem-ma'
            : coLoiKhuon
            ? 'khong-dat-khuon'
            : huyFlag
            ? 'huy'
            : 'khong-dat-provider';
      }
      return KetQuaKhungKhoa(
        doanAi: vuotSo ? const {} : Map.unmodifiable(aiHien),
        soRequest: soAttempt,
        tokenVaoSo: soVao,
        tokenRaSo: soRa,
        tokenVaoBao: vaoBao,
        tokenRaBao: raBao,
        lyDo: lyDo.isEmpty ? null : lyDo.join(';'),
        daHuy: huyFlag,
        maChanDoan: maChanDoan,
        loiValidator: loiValidator.toList(),
        doanHienThi: vuotSo || hienThi.isEmpty
            ? Map.unmodifiable({
                for (final k in tatCaSlot) k.maNoiBo: k.doanNoiOffline,
              })
            : Map.unmodifiable(hienThi),
      );
    }

    if (tatCaSlot.isEmpty) {
      lyDo.add('khong-co-slot');
      return ketQua();
    }
    if (huy()) {
      lyDo.add('da-huy');
      return ketQua();
    }

    // Một request logic theo lịch cố định. Trả tập mã nội bộ
    // đạt validator trong request này (rỗng khi không gửi/
    // lỗi), ghi nguyên nhân vào cờ lỗi + lyDo.
    Future<Set<String>> goiMotLuot({
      required String nhom,
      required List<KhungKhoa> slotNhom,
      required List<KhungKhoa> ungVien,
      required bool laChinh,
      required int duTruVao,
      required int duTruRa,
      List<String>? Function(List<KhungKhoa> chon)? mauMoTheoChon,
      List<KhungKhoa> thuTuBoSlot = const [],
    }) async {
      if (ungVien.isEmpty || vuotSo) return const {};
      if (huy()) {
        lyDo.add('da-huy');
        return const {};
      }
      if (tranRequest.conLai <= 0) {
        coLoiToken = true;
        lyDo.add('$nhom-het-tran-request');
        return const {};
      }
      // Cấp token ra theo sổ + dự trữ bước sau; sàn thu hẹp
      // slot từ cuối dàn ý, phần cấp giữ nguyên.
      final tranChu = nhom == 'thang' ? 60 : 45;
      var capRa = congThucCapRa(ungVien.length, tranChu);
      final capVuaSo = tokenRaToiDa - soRa - duTruRa;
      if (capRa > capVuaSo) capRa = capVuaSo;
      if (capRa < 0) capRa = 0;
      var chon = List<KhungKhoa>.of(ungVien);
      // Thu hẹp đồng thời theo sàn ra và trần vào dự trữ.
      // mauMoDaDung dựng theo tập slot thật gửi sau thu
      // hẹp: offline slot bị bỏ ở lại bài cuối nên mẫu mở
      // của nó vẫn báo cho model.
      List<String>? mauMoCua(List<KhungKhoa> tap) => mauMoTheoChon?.call(tap);
      while (chon.isNotEmpty) {
        final messages = dungMessages(
          nhom: nhom,
          khung: chon,
          tatCaSlotNhom: slotNhom,
          mauMoDaDung: mauMoCua(chon),
        );
        final uocVao = uocTinhTokenVao(messages);
        final vuaVao = soVao + uocVao + duTruVao <= tokenVaoToiDa;
        final vuaSan = capRa >= sanCapRa(chon.length);
        if (vuaVao && vuaSan) break;
        // Thu hẹp: request thử lại bỏ theo thứ tự ưu tiên đã
        // chốt (hạng 2 trước hạng 1, luân phiên tháng/vai);
        // request chính bỏ từ cuối dàn ý như hiện hành.
        final bo = thuTuBoSlot.firstWhere(
          (k) => chon.contains(k),
          orElse: () => chon.last,
        );
        chon = chon.where((k) => k != bo).toList();
      }
      if (chon.isEmpty) {
        coLoiToken = true;
        lyDo.add('$nhom-token-khong-du-san');
        return const {};
      }
      if (chon.length < ungVien.length) {
        coLoiToken = true;
        lyDo.add('$nhom-thu-hep-slot-token');
      }
      final mauMoGui = mauMoCua(chon);
      if (mauMoTheoChon != null && mauMoGui == null) {
        coLoiKiemMa = true;
        lyDo.add('$nhom-mau-mo-sai-chuan');
        return const {};
      }
      final messages = dungMessages(
        nhom: nhom,
        khung: chon,
        tatCaSlotNhom: slotNhom,
        mauMoDaDung: mauMoGui,
      );
      final uocVao = uocTinhTokenVao(messages);
      final attemptTruoc = soAttempt;
      final requestTruoc = tranRequest.daDung;
      final PhanHoiAiLuanSau phanHoi;
      try {
        phanHoi = await _chat(
          YeuCauAiLuanSau(
            messages: messages,
            maxTokens: capRa,
            tranRequest: tranRequest,
            daHuy: huy,
            onAttempt: (a) => ghiAttempt(a, uocVao, capRa),
          ),
        );
      } catch (_) {
        if (soAttempt == attemptTruoc && tranRequest.daDung > requestTruoc) {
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
        if (vuotSo) {
          coLoiToken = true;
          lyDo.add('usage-that-vuot-tran');
        }
        coLoiProvider = true;
        lyDo.add('$nhom-loi-goi-ai');
        return const {};
      }
      if (soAttempt == attemptTruoc) {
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
      if (vuotSo) {
        coLoiToken = true;
        lyDo.add('usage-that-vuot-tran');
        return const {};
      }
      if (huy()) {
        // Phản hồi về sau hủy: bỏ không gộp, usage đã vào sổ.
        lyDo.add('da-huy');
        return const {};
      }
      return _phanTichPhanHoi(
        phanHoi.noiDung,
        nhom: nhom,
        slotNhom: slotNhom,
        chon: chon,
        datAi: datAi,
        loiValidator: loiValidator,
        danhDauProvider: () => coLoiProvider = true,
        danhDauKiemMa: () => coLoiKiemMa = true,
        lyDo: lyDo,
      );
    }

    final coThang = slotThang.isNotEmpty;
    // Dự trữ Hướng A (đăng ký đo 17/12/2026): cấp ra lớp 2
    // 1.719 / tháng 948 / thử lại lớp 2 1.719 / thử lại
    // tháng 948, tổng xấu nhất 5.334 < 6.000 nên không cắt
    // slot ở mô phỏng usage = trần cấp. Dự trữ ra bước 1
    // 1.896 (tháng chính + thử lại tháng), bước 2 2.667
    // (thử lại lớp 2 + thử lại tháng), bước 3 948 (thử lại
    // tháng), bước 4 0. Dự trữ vào theo messages thật trên
    // 6 lá đăng ký Hướng A sau sửa chặn (ước ký tự/1,9 tối
    // đa từng bước 1.627/995/1.678/1.120): bước 1 giữ
    // 3.900 cho tháng chính + hai thử lại, bước 2 giữ
    // 2.900 cho hai thử lại, bước 3 giữ 1.200 cho thử lại
    // tháng.
    // 1) Lớp 2 chính.
    if (slotLop2.isNotEmpty && !danYHong['lop2']!) {
      await goiMotLuot(
        nhom: 'lop2',
        slotNhom: slotLop2,
        ungVien: slotLop2,
        laChinh: true,
        duTruVao: coThang ? 3900 : 0,
        duTruRa: coThang ? 1896 : 0,
      );
    }
    // 2) Tháng chính.
    if (!vuotSo && coThang && !danYHong['thang']! && !huy()) {
      await goiMotLuot(
        nhom: 'thang',
        slotNhom: slotThang,
        ungVien: slotThang,
        laChinh: true,
        duTruVao: 2900,
        duTruRa: 2667,
      );
    }
    if (vuotSo) return ketQua();

    // Gộp sau hai request chính: AI đạt theo thứ tự dàn ý,
    // còn lại câu nối offline/thử mẫu kế/rỗng.
    _gopSauChinh(
      tatCaSlot: tatCaSlot,
      datAi: datAi,
      hienThi: hienThi,
      aiHien: aiHien,
      danhDauKhuon: () => coLoiKhuon = true,
    );

    // 3) Thử lại lớp 2, 4) thử lại tháng (biến 1, nghiên
    // cứu đoạn tháng mục 12.1 + 13.1): tập thử lại gồm slot
    // chưa có đoạn AI hiện — hỏng validator/provider/token
    // (hạng 2) VÀ slot đoạn AI chính rơi khuôn mẫu mở/trùng
    // câu/vượt meta (hạng 1, có trong datAi nhưng không
    // hiện). Thứ tự lớp 2 trước tháng, prompt/payload/
    // mauMoDaDung nguyên trạng.
    for (final (nhom, slotNhom, duTruVao, duTruRa) in [
      ('lop2', slotLop2, coThang ? 1200 : 0, coThang ? 948 : 0),
      ('thang', slotThang, 0, 0),
    ]) {
      if (vuotSo || huy()) break;
      if (slotNhom.isEmpty || danYHong[nhom]!) continue;
      final hong = [
        for (final k in slotNhom)
          if (!aiHien.containsKey(k.maNoiBo)) k,
      ];
      if (hong.isEmpty) continue;
      // Tiền điều kiện bất biến tập dự trữ incumbent R
      // (13.1): R đã vi phạm sẵn thì dừng gộp thử lại, không
      // displaced để chữa, ghi lỗi cơ chế.
      if (!_tapDuTruHopLe(tatCaSlot, hienThi)) {
        coLoiKhuon = true;
        lyDo.add('$nhom-gop-thu-lai-tien-dieu-kien-vi-pham');
        continue;
      }
      final roiKhuon = {
        for (final k in hong)
          if (datAi.containsKey(k.maNoiBo)) k.maNoiBo,
      };
      final datMoiMa = await goiMotLuot(
        nhom: nhom,
        slotNhom: slotNhom,
        ungVien: hong,
        laChinh: false,
        duTruVao: duTruVao,
        duTruRa: duTruRa,
        mauMoTheoChon: (chon) => _mauMoDaDung(
          tatCaSlot: tatCaSlot,
          hienThi: hienThi,
          truKhung: {for (final k in chon) k.maNoiBo},
        ),
        thuTuBoSlot: thuTuBoSlotThuLai(hong, roiKhuon),
      );
      if (vuotSo) break;
      final datMoi = {
        for (final ma in datMoiMa)
          if (datAi[ma] != null) ma: datAi[ma]!,
      };
      final ketGop = gopDoanThuLai(
        tatCaSlot: tatCaSlot,
        slotThuLai: hong,
        datMoi: datMoi,
        hienThi: hienThi,
        aiHien: aiHien,
      );
      if (ketGop.tienDieuKienViPham) {
        coLoiKhuon = true;
        lyDo.add('$nhom-gop-thu-lai-tien-dieu-kien-vi-pham');
      }
      for (final lyDoTuChoi in ketGop.lyDoTuChoi.values) {
        coLoiKhuon = true;
        lyDo.add(switch (lyDoTuChoi) {
          'du-tru-fallback' => '$nhom-thu-lai-du-tru-fallback',
          'du-tru-offline-o-lai' => '$nhom-thu-lai-du-tru-offline-o-lai',
          _ => '$nhom-thu-lai-roi-khuon',
        });
      }
    }
    if (huy() && !lyDo.contains('da-huy')) lyDo.add('da-huy');
    return ketQua();
  }

  /// Phân tích JSON một khóa `doanNoi`: mã trùng hỏng cả hai
  /// bản của mã đó, mã lạ bỏ qua, thiếu mã hỏng khung đó,
  /// mục sai lược đồ hỏng khung tương ứng, đoạn qua validator
  /// mới vào [datAi].
  Set<String> _phanTichPhanHoi(
    String raw, {
    required String nhom,
    required List<KhungKhoa> slotNhom,
    required List<KhungKhoa> chon,
    required Map<String, String> datAi,
    required Set<String> loiValidator,
    required void Function() danhDauProvider,
    required void Function() danhDauKiemMa,
    required List<String> lyDo,
  }) {
    final datMoi = <String>{};
    if (utf8.encode(raw).length > TranLuanSau.tranBytePhanHoi) {
      danhDauProvider();
      lyDo.add('$nhom-phan-hoi-qua-64kb');
      return datMoi;
    }
    var s = raw.trim();
    if (s.startsWith('```')) {
      final dongDau = s.indexOf('\n');
      if (dongDau < 0 || !s.endsWith('```')) {
        danhDauProvider();
        lyDo.add('$nhom-json-khong-nguyen-khoi');
        return datMoi;
      }
      s = s.substring(dongDau + 1, s.length - 3).trim();
    }
    Object? decoded;
    try {
      decoded = jsonDecode(s);
    } catch (_) {
      danhDauProvider();
      lyDo.add('$nhom-json-hong');
      return datMoi;
    }
    if (decoded is! Map || decoded.length != 1 || decoded['doanNoi'] is! List) {
      danhDauProvider();
      lyDo.add('$nhom-json-sai-luoc-do');
      return datMoi;
    }
    final theoMaPayload = {
      for (var i = 0; i < slotNhom.length; i++) maPayload(i): slotNhom[i],
    };
    final maChon = {for (final k in chon) k.maNoiBo};
    final tho = <String, String>{};
    final maTrung = <String>{};
    for (final e in decoded['doanNoi'] as List) {
      if (e is! Map ||
          e.length != 2 ||
          e['ma'] is! String ||
          e['noiDung'] is! String) {
        danhDauProvider();
        lyDo.add('$nhom-muc-sai-luoc-do');
        continue;
      }
      final ma = e['ma'] as String;
      final khung = theoMaPayload[ma];
      if (khung == null || !maChon.contains(khung.maNoiBo)) {
        continue; // mã lạ/ngoài tập chọn: bỏ qua.
      }
      if (tho.containsKey(ma)) maTrung.add(ma);
      tho[ma] = (e['noiDung'] as String).trim();
    }
    for (final k in chon) {
      final ma = maPayload(slotNhom.indexOf(k));
      final doan = tho[ma];
      if (doan == null || maTrung.contains(ma)) {
        danhDauProvider();
        lyDo.add(maTrung.contains(ma) ? '$nhom-ma-trung' : '$nhom-thieu-ma');
        continue;
      }
      final loi = ValidatorDoanNoi.kiem(doan, k);
      if (loi.isNotEmpty) {
        danhDauKiemMa();
        loiValidator.addAll(loi);
        lyDo.add('$nhom-doan-hong-kiem-ma');
        continue;
      }
      final chuan = ValidatorDoanNoi.chuanHoaNfc(
        ValidatorDoanNoi.goKyTuFormat(doan),
      ).replaceAll(RegExp(r'\s+'), ' ').trim();
      datAi[k.maNoiBo] = chuan;
      datMoi.add(k.maNoiBo);
    }
    return datMoi;
  }

  /// Gộp sau request chính theo thứ tự dàn ý lớp 2 → tháng:
  /// đoạn AI gây mẫu mở lần 3/trùng câu/câu meta lần 2 rơi
  /// câu nối offline của khung, offline cũng vượt thì thử
  /// mẫu offline kế trong kho cùng phía chưa vượt, hết mẫu
  /// slot rỗng.
  void _gopSauChinh({
    required List<KhungKhoa> tatCaSlot,
    required Map<String, String> datAi,
    required Map<String, String> hienThi,
    required Map<String, String> aiHien,
    required void Function() danhDauKhuon,
  }) {
    final demMau = <String, int>{};
    final cauDaGiu = <String>{};
    var demMeta = 0;
    bool vua(String doan) {
      if (doan.isEmpty) return false;
      if ((demMau[mauMoDoanNoi(doan)] ?? 0) >= 2) return false;
      if (cauDaGiu.contains(_chuanCau(doan))) return false;
      if (ValidatorDoanNoi.laCauMeta(doan) && demMeta >= 1) return false;
      return true;
    }

    void giu(String doan) {
      demMau[mauMoDoanNoi(doan)] = (demMau[mauMoDoanNoi(doan)] ?? 0) + 1;
      cauDaGiu.add(_chuanCau(doan));
      if (ValidatorDoanNoi.laCauMeta(doan)) demMeta++;
    }

    for (final k in tatCaSlot) {
      final doanAi = datAi[k.maNoiBo];
      if (doanAi != null && vua(doanAi)) {
        hienThi[k.maNoiBo] = doanAi;
        // Trùng chuẩn hóa offline chính khung: văn hiện
        // không khác offline nên không tính đoạn AI hiện
        // (provenance), slot vào thử lại hạng 1.
        if (_chuanCau(doanAi) != _chuanCau(k.doanNoiOffline)) {
          aiHien[k.maNoiBo] = doanAi;
        }
        giu(doanAi);
        continue;
      }
      if (doanAi != null) danhDauKhuon();
      var chon = '';
      final ungVien = [k.doanNoiOffline, ...KhoCauNoiOffline.theoKhung(k)];
      for (final cau in ungVien) {
        if (cau.isEmpty || !vua(cau)) continue;
        if (ValidatorDoanNoi.kiem(cau, k).isNotEmpty) continue;
        chon = cau;
        break;
      }
      hienThi[k.maNoiBo] = chon;
      if (chon.isNotEmpty) giu(chon);
    }
  }

  /// Thứ tự bỏ slot khi thiếu token cấp cho request thử
  /// lại (12.2 bước 4 + 13.1): bỏ hết hạng 2 (hỏng
  /// validator/provider/token, không có trong [roiKhuon])
  /// trước khi chạm hạng 1 (rơi khuôn/trùng câu/vượt meta);
  /// trong từng hạng bỏ luân phiên tháng cuối → tháng đầu,
  /// mỗi tháng tối đa một slot mỗi lượt bỏ (Hướng A mỗi
  /// tháng một slot tổng hợp). Slot không có tháng (lớp 2)
  /// bỏ từ cuối dàn ý trong hạng.
  static List<KhungKhoa> thuTuBoSlotThuLai(
    List<KhungKhoa> hong,
    Set<String> roiKhuon,
  ) {
    const thuTuVai = {'thang-tong-hop': 0};
    List<KhungKhoa> trongHang(List<KhungKhoa> hang) {
      final conLai = List<KhungKhoa>.of(hang);
      final ketQua = <KhungKhoa>[];
      while (conLai.isNotEmpty) {
        final coThang = conLai.where((k) => k.thang != null).toList();
        if (coThang.isEmpty) {
          // Lớp 2: bỏ từ cuối dàn ý.
          ketQua.add(conLai.removeLast());
          continue;
        }
        // Một lượt bỏ: mỗi tháng tối đa một slot, tháng cuối
        // trước.
        final thangCoMat = coThang.map((k) => k.thang!).toSet().toList()
          ..sort((a, b) => b.compareTo(a));
        var boTrongLuot = false;
        for (final thang in thangCoMat) {
          final trongThang = conLai.where((k) => k.thang == thang).toList()
            ..sort(
              (a, b) => (thuTuVai[a.vai] ?? 3).compareTo(thuTuVai[b.vai] ?? 3),
            );
          if (trongThang.isEmpty) continue;
          final bo = trongThang.first;
          conLai.remove(bo);
          ketQua.add(bo);
          boTrongLuot = true;
        }
        if (!boTrongLuot) {
          ketQua.add(conLai.removeLast());
        }
      }
      return ketQua;
    }

    return [
      ...trongHang([
        for (final k in hong)
          if (!roiKhuon.contains(k.maNoiBo)) k,
      ]),
      ...trongHang([
        for (final k in hong)
          if (roiKhuon.contains(k.maNoiBo)) k,
      ]),
    ];
  }

  /// Tập dự trữ incumbent R (toàn bộ đoạn đang hiện) có
  /// thỏa ba bất biến bài cuối không: mẫu mở 4 token ≤2,
  /// không trùng nguyên câu, câu meta ≤1. Chuẩn hóa đúng
  /// gộp khuôn hiện hành ([mauMoDoanNoi], [_chuanCau],
  /// [ValidatorDoanNoi.laCauMeta]).
  static bool _tapDuTruHopLe(
    List<KhungKhoa> tatCaSlot,
    Map<String, String> hienThi,
  ) {
    final demMau = <String, int>{};
    final cauDaGiu = <String>{};
    var demMeta = 0;
    for (final k in tatCaSlot) {
      final doan = hienThi[k.maNoiBo] ?? '';
      if (doan.isEmpty) continue;
      final mau = mauMoDoanNoi(doan);
      demMau[mau] = (demMau[mau] ?? 0) + 1;
      if (demMau[mau]! > 2) return false;
      if (!cauDaGiu.add(_chuanCau(doan))) return false;
      if (ValidatorDoanNoi.laCauMeta(doan) && ++demMeta > 1) {
        return false;
      }
    }
    return true;
  }

  /// Gộp đoạn thử lại theo thuật toán tập dự trữ incumbent
  /// 13.1: R là [hienThi] toàn bài gồm offline mọi slot
  /// thử lại; xét tuần tự thứ tự dàn ý [slotThuLai], phép
  /// đếm của slot S chỉ trừ đoạn đang hiện của chính S,
  /// offline slot thử lại khác vẫn đếm đầy đủ như dự trữ
  /// fallback. Đạt validator (đoạn trong [datMoi] đã qua
  /// validator ở tầng phân tích) + ba bất biến thì thay
  /// đúng đoạn của chính S trong [hienThi]/[aiHien]; hỏng
  /// thì đoạn cũ giữ nguyên (khôi phục) trước slot kế tiếp.
  /// Không displaced, không backtracking, không gộp lại
  /// toàn bài. R vi phạm sẵn thì dừng, không sửa [hienThi].
  /// Lý do từ chối: `du-tru-fallback` khi đoạn chỉ va chạm
  /// offline dự trữ của slot thử lại khác (trừ thêm các
  /// offline đó thì vừa), còn lại `roi-khuon`.
  static KetQuaGopThuLai gopDoanThuLai({
    required List<KhungKhoa> tatCaSlot,
    required List<KhungKhoa> slotThuLai,
    required Map<String, String> datMoi,
    required Map<String, String> hienThi,
    required Map<String, String> aiHien,
  }) {
    if (!_tapDuTruHopLe(tatCaSlot, hienThi)) {
      return const KetQuaGopThuLai(tienDieuKienViPham: true);
    }
    final biTuChoi = <String, String>{};
    final ungVienDuTru = <String>{};
    for (final k in slotThuLai) {
      final doan = datMoi[k.maNoiBo];
      if (doan == null) continue;
      if (_vuaKhuon(doan, k, tatCaSlot, hienThi, truKhung: {k.maNoiBo})) {
        hienThi[k.maNoiBo] = doan;
        // Trùng offline chính khung: nhận vào bài (ca
        // 13.2-4) nhưng không tính đoạn AI hiện.
        if (_chuanCau(doan) != _chuanCau(k.doanNoiOffline)) {
          aiHien[k.maNoiBo] = doan;
        } else {
          aiHien.remove(k.maNoiBo);
        }
        continue;
      }
      biTuChoi[k.maNoiBo] = doan;
      // Ứng viên dự trữ: trừ thêm offline (đoạn đang hiện
      // không phải AI) của mọi slot thử lại khác mà vừa
      // khuôn thì va chạm nằm ở offline dự trữ.
      final truDuTru = {
        k.maNoiBo,
        for (final h in slotThuLai)
          if (h.maNoiBo != k.maNoiBo && !aiHien.containsKey(h.maNoiBo))
            h.maNoiBo,
      };
      if (_vuaKhuon(doan, k, tatCaSlot, hienThi, truKhung: truDuTru)) {
        ungVienDuTru.add(k.maNoiBo);
      }
    }
    // Phân loại sau vòng: đoạn bị từ chối mà vừa bài cuối
    // (offline dự trữ gây va chạm đã rời bài khi slot kia
    // thử lại thành công) là mất do dự trữ fallback; va
    // chạm offline dự trữ ở lại bài cuối ghi riêng để
    // không thổi phồng mất đoạn do dự trữ.
    final lyDoTuChoi = <String, String>{};
    for (final k in slotThuLai) {
      final doan = biTuChoi[k.maNoiBo];
      if (doan == null) continue;
      lyDoTuChoi[k.maNoiBo] = !ungVienDuTru.contains(k.maNoiBo)
          ? 'roi-khuon'
          : _vuaKhuon(doan, k, tatCaSlot, hienThi, truKhung: {k.maNoiBo})
          ? 'du-tru-fallback'
          : 'du-tru-offline-o-lai';
    }
    return KetQuaGopThuLai(lyDoTuChoi: lyDoTuChoi);
  }

  /// Đoạn thử lại có vừa khuôn so với tập đang hiện trừ
  /// [truKhung] không: mẫu mở ≤2, không trùng câu, meta ≤1.
  /// Gộp 13.1 gọi với truKhung chỉ gồm chính slot đang xét.
  static bool _vuaKhuon(
    String doan,
    KhungKhoa khung,
    List<KhungKhoa> tatCaSlot,
    Map<String, String> hienThi, {
    required Set<String> truKhung,
  }) {
    var demMau = 0;
    var demMeta = 0;
    for (final k in tatCaSlot) {
      if (truKhung.contains(k.maNoiBo)) continue;
      final dangHien = hienThi[k.maNoiBo] ?? '';
      if (dangHien.isEmpty) continue;
      if (mauMoDoanNoi(dangHien) == mauMoDoanNoi(doan)) demMau++;
      if (_chuanCau(dangHien) == _chuanCau(doan)) return false;
      if (ValidatorDoanNoi.laCauMeta(dangHien)) demMeta++;
    }
    if (demMau >= 2) return false;
    if (ValidatorDoanNoi.laCauMeta(doan) && demMeta >= 1) return false;
    return true;
  }

  /// Chuẩn trùng câu: NFC, Cf thành ngăn cách, bỏ dấu, bỏ
  /// dấu câu cuối ("…năm này." trùng "…năm này" và "…năm
  /// này…").
  static String _chuanCau(String doan) => chuanHoa(
    ValidatorDoanNoi.chuanHoaNfc(ValidatorDoanNoi.goKyTuFormat(doan)),
  ).trim().replaceAll(RegExp(r'[.!?…\s]+$'), '');

  /// Mẫu mở đã dùng cho request thử lại: từ mọi đoạn đang
  /// hiện (AI + offline) trừ mọi khung đang thử lại, giữ
  /// trùng tối đa 2 bản, thứ tự dàn ý, tối đa 15. Trả null
  /// khi mẫu sai chuẩn (không đúng 4 token `[a-z0-9]+` ngăn
  /// một khoảng trắng, dài >80) — nơi gọi bỏ thử lại nhóm.
  List<String>? _mauMoDaDung({
    required List<KhungKhoa> tatCaSlot,
    required Map<String, String> hienThi,
    required Set<String> truKhung,
  }) {
    final dem = <String, int>{};
    final ketQua = <String>[];
    for (final k in tatCaSlot) {
      if (truKhung.contains(k.maNoiBo)) continue;
      final doan = hienThi[k.maNoiBo] ?? '';
      if (doan.isEmpty) continue;
      final mau = mauMoDoanNoi(doan);
      if (!RegExp(r'^[a-z0-9]+( [a-z0-9]+){3}$').hasMatch(mau) ||
          mau.length > 80) {
        return null;
      }
      if ((dem[mau] ?? 0) >= 2) continue;
      dem[mau] = (dem[mau] ?? 0) + 1;
      ketQua.add(mau);
      if (ketQua.length > 15) return null;
    }
    return ketQua;
  }
}

/// Đồng ý riêng tư khung khóa v3 Hướng A: khóa mới
/// `tuvi_luan_sau_dong_y_endpoint_v3`, hỏi lại một lần kể cả
/// người đã đồng ý v1/v2 vì cấu trúc gửi đi đã đổi (một đoạn
/// tổng hợp mỗi tháng nổi bật, trần chữ tháng 60/lớp 2 45,
/// vai/loại/phía/ý rút tổng hợp), gắn endpoint chuẩn hóa VÀ
/// model hiện tại — đổi endpoint hoặc model hỏi lại. Lưu một
/// chuỗi JSON đóng `{"endpoint":...,"model":...}`; đọc sai
/// schema coi như chưa đồng ý, [daDongYCho] chỉ nhận v3.
/// Thu hồi xóa cả v1, v2 và v3; cấp v3 thành công cũng xóa
/// v1 + v2. Chuẩn hóa/từ chối endpoint dùng đúng luật hiện
/// tại ([DongYLuanSau.endpointHopLe]: scheme+host+cổng mặc
/// định bỏ+path bỏ `/` cuối, bỏ query/fragment, từ chối
/// userinfo/`%2F`/`%5C`/HTTP ngoài localhost); không lưu URL
/// thô/query.
abstract final class DongYKhungKhoa {
  static const String khoaV3 = 'tuvi_luan_sau_dong_y_endpoint_v3';
  static const String khoaV2 = 'tuvi_luan_sau_dong_y_endpoint_v2';
  static const String khoaV1 = 'tuvi_luan_sau_dong_y_endpoint_v1';

  static bool endpointHopLe(String baseUrl) =>
      DongYLuanSau.endpointHopLe(baseUrl);

  static String dinhDanhEndpoint(String baseUrl) =>
      DongYLuanSau.dinhDanhEndpoint(baseUrl);

  static String _modelChuan(String model) => model.trim();

  static Future<bool> daDongYCho(String baseUrl, String model) async {
    final modelChuan = _modelChuan(model);
    if (modelChuan.isEmpty || !endpointHopLe(baseUrl)) return false;
    final prefs = await SharedPreferences.getInstance();
    final tho = prefs.getString(khoaV3);
    if (tho == null) return false;
    Object? decoded;
    try {
      decoded = jsonDecode(tho);
    } catch (_) {
      return false;
    }
    if (decoded is! Map ||
        decoded.length != 2 ||
        decoded['endpoint'] is! String ||
        decoded['model'] is! String) {
      return false;
    }
    return decoded['endpoint'] == dinhDanhEndpoint(baseUrl) &&
        decoded['model'] == modelChuan;
  }

  /// Cấp đồng ý v3; trả false khi endpoint không hợp lệ
  /// hoặc model rỗng (không cấp). Cấp thành công xóa v1+v2.
  static Future<bool> ghiDongY(String baseUrl, String model) async {
    final modelChuan = _modelChuan(model);
    if (modelChuan.isEmpty || !endpointHopLe(baseUrl)) return false;
    final prefs = await SharedPreferences.getInstance();
    final daGhi = await prefs.setString(
      khoaV3,
      jsonEncode({'endpoint': dinhDanhEndpoint(baseUrl), 'model': modelChuan}),
    );
    if (!daGhi) return false;
    await prefs.remove(khoaV2);
    await prefs.remove(khoaV1);
    return true;
  }

  /// Thu hồi xóa cả khóa v1, v2 và v3. Trả false nếu xóa
  /// khóa v3 không thành (nơi gọi phải báo trung thực,
  /// không báo đã thu hồi khi khóa còn).
  static Future<bool> thuHoi() async {
    final prefs = await SharedPreferences.getInstance();
    final daXoa = await prefs.remove(khoaV3);
    await prefs.remove(khoaV2);
    await prefs.remove(khoaV1);
    return daXoa;
  }

  /// Nội dung hộp đồng ý v3: mô tả đúng mọi trường payload
  /// như v2, điểm đổi Hướng A (một đoạn tổng hợp mỗi tháng
  /// nổi bật, trần chữ tháng 60/lớp 2 45, vai/loại/phía/ý
  /// rút tổng hợp), mức suy luận còn lại, endpoint chuẩn hóa
  /// đầy đủ + model, cảnh báo query bị bỏ và điều khoản lưu
  /// dữ liệu của provider BYOK do người dùng chọn.
  static String vanBanDongY(String baseUrl, String model) =>
      'Đây là đồng ý riêng cho kiến trúc khung khóa của luận sâu: '
      'đồng ý bản cũ (nếu bạn đã đồng ý trước đó) không thay thế '
      'hộp này, vì dữ kiện gửi đi đã đổi. App tự dựng nhãn, ý '
      'chính và căn cứ; AI chỉ viết đoạn nối, riêng mỗi tháng '
      'nổi bật chỉ có một đoạn tổng hợp của cả tháng. Mỗi yêu '
      'cầu gửi: phiên bản định dạng, nhóm (luận tổng năm hoặc '
      'tháng nổi bật), mã khung trung tính, loại/phía/vai cấu '
      'trúc của khung (khung tháng là loại khuynh hướng, vai '
      'tổng hợp tháng, phía theo nhãn tháng: Thuận là phía '
      'thuận, Yên là trung tính không phía rõ, Thuận nhưng '
      'vướng là trung tính hai phía, Cần thận trọng chỉ '
      'vướng là phía vướng còn khi có cả hai phía là trung '
      'tính nghiêng vướng trong ý rút; ý rút chỉ nêu điều '
      'kiện hai phía khi tháng thật có cả phía thuận lẫn '
      'phía vướng), ý chính rút đã gỡ '
      'tên sao/cung/hóa (ý rút của khung tháng là ý tổng hợp '
      'của cả tháng), trần chữ đoạn nối (60 chữ cho đoạn tổng '
      'hợp tháng, 45 chữ cho luận tổng năm), và khi thử lại còn '
      'gửi mẫu mở đầu đã dùng của các đoạn đang hiện (chỉ 4 từ '
      'đầu đã bỏ dấu, không nội dung đoạn). Tên, ngày giờ sinh, '
      'giới, nơi sinh, bối cảnh tự khai, câu hỏi, nhãn, gạch '
      'căn cứ và mã căn cứ không được gửi. Tuy vậy tổ hợp '
      'loại/phía/vai/ý rút của các khung vẫn cho nhà cung cấp '
      'suy được cấu trúc vận hạn chung và tháng nổi bật, nên '
      'đây không phải dữ liệu vô danh. Dữ kiện gửi tới '
      '${dinhDanhEndpoint(baseUrl)} với model '
      '${_modelChuan(model)} — địa chỉ và model bạn cấu hình '
      'trong Cài đặt; phần truy vấn (query) trong địa chỉ nếu có '
      'sẽ bị bỏ trước khi gửi và không được lưu. Đổi địa chỉ '
      'hoặc đổi model sẽ được hỏi lại. Nhà cung cấp có thể lưu '
      'dữ liệu hoặc dùng để cải thiện dịch vụ theo điều khoản '
      'của họ, app không kiểm soát được sau khi gửi; chi phí '
      'tính vào khóa API của bạn, tối đa 4 yêu cầu, 10.000 token '
      'gửi đi và 6.000 token trả lời mỗi lần bấm. Bạn thu hồi '
      'đồng ý được bất cứ lúc nào.';
}
