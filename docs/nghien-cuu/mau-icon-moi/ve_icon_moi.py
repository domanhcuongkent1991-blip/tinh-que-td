#!/usr/bin/env python3
"""Sinh 4 mau bieu tuong Tinh Que: cay + bat quai phia sau.
Theo quy trinh logo-design: brief -> luoi 256 -> hinh hoc phang it mau
-> kiem kich thuoc nho 72/48px. Ve PNG bang PIL sieu mau 4x,
xuat kem SVG nguon tuong duong + lop adaptive tien/hau canh.

Brief: chu nhan muon hinh cai cay, phia sau la bat quai.
4 bien the: co thu tan tron / bonsai / lieu / toi gian hinh hoc.
Bat quai theo tien thien: Can tren, doai-Ly-Chan-Khon-Can-Kham-Ton
theo chieu kim dong ho. Moi quai 3 hao, hao dut co khe giua.
"""
import math, os
from PIL import Image, ImageDraw

OUT = os.path.dirname(os.path.abspath(__file__))
S = 4                 # supersample
G = 256               # luoi thiet ke
W = G * S

def C(h, a=255):
    return tuple(int(h[i:i+2], 16) for i in (1, 3, 5)) + (a,)

# ---- lop hinh hoc trung gian: ve PIL + xuat SVG tu cung danh sach ----
# shape: ('circle',cx,cy,r,fill) ('ellipse',cx,cy,rx,ry,fill)
#        ('ring',cx,cy,r,w,fill) ('rrect',x,y,w,h,rad,fill)
#        ('poly',pts,fill) ('line',x1,y1,x2,y2,w,fill)
#        ('arc',cx,cy,r,w,a0,a1,fill)  goc do, 0 = huong 3 gio, thuan chieu kim dong ho
# fill: (hex, alpha)

