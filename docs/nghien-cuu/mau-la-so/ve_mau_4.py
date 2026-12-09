#!/usr/bin/env python3
"""Mẫu 4: học bố cục/màu lá tuvivietnam.vn, giữ nền vàng nhạt + âm dương chìm.
Màu sao theo ngũ hành quan sát từ ảnh mẫu: Mộc xanh lá, Hỏa đỏ,
Thổ cam đất, Kim xám, Thủy đen; sao lưu xám nhạt, không nghiêng.
Cột phải căn trái tại x cố định (không căn phải như app hiện tại)."""
from PIL import Image, ImageDraw, ImageFont

W, H = 1080, 1400
BG = (254, 248, 220)        # vàng nhạt đã duyệt
CENTER_BG = (255, 251, 232)
img = Image.new('RGB', (W, H), BG)
d = ImageDraw.Draw(img)
F = '/usr/share/fonts/truetype/noto/'
def f(s, b=False):
    return ImageFont.truetype(F + ('NotoSans-CondensedBold.ttf' if b else 'NotoSans-Condensed.ttf'), s)

# Cỡ chữ cố định từng tầng (canvas 1080px), theo tỉ lệ lá mẫu
CAN = f(19, True); CUNG = f(22, True); TUOI = f(19)
CHINH = f(29, True); PHU = f(21); PHU_B = f(21, True)
FOOT = f(20); FOOTB = f(20, True); BADGE = f(18, True)

MOC = (21, 128, 61); HOA = (200, 30, 30); THO = (194, 105, 0)
KIM = (107, 114, 128); THUY = (17, 24, 39); LUU = (138, 143, 152)
INK = (31, 41, 55); BLUE = (29, 78, 216); BORDER = (90, 70, 35)

# Màu theo ngũ hành của từng sao (quan sát ảnh mẫu 10/9/1991)
HANH = {
 'Thiên Phủ': THO, 'Thiên Đồng': THUY, 'Thái Âm': THUY, 'Vũ Khúc': KIM,
 'Tham Lang': MOC, 'Thái Dương': HOA, 'Cự Môn': THUY, 'Thiên Tướng': THUY,
 'Thiên Cơ': MOC, 'Thiên Lương': MOC, 'Liêm Trinh': HOA, 'Phá Quân': THUY,
 'Tử Vi': THO, 'Thất Sát': KIM,
 'Văn Khúc': THUY, 'Hóa Khoa': MOC, 'Quốc Ấn': THO, 'Thiên Phúc': THO,
 'Thiên Mã': HOA, 'Thiên Thọ': THO, 'Tướng Quân': MOC, 'Điều Khách': HOA,
 'Thiên Việt': HOA, 'Thiên Trù': THO, 'Tiểu Hao': HOA, 'Trực Phù': KIM,
 'Thai Phụ': KIM, 'Thanh Long': THUY, 'Hoa Cái': KIM, 'Thái Tuế': HOA,
 'Hóa Lộc': MOC, 'Hóa Quyền': MOC, 'Hồng Loan': THUY, 'Thiên Y': THUY,
 'Lực Sĩ': HOA, 'Thiếu Dương': HOA, 'Hỏa Tinh': HOA, 'Đà La': KIM,
 'Thiên Không': HOA, 'Thiên Diêu': THUY, 'Cô Thần': THO, 'Kiếp Sát': HOA,
 'Thiên Quý': THO, 'Tấu Thư': KIM, 'Phúc Đức': THO, 'Thiên Đức': HOA,
 'Thiên Hình': HOA, 'Quả Tú': THO, 'Thiên La': THUY,
 'Văn Xương': KIM, 'Lộc Tồn': THO, 'Bác Sỹ': THUY, 'Thiên Quan': HOA,
 'Hóa Kỵ': THUY, 'Tang Môn': MOC,
 'Hữu Bật': THUY, 'Thiên Giải': HOA, 'Phong Cáo': THO, 'Thiên Tài': MOC,
 'Giải Thần': MOC, 'Phượng Các': MOC, 'Phi Liêm': HOA, 'Lưu Hà': THUY,
 'Bạch Hổ': KIM, 'Thiên Sứ': THUY,
 'Ân Quang': MOC, 'Thiếu Âm': THUY, 'Địa Không': HOA, 'Kình Dương': KIM,
 'Quan Phù': HOA, 'Địa Võng': THO,
 'Thiên Khôi': HOA, 'Thiên Hỷ': HOA, 'Địa Giải': THO, 'Hỷ Thần': HOA,
 'Đường Phù': THO, 'Long Đức': THUY,
 'Tam Thai': THO, 'Bát Tọa': MOC, 'Bệnh Phù': THUY, 'Tuế Phá': HOA,
 'Phá Toái': HOA, 'Thiên Hư': THUY, 'Đẩu Quân': HOA, 'Thiên Thương': THO,
 'Đào Hoa': MOC, 'LN Văn Tinh': THUY, 'Nguyệt Đức': HOA, 'Địa Kiếp': HOA,
 'Đại Hao': HOA, 'Tử Phù': THUY,
 'Tả Phù': THO, 'Long Trì': THUY, 'Linh Tinh': HOA, 'Phục Binh': HOA,
 'Thiên Khốc': THUY,
}
# Sao phụ/tứ hóa in đậm ở lá mẫu (lục cát, tứ hóa, sao trọng yếu)
DAM = {'Văn Khúc','Hóa Khoa','Hóa Lộc','Hóa Quyền','Hồng Loan','Thiên Không',
       'Thiên Khôi','Thiên Hỷ','Hữu Bật','Thiên Việt','Lộc Tồn','Tả Phù',
       'Thiên Hình','Địa Kiếp','Linh Tinh','Hỏa Tinh'}

