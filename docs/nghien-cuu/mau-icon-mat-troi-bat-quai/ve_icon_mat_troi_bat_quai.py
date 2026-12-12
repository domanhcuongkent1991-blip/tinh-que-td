#!/usr/bin/env python3
"""Sinh 4 mau bieu tuong Tinh Que: mat troi o giua, vong bat quai bao quanh.
Theo quy trinh logo-design: brief -> luoi 256 -> hinh hoc phang it mau
-> kiem kich thuoc nho 72/48px. Ve PNG bang PIL sieu mau 4x,
xuat kem SVG nguon tuong duong + lop adaptive tien/hau canh.

Brief: chu nhan muon mat troi o giua bat quai.
4 bien the: tron do tia ngan / vang co mat / moc nua vong / xoay.
Bat quai theo tien thien: Can tren, Doai-Ly-Chan-Khon-Can-Kham-Ton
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

def sun_rays(m, cx, cy, r_in, r_out, fill, n=8, half_w=7, offset=22.5):
    """Tia mat troi tam giac ngan quanh tam."""
    for i in range(n):
        a = math.radians(offset + i * 360 / n)
        ux, uy = math.cos(a), math.sin(a)
        tx, ty = -uy, ux
        tip = (cx + r_out * ux, cy + r_out * uy)
        b1 = (cx + r_in * ux + half_w * tx, cy + r_in * uy + half_w * ty)
        b2 = (cx + r_in * ux - half_w * tx, cy + r_in * uy - half_w * ty)
        m.poly([tip, b1, b2], fill)

def semicircle(m, cx, cy, r, fill):
    pts = [(cx + r * math.cos(math.radians(a)),
            cy + r * math.sin(math.radians(a))) for a in range(180, 361, 6)]
    m.poly(pts, fill)

# ===== Mau 1: tron do tia ngan, nen kem, bat quai do sam =====
def mau1():
    m = Mark("#F3E9D2")                      # kem giay do
    bagua_ring(m, 128, 128, 92, F("#8C2B23"), bar_w=32, bar_h=8.5, gap=6)
    m.ring(128, 128, 70, 3.5, F("#8C2B23", 120))
    sun_rays(m, 128, 128, 44, 62, F("#E9A13B"))
    m.circle(128, 128, 42, F("#D64533"))
    m.circle(128, 128, 30, F("#E4572E"))
    return m

# ===== Mau 2: mat troi vang co mat, nen cham, bat quai vang kim =====
def mau2():
    m = Mark("#1B2A4A")                      # cham dem
    bagua_ring(m, 128, 128, 92, F("#E9C46A"), bar_w=32, bar_h=8.5, gap=6)
    sun_rays(m, 128, 128, 46, 64, F("#E9C46A"), n=12, half_w=5, offset=15)
    m.circle(128, 128, 44, F("#F6C453"))
    # mat: mat nham (cung), mieng cuoi (cung), ma hong
    m.arc(112, 122, 8, 4.5, 20, 160, F("#8C5A12"))
    m.arc(144, 122, 8, 4.5, 20, 160, F("#8C5A12"))
    m.arc(128, 132, 13, 4.5, 25, 155, F("#8C5A12"))
    m.circle(104, 138, 6, F("#E4572E", 160))
    m.circle(152, 138, 6, F("#E4572E", 160))
    return m

# ===== Mau 3: mat troi moc nua vong, nen trang, bat quai den trong vong =====
def mau3():
    m = Mark("#FFFFFF")
    m.ring(128, 128, 104, 5, F("#263238"))
    bagua_ring(m, 128, 128, 86, F("#263238"), bar_w=30, bar_h=8, gap=5.5)
    m.ring(128, 128, 64, 3, F("#263238", 110))
    # tia ngan phia tren nua vong
    for ang in (200, 235, 270, 305, 340):
        a = math.radians(ang)
        m.line(128 + 50 * math.cos(a), 140 + 50 * math.sin(a),
               128 + 60 * math.cos(a), 140 + 60 * math.sin(a), 6, F("#D64533"))
    semicircle(m, 128, 140, 44, F("#D64533"))
    semicircle(m, 128, 140, 31, F("#E9A13B"))
    # duong chan troi + song nuoc
    m.rrect(78, 140, 100, 8, 4, F("#263238"))
    m.rrect(94, 156, 68, 7, 3.5, F("#263238", 170))
    m.rrect(106, 170, 44, 7, 3.5, F("#263238", 110))
    return m

# ===== Mau 4: mat troi xoay, nen xanh ngoc, bat quai kem =====
def mau4():
    m = Mark("#0E4D4A")                      # xanh ngoc dam
    bagua_ring(m, 128, 128, 92, F("#E8DCC3"), bar_w=32, bar_h=8.5, gap=6)
    m.ring(128, 128, 70, 3.5, F("#E8DCC3", 120))
    # dia mat troi cam + xoáy oc trang kem ve bang doan thang ngan
    m.circle(128, 128, 46, F("#E4572E"))
    pts = []
    for t in range(0, 721, 12):
        a = math.radians(t)
        r = 4 + 36 * t / 720
        pts.append((128 + r * math.cos(a), 128 + r * math.sin(a)))
    for (x1, y1), (x2, y2) in zip(pts, pts[1:]):
        m.line(x1, y1, x2, y2, 7, F("#F6C453"))
    m.circle(128, 128, 7, F("#F6C453"))
    return m

MAU = [
    ("01-tron-do", "Mặt trời tròn đỏ tia ngắn, bát quái đỏ sẫm, nền kem", mau1),
    ("02-vang-co-mat", "Mặt trời vàng có mặt, bát quái vàng kim, nền chàm đêm", mau2),
    ("03-moc-nua-vong", "Mặt trời mọc nửa vòng, bát quái đen trong vòng tròn, nền trắng", mau3),
    ("04-xoay", "Mặt trời xoáy cam, bát quái kem, nền xanh ngọc", mau4),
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
    sheet = Image.new("RGBA", (pad*2 + cell*4, 300), (240, 240, 240, 255))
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
