#!/usr/bin/env python3
"""Vẽ 3 mẫu biểu tượng app Tinh Quẻ bằng Python/Pillow (tự vẽ bằng code).

Căn cứ: docs/nghien-cuu/chuan-bi-phat-hanh.md mục 3
  - nền tím đêm #1E1B4B / #0F0F23
  - hào quẻ vàng kim #CA8A04
  - đọc rõ ở kích thước nhỏ (48px/72px), tránh chi tiết nhỏ.

Mỗi mẫu xuất:
  - mau-N-512.png               : ảnh 512x512 bo góc (trình duyệt)
  - mau-N-foreground-512.png    : lớp tiền cảnh adaptive icon (nền trong suốt,
                                  họa tiết nằm trong vùng an toàn ~62% ở giữa)
  - mau-N-background-512.png    : lớp hậu cảnh adaptive icon (nền tím đêm
                                  chuyển sắc, vuông đầy khung — hệ thống tự bo)
Thêm: xem-truoc-kich-thuoc-nho.png — 3 mẫu đặt cạnh nhau ở 48px/72px
(kích thước thật + bản phóng to nearest-neighbor để soi điểm ảnh).

Chưa thay icon app: script này không đụng android/app/src/main/res.
Chạy: python3 ve_mau_icon.py
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent
SS = 4  # hệ số vẽ quá khổ rồi thu nhỏ để cạnh mịn (chống răng cưa)
SIZE = 512

# Bảng màu theo chuan-bi-phat-hanh.md mục 3 / app_theme.dart
BG_TOP = (30, 27, 75)      # #1E1B4B tím đêm
BG_BOTTOM = (15, 15, 35)   # #0F0F23 tím đêm sẫm
GOLD = (202, 138, 4)       # #CA8A04 vàng kim (màu chính của hào)
GOLD_LIGHT = (234, 179, 8)  # #EAB308 vàng sáng — chỉ dùng cho điểm nhấn nhỏ
INDIGO_MID = (49, 46, 129)  # #312E81 tím vừa — nửa âm của âm dương mẫu 2


def gradient_bg(size):
    """Nền tím đêm chuyển sắc dọc #1E1B4B -> #0F0F23."""
    img = Image.new("RGB", (1, size))
    for y in range(size):
        t = y / max(size - 1, 1)
        img.putpixel((0, y), tuple(
            round(BG_TOP[i] + (BG_BOTTOM[i] - BG_TOP[i]) * t) for i in range(3)
        ))
    return img.resize((size, size))


def rounded_mask(size, radius_ratio=0.22):
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size - 1, size - 1],
                        radius=int(size * radius_ratio), fill=255)
    return mask


def bar(d, cx, cy, width, height, solid=True, gap_ratio=0.16, fill=GOLD):
    """Một hào: vạch liền (dương) hoặc vạch đứt (âm), đầu bo tròn."""
    x0, x1 = cx - width / 2, cx + width / 2
    y0, y1 = cy - height / 2, cy + height / 2
    r = height / 2
    if solid:
        d.rounded_rectangle([x0, y0, x1, y1], radius=r, fill=fill)
    else:
        gap = width * gap_ratio
        d.rounded_rectangle([x0, y0, cx - gap / 2, y1], radius=r, fill=fill)
        d.rounded_rectangle([cx + gap / 2, y0, x1, y1], radius=r, fill=fill)


def draw_hexagram(d, size, lines_bottom_to_top, width_ratio, bar_ratio,
                  gap_ratio, center_ratio=0.5):
    """Vẽ quẻ xếp dọc, hào 1 ở dưới cùng như cách lập quẻ."""
    n = len(lines_bottom_to_top)
    width = size * width_ratio
    bar_h = size * bar_ratio
    total_h = n * bar_h + (n - 1) * size * gap_ratio
    top_cy = size * center_ratio - total_h / 2 + bar_h / 2
    for i, solid in enumerate(reversed(lines_bottom_to_top)):
        cy = top_cy + i * (bar_h + size * gap_ratio)
        bar(d, size / 2, cy, width, bar_h, solid=solid)


# ---------------------------------------------------------------- họa tiết
def motif_1(d, size):
    """Mẫu 1 — Quẻ 6 hào Địa Thiên Thái (dưới 3 dương, trên 3 âm).

    Thái = hanh thông, cân bằng âm/dương; 3 vạch liền dưới + 3 vạch đứt trên
    tạo tương phản khối rõ ngay cả ở 48px.
    """
    draw_hexagram(d, size, [1, 1, 1, 0, 0, 0],
                  width_ratio=0.68, bar_ratio=0.078, gap_ratio=0.038)


def motif_2(d, size):
    """Mẫu 2 — Âm dương tối giản trong vòng tròn vàng kim.

    Nửa dương vàng kim #CA8A04, nửa âm tím vừa #312E81 (sáng hơn nền để tách
    khối), hai chấm đảo màu. Vòng tròn ngoài giúp nhận diện dạng tròn.
    """
    cx = cy = size / 2
    R = size * 0.34
    ring_w = size * 0.035
    # đĩa vàng kim lớn làm vòng tròn ngoài (vẽ liền khối, tránh vệt nối cung)
    d.ellipse([cx - R - ring_w, cy - R - ring_w, cx + R + ring_w, cy + R + ring_w],
              fill=GOLD)
    # nền toàn vòng vàng kim rồi phủ nửa âm bên trái
    d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=GOLD)
    d.pieslice([cx - R, cy - R, cx + R, cy + R], start=90, end=270, fill=INDIGO_MID)
    # hai nửa vòng nhỏ tạo đường cong chữ S
    r2 = R / 2
    d.ellipse([cx - r2, cy - R, cx + r2, cy], fill=GOLD)        # trên: vàng lấn trái
    d.ellipse([cx - r2, cy, cx + r2, cy + R], fill=INDIGO_MID)  # dưới: tím lấn phải
    # hai chấm đảo màu
    rd = R * 0.16
    d.ellipse([cx - rd, cy - R / 2 - rd, cx + rd, cy - R / 2 + rd], fill=INDIGO_MID)
    d.ellipse([cx - rd, cy + R / 2 - rd, cx + rd, cy + R / 2 + rd], fill=GOLD)


