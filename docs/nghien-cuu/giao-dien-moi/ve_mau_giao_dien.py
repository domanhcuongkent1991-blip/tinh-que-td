#!/usr/bin/env python3
"""Vẽ mẫu giao diện mới Tinh Quẻ: 2 phong cách x 3 màn hình, mockup điện thoại dọc.
Dữ liệu ngày tháng trong mẫu chỉ là minh họa bố cục, không phải dữ liệu lịch thật.
"""
from PIL import Image, ImageDraw, ImageFont
import math, os

OUT = os.path.dirname(os.path.abspath(__file__))
F = "/usr/share/fonts/truetype/noto/"
def font(name, size): return ImageFont.truetype(F + name, size)
SERIF_B = "NotoSerif-Bold.ttf"; SERIF = "NotoSerif-Regular.ttf"
SANS = "NotoSans-Regular.ttf"; SANS_B = "NotoSans-Bold.ttf"; SANS_M = "NotoSans-Medium.ttf"

W, H = 780, 1680  # 390x840 dp x2

STYLES = {
    "A": dict(name="A — Giấy dó ấm", bg=(243,233,210), card=(251,246,233), ink=(59,42,26),
              muted=(122,106,85), accent=(179,58,43), gold=(192,138,45), line=(222,205,170),
              chip=(243,233,210), good=(46,125,79), bad=(179,58,43)),
    "B": dict(name="B — Đêm chàm vàng kim", bg=(20,27,51), card=(30,39,72), ink=(242,232,207),
              muted=(154,163,192), accent=(217,164,65), gold=(217,164,65), line=(52,64,105),
              chip=(37,48,86), good=(110,205,160), bad=(240,120,100)),
}

def rr(d, box, r, **kw): d.rounded_rectangle(box, radius=r, **kw)
def text(d, xy, s, f, fill, anchor="la"): d.text(xy, s, font=f, fill=fill, anchor=anchor)
def tw(d, s, f): return d.textlength(s, font=f)

