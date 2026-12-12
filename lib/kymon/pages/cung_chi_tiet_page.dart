import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/kymon_dien_giai_repository.dart';
import '../data/kymon_thap_can_khac_ung.dart';
import '../model/kymon_model.dart';
import '../model/kymon_ten.dart';
import 'widgets/o_cung_kymon.dart';

/// Quẻ (ký hiệu bát quái) theo số cung Lạc Thư.
const Map<int, String> _quaiTheoCung = {
  1: '☵',
  2: '☷',
  3: '☳',
  4: '☴',
  5: '—',
  6: '☰',
  7: '☱',
  8: '☶',
  9: '☲',
};

/// Ngũ hành của cung theo số Lạc Thư (lấy theo cung, không theo sao).
const Map<int, String> _hanhTheoCung = {
  1: 'Thủy',
  2: 'Thổ',
  3: 'Mộc',
  4: 'Mộc',
  5: 'Thổ',
  6: 'Kim',
  7: 'Kim',
  8: 'Thổ',
  9: 'Hỏa',
};

/// Chi tiết 1 cung — bottom sheet (thiết kế §4.3).
///
/// Hiện: tiêu đề (tên cung + quẻ + phương + hành + số Lạc Thư), bảng 4 tầng
/// (thần / môn / tinh / can thiên / can địa), dấu hiệu trong cung, ngũ hành
/// của cung/sao/cửa/can, quan hệ can sinh/khắc và diễn giải từng thành
/// phần của cung (bát thần / bát môn / cửu tinh / thiên can — nối
/// 12/12/2026 từ `dien_giai.json` qua [kyMonDienGiaiProvider]; nội dung
/// tự viết, nhãn "tham khảo", chờ chủ nhân duyệt gom — không sửa chữ ở
/// tầng hiển thị này) + mục tra cứu thuật ngữ/Giáp ẩn thu gọn ở cuối.
///
/// Đợt 1 KHÔNG chấm điểm theo mùa; luận theo việc sẽ có sau — sheet ghi
/// rõ phần nào đang chờ, không bịa diễn giải.
class CungChiTietSheet extends ConsumerWidget {
  const CungChiTietSheet({
    super.key,
    required this.cung,
    this.ban,
    this.nhomViec,
    this.moTaViec,
  });

  final CungKyMon cung;

  /// Bàn chứa cung (nếu có) — để hiện đủ cặp khắc ứng liên quan can
  /// giữa (Cầm gửi / trung cung ký Khôn). Null thì chỉ hiện cặp
  /// thiên/địa của chính cung này.
  final KyMonBan? ban;

  /// Nhóm việc đã chọn ở form nhập (rỗng = không chọn).
  final String? nhomViec;

