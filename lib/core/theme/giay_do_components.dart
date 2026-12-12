import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Component dùng chung Hướng 1. Các làn chỉ dùng các khối này, không tự
/// chế biến thể màu/thẻ/nút/header riêng.
class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppTheme.scaffoldGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: _VanGiayPainter())),
          child,
        ],
      ),
    );
  }
}

class _VanGiayPainter extends CustomPainter {
  const _VanGiayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.vangDam.withValues(alpha: 0.055)
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;
    final random = math.Random(12012026);
    final soSoi = (size.width * size.height / 8500).clamp(28, 110).round();
    for (var i = 0; i < soSoi; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final dai = 5 + random.nextDouble() * 13;
      final goc = random.nextDouble() * math.pi;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + math.cos(goc) * dai, y + math.sin(goc) * dai),
        paint,
      );
    }
    final cham = Paint()..color = AppTheme.doSon.withValues(alpha: 0.035);
    for (var i = 0; i < soSoi ~/ 2; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        0.7 + random.nextDouble() * 0.8,
        cham,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

enum GiayDoIconType {
  matTroi,
  lich,
  que,
  laBai,
  sao,
  laBan,
  lichSu,
  caiDat,
  chuong,
  doiNgay,
  sach,
  tiaAi,
  dauLuu,
  khoa,
  quayLai,
  truoc,
  sau,
  thongTin,
  muiTenPhai,
}

/// Icon nét mảnh tự vẽ, thay icon generic/vòng tròn giả trong mẫu cũ.
class GiayDoIcon extends StatelessWidget {
  const GiayDoIcon(
    this.type, {
    super.key,
    this.size = 24,
    this.color,
    this.semanticLabel,
  });

  final GiayDoIconType type;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final mau = color ?? IconTheme.of(context).color ?? AppTheme.nauMuc;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        excluding: semanticLabel == null,
        child: CustomPaint(
          size: Size.square(size),
          painter: _GiayDoIconPainter(type, mau),
        ),
      ),
    );
  }
}

class _GiayDoIconPainter extends CustomPainter {
  const _GiayDoIconPainter(this.type, this.color);