def motif_3(d, size):
    """Mẫu 3 — Bát quái Ly (liền-đứt-liền) hào thật lớn + điểm nhấn sao.

    Chỉ 3 hào nên hào dày và rộng tối đa -> rõ nhất ở kích thước nhỏ.
    Ly = lửa/sáng; chấm sao 4 cánh vàng sáng ở trên gợi "tinh" (sao).
    """
    draw_hexagram(d, size, [1, 0, 1],
                  width_ratio=0.70, bar_ratio=0.12, gap_ratio=0.08,
                  center_ratio=0.57)
    # sao 4 cánh phía trên quẻ (điểm nhấn "tinh")
    cx, cy = size / 2, size * 0.165
    a = size * 0.068   # bán kính dài
    b = size * 0.02    # bán kính ngắn
    pts = [(cx, cy - a), (cx + b, cy - b), (cx + a, cy), (cx + b, cy + b),
           (cx, cy + a), (cx - b, cy + b), (cx - a, cy), (cx - b, cy - b)]
    d.polygon(pts, fill=GOLD_LIGHT)


MOTIFS = {1: motif_1, 2: motif_2, 3: motif_3}


# ---------------------------------------------------------------- xuất ảnh
def render_icon(n):
    """Ảnh trình duyệt 512x512: nền tím đêm bo góc + họa tiết."""
    s = SIZE * SS
    img = gradient_bg(s).convert("RGBA")
    d = ImageDraw.Draw(img)
    MOTIFS[n](d, s)
    img.putalpha(rounded_mask(s))
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def render_foreground(n):
    """Lớp tiền cảnh adaptive icon: trong suốt, họa tiết thu về vùng an toàn.

    Adaptive icon 108dp, vùng hiển thị chắc chắn ~66dp ở giữa; họa tiết vẽ
    trong khung 62% rồi đặt giữa canvas 512 để không bị mặt nạ hãng máy cắt.
    """
    s = SIZE * SS
    inner = int(s * 0.62)
    layer = Image.new("RGBA", (inner, inner), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    MOTIFS[n](d, inner)
    canvas = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    off = (s - inner) // 2
    canvas.alpha_composite(layer, (off, off))
    return canvas.resize((SIZE, SIZE), Image.LANCZOS)


def render_background():
    """Lớp hậu cảnh adaptive icon: nền tím đêm vuông đầy khung."""
    return gradient_bg(SIZE * SS).resize((SIZE, SIZE), Image.LANCZOS).convert("RGBA")


def render_preview(icons):
    """Bảng xem trước: mỗi mẫu ở 48px và 72px thật + phóng to soi điểm ảnh.

    Nền trái sáng / phải tối để thử cả hai kiểu màn hình chính.
    """
    font_path = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
    font = ImageFont.truetype(font_path, 26)
    font_small = ImageFont.truetype(font_path, 20)

    cols = [("48px (that)", 48, 1), ("72px (that)", 72, 1),
            ("48px phong x4", 48, 4), ("72px phong x3", 72, 3)]
    col_w = [150, 150, 230, 260]
    row_h = 250
    label_w = 130
    header_h = 60
    W = label_w + sum(col_w) + 30
    H = header_h + row_h * 3 + 20

    sheet = Image.new("RGB", (W, H), (245, 245, 247))
    # nửa phải nền tối (2 cột phóng to nằm trên nền tối, 2 cột thật nền sáng)
    dark_x = label_w + col_w[0] + col_w[1]
    ImageDraw.Draw(sheet).rectangle([dark_x, 0, W, H], fill=(24, 24, 32))
    d = ImageDraw.Draw(sheet)

    x = label_w
    for (title, _, _), w in zip(cols, col_w):
        color = (30, 30, 40) if x < dark_x else (235, 235, 240)
        tw = d.textlength(title, font=font_small)
        d.text((x + (w - tw) / 2, 18), title, font=font_small, fill=color)
        x += w

    for row, n in enumerate((1, 2, 3)):
        y0 = header_h + row * row_h
        d.text((24, y0 + row_h / 2 - 16), f"Mau {n}", font=font, fill=(30, 30, 40))
        x = label_w
        for (_, px, zoom), w in zip(cols, col_w):
            small = icons[n].resize((px, px), Image.LANCZOS)
            shown = small.resize((px * zoom, px * zoom), Image.NEAREST) if zoom > 1 else small
            sheet.paste(shown, (int(x + (w - shown.width) / 2),
                                int(y0 + (row_h - shown.height) / 2)), shown)
            x += w
    return sheet


def main():
    icons = {}
    for n in (1, 2, 3):
        icons[n] = render_icon(n)
        icons[n].save(OUT / f"mau-{n}-512.png")
        render_foreground(n).save(OUT / f"mau-{n}-foreground-512.png")
        render_background().save(OUT / f"mau-{n}-background-512.png")
        print(f"mau-{n}: 512 + foreground + background")
    render_preview(icons).save(OUT / "xem-truoc-kich-thuoc-nho.png")
    print("xem-truoc-kich-thuoc-nho.png")


if __name__ == "__main__":
    main()
