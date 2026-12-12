import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Hai biểu tượng góc phải ở appbar 5 màn gốc của tab (Lịch, Kinh Dịch,
/// Tarot, Tử Vi, Kỳ Môn): Lịch sử + Cài đặt — quyết 12/12/2026 xử lý
/// điểm chặn C2 phản biện. Màn con giữ nguyên appbar riêng (lá số Tử Vi
/// đã có 5 nút, thêm nữa tràn 320dp).
///
/// Lịch sử mở route đẩy `/lichsu` (back quay về tab đang đứng), tiêu đề
/// chung "Lịch sử"; tooltip/semantics "Lịch sử xem quẻ" để không hiểu
/// nhầm là lịch sử riêng của tab đang đứng.
List<Widget> rootAppBarActions(BuildContext context) => [
  IconButton(
    icon: const Icon(Icons.history),
    tooltip: 'Lịch sử xem quẻ',
    onPressed: () => context.push('/lichsu'),
  ),
  IconButton(
    icon: const Icon(Icons.settings),
    tooltip: 'Cài đặt',
    onPressed: () => context.push('/settings'),
  ),
];
