import 'package:material_ui/material_ui.dart';

import '../app_version.dart';
import '../data_credits/data_credits_page.dart';
import '../theme/app_theme.dart';
import '../theme/giay_do_components.dart';
import 'ai_chan_doan_log_page.dart';
import 'settings_repository.dart';

/// Màn Cài đặt — khóa API (KHÔNG log/in khóa), địa chỉ API, tên mô hình,
/// mốc năm chi, cách tính giờ Tý khuya.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.initial, this.loader});

  /// Cấu hình hiện tại (nếu null → repository tự nạp).
  final AppSettings? initial;

  /// Điểm chèn nạp cấu hình cho test (null = repository thật).
  final Future<AppSettings> Function()? loader;

  static Route<SettingsPage> route({AppSettings? initial}) =>
      MaterialPageRoute(builder: (_) => SettingsPage(initial: initial));

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _apiKey = TextEditingController();
  final _baseUrl = TextEditingController();
  final _model = TextEditingController();

  String _namChiMoc = 'tet';
  bool _tyMoNgayMoi = false;
  bool _dangTai = true;
  bool _loiNap = false;
  bool _anKey = true;

  @override
  void initState() {
    super.initState();
    _nap();
  }

  @override
  void dispose() {
    _apiKey.dispose();
    _baseUrl.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _nap() async {
    if (mounted && !_dangTai) {
      setState(() {
        _dangTai = true;
        _loiNap = false;
      });
    }
    try {
      final s =
          widget.initial ??
          await (widget.loader?.call() ??
              (await SettingsRepository.open()).load());
      if (!mounted) return;
      setState(() {
        _apiKey.text = s.aiApiKey;
        _baseUrl.text = s.aiBaseUrl;
        _model.text = s.aiModel;
        _namChiMoc = s.namChiMoc;
        _tyMoNgayMoi = s.tyMoNgayMoi;
        _dangTai = false;
        _loiNap = false;
      });
    } catch (_) {
      // Nạp lỗi (vd kho an toàn lỗi): hiện trạng thái lỗi + thử lại/
      // mặc định thay vì kẹt spinner vô hạn (soát 2010). Không hiện
      // chi tiết lỗi (tránh lộ thông tin nhạy cảm).
      if (!mounted) return;
      setState(() {
        _dangTai = false;
        _loiNap = true;
      });
    }
  }

  /// Mở form với giá trị mặc định sau lỗi nạp — chưa lưu gì cho tới
  /// khi người dùng bấm Lưu.
  void _dungMacDinh() {
    setState(() {
      _apiKey.text = '';
      _baseUrl.text = '';
      _model.text = '';
      _namChiMoc = 'tet';
      _tyMoNgayMoi = false;
      _dangTai = false;
      _loiNap = false;
    });
  }

  Future<void> _luu() async {
    try {
      final repo = await SettingsRepository.open();
      await repo.save(
        AppSettings(
          aiApiKey: _apiKey.text.trim(),
          aiBaseUrl: _baseUrl.text.trim(),
          aiModel: _model.text.trim(),
          namChiMoc: _namChiMoc,
          tyMoNgayMoi: _tyMoNgayMoi,
        ),
      );
    } catch (_) {
      // Lưu thất bại (vd kho an toàn lỗi): báo rõ, không báo "đã lưu"
      // và không hiện chi tiết lỗi (tránh lộ thông tin nhạy cảm).
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không lưu được cài đặt. Vui lòng thử lại.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Đã lưu cài đặt.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;
    final chuPhu15 = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 22 / 15,
      color: g.chuPhuDam,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RootHeader(
              title: 'Cài đặt',
              subtitle: 'Luận giải AI · cách tính · nguồn dữ liệu',
              onBack: Navigator.canPop(context)
                  ? () => Navigator.maybePop(context)
                  : null,
            ),
            Expanded(
              child: _dangTai
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 14),
                          Text(
                            'Đang nạp cài đặt…',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : _loiNap
                  ? SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(le, 8, le, 24),
                      child: EmptyPaperState(
                        title: 'Chưa nạp được cài đặt',
                        message:
                            'Đã xảy ra lỗi khi đọc cài đặt đã lưu. '
                            'Hãy thử lại; nếu vẫn lỗi, bạn có thể mở '
                            'form với giá trị mặc định (chưa lưu gì '
                            'cho tới khi bấm Lưu).',
                        action: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            GiayDoPrimaryButton(
                              label: 'Thử lại',
                              onPressed: _nap,
                            ),
                            GiayDoSecondaryButton(
                              label: 'Dùng mặc định',
                              onPressed: _dungMacDinh,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(le, 4, le, 24),
                      children: [
                        const SectionTitle('Luận giải AI'),
                        const SizedBox(height: 10),
                        PaperCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const PrivacyNote(
                                'Khóa API lưu trong máy, không nhúng sẵn và '
                                'không gửi đi nơi khác trừ nhà cung cấp AI '
                                'bạn chọn. Câu hỏi và nội dung quẻ, bài, '
                                'bàn cũng chỉ gửi tới địa chỉ API đó khi '
                                'bạn bấm nút hỏi AI luận giải.',
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _apiKey,
                                obscureText: _anKey,
                                decoration: InputDecoration(
                                  labelText: 'Khóa API (API key)',
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _anKey
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                    tooltip: _anKey
                                        ? 'Hiện khóa API'
                                        : 'Ẩn khóa API',
                                    onPressed: () =>
                                        setState(() => _anKey = !_anKey),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _baseUrl,
                                keyboardType: TextInputType.url,
                                decoration: const InputDecoration(
                                  labelText: 'Địa chỉ API (Base URL)',
                                  hintText: 'https://.../v1',
                                  helperText:
                                      'Chỉ điền phần gốc, ví dụ '
                                      'https://.../v1. Dán thừa '
                                      '/chat/completions vẫn được tự cắt.',
                                  helperMaxLines: 3,
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _model,
                                decoration: const InputDecoration(
                                  labelText: 'Tên mô hình (model)',
                                  // Lớp 3 MT-03: hướng dẫn model
                                  // suy luận, không tự đổi model.
                                  helperText:
                                      'Luận giải Tử Vi đã xin giới '
                                      'hạn trả lời 3.000 token và '
                                      'giảm phần suy luận của mô '
                                      'hình. Nếu vẫn báo lỗi '
                                      'AI-EMPTY-LENGTH, hãy đổi '
                                      'sang mô hình thường.',
                                  helperMaxLines: 3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: GiayDoIcon(
                                  GiayDoIconType.thongTin,
                                  size: 24,
                                  color: g.vangDam,
                                ),
                                title: const Text('Nhật ký chẩn đoán AI'),
                                subtitle: Text(
                                  'Số liệu kỹ thuật lượt gọi AI, '
                                  'tối đa 20 bản ghi trong 30 ngày',
                                  style: chuPhu15,
                                ),
                                trailing: GiayDoIcon(
                                  GiayDoIconType.sau,
                                  size: 20,
                                  color: g.chuPhuDam,
                                ),
                                onTap: () => Navigator.push(
                                  context,
                                  AiChanDoanLogPage.route(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const SectionTitle('Cách tính quẻ'),
                        const SizedBox(height: 10),
                        PaperCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              DropdownButtonFormField<String>(
                                initialValue: _namChiMoc,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Mốc tính năm chi',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'tet',
                                    child: Text('Tết âm lịch (mặc định)'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'lapXuan',
                                    child: Text('Lập Xuân (tiết khí)'),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _namChiMoc = v ?? 'tet'),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tết âm lịch: năm chi đổi từ mùng 1 Tết. '
                                'Lập Xuân: đổi từ thời điểm Lập Xuân.',
                                style: chuPhu15,
                              ),
                              const SizedBox(height: 8),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Tý khuya mở ngày mới'),
                                subtitle: Text(
                                  'Mặc định: giờ Tý 23:00–24:00 vẫn dùng '
                                  'ngày âm của hôm nay.',
                                  style: chuPhu15,
                                ),
                                value: _tyMoNgayMoi,
                                onChanged: (v) =>
                                    setState(() => _tyMoNgayMoi = v),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const SectionTitle('Nguồn và giấy phép'),
                        const SizedBox(height: 10),
                        PaperCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 6,
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: GiayDoIcon(
                                  GiayDoIconType.sach,
                                  size: 24,
                                  color: g.vangDam,
                                ),
                                title: const Text('Nguồn dữ liệu'),
                                subtitle: Text(
                                  'Nguồn, giấy phép và công dụng của từng '
                                  'bộ dữ liệu',
                                  style: chuPhu15,
                                ),
                                trailing: GiayDoIcon(
                                  GiayDoIconType.sau,
                                  size: 20,
                                  color: g.chuPhuDam,
                                ),
                                onTap: () => Navigator.push(
                                  context,
                                  DataCreditsPage.route(),
                                ),
                              ),
                              ListTile(
                                leading: GiayDoIcon(
                                  GiayDoIconType.thongTin,
                                  size: 24,
                                  color: g.vangDam,
                                ),
                                title: const Text('Giấy phép mã nguồn mở'),
                                subtitle: Text(
                                  'Giấy phép của các thư viện dùng trong '
                                  'ứng dụng',
                                  style: chuPhu15,
                                ),
                                trailing: GiayDoIcon(
                                  GiayDoIconType.sau,
                                  size: 20,
                                  color: g.chuPhuDam,
                                ),
                                onTap: () => showLicensePage(
                                  context: context,
                                  applicationName: 'Tinh Quẻ',
                                  applicationVersion: kAppVersion,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        GiayDoPrimaryButton(
                          label: 'Lưu cài đặt',
                          icon: GiayDoIconType.dauLuu,
                          onPressed: _luu,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