  final GiayDoIconType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, s * 0.075)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    Offset o(double x, double y) => Offset(x * s, y * s);
    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(o(x1, y1), o(x2, y2), p);
    void rrect(double x, double y, double w, double h, double r) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * s, y * s, w * s, h * s),
          Radius.circular(r * s),
        ),
        p,
      );
    }

    switch (type) {
      case GiayDoIconType.matTroi:
        canvas.drawCircle(o(0.5, 0.5), s * 0.17, p);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          line(
            0.5 + math.cos(a) * 0.27,
            0.5 + math.sin(a) * 0.27,
            0.5 + math.cos(a) * 0.4,
            0.5 + math.sin(a) * 0.4,
          );
        }
      case GiayDoIconType.lich:
        rrect(0.16, 0.2, 0.68, 0.64, 0.1);
        line(0.16, 0.36, 0.84, 0.36);
        line(0.32, 0.12, 0.32, 0.27);
        line(0.68, 0.12, 0.68, 0.27);
        for (final x in [0.32, 0.5, 0.68]) {
          for (final y in [0.52, 0.68]) {
            canvas.drawCircle(o(x, y), s * 0.025, fill);
          }
        }
      case GiayDoIconType.que:
        for (var i = 0; i < 6; i++) {
          final y = 0.18 + i * 0.13;
          if (i.isOdd) {
            line(0.18, y, 0.43, y);
            line(0.57, y, 0.82, y);
          } else {
            line(0.18, y, 0.82, y);
          }
        }
      case GiayDoIconType.laBai:
        rrect(0.25, 0.12, 0.5, 0.76, 0.09);
        canvas.drawCircle(o(0.5, 0.42), s * 0.1, p);
        line(0.38, 0.68, 0.62, 0.68);
      case GiayDoIconType.sao:
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final a = -math.pi / 2 + i * math.pi / 5;
          final r = i.isEven ? 0.38 : 0.17;
          final pt = o(0.5 + math.cos(a) * r, 0.5 + math.sin(a) * r);
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        path.close();
        canvas.drawPath(path, p);
      case GiayDoIconType.laBan:
        canvas.drawCircle(o(0.5, 0.5), s * 0.36, p);
        final path = Path()
          ..moveTo(s * 0.66, s * 0.34)
          ..lineTo(s * 0.55, s * 0.55)
          ..lineTo(s * 0.34, s * 0.66)
          ..lineTo(s * 0.45, s * 0.45)
          ..close();
        canvas.drawPath(path, p);
        canvas.drawCircle(o(0.5, 0.5), s * 0.035, fill);
      case GiayDoIconType.lichSu:
        canvas.drawArc(
          Rect.fromCircle(center: o(0.52, 0.52), radius: s * 0.34),
          -0.4,
          5.2,
          false,
          p,
        );
        line(0.18, 0.24, 0.2, 0.42);
        line(0.18, 0.24, 0.36, 0.25);
        line(0.52, 0.34, 0.52, 0.53);
        line(0.52, 0.53, 0.66, 0.61);
      case GiayDoIconType.caiDat:
        for (final y in [0.3, 0.5, 0.7]) {
          line(0.16, y, 0.84, y);
        }
        for (final c in [o(0.36, 0.3), o(0.64, 0.5), o(0.42, 0.7)]) {
          canvas.drawCircle(c, s * 0.09, Paint()..color = AppTheme.theNoi);
          canvas.drawCircle(c, s * 0.09, p);
        }
      case GiayDoIconType.chuong:
        final path = Path()
          ..moveTo(s * 0.28, s * 0.72)
          ..lineTo(s * 0.34, s * 0.62)
          ..quadraticBezierTo(s * 0.34, s * 0.3, s * 0.5, s * 0.24)
          ..quadraticBezierTo(s * 0.66, s * 0.3, s * 0.66, s * 0.62)
          ..lineTo(s * 0.72, s * 0.72)
          ..close();
        canvas.drawPath(path, p);
        line(0.5, 0.14, 0.5, 0.24);
        canvas.drawArc(
          Rect.fromCircle(center: o(0.5, 0.78), radius: s * 0.09),
          0,
          math.pi,
          false,
          p,
        );
      case GiayDoIconType.doiNgay:
        line(0.2, 0.36, 0.72, 0.36);
        line(0.6, 0.24, 0.73, 0.36);
        line(0.6, 0.48, 0.73, 0.36);
        line(0.8, 0.64, 0.28, 0.64);
        line(0.4, 0.52, 0.27, 0.64);
        line(0.4, 0.76, 0.27, 0.64);
      case GiayDoIconType.sach:
        final path = Path()
          ..moveTo(s * 0.5, s * 0.28)
          ..quadraticBezierTo(s * 0.36, s * 0.18, s * 0.18, s * 0.22)
          ..lineTo(s * 0.18, s * 0.8)
          ..quadraticBezierTo(s * 0.36, s * 0.76, s * 0.5, s * 0.84)
          ..quadraticBezierTo(s * 0.64, s * 0.76, s * 0.82, s * 0.8)
          ..lineTo(s * 0.82, s * 0.22)
          ..quadraticBezierTo(s * 0.64, s * 0.18, s * 0.5, s * 0.28)
          ..close();
        canvas.drawPath(path, p);
        line(0.5, 0.28, 0.5, 0.84);
      case GiayDoIconType.tiaAi:
        final path = Path()
          ..moveTo(s * 0.5, s * 0.12)
          ..quadraticBezierTo(s * 0.56, s * 0.38, s * 0.84, s * 0.46)
          ..quadraticBezierTo(s * 0.58, s * 0.54, s * 0.5, s * 0.82)
          ..quadraticBezierTo(s * 0.42, s * 0.54, s * 0.16, s * 0.46)
          ..quadraticBezierTo(s * 0.44, s * 0.38, s * 0.5, s * 0.12)
          ..close();
        canvas.drawPath(path, p);
        line(0.76, 0.72, 0.76, 0.88);
        line(0.68, 0.8, 0.84, 0.8);
      case GiayDoIconType.dauLuu:
        final path = Path()
          ..moveTo(s * 0.3, s * 0.14)
          ..lineTo(s * 0.7, s * 0.14)
          ..lineTo(s * 0.7, s * 0.86)
          ..lineTo(s * 0.5, s * 0.68)
          ..lineTo(s * 0.3, s * 0.86)
          ..close();
        canvas.drawPath(path, p);
      case GiayDoIconType.khoa:
        rrect(0.24, 0.44, 0.52, 0.42, 0.09);
        canvas.drawArc(
          Rect.fromLTWH(s * 0.34, s * 0.18, s * 0.32, s * 0.38),
          math.pi,
          math.pi,
          false,
          p,
        );
        canvas.drawCircle(o(0.5, 0.64), s * 0.045, fill);
      case GiayDoIconType.quayLai:
        line(0.78, 0.5, 0.28, 0.5);
        line(0.44, 0.32, 0.26, 0.5);
        line(0.44, 0.68, 0.26, 0.5);
      case GiayDoIconType.truoc:
        line(0.62, 0.22, 0.38, 0.5);
        line(0.38, 0.5, 0.62, 0.78);
      case GiayDoIconType.sau:
        line(0.38, 0.22, 0.62, 0.5);
        line(0.62, 0.5, 0.38, 0.78);
      case GiayDoIconType.thongTin:
        canvas.drawCircle(o(0.5, 0.5), s * 0.36, p);
        canvas.drawCircle(o(0.5, 0.32), s * 0.035, fill);
        line(0.5, 0.46, 0.5, 0.7);
      case GiayDoIconType.muiTenPhai:
        line(0.18, 0.5, 0.78, 0.5);
        line(0.6, 0.32, 0.79, 0.5);
        line(0.6, 0.68, 0.79, 0.5);
    }
  }

  @override
  bool shouldRepaint(covariant _GiayDoIconPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.color != color;
}