class Mark:
    def __init__(self, bg):
        self.bg = bg
        self.shapes = []
    def add(self, *s): self.shapes.append(s)
    def circle(self, cx, cy, r, fill): self.add('circle', cx, cy, r, fill)
    def ellipse(self, cx, cy, rx, ry, fill): self.add('ellipse', cx, cy, rx, ry, fill)
    def ring(self, cx, cy, r, w, fill): self.add('ring', cx, cy, r, w, fill)
    def rrect(self, x, y, w, h, rad, fill): self.add('rrect', x, y, w, h, rad, fill)
    def poly(self, pts, fill): self.add('poly', pts, fill)
    def line(self, x1, y1, x2, y2, w, fill): self.add('line', x1, y1, x2, y2, w, fill)
    def arc(self, cx, cy, r, w, a0, a1, fill): self.add('arc', cx, cy, r, w, a0, a1, fill)

    def render(self, with_bg=True, scale=1.0):
        img = Image.new("RGBA", (W, W), C(self.bg) if with_bg else (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        off = G * (1 - scale) / 2
        def T(v): return (off + v * scale) * S
        def L(v): return v * scale * S
        for s in self.shapes:
            k = s[0]; fill = C(s[-1][0], s[-1][1])
            if k == 'circle':
                _, cx, cy, r, _ = s
                d.ellipse([T(cx-r), T(cy-r), T(cx+r), T(cy+r)], fill=fill)
            elif k == 'ellipse':
                _, cx, cy, rx, ry, _ = s
                d.ellipse([T(cx-rx), T(cy-ry), T(cx+rx), T(cy+ry)], fill=fill)
            elif k == 'ring':
                _, cx, cy, r, w, _ = s
                d.ellipse([T(cx-r), T(cy-r), T(cx+r), T(cy+r)],
                          outline=fill, width=max(1, int(L(w))))
            elif k == 'rrect':
                _, x, y, w, h, rad, _ = s
                d.rounded_rectangle([T(x), T(y), T(x+w), T(y+h)],
                                    radius=L(rad), fill=fill)
            elif k == 'poly':
                d.polygon([(T(x), T(y)) for x, y in s[1]], fill=fill)
            elif k == 'line':
                _, x1, y1, x2, y2, w, _ = s
                d.line([T(x1), T(y1), T(x2), T(y2)], fill=fill,
                       width=max(1, int(L(w))), joint="curve")
                for px, py in [(x1, y1), (x2, y2)]:  # dau tron
                    r = w / 2
                    d.ellipse([T(px-r), T(py-r), T(px+r), T(py+r)], fill=fill)
            elif k == 'arc':
                _, cx, cy, r, w, a0, a1, _ = s
                d.arc([T(cx-r), T(cy-r), T(cx+r), T(cy+r)], a0, a1,
                      fill=fill, width=max(1, int(L(w))))
                for a in (a0, a1):
                    px, py = cx + r*math.cos(math.radians(a)), cy + r*math.sin(math.radians(a))
                    rr = w / 2
                    d.ellipse([T(px-rr), T(py-rr), T(px+rr), T(py+rr)], fill=fill)
        return img.resize((512, 512), Image.LANCZOS)

    def svg(self):
        def attrs(fill):
            hexv, a = fill
            return f'fill="{hexv}"' + (f' fill-opacity="{a/255:.2f}"' if a < 255 else '')
        out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256">',
               f'<rect width="256" height="256" fill="{self.bg}"/>']
        for s in self.shapes:
            k = s[0]; fill = s[-1]
            if k == 'circle':
                _, cx, cy, r, _ = s
                out.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" {attrs(fill)}/>')
            elif k == 'ellipse':
                _, cx, cy, rx, ry, _ = s
                out.append(f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="{rx:.1f}" ry="{ry:.1f}" {attrs(fill)}/>')
            elif k == 'ring':
                _, cx, cy, r, w, _ = s
                op = f' stroke-opacity="{fill[1]/255:.2f}"' if fill[1] < 255 else ''
                out.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r:.1f}" fill="none" '
                           f'stroke="{fill[0]}" stroke-width="{w:.1f}"{op}/>')
            elif k == 'rrect':
                _, x, y, w, h, rad, _ = s
                out.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" '
                           f'rx="{rad:.1f}" {attrs(fill)}/>')
            elif k == 'poly':
                pts = ' '.join(f'{x:.1f},{y:.1f}' for x, y in s[1])
                out.append(f'<polygon points="{pts}" {attrs(fill)}/>')
            elif k == 'line':
                _, x1, y1, x2, y2, w, _ = s
                op = f' stroke-opacity="{fill[1]/255:.2f}"' if fill[1] < 255 else ''
                out.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" '
                           f'stroke="{fill[0]}" stroke-width="{w:.1f}" stroke-linecap="round"{op}/>')
            elif k == 'arc':
                _, cx, cy, r, w, a0, a1, _ = s
                x1, y1 = cx + r*math.cos(math.radians(a0)), cy + r*math.sin(math.radians(a0))
                x2, y2 = cx + r*math.cos(math.radians(a1)), cy + r*math.sin(math.radians(a1))
                large = 1 if (a1 - a0) % 360 > 180 else 0
                op = f' stroke-opacity="{fill[1]/255:.2f}"' if fill[1] < 255 else ''
                out.append(f'<path d="M{x1:.1f},{y1:.1f} A{r:.1f},{r:.1f} 0 {large} 1 {x2:.1f},{y2:.1f}" '
                           f'fill="none" stroke="{fill[0]}" stroke-width="{w:.1f}" '
                           f'stroke-linecap="round"{op}/>')
        out.append('</svg>')
        return '\n'.join(out) + '\n'

# ---- bat quai tien thien, hao tu duoi len (1=lien, 0=dut) ----
TRIGRAMS = [
    ("Can",  (1, 1, 1)), ("Doai", (1, 1, 0)), ("Ly",   (1, 0, 1)),
    ("Chan", (1, 0, 0)), ("Khon", (0, 0, 0)), ("Can2", (0, 0, 1)),
    ("Kham", (0, 1, 0)), ("Ton",  (0, 1, 1)),
]

