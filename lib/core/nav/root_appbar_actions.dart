import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../theme/giay_do_components.dart';

/// Hai nút góc phải ở header 5 màn gốc: Lịch sử + Cài đặt.
/// Vùng chạm mỗi nút đúng 48dp; nhãn ngắn, nhất quán toàn app.
List<Widget> rootAppBarActions(BuildContext context) => [
  GiayDoIconButton(
    icon: GiayDoIconType.lichSu,
    tooltip: 'Lịch sử',
    onPressed: () => context.push('/lichsu'),
  ),
  GiayDoIconButton(
    icon: GiayDoIconType.caiDat,
    tooltip: 'Cài đặt',
    onPressed: () => context.push('/settings'),
  ),
];
