#!/usr/bin/env python3
"""Sinh 10 mau bieu tuong Tinh Que v2 theo quy trinh logo-design:
brief -> luoi 256 -> hinh hoc phang <=3 mau -> kiem kich thuoc nho.
Ve PNG bang PIL sieu mau 4x, xuat kem SVG nguon tuong duong + lop adaptive.
"""
import math, os
from PIL import Image, ImageDraw

OUT = os.path.dirname(os.path.abspath(__file__))
S = 4  # supersample
W = 256 * S

def C(h): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5)) + (255,)

def canvas(bg):
    img = Image.new("RGBA", (W, W), C(bg))
    return img, ImageDraw.Draw(img)

def rr(d, box, r, fill):
    d.rounded_rectangle([v*S for v in box], radius=r*S, fill=C(fill))

def circ(d, cx, cy, r, fill):
    d.ellipse([(cx-r)*S, (cy-r)*S, (cx+r)*S, (cy+r)*S], fill=C(fill))

def ring(d, cx, cy, r, w, fill):
    d.ellipse([(cx-r)*S, (cy-r)*S, (cx+r)*S, (cy+r)*S], outline=C(fill), width=int(w*S))

def bar(d, x, y, w, h, fill):
    rr(d, (x, y, x+w, y+h), h/2, fill)

def poly(d, pts, fill):
    d.polygon([(x*S, y*S) for x, y in pts], fill=C(fill))

def star4(d, cx, cy, r, fill, waist=0.22):
    pts = []
    for i in range(8):
        ang = math.pi/2 * (i/2) - math.pi/2
        rad = r if i % 2 == 0 else r*waist
        pts.append((cx + rad*math.cos(ang), cy + rad*math.sin(ang)))
    poly(d, pts, fill)

def hao(d, cx, cy, w, h, gap, fill, broken):
    # 6 hao tu duoi len, broken = set chi so hao dut (0=duoi cung)
    total = 6*h + 5*gap
    y = cy + total/2 - h
    for i in range(6):
        if i in broken:
            seg = (w - 18) / 2
            bar(d, cx-w/2, y, seg, h, fill)
            bar(d, cx+9, y, seg, h, fill)
        else:
            bar(d, cx-w/2, y, w, h, fill)
        y -= h + gap

ICONS = []

def icon(name, title, bg, fg, draw, svg_body):
    ICONS.append((name, title, bg, fg, draw, svg_body))

# 1 Gieo xu
def d1(d):
    for cx, cy in [(92, 96), (164, 96), (128, 162)]:
        circ(d, cx, cy, 42, "#E9C46A"); circ(d, cx, cy, 34, "#0E6B5C")
        rr(d, (cx-11, cy-11, cx+11, cy+11), 3, "#E9C46A")
icon("01-gieo-xu", "Ba đồng xu gieo quẻ", "#0E6B5C", "#E9C46A", d1, "")

# 2 La ban Ky Mon
def d2(d):
    ring(d, 128, 128, 82, 10, "#E8DCC3")
    for i in range(8):
        a = i*math.pi/4
        x1, y1 = 128+62*math.cos(a), 128+62*math.sin(a)
        x2, y2 = 128+76*math.cos(a), 128+76*math.sin(a)
        d.line([x1*S, y1*S, x2*S, y2*S], fill=C("#E8DCC3"), width=int(8*S))
    poly(d, [(128, 62), (146, 128), (128, 194), (110, 128)], "#C8433C")
    circ(d, 128, 128, 13, "#E8DCC3")
icon("02-la-ban", "La bàn Kỳ Môn", "#123B2A", "#E8DCC3", d2, "")

# 3 Hao Thai
def d3(d):
    hao(d, 128, 128, 128, 17, 13, "#E9C46A", {3, 4, 5})
icon("03-hao-thai", "Sáu hào quẻ Thái", "#232946", "#E9C46A", d3, "")

# 4 Trang sao
def d4(d):
    circ(d, 112, 128, 72, "#F2E6C9")
    circ(d, 146, 108, 62, "#141B34")
    star4(d, 182, 82, 26, "#E9C46A")
    star4(d, 196, 140, 15, "#F2E6C9")
icon("04-trang-sao", "Trăng khuyết và sao", "#141B34", "#F2E6C9", d4, "")

# 5 La bai
def d5(d):
    rr(d, (78, 44, 178, 212), 16, "#F2E6C9")
    circ(d, 128, 112, 34, "#C8433C")
    hao(d, 128, 178, 56, 8, 6, "#5B2333", {1, 4})
