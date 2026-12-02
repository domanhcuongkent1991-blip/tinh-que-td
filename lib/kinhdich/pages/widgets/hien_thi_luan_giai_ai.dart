import 'package:material_ui/material_ui.dart';

import 'package:tinhque/core/ai/ai_luan_giai.dart';

/// Hiển thị output AI luận giải sâu.
///
/// AI trả về JSON theo schema của [KdPrompts.system]; nếu parse được thì hiện
/// từng mục có nhãn. Nếu không parse được (model trả về text thuần, hoặc JSON
/// hỏng) thì hiện nguyên bản — không mất thông tin.
class HienThiLuanGiaiAI extends StatelessWidget {
  const HienThiLuanGiaiAI({super.key, required this.raw});

  /// Chuỗi AI trả về (chưa parse).
  final String raw;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parsed = AiLuanGiai.tryParse(raw);

    if (parsed == null) {
      return Text(raw, style: theme.textTheme.bodyMedium);
    }

    final muc = parsed.mucHienThi;
    if (muc.isEmpty) {
      return Text(raw, style: theme.textTheme.bodyMedium);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final m in muc) ...[
          Text(
            m.nhan,
            style: theme.textTheme.titleSmall
                ?.copyWith(color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 2),
          Text(m.noiDung, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