def rot_rect(cx, cy, w, h, ang_deg):
    a = math.radians(ang_deg)
    pts = []
    for dx, dy in [(-w/2, -h/2), (w/2, -h/2), (w/2, h/2), (-w/2, h/2)]:
        pts.append((cx + dx*math.cos(a) - dy*math.sin(a),
                    cy + dx*math.sin(a) + dy*math.cos(a)))
    return pts

def bagua_ring(m, cx, cy, radius, fill, bar_w=30, bar_h=7.5, gap=5.5, broken_gap=9):
    """8 quai quanh vong tron, hao xep theo huong ban kinh
    (hao duoi gan tam, hao tren xa tam), thanh hao tiep tuyen."""
    for i, (_name, lines) in enumerate(TRIGRAMS):
        ang = -90 + i * 45            # Can o tren, theo chieu kim dong ho
        a = math.radians(ang)
        ux, uy = math.cos(a), math.sin(a)       # huong ban kinh
        tx, ty = -uy, ux                        # huong tiep tuyen
        for j, solid in enumerate(lines):       # j=0 hao duoi
            r = radius + (j - 1) * (bar_h + gap)
            bx, by = cx + r * ux, cy + r * uy
            if solid:
                m.poly(rot_rect(bx, by, bar_w, bar_h, ang + 90), fill)
            else:
                seg = (bar_w - broken_gap) / 2
                for sgn in (-1, 1):
                    sx = bx + sgn * (broken_gap/2 + seg/2) * tx
                    sy = by + sgn * (broken_gap/2 + seg/2) * ty
                    m.poly(rot_rect(sx, sy, seg, bar_h, ang + 90), fill)

def F(hexv, a=255): return (hexv, a)

# ================= 6 huong moi (khong cay + bat quai) =================
# Brief: Tinh Que - Kinh Dich/Mai Hoa, Tarot, Tu Vi, Ky Mon. Phi thuong mai.
# Tu khoa: tinh lang, co dien ma hien dai, ro o 48px, <=3 mau chinh.

def petal(cx, cy, w, h, ang):
    """Canh hoa hinh giot nuoc: dinh nhon o tren, day tron o duoi, xoay ang do."""
    pts = []
    for t in range(0, 361, 10):
        a = math.radians(t)
        # giot nuoc: ban kinh nho dan ve dinh (t=270 la dinh tren)
        r = 0.5 + 0.5 * math.sin(a)
        x = (w / 2) * math.cos(a) * (0.35 + 0.65 * r)
        y = -(h / 2) * math.sin(a) - (h / 4) * (1 - r)
        ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        pts.append((cx + x * ca - y * sa, cy + x * sa + y * ca))
    return pts

def hao(m, cx, cy, w, h, solid, fill, gap=14):
    if solid:
        m.rrect(cx - w / 2, cy - h / 2, w, h, h / 2, fill)
    else:
        seg = (w - gap) / 2
        m.rrect(cx - w / 2, cy - h / 2, seg, h, h / 2, fill)
        m.rrect(cx + gap / 2, cy - h / 2, seg, h, h / 2, fill)