icon("05-la-bai", "Lá bài và hào", "#5B2333", "#F2E6C9", d5, "")

# 6 Bat quai vong
def d6(d):
    circ(d, 128, 128, 52, "#1B1B1B")
    d.pieslice([(128-52)*S, (128-52)*S, (128+52)*S, (128+52)*S], 90, 270, fill=C("#FFFFFF"))
    circ(d, 128, 102, 26, "#FFFFFF"); circ(d, 128, 154, 26, "#1B1B1B")
    circ(d, 128, 102, 9, "#1B1B1B"); circ(d, 128, 154, 9, "#FFFFFF")
    for i in range(8):
        a = i*math.pi/4 + math.pi/8
        cx, cy = 128+82*math.cos(a), 128+82*math.sin(a)
        for k in range(3):
            off = (k-1)*13
            x = cx + off*math.cos(a+math.pi/2); y = cy + off*math.sin(a+math.pi/2)
            x2 = x + 16*math.cos(a); y2 = y + 16*math.sin(a)
            d.line([x*S, y*S, x2*S, y2*S], fill=C("#1B1B1B"), width=int(7*S))
icon("06-bat-quai", "Vòng bát quái", "#FFFFFF", "#1B1B1B", d6, "")

# 7 Chu Q hao
def d7(d):
    ring(d, 122, 122, 66, 26, "#F2A93B")
    bar(d, 140, 168, 64, 24, "#F2A93B")
    hao(d, 122, 122, 62, 11, 9, "#F5F0E6", {2, 5})
icon("07-chu-q", "Chữ Q và hào", "#1E1E24", "#F2A93B", d7, "")

# 8 Den long
def d8(d):
    d.ellipse([58*S, 62*S, 198*S, 194*S], fill=C("#E4572E"))
    for x in (92, 128, 164):
        d.arc([(x-34)*S, 62*S, (x+34)*S, 194*S], 90, 270, fill=C("#7A1E1E"), width=int(5*S))
        d.arc([(x-34)*S, 62*S, (x+34)*S, 194*S], 270, 90, fill=C("#7A1E1E"), width=int(5*S))
    rr(d, (104, 44, 152, 62), 6, "#E9C46A"); rr(d, (104, 194, 152, 212), 6, "#E9C46A")
    hao(d, 128, 128, 52, 9, 7, "#FFF3D6", {0, 3})
icon("08-den-long", "Đèn lồng hào quẻ", "#7A1E1E", "#E4572E", d8, "")

# 9 Sao Tu Vi
def d9(d):
    star4(d, 128, 122, 84, "#E9C46A")
    circ(d, 128, 122, 17, "#2A1A4A")
    star4(d, 196, 196, 22, "#F2E6C9"); star4(d, 58, 66, 16, "#F2E6C9")
icon("09-sao-tu-vi", "Sao Tử Vi", "#2A1A4A", "#E9C46A", d9, "")

# 10 Hinh hoc
def d10(d):
    circ(d, 168, 84, 34, "#1B1B1B")
    poly(d, [(36, 208), (118, 92), (200, 208)], "#1B1B1B")
    poly(d, [(118, 92), (152, 140), (118, 140)], "#E9A13B")
    bar(d, 36, 216, 164, 12, "#1B1B1B")
icon("10-hinh-hoc", "Núi và mặt trời tối giản", "#E9A13B", "#1B1B1B", d10, "")

def svg_wrap(bg, title, body):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="256" height="256">'
            f'<title>{title}</title><rect width="256" height="256" fill="{bg}"/>{body}</svg>\n')

