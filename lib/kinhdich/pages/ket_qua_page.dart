import 'package:material_ui/material_ui.dart';

import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';
import 'package:tinhque/kinhdich/model/que.dart';
import 'package:tinhque/kinhdich/pages/widgets/hao_glyph.dart';

import 'que_chi_tiet_page.dart';

/// Màn kết quả gieo: quẻ gốc + hào động + quẻ biến (doc mục 11).
class KetQuaPage extends StatelessWidget {
  const KetQuaPage({super.key, required this.ketQua});

  static Route<KetQuaPage> route(KetQuaGieo ketQua) =>
      MaterialPageRoute(builder: (_) => KetQuaPage(ketQua: ketQua));

  final KetQuaGieo ketQua;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goc = ketQua.queGoc;
    final bien = ketQua.queBien;

    return Scaffold(
      appBar: AppBar(title: const Text('Kết quả gieo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Thời điểm + chế độ + tooltip quy ước
          Row(
            children: [
              Icon(Icons.schedule, size: 16, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${ketQua.thoiDiem.day}/${ketQua.thoiDiem.month}/${ketQua.thoiDiem.year} '
                  '${ketQua.thoiDiem.hour}:${_phut(ketQua.thoiDiem.minute)} • '
                  '${ketQua.cheDo == 'maiHoa' ? 'Mai Hoa theo giờ' : '2 số tùy hứng'}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              Tooltip(
                message: 'Quy ước: năm chi theo Tết âm lịch; Tý khuya (23h–24h) dùng '
                    'ngày âm của ngày hiện tại; tháng nhuận tính theo số tháng thường.',
                triggerMode: TooltipTriggerMode.tap,
                child: Icon(Icons.info_outline,
                    size: 16, color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tên quẻ gốc — serif accent vàng
          Text(
            goc.ten,
            style: theme.textTheme.headlineMedium
                ?.copyWith(color: theme.colorScheme.primary),
          ),
          Text(
            goc.tenHan,
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),

          // Sơ đồ hào: quẻ gốc (hào động highlight) | mũi tên | quẻ biến
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _QueColumn(que: goc, haoDong: ketQua.haoDong, label: 'Hào ${ketQua.haoDong} động'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.arrow_forward,
                    size: 28, color: theme.colorScheme.primary),
              ),
              _QueColumn(que: bien, haoDong: null, label: 'Quẻ biến'),
            ],
          ),
          const SizedBox(height: 20),

          // Tượng
          Text('Tượng', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(goc.giaiImage, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),

          // Đoán giải (tinix VI)
          Text('Đoán giải', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(goc.luanGiai, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 20),

          // Hành động
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                      context, QueChiTietPage.route(goc)),
                  icon: const Icon(Icons.book),
                  label: const Text('Xem chi tiết'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: null, // nối AI ở Task 10 — disable khi chưa có key
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Luận giải sâu (cần key)'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _phut(int m) => m.toString().padLeft(2, '0');
}

/// Cột hào của 1 quẻ — vẽ từ hào 6 xuống hào 1 (trên xuống dưới).
class _QueColumn extends StatelessWidget {
  const _QueColumn({required this.que, required this.haoDong, required this.label});

  final Que que;
  final int? haoDong;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        // `binary` lưu bottom→top: index 0 = hào 1 (dưới), index 5 = hào 6 (trên).
        // Vẽ từ hào 6 xuống hào 1 → hào n ứng với index (n - 1).
        for (var n = 6; n >= 1; n--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: HaoGlyph(
              yang: que.binary[n - 1] == '1',
              dong: haoDong == n,
            ),
          ),
        const SizedBox(height: 6),
        Text(label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        Text(que.ten, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