# ---- Mau 1: hac trang bay truoc trang tron, nen xanh dem sau ----
def mau1():
    m = Mark("#12263A")
    m.circle(158, 92, 58, F("#F4E9CF"))            # trang
    m.circle(140, 78, 10, F("#E8D9B4"))            # vet trang
    m.circle(176, 108, 7, F("#E8D9B4"))
    # hac: than + canh nang + co cong + mo + duoi
    m.poly([(52, 196), (128, 168), (196, 178), (150, 198), (84, 210)], F("#FFFFFF"))
    m.poly([(96, 186), (150, 104), (176, 96), (140, 182)], F("#FFFFFF"))   # canh nang
    m.poly([(104, 190), (64, 138), (86, 132), (126, 182)], F("#DCE8F2"))    # canh xa
    m.line(186, 180, 214, 138, 13, F("#FFFFFF"))   # co
    m.circle(216, 134, 11, F("#FFFFFF"))           # dau
    m.poly([(224, 130), (248, 140), (224, 146)], F("#E9C46A"))  # mo
    m.circle(214, 126, 5, F("#C0392B"))            # mao do
    m.poly([(56, 198), (22, 216), (60, 212)], F("#DCE8F2"))     # duoi
    for x, y in [(52, 58), (84, 40), (36, 104)]:   # sao
        m.circle(x, y, 3.5, F("#F4E9CF"))
    return m

# ---- Mau 2: hai ca chep duoi nhau thanh vong tron, nen kem ----
def mau2():
    m = Mark("#F7F0DE")
    # ca do (nua tren, dau ben phai)
    m.arc(128, 128, 74, 34, 200, 20, F("#C0392B"))
    m.poly([(64, 108), (28, 78), (34, 128)], F("#C0392B"))      # duoi ca do
    m.circle(196, 158, 17, F("#C0392B"))                          # dau ca do
    m.circle(200, 152, 4.5, F("#F7F0DE"))                         # mat
    # ca xanh ngoc (nua duoi, dau ben trai)
    m.arc(128, 128, 74, 34, 20, 200, F("#1D7874"))
    m.poly([(192, 148), (228, 178), (222, 128)], F("#1D7874"))   # duoi ca xanh
    m.circle(60, 98, 17, F("#1D7874"))
    m.circle(56, 104, 4.5, F("#F7F0DE"))
    m.circle(128, 128, 13, F("#E9C46A"))                          # ngoc o tam
    return m

# ---- Mau 3: hoa sen + 3 hao que duoi hoa, nen xanh la sam ----
def mau3():
    m = Mark("#14342B")
    m.poly(petal(128, 108, 62, 118, 0), F("#F2A7BB"))             # canh giua
    m.poly(petal(84, 122, 54, 100, -38), F("#E87EA1"))
    m.poly(petal(172, 122, 54, 100, 38), F("#E87EA1"))
    m.poly(petal(56, 142, 46, 82, -68), F("#D95D8A"))
    m.poly(petal(200, 142, 46, 82, 68), F("#D95D8A"))
    m.circle(128, 146, 15, F("#E9C46A"))                          # nhu sen
    # 3 hao que Ly (lien-dut-lien) vang kim duoi hoa
    hao(m, 128, 192, 96, 11, True, F("#E9C46A"))
    hao(m, 128, 212, 96, 11, False, F("#E9C46A"))
    hao(m, 128, 232, 96, 11, True, F("#E9C46A"))
    return m

# ---- Mau 4: chuong dong co, nen do ruou ----
def mau4():
    m = Mark("#5C1F24")
    m.ring(128, 52, 16, 9, F("#E9C46A"))                          # quai treo
    m.poly([(128, 62), (168, 96), (176, 168), (186, 196), (70, 196),
            (80, 168), (88, 96)], F("#D9A441"))                   # than chuong
    m.rrect(62, 196, 132, 16, 8, F("#B97F26"))                    # mieng chuong
    m.circle(128, 228, 13, F("#E9C46A"))                          # qua chuong
    # hoa van: 3 hao khac tren than chuong
    hao(m, 128, 116, 62, 9, True, F("#5C1F24"))
    hao(m, 128, 136, 62, 9, False, F("#5C1F24"))
    hao(m, 128, 156, 62, 9, True, F("#5C1F24"))
    m.line(96, 88, 88, 160, 7, F("#F2C96B"))                      # sang ben
    return m

