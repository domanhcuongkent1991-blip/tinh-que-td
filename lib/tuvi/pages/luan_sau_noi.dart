import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/ai/ai_chan_doan_log.dart';
import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/core/settings/settings_repository.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_offline.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/pages/luan_sau_section.dart';
import 'package:tinhque/tuvi/xuat_file/xuat_bai_luan.dart';
import 'package:tinhque/tuvi/xuat_file/xuat_file_sheet.dart';

/// Điểm nối luận sâu khung khóa trên trang lá số (thiết kế
/// 16/12/2026; MT-08 thẻ mặc định đóng — chỉ tiêu đề, nhãn
/// nguồn, badge, nút mở, kèm nút hủy khi đang chạy; mở thẻ
/// KHÔNG tự gọi AI tính phí, chỉ bấm nút AI mới chạy).
///
/// Bài offline + khung khóa dựng sẵn trên máy: nhãn đậm, gạch ý
/// chính/căn cứ và câu nối offline hiện ngay khi mở. AI chỉ viết
/// đoạn nối trong slot qua BYOK cấu hình hiện có; đoạn đạt thay
/// câu offline cùng khung, hỏng/thiếu giữ offline, hết mẫu mới
/// slot rỗng. Đồng ý riêng tư v3 ([DongYKhungKhoa]) gắn endpoint
/// chuẩn hóa + model hiện tại, hỏi lại khi đổi một trong hai
/// (kể cả người đã đồng ý bản v1). Chi phí tối đa 4 request /
/// 16.000 token hiện ngay tại nút trước lượt chạy. Hủy chặn
/// request chưa gửi, giữ phần đoạn AI đã đạt trước hủy (trừ vượt
/// sổ do lõi xử lý). Đoạn nối không lưu bền: rời trang/đổi lá về
/// offline. Nhật ký chẩn đoán schema đóng mục 6: đúng một bản
/// ghi/lượt đã qua cổng cấu hình + đồng ý; chưa cấu hình/từ chối
/// đồng ý không ghi.
///
/// [chatAi] tiêm cho test widget (mock, không gọi provider
/// thật); mặc định bọc [AiService] theo bản chụp cấu hình của
/// lượt, timeout 45 giây.
class LuanSauNoiSection extends StatefulWidget {
  const LuanSauNoiSection({
    super.key,
    required this.chart,
    this.chatAi,
    this.mo,
    this.onDoiMo,
  });

  final TuViChart chart;
  final ChatAiLuanSauFn? chatAi;

  /// Mở/đóng cấp thẻ do State trang lá số giữ (MT-08); null =
  /// tự giữ tại đây, rời trang vào lại về đóng.
  final bool? mo;
  final ValueChanged<bool>? onDoiMo;

  @override
  State<LuanSauNoiSection> createState() => _LuanSauNoiSectionState();
}

class _LuanSauNoiSectionState extends State<LuanSauNoiSection> {
  BaiLuanSauOffline? _offline;
  BaiKhungKhoa? _khung;
  String? _loiDungBai;
  TrangThaiLuanSau _trangThai = TrangThaiLuanSau.offline;
  String? _thongBao;

  /// Badge trạng thái AI (MT-08): suy từ trạng thái lượt + số
  /// đoạn nối AI đang hiện, không lưu bền.
  BadgeAiLuanSau _badgeAi = BadgeAiLuanSau.chuaChay;

  /// Đoạn nối AI đang hiện theo mã nội bộ khung (badge đếm từ
  /// đây); rỗng = chưa có đoạn AI nào đang hiện.
  Map<String, String> _doanAi = const {};

  /// Đoạn nối ĐANG HIỆN của mọi slot sau lượt khung khóa gần
  /// nhất ([KetQuaKhungKhoa.doanHienThi]: AI đạt / câu offline
  /// thay thế sau gộp khuôn / rỗng khi hết mẫu). UI hiện đúng
  /// map này, không tự ghép đoạn AI với câu offline gốc (mẫu
  /// mở có thể vượt 2 lần/bài). Null = chưa chạy lượt nào
  /// (hoặc đã thu hồi/đổi lá): hiện câu offline gốc của khung.
  Map<String, String>? _doanHienThi;
  int _soDoanAiLop2 = 0;
  int _soDoanAiThang = 0;

  /// Mở/đóng cấp thẻ khi trang không điều khiển.
  bool _moNoiBo = false;

  bool get _mo => widget.mo ?? _moNoiBo;

  void _datMo(bool mo) {
    if (widget.mo == null) setState(() => _moNoiBo = mo);
    widget.onDoiMo?.call(mo);
  }

  bool _dangChay = false;

  /// Cờ hủy lượt hiện tại, lõi đọc qua callback `daHuy`.
  bool _daHuyLuot = false;

