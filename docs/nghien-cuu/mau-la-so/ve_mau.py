#!/usr/bin/env python3
from PIL import Image, ImageDraw, ImageFont
W,H=1080,1400
img=Image.new('RGB',(W,H),(254,248,220)); d=ImageDraw.Draw(img)
F='/usr/share/fonts/truetype/noto/'
def f(s,b=False): return ImageFont.truetype(F+('NotoSans-CondensedBold.ttf' if b else 'NotoSans-Condensed.ttf'),s)
# fixed tiers
CAN=f(22,True); CUNG=f(26,True); TUOI=f(22); CHINH=f(30,True); PHU=f(24); FOOT=f(22); FOOTB=f(22,True)
RED=(185,28,28); INK=(31,41,55); GREEN=(22,101,52); GRAY=(107,114,128); GOLD=(146,64,14)
cells={
(0,0):("Q.Tỵ","TỬ TỨC","36",["Thiên Phủ (Đ)"],["Văn Khúc (Đ)","Hóa Khoa (Đ)","Quốc Ấn","Thiên Phúc","Thiên Mã (Đ)","Thiên Thọ","L.Lộc Tồn"],["Tướng Quân","Điều Khách"],"Hợi","Tuyệt","Tháng 12","Triệt"),
(1,0):("G.Ngọ","PHU THÊ","26",["Thiên Đồng (H)","Thái Âm (H)"],["Thiên Việt","Thiên Trù"],["Tiểu Hao (H)","Trực Phù","L.Thái Tuế","L.Kình Dương"],"Tị","Mộ","Tháng 1",""),
(2,0):("Ấ.Mùi","HUYNH ĐỆ","16",["Vũ Khúc (M)","Tham Lang (M)"],["Thai Phụ","Thanh Long","Hoa Cái"],["Thái Tuế"],"Sửu","Tử","Tháng 2",""),
(3,0):("B.Thân","MỆNH","6",["Thái Dương (H)","Cự Môn (Đ)"],["Hóa Lộc (Đ)","Hóa Quyền (Đ)","Hồng Loan","Thiên Y","Lực Sĩ","Thiếu Dương","L.Thiên Mã"],["Hỏa Tinh (H)","Đà La (H)","Thiên Không","Thiên Diêu (H)","Cô Thần","Kiếp Sát","L.Tang Môn"],"Dần","Bệnh","Tháng 3",""),
(0,1):("N.Thìn","TÀI BẠCH","46",[],["Thiên Quý","Tấu Thư","Phúc Đức","Thiên Đức"],["Thiên Hình (H)","Quả Tú","Thiên La","L.Đà La"],"Tuất","Thai","Tháng 11","Triệt"),
(3,1):("Đ.Dậu","PHỤ MẪU","116",["Thiên Tướng (H)"],["Văn Xương (H)","Lộc Tồn (B)","Bác Sỹ","Thiên Quan"],["Hóa Kỵ (H)","Tang Môn (Đ)"],"Mão","Suy","Tháng 4",""),
(0,2):("T.Mão","TẬT ÁCH","56",["Liêm Trinh (H)","Phá Quân (H)"],["Hữu Bật","Thiên Giải","Phong Cáo","Thiên Tài","Giải Thần","Phượng Các"],["Phi Liêm","Lưu Hà","Bạch Hổ (Đ)","Thiên Sứ"],"Dậu","Dưỡng","Tháng 10",""),
(3,2):("M.Tuất","PHÚC ĐỨC","106",["Thiên Cơ (M)","Thiên Lương (M)"],["Ân Quang","Thiếu Âm"],["Địa Không (H)","Kình Dương (Đ)","Quan Phù","Địa Võng"],"Thìn","Đế Vượng","Tháng 5","Tuần"),
(0,3):("C.Dần","THIÊN DI","66",[],["Thiên Khôi","Thiên Hỷ","Địa Giải","Hỷ Thần","Đường Phù","Long Đức"],["L.Bạch Hổ"],"Thân","Trường Sinh","Tháng 9",""),
(1,3):("T.Sửu","NÔ BỘC","76",[],["Tam Thai","Bát Tọa"],["Bệnh Phù","Tuế Phá","Phá Toái","Thiên Hư (Đ)","Đẩu Quân","Thiên Thương"],"Mùi","Mộc Dục","Tháng 8",""),
(2,3):("C.Tý","QUAN LỘC","86",[],["Đào Hoa","LN Văn Tinh","Nguyệt Đức"],["Địa Kiếp (H)","Đại Hao (H)","Tử Phù","L.Thiên Khốc","L.Thiên Hư"],"Ngọ","Quan Đới","Tháng 7",""),
(3,3):("K.Hợi","ĐIỀN TRẠCH","96",["Tử Vi (B)","Thất Sát (V)"],["Tả Phù","Long Trì"],["Linh Tinh (H)","Phục Binh","Quan Phù","Thiên Khốc (H)"],"Tỵ","Lâm Quan","Tháng 6","Tuần"),
}
cw,ch=W//4,H//4
for (cx,cy),(can,cung,tuoi,chinh,left,right,chi,ts,thang,badge) in cells.items():
    x,y=cx*cw,cy*ch
    bg=(255,233,216) if cung=="MỆNH" else (246,248,216) if "PHÚC" in cung else (254,248,220)
    d.rectangle([x,y,x+cw-1,y+ch-1],fill=bg,outline=(120,90,40),width=2)
    if cung=="TỬ TỨC": d.rectangle([x+2,y+2,x+cw-3,y+ch-3],outline=(217,119,6),width=4)
    d.text((x+8,y+6),can,font=CAN,fill=RED)
    tw=d.textlength(cung,font=CUNG); d.text((x+(cw-tw)/2,y+4),cung,font=CUNG,fill=INK)
    tw=d.textlength(tuoi,font=TUOI); d.text((x+cw-8-tw,y+6),tuoi,font=TUOI,fill=INK)
    yy=y+38
    for s in chinh:
        tw=d.textlength(s,font=CHINH); d.text((x+(cw-tw)/2,yy),s,font=CHINH,fill=RED); yy+=32
    yy+=4
    for i in range(max(len(left),len(right))):
        if i<len(left):
            c=GRAY if left[i].startswith('L.') else GREEN if i%3==0 else INK
            d.text((x+8,yy),left[i],font=PHU,fill=c)
        if i<len(right):
            c=GRAY if right[i].startswith('L.') else RED if '(H)' in right[i] else INK
            tw=d.textlength(right[i],font=PHU); d.text((x+cw-8-tw,yy),right[i],font=PHU,fill=c)
        yy+=26
    fy=y+ch-30
    d.text((x+8,fy),chi,font=FOOT,fill=INK)
    tw=d.textlength(ts,font=FOOTB); d.text((x+(cw-tw)/2,fy),ts,font=FOOTB,fill=INK)
    tw=d.textlength(thang,font=FOOT); d.text((x+cw-8-tw,fy),thang,font=FOOT,fill=INK)
    if badge:
        tw=d.textlength(badge,font=FOOTB); bx=x+(cw-tw)/2-8
        d.rounded_rectangle([bx,y+ch-62,bx+tw+16,y+ch-34],6,fill=(0,0,0))
        d.text((bx+8,y+ch-58),badge,font=FOOTB,fill=(255,255,255))
