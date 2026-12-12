#!/usr/bin/env python3
"""Vẽ mẫu màn Lịch + Kinh Dịch theo quy ước chữ/dễ nhìn 12/12/2026."""
from PIL import Image, ImageDraw, ImageFont
import os

OUT = os.path.expanduser("~/workspace/tinh-que-td/docs/nghien-cuu/kiem-tra-chu-va-ui")
F = os.path.expanduser("~/workspace/tinh-que-td/assets/fonts")
S = 2  # scale

BG = (243, 233, 210); CARD = (251, 246, 233); INK = (56, 42, 26)
PHU = (93, 74, 46); DO = (150, 48, 32); DO_NHAT = (246, 226, 214)
XANH = (38, 102, 74); VIEN = (201, 174, 126); VANG = (122, 90, 31)

def font(name, size):
    return ImageFont.truetype(f"{F}/{name}", size * S)

def rr(d, box, r, **kw):
    d.rounded_rectangle([c * S for c in box], radius=r * S, **kw)

def txt(d, xy, s, f, fill=INK, anchor="la"):
    d.text((xy[0] * S, xy[1] * S), s, font=f, fill=fill, anchor=anchor)

def nav(d, active):
    items = ["Lịch", "Kinh Dịch", "Tarot", "Tử Vi", "Kỳ Môn"]
    rr(d, (0, 756, 390, 844), 0, fill=(248, 240, 222))
    d.line([(0, 756 * S), (390 * S, 756 * S)], fill=VIEN, width=S)
    for i, t in enumerate(items):
        cx = 39 + i * 78
        if i == active:
            rr(d, (cx - 30, 766, cx + 30, 798), 16, fill=DO_NHAT)
            d.ellipse([(cx - 7) * S, 776 * S, (cx + 7) * S, 790 * S], outline=DO, width=2 * S)
            txt(d, (cx, 804), t, font("NotoSans-Bold.ttf", 13), DO, "ma")
        else:
            d.ellipse([(cx - 7) * S, 776 * S, (cx + 7) * S, 790 * S], outline=PHU, width=2 * S)
            txt(d, (cx, 804), t, font("NotoSans-Regular.ttf", 13), PHU, "ma")

def header(d, title):
    txt(d, (195, 34), title, font("NotoSerif-Bold.ttf", 30), INK, "ma")
    for i in range(3):
        cx = 292 + i * 34
        d.ellipse([(cx-9)*S, 42*S, (cx+9)*S, 60*S], outline=INK, width=2*S)

def lich():
    img = Image.new("RGB", (390 * S, 844 * S), BG); d = ImageDraw.Draw(img)
    header(d, "Lịch")
    # Thẻ Hôm nay: eyebrow sentence case, dòng trạng thái thay 2 chip
    rr(d, (16, 92, 374, 300), 20, fill=CARD, outline=VIEN, width=S)
    txt(d, (36, 112), "Hôm nay · Thứ Bảy 12/12/2026", font("NotoSans-Bold.ttf", 15), VANG)
    txt(d, (36, 140), "Ngày 4 tháng 11 âm lịch", font("NotoSerif-Bold.ttf", 26))
    txt(d, (342, 196), "4", font("NotoSerif-Bold.ttf", 44), DO, "ma")
    txt(d, (36, 190), "Ngày Canh Thân · Tháng Canh Tý", font("NotoSans-Regular.ttf", 17), PHU)
    txt(d, (36, 218), "Năm Bính Ngọ", font("NotoSans-Regular.ttf", 17), PHU)
    d.ellipse([36 * S, 254 * S, 48 * S, 266 * S], fill=XANH)
    txt(d, (56, 248), "Hoàng đạo · Thanh Long · Ngày tốt", font("NotoSans-Bold.ttf", 17), XANH)
    txt(d, (36, 272), "Giờ hoàng đạo: Tý, Sửu, Thìn, Tỵ, Mùi, Tuất",
        font("NotoSans-Regular.ttf", 15), PHU)
    # Tiêu đề tháng đủ năm, một hàng
    txt(d, (36, 322), "‹", font("NotoSans-Regular.ttf", 26), PHU, "ma")
    txt(d, (195, 318), "Tháng 12 · 2026", font("NotoSerif-Bold.ttf", 26), INK, "ma")
    txt(d, (354, 322), "›", font("NotoSans-Regular.ttf", 26), PHU, "ma")
    txt(d, (36, 362), "Hôm nay", font("NotoSans-Bold.ttf", 16), DO)
    txt(d, (354, 362), "Đổi âm - dương", font("NotoSans-Bold.ttf", 16), DO, "ra")
    # Lưới lịch: ô cao hơn, chữ âm 13 không thu nhỏ
    days = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"]
    for i, t in enumerate(days):
        txt(d, (39 + i * 52, 396), t, font("NotoSans-Bold.ttf", 15),
            DO if i == 6 else PHU, "ma")
    # (dương, âm, hoàng đạo?, lễ?)
    rows = [
        [(30,"22",0,0),(1,"23",0,0),(2,"24",1,0),(3,"25",1,0),(4,"26",0,0),(5,"27",1,0),(6,"28",0,0)],
        [(7,"29",0,0),(8,"30",1,0),(9,"1/11",0,0),(10,"2",1,0),(11,"3",0,0),(12,"4",1,0),(13,"5",0,0)],
        [(14,"6",0,0),(15,"7",0,0),(16,"8",1,0),(17,"9",1,0),(18,"10",0,0),(19,"11",0,0),(20,"12",0,0)],
        [(21,"13",0,0),(22,"14",1,0),(23,"15",0,0),(24,"16",1,0),(25,"17",1,0),(26,"18",0,0),(27,"19",0,0)],
        [(28,"20",1,0),(29,"21",1,0),(30,"22",0,0),(31,"23",1,0),(1,"24",0,1),(2,"25",0,0),(3,"26",1,0)],
    ]
    y0 = 428
    for r, row in enumerate(rows):
        for c, (duong, am, hoang, le) in enumerate(row):
            cx = 39 + c * 52; cy = y0 + r * 60
            if duong == 12 and r == 1:
                rr(d, (cx - 23, cy - 4, cx + 23, cy + 54), 14,
                   fill=(252, 240, 220), outline=DO, width=2 * S)
            mau = DO if c == 6 else INK
            txt(d, (cx, cy), str(duong), font("NotoSans-Bold.ttf", 21), mau, "ma")
            txt(d, (cx, cy + 26), am, font("NotoSans-Regular.ttf", 13), PHU, "ma")
            if hoang:
                d.ellipse([(cx - 4) * S, (cy + 46) * S, (cx + 4) * S, (cy + 54) * S], fill=XANH)
            else:
                d.ellipse([(cx - 4) * S, (cy + 46) * S, (cx + 4) * S, (cy + 54) * S],
                          outline=PHU, width=S)
            if le:
                d.polygon([( (cx+14)*S, (cy+44)*S), ((cx+18)*S, (cy+54)*S), ((cx+10)*S, (cy+48)*S),
                           ((cx+18)*S, (cy+48)*S), ((cx+10)*S, (cy+54)*S)], fill=DO)
    # Chú thích hoa đầu mục, tối đa 2 dòng
    d.ellipse([16*S, 742*S, 28*S, 754*S], fill=XANH)
    txt(d, (34, 738), "Hoàng đạo", font("NotoSans-Regular.ttf", 15), PHU)
    d.ellipse([124*S, 742*S, 136*S, 754*S], outline=PHU, width=S)
    txt(d, (142, 738), "Hắc đạo", font("NotoSans-Regular.ttf", 15), PHU)
    d.polygon([(222*S,740*S),(228*S,754*S),(216*S,746*S),(228*S,746*S),(216*S,754*S)], fill=DO)
    txt(d, (234, 738), "Ngày lễ", font("NotoSans-Regular.ttf", 15), PHU)
    nav(d, 0)
    img.save(f"{OUT}/mau-man-lich.png")

