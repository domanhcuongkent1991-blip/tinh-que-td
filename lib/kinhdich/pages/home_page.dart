import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tinhque/core/history/history_provider.dart';
import 'package:tinhque/core/nav/root_appbar_actions.dart';
import 'package:tinhque/core/theme/app_theme.dart';
import 'package:tinhque/core/theme/giay_do_components.dart';
import 'package:tinhque/kinhdich/kinhdich_controller.dart';

import 'package:tinhque/kinhdich/model/ket_qua_gieo.dart';

import 'gieo_page.dart';
import 'ket_qua_page.dart';

/// Màn gốc Kinh Dịch — thẻ Gieo quẻ nổi + 2 thẻ Tarot/Tử Vi + quẻ gần nhất.
/// Thẻ trỏ chéo module GIỮ NGUYÊN theo quyết 12/12/2026 (phản biện 1.1:
/// không tự "dọn" theo mẫu trang chủ đã bỏ).
class KinhdichHomePage extends ConsumerWidget {
  const KinhdichHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rong = MediaQuery.sizeOf(context).width;
    final le = rong >= 380 ? 18.0 : 14.0;
    return Scaffold(
      body: Column(
        children: [
          RootHeader(
            title: 'Kinh Dịch',
            subtitle: 'Mai Hoa Dịch Số',
            actions: rootAppBarActions(context),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(le, 4, le, 22),
              children: [
                _GieoBox(
                  onTap: () => Navigator.push(context, GieoPage.route()),
                ),
                const SizedBox(height: 14),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _ModuleCard(
                          icon: GiayDoIconType.laBai,
                          tieuDe: 'Tarot',
                          moTa: 'Rút bài, đọc nghĩa',
                          onTap: () => context.go('/tarot'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ModuleCard(
                          icon: GiayDoIconType.sao,
                          tieuDe: 'Tử Vi',
                          moTa: 'Lập lá số 12 cung',
                          onTap: () => context.go('/tuvi'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionTitle('Quẻ gần nhất'),
                const SizedBox(height: 12),
                const _QueGanNhatCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ "quẻ gần nhất" — lấy bản ghi lịch sử mới nhất.
class _QueGanNhatCard extends ConsumerWidget {
  const _QueGanNhatCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    final listAsync = ref.watch(historyListProvider);

    Widget dangTai() => PaperCard(
      child: Row(
        children: [
          const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Đang tải quẻ gần nhất…',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                height: 22 / 15,
                color: g.chuPhuDam,
              ),
            ),
          ),
        ],
      ),
    );

    return listAsync.when(
      loading: dangTai,
      error: (_, _) => PaperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Không đọc được lịch sử.',
              style: theme.textTheme.titleSmall?.copyWith(color: g.doSon),
            ),
            const SizedBox(height: 4),
            Text(
              'Hãy thử lại sau ít phút. Quẻ đã gieo vẫn nằm trong lịch sử.',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                height: 22 / 15,
                color: g.chuPhuDam,
              ),
            ),
            const SizedBox(height: 12),
            GiayDoSecondaryButton(
              label: 'Thử lại',
              onPressed: () => ref.invalidate(historyListProvider),
            ),
          ],
        ),
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return const EmptyPaperState(
            title: 'Chưa có quẻ nào',
            message:
                'Gieo quẻ đầu tiên, kết quả sẽ tự lưu vào lịch sử '
                'và hiện ở đây.',
          );
        }
        final e = entries.first;
        final allAsync = ref.watch(queAllProvider);
        return allAsync.maybeWhen(
          data: (all64) {
            // Rehydrate như trang Lịch sử: bản ghi hỏng hiện thẻ lỗi,
            // không hiện tên quẻ trống/ngày epoch (mục nhỏ 12).
            KetQuaGieo? ketQua;
            try {
              ketQua = KetQuaGieo.fromJson(e.ketQuaJson, all64);
            } catch (_) {
              ketQua = null;
            }
            if (ketQua == null) {
              return PaperCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bản ghi gần nhất không đọc được.',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: g.doSon,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bạn vẫn gieo quẻ mới được. Bản ghi cũ vẫn giữ '
                      'nguyên trong lịch sử.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        height: 22 / 15,
                        color: g.chuPhuDam,
                      ),
                    ),
                  ],
                ),
              );
            }
            final kq = ketQua;
            final thoiGian =
                '${kq.thoiDiem.day}/${kq.thoiDiem.month}/${kq.thoiDiem.year} '
                '${kq.thoiDiem.hour.toString().padLeft(2, '0')}:'
                '${kq.thoiDiem.minute.toString().padLeft(2, '0')}';
            return PaperCard(
              semanticLabel:
                  'Quẻ gần nhất: ${kq.queGoc.ten}, $thoiGian. '
                  'Xem kết quả gieo',
              onTap: () => Navigator.push(
                context,
                KetQuaPage.route(kq, historyId: e.id),
              ),
              child: Row(
                children: [
                  GiayDoIcon(GiayDoIconType.que, size: 34, color: g.vangDam),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(kq.queGoc.ten, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          thoiGian,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 15,
                            height: 22 / 15,
                            color: g.chuPhuDam,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GiayDoIcon(GiayDoIconType.sau, size: 22, color: g.chuPhuDam),
                ],
              ),
            );
          },
          orElse: dangTai,
        );
      },
    );
  }
}

class _GieoBox extends StatelessWidget {
  const _GieoBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    return HeroPaperCard(
      semanticLabel:
          'Gieo quẻ. Mai Hoa Dịch Số — theo giờ hoặc hai số tùy hứng',
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(18, 20, 14, 20),
      child: Row(
        children: [
          GiayDoIcon(GiayDoIconType.que, size: 44, color: g.doSon),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Gieo quẻ', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  'Mai Hoa Dịch Số — theo giờ hoặc hai số tùy hứng',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    height: 22 / 15,
                    color: g.chuPhuDam,
                  ),
                ),
              ],
            ),
          ),
          GiayDoIcon(GiayDoIconType.sau, size: 24, color: g.chuPhuDam),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.icon,
    required this.tieuDe,
    required this.moTa,
    required this.onTap,
  });

  final GiayDoIconType icon;
  final String tieuDe;
  final String moTa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final g = context.giayDo;
    return PaperCard(
      semanticLabel: '$tieuDe. $moTa',
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GiayDoIcon(icon, size: 34, color: g.doSon),
          const SizedBox(height: 10),
          Text(
            tieuDe,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            moTa,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              height: 22 / 15,
              color: g.chuPhuDam,
            ),
          ),
        ],
      ),
    );
  }
}