def mau_sao(ten):
    if ten.startswith('L.'):
        return LUU
    goc = ten.split(' (')[0].split(' [')[0]
    return HANH.get(goc, INK)

def font_sao(ten):
    goc = ten.split(' (')[0].split(' [')[0]
    return PHU_B if goc in DAM else PHU

cells = {
(0,0):("Q.Tỵ","TỬ TỨC","36",["Thiên Phủ (Đ)"],["Văn Khúc (Đ)","Hóa Khoa (Đ)","Quốc Ấn","Thiên Phúc","Thiên Mã (Đ)","Thiên Thọ","L.Lộc Tồn"],["Tướng Quân","Điều Khách"],"Hợi","Tuyệt","Tháng 12","Triệt"),
(1,0):("G.Ngọ","PHU THÊ","26",["Thiên Đồng (H)","Thái Âm (H)"],["Thiên Việt","Thiên Trù"],["Tiểu Hao (H)","Trực Phù","L.Thái Tuế","L.Kình Dương"],"Tị","Mộ","Tháng 1",""),
(2,0):("Ấ.Mùi","HUYNH ĐỆ","16",["Vũ Khúc (M)","Tham Lang (M)"],["Thai Phụ","Thanh Long","Hoa Cái"],["Thái Tuế"],"Sửu","Tử","Tháng 2",""),
(3,0):("B.Thân","MỆNH","6",["Thái Dương (H)","Cự Môn (Đ)"],["Hóa Lộc (Đ)","Hóa Quyền (Đ)","Hồng Loan","Thiên Y","Lực Sĩ","Thiếu Dương","L.Thiên Mã"],["Hỏa Tinh (H)","Đà La (H)","Thiên Không","Thiên Diêu (H)","Cô Thần","Kiếp Sát","L.Tang Môn"],"Dần","Bệnh","Tháng 3",""),
(0,1):("N.Thìn","TÀI BẠCH","46",[],["Thiên Quý","Tấu Thư","Phúc Đức","Thiên Đức"],["Thiên Hình (H)","Quả Tú","Thiên La","L.Đà La"],"Tuất","Thai","Tháng 11","Triệt"),
(3,1):("Đ.Dậu","PHỤ MẪU","116",["Thiên Tướng (H)"],["Văn Xương (H)","Lộc Tồn (B)","Bác Sỹ","Thiên Quan"],["Hóa Kỵ (H)","Tang Môn (Đ)"],"Mão","Suy","Tháng 4",""),
(0,2):("T.Mão","TẬT ÁCH","56",["Liêm Trinh (H)","Phá Quân (H)"],["Hữu Bật","Thiên Giải","Phong Cáo","Thiên Tài","Giải Thần","Phượng Các"],["Phi Liêm","Lưu Hà","Bạch Hổ (Đ)","Thiên Sứ"],"Dậu","Dưỡng","Tháng 10",""),
(3,2):("M.Tuất","PHÚC <THÂN>","106",["Thiên Cơ (M)","Thiên Lương (M)"],["Ân Quang","Thiếu Âm"],["Địa Không (H)","Kình Dương (Đ)","Quan Phù","Địa Võng"],"Thìn","Đế Vượng","Tháng 5","Tuần"),
(0,3):("C.Dần","THIÊN DI","66",[],["Thiên Khôi","Thiên Hỷ","Địa Giải","Hỷ Thần","Đường Phù","Long Đức"],["L.Bạch Hổ"],"Thân","Trường Sinh","Tháng 9",""),
(1,3):("T.Sửu","NÔ BỘC","76",[],["Tam Thai","Bát Tọa"],["Bệnh Phù","Tuế Phá","Phá Toái","Thiên Hư (Đ)","Đẩu Quân","Thiên Thương"],"Mùi","Mộc Dục","Tháng 8",""),
(2,3):("C.Tý","QUAN LỘC","86",[],["Đào Hoa","LN Văn Tinh","Nguyệt Đức"],["Địa Kiếp (H)","Đại Hao (H)","Tử Phù","L.Thiên Khốc","L.Thiên Hư"],"Ngọ","Quan Đới","Tháng 7",""),
(3,3):("K.Hợi","ĐIỀN TRẠCH","96",["Tử Vi (B)","Thất Sát (V)"],["Tả Phù","Long Trì"],["Linh Tinh (H)","Phục Binh","Quan Phù","Thiên Khốc (H)"],"Tỵ","Lâm Quan","Tháng 6","Tuần"),
}