# center
x,y=cw,ch; d.rectangle([x,y,x+2*cw-1,y+2*ch-1],fill=(255,251,232),outline=(120,90,40),width=2)
# yin-yang watermark behind center text
ov=Image.new('RGBA',(W,H),(0,0,0,0)); od=ImageDraw.Draw(ov)
cx0,cy0,r=x+cw,y+ch,190
od.ellipse([cx0-r,cy0-r,cx0+r,cy0+r],fill=(255,255,255,70),outline=(120,90,40,90),width=3)
od.pieslice([cx0-r,cy0-r,cx0+r,cy0+r],90,270,fill=(60,40,10,28))
od.ellipse([cx0-r//2,cy0-r,cx0+r//2,cy0],fill=(255,255,255,70))
od.ellipse([cx0-r//2,cy0,cx0+r//2,cy0+r],fill=(60,40,10,28))
od.ellipse([cx0-28,cy0-r//2-28,cx0+28,cy0-r//2+28],fill=(60,40,10,38))
od.ellipse([cx0-28,cy0+r//2-28,cx0+28,cy0+r//2+28],fill=(255,255,255,90))
img.paste(Image.alpha_composite(img.convert('RGBA'),ov).convert('RGB'),(0,0)); d=ImageDraw.Draw(img)
lines=[("LÁ SỐ TỬ VI",f(34,True),RED),("Năm: 1991  Tân Mùi",f(26),INK),("Tháng: 09 (8)  Đinh Dậu",f(26),INK),("Ngày: 10 (3)  Quý Mùi",f(26),INK),("Giờ: 02 giờ 00  Quý Sửu",f(26),INK),("Năm xem: 2026  Bính Ngọ · 36 tuổi",f(26),INK),("",f(20),INK),("Âm Dương: Âm Nam",f(26),INK),("Mệnh: Lộ Bàng Thổ",f(26),INK),("Cục: Hỏa Lục Cục",f(26),INK),("Chủ Mệnh: Liêm Trinh",f(26),INK),("Chủ Thân: Thiên Tướng",f(26),INK),("",f(20),INK),("Âm Dương nghịch lý",f(26,True),(37,99,235)),("Cục sinh Mệnh",f(26,True),(37,99,235)),("Thân cư Phúc Đức",f(26,True),(37,99,235))]
yy=y+36
for t,font,c in lines:
    tw=d.textlength(t,font=font); d.text((x+(2*cw-tw)/2,yy),t,font=font,fill=c); yy+=40
img.save('mau-la-so-3.png')
print('ok')