  /// Thế hệ lượt: đổi lá/thu hồi giữa lượt làm kết quả cũ vô
  /// hiệu, không áp vào bài mới (thiết kế mục 5).
  int _theHe = 0;

  /// Thế hệ của lượt đang chạy nền (null khi không chạy hoặc
  /// lượt đã bị đổi lá cắt khỏi màn hình): lượt về sau thu hồi/
  /// đổi cấu hình vẫn được dọn trạng thái đang chạy của chính
  /// nó, nhưng không chạm vào bài của lá mới.
  int? _idLuotDangChay;

  /// Hiện/ẩn luận tháng: mặc định ẩn tới khi đọc lựa chọn đã
  /// lưu hoặc hỏi lần đầu xong (dải nhịp không hiện trước khi
  /// hỏi).
  bool _hienThang = false;
  bool _canHoiHienThang = false;
  bool _daNapLuaChon = false;
  bool _daChonTay = false;

  /// Đã đồng ý v3 cho endpoint + model hiện tại chưa (chỉ hiện
  /// nút thu hồi khi đã đồng ý).
  bool _daDongY = false;

  static const _khoaHienThang = 'luan_sau_hien_thang';

  /// Bản chụp cấu hình của lượt đang chạy: đổi Cài đặt giữa
  /// chừng không đổi endpoint/model thật so với bản đã đồng ý.
  AppSettings? _banChupCauHinh;

  int get _tongSlot =>
      (_khung?.tongSlotLop2 ?? 0) + (_khung?.tongSlotThang ?? 0);
  int get _soDoanAi => _soDoanAiLop2 + _soDoanAiThang;

  @override
  void initState() {
    super.initState();
    _dungBai();
    _napLuaChonHienThangVaDongY();
  }

