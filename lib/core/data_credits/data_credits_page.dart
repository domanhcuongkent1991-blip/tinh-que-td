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

/// Màn "Nguồn dữ liệu" — liệt kê đúng 15 nguồn app thực sự dùng.
///
/// Khai báo ở đây (không đọc file runtime) để test ghim được số mục và
/// license; nguồn gốc chi tiết nằm ở `data_sources/CREDITS.md` (ngoài git).
class DataCreditsPage extends StatelessWidget {
  const DataCreditsPage({super.key});

  static Route<DataCreditsPage> route() =>
      MaterialPageRoute(builder: (_) => const DataCreditsPage());

  /// Đúng 15 mục — thứ tự cố định để test ghim được.
  static const List<DataCredit> credits = [
    DataCredit(
      ten: 'Nhat Nguyệt — dữ liệu Kinh Dịch và âm lịch (nhatnguyet.org)',
      license: 'CC BY 4.0',
      dungCho:
          'Tên quẻ, tên Hán, nhị phân bottom→top, quái trên/hạ, tượng quẻ, '
          'lịch âm lịch 1900–2100, mốc Lập Xuân, giờ hoàng đạo.',
      url: 'https://huggingface.co/datasets/nhatnguyet',
    ),
    DataCredit(
      ten: 'opencosmos-ai/iching (GitHub)',
      license: 'CC0',
      dungCho:
          'Hán văn Chú Dịch (Zhōuyì) đối chiếu khi dịch; nguồn 2 dụng hào '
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
      ten: 'Noto Serif + Noto Sans (Google Noto Fonts)',
      license: 'SIL Open Font License 1.1',
      dungCho:
          'Phông tiêu đề (Noto Serif) và phông nội dung (Noto Sans) của '
          'giao diện giấy dó và widget lịch màn hình chính (bản rút gọn '
          'Latin + tiếng Việt), bản tĩnh Regular/SemiBold/Bold đóng gói kèm app.',
      url: 'https://fonts.google.com/noto',
    ),
    DataCredit(
      ten: 'Kinh Dịch — Ngô Tất Tố (bản dịch giải)',
      license: 'Public domain (tác giả 1893–1954)',
      dungCho:
          'Lời quẻ, lời hào, tượng hào, thoán truyện, văn ngôn và các tầng '
          'giải nghĩa cho 64 quẻ. Quyền nhân thân: ghi tên tác giả Ngô Tất Tố.',
      url: 'https://vi.wikisource.org/wiki/Kinh_Dịch',
    ),
    DataCredit(
      ten: 'nhatnguyet/ziwei-knowledge (Hugging Face)',
      license: 'CC BY-NC 4.0 (phi thương mại — chỉ dùng trong app miễn phí)',
      dungCho:
          'Diễn giải chính tinh Tử Vi — 2.016 mục (14 sao × 12 chi × 12 cung), '
          'lấy nguyên văn từ dataset. App phát hành miễn phí, không thu tiền, '
          'không quảng cáo, tuân thủ điều kiện phi thương mại.',
      url: 'https://huggingface.co/datasets/nhatnguyet/ziwei-knowledge',
    ),
    DataCredit(
      ten: 'nhatnguyet 0.4.0 (Python package)',
      license: 'MIT (phần mã); dữ liệu nghĩa sao bên trong CC BY-NC 4.0',
      dungCho:
          'Quy tắc an sao, Đẩu Quân, độ sáng — dùng tạo 12 ca fixture '
          'đối chiếu cho TuViEngine.',
      url: 'https://pypi.org/project/nhatnguyet/',
    ),
    DataCredit(
      ten: 'ziwei_core + ephemeris_lite (pub.dev)',
      license: 'MPL-2.0',
      dungCho: 'Engine lập lá số Tử Vi và tính lịch thiên văn đi kèm.',
      url: 'https://pub.dev/packages/ziwei_core',
    ),
    DataCredit(
      ten: 'Kỳ Môn Độn Giáp — thuật toán Chuyển Bàn – Sách Bổ',
      license: 'Tự viết; đối chiếu bảng cục với arc119226/qimen_dunjia (MIT)',
      dungCho:
          'Lập bàn Kỳ Môn thời gia; đối chiếu 12 bàn lấy từ tuvivietnam.vn.',
      url: 'https://github.com/arc119226/qimen_dunjia',
    ),
    DataCredit(
      ten: 'Bộ bài Waite–Smith 1910 (Pamela Colman Smith)',
      license:
          'Public domain (ảnh gốc 1909–1910; tên "Rider-Waite" là nhãn hiệu '
          'của U.S. Games Systems, app không dùng tên đó)',
      dungCho:
          'Ảnh 78 lá Tarot + mặt lưng Grimaud 1898 trong bộ mặc định. '
          'Ảnh là scan bản in Pam-A khoảng 1910, nguồn Wikimedia Commons.',
      url: 'https://commons.wikimedia.org/wiki/Category:Rider-Waite_tarot_deck',
    ),
    DataCredit(
      ten: 'Bộ bài Sơ Khai (ảnh do AI tạo)',
      license:
          'Ảnh do AI tạo theo lệnh của chủ nhân dự án; '
          'hồ sơ nguồn gốc: docs/nghien-cuu/ho-so-bo-bai-viet.md',
      dungCho: 'Ảnh 78 lá + mặt lưng + nghĩa lá kèm theo bộ bài Việt Sơ Khai.',
      url: 'Hồ sơ nguồn gốc: docs/nghien-cuu/ho-so-bo-bai-viet.md',
    ),
    DataCredit(
      ten: 'Bộ bài Hàng Trống Thăng Long (ảnh do AI tạo)',
      license:
          'Ảnh do AI tạo theo lệnh của chủ nhân dự án; '
          'hồ sơ nguồn gốc: docs/nghien-cuu/ho-so-bo-bai-viet.md',
      dungCho:
          'Ảnh 78 lá + mặt lưng + nghĩa lá kèm theo bộ bài Việt '
          'Hàng Trống Thăng Long.',
      url: 'Hồ sơ nguồn gốc: docs/nghien-cuu/ho-so-bo-bai-viet.md',
    ),
    DataCredit(
      ten: 'Bộ bài Con đường Tơ lụa — Silk Road Tarot (ảnh do AI tạo)',
      license:
          'Ảnh do AI tạo theo lệnh của chủ nhân dự án, đội dự án sản xuất '
          '12/12/2026; hồ sơ nguồn gốc: '
          'docs/nghien-cuu/ho-so-silk-road-tarot.md',
      dungCho:
          'Ảnh 78 lá + mặt lưng + nghĩa tiếng Việt kèm theo bộ '
          'Con đường Tơ lụa (Silk Road Tarot).',
      url: 'Hồ sơ nguồn gốc: docs/nghien-cuu/ho-so-silk-road-tarot.md',
    ),
    DataCredit(
      ten: 'Nghĩa Tarot 78 lá + diễn giải Tử Vi phụ tinh + diễn giải Kỳ Môn + Thập Can Khắc Ứng (tự viết)',
      license: 'Tự viết (dự án Tinh Quẻ)',
      dungCho:
          'Nghĩa 78 lá Tarot mặc định (assets/data/tarot/laconthe_78_vi.json); '
          'diễn giải 93 mục sao phụ Tử Vi; diễn giải 40 mục + 2 cách cục Kỳ Môn; '
          'ý chính 81 tổ hợp Thập Can Khắc Ứng tự viết lại từ ý gốc sách cổ '
          '(tên cách là thuật ngữ truyền thống, đối chiếu nguồn trong '
          'docs/nghien-cuu/thap-can-khac-ung-tra-cuu.md).',
      url: '',
    ),
    DataCredit(
      ten: 'Font Awesome Free 6.2.0 — icon "horse" (Fonticons Inc.)',
      license: 'CC BY 4.0',
      dungCho:
          'Hình ngựa vàng dấu hiệu Dịch Mã trên bàn Kỳ Môn Độn Giáp '
          '(icon "horse" solid, chuyển từ path SVG sang vector Flutter).',
      url: 'https://fontawesome.com/license/free',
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