# ---- Mau 5: mat troi do moc sau day nui, song nuoc duoi ----
def mau5():
    m = Mark("#FDF3E0")
    m.circle(128, 118, 62, F("#D64533"))                          # mat troi
    m.poly([(0, 196), (72, 118), (128, 176), (184, 108), (256, 196),
            (256, 256), (0, 256)], F("#22355E"))                  # day nui
    m.poly([(160, 134), (184, 108), (208, 134), (196, 128),
            (184, 140), (172, 128)], F("#FFFFFF"))                # tuyet dinh nui
    for y in (216, 234):                                          # song nuoc
        for x0 in (36, 108, 180):
            m.arc(x0 + 26, y, 26, 6, 180, 360, F("#7FB3C8"))
    # chim hai con
    m.arc(52, 62, 16, 5, 200, 320, F("#22355E"))
    m.arc(80, 62, 16, 5, 220, 340, F("#22355E"))
    return m

# ---- Mau 6: trien do hien dai - chu Que trien thu cach dieu trong o vuong ----
def mau6():
    m = Mark("#F7F0DE")
    m.rrect(38, 38, 180, 180, 26, F("#B5341F"))                   # o trien do
    w = F("#F7F0DE")
    # glyph trien cach dieu: khung trong + net dung/ngang nhu chu co
    m.line(78, 74, 178, 74, 13, w)                                # ngang tren
    m.line(88, 74, 88, 182, 13, w)                                # dung trai
    m.line(168, 74, 168, 182, 13, w)                              # dung phai
    m.line(88, 182, 168, 182, 13, w)                              # ngang duoi
    hao(m, 128, 104, 52, 11, True, w, gap=12)                     # hao trong o
    hao(m, 128, 128, 52, 11, False, w, gap=12)
    hao(m, 128, 152, 52, 11, True, w, gap=12)
    return m

MAU = [
    ("01-hac-trang", "Hạc trắng bay trước trăng tròn, nền xanh đêm sâu", mau1),
    ("02-ca-chep", "Hai cá chép đuổi nhau thành vòng tròn, nền kem", mau2),
    ("03-hoa-sen", "Hoa sen hồng + 3 hào quẻ Ly vàng kim, nền xanh lá sẫm", mau3),
    ("04-chuong-dong", "Chuông đồng khắc hào quẻ, nền đỏ rượu", mau4),
    ("05-mat-troi-nui", "Mặt trời đỏ mọc sau dãy núi, sóng nước dưới, nền kem ấm", mau5),
    ("06-trien-do", "Triện đỏ hiện đại, hào quẻ trong ô triện, nền giấy kem", mau6),
]

def main():
    icons = []
    for name, title, fn in MAU:
        m = fn()
        m.render().save(os.path.join(OUT, f"mau-{name}-512.png"))
        m.render(with_bg=False, scale=0.72).save(
            os.path.join(OUT, f"mau-{name}-foreground.png"))
        Image.new("RGBA", (512, 512), C(m.bg)).save(
            os.path.join(OUT, f"mau-{name}-background.png"))
        with open(os.path.join(OUT, f"mau-{name}.svg"), "w") as f:
            f.write(m.svg())
        icons.append((name, title, m.render()))
        print("xong", name)

    pad, cell = 28, 150
    sheet = Image.new("RGBA", (pad*2 + cell*6, 300), (240, 240, 240, 255))
    d = ImageDraw.Draw(sheet)
    for i, (name, _t, img) in enumerate(icons):
        x = pad + i * cell
        sheet.alpha_composite(img.resize((110, 110), Image.LANCZOS), (x + 20, 24))
        sheet.alpha_composite(img.resize((72, 72), Image.LANCZOS), (x + 8, 168))
        sheet.alpha_composite(img.resize((48, 48), Image.LANCZOS), (x + 92, 180))
        d.text((x + 62, 252), name[:2], fill=(40, 40, 40, 255), anchor="ma")
    sheet.save(os.path.join(OUT, "xem-truoc-48-72px.png"))
    print("xong xem truoc")

if __name__ == "__main__":
    main()
