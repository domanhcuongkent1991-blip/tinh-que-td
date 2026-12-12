#!/usr/bin/env python3
"""Vẽ mẫu widget lịch Tinh Quẻ 3 hướng, dữ liệu thật 12/12/2026.
Âm 4/11, Canh Thân, Thanh Long hoàng đạo. Giờ hoàng đạo ngày Thân:
Tý, Sửu, Thìn, Tỵ, Mùi, Tuất. Tết 2027: 06/02/2027, còn 56 ngày."""
from PIL import Image, ImageDraw, ImageFont
import os

OUT = os.path.dirname(os.path.abspath(__file__))
F = "/usr/share/fonts/truetype/noto/"
def font(name, size): return ImageFont.truetype(F + name, size)
SERIF_B = "NotoSerif-Bold.ttf"; SERIF = "NotoSerif-Regular.ttf"
SANS_B = "NotoSans-Bold.ttf"; SANS = "NotoSans-Regular.ttf"; SANS_M = "NotoSans-Medium.ttf"

PAPER=(243,233,210); CARD=(251,246,233); INK=(59,42,26); RED=(179,58,43)
GOLD=(192,138,45); MUTED=(122,103,83); LINE=(222,205,170)
DARK_BG=(46,33,24); DARK_CARD=(58,43,30); CREAM=(243,233,210)

def rr(d, box, r, fill=None, outline=None, w=1):
    d.rounded_rectangle(box, radius=r, fill=fill, outline=outline, width=w)

def text(d, xy, s, f, fill=INK, anchor="la"):
    d.text(xy, s, font=f, fill=fill, anchor=anchor)

def pill(d, cx, cy, s, f, bg, fg):
    tw = d.textlength(s, font=f)
    rr(d, [cx-tw/2-16, cy-20, cx+tw/2+16, cy+20], 20, fill=bg)
    text(d, (cx, cy), s, f, fg, "mm")
    return tw+32

def trien(d, x, y, s=44):
    rr(d, [x, y, x+s, y+s], 8, fill=RED)
    text(d, (x+s/2, y+s/2+1), "Quẻ", font(SERIF_B, 19), (255,250,240), "mm")

def nav(d, x, y, w, ink=INK):
    for cx, ch in [(x+26, "‹"), (x+w-26, "›")]:
        d.ellipse([cx-19, y-19, cx+19, y+19], outline=LINE, width=2)
        text(d, (cx, y-2), ch, font(SANS_B, 30), ink, "mm")

# ---------- Hướng 1: tờ lịch bloc ----------
def h1_42(d, x, y, w=660, h=280):
    rr(d, [x, y, x+w, y+h], 36, fill=CARD, outline=LINE, w=2)
    d.line([x+36, y+58, x+w-36, y+58], fill=LINE, width=2)
    text(d, (x+w/2, y+30), "THỨ BẢY  •  THÁNG 12  •  2026", font(SANS_B, 21), RED, "mm")
    trien(d, x+w-76, y+72)
    text(d, (x+150, y+150), "12", font(SERIF_B, 150), INK, "mm")
    text(d, (x+400, y+96), "Âm lịch 4 tháng 11", font(SANS_B, 30), INK, "mm")
    text(d, (x+400, y+134), "Ngày Canh Thân", font(SANS, 25), MUTED, "mm")
    pill(d, x+400, y+182, "Thanh Long hoàng đạo", font(SANS_B, 22), (232,240,220), (74,102,52))
    rr(d, [x+24, y+h-52, x+w-24, y+h-14], 19, fill=PAPER)
    text(d, (x+w/2, y+h-33), "Giờ tốt:  Tý · Sửu · Thìn · Tỵ · Mùi · Tuất",
         font(SANS_M, 21), INK, "mm")
    nav(d, x, y+150, w)

def h1_22(d, x, y, w=320, h=280):
    rr(d, [x, y, x+w, y+h], 36, fill=CARD, outline=LINE, w=2)
    text(d, (x+w/2, y+34), "THỨ BẢY", font(SANS_B, 21), RED, "mm")
    text(d, (x+w/2, y+128), "12", font(SERIF_B, 120), INK, "mm")
    text(d, (x+w/2, y+200), "Âm 4/11 · Canh Thân", font(SANS_M, 21), MUTED, "mm")
    pill(d, x+w/2, y+242, "Hoàng đạo", font(SANS_B, 20), (232,240,220), (74,102,52))