# SVG nguon don gian tuong duong (hinh co ban)
SVG_BODIES = {
 "01-gieo-xu": "".join(f'<circle cx="{x}" cy="{y}" r="42" fill="#E9C46A"/><circle cx="{x}" cy="{y}" r="34" fill="#0E6B5C"/><rect x="{x-11}" y="{y-11}" width="22" height="22" rx="3" fill="#E9C46A"/>' for x, y in [(92,96),(164,96),(128,162)]),
 "02-la-ban": '<circle cx="128" cy="128" r="82" fill="none" stroke="#E8DCC3" stroke-width="10"/><polygon points="128,62 146,128 128,194 110,128" fill="#C8433C"/><circle cx="128" cy="128" r="13" fill="#E8DCC3"/>',
 "03-hao-thai": "".join(f'<rect x="64" y="{y}" width="128" height="17" rx="8" fill="#E9C46A"/>' if i < 3 else f'<rect x="64" y="{y}" width="55" height="17" rx="8" fill="#E9C46A"/><rect x="137" y="{y}" width="55" height="17" rx="8" fill="#E9C46A"/>' for i, y in enumerate([197,167,137,107,77,47])),
 "04-trang-sao": '<circle cx="112" cy="128" r="72" fill="#F2E6C9"/><circle cx="146" cy="108" r="62" fill="#141B34"/><polygon points="182,56 188,76 208,82 188,88 182,108 176,88 156,82 176,76" fill="#E9C46A"/>',
 "05-la-bai": '<rect x="78" y="44" width="100" height="168" rx="16" fill="#F2E6C9"/><circle cx="128" cy="112" r="34" fill="#C8433C"/>',
 "06-bat-quai": '<circle cx="128" cy="128" r="52" fill="#1B1B1B"/><path d="M128 76 A52 52 0 0 0 128 180 Z" fill="#FFFFFF"/><circle cx="128" cy="102" r="26" fill="#FFFFFF"/><circle cx="128" cy="154" r="26" fill="#1B1B1B"/><circle cx="128" cy="102" r="9" fill="#1B1B1B"/><circle cx="128" cy="154" r="9" fill="#FFFFFF"/>',
 "07-chu-q": '<circle cx="122" cy="122" r="66" fill="none" stroke="#F2A93B" stroke-width="26"/><rect x="140" y="168" width="64" height="24" rx="12" fill="#F2A93B"/>',
 "08-den-long": '<ellipse cx="128" cy="128" rx="70" ry="66" fill="#E4572E"/><rect x="104" y="44" width="48" height="18" rx="6" fill="#E9C46A"/><rect x="104" y="194" width="48" height="18" rx="6" fill="#E9C46A"/>',
 "09-sao-tu-vi": '<polygon points="128,38 146,104 212,122 146,140 128,206 110,140 44,122 110,104" fill="#E9C46A"/><circle cx="128" cy="122" r="17" fill="#2A1A4A"/>',
 "10-hinh-hoc": '<circle cx="168" cy="84" r="34" fill="#1B1B1B"/><polygon points="36,208 118,92 200,208" fill="#1B1B1B"/><rect x="36" y="216" width="164" height="12" rx="6" fill="#1B1B1B"/>',
}

def main():
    os.makedirs(OUT, exist_ok=True)
    previews = []
    for name, title, bg, fg, draw, _ in ICONS:
        img, d = canvas(bg); draw(d)
        img512 = img.resize((512, 512), Image.LANCZOS)
        img512.save(os.path.join(OUT, f"mau-{name}-512.png"))
        # adaptive: foreground = mark on transparent (ve lai khong nen), background = mau nen
        fg_img = Image.new("RGBA", (W, W), (0, 0, 0, 0))
        # nen trong suot: cac hinh dung mau nen de khoet se lo mau nen goc - chap nhan o mau phac
        draw(ImageDraw.Draw(fg_img))
        fg_img.resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, f"mau-{name}-foreground.png"))
        Image.new("RGBA", (512, 512), C(bg)).save(os.path.join(OUT, f"mau-{name}-background.png"))
        with open(os.path.join(OUT, f"mau-{name}.svg"), "w", encoding="utf-8") as fh:
            fh.write(svg_wrap(bg, title, SVG_BODIES[name]))
        previews.append((name, img512))
    # bang xem truoc 72 + 48
    cols, cell = 5, 150
    sheet = Image.new("RGBA", (cols*cell, 2*190), (250, 250, 248, 255))
    sd = ImageDraw.Draw(sheet)
    for i, (name, im) in enumerate(previews):
        x = (i % cols) * cell; y = (i // cols) * 190
        sheet.paste(im.resize((72, 72), Image.LANCZOS), (x+14, y+14), im.resize((72, 72), Image.LANCZOS))
        sheet.paste(im.resize((48, 48), Image.LANCZOS), (x+98, y+38), im.resize((48, 48), Image.LANCZOS))
        sd.text((x+14, y+100), name, fill=(30, 30, 30, 255))
        sd.text((x+14, y+118), "72px / 48px", fill=(120, 120, 120, 255))
    sheet.save(os.path.join(OUT, "xem-truoc-48-72px.png"))
    print("done", len(previews))

if __name__ == "__main__":
    main()
