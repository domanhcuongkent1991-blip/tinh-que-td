import 'package:material_ui/material_ui.dart';

import '../app_version.dart';
import '../data_credits/data_credits_page.dart';
import 'settings_repository.dart';

/// Màn Cài đặt — API key (KHÔNG log/in key), base URL, model, mốc năm chi,
/// setting Tý khuya.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.initial});

  /// Cấu hình hiện tại (nếu null → repository tự nạp).
  final AppSettings? initial;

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
    final s = widget.initial ??
        await (await SettingsRepository.open()).load();
    if (!mounted) return;
    setState(() {
      _apiKey.text = s.aiApiKey;
      _baseUrl.text = s.aiBaseUrl;
      _model.text = s.aiModel;
      _namChiMoc = s.namChiMoc;
      _tyMoNgayMoi = s.tyMoNgayMoi;
      _dangTai = false;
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu cài đặt')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: _dangTai
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('AI — luận giải sâu', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Key lưu trong máy, không nhúng sẵn và không gửi đi nơi khác '
                  'trừ nhà cung cấp API bạn chọn. Câu hỏi và nội dung '
                  'quẻ/bài/bàn cũng chỉ gửi tới địa chỉ API đó khi bạn bấm '
                  'nút AI.',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _apiKey,
                  obscureText: _anKey,
                  decoration: InputDecoration(
                    labelText: 'API key',
                    suffixIcon: IconButton(
                      icon: Icon(_anKey ? Icons.visibility : Icons.visibility_off),
                      tooltip: _anKey ? 'Hiện key' : 'Ẩn key',
                      onPressed: () => setState(() => _anKey = !_anKey),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _baseUrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Base URL',
                    hintText: 'https://.../v1',
                    helperText:
                        'Chỉ điền phần gốc, ví dụ https://.../v1 — '
                        'dán thừa /chat/completions vẫn được tự cắt.',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _model,
                  decoration: const InputDecoration(labelText: 'Model'),
                ),
                const SizedBox(height: 24),

                Text('Cách tính quẻ', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _namChiMoc,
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
                  onChanged: (v) => setState(() => _namChiMoc = v ?? 'tet'),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tết âm lịch: năm chi đổi từ mùng 1 Tết. '
                  'Lập Xuân: đổi từ thời điểm Lập Xuân.',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tý khuya mở ngày mới'),
                  subtitle: const Text(
                      'Mặc định: giờ Tý 23:00–24:00 vẫn dùng ngày âm của hôm nay'),
                  value: _tyMoNgayMoi,
                  onChanged: (v) => setState(() => _tyMoNgayMoi = v),
                ),
                const SizedBox(height: 24),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Nguồn dữ liệu'),
                  subtitle: const Text(
                      'Nguồn, license và công dụng của từng bộ dữ liệu'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(context, DataCreditsPage.route()),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Giấy phép mã nguồn mở'),
                  subtitle: const Text(
                      'Giấy phép của các thư viện dùng trong app'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Tinh Quẻ',
                    applicationVersion: kAppVersion,
                  ),
                ),
                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: _luu,
                  icon: const Icon(Icons.save),
                  label: const Text('Lưu cài đặt'),
                ),
              ],
            ),
    );
  }
}