def sun_bagua(d, cx, cy, r, st):
    """Mặt trời giữa vòng bát quái thu nhỏ (theo icon đã chọn)."""
    d.ellipse([cx-r, cy-r, cx+r, cy+r], outline=st["accent"], width=max(3, r//14))
    for i in range(8):  # hào bát quái quanh vòng
        a = math.pi/2 - i*math.pi/4
        x, y = cx + (r*0.82)*math.cos(a), cy - (r*0.82)*math.sin(a)
        broken = i in (1, 2, 5, 6)
        L = r*0.20
        dx, dy = -math.sin(a), -math.cos(a)
        if broken:
            for s in (-1, 1):
                d.line([x+dx*L*0.18*s, y+dy*L*0.18*s, x+dx*L*0.5*s, y+dy*L*0.5*s],
                       fill=st["accent"], width=max(3, r//13))
        else:
            d.line([x-dx*L/2, y-dy*L/2, x+dx*L/2, y+dy*L/2], fill=st["accent"], width=max(3, r//13))
    sr = r*0.34
    d.ellipse([cx-sr, cy-sr, cx+sr, cy+sr], fill=(217,84,43))
    for i in range(8):
        a = i*math.pi/4
        d.line([cx+sr*1.25*math.cos(a), cy+sr*1.25*math.sin(a),
                cx+sr*1.7*math.cos(a), cy+sr*1.7*math.sin(a)], fill=(217,84,43), width=max(3, r//15))

def phone(st):
    img = Image.new("RGB", (W, H), st["bg"])
    d = ImageDraw.Draw(img)
    # thanh trạng thái
    text(d, (48, 34), "15:52", font(SANS_M, 34), st["ink"])
    for i in range(4):
        d.rectangle([W-190+i*22, 62-(i+1)*9, W-178+i*22, 62], fill=st["ink"])
    rr(d, [W-92, 38, W-44, 62], 6, outline=st["ink"], width=3)
    d.rectangle([W-88, 42, W-58, 58], fill=st["ink"])
    return img, d

def bottom_nav(d, st, active):
    y = H-150
    d.line([0, y, W, y], fill=st["line"], width=2)
    items = ["Trang chủ", "Lịch", "Lịch sử", "Cài đặt"]
    for i, s in enumerate(items):
        cx = W*(i+0.5)/4
        col = st["accent"] if i == active else st["muted"]
        if i == 0: sun_bagua(d, cx, y+52, 30, {**st, "accent": col})
        elif i == 1:
            rr(d, [cx-28, y+26, cx+28, y+78], 8, outline=col, width=4)
            d.line([cx-28, y+44, cx+28, y+44], fill=col, width=4)
        elif i == 2:
            d.arc([cx-28, y+24, cx+28, y+80], 40, 330, fill=col, width=5)
            d.line([cx, y+52, cx, y+36], fill=col, width=5)
            d.line([cx, y+52, cx+16, y+60], fill=col, width=5)
        else:
            d.ellipse([cx-26, y+26, cx+26, y+78], outline=col, width=4)
            d.ellipse([cx-9, y+43, cx+9, y+61], fill=col)
        text(d, (cx, y+96), s, font(SANS_M if i == active else SANS, 30), col, "ma")

def module_icon(d, cx, cy, kind, st):
    c = st["accent"]; g = st["gold"]
    if kind == "kinhdich":
        for i, broken in enumerate([0,1,0,0,1,0]):
            y = cy-55+i*22
            if broken:
                d.line([cx-52, y, cx-10, y], fill=c, width=9); d.line([cx+10, y, cx+52, y], fill=c, width=9)
            else: d.line([cx-52, y, cx+52, y], fill=c, width=9)
    elif kind == "tarot":
        rr(d, [cx-40, cy-62, cx+40, cy+62], 10, outline=c, width=5)
        d.ellipse([cx-20, cy-38, cx+20, cy+2], outline=g, width=5)
        d.line([cx-24, cy+34, cx+24, cy+34], fill=c, width=5)
    elif kind == "tuvi":
        for i in range(8):
            a = i*math.pi/4
            d.line([cx, cy, cx+58*math.cos(a), cy+58*math.sin(a)], fill=g, width=5)
        d.ellipse([cx-13, cy-13, cx+13, cy+13], fill=c)
    elif kind == "kymon":
        d.ellipse([cx-58, cy-58, cx+58, cy+58], outline=c, width=5)
        d.ellipse([cx-34, cy-34, cx+34, cy+34], outline=g, width=4)
        d.polygon([(cx, cy-52), (cx-13, cy), (cx+13, cy)], fill=c)
    elif kind == "lich":
        rr(d, [cx-52, cy-58, cx+52, cy+58], 10, outline=c, width=5)
        d.line([cx-52, cy-24, cx+52, cy-24], fill=c, width=5)
        text(d, (cx, cy+2), "24", font(SERIF_B, 52), c, "ma")

def home(st):
    img, d = phone(st)
    sun_bagua(d, 104, 168, 56, st)
    text(d, (186, 118), "Tinh Quẻ", font(SERIF_B, 64), st["ink"])
    text(d, (188, 196), "Kinh Dịch · Tarot · Tử Vi · Kỳ Môn", font(SANS, 30), st["muted"])
    # thẻ hôm nay
    rr(d, [44, 272, W-44, 560], 36, fill=st["card"], outline=st["line"], width=2)
    text(d, (84, 308), "HÔM NAY — THỨ BẢY 12/12/2026", font(SANS_M, 30), st["gold"])
    text(d, (84, 356), "24 tháng 10 âm lịch", font(SERIF_B, 58), st["ink"])
    text(d, (84, 434), "Ngày hoàng đạo · Giờ tốt: Thìn, Tỵ, Mùi", font(SANS, 34), st["muted"])
    rr(d, [84, 486, 84+tw(d, "Ngày tốt", font(SANS_M, 32))+56, 542], 28, fill=st["good"])
    text(d, (112, 497), "Ngày tốt", font(SANS_M, 32), (255,255,255))
    text(d, (W-84, 497), "Xem lịch ›", font(SANS_M, 34), st["accent"], "ra")
    # lưới module
    mods = [("kinhdich","Kinh Dịch","Gieo quẻ, Mai Hoa"), ("tarot","Tarot","4 bộ bài, trải bài"),
            ("tuvi","Tử Vi","Lập lá số, tiểu vận"), ("kymon","Kỳ Môn","Chuyển Bàn, Sách Bổ"),
            ("lich","Lịch","Âm dương, ngày tốt xấu")]
    y0 = 604
    for i, (kind, name, sub) in enumerate(mods):
        col, row = i % 2, i // 2
        if i == 4:  # thẻ Lịch rộng hết hàng
            x0, x1, y = 44, W-44, y0+row*252
            rr(d, [x0, y, x1, y+220], 36, fill=st["card"], outline=st["line"], width=2)
            module_icon(d, x0+120, y+110, kind, st)
            text(d, (x0+220, y+52), name, font(SERIF_B, 50), st["ink"])
            text(d, (x0+220, y+122), sub, font(SANS, 33), st["muted"])
            text(d, (x1-48, y+82), "›", font(SANS, 64), st["muted"], "ra")
        else:
            x0 = 44 + col*(W-88+32)//2; x1 = x0 + (W-88-32)//2; y = y0+row*252
            rr(d, [x0, y, x1, y+220], 36, fill=st["card"], outline=st["line"], width=2)
            module_icon(d, x0+84, y+82, kind, st)
            text(d, (x0+40, y+128), name, font(SERIF_B, 46), st["ink"])
            text(d, (x0+40, y+182), sub, font(SANS, 29), st["muted"])
    bottom_nav(d, st, 0)
    return img

def lich_ngay(st):
    img, d = phone(st)
    text(d, (48, 108), "‹", font(SANS, 72), st["ink"])
    text(d, (W/2, 116), "Lịch", font(SERIF_B, 56), st["ink"], "ma")
    # thẻ ngày lớn
    rr(d, [44, 220, W-44, 700], 40, fill=st["card"], outline=st["line"], width=2)
    text(d, (W/2, 262), "THỨ BẢY · 12 THÁNG 12 NĂM 2026", font(SANS_M, 31), st["gold"], "ma")
    text(d, (W/2, 330), "24", font(SERIF_B, 210), st["accent"], "ma")
    text(d, (W/2, 566), "tháng 10 âm lịch · năm Bính Ngọ", font(SANS, 38), st["ink"], "ma")
    text(d, (W/2, 622), "Ngày Giáp Tý · Trực Kiến · Sao Thanh Long", font(SANS, 33), st["muted"], "ma")
    # tốt / kỵ
    y = 744
    for title, col, items in [("Việc nên làm", st["good"], "Khai trương · Xuất hành · Ký kết"),
                              ("Việc nên tránh", st["bad"], "Động thổ · An táng")]:
        rr(d, [44, y, W-44, y+168], 32, fill=st["card"], outline=st["line"], width=2)
        d.ellipse([84, y+44, 116, y+76], fill=col)
        text(d, (140, y+38), title, font(SANS_B, 40), st["ink"])
        text(d, (140, y+96), items, font(SANS, 35), st["muted"])
        y += 196
    # giờ hoàng đạo
    text(d, (48, y+8), "Giờ hoàng đạo", font(SERIF_B, 44), st["ink"]); y += 84
    x = 44
    for g in ["Tý 23–1h", "Sửu 1–3h", "Thìn 7–9h", "Tỵ 9–11h", "Mùi 13–15h", "Tuất 19–21h"]:
        wch = tw(d, g, font(SANS_M, 32)) + 48
        if x + wch > W-44: x = 44; y += 88
        rr(d, [x, y, x+wch, y+68], 34, fill=st["chip"], outline=st["line"], width=2)
        text(d, (x+wch/2, y+14), g, font(SANS_M, 32), st["ink"], "ma")
        x += wch + 20
    y += 116
    rr(d, [44, y, W-44, y+104], 52, fill=st["accent"])
    text(d, (W/2, y+28), "Đặt lịch báo cho ngày này", font(SANS_B, 40),
         (255,255,255) if st is STYLES["A"] else (20,27,51), "ma")
    bottom_nav(d, st, 1)
    return img

def kinh_dich(st):
    img, d = phone(st)
    text(d, (48, 108), "‹", font(SANS, 72), st["ink"])
    text(d, (W/2, 116), "Kinh Dịch", font(SERIF_B, 56), st["ink"], "ma")
    rr(d, [44, 220, W-44, 880], 40, fill=st["card"], outline=st["line"], width=2)
    # quẻ Thủy Hỏa Ký Tế: hào từ dưới lên 1 0 1 0 1 0
    hao = [1,0,1,0,1,0]
    for i, v in enumerate(reversed(hao)):
        y = 320 + i*72
        if v: d.line([W/2-150, y, W/2+150, y], fill=st["ink"], width=22)
        else:
            d.line([W/2-150, y, W/2-34, y], fill=st["ink"], width=22)
            d.line([W/2+34, y, W/2+150, y], fill=st["ink"], width=22)
    text(d, (W/2, 716), "Thủy Hỏa Ký Tế", font(SERIF_B, 62), st["ink"], "ma")
    text(d, (W/2, 798), "Quẻ 63 · Hào 3 động, biến Thủy Lôi Truân", font(SANS, 34), st["muted"], "ma")
    y = 928
    text(d, (48, y), "Luận giải", font(SERIF_B, 44), st["ink"]); y += 76
    for line in ["Việc đã thành hình, giữ vững nếp cũ,",
                 "chớ vội thay đổi. Đề phòng việc nhỏ",
                 "phát sinh ở cuối chặng."]:
        text(d, (48, y), line, font(SANS, 38), st["muted"]); y += 56
    y += 36
    rr(d, [44, y, (W-44-24)//2+44, y+104], 52, outline=st["accent"], width=4)
    text(d, ((44+(W-44-24)//2+44)/2, y+28), "Gieo lại", font(SANS_B, 40), st["accent"], "ma")
    rr(d, [(W+24)//2, y, W-44, y+104], 52, fill=st["accent"])
    text(d, (((W+24)//2+W-44)/2, y+28), "Luận giải AI", font(SANS_B, 40),
         (255,255,255) if st is STYLES["A"] else (20,27,51), "ma")
    bottom_nav(d, st, 0)
    return img

def sheet(key, st, screens):
    sw, sh = 520, 1120
    sheet = Image.new("RGB", (sw*3+160, sh+330), (250,250,248))
    d = ImageDraw.Draw(sheet)
    text(d, (60, 44), f"Phong cách {st['name']}", font(SERIF_B, 58), (40,36,32))
    labels = ["Màn hình chính", "Chi tiết ngày lịch", "Kinh Dịch"]
    for i, (img, lab) in enumerate(zip(screens, labels)):
        small = img.resize((sw, sh), Image.LANCZOS)
        x = 60 + i*(sw+20)
        # khung điện thoại
        rr(d, [x-8, 142, x+sw+8, 150+sh+8], 48, fill=(30,30,34))
        sheet.paste(small, (x, 150))
        text(d, (x+sw/2, 150+sh+34), lab, font(SANS_M, 38), (60,56,52), "ma")
    # bảng màu
    y = 150+sh+110
    x = 60
    for name in ["bg","card","ink","accent","gold","muted"]:
        c = st[name]
        rr(d, [x, y, x+120, y+64], 14, fill=c, outline=(200,200,200), width=2)
        text(d, (x+60, y+78), "#%02X%02X%02X" % c, font(SANS, 26), (90,86,82), "ma")
        x += 150
    text(d, (x+10, y+8), "Chữ: Noto Serif (tiêu đề) + Noto Sans (nội dung)", font(SANS, 32), (60,56,52))
    path = os.path.join(OUT, f"phong-cach-{key.lower()}-xem-truoc.png")
    sheet.save(path)
    return path

if __name__ == "__main__":
    for key, st in STYLES.items():
        screens = [home(st), lich_ngay(st), kinh_dich(st)]
        names = ["trang-chu", "lich-ngay", "kinh-dich"]
        for img, n in zip(screens, names):
            img.save(os.path.join(OUT, f"phong-cach-{key.lower()}-{n}.png"))
        print(sheet(key, st, screens))
