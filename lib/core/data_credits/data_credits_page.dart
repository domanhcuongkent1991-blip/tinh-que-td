import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/giay_do_components.dart';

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

  /// Giấy phép THỰC TẾ của nguồn đó (không phải giấy phép mong muốn).
  final String license;

  /// Nguồn đó dùng cho phần nào của app.
  final String dungCho;

  /// Trang nguồn (nếu có).
  final String url;
}

/// Màn "Nguồn dữ liệu" — liệt kê đúng 15 nguồn app thực sự dùng.
///
/// Khai báo ở đây (không đọc file lúc chạy) để test ghim được số mục
/// và giấy phép; nguồn gốc chi tiết nằm ở `data_sources/CREDITS.md`
/// (ngoài git).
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
          'Tên quẻ, tên Hán, mã nhị phân đọc từ hào dưới lên trên, thượng '
          'quái và hạ quái, tượng quẻ, lịch âm 1900–2100, mốc Lập Xuân, '
          'giờ hoàng đạo.',
      url: 'https://huggingface.co/datasets/nhatnguyet',
    ),
    DataCredit(
      ten: 'opencosmos-ai/iching (GitHub)',
      license: 'CC0',
      dungCho:
          'Hán văn Chú Dịch (Zhōuyì) đối chiếu khi dịch; nguồn hai hào '
          'dụng của quẻ Càn và quẻ Khôn.',
      url: 'https://github.com/opencosmos-ai/iching',
    ),
    DataCredit(
      ten: 'vnlunar (pub.dev)',
      license: 'BSD-3-Clause',
      dungCho:
          'Tính âm lịch Việt Nam (giờ Việt Nam, UTC+7) cho phép Mai Hoa '
          'Dịch Số.',
      url: 'https://pub.dev/packages/vnlunar',
    ),
    DataCredit(
      ten: 'Noto Serif + Noto Sans (Google Noto Fonts)',
      license: 'SIL Open Font License 1.1',
      dungCho:
          'Phông tiêu đề (Noto Serif) và phông nội dung (Noto Sans) của '
          'giao diện giấy dó và tiện ích lịch trên màn hình chính (bản rút '
          'gọn Latin và tiếng Việt); các bản tĩnh đóng gói kèm ứng dụng.',
      url: 'https://fonts.google.com/noto',
    ),
    DataCredit(
      ten: 'Kinh Dịch — Ngô Tất Tố (bản dịch giải)',
      license: 'Thuộc phạm vi công cộng (tác giả 1893–1954)',
      dungCho:
          'Lời quẻ, lời hào, tượng hào, thoán truyện, văn ngôn và các tầng '
          'giải nghĩa cho 64 quẻ. Quyền nhân thân: ghi tên tác giả Ngô Tất Tố.',
      url: 'https://vi.wikisource.org/wiki/Kinh_Dịch',
    ),
    DataCredit(
      ten: 'nhatnguyet/ziwei-knowledge (Hugging Face)',
      license:
          'CC BY-NC 4.0 (phi thương mại — chỉ dùng trong ứng dụng miễn phí)',
      dungCho:
          'Diễn giải chính tinh Tử Vi — 2.016 mục (14 sao × 12 chi × 12 cung), '
          'lấy nguyên văn từ bộ dữ liệu. Ứng dụng phát hành miễn phí, '
          'không thu tiền, không quảng cáo, tuân thủ điều kiện phi '
          'thương mại.',
      url: 'https://huggingface.co/datasets/nhatnguyet/ziwei-knowledge',
    ),
    DataCredit(
      ten: 'nhatnguyet 0.4.0 (gói Python)',
      license: 'MIT (phần mã); dữ liệu nghĩa sao bên trong CC BY-NC 4.0',
      dungCho:
          'Quy tắc an sao, Đẩu Quân, độ sáng — dùng tạo 12 ca mẫu đối chiếu '
          'cho bộ máy lập lá số Tử Vi.',
      url: 'https://pypi.org/project/nhatnguyet/',
    ),
    DataCredit(
      ten: 'ziwei_core + ephemeris_lite (pub.dev)',
      license: 'MPL-2.0',
      dungCho: 'Bộ máy lập lá số Tử Vi và tính lịch thiên văn đi kèm.',
      url: 'https://pub.dev/packages/ziwei_core',
    ),
    DataCredit(
      ten: 'Kỳ Môn Độn Giáp — thuật toán Chuyển Bàn – Sách Bổ',
      license: 'Tự viết; đối chiếu bảng cục với arc119226/qimen_dunjia (MIT)',
      dungCho:
          'Lập bàn Kỳ Môn theo giờ xem; đối chiếu 12 bàn lấy từ '
          'tuvivietnam.vn.',
      url: 'https://github.com/arc119226/qimen_dunjia',
    ),
    DataCredit(
      ten: 'Bộ bài Waite–Smith 1910 (Pamela Colman Smith)',
      license:
          'Thuộc phạm vi công cộng (ảnh gốc 1909–1910; tên “Rider-Waite” là '
          'nhãn hiệu của U.S. Games Systems, ứng dụng không dùng tên đó)',
      dungCho:
          'Ảnh 78 lá Tarot và mặt lưng Grimaud 1898 trong bộ mặc định. '
          'Ảnh quét từ bản in Pam-A khoảng 1910, nguồn Wikimedia Commons.',
      url: 'https://commons.wikimedia.org/wiki/Category:Rider-Waite_tarot_deck',
    ),
    DataCredit(
      ten: 'Bộ bài Sơ Khai (ảnh do AI tạo)',
      license:
          'Ảnh do AI tạo theo lệnh của chủ nhân dự án; '
          'hồ sơ nguồn gốc lưu trong tài liệu dự án',
      dungCho: 'Ảnh 78 lá + mặt lưng + nghĩa lá kèm theo bộ bài Việt Sơ Khai.',
      url: '',
    ),
    DataCredit(
      ten: 'Bộ bài Hàng Trống Thăng Long (ảnh do AI tạo)',
      license:
          'Ảnh do AI tạo theo lệnh của chủ nhân dự án; '
          'hồ sơ nguồn gốc lưu trong tài liệu dự án',
      dungCho:
          'Ảnh 78 lá + mặt lưng + nghĩa lá kèm theo bộ bài Việt '
          'Hàng Trống Thăng Long.',
      url: '',
    ),
    DataCredit(
      ten: 'Bộ bài Con đường Tơ lụa — Silk Road Tarot (ảnh do AI tạo)',
      license:
          'Ảnh do AI tạo theo lệnh của chủ nhân dự án, đội dự án sản xuất '
          '12/12/2026; hồ sơ nguồn gốc lưu trong tài liệu dự án',
      dungCho:
          'Ảnh 78 lá + mặt lưng + nghĩa tiếng Việt kèm theo bộ '
          'Con đường Tơ lụa (Silk Road Tarot).',
      url: '',
    ),
    DataCredit(
      ten:
          'Nghĩa Tarot, diễn giải Tử Vi và Kỳ Môn, Thập Can Khắc Ứng '
          '(tự viết)',
      license: 'Tự viết (dự án Tinh Quẻ)',
      dungCho:
          'Nghĩa 78 lá Tarot mặc định; diễn giải 93 mục sao phụ Tử Vi; '
          'diễn giải 40 mục và 2 cách cục Kỳ Môn; ý chính 81 tổ hợp '
          'Thập Can Khắc Ứng tự viết lại từ ý gốc sách cổ (tên cách là '
          'thuật ngữ truyền thống, đối chiếu nguồn trong tài liệu '
          'nghiên cứu của dự án).',
      url: '',
    ),
    DataCredit(
      ten:
          'Font Awesome Free 6.2.0 — biểu tượng ngựa “horse” '
          '(Fonticons Inc.)',
      license: 'CC BY 4.0',
      dungCho:
          'Hình ngựa vàng, dấu hiệu Dịch mã trên bàn Kỳ Môn Độn Giáp '
          '(biểu tượng ngựa dạng đặc, chuyển từ đường vẽ SVG sang hình '
          'vector trong ứng dụng).',
      url: 'https://fontawesome.com/license/free',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final le = MediaQuery.sizeOf(context).width >= 380 ? 18.0 : 14.0;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            RootHeader(
              title: 'Nguồn dữ liệu',
              subtitle: 'Nguồn, giấy phép và công dụng từng bộ dữ liệu',
              onBack: Navigator.canPop(context)
                  ? () => Navigator.maybePop(context)
                  : null,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(le, 4, le, 24),
                children: [
                  Text(
                    'Ứng dụng dùng dữ liệu và tài nguyên từ các nguồn sau '
                    'đây. Giấy phép ghi theo đúng giấy phép thực tế của '
                    'từng nguồn.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  for (final c in credits) ...[
                    _CreditCard(credit: c),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ],
        ),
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
    final g = context.giayDo;
    final chuPhu15 = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 22 / 15,
      color: g.chuPhuDam,
    );
    return PaperCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(credit.ten, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: GiayDoIcon(
                  GiayDoIconType.khoa,
                  size: 18,
                  color: g.vangDam,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Giấy phép: ${credit.license}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    height: 22 / 15,
                    fontWeight: FontWeight.w600,
                    color: g.vangDam,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(credit.dungCho, style: chuPhu15),
          if (credit.url.isNotEmpty) ...[
            const SizedBox(height: 8),
            // Liên kết dài phải xuống dòng được ở 320dp/phóng chữ lớn,
            // không tràn mép thẻ.
            SelectableText(
              credit.url,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13.5,
                height: 20 / 13.5,
                color: g.vangDam,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