  /// Mô tả việc hỏi (rỗng = không có).
  final String? moTaViec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final so = cung.soCung;
    final coViec =
        (nhomViec != null && nhomViec!.isNotEmpty) ||
        (moTaViec != null && moTaViec!.isNotEmpty);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _tieuDeCung(context),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (cung.soCung == 5)
                Text(
                  'Trung cung chỉ có can địa bàn '
                  '${cung.canDiaBan == null ? '' : tenViet(cung.canDiaBan!)}'
                  ' — không sao, không cửa, không thần.',
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              else ...[
                _hang(
                  context,
                  'Bát thần',
                  cung.than == null ? '—' : tenVietThan(cung.than!),
                ),
                _hang(
                  context,
                  'Bát môn (thiên)',
                  cung.monThienBan == null
                      ? '—'
                      : '${tenVietMon(cung.monThienBan!)} Môn',
                ),
                _hang(
                  context,
                  'Thiên can',
                  cung.canThienBan == null ? '—' : tenViet(cung.canThienBan!),
                ),
                _hang(
                  context,
                  'Cửu tinh (thiên)',
                  cung.tinhThienBan == null
                      ? '—'
                      : tenVietTinh(cung.tinhThienBan!),
                ),
                _hang(
                  context,
                  'Can địa bàn',
                  cung.canDiaBan == null ? '—' : tenViet(cung.canDiaBan!),
                ),
                _hang(
                  context,
                  'Sao địa bàn',
                  cung.tinhDiaBan == null ? '—' : tenVietTinh(cung.tinhDiaBan!),
                ),
                _hang(
                  context,
                  'Cửa địa bàn',
                  cung.monDiaBan == null
                      ? '—'
                      : '${tenVietMon(cung.monDiaBan!)} Môn',
                ),
                if (cung.canGiuaGui != null)
                  _hang(
                    context,
                    'Can giữa gửi tới',
                    'Cầm ${tenViet(cung.canGiuaGui!)}',
                  ),
              ],
              const SizedBox(height: 16),
              Text(
                'Dấu hiệu trong cung',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (cung.dauHieu.isEmpty)
                Text(
                  'Không có dấu hiệu đặc biệt.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final dau in cung.dauHieu)
                      Chip(label: Text(KyMonDauHieuHienThi.nhan[dau] ?? dau)),
                  ],
                ),
              const SizedBox(height: 16),
              Text('Ngũ hành', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _hang(context, 'Hành của cung', _hanhTheoCung[so] ?? ''),
              if (cung.canThienBan != null)
                _hang(
                  context,
                  'Hành can thiên',
                  nguHanhCuaCan(cung.canThienBan!),
                ),
              if (cung.canDiaBan != null)
                _hang(context, 'Hành can địa', nguHanhCuaCan(cung.canDiaBan!)),
              if (cung.canThienBan != null && cung.canDiaBan != null)
                _hang(
                  context,
                  'Quan hệ can',
                  _quanHeCan(cung.canThienBan!, cung.canDiaBan!),
                ),
              const SizedBox(height: 16),
              _mucKhacUng(context),
              const SizedBox(height: 16),
              _mucDienGiai(context, ref),
              if (coViec) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => _xemTheoViec(context),
                  child: const Text('Xem cung này theo việc đã chọn'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Mục Thập Can Khắc Ứng của cung: tên cách + phân loại + ý chính
  /// tự viết; tên cổ (Nhâm/Quý) và dị danh web chỉ hiện ở đây.
  Widget _mucKhacUng(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dong = <DongKhacUng>[];
    final ban = this.ban;
    if (ban != null) {
      dong.addAll(
        bangKhacUngCuaBan(
          ban,
          tenCungTheoSo: tenCung,
          tenCanViet: tenViet,
        ).where(
          (d) =>
              d.soCung == cung.soCung ||
              // Dòng ký trung cung cũng thuộc về cung Khôn 2.
              (d.soCung == 5 && cung.soCung == 2),
        ),
      );
    } else {
      final thien = cung.canThienBan;
      final dia = cung.canDiaBan;
      if (thien != null && dia != null) {
        final toHop = thapCanKhacUng(thien, dia);
        if (toHop != null) {
          dong.add(
            DongKhacUng(
              soCung: cung.soCung,
              nhanViTri: 'Cung ${tenCung(cung.soCung)} ${cung.soCung}',
              toHop: toHop,
            ),
          );
        }
      }
      final canGui = cung.canGiuaGui;
      if (canGui != null && dia != null) {
        final toHop = thapCanKhacUng(canGui, dia);
        if (toHop != null) {
          dong.add(
            DongKhacUng(
              soCung: cung.soCung,
              nhanViTri:
                  'Cầm ${tenViet(canGui)} tại ${tenCung(cung.soCung)} '
                  '${cung.soCung}',
              toHop: toHop,
            ),
          );
        }
      }
    }
    if (dong.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Thập Can Khắc Ứng',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final d in dong)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${tenViet(d.toHop.canThien)} '
                  '${tenViet(d.toHop.canDia)} — ${d.toHop.tenCach} '
                  '(${tenTinhKhacUng(d.toHop.tinh)})',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text('${d.nhanViTri}. ${d.toHop.yChinh}'),
                if (d.toHop.tenCo != null)
                  Text(
                    'Tên cổ: ${d.toHop.tenCo} (tên cũ, app hiện tên '
                    '${d.toHop.tenCach}).',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                if (d.toHop.ghiChu != null)
                  Text(
                    d.toHop.ghiChu!,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        Text(
          'Ý chính chỉ là nền luận — còn tùy môn, sao, thần cùng cung.',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Mục diễn giải từng thành phần của cung + tra cứu thuật ngữ.
  ///
  /// Chữ diễn giải là văn xuôi thường (không cố định textScaler
  /// như ô bàn): cỡ chữ hệ thống lớn thì đoạn văn xuống dòng thêm,
  /// không cắt/tràn — sheet cuộn được. Nạp asset lỗi thì báo rõ
  /// tại chỗ, không chặn xem phần còn lại của sheet.
  Widget _mucDienGiai(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final asyncDg = ref.watch(kyMonDienGiaiProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Diễn giải từng thành phần (tự viết — tham khảo)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        asyncDg.when(
          loading: () => const Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 8),
              Expanded(child: Text('Đang nạp diễn giải…')),
            ],
          ),
          error: (e, _) => Row(
            children: [
              Expanded(
                child: Text(
                  'Chưa nạp được diễn giải.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
              // Thử lại thật: invalidate provider (S5) — đóng/mở
              // sheet không tự nạp lại FutureProvider đang giữ lỗi.
              TextButton(
                onPressed: () => ref.invalidate(kyMonDienGiaiProvider),
                child: const Text('Thử lại'),
              ),
            ],
          ),
          data: (dg) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final e in dg.mucChoCung(cung))
                _mucDienGiaiDon(context, e.nhan, e.muc),
              // 5 thuật ngữ + Giáp ẩn: khái niệm chung của bàn,
              // thu gọn để sheet không dài — bấm mở khi cần tra.
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 8),
                title: const Text(
                  'Thuật ngữ & can Giáp ẩn (cục, nguyên, trực phù, '
                  'trực sử, không vong)',
                ),
                children: [
                  for (final e in dg.mucThuatNguVaGiapAn())
                    _mucDienGiaiDon(context, e.nhan, e.muc),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Một mục diễn giải: nhãn thành phần + tóm tắt + các đoạn.
  /// Hiện nguyên văn từ asset (không sửa nội dung ở tầng UI).
  Widget _mucDienGiaiDon(BuildContext context, String nhan, MucDienGiai muc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nhan, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(muc.tomTat),
          for (final doan in muc.doan) ...[
            const SizedBox(height: 4),
            Text(doan),
          ],
        ],
      ),
    );
  }

  /// Tiêu đề: tên cung + số + quẻ + phương + hành — bỏ phần không có
  /// (trung cung không có quẻ/phương → "Trung cung 5 · Thổ").
  String _tieuDeCung(BuildContext context) {
    final so = cung.soCung;
    final phan = <String>[
      '${tenCung(so)} $so',
      if ((_quaiTheoCung[so] ?? '—') != '—') _quaiTheoCung[so]!,
      if (tenHuong(so) != '—') tenHuong(so),
      _hanhTheoCung[so] ?? '',
    ];
    return phan.where((p) => p.isNotEmpty).join(' · ');
  }

  Widget _hang(BuildContext context, String nhan, String giaTri) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(nhan, style: TextStyle(color: colors.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(
              giaTri,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _quanHeCan(ThienCan thien, ThienCan dia) {
    if (nguHanhCuaCan(thien) == nguHanhCuaCan(dia)) return 'Cùng hành';
    if (canSinhCan(thien, dia)) return 'Can thiên sinh can địa';
    if (canKhacCan(thien, dia)) return 'Can thiên khắc can địa';
    if (canSinhCan(dia, thien)) return 'Can địa sinh can thiên';
    if (canKhacCan(dia, thien)) return 'Can địa khắc can thiên';
    return '—';
  }

  Future<void> _xemTheoViec(BuildContext context) async {
    final viec = [
      if (nhomViec != null && nhomViec!.isNotEmpty) 'Nhóm việc: $nhomViec',
      if (moTaViec != null && moTaViec!.isNotEmpty) 'Mô tả: $moTaViec',
    ].join('\n');
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xem cung theo việc'),
        content: SingleChildScrollView(
          child: Text(
            '$viec\n\nLuận theo việc cho cung này sẽ có sau khi tích hợp '
            'diễn giải.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}

/// Mở bottom sheet chi tiết 1 cung.
Future<void> showCungChiTietSheet(
  BuildContext context,
  CungKyMon cung, {
  KyMonBan? ban,
  String? nhomViec,
  String? moTaViec,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => CungChiTietSheet(
      cung: cung,
      ban: ban,
      nhomViec: nhomViec,
      moTaViec: moTaViec,
    ),
  );
}
