import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../model/tarot_card.dart';

/// Một lá bài trong bộ — hiển thị mặt lưng (mặt trước khi chưa lật) hoặc
/// mặt lá (mặt trước khi đã lật).
class TarotCardWidget extends StatelessWidget {
  const TarotCardWidget({
    super.key,
    required this.deck,
    required this.cardInDeck,
    required this.anhLung,
    this.nguocLa = false,
    this.width,
    this.onTap,
  });

  final TarotDeck deck;
  final TarotCardInDeck cardInDeck;

  /// Đường dẫn asset của ảnh mặt lưng.
  final String anhLung;

  /// true = lá ngược (xoay 180°).
  final bool nguocLa;

  final double? width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final ratio = deck.kichThuocCao > 0 && deck.kichThuocRong > 0
        ? deck.kichThuocCao / deck.kichThuocRong
        : 1.71;

    final w = width ?? 120;
    final h = w * ratio;

    return Semantics(
      label:
          '${onTap == null ? 'Lá' : 'Xem chi tiết lá'} '
          '${cardInDeck.card.ten}'
          '${nguocLa ? ', lá ngược' : ''}',
      button: onTap != null,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(w * 0.06),
              border: Border.all(color: g.vienDam, width: 1),
              boxShadow: [
                BoxShadow(
                  color: g.bongAm,
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Transform.rotate(
              angle: nguocLa ? 3.141592653589793 : 0,
              child: _DeckImage(
                deck: deck,
                path: cardInDeck.file,
                width: w,
                height: h,
                fallbackIcon: Icons.broken_image_outlined,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hiển thị ảnh theo nguồn: asset (bộ đóng gói sẵn) hoặc file (bộ user thêm).
class _DeckImage extends StatelessWidget {
  const _DeckImage({
    required this.deck,
    required this.path,
    required this.width,
    required this.height,
    required this.fallbackIcon,
  });

  final TarotDeck deck;
  final String path;
  final double width;
  final double height;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final errorBox = ColoredBox(
      color: g.theChon,
      child: Center(
        child: ExcludeSemantics(child: Icon(fallbackIcon, color: g.chuPhuDam)),
      ),
    );

    // Decode đúng kích thước hiển thị thay vì full 480×822 — giảm RAM mỗi lá
    // từ ~1.5 MB xuống theo bề rộng thực tế (thẻ ~120 dp → ~360 px @3x).
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = (width * dpr).round();
    final cacheH = (height * dpr).round();

    if (deck.isBundled) {
      return Image.asset(
        deck.assetPath(path),
        width: width,
        height: height,
        cacheWidth: cacheW,
        cacheHeight: cacheH,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stack) => errorBox,
      );
    }
    final root = deck.thuMucGoc;
    if (root == null) return errorBox;
    return Image.file(
      File(deck.filePath(path)),
      width: width,
      height: height,
      cacheWidth: cacheW,
      cacheHeight: cacheH,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stack) => errorBox,
    );
  }
}

/// Mặt lưng của bộ — dùng chung cho cả 78 lá.
class TarotCardBack extends StatelessWidget {
  const TarotCardBack({super.key, required this.deck, this.width});

  final TarotDeck deck;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final g = context.giayDo;
    final ratio = deck.kichThuocCao > 0 && deck.kichThuocRong > 0
        ? deck.kichThuocCao / deck.kichThuocRong
        : 1.71;
    final w = width ?? 120;
    final h = w * ratio;

    // Mặt lưng là hình trang trí; nhãn đọc màn hình do nơi chứa cung cấp.
    return ExcludeSemantics(
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(w * 0.06),
          border: Border.all(color: g.vienDam, width: 1),
          boxShadow: [
            BoxShadow(
              color: g.bongAm,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: _DeckImage(
          deck: deck,
          path: deck.anhLung,
          width: w,
          height: h,
          fallbackIcon: Icons.style_outlined,
        ),
      ),
    );
  }
}
