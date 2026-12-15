import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/core/settings/settings_repository.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_offline.dart';
import 'package:tinhque/tuvi/model/tuvi_chart.dart';
import 'package:tinhque/tuvi/pages/luan_sau_section.dart';

/// Điểm nối luận sâu mức A trên trang lá số: bài offline thật
/// hiện ngay, nút AI diễn đạt lại dàn ý qua BYOK cấu hình hiện
/// có, đồng ý endpoint RIÊNG luận sâu ([DongYLuanSau], khóa
/// riêng không chung luận nhanh), ước tính chi phí hiện trước
/// khi bấm, hủy/thử lại không song song, hỏng rơi về bản
/// offline. Lần đầu vào tính năng hỏi hiện/ẩn luận tháng
/// trước khi dải nhịp hiện và nhớ lựa chọn. Nhãn thử nghiệm
/// nằm sẵn ở khối lớp 1 của [LuanSauSection].
///
/// [chatAi] tiêm cho test widget (mock, không gọi provider
/// thật); mặc định bọc [AiService] theo bản chụp cấu hình của
/// lượt, timeout 45 giây như luận giải AI Tử Vi.
class LuanSauNoiSection extends StatefulWidget {
  const LuanSauNoiSection({super.key, required this.chart, this.chatAi});

  final TuViChart chart;
  final ChatAiLuanSauFn? chatAi;

  @override
  State<LuanSauNoiSection> createState() => _LuanSauNoiSectionState();
}

class _LuanSauNoiSectionState extends State<LuanSauNoiSection> {
  BaiLuanSauOffline? _offline;
  BaiLuanSauOffline? _baiHienTai;
  String? _loiDungBai;
  TrangThaiLuanSau _trangThai = TrangThaiLuanSau.offline;
  String? _thongBao;
  TuViLuanSauAiService? _service;
  bool _dangChay = false;

  /// Hiện/ẩn luận tháng: mặc định ẩn tới khi đọc lựa chọn đã
  /// lưu hoặc hỏi lần đầu xong (dải nhịp không hiện trước khi
  /// hỏi, thiết kế mục 6).
  bool _hienThang = false;

  /// Lần đầu vào tính năng chưa có lựa chọn lưu: hiện thẻ hỏi
  /// tại chỗ (không hộp modal chặn cả trang), dải nhịp vẫn ẩn
  /// tới khi chọn xong.
  bool _canHoiHienThang = false;

  /// Đã nạp xong lựa chọn hiện/ẩn tháng từ bộ nhớ chưa; nút
  /// hiện/ẩn khóa tới lúc đó (và trong lúc thẻ hỏi hiện) để
  /// không đua với kết quả nạp (nên sửa 4 vòng 2 15/12/2026).
  bool _daNapLuaChon = false;

  /// Người dùng đã chọn hiện/ẩn bằng tay trong phiên này:
  /// kết quả nạp prefs về sau không ghi đè lựa chọn đó và
  /// không bật lại thẻ hỏi.
  bool _daChonTay = false;

  /// Đã đồng ý endpoint luận sâu chưa (chỉ hiện nút thu hồi
  /// khi đã đồng ý).
  bool _daDongYLuanSau = false;

  static const _khoaHienThang = 'luan_sau_hien_thang';

  /// Bản chụp cấu hình của lượt đang chạy: đổi Cài đặt giữa
  /// chừng không đổi endpoint/model thật so với bản đã đồng ý.
  AppSettings? _banChupCauHinh;

  @override
  void initState() {
    super.initState();
    _dungBai();
    _napLuaChonHienThangVaDongY();
  }