cw, ch = W // 4, H // 4
badges = []
for (cx, cy), (can, cung, tuoi, chinh, left, right, chi, ts, thang, badge) in cells.items():
    x, y = cx * cw, cy * ch
    # Lá mẫu: mọi ô cùng nền, không tô Mệnh/Thân, không viền đại vận
    d.rectangle([x, y, x + cw - 1, y + ch - 1], fill=BG, outline=BORDER, width=2)
    # Đầu ô 1 hàng: can.chi trái nhỏ đậm đỏ sẫm, tên cung giữa đậm đen, tuổi phải
    d.text((x + 6, y + 5), can, font=CAN, fill=(160, 40, 20))
    tw = d.textlength(cung, font=CUNG)
    d.text((x + (cw - tw) / 2, y + 3), cung, font=CUNG, fill=INK)
    tw = d.textlength(tuoi, font=TUOI)
    d.text((x + cw - 6 - tw, y + 5), tuoi, font=TUOI, fill=INK)
    # Chính tinh căn giữa, đậm, to nhất ô, màu ngũ hành
    yy = y + 34
    for s in chinh:
        tw = d.textlength(s, font=CHINH)
        d.text((x + (cw - tw) / 2, yy), s, font=CHINH, fill=mau_sao(s))
        yy += 32
    yy += 2
    # Sao phụ 2 cột: cả hai cột căn trái tại x cố định, rãnh giữa rõ
    x_left, x_right = x + 6, x + cw // 2 + 2
    for i in range(max(len(left), len(right))):
        if i < len(left):
            d.text((x_left, yy), left[i], font=font_sao(left[i]), fill=mau_sao(left[i]))
        if i < len(right):
            d.text((x_right, yy), right[i], font=font_sao(right[i]), fill=mau_sao(right[i]))
        yy += 24
    # Chân ô sát đáy: chi trái | Trường Sinh giữa đậm | Tháng phải
    fy = y + ch - 50
    d.text((x + 6, fy), chi, font=FOOT, fill=INK)
    tw = d.textlength(ts, font=FOOTB)
    d.text((x + (cw - tw) / 2, fy), ts, font=FOOTB, fill=INK)
    tw = d.textlength(thang, font=FOOT)
    d.text((x + cw - 6 - tw, fy), thang, font=FOOT, fill=INK)
    if badge:
        badges.append((x, y, badge))