# ---------- Hướng 2: âm lịch làm chủ ----------
def moon(d, cx, cy, r, dark=False):
    d.ellipse([cx-r, cy-r, cx+r, cy+r], fill=(38,48,74) if not dark else (20,26,44))
    # trăng lưỡi liềm ngày 4 âm: phần sáng bên phải
    d.pieslice([cx-r, cy-r, cx+r, cy+r], start=-72, end=72, fill=(246,222,150))
    d.ellipse([cx-r*0.62, cy-r*0.92, cx+r*0.62, cy+r*0.92],
              fill=(38,48,74) if not dark else (20,26,44))

def h2_42(d, x, y, w=660, h=280):
    rr(d, [x, y, x+w, y+h], 36, fill=CARD, outline=LINE, w=2)
    moon(d, x+104, y+118, 62)
    text(d, (x+104, y+216), "Trăng đầu tháng", font(SANS, 18), MUTED, "mm")
    text(d, (x+268, y+118), "4", font(SERIF_B, 150), INK, "mm")
    text(d, (x+268, y+216), "tháng 11 âm", font(SANS_B, 25), RED, "mm")
    lx = x+372
    text(d, (lx, y+52), "Thứ Bảy, 12/12/2026", font(SANS_B, 27), INK)
    text(d, (lx, y+92), "Canh Thân · Thanh Long", font(SANS, 22), MUTED)
    # tiến độ tháng âm
    rr(d, [lx, y+140, x+w-36, y+156], 8, fill=PAPER)
    rr(d, [lx, y+140, lx+(w-372-36)*4/30, y+156], 8, fill=GOLD)
    text(d, (lx, y+176), "Ngày 4 của tháng âm", font(SANS, 20), MUTED)
    pill(d, lx+118, y+226, "Còn 56 ngày tới Tết", font(SANS_B, 21), RED, (255,250,240))

def h2_22(d, x, y, w=320, h=280):
    rr(d, [x, y, x+w, y+h], 36, fill=CARD, outline=LINE, w=2)
    moon(d, x+74, y+86, 46)
    text(d, (x+208, y+92), "4", font(SERIF_B, 110), INK, "mm")
    text(d, (x+w/2, y+178), "tháng 11 âm · Canh Thân", font(SANS_B, 21), RED, "mm")
    text(d, (x+w/2, y+214), "Thứ Bảy 12/12 dương", font(SANS, 21), MUTED, "mm")
    text(d, (x+w/2, y+248), "Còn 56 ngày tới Tết", font(SANS_B, 20), INK, "mm")

# ---------- Hướng 3: tối giản hiện đại ----------
def h3_42(d, x, y, w=660, h=280, dark=False):
    bg, ink, mut = (DARK_CARD, CREAM, (196,172,140)) if dark else (CARD, INK, MUTED)
    rr(d, [x, y, x+w, y+h], 36, fill=bg, outline=None if dark else LINE, w=2)
    # họa tiết mùa chìm: vòng tròn đồng tâm góc phải
    for r in (110, 78, 46):
        d.ellipse([x+w-130-r, y+16, x+w-130+r, y+16+2*r], outline=GOLD if not dark else (120,92,52), width=2)
    text(d, (x+118, y+118), "12", font(SERIF_B, 140), ink, "mm")
    text(d, (x+118, y+216), "Thứ Bảy", font(SANS_B, 26), RED if not dark else (232,150,130), "mm")
    lx = x+252
    text(d, (lx, y+62), "Âm 4/11 · Canh Thân", font(SANS_B, 28), ink)
    pill(d, lx+104, y+112, "Hoàng đạo", font(SANS_B, 21),
         (232,240,220) if not dark else (64,84,52), (74,102,52) if not dark else (205,230,180))
    text(d, (lx, y+158), "Giờ tốt sắp tới", font(SANS, 20), mut)
    cx = lx
    for s in ["Mùi 13–15", "Tuất 19–21", "Tý 23–1"]:
        f = font(SANS_B, 21); tw = d.textlength(s, font=f)
        rr(d, [cx, y+188, cx+tw+30, y+230], 21, outline=GOLD, w=2)
        text(d, (cx+15, y+209), s, f, ink, "lm")
        cx += tw + 44