class GiayDoIconButton extends StatelessWidget {
  const GiayDoIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
  });

  final GiayDoIconType icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        selected: selected,
        label: tooltip,
        onTap: onPressed,
        child: ExcludeSemantics(
          child: Material(
            color: selected ? g.theChon : g.theNoi.withValues(alpha: 0.78),
            shape: CircleBorder(side: BorderSide(color: g.vienThe)),
            shadowColor: g.bongAm,
            elevation: 1,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox.square(
                dimension: 48,
                child: Center(
                  child: GiayDoIcon(
                    icon,
                    size: 23,
                    color: onPressed == null
                        ? g.chuPhu.withValues(alpha: 0.45)
                        : selected
                        ? g.doSon
                        : g.nauMuc,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header màn gốc: dấu mặt trời + tiêu đề trái + dòng phụ + hành động tròn.
class RootHeader extends StatelessWidget {
  const RootHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.onBack,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final theme = Theme.of(context);
    final hep = MediaQuery.sizeOf(context).width < 360;
    return Padding(
      padding: EdgeInsets.fromLTRB(hep ? 14 : 18, 10, hep ? 14 : 18, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBack != null) ...[
            GiayDoIconButton(
              icon: GiayDoIconType.quayLai,
              tooltip: 'Quay lại',
              onPressed: onBack,
            ),
            const SizedBox(width: 10),
          ] else if (!hep) ...[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: g.theNoi.withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: g.vienThe),
                boxShadow: [
                  BoxShadow(
                    color: g.bongAm,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: GiayDoIcon(
                  GiayDoIconType.matTroi,
                  size: 27,
                  color: g.doSon,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, maxLines: 2, style: theme.textTheme.headlineSmall),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: hep ? 2 : 1,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13.5,
                      color: g.chuPhuDam,
                    ),
                  ),
              ],
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: 8), action],
        ],
      ),
    );
  }
}

