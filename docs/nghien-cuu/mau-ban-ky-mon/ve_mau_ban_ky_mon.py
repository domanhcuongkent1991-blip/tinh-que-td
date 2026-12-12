#!/usr/bin/env python3
"""Ve mau ban Ky Mon B7 theo de xuat trong phan-tich-ban-ky-mon.md.

Ban toi, cau truc theo mau tuvivietnam.vn: than tren, khoi giua 2 cot LECH
(trai mon/tinh ~75% | phai can ~25%), sao dia + cung/so/cua duoi, "Cam Quy"
o cung nhan gui. Canvas 1080px = man 360dp x3.
Chu DejaVu (rong hon font he thong Android) nen vua voi DejaVu thi vua tren may that.
"""
from PIL import Image, ImageDraw, ImageFont

BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
REG = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"

W = 1080
HEADER_H = 150
CELL = 360
LEGEND_H = 110
H = HEADER_H + CELL * 3 + LEGEND_H

BG = (14, 16, 32)          # nen toi chung
HEADER_FG = (226, 232, 240)
HEADER_SUB = (148, 163, 184)
THAN = (245, 185, 66)      # vang ho phach
MON_TINH = (244, 114, 182)  # hong
DIA = (147, 197, 253)       # xanh nhat
CAM = (96, 165, 250)        # xanh duong
QUY = (124, 179, 255)
CAN = {  # theo ngu hanh
    "Mộc": (74, 222, 128), "Hỏa": (248, 113, 113), "Thổ": (251, 191, 36),
    "Thủy": (96, 165, 250), "Kim": (229, 231, 235),
}
CAN_HANH = {"Ất": "Mộc", "Bính": "Hỏa", "Đinh": "Hỏa", "Mậu": "Thổ",
            "Kỷ": "Thổ", "Canh": "Kim", "Tân": "Kim", "Nhâm": "Thủy", "Quý": "Thủy"}
NEN = {"Mộc": (22, 40, 28), "Hỏa": (43, 26, 32), "Thổ": (43, 37, 19),
       "Kim": (35, 36, 43), "Thủy": (21, 34, 56)}
VIEN = {"Mộc": (34, 120, 60), "Hỏa": (140, 60, 80), "Thổ": (140, 115, 40),
        "Kim": (90, 95, 110), "Thủy": (50, 95, 160)}
MARK = {"★": (245, 185, 66), "◆": (192, 132, 252),
        "○": (156, 163, 175), "➤": (45, 212, 191)}

# (than, mon, can_thien, tinh, can_dia, tinh_dia, cung, so, mon_dia, hanh, cam, dau_hieu)
BAN = [
    ("Bạch Hổ", "Kinh", "Kỷ", "Anh", "Đinh", "Thiên Phụ", "Tốn", 4, "Đỗ", "Mộc", None, "➤"),
    ("Lục Hợp", "Khai", "Ất", "Nhuế", "Kỷ", "Thiên Anh", "Ly", 9, "Cảnh", "Hỏa", "Quý", ""),
    ("Thái Âm", "Hưu", "Tân", "Trụ", "Ất", "Thiên Nhuế", "Khôn", 2, "Tử", "Thổ", None, "◆"),
    ("Huyền Vũ", "Tử", "Đinh", "Phụ", "Bính", "Thiên Xung", "Chấn", 3, "Thương", "Mộc", None, ""),
    None,  # trung cung
    ("Đằng Xà", "Sinh", "Nhâm", "Tâm", "Tân", "Thiên Trụ", "Đoài", 7, "Kinh", "Kim", None, ""),
    ("Cửu Địa", "Cảnh", "Bính", "Xung", "Canh", "Thiên Nhậm", "Cấn", 8, "Sinh", "Thổ", None, ""),
    ("Cửu Thiên", "Đỗ", "Canh", "Nhậm", "Mậu", "Thiên Bồng", "Khảm", 1, "Hưu", "Thủy", None, ""),
    ("Trực Phù", "Thương", "Mậu", "Bồng", "Nhâm", "Thiên Tâm", "Càn", 6, "Khai", "Kim", None, "★○"),
]


