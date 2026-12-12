import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Key lưu cờ "người dùng đã đọc & đồng ý miễn trừ trách nhiệm".
///
/// Đặt version trong key để khi nội dung đổi (vd thêm nguồn dữ liệu mới) có
/// thể hỏi lại người dùng bằng key mới thay vì sửa logic.
const String kDaDongYMienTruTrachNhiem = 'da_dong_y_mien_tru_trach_nhien_v1';

/// Cờ đã đồng ý — đọc/ghi trên SharedPreferences.
class DaDongYMienTru {
  const DaDongYMienTru._(this._prefs);

  final SharedPreferences _prefs;

  static Future<DaDongYMienTru> open() async =>
      DaDongYMienTru._(await SharedPreferences.getInstance());

  /// Đã đọc & đồng ý chưa.
  bool get daDongY => _prefs.getBool(kDaDongYMienTruTrachNhiem) ?? false;

  /// Ghi nhận đã đồng ý.
  Future<void> dongY() async {
    await _prefs.setBool(kDaDongYMienTruTrachNhiem, true);
  }
}

/// Cổng chặn lần mở đầu tiên — hiện màn chào + miễn trừ trách nhiệm,
/// chỉ vào app sau khi người dùng bấm "Đồng ý".
///
/// Đặt làm `builder` của MaterialApp.router nên màn chào nằm ngoài router:
/// không điều hướng được, không back được.
class FirstLaunchGate extends StatefulWidget {
  const FirstLaunchGate({super.key, required this.child});

  final Widget child;

  @override
  State<FirstLaunchGate> createState() => _FirstLaunchGateState();
}

class _FirstLaunchGateState extends State<FirstLaunchGate> {
  /// null = đang đọc SharedPreferences → hiện splash, chưa cho vào app.
  bool? _daDongY;

  @override
  void initState() {
    super.initState();
    _doc();
  }

  Future<void> _doc() async {
    try {
      final repo = await DaDongYMienTru.open();
      if (!mounted) return;
      setState(() => _daDongY = repo.daDongY);
    } catch (_) {
      // Đọc cờ lỗi: hiện màn chào thay vì kẹt splash (mục nhỏ 9).
      if (!mounted) return;
      setState(() => _daDongY = false);
    }
  }

  Future<void> _dongY() async {
    try {
      final repo = await DaDongYMienTru.open();
      await repo.dongY();
    } catch (_) {
      // Ghi cờ lỗi: vẫn cho vào app phiên này, lần mở sau hỏi lại —
      // không để nút đồng ý chết im lặng (mục nhỏ 9).
    }
    if (!mounted) return;
    setState(() => _daDongY = true);
  }

  @override
  Widget build(BuildContext context) {
    final daDongY = _daDongY;
    if (daDongY == null) {
      return const _Splash();
    }
    if (daDongY) {
      return widget.child;
    }
    return _ChaoManDau(onDongY: _dongY);
  }
}

/// Splash lúc đọc cờ — tránh nháy nội dung app trước khi biết đã đồng ý.
class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text('Tinh Quẻ', style: theme.textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}

/// Màn chào lần đầu: giới thiệu app + miễn trừ trách nhiệm + nút đồng ý.
class _ChaoManDau extends StatelessWidget {
  const _ChaoManDau({required this.onDongY});

  final Future<void> Function() onDongY;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Icon(Icons.auto_awesome, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'Tinh Quẻ',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Tra cứu Kinh Dịch, Ngô Tất Tố, Tử Vi, Tarot, Kỳ Môn Độn Giáp — '
                  'kèm luận giải sâu bằng AI.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 28),
            Text('Cách tính & nguồn dữ liệu', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Kinh Dịch dùng phương pháp Mai Hoa theo giờ và bốc 2 số tùy hứng; '
              'Ngô Tất Tố tra cứu 64 quẻ kèm 386 lời hào; Tử Vi đọc theo lịch âm; '
              'Tarot rút bài theo trải bài; Kỳ Môn Độn Giáp lập bàn theo giờ. '
              'Toàn bộ dữ liệu nằm sẵn trong máy, không cần mạng.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            _Khung(
              icon: Icons.info_outline,
              tieuDe: 'Miễn trừ trách nhiệm',
              noiDung:
                  'Kết quả tra cứu chỉ mang tính tham khảo tinh thần, dựa trên '
                  'hệ thống triết học cổ truyền — không phải lời khuyên y tế, '
                  'tài chính hay pháp lý. Phần luận giải sâu do AI tạo ra có thể '
                  'sai lệch; hãy tự đối chiếu với sách gốc. Bạn tự chịu trách '
                  'nhiệm về các quyết định dựa trên nội dung này.',
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: onDongY,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Đồng ý và bắt đầu'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Khung thông tin có icon — dùng cho phần miễn trừ trách nhiệm.
class _Khung extends StatelessWidget {
  const _Khung({
    required this.icon,
    required this.tieuDe,
    required this.noiDung,
  });

  final IconData icon;
  final String tieuDe;
  final String noiDung;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(tieuDe, style: theme.textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 8),
          Text(noiDung, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