def kinh_dich():
    img = Image.new("RGB", (390 * S, 844 * S), BG); d = ImageDraw.Draw(img)
    header(d, "Kinh Dịch")
    rr(d, (16, 92, 374, 330), 20, fill=CARD, outline=VIEN, width=S)
    txt(d, (36, 112), "Quẻ gốc", font("NotoSans-Bold.ttf", 15), VANG)
    txt(d, (36, 138), "Thủy Hỏa Ký Tế", font("NotoSerif-Bold.ttf", 30))
    # hào: 6 vạch, hào 3 động đỏ
    hao = [1, 0, 1, 0, 1, 0]
    for i, h in enumerate(reversed(hao)):
        y = 196 + i * 18; mau = DO if i == 3 else INK
        if h:
            rr(d, (36, y, 116, y + 9), 3, fill=mau)
        else:
            rr(d, (36, y, 70, y + 9), 3, fill=mau); rr(d, (82, y, 116, y + 9), 3, fill=mau)
    txt(d, (140, 196), "Hào 3 động", font("NotoSans-Bold.ttf", 17), DO)
    txt(d, (140, 224), "Quẻ biến: Thủy Lôi Truân", font("NotoSans-Regular.ttf", 17), PHU)
    txt(d, (140, 252), "Thể: Khảm · Dụng: Ly", font("NotoSans-Regular.ttf", 17), PHU)
    txt(d, (36, 292), "Xem chi tiết quẻ biến ›", font("NotoSans-Bold.ttf", 16), DO)
    # Luận giải: nội dung 17, phân cấp rõ
    txt(d, (16, 356), "Luận giải", font("NotoSerif-Bold.ttf", 24))
    lines = ["Việc đã thành hình nhưng chưa bền,",
             "cần giữ nhịp chậm và kiểm lại",
             "từng bước trước khi mở rộng.",
             "",
             "Hào động nhắc tránh nóng vội ở",
             "giai đoạn giữa; thuận lợi đến từ",
             "sự kiên trì và chuẩn bị kỹ."]
    for i, s in enumerate(lines):
        txt(d, (16, 398 + i * 28), s, font("NotoSans-Regular.ttf", 17))
    rr(d, (16, 640, 374, 696), 16, fill=DO)
    txt(d, (195, 654), "Hỏi AI luận giải", font("NotoSans-Bold.ttf", 18),
        (255, 250, 240), "ma")
    txt(d, (195, 712), "Lưu vào lịch sử", font("NotoSans-Bold.ttf", 16), DO, "ma")
    nav(d, 1)
    img.save(f"{OUT}/mau-man-kinh-dich.png")

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    lich(); kinh_dich()
    print("done")