def font(path, size):
    return ImageFont.truetype(path, size)


def text_c(d, x, y, s, f, fill, anchor="ma"):
    d.text((x, y), s, font=f, fill=fill, anchor=anchor)


def main():
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)

    # --- Dau trang: phieu dau ban gon (theo mau) ---
    text_c(d, W // 2, 18, "BÀN KỲ MÔN  ·  B7", font(BOLD, 40), HEADER_FG)
    text_c(d, W // 2, 68, "16:51 · 11/12/2026 (3/11 âm) · Đại Tuyết · Hạ Nguyên · Âm Độn 1 cục",
           font(REG, 28), HEADER_SUB)
    text_c(d, W // 2, 104, "Trực Phù Thiên Bồng 6  ·  Trực Sử Hưu Môn 2  ·  Không vong: Tuất Hợi",
           font(REG, 28), HEADER_SUB)

    # --- Ban 3x3 ---
    for i, o in enumerate(BAN):
        cx, cy = (i % 3) * CELL, HEADER_H + (i // 3) * CELL
        if o is None:  # trung cung
            d.rectangle([cx, cy, cx + CELL - 1, cy + CELL - 1], fill=NEN["Thổ"],
                        outline=VIEN["Thổ"], width=2)
            text_c(d, cx + CELL // 2, cy + 108, "Quý", font(BOLD, 96), QUY)
            text_c(d, cx + CELL // 2, cy + 238, "5", font(REG, 34), HEADER_SUB)
            continue
        than, mon, can_t, tinh, can_d, tinh_d, cung, so, mon_d, hanh, cam, dau = o
        d.rectangle([cx, cy, cx + CELL - 1, cy + CELL - 1], fill=NEN[hanh],
                    outline=VIEN[hanh], width=2)
        # Hang huy hieu (goc phai, khong de chu)
        if dau:
            f = font(BOLD, 30)
            w = sum(d.textlength(ch, font=f) + 6 for ch in dau)
            x = cx + CELL - 16 - w
            for ch in dau:
                d.text((x, cy + 8), ch, font=f, fill=MARK[ch])
                x += d.textlength(ch, font=f) + 6
        # 1. Bat than
        text_c(d, cx + CELL // 2, cy + 44, than, font(BOLD, 39), THAN)
        # 2-3. Khoi 2 cot LECH: trai mon/tinh, phai can (1 chu)
        xl, xr = cx + 18, cx + CELL - 18
        for y, trai, can in ((cy + 108, mon, can_t), (cy + 156, tinh, can_d)):
            d.text((xl, y), trai, font=font(BOLD, 36), fill=MON_TINH)
            d.text((xr, y), can, font=font(BOLD, 36), fill=CAN[CAN_HANH[can]],
                   anchor="ra")
        # 4. Cam Quy (chi cung nhan gui)
        y_duoi = cy + 212
        if cam:
            text_c(d, cx + CELL // 2, y_duoi, f"Cầm {cam}", font(BOLD, 33), CAM)
            y_duoi = cy + 252
        # 5-6. Sao dia + cung/so/cua dia
        text_c(d, cx + CELL // 2, y_duoi, tinh_d, font(REG, 30), DIA)
        text_c(d, cx + CELL // 2, y_duoi + 40,
               f"{cung.upper()} - {so} - {mon_d.upper()}", font(REG, 30), DIA)

    # --- Chu giai duoi ban ---
    y0 = HEADER_H + CELL * 3
    text_c(d, W // 2, y0 + 14, "★ Trực phù  ·  ◆ Trực sử  ·  ○ Không vong  ·  ➤ Dịch mã",
           font(REG, 28), HEADER_SUB)
    text_c(d, W // 2, y0 + 54, "Nam trên · Bắc dưới — theo Lạc Thư",
           font(REG, 28), HEADER_SUB)

    out = "/home/hatch/workspace/tinh-que-td/docs/nghien-cuu/mau-ban-ky-mon/mau-ban-ky-mon.png"
    img.save(out)
    print("saved", out, img.size)


if __name__ == "__main__":
    main()