  Future<void> _napLuaChonHienThangVaDongY() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settings = await (await SettingsRepository.open()).load();
      final daDongY = await DongYKhungKhoa.daDongYCho(
        settings.aiBaseUrl,
        settings.aiModel,
      );
      if (!mounted) return;
      final daLuu = prefs.getBool(_khoaHienThang);
      setState(() {
        _daDongY = daDongY;
        _daNapLuaChon = true;
        if (_daChonTay) return;
        if (daLuu != null) {
          _hienThang = daLuu;
        } else {
          _canHoiHienThang = true;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _daNapLuaChon = true;
          if (!_daChonTay) _canHoiHienThang = true;
        });
      }
    }
  }

  Future<void> _chonHienThangLanDau(bool hien) async {
    setState(() {
      _hienThang = hien;
      _canHoiHienThang = false;
      _daChonTay = true;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_khoaHienThang, hien);
    } catch (_) {}
  }

  Future<void> _doiHienThang(bool hien) async {
    setState(() {
      _hienThang = hien;
      _canHoiHienThang = false;
      _daChonTay = true;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_khoaHienThang, hien);
    } catch (_) {}
  }

  @override
  void didUpdateWidget(LuanSauNoiSection old) {
    super.didUpdateWidget(old);
    if (!identical(old.chart, widget.chart)) {
      // Đổi lá: hủy lượt cũ, kết quả cũ vô hiệu, badge về chưa
      // chạy, thẻ về đóng, đoạn AI lá cũ bỏ (không lưu bền).
      _daHuyLuot = true;
      _theHe++;
      _trangThai = TrangThaiLuanSau.offline;
      _thongBao = null;
      _badgeAi = BadgeAiLuanSau.chuaChay;
      _doanAi = const {};
      _doanHienThi = null;
      _soDoanAiLop2 = 0;
      _soDoanAiThang = 0;
      _idLuotDangChay = null;
      _moNoiBo = false;
      if (widget.mo == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onDoiMo?.call(false);
        });
      }
      _dungBai();
    }
  }

  @override
  void dispose() {
    _daHuyLuot = true;
    _theHe++;
    _focusNutXuat.dispose();
    super.dispose();
  }

  void _dungBai() {
    try {
      _offline = TuViLuanSauOffline.dung(widget.chart);
      _khung = DungKhungKhoa.tuBaiOffline(_offline!);
      _loiDungBai = null;
    } on StateError catch (e) {
      _offline = null;
      _khung = null;
      _loiDungBai = e.message;
    }
  }

  /// Map một khung lõi sang model hiển thị. Sau một lượt khung
  /// khóa, mọi slot hiện đúng [KetQuaKhungKhoa.doanHienThi]
  /// của lõi (AI đạt / offline thay thế sau gộp khuôn / rỗng
  /// khi hết mẫu), nguồn AI chỉ khi slot nằm trong doanAi —
  /// UI không tự ghép đoạn AI với câu offline gốc. Chưa chạy
  /// lượt nào thì hiện câu offline gốc. Khung không slot
  /// (nguyên tắc) không hiện dòng đoạn nối.
  KhungKhoaHienThi _hienThi(KhungKhoa k) {
    final hienThi = _doanHienThi;
    final (doan, nguon) = switch ((k.coSlotAi, hienThi)) {
      (false, _) => ('', NguonDoanNoi.khongSlot),
      (true, final Map<String, String> m) => switch ((
        _doanAi[k.maNoiBo],
        m[k.maNoiBo] ?? '',
      )) {
        (final String ai, _) when ai.isNotEmpty => (ai, NguonDoanNoi.ai),
        (_, final String thayThe) when thayThe.isNotEmpty => (
          thayThe,
          NguonDoanNoi.offline,
        ),
        _ => ('', NguonDoanNoi.rong),
      },
      (true, null) when k.doanNoiOffline.isNotEmpty => (
        k.doanNoiOffline,
        NguonDoanNoi.offline,
      ),
      _ => ('', NguonDoanNoi.rong),
    };
    return KhungKhoaHienThi(
      nhan: k.nhan,
      gachYChinh: k.gachYChinh,
      gachCanCu: k.gachCanCu.join('; '),
      doanNoi: doan,
      nguon: nguon,
    );
  }

  /// Đúng một bản ghi nhật ký schema đóng mục 6 cho một lượt.
  /// Mã ngoài enum đóng (lõi đổi mà UI chưa theo) được map về
  /// mã gần nhất theo số đoạn đang hiện thay vì ghi mã lạ.
  void _ghiNhatKy({
    required BaiKhungKhoa khung,
    required String ma,
    required int doanAiLop2,
    required int doanAiThang,
    int soRequest = 0,
    int tokenVaoSo = 0,
    int tokenRaSo = 0,
  }) {
    final tong = khung.tongSlotLop2 + khung.tongSlotThang;
    final dat = doanAiLop2 + doanAiThang;
    final maDong = maChanDoanLuanSauDong.contains(ma)
        ? ma
        : dat >= tong && tong > 0
        ? 'dat-du'
        : dat > 0
        ? 'dat-mot-phan-kiem-ma'
        : 'khong-dat-kiem-ma';
    unawaited(
      AiChanDoanLog.ghi(
        AiChanDoanBanGhi.luanSau(
          thoiDiem: DateTime.now().toUtc(),
          maChanDoan: maDong,
          doanAiLop2: doanAiLop2,
          doanAiThang: doanAiThang,
          tongSlotLop2: khung.tongSlotLop2,
          tongSlotThang: khung.tongSlotThang,
          soRequest: soRequest,
          // Token nhật ký là TỔNG SỔ của lượt (usage provider
          // báo, không báo thì ước tính vào + trần cấp ra của
          // lõi), không phải token provider báo và không ghi
          // null một phần; lượt không gửi request nào ghi 0.
          tokenVao: soRequest == 0 ? 0 : tokenVaoSo,
          tokenRa: soRequest == 0 ? 0 : tokenRaSo,
        ),
      ),
    );
  }

  ChatAiLuanSauFn _chatMacDinh() {
    return (yeuCau) async {
      final settings = _banChupCauHinh;
      if (settings == null) {
        throw const AiException(
          'Chưa có cấu hình AI cho lượt này. Vào Cài đặt kiểm tra lại.',
        );
      }
      final svc = AiService(
        timeout: const Duration(seconds: 45),
        baseUrl: settings.aiBaseUrl,
        apiKey: settings.aiApiKey,
        model: settings.aiModel,
      );
      try {
        return await TuViLuanSauAiService.chatTuAiService(svc)(yeuCau);
      } finally {
        svc.close();
      }
    };
  }

  /// Khóa bấm ngay từ đầu (trước mọi await) để bấm đúp không
  /// tạo hai lượt song song.
  Future<void> _chayAi() async {
    if (_offline == null || _khung == null) return;
    if (_dangChay) {
      // Lượt của lá trước còn đang bay sau khi đổi lá: nói rõ
      // thay vì bấm im lặng (soát 2018 nên sửa 1).
      setState(() {
        _thongBao =
            'Lượt AI của lá số trước đang kết thúc, chờ một '
            'lát rồi bấm lại.';
      });
      return;
    }
    setState(() => _dangChay = true);
    try {
      await _chayAiTrong();
    } finally {
      _idLuotDangChay = null;
      if (mounted) setState(() => _dangChay = false);
    }
  }

  Future<void> _chayAiTrong() async {
    final offline = _offline;
    final khung = _khung;
    if (offline == null || khung == null) return;
    final theHe = ++_theHe;
    _idLuotDangChay = theHe;
    bool conHieuLuc() => mounted && theHe == _theHe;

    // Chưa cấu hình BYOK (thiếu khóa/địa chỉ/model rỗng) → dẫn
    // Cài đặt, không gọi model, không ghi nhật ký luận sâu
    // (mục 6). Model rỗng không bao giờ chạy tới cổng đồng ý.
    final settings = await (await SettingsRepository.open()).load();
    if (!mounted || !conHieuLuc()) return;
    if (!settings.hasApiKey || settings.aiModel.trim().isEmpty) {
      final moCaiDat = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Chưa cấu hình AI'),
          content: const Text(
            'Vào Cài đặt để điền khóa API, địa chỉ API và tên mô '
            'hình của bạn thì mới nhờ AI viết đoạn nối luận sâu '
            'được. Bản offline ở trên đọc được ngay không cần AI.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Để sau'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Mở Cài đặt'),
            ),
          ],
        ),
      );
      if (moCaiDat == true && mounted && conHieuLuc()) {
        context.push('/settings');
      }
      return;
    }

    // Endpoint không hợp lệ (userinfo, %2F/%5C, HTTP ngoài
    // localhost): từ chối trước khi hỏi đồng ý, không ghi nhật ký.
    if (!DongYKhungKhoa.endpointHopLe(settings.aiBaseUrl)) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Địa chỉ API chưa hợp lệ cho luận sâu'),
          content: const Text(
            'Địa chỉ API trong Cài đặt chứa thông tin đăng nhập, '
            'đoạn đường dẫn mã hóa hoặc dùng HTTP ngoài máy này. '
            'Hãy sửa địa chỉ API thành dạng HTTPS rõ ràng rồi thử '
            'lại; bản offline vẫn hiện ở trên.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Đã hiểu'),
            ),
          ],
        ),
      );
      return;
    }

    // Đồng ý v3 gắn endpoint chuẩn hóa + model hiện tại: đổi
    // một trong hai (hoặc mới từ bản v1) đều hỏi lại. Văn bản
    // hộp đồng ý lấy một nguồn duy nhất từ lõi
    // (DongYKhungKhoa.vanBanDongY). Từ chối thì không gửi,
    // không ghi nhật ký (mục 6); ghi đồng ý thất bại
    // (ghiDongY trả false) cũng không chạy, không ghi nhật ký.
    if (!await DongYKhungKhoa.daDongYCho(
      settings.aiBaseUrl,
      settings.aiModel,
    )) {
      if (!mounted || !conHieuLuc()) return;
      final dongY = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Đồng ý gửi khung luận sâu cho AI?'),
          content: SingleChildScrollView(
            child: Text(
              DongYKhungKhoa.vanBanDongY(settings.aiBaseUrl, settings.aiModel),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Không đồng ý'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Đồng ý'),
            ),
          ],
        ),
      );
      if (!conHieuLuc()) return;
      if (dongY != true) return;
      final daGhi = await DongYKhungKhoa.ghiDongY(
        settings.aiBaseUrl,
        settings.aiModel,
      );
      if (!conHieuLuc()) return;
      if (!daGhi) {
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Chưa ghi được đồng ý luận sâu'),
            content: const Text(
              'App chưa ghi được đồng ý cho địa chỉ API và mô '
              'hình hiện tại nên không gửi AI. Kiểm tra lại địa '
              'chỉ API và tên mô hình trong Cài đặt rồi thử lại; '
              'bản offline vẫn hiện ở trên.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                child: const Text('Đã hiểu'),
              ),
            ],
          ),
        );
        return;
      }
      setState(() => _daDongY = true);
    } else if (mounted && conHieuLuc()) {
      setState(() => _daDongY = true);
    }

    // Dàn ý hỏng chỉ ghi nhật ký dan-y-hong SAU cổng cấu hình
    // + đồng ý (mục 6): chưa cấu hình/từ chối đồng ý ở trên đã
    // về trước, không bản ghi nào.
    if (offline.loiKiem.isNotEmpty) {
      _ghiNhatKy(khung: khung, ma: 'dan-y-hong', doanAiLop2: 0, doanAiThang: 0);
      setState(() {
        _trangThai = TrangThaiLuanSau.loi;
        _badgeAi = BadgeAiLuanSau.loi;
        _doanAi = const {};
        _doanHienThi = null;
        _soDoanAiLop2 = 0;
        _soDoanAiThang = 0;
        _thongBao =
            'Dàn ý luận sâu chưa đạt kiểm nội bộ nên app không '
            'gửi AI; bản offline vẫn hiện (bản thử nghiệm).';
      });
      return;
    }

    _banChupCauHinh = settings;
    _daHuyLuot = false;
    setState(() {
      _trangThai = TrangThaiLuanSau.dangTai;
      _badgeAi = BadgeAiLuanSau.dangChay;
      _thongBao = null;
    });

    // Bọc hàm chat của lượt: gắn cờ chế độ khung khóa (tắt thử
    // lại nội bộ/đường lui tham số/chuyển hướng mang khóa ở
    // AiService) và kiểm trước MỖI request — đổi endpoint/
    // model, thu hồi đồng ý hoặc đổi lá giữa lượt thì chặn
    // request chưa gửi và vô hiệu kết quả cũ.
    final chatGoc = widget.chatAi ?? _chatMacDinh();
    Future<PhanHoiAiLuanSau> chatCoKiem(YeuCauAiLuanSau yeuCau) async {
      if (theHe != _theHe) {
        throw const AiException('Lượt luận sâu đã bị vô hiệu.');
      }
      final hienTai = await (await SettingsRepository.open()).load();
      final doiCauHinh =
          DongYKhungKhoa.dinhDanhEndpoint(hienTai.aiBaseUrl) !=
              DongYKhungKhoa.dinhDanhEndpoint(settings.aiBaseUrl) ||
          hienTai.aiModel.trim() != settings.aiModel.trim();
      final conDongY = await DongYKhungKhoa.daDongYCho(
        settings.aiBaseUrl,
        settings.aiModel,
      );
      if (doiCauHinh || !conDongY || theHe != _theHe) {
        _daHuyLuot = true;
        throw const AiException(
          'Địa chỉ API, mô hình hoặc đồng ý luận sâu đã đổi '
          'giữa lượt nên app chặn phần chưa gửi.',
        );
      }
      return chatGoc(
        YeuCauAiLuanSau(
          messages: yeuCau.messages,
          maxTokens: yeuCau.maxTokens,
          tranRequest: yeuCau.tranRequest,
          daHuy: yeuCau.daHuy,
          onAttempt: yeuCau.onAttempt,
          cheDoKhungKhoa: true,
        ),
      );
    }

    final service = KhungKhoaAiService(chatFn: chatCoKiem);
    final ketQua = await service.chay(khung, daHuy: () => _daHuyLuot);

    // Đổi endpoint/model hoặc thu hồi đồng ý trong lúc request
    // cuối đang bay: kết quả vô hiệu, không áp vào bài. Đổi lá/
    // thu hồi đã tăng thế hệ ở nơi khác; cả ba đường đều ghi
    // đúng một bản ghi nhật ký cho lượt ĐÃ GỬI (mã huy, đoạn
    // hiện 0 vì không áp, token tổng sổ của lõi).
    var doiCauHinhGiuaLuot = false;
    var daDongYHienTai = _daDongY;
    if (conHieuLuc()) {
      try {
        final hienTai = await (await SettingsRepository.open()).load();
        daDongYHienTai = await DongYKhungKhoa.daDongYCho(
          hienTai.aiBaseUrl,
          hienTai.aiModel,
        );
        final conDongYLuot = await DongYKhungKhoa.daDongYCho(
          settings.aiBaseUrl,
          settings.aiModel,
        );
        doiCauHinhGiuaLuot =
            DongYKhungKhoa.dinhDanhEndpoint(hienTai.aiBaseUrl) !=
                DongYKhungKhoa.dinhDanhEndpoint(settings.aiBaseUrl) ||
            hienTai.aiModel.trim() != settings.aiModel.trim() ||
            !conDongYLuot;
      } catch (_) {
        // Không nạp lại được cấu hình: giữ kết quả của lượt đã
        // qua cổng, không đoán là đã đổi.
      }
    }
    if (!conHieuLuc() || doiCauHinhGiuaLuot) {
      if (ketQua.soRequest > 0) {
        _ghiNhatKy(
          khung: khung,
          ma: 'huy',
          doanAiLop2: 0,
          doanAiThang: 0,
          soRequest: ketQua.soRequest,
          tokenVaoSo: ketQua.tokenVaoSo,
          tokenRaSo: ketQua.tokenRaSo,
        );
      }
      // Dọn trạng thái đang chạy của chính lượt này (thu hồi
      // giữa lượt giữ badge đang chạy tới khi nền về); đổi lá
      // đã cắt id lượt nên không chạm bài lá mới.
      if (mounted && _idLuotDangChay == theHe) {
        setState(() {
          _daDongY = daDongYHienTai;
          _trangThai = TrangThaiLuanSau.offline;
          _badgeAi = BadgeAiLuanSau.chuaChay;
          _doanAi = const {};
          _doanHienThi = null;
          _soDoanAiLop2 = 0;
          _soDoanAiThang = 0;
          _thongBao = doiCauHinhGiuaLuot
              ? 'Địa chỉ API, mô hình hoặc đồng ý luận sâu đã '
                    'đổi giữa lượt nên kết quả bị bỏ, đang hiện '
                    'bản offline (bản thử nghiệm). Phần đã gửi '
                    'có thể đã tính phí; thử lại tính phí theo '
                    'nhà cung cấp của bạn.'
              : (_thongBao ??
                    'Lượt AI đã bị vô hiệu — đang hiện bản '
                        'offline (bản thử nghiệm). Phần đã gửi có '
                        'thể đã tính phí.');
        });
      }
      return;
    }

    // Đếm đoạn AI đang hiện theo nhóm từ doanAi của lõi (badge
    // đếm doanAi, không đếm đoạn offline thay thế trong
    // doanHienThi); mã lạ ngoài bài không tính.
    final maLop2 = {
      for (final k in khung.lop2)
        if (k.coSlotAi) k.maNoiBo,
    };
    final maThang = {
      for (final k in khung.thang)
        if (k.coSlotAi) k.maNoiBo,
    };
    final doanAi = {
      for (final e in ketQua.doanAi.entries)
        if ((maLop2.contains(e.key) || maThang.contains(e.key)) &&
            e.value.isNotEmpty)
          e.key: e.value,
    };
    final x = doanAi.keys.where(maLop2.contains).length;
    final a = doanAi.keys.where(maThang.contains).length;
    _ghiNhatKy(
      khung: khung,
      ma: ketQua.maChanDoan,
      doanAiLop2: x,
      doanAiThang: a,
      soRequest: ketQua.soRequest,
      // Token nhật ký là tổng sổ của lõi, không phải usage
      // provider báo riêng lẻ.
      tokenVaoSo: ketQua.tokenVaoSo,
      tokenRaSo: ketQua.tokenRaSo,
    );
    setState(() {
      _doanAi = doanAi;
      _doanHienThi = ketQua.doanHienThi;
      _soDoanAiLop2 = x;
      _soDoanAiThang = a;
      final tong = _tongSlot;
      final dat = x + a;
      _trangThai = dat > 0
          ? TrangThaiLuanSau.ai
          : ketQua.daHuy
          ? TrangThaiLuanSau.daHuy
          : TrangThaiLuanSau.loi;
      _badgeAi = ketQua.daHuy
          ? BadgeAiLuanSau.daHuy
          : dat == 0
          ? BadgeAiLuanSau.loi
          : dat >= tong
          ? BadgeAiLuanSau.banAi
          : BadgeAiLuanSau.banAiMotPhan;
      _thongBao = _thongBaoKetQua(
        ma: ketQua.maChanDoan,
        daHuy: ketQua.daHuy,
        x: x,
        a: a,
      );
    });
  }

  /// Thông báo kết quả tập đóng kèm số đoạn từng nhóm, bản thử
  /// nghiệm, thử lại tính phí (mục 6); không hiện lý do thô.
  String? _thongBaoKetQua({
    required String ma,
    required bool daHuy,
    required int x,
    required int a,
  }) {
    final khung = _khung!;
    final tong = _tongSlot;
    final dat = x + a;
    final dem =
        'Đoạn nối AI $dat/$tong slot '
        '(luận năm $x/${khung.tongSlotLop2}, '
        'tháng $a/${khung.tongSlotThang})';
    if (dat >= tong && tong > 0 && !daHuy) {
      return '$dem — mọi đoạn nối là bản AI trong khung app '
          'dựng (bản thử nghiệm).';
    }
    final nguyenNhan = switch (ma) {
      'dat-mot-phan-token' ||
      'khong-dat-token' => 'một phần vượt giới hạn token đã công bố',
      'dat-mot-phan-provider' ||
      'khong-dat-provider' => 'nhà cung cấp lỗi hoặc không trả được một phần',
      'dat-mot-phan-khuon' ||
      'khong-dat-khuon' => 'một phần đoạn bị ẩn vì trùng mẫu mở đầu',
      'dan-y-hong' => 'dàn ý chưa đạt kiểm nội bộ',
      _ => 'một phần đoạn chưa đạt kiểm an toàn của app',
    };
    if (daHuy) {
      return dat > 0
          ? 'Đã hủy phần còn lại — $dem đang hiện, phần chưa đạt '
                'giữ câu nối offline (bản thử nghiệm). Phần đã gửi '
                'có thể đã tính phí; thử lại tính phí theo nhà '
                'cung cấp của bạn.'
          : 'Đã hủy lượt AI — đang hiện bản offline (bản thử '
                'nghiệm). Phần đã gửi có thể đã tính phí; thử lại '
                'tính phí theo nhà cung cấp của bạn.';
    }
    if (dat > 0) {
      return '$dem — $nguyenNhan, phần chưa đạt giữ câu nối '
          'offline (bản thử nghiệm). Thử lại tính phí theo nhà '
          'cung cấp của bạn.';
    }
    return 'AI không trả được đoạn nối đạt kiểm ($nguyenNhan) — '
        'đang hiện bản offline (bản thử nghiệm). Thử lại tính '
        'phí theo nhà cung cấp của bạn.';
  }

  void _huyAi() => _daHuyLuot = true;

  Future<void> _thuHoiDongY() async {
    // Thu hồi không bị khóa khi lượt đang chạy: hủy phần chưa
    // gửi, kết quả cũ vô hiệu (lượt đã gửi vẫn ghi nhật ký khi
    // nền về), đoạn AI đang hiện bị xóa ngay. Sau lượt, badge
    // về chưa chạy; giữa lượt badge giữ đang chạy tới khi nền
    // về rồi mới về chưa chạy ở nhánh vô hiệu.
    _daHuyLuot = true;
    _theHe++;
    bool daThuHoi;
    try {
      daThuHoi = await DongYKhungKhoa.thuHoi();
    } catch (_) {
      daThuHoi = false;
    }
    if (!mounted) return;
    if (!daThuHoi) {
      setState(() {
        _doanAi = const {};
        _doanHienThi = null;
        _soDoanAiLop2 = 0;
        _soDoanAiThang = 0;
        _thongBao =
            'Chưa thu hồi được đồng ý luận sâu do lỗi lưu trữ '
            'trên máy. Đoạn AI đang hiện đã bị xóa; hãy thử '
            'thu hồi lại, app sẽ vẫn hỏi lại nếu khóa đã mất.';
      });
      return;
    }
    setState(() {
      _daDongY = false;
      _doanAi = const {};
      _doanHienThi = null;
      _soDoanAiLop2 = 0;
      _soDoanAiThang = 0;
      if (!_dangChay) {
        _trangThai = TrangThaiLuanSau.offline;
        _badgeAi = BadgeAiLuanSau.chuaChay;
      }
      _thongBao =
          'Đã thu hồi đồng ý luận sâu. Lần nhờ AI luận sâu sau '
          'app sẽ hỏi lại trước khi gửi; đồng ý luận nhanh '
          '(nếu có) không bị ảnh hưởng.';
    });
  }

  /// Đang mở hộp xuất: chống bấm đúp mở hai hộp chồng (hộp
  /// dưới còn công tắc nhạy cảm đã bật phá reset tắt).
  bool _dangMoHopXuat = false;

  /// FocusNode nút Xuất luận sâu: hộp xuất đóng thì tiêu
  /// điểm quay lại nút (N1/S1).
  final _focusNutXuat = FocusNode(debugLabel: 'nut-xuat-luan-sau');

  /// Xuất file bài luận sâu đang hiện (giai đoạn 1): chụp
  /// ĐỒNG BỘ đúng khung + đoạn nối đang hiện trước mọi await
  /// (AI một phần/hủy/lỗi giữ nguyên nguồn từng đoạn, ẩn
  /// luận tháng thì không xuất tháng), mở hộp xuất công tắc
  /// nhạy cảm mặc định tắt. AI đang chạy nút đã khóa ở thẻ,
  /// handler chặn chụp giữa lượt + chống hai hộp chồng.
  Future<void> _xuatFile() async {
    final khung = _khung;
    final offline = _offline;
    if (khung == null || offline == null || _dangMoHopXuat) return;
    if (_dangChay) {
      setState(() {
        _thongBao =
            'Lượt AI đang kết thúc, chờ một lát rồi xuất file '
            'để file khớp bài đang hiện.';
      });
      return;
    }
    _dangMoHopXuat = true;
    try {
      KhungXuat doi(KhungKhoa k) {
        final hien = _hienThi(k);
        return KhungXuat(
          nhan: k.nhan,
          gachYChinh: k.gachYChinh,
          gachCanCu: k.gachCanCu,
          doanNoi: hien.doanNoi,
          nguon: switch (hien.nguon) {
            NguonDoanNoi.ai => NguonDoanXuat.ai,
            NguonDoanNoi.offline => NguonDoanXuat.offline,
            NguonDoanNoi.rong => NguonDoanXuat.rong,
            NguonDoanNoi.khongSlot => NguonDoanXuat.khongSlot,
          },
        );
      }

      final input = widget.chart.input;
      String haiSo(int n) => n.toString().padLeft(2, '0');
      final ngayGioSinh =
          '${haiSo(input.ngay)}/${haiSo(input.thang)}/${input.nam}'
          '${input.thangNhuan ? ' (tháng nhuận)' : ''}, '
          '${haiSo(input.gio)}:${haiSo(input.phut)} '
          '(${input.laAmLich ? 'âm lịch' : 'dương lịch'})';
      // Tên model của LƯỢT ĐÃ CHẠY (bản chụp cấu hình), chỉ
      // cấp khi bài đang hiện có đoạn AI; không nạp settings
      // tươi (sai provenance + chạm khóa API không cần thiết).
      final baiLuanSau = BaiXuatLuanSau(
        namXem: offline.namXem,
        lop2: [for (final k in khung.lop2) doi(k)],
        thangNoiBat: _hienThang
            ? [for (final k in khung.thang) doi(k)]
            : const [],
        daChayAi: _doanHienThi != null,
        thangDangAn: !_hienThang && khung.thang.isNotEmpty,
      );
      final modelLuot = _banChupCauHinh?.aiModel.trim();
      // Chỉ cấp tên model khi phần XUẤT có đoạn AI (đoạn AI
      // chỉ ở tháng đang ẩn thì không kèm provenance thừa).
      final tenModel = baiLuanSau.soDoanAi == 0 || (modelLuot?.isEmpty ?? true)
          ? null
          : modelLuot;
      final baiXuat = BaiXuatLuanSauWrap(baiLuanSau);
      if (_dangChay || !mounted) return;
      final ketQua = await moHopXuatFile(
        context,
        focusQuayLai: _focusNutXuat,
        bai: baiXuat,
        thongTin: ThongTinKemTheo(
          hoTen: input.hoTen.trim().isEmpty ? null : input.hoTen.trim(),
          ngayGioSinh: ngayGioSinh,
          tenModel: tenModel,
        ),
      );
      if (!mounted || ketQua == null) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ketQua)));
    } finally {
      _dangMoHopXuat = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bai = _offline;
    final khung = _khung;
    if (bai == null || khung == null) {
      // Lá cũ thiếu dữ kiện: vẫn mặc định đóng như thẻ thường
      // (MT-08), mở mới hiện lý do chưa dựng được.
      return PaperCard(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Luận sâu — năm ${widget.chart.namXem}',
                style: const TextStyle(
                  fontSize: 17,
                  height: 23 / 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Thử nghiệm — chưa duyệt chuyên gia · khung app dựng',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              expanded: _mo,
              label: _mo ? 'Thu gọn Luận sâu' : 'Mở Luận sâu',
              onTap: () => _datMo(!_mo),
              child: ExcludeSemantics(
                child: OutlinedButton.icon(
                  onPressed: () => _datMo(!_mo),
                  icon: Icon(
                    _mo ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                  ),
                  label: Text(_mo ? 'Thu gọn Luận sâu' : 'Mở Luận sâu'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
            ),
            if (_mo) ...[
              const SizedBox(height: 10),
              Text(
                'Luận sâu chưa dựng được cho lá này: '
                '${_loiDungBai ?? 'thiếu dữ kiện'}. Lập lại lá số bằng '
                'bản app hiện tại để có luận sâu năm/tháng.',
              ),
            ],
          ],
        ),
      );
    }
    final khungThang = <int, List<KhungKhoaHienThi>>{};
    for (final k in khung.thang) {
      final thang = k.thang;
      if (thang == null) continue;
      khungThang.putIfAbsent(thang, () => []).add(_hienThi(k));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Thẻ hỏi lần đầu chỉ hiện khi đã mở thẻ (MT-08).
        if (_mo && _canHoiHienThang) ...[
          PaperCard(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Hiện phần luận từng tháng?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Luận sâu có dải nhịp 12 tháng với nhãn Thuận, '
                  'Thuận nhưng vướng, Yên và Cần thận trọng. Nhãn '
                  'chỉ nói mặt đời sống nhạy cảm hơn, không dự báo '
                  'sự kiện, nhưng nếu bạn dễ lo âu khi thấy nhãn '
                  'thận trọng, bạn ẩn phần luận tháng đi và chỉ '
                  'đọc luận tổng năm. Lựa chọn được nhớ cho lần '
                  'sau và đổi lại bất cứ lúc nào.',
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _chonHienThangLanDau(false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        child: const Text('Ẩn phần luận tháng'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _chonHienThangLanDau(true),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        child: const Text('Hiện phần luận tháng'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        LuanSauSection(
          bai: baiLuanSauTuOffline(
            bai,
            khungLop2: [for (final k in khung.lop2) _hienThi(k)],
            khungThang: khungThang,
          ),
          trangThai: _trangThai,
          thongBaoTrangThai: _thongBao,
          uocTinh: const UocTinhChiPhiAi(),
          onYeuCauAi: _chayAi,
          onHuyAi: _huyAi,
          onThuLaiAi: _chayAi,
          hienThangBanDau: _hienThang,
          onDoiHienThang: _doiHienThang,
          khoaNutHienThang: !_daNapLuaChon || _canHoiHienThang,
          badgeAi: _badgeAi,
          soDoanNoiAi: _trangThai == TrangThaiLuanSau.dangTai
              ? null
              : _soDoanAi,
          tongSlotAi: _tongSlot,
          mo: _mo,
          onDoiMo: _datMo,
          onXuatFile: _xuatFile,
          focusNutXuatFile: _focusNutXuat,
        ),
        if (_mo && _daDongY)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _thuHoiDongY,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Thu hồi đồng ý luận sâu'),
            ),
          ),
      ],
    );
  }
}
