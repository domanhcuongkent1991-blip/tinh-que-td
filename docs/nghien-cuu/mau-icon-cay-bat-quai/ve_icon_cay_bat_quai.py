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

# ================= Mau 1: co thu tan tron, vong bat quai sau tan =================
def mau1():
    m = Mark("#1B2A4A")                      # cham dem
    bagua_ring(m, 128, 116, 88, F("#E9C46A"), bar_w=32, bar_h=8, gap=6)
    m.ring(128, 116, 66, 3.5, F("#E9C46A", 140))
    # than + canh
    m.poly([(118, 226), (138, 226), (133, 150), (123, 150)], F("#8A5A33"))
    m.line(128, 168, 102, 138, 10, F("#8A5A33"))
    m.line(128, 160, 154, 132, 10, F("#8A5A33"))
    m.line(128, 152, 128, 118, 11, F("#8A5A33"))
    # tan tron nhieu lop
    for cx, cy, r, col in [(128, 96, 52, "#1F7A4D"), (88, 118, 36, "#1F7A4D"),
                           (168, 118, 36, "#1F7A4D"), (106, 82, 34, "#2E9E6B"),
                           (150, 82, 34, "#2E9E6B"), (128, 70, 36, "#37B578")]:
        m.circle(cx, cy, r, F(col))
    # mat dat
    m.rrect(76, 224, 104, 9, 4.5, F("#E9C46A"))
    return m

# ================= Mau 2: bonsai, bat quai lam nen mo =================
def mau2():
    m = Mark("#F3E9D2")                      # giay do
    bagua_ring(m, 128, 122, 90, F("#C9A227", 110), bar_w=34, bar_h=9, gap=7)
    m.ring(128, 122, 68, 4, F("#C9A227", 90))
    m.circle(128, 122, 30, F("#C9A227", 45))
    # chau
    m.poly([(82, 196), (174, 196), (162, 228), (94, 228)], F("#B4552D"))
    m.rrect(76, 186, 104, 13, 5, F("#96431F"))
    # than cong
    m.line(128, 188, 118, 158, 15, F("#6E4525"))
    m.line(118, 158, 134, 132, 12, F("#6E4525"))
    m.line(134, 132, 128, 108, 9, F("#6E4525"))
    m.line(124, 146, 96, 128, 8, F("#6E4525"))
    m.line(130, 128, 162, 116, 8, F("#6E4525"))
    # tan bonsai 3 tang
    for cx, cy, rx, ry, col in [(128, 88, 46, 24, "#1F7A4D"),
                                (92, 116, 36, 19, "#2E9E6B"),
                                (166, 104, 38, 20, "#1F7A4D"),
                                (128, 80, 34, 18, "#37B578")]:
        m.ellipse(cx, cy, rx, ry, F(col))
    return m

# ================= Mau 3: lieu, hao bat quai quanh than =================
def mau3():
    m = Mark("#0E4D4A")                      # xanh ngoc dam
    bagua_ring(m, 128, 124, 94, F("#E8DCC3", 200), bar_w=28, bar_h=7, gap=5)
    # than lieu
    m.poly([(121, 228), (135, 228), (131, 140), (125, 140)], F("#5C3D21"))
    m.line(128, 150, 104, 118, 8, F("#5C3D21"))
    m.line(128, 146, 152, 116, 8, F("#5C3D21"))
    # vom la
    m.ellipse(128, 92, 62, 40, F("#2E9E6B"))
    m.ellipse(128, 82, 48, 32, F("#37B578"))
    # nhanh ru: cung vong xuong hai ben
    for dx, r, a0, a1 in [(-52, 58, 95, 175), (-38, 52, 90, 168), (-24, 47, 88, 160),
                          (24, 47, 20, 92), (38, 52, 12, 90), (52, 58, 5, 85)]:
        m.arc(128 + dx*0.35, 96, r, 6.5, a0, a1, F("#57C98A"))
    # mat nuoc
    m.rrect(84, 226, 88, 8, 4, F("#E8DCC3"))
    return m

# ================= Mau 4: cay toi gian hinh hoc, vong bat quai dam =================
def mau4():
    m = Mark("#F6C453")                      # vang nghe
    bagua_ring(m, 128, 120, 90, F("#263238"), bar_w=34, bar_h=9.5, gap=7)
    # tan: tron lon + tron nho lech (hinh hoc)
    m.circle(128, 104, 54, F("#1F7A4D"))
    m.circle(128, 104, 54, F("#1F7A4D"))
    m.circle(104, 84, 16, F("#F6C453"))      # khoet lo sang (mat troi trong tan)
    # than + re
    m.rrect(121, 150, 14, 62, 6, F("#263238"))
    m.line(128, 212, 104, 230, 9, F("#263238"))
    m.line(128, 212, 152, 230, 9, F("#263238"))
    m.line(128, 212, 128, 232, 9, F("#263238"))
    return m

MAU = [
    ("01-co-thu", "Cây cổ thụ tán tròn, vòng bát quái vàng sau tán, nền chàm đêm", mau1),
    ("02-bonsai", "Bonsai chậu đất nung, bát quái vàng mờ làm nền, giấy dó", mau2),
    ("03-lieu", "Cây liễu rủ, vòng bát quái kem quanh thân, nền xanh ngọc", mau3),
    ("04-hinh-hoc", "Cây tối giản hình học, vòng bát quái đen, nền vàng nghệ", mau4),
]

def main():
    icons = []
    for name, title, fn in MAU:
        m = fn()
        m.render().save(os.path.join(OUT, f"mau-{name}-512.png"))
        # adaptive: tien canh thu ve vung an toan 72%, hau canh mau nen
        m.render(with_bg=False, scale=0.72).save(
            os.path.join(OUT, f"mau-{name}-foreground.png"))
        Image.new("RGBA", (512, 512), C(m.bg)).save(
            os.path.join(OUT, f"mau-{name}-background.png"))
        with open(os.path.join(OUT, f"mau-{name}.svg"), "w") as f:
            f.write(m.svg())
        icons.append((name, title, m.render()))
        print("xong", name)

    # anh xem truoc 72/48px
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
