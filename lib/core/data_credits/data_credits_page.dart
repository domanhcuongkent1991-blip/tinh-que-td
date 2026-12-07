import 'package:material_ui/material_ui.dart';

/// Một mục nguồn dữ liệu trong màn "Nguồn dữ liệu".
class DataCredit {
  const DataCredit({
    required this.ten,
    required this.license,
    required this.dungCho,
    required this.url,
  });

  /// Tên nguồn (hiển thị cho người dùng).
  final String ten;

  /// License THỰC TẾ của nguồn đó (không phải license mong muốn).
  final String license;

  /// Nguồn đó dùng cho phần nào của app.
  final String dungCho;

  /// Trang nguồn (nếu có).
  final String url;
}

/// Màn "Nguồn dữ liệu" — liệt kê đúng 9 nguồn app thực sự dùng.
///
/// Khai báo ở đây (không đọc file runtime) để test ghim được số mục và
/// license; nguồn gốc chi tiết nằm ở `data_sources/CREDITS.md` (ngoài git).
class DataCreditsPage extends StatelessWidget {
  const DataCreditsPage({super.key});

  static Route<DataCreditsPage> route() =>
      MaterialPageRoute(builder: (_) => const DataCreditsPage());

  /// Đúng 7 mục — thứ tự cố định để test ghim được.
  static const List<DataCredit> credits = [
    DataCredit(
      ten: 'Nhat Nguyệt (HuggingFace)',
      license: 'CC BY 4.0',
      dungCho: 'Tên quẻ, tên Hán, nhị phân bottom→top, quái trên/hạ, tượng quẻ, '
          'lịch âm lịch 1900–2100, mốc Lập Xuân, giờ hoàng đạo.',
      url: 'https://huggingface.co/datasets/nhatnguyet',
    ),
    DataCredit(
      ten: 'tinix-bazi-pro (GitHub)',
      license: 'không LICENSE — chỉ dùng cho bản cá nhân, không phát hành công khai',
      dungCho: 'Luận giải tiếng Việt theo quẻ (tổng quan, công việc, tài chính, '
          'tình cảm, tinh thần, lời khuyên).',
      url: 'https://github.com/sadboid4/tinix-bazi-pro',
    ),
    DataCredit(
      ten: 'iching-wilhelm-dataset (GitHub)',
      license: 'MIT cho phần đóng gói; text Wilhelm–Baynes 1950 còn bản quyền — '
          'chỉ dùng cho bản cá nhân',
      dungCho: 'Nền dịch cho phần giải thuông của 64 quẻ (đã dịch tiếng Việt '
          'trong app).',
      url: 'https://github.com/adamblvck/iching-wilhelm-dataset',
    ),
    DataCredit(
      ten: 'opencosmos-ai/iching (GitHub)',
      license: 'CC0',
      dungCho: 'Hán văn Chú Dịch (Zhōuyì) đối chiếu khi dịch; nguồn 2 dụng hào '
          'Càn/Khôn cho phase 2.',
      url: 'https://github.com/opencosmos-ai/iching',
    ),
    DataCredit(
      ten: 'vnlunar (pub.dev)',
      license: 'BSD-3-Clause',
      dungCho: 'Tính âm lịch Việt Nam (múi giờ +7) cho phép Mai Hoa Dịch Số.',
      url: 'https://pub.dev/packages/vnlunar',
    ),
    DataCredit(
      ten: 'Cormorant + Inter (Google Fonts)',
      license: 'SIL Open Font License 1.1',
      dungCho: 'Font hiển thị (Cormorant) và font chữ nội dung (Inter).',
      url: 'https://fonts.google.com/',
    ),
    DataCredit(
      ten: 'Kinh Dịch — Ngô Tất Tố (bản dịch giải)',
      license: 'Public domain (tác giả 1893–1954)',
      dungCho: 'Lời quẻ, lời hào, tượng hào, thoán truyện, văn ngôn và các tầng '
          'giải nghĩa cho 64 quẻ.',
      url: 'https://vi.wikisource.org/wiki/Kinh_Dịch',
    ),
    DataCredit(
      ten: 'nhatnguyet/ziwei-knowledge (Hugging Face)',
      license: 'CC BY-NC 4.0 (phi thương mại)',
      dungCho: 'Dữ liệu nghĩa sao, độ sáng, tính chất các chính tinh Tử Vi — '
          'nền đối chiếu khi viết TuViEngine.',
      url: 'https://huggingface.co/datasets/nhatnguyet',
    ),
    DataCredit(
      ten: 'nhatnguyet 0.4.0 (Python package)',
      license: 'MIT (phần mã); dữ liệu nghĩa sao bên trong CC BY-NC 4.0',
      dungCho: 'Quy tắc an sao, Đẩu Quân, độ sáng — dùng tạo 12 ca fixture '
          'đối chiếu cho TuViEngine.',
      url: 'https://huggingface.co/datasets/nhatnguyet',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Nguồn dữ liệu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Tài liệu này dùng dữ liệu từ các nguồn sau:',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          for (final c in credits) ...[
            _CreditCard(credit: c),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          const DisclaimerBanner(),
        ],
      ),
    );
  }
}

class _CreditCard extends StatelessWidget {
  const _CreditCard({required this.credit});

  final DataCredit credit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(credit.ten, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              credit.license,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              credit.dungCho,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Text(
              credit.url,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner miễn trừ trách nhiệm — dùng ở mọi trang kết quả và ở trang credits.
class DisclaimerBanner extends StatelessWidget {
  const DisclaimerBanner({super.key});

  /// Lời miễn trừ đầy đủ (dùng cho test + hiển thị).
  static const String message =
      'Chỉ mang tính tham khảo tinh thần — không phải lời khuyên y tế hay tài chính.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline,
              size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