class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.hero = false,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool hero;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final radius = BorderRadius.circular(hero ? 26 : AppTheme.boGocThe);
    final decoration = BoxDecoration(
      color: hero ? null : g.the,
      gradient: hero ? AppTheme.heroGradient : null,
      borderRadius: radius,
      border: Border.all(color: hero ? g.vienDam : g.vienThe),
      boxShadow: [
        BoxShadow(color: g.bongAm, blurRadius: 16, offset: const Offset(0, 6)),
      ],
    );
    Widget noiDung = Padding(padding: padding, child: child);
    if (hero) {
      noiDung = Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: g.vienThe.withValues(alpha: 0.72)),
        ),
        child: noiDung,
      );
    }
    final card = DecoratedBox(
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null
            ? noiDung
            : InkWell(borderRadius: radius, onTap: onTap, child: noiDung),
      ),
    );
    if (semanticLabel == null) return card;
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      child: ExcludeSemantics(child: card),
    );
  }
}

class HeroPaperCard extends StatelessWidget {
  const HeroPaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => PaperCard(
    hero: true,
    padding: padding,
    onTap: onTap,
    semanticLabel: semanticLabel,
    child: child,
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          height: 24,
          margin: const EdgeInsets.only(top: 1, right: 10),
          decoration: BoxDecoration(
            color: g.vangNghe,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?trailing,
      ],
    );
  }
}

/// Nhãn trạng thái không bấm được; không giả dạng nút.
class StatusLabel extends StatelessWidget {
  const StatusLabel({
    super.key,
    required this.text,
    this.color,
    this.filled = false,
    this.compact = false,
  });

  final String text;
  final Color? color;
  final bool filled;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final mau = color ?? g.nauMuc;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 6 : 7,
      ),
      decoration: BoxDecoration(
        color: filled ? mau : g.theNoi.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: filled ? mau : g.vienDam),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: AppTheme.bodyFont,
          fontSize: compact ? 13.5 : 14,
          height: 20 / (compact ? 13.5 : 14),
          fontWeight: FontWeight.w600,
          color: filled ? Colors.white : mau,
        ),
      ),
    );
  }
}

class GiayDoPrimaryButton extends StatelessWidget {
  const GiayDoPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final GiayDoIconType? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final enabled = onPressed != null && !loading;
    // ExcludeSemantics: nhãn chỉ đọc một lần (label ở đây), chữ
    // Text bên trong không đọc lặp; onTap giữ hành động cho
    // trình đọc màn hình (soát 2010).
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: enabled ? onPressed : null,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: enabled ? AppTheme.primaryGradient : null,
            color: enabled ? null : g.chuPhu.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(AppTheme.boGocNut),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: g.bongAm,
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppTheme.boGocNut),
              onTap: enabled ? onPressed : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 54),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (loading)
                        const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      else if (icon != null)
                        GiayDoIcon(icon!, size: 21, color: Colors.white),
                      if (loading || icon != null) const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppTheme.bodyFont,
                            fontSize: 15,
                            height: 22 / 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GiayDoSecondaryButton extends StatelessWidget {
  const GiayDoSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final GiayDoIconType? icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: icon == null
          ? const SizedBox.shrink()
          : GiayDoIcon(icon!, size: 21, color: context.giayDo.nauMuc),
      label: Text(label, textAlign: TextAlign.center),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(88, 54),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      ),
    );
  }
}

class PrivacyNote extends StatelessWidget {
  const PrivacyNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: GiayDoIcon(GiayDoIconType.khoa, size: 19, color: g.vangDam),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontSize: 13.5, height: 20 / 13.5),
          ),
        ),
      ],
    );
  }
}

class EmptyPaperState extends StatelessWidget {
  const EmptyPaperState({
    super.key,
    required this.title,
    required this.message,
    this.action,
  });

  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return PaperCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GiayDoIcon(
            GiayDoIconType.matTroi,
            size: 38,
            color: context.giayDo.vangDam,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.giayDo.chuPhuDam),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}
