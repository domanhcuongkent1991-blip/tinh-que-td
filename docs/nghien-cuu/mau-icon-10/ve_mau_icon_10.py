#!/usr/bin/env python3
"""Vẽ 10 mẫu biểu tượng Tinh Quẻ (512px + adaptive fg/bg + ảnh xem trước nhỏ).
Chạy: python3 ve_mau_icon_10.py  (xuất vào cùng thư mục script)"""
import math, os
from PIL import Image, ImageDraw, ImageFont

S = 2048                      # vẽ lớn rồi thu nhỏ cho mịn cạnh
OUT = os.path.dirname(os.path.abspath(__file__))
SERIF_B = "/usr/share/fonts/truetype/noto/NotoSerif-Bold.ttf"
SERIF_BI = "/usr/share/fonts/truetype/noto/NotoSerif-BoldItalic.ttf"
SANS_B = "/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf"

def canvas(color=None):
    return Image.new("RGBA", (S, S), color or (0, 0, 0, 0))

def gradient(top, bottom):
    img = Image.new("RGB", (1, S))
    for y in range(S):
        t = y / S
        img.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return img.resize((S, S)).convert("RGBA")

def star4(d, cx, cy, r, color, waist=0.16):
    pts = []
    for i in range(8):
        ang = math.pi / 2 * (i // 2) + (math.pi / 4 if i % 2 else 0) - math.pi / 2
        rad = r if i % 2 == 0 else r * waist
        pts.append((cx + rad * math.cos(ang), cy + rad * math.sin(ang)))
    d.polygon(pts, fill=color)

def hao(d, cx, y, w, h, color, broken=False):
    if not broken:
        d.rounded_rectangle([cx - w/2, y - h/2, cx + w/2, y + h/2], h/2, fill=color)
    else:
        gap = w * 0.16
        d.rounded_rectangle([cx - w/2, y - h/2, cx - gap/2, y + h/2], h/2, fill=color)
        d.rounded_rectangle([cx + gap/2, y - h/2, cx + w/2, y + h/2], h/2, fill=color)

# ---------- 10 mẫu: (tên, nền, vẽ tiền cảnh) ----------
def m1_fg(d):  # Thư pháp chữ Quẻ + triện đỏ
    f = ImageFont.truetype(SERIF_BI, 980)
    d.text((S/2, S/2 - 60), "Quẻ", font=f, fill=(26, 26, 46, 255), anchor="mm")
    d.rounded_rectangle([S*0.70, S*0.68, S*0.84, S*0.82], 36, fill=(192, 57, 43, 255))
    f2 = ImageFont.truetype(SERIF_B, 190)
    d.text((S*0.77, S*0.755), "Q", font=f2, fill=(245, 239, 224, 255), anchor="mm")

def m2_fg(d):  # La bàn Kỳ Môn
    cx = cy = S/2; R = S*0.40; gold = (232, 197, 109, 255)
    d.ellipse([cx-R, cy-R, cx+R, cy+R], outline=gold, width=46)
    d.ellipse([cx-R*0.78, cy-R*0.78, cx+R*0.78, cy+R*0.78], outline=gold, width=18)
    for i in range(8):
        a = math.pi/4 * i
        r1, r2 = R*0.80, R*0.97
        d.line([cx+r1*math.cos(a), cy+r1*math.sin(a), cx+r2*math.cos(a), cy+r2*math.sin(a)],
               fill=gold, width=34)
    d.polygon([(cx, cy-R*0.72), (cx+R*0.13, cy), (cx-R*0.13, cy)], fill=(214, 69, 65, 255))
    d.polygon([(cx, cy+R*0.72), (cx+R*0.13, cy), (cx-R*0.13, cy)], fill=(245, 245, 240, 255))
    d.ellipse([cx-70, cy-70, cx+70, cy+70], fill=gold)

def m3_fg(d):  # Lá bài Tarot + hào quẻ
    card = canvas(); cd = ImageDraw.Draw(card)
    w, h = S*0.52, S*0.74; x0, y0 = (S-w)/2, (S-h)/2
    cd.rounded_rectangle([x0, y0, x0+w, y0+h], 90, fill=(250, 243, 226, 255),
                         outline=(201, 162, 39, 255), width=26)
    star4(cd, S/2, S*0.40, S*0.15, (201, 162, 39, 255))
    for i, br in enumerate([False, True, False]):
        hao(cd, S/2, S*(0.63 + 0.085*i), S*0.30, 62, (94, 35, 52, 255), br)
    return card.rotate(8, resample=Image.BICUBIC, center=(S/2, S/2))

def m4_fg(d):  # Sao Tử Vi trời đêm
    star4(d, S*0.50, S*0.44, S*0.30, (250, 204, 21, 255))
    for (x, y, r) in [(0.20,0.22,52),(0.82,0.20,40),(0.76,0.72,46),(0.24,0.78,36),(0.62,0.85,30)]:
        star4(d, S*x, S*y, r, (226, 232, 255, 255))
    d.arc([S*0.30, S*0.62, S*0.70, S*0.92], 15, 165, fill=(148, 184, 255, 255), width=30)

def m5_fg(d):  # Ba đồng xu gieo quẻ
    gold, edge = (240, 193, 75, 255), (176, 132, 30, 255)
    for (cx, cy) in [(0.36, 0.40), (0.64, 0.40), (0.50, 0.66)]:
        cx, cy, R = S*cx, S*cy, S*0.205
        d.ellipse([cx-R, cy-R, cx+R, cy+R], fill=gold, outline=edge, width=30)
        d.ellipse([cx-R*0.78, cy-R*0.78, cx+R*0.78, cy+R*0.78], outline=edge, width=16)
        q = R*0.34
        d.rectangle([cx-q, cy-q, cx+q, cy+q], fill=(16, 92, 74, 255), outline=edge, width=20)

def m6_fg(d):  # Vòng bát quái hiện đại
    cx = cy = S/2; ink = (24, 24, 32, 255)
    for k in range(8):
        a = math.pi/4 * k - math.pi/2
        gx, gy = cx + S*0.335*math.cos(a), cy + S*0.335*math.sin(a)
        for j in range(3):
            broken = (k >> j) & 1 == 0
            # hào xoay theo hướng bán kính: vẽ trên lớp riêng rồi xoay
            layer = canvas(); ld = ImageDraw.Draw(layer)
            hao(ld, S/2, S/2 + (j-1)*105, 330, 66, ink, broken)
            layer = layer.rotate(-math.degrees(a) - 90, resample=Image.BICUBIC, center=(S/2, S/2))
            d._image.alpha_composite(layer, (int(gx - S/2), int(gy - S/2)))
    d.ellipse([cx-95, cy-95, cx+95, cy+95], fill=(192, 57, 43, 255))

def m7_fg(d):  # Chữ TQ lồng nhau
    f = ImageFont.truetype(SERIF_B, 1250)
    d.text((S*0.40, S*0.50), "T", font=f, fill=(232, 197, 109, 255), anchor="mm")
    d.text((S*0.63, S*0.54), "Q", font=f, fill=(245, 245, 240, 235), anchor="mm")

def m8_fg(d):  # Mặt trăng + hào
    moon = canvas(); md = ImageDraw.Draw(moon)
    md.ellipse([S*0.28, S*0.10, S*0.72, S*0.54], fill=(252, 231, 176, 255))
    md.ellipse([S*0.40, S*0.06, S*0.80, S*0.50], fill=(0, 0, 0, 0))
    # khoét trăng khuyết bằng mặt nạ
    mask = Image.new("L", (S, S), 255); mk = ImageDraw.Draw(mask)
    mk.ellipse([S*0.42, S*0.05, S*0.84, S*0.51], fill=0)
    moon.putalpha(mask)
    d._image.alpha_composite(moon)
    star4(d, S*0.74, S*0.30, 95, (250, 204, 21, 255))
    for i, br in enumerate([True, False, True]):
        hao(d, S/2, S*(0.68 + 0.10*i), S*0.44, 78, (226, 232, 255, 255), br)

def m9_fg(d):  # Đèn lồng
    cx = S/2
    d.line([cx, S*0.06, cx, S*0.16], fill=(232, 197, 109, 255), width=26)
    d.rounded_rectangle([cx-190, S*0.15, cx+190, S*0.21], 30, fill=(201, 162, 39, 255))
    body = [cx-S*0.27, S*0.20, cx+S*0.27, S*0.74]
    d.ellipse(body, fill=(238, 108, 42, 255))
    for t in (-0.66, -0.33, 0.0, 0.33, 0.66):     # gân đèn
        rx = S*0.27*abs(t)
        d.arc([cx-rx if t else cx-4, S*0.20, cx+rx if t else cx+4, S*0.74],
              90, 270, fill=(176, 62, 24, 255), width=20)
        d.arc([cx-rx if t else cx-4, S*0.20, cx+rx if t else cx+4, S*0.74],
              270, 90, fill=(176, 62, 24, 255), width=20)
    f = ImageFont.truetype(SERIF_B, 430)
    d.text((cx, S*0.475), "Quẻ", font=f, fill=(255, 243, 214, 255), anchor="mm")
    d.rounded_rectangle([cx-190, S*0.73, cx+190, S*0.79], 30, fill=(201, 162, 39, 255))
    for dx in (-110, -55, 0, 55, 110):            # tua rua
        d.line([cx+dx, S*0.79, cx+dx*1.25, S*0.93], fill=(232, 197, 109, 255), width=30)

def m10_fg(d):  # Tối giản hình học
    ink = (20, 20, 20, 255); cx = cy = S/2; R = S*0.34
    d.pieslice([cx-R, cy-R, cx+R, cy+R], 90, 270, fill=ink)          # nửa vòng tròn
    d.polygon([(cx, cy-R), (cx+R*0.95, cy+R*0.8), (cx, cy+R*0.8)], fill=ink)  # tam giác
    d.ellipse([cx+R*0.28, cy-R*0.55, cx+R*0.62, cy-R*0.21], fill=(245, 158, 11, 255))

MAU = [
    ("mau-01-thu-phap-que",  lambda: canvas((245, 239, 224, 255)), m1_fg),
    ("mau-02-la-ban-ky-mon", lambda: gradient((8, 74, 80), (4, 40, 48)), m2_fg),
    ("mau-03-la-bai-tarot",  lambda: gradient((94, 35, 52), (58, 18, 34)), None),
    ("mau-04-sao-tu-vi",     lambda: gradient((10, 18, 58), (24, 10, 54)), m4_fg),
    ("mau-05-gieo-xu",       lambda: gradient((16, 92, 74), (8, 58, 46)), m5_fg),
    ("mau-06-bat-quai-hien-dai", lambda: canvas((250, 250, 247, 255)), m6_fg),
    ("mau-07-chu-tq",        lambda: canvas((28, 28, 34, 255)), m7_fg),
    ("mau-08-trang-hao",     lambda: gradient((30, 27, 75), (15, 12, 45)), m8_fg),
    ("mau-09-den-long",      lambda: gradient((127, 29, 29), (69, 10, 10)), m9_fg),
    ("mau-10-hinh-hoc",      lambda: canvas((245, 158, 11, 255)), m10_fg),
]

def main():
    icons = []
    for name, bg_fn, fg_fn in MAU:
        bg = bg_fn()
        fg = m3_fg(None) if fg_fn is None else canvas()
        if fg_fn is not None:
            fg_fn(ImageDraw.Draw(fg))
        full = bg.copy(); full.alpha_composite(fg)
        full.resize((512, 512), Image.LANCZOS).save(f"{OUT}/{name}-512.png")
        bg.resize((512, 512), Image.LANCZOS).save(f"{OUT}/{name}-background-512.png")
        fg.resize((512, 512), Image.LANCZOS).save(f"{OUT}/{name}-foreground-512.png")
        icons.append((name, full.resize((512, 512), Image.LANCZOS)))
        print("xong", name)
    # Ảnh xem trước: 10 cột (mẫu 1–10), hàng trên 72px, hàng dưới 48px, kèm số
    cell, pad, lab = 150, 24, 56
    sheet = Image.new("RGB", (10*cell + pad, 2*cell + lab + pad), (255, 255, 255))
    sd = ImageDraw.Draw(sheet)
    f = ImageFont.truetype(SANS_B, 42)
    for i, (name, icon) in enumerate(icons):
        gx = pad + i*cell
        for row, size in enumerate((72, 48)):
            small = icon.resize((size, size), Image.LANCZOS)
            sheet.paste(small, (gx + (cell-size)//2, pad + row*cell + (cell-size)//2), small)
        sd.text((gx + cell//2, pad + 2*cell + 4), str(i+1), font=f,
                fill=(30, 30, 30), anchor="ma")
    sheet.save(f"{OUT}/xem-truoc-48-72px.png")
    print("xong xem-truoc-48-72px.png")

if __name__ == "__main__":
    main()