  /// Đọc lựa chọn hiện/ẩn tháng đã lưu; chưa có (lần đầu vào
  /// tính năng) thì hỏi trước khi dải nhịp hiện rồi nhớ lựa
  /// chọn. Đồng thời đọc trạng thái đồng ý luận sâu để chỉ
  /// hiện nút thu hồi khi đã đồng ý.
  Future<void> _napLuaChonHienThangVaDongY() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settings = await (await SettingsRepository.open()).load();
      final daDongY = await DongYLuanSau.daDongYCho(settings.aiBaseUrl);
      if (!mounted) return;
      final daLuu = prefs.getBool(_khoaHienThang);
      setState(() {
        _daDongYLuanSau = daDongY;
        _daNapLuaChon = true;
        // Đã chọn bằng tay trước khi nạp xong: giữ lựa chọn
        // tay, không ghi đè, không bật thẻ hỏi.
        if (_daChonTay) return;
        if (daLuu != null) {
          _hienThang = daLuu;
        } else {
          _canHoiHienThang = true;
        }
      });
    } catch (_) {
      // Lưu trữ chưa sẵn (môi trường test/thiếu plugin): coi
      // như lần đầu, hiện thẻ hỏi, không chặn bài offline.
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
    } catch (_) {
      // Không lưu được thì lựa chọn vẫn áp cho phiên này.
    }
  }

  Future<void> _doiHienThang(bool hien) async {
    // Chọn bằng nút cũng là lựa chọn lần đầu: ẩn thẻ hỏi và
    // chặn kết quả nạp prefs ghi đè (nút vốn đã khóa tới khi
    // nạp xong, đây là lớp phòng thủ thứ hai).
    setState(() {
      _hienThang = hien;
      _canHoiHienThang = false;
      _daChonTay = true;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_khoaHienThang, hien);
    } catch (_) {
      // Không lưu được thì lựa chọn vẫn áp cho phiên này.
    }
  }

  @override
  void didUpdateWidget(LuanSauNoiSection old) {
    super.didUpdateWidget(old);
    if (!identical(old.chart, widget.chart)) {
      _service?.huy();
      _trangThai = TrangThaiLuanSau.offline;
      _thongBao = null;
      _dungBai();
    }
    if (!identical(old.chatAi, widget.chatAi) &&
        !(_service?.dangChay ?? false)) {
      _service = null;
    }
  }

  @override
  void dispose() {
    _service?.huy();
    super.dispose();
  }

  void _dungBai() {
    try {
      _offline = TuViLuanSauOffline.dung(widget.chart);
      _baiHienTai = _offline;
      _loiDungBai = null;
    } on StateError catch (e) {
      _offline = null;
      _baiHienTai = null;
      _loiDungBai = e.message;
    }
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

  /// Khóa bấm ngay từ đầu (trước mọi await tải cấu hình/hộp
  /// đồng ý) để bấm đúp không tạo hai lượt song song (C3).
  Future<void> _chayAi() async {
    if (_offline == null || _dangChay) return;
    setState(() => _dangChay = true);
    try {
      await _chayAiTrong();
    } finally {
      if (mounted) setState(() => _dangChay = false);
    }
  }

  Future<void> _chayAiTrong() async {
    final offline = _offline;
    if (offline == null) return;
    if (offline.loiKiem.isNotEmpty) {
      setState(() {
        _trangThai = TrangThaiLuanSau.loi;
        _thongBao =
            'Dàn ý luận sâu chưa đạt kiểm nội bộ nên app không '
            'gửi AI; bản offline vẫn hiện ở trên.';
      });
      return;
    }

    // Chưa cấu hình BYOK → dẫn Cài đặt, không gọi model.
    final settings = await (await SettingsRepository.open()).load();
    if (!mounted) return;
    if (!settings.hasApiKey) {
      final moCaiDat = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Chưa cấu hình AI'),
          content: const Text(
            'Vào Cài đặt để điền khóa API, địa chỉ API và tên mô '
            'hình của bạn thì mới nhờ AI diễn đạt luận sâu được. '
            'Bản offline ở trên đọc được ngay không cần AI.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Để sau'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Mở Cài đặt'),
            ),
          ],
        ),
      );
      if (moCaiDat == true && mounted) context.push('/settings');
      return;
    }

    // Endpoint không hợp lệ (userinfo, %2F, HTTP ngoài
    // localhost): từ chối trước khi hỏi đồng ý.
    if (!DongYLuanSau.endpointHopLe(settings.aiBaseUrl)) {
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
              child: const Text('Đã hiểu'),
            ),
          ],
        ),
      );
      return;
    }

    // Đồng ý endpoint: đổi bất kỳ phần đường dẫn nào hỏi lại.
    if (!await DongYLuanSau.daDongYCho(settings.aiBaseUrl)) {
      if (!mounted) return;
      final uocTinh = DanYLuanSauKiem.uocTinhChiPhi(offline.danY);
      final dongY = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Đồng ý gửi dàn ý luận sâu cho AI?'),
          content: SingleChildScrollView(
            child: Text(
              '${DongYLuanSau.vanBanDongY(settings.aiBaseUrl)}\n\n'
              '${uocTinh.vanBanHienThi}',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Không đồng ý'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Đồng ý'),
            ),
          ],
        ),
      );
      if (dongY != true) return;
      await DongYLuanSau.ghiDongY(settings.aiBaseUrl);
      if (!mounted) return;
      setState(() => _daDongYLuanSau = true);
    }

    _banChupCauHinh = settings;
    // Một service dùng chung cho cả section, guard tĩnh toàn
    // app trong service: lượt cũ đã hủy nhưng request nền
    // chưa kết thúc thì guard vẫn giữ kể cả khi section bị
    // dispose rồi dựng lại, lượt mới bị chặn thay vì chạy
    // song song (C3 + nên sửa 2 vòng 2).
    final service = _service ??= TuViLuanSauAiService(
      chat: widget.chatAi ?? _chatMacDinh(),
    );
    if (service.dangChay) {
      setState(() {
        _thongBao =
            'Lượt AI trước đang kết thúc nốt phần đã gửi; chờ '
            'xong rồi thử lại để không chạy hai lượt song song.';
      });
      return;
    }
    final chartLucChay = widget.chart;
    setState(() {
      _trangThai = TrangThaiLuanSau.dangTai;
      _thongBao = null;
    });
    final ketQua = await service.chay(offline.danY);
    // Đổi lá giữa lượt: kết quả cũ không ghi đè trạng thái lá
    // mới (didUpdateWidget đã hủy + dựng bài lá mới).
    if (!mounted || !identical(widget.chart, chartLucChay)) return;
    setState(() {
      if (ketQua == null) {
        _thongBao =
            'Lượt AI trước đang kết thúc nốt phần đã gửi; chờ '
            'xong rồi thử lại để không chạy hai lượt song song.';
        return;
      }
      if (ketQua.daHuy) {
        _baiHienTai = offline;
        _trangThai = TrangThaiLuanSau.daHuy;
        _thongBao =
            'Đã hủy lượt AI — đang hiện bản offline. Phần đã gửi '
            'có thể đã tính phí.';
      } else if (ketQua.dungOfflineToanBai) {
        _baiHienTai = offline;
        _trangThai = TrangThaiLuanSau.loi;
        _thongBao =
            'AI không trả được bài đạt kiểm mã căn cứ — đang hiện '
            'bản offline. Bạn thử lại được, mỗi lần thử lại tính '
            'phí theo nhà cung cấp của bạn.';
      } else {
        final gop = offline.voiVanAi(ketQua);
        _baiHienTai = gop;
        _trangThai = TrangThaiLuanSau.ai;
        // Tháng AI rơi offline vì khuôn mở lặp quá 2 lần/bài
        // (C5) cũng báo như phần chưa đạt kiểm, không hiện
        // lặng lẽ.
        _thongBao = ketQua.lyDo == null && gop.thangAiRoiKhuon.isEmpty
            ? null
            : 'Một phần AI chưa đạt kiểm mã căn cứ, phần đó đang '
                  'hiện bản offline; phần còn lại là bản AI diễn đạt.';
      }
    });
  }

  void _huyAi() => _service?.huy();

  Future<void> _thuHoiDongY() async {
    await DongYLuanSau.thuHoi();
    if (!mounted) return;
    setState(() {
      _daDongYLuanSau = false;
      _thongBao =
          'Đã thu hồi đồng ý luận sâu. Lần nhờ AI luận sâu sau '
          'app sẽ hỏi lại trước khi gửi; đồng ý luận nhanh '
          '(nếu có) không bị ảnh hưởng.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final bai = _baiHienTai;
    if (bai == null) {
      return PaperCard(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 14),
        child: Text(
          'Luận sâu chưa dựng được cho lá này: '
          '${_loiDungBai ?? 'thiếu dữ kiện'}. Lập lại lá số bằng '
          'bản app hiện tại để có luận sâu năm/tháng.',
        ),
      );
    }
    final uocTinh = DanYLuanSauKiem.uocTinhChiPhi(bai.danY);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_canHoiHienThang) ...[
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
          bai: baiLuanSauTuOffline(bai),
          trangThai: _trangThai,
          thongBaoTrangThai: _thongBao,
          uocTinh: UocTinhChiPhiAi(
            moTaGia:
                'chi phí theo giá nhà cung cấp của bạn, tính vào '
                'khóa API của bạn; ước tính gửi đi của 2 yêu cầu '
                'chính khoảng '
                '${uocTinh.tokenVaoUocTinhHaiRequestChinh} token',
          ),
          onYeuCauAi: _chayAi,
          onHuyAi: _huyAi,
          onThuLaiAi: _chayAi,
          hienThangBanDau: _hienThang,
          onDoiHienThang: _doiHienThang,
          khoaNutHienThang: !_daNapLuaChon || _canHoiHienThang,
        ),
        if (_daDongYLuanSau)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _dangChay ? null : _thuHoiDongY,
              child: const Text('Thu hồi đồng ý luận sâu'),
            ),
          ),
      ],
    );
  }
}