def h3_22(d, x, y, w=320, h=280, dark=False):
    bg, ink, mut = (DARK_CARD, CREAM, (196,172,140)) if dark else (CARD, INK, MUTED)
    rr(d, [x, y, x+w, y+h], 36, fill=bg, outline=None if dark else LINE, w=2)
    for r in (72, 46):
        d.ellipse([x+w-96-r, y+14, x+w-96+r, y+14+2*r], outline=GOLD if not dark else (120,92,52), width=2)
    text(d, (x+w/2, y+104), "12", font(SERIF_B, 120), ink, "mm")
    text(d, (x+w/2, y+188), "Âm 4/11 · Canh Thân", font(SANS_M, 21), mut, "mm")
    f = font(SANS_B, 21); s = "Giờ tốt Mùi 13–15"; tw = d.textlength(s, font=f)
    rr(d, [x+w/2-tw/2-16, y+218, x+w/2+tw/2+16, y+258], 20, outline=GOLD, w=2)
    text(d, (x+w/2, y+238), s, f, ink, "mm")

# ---------- khung điện thoại ----------
def phone(img, x, y, dark_wall):
    d = ImageDraw.Draw(img)
    w, h = 740, 980
    rr(d, [x, y, x+w, y+h], 54, fill=(30,42,56) if dark_wall else (214,228,214))
    # họa tiết nền
    for cx, cy, r, c in [(x+620, y+150, 110, (44,60,80) if dark_wall else (196,216,196)),
                         (x+120, y+860, 120, (24,34,48) if dark_wall else (226,236,220))]:
        d.ellipse([cx-r, cy-r, cx+r, cy+r], fill=c)
    text(d, (x+44, y+42), "15:52", font(SANS_B, 30),
         (240,240,240) if dark_wall else INK)
    text(d, (x+w-44, y+42), "Thứ Bảy 12/12", font(SANS_M, 24),
         (220,228,238) if dark_wall else MUTED, "ra")
    # hàng biểu tượng app minh họa dưới widget
    for i in range(4):
        cx = x + 96 + i*182
        rr(d, [cx-42, y+856, cx+42, y+940], 24,
           fill=(255,255,255,60) if not dark_wall else (70,86,104))
    return d

def sheet(title, draw42, draw22, fname, dark_widget=False):
    img = Image.new("RGB", (1640, 1180), (250,248,242))
    d = ImageDraw.Draw(img)
    text(d, (60, 48), title, font(SERIF_B, 40), INK)
    text(d, (60, 102), "Dữ liệu thật 12/12/2026 · âm 4/11 · Canh Thân · Thanh Long hoàng đạo",
         font(SANS, 24), MUTED)
    for i, dark_wall in enumerate([False, True]):
        px = 60 + i*800
        d = phone(img, px, 150, dark_wall)
        text(d, (px+370, 150+990), "Nền sáng" if not dark_wall else "Nền tối",
             font(SANS_B, 24), MUTED, "mm")
        kw = {"dark": True} if (dark_widget and dark_wall) else {}
        try: draw42(d, px+40, 220, **kw)
        except TypeError: draw42(d, px+40, 220)
        try: draw22(d, px+40, 540, **kw)
        except TypeError: draw22(d, px+40, 540)
        text(d, (px+40+320+30, 560), "4×2 ở trên", font(SANS_M, 22), MUTED)
        text(d, (px+40+320+30, 600), "2×2 bên trái", font(SANS_M, 22), MUTED)
    img.save(os.path.join(OUT, fname))
    print(fname, img.size)

sheet("Hướng 1 — Tờ lịch bloc giấy dó", h1_42, h1_22, "huong-1-to-lich-bloc.png")
sheet("Hướng 2 — Âm lịch làm chủ", h2_42, h2_22, "huong-2-am-lich-lam-chu.png")
sheet("Hướng 3 — Giấy dó tối giản hiện đại", h3_42, h3_22,
      "huong-3-toi-gian-hien-dai.png", dark_widget=True)

# ảnh so sánh 3 hướng (nền sáng, chỉ 4×2 + 2×2)
img = Image.new("RGB", (2320, 900), (250,248,242))
d = ImageDraw.Draw(img)
text(d, (60, 46), "So sánh 3 hướng widget lịch Tinh Quẻ", font(SERIF_B, 40), INK)
for i, (name, f42, f22) in enumerate([
        ("1 · Tờ lịch bloc", h1_42, h1_22),
        ("2 · Âm lịch làm chủ", h2_42, h2_22),
        ("3 · Tối giản hiện đại", h3_42, h3_22)]):
    x = 60 + i*760
    text(d, (x, 116), name, font(SANS_B, 30), RED)
    f42(d, x, 170, w=700)
    f22(d, x, 500)
img.save(os.path.join(OUT, "so-sanh-3-huong.png"))
print("so-sanh-3-huong.png", img.size)