# Ô giữa 2x2: nền vàng nhạt hơn + âm dương chìm sau chữ (đã duyệt)
x, y = cw, ch
d.rectangle([x, y, x + 2 * cw - 1, y + 2 * ch - 1], fill=CENTER_BG, outline=BORDER, width=2)
ov = Image.new('RGBA', (W, H), (0, 0, 0, 0)); od = ImageDraw.Draw(ov)
cx0, cy0, r = x + cw, y + ch, 190
od.ellipse([cx0-r, cy0-r, cx0+r, cy0+r], fill=(255,255,255,60), outline=(120,90,40,80), width=3)
od.pieslice([cx0-r, cy0-r, cx0+r, cy0+r], 90, 270, fill=(60,40,10,24))
od.ellipse([cx0-r//2, cy0-r, cx0+r//2, cy0], fill=(255,255,255,60))
od.ellipse([cx0-r//2, cy0, cx0+r//2, cy0+r], fill=(60,40,10,24))
od.ellipse([cx0-28, cy0-r//2-28, cx0+28, cy0-r//2+28], fill=(60,40,10,34))
od.ellipse([cx0-28, cy0+r//2-28, cx0+28, cy0+r//2+28], fill=(255,255,255,80))
img.paste(Image.alpha_composite(img.convert('RGBA'), ov).convert('RGB'), (0, 0))
d = ImageDraw.Draw(img)

# Ô giữa học lá mẫu: nhãn đen căn trái, giá trị xanh dương; kết luận xanh đậm
title = "LÁ SỐ TỬ VI"
tw = d.textlength(title, font=f(32, True))
d.text((x + (2 * cw - tw) / 2, y + 28), title, font=f(32, True), fill=BLUE)
rows = [("Năm:", "1991", "Tân Mùi"), ("Tháng:", "09 (8)", "Đinh Dậu"),
        ("Ngày:", "10 (3)", "Quý Mùi"), ("Giờ:", "02 giờ 00", "Quý Sửu"),
        ("Năm xem:", "2026", "Bính Ngọ"), ("", "36 tuổi", "")]
yy = y + 92
for lab, v1, v2 in rows:
    d.text((x + 70, yy), lab, font=f(25, True), fill=INK)
    d.text((x + 210, yy), v1, font=f(25), fill=BLUE)
    d.text((x + 350, yy), v2, font=f(25), fill=BLUE)
    yy += 38
yy += 14
rows2 = [("Âm Dương:", "Âm Nam"), ("Mệnh:", "Lộ Bàng Thổ"),
         ("Cục:", "Hỏa Lục Cục"), ("Chủ Mệnh:", "Liêm Trinh"),
         ("Chủ Thân:", "Thiên Tướng")]
for lab, v in rows2:
    d.text((x + 70, yy), lab, font=f(25, True), fill=INK)
    d.text((x + 210, yy), v, font=f(25), fill=BLUE)
    yy += 38
yy += 18
for t in ["Âm Dương nghịch lý", "Cục sinh Mệnh", "Thân cư Phúc Đức"]:
    d.text((x + 150, yy), t, font=f(26, True), fill=BLUE)
    yy += 40

for bx0, by0, badge in badges:
    tw = d.textlength(badge, font=BADGE)
    bx = bx0 + (cw - tw) / 2 - 7
    d.rectangle([bx, by0 + ch - 26, bx + tw + 14, by0 + ch - 2], fill=(0, 0, 0))
    d.text((bx + 7, by0 + ch - 24), badge, font=BADGE, fill=(255, 255, 255))
img.save('mau-la-so-4.png')
print('ok mau-la-so-4.png')
