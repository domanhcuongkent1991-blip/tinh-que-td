# Phản biện thiết kế — đánh giá độc lập báo cáo đề xuất cải tiến Tinh Quẻ

> Ngày 09/12/2026. Đối tượng: `de-xuat-cai-tien.md` + bộ tài liệu
> `docs/nghien-cuu/` + đối chiếu code/asset tại chỗ. Chỉ phản biện,
> không sửa code. Lưu ý: cây làm việc đang có thay đổi đợt 1 chưa
> commit nên số dòng có thể lệch nhẹ so với lúc báo cáo gốc viết;
> các kiểm chứng dưới đây dựa trên nội dung, không chỉ số dòng.

## Kết luận chung

Báo cáo gốc mạnh ở bằng chứng và phân loại, nhưng có 3 thiên lệch hệ
thống: (1) gắn sao ⭐ cho việc bị chặn bởi quyết định chưa chốt
(diễn giải phụ tinh CC BY-NC, Thể–Dụng cần chốt trường phái) khiến
thứ tự ưu tiên trông chắc chắn hơn thực tế; (2) ước lượng "buổi"
chưa gồm build/cài điện thoại thật và rà soát nội dung — hai khâu
đắt nhất của app này — nên tổng đợt 3 (8–11 buổi) lạc quan rõ:
riêng Kinh Dịch C1+B1+B4 đã 3,5–5 buổi, Tarot S1+U1+U2+F1 đã
3,5–6 buổi, cộng Tử Vi B1+U1+U2+F2 (3–4,5) và Core L5/L6/C5
(2–2,5) thì tổng thực tế 12–18 buổi; (3) vài đề xuất gộp việc rẻ
với việc rủi ro vào một mục (khóa ký + flavor + minify; credits =
"chặn rủi ro pháp lý") làm mờ quyết định thật cần chốt.

## Kiểm chứng bằng chứng (mẫu)

| Khẳng định báo cáo | Kiểm chứng | Kết quả |
|---|---|---|
| 161 đoạn / 84.530 ký tự `thoanTuProse` không được UI đọc | Đếm trực tiếp asset ngtt: 147 mục, 161 đoạn văn, 84.530 ký tự; grep `lib/kinhdich/pages/` không có `thoanTuProse` | Đúng |
| Prompt AI chỉ cấp tượng quẻ gốc, đòi luận hào động/quẻ biến | `prompts.dart` build(): chỉ có tên quẻ/hào động/quẻ biến + `giaiImage`; system đòi `giaiHaoDong`, `giaiQueBien` | Đúng |
| Tab lọc Tarot trống, tarot không ghi lịch sử | `history_repository.dart:27` khai 'tarot', grep `lib/tarot/` không gọi add | Đúng |
| `namXem` mặc định năm dương | `tuvi_input.dart:22` `DateTime.now().year` | Đúng |
| Credits khai tinix/Wilhelm, thiếu ziwei_core | `data_credits_page.dart:45-53` còn tinix; grep không thấy ziwei_core | Đúng |
| Một bản ghi hỏng sập danh sách | `_fromRow` ép kiểu + jsonDecode không bọc lỗi | Đúng |
| Release ký debug key | `build.gradle.kts` signingConfig debug + TODO | Đúng |
| Thuật ngữ "Nhà Ảo Ranh", "Xe Xa" trong dữ liệu | Có trong `laconthe_78_vi.json` và manifest RWS | Đúng |

Bằng chứng nền tin được. Điểm yếu nằm ở suy luận ưu tiên/ước lượng,
không ở dữ kiện.

## Chấm từng đề xuất lớn

### Kinh Dịch / Mai Hoa

**C1 Thể–Dụng + ngũ hành + quẻ hỗ thay "Đoán giải" — SỬA PHẠM VI.**
Thể–Dụng là trục luận quan hệ (sinh khắc giữa hai quái), còn
"Đoán giải" placeholder là đoạn tổng hợp ý quẻ — hai thứ khác loại;
đặt Thể–Dụng vào chỗ Đoán giải là lấp chỗ trống bằng nội dung không
tương đương, người dùng vẫn thiếu phần đọc ý quẻ. Rủi ro trường
phái thật: cách gán Thể/Dụng theo vị trí hào động khá thống nhất,
nhưng luận quẻ hỗ, mức khẳng định cát/hung theo sinh khắc, và câu
chữ diễn đạt mỗi sách một khác — đây là việc biên tập nội dung cần
chủ nhân duyệt mẫu câu, không phải 1,5–2,5 buổi code thuần. Luận
offline khẳng định deterministic ("Dụng khắc Thể → bất lợi") còn
đụng tuyên bố miễn trừ của app. Phương án rẻ hơn: ẩn mục Đoán giải
khi placeholder (việc đợt 1/2, gần như miễn phí), đưa thoán từ +
lời hào động lên đầu (B1) làm phần đọc chính, Thể–Dụng làm mục mở
rộng riêng với ngôn ngữ trung tính "theo quy ước Mai Hoa" sau khi
chủ nhân duyệt 3–5 câu mẫu. Ước lượng thật gồm duyệt nội dung:
3–4 buổi.

**A1 Hiện thoanTuProse — GIỮ NGUYÊN, nhưng chỉ ở trang chi tiết.**
Bằng chứng đúng và rẻ. Phản biện nhỏ: 84.530 ký tự là khối văn
Trình Di/Chu Hy nặng; nhét vào tab lời quẻ sẽ làm tab dài gấp
nhiều lần và trùng vai với các tab giải nghĩa sẵn có. Đặt khối mở
rộng đóng mặc định ở chi tiết quẻ, không đưa lên màn kết quả gieo.
0,5 buổi hợp lý.

**B4 Dữ kiện gốc cho AI + kiểm đầu ra — SỬA PHẠM VI (thu nhỏ).**
Cấp thêm lời hào động + thoán từ là đúng hướng, nhưng "kiểm đầu ra
khớp quẻ/hào chống bịa" chỉ kiểm được 3 trường định danh
(tenQue/haoDong/tenQueBien); phần luận giải vẫn bịa được nguyên
vẹn — đừng bán tính năng này như chống bịa. Kiểm tên quẻ bằng so
khớp chuỗi sẽ false-reject khi model viết biến thể tên (Khuê/Kuei,
dấu khác) → cảnh báo mềm, không chặn lưu. Prompt dài thêm tốn
token mỗi lượt và gửi văn bản Ngô Tất Tố ra nhà cung cấp AI là
quyết định dữ liệu cần ghi rõ. Thu nhỏ: chỉ thêm lời hào động +
tên quẻ biến, validate haoDong (số) + cảnh báo tên lệch. ~0,5–1
buổi thay vì 1–1,5.

### Tarot

**S1 Lịch sử lượt rút — GIỮ NGUYÊN nhưng đổi thứ tự phụ thuộc.**
Đúng là nền bắt buộc, nhưng báo cáo đặt C5 khung migration cùng
đợt 3 trong khi S1 tạo schema JSON mới — migration phải đi trước
hoặc gộp vào S1, nếu không lại thêm một định dạng không phiên bản.
Điểm yếu chưa nêu: lịch sử lưu {cardId, deckId} sẽ vỡ ảnh khi bộ
tự thêm bị xóa/đổi tên; cần snapshot tối thiểu tên lá + tên bộ để
thẻ lịch sử không thành cửa chết. "Lưu khi lật" mơ hồ khi lật từng
lá (U2) — chốt lưu khi lật lá đầu tiên hoặc khi đủ lá, ghi rõ.
Ước lượng 1 buổi thiếu phần thẻ/mở lại/snapshot: thật 1,5–2.

**F1 Trải bài 1/3 lá + câu hỏi — HOÃN sau S1+U2, thu nhỏ.**
Trải bài không chỉ là UI vị trí: tên vị trí là nội dung trường
phái, câu hỏi lưu vào lịch sử là dữ liệu cá nhân, và lá ngược đang
tắt làm trải 3 lá mất một nửa trục nghĩa — làm F1 trước khi chốt
lá ngược có thể phải làm lại model. 2–3 buổi lạc quan nếu gồm
nghĩa theo vị trí. Rẻ hơn: chip chọn sẵn 1/3 lá gắn nhãn vị trí
tĩnh (Quá khứ/Hiện tại/Tương lai) trên nền rút tự do hiện có,
không model mới — nhưng chỉ khi chủ nhân thật sự dùng trải bài;
app cá nhân rút tự do có thể đã đủ.

**U1 Chuẩn hoá thuật ngữ — HOÃN chờ chủ nhân, đừng mặc định "sửa".**
Báo cáo giả định tên phổ biến = đúng, tên lạ = lỗi. "Bà" cho Page,
"Xe Xa" có thể là chủ ý hệ thuật ngữ riêng (bộ Thái Dương tự thiết
kế dùng chung manifest nghĩa). Đổi tên hàng loạt chạm test ghim
tên, lịch sử đã lưu, tìm kiếm — và nếu chép hệ tên từ nguồn CC BY
thì phát sinh nghĩa vụ ghi công mới. Đây là quyết định biên tập của
chủ nhân, chi phí kỹ thuật rẻ nhưng chi phí quyết định không rẻ.
Giữ ở danh sách chờ chốt, không xếp đợt 3 như việc chắc chắn làm.

### Tử Vi

**F1 Diễn giải phụ tinh/tạp diệu + vô chính diệu — HOÃN (bỏ sao ⭐).**
Gắn sao cho việc tự ghi "chặn bởi CC BY-NC" là mâu thuẫn ưu tiên:
chưa chốt mô hình phát hành thì đây không phải việc đáng làm nhất
mà là việc chưa được phép làm theo hướng thương mại. Con số
"91/105 sao chưa nghĩa" cũng thổi phồng: gồm sao vòng (36/105)
vốn ít ai luận riêng từng sao; khoảng trống thật nhỏ hơn. Ước
lượng 2–3 buổi cho 662 mục text chưa kiểm chất lượng + quy ước
mượn sao vô chính diệu (tranh cãi trường phái) là lạc quan nhất
báo cáo — riêng rà soát biên tập đã vượt số đó. Phương án rẻ:
thay dòng "Chưa có diễn giải cho sao này (đợt 1)" bằng nghĩa nền
1 câu tự viết cho nhóm sao chính phụ phổ biến, hoặc ẩn sao chưa
nghĩa khỏi chi tiết; quyết dữ liệu lớn để đợt phát hành.

**B1 Năm xem theo Tết âm — SỬA PHẠM VI, cần ledger trước khi sửa.**
Đúng về quy ước năm âm, nhưng đổi mặc định làm bản ghi lịch sử cũ
mở lại cho tuổi/lưu hóa khác lúc lập (app lập lại từ input) —
báo cáo có nêu ở B6 nhưng B1 xếp trước B6. Cũng còn trường phái
mốc Lập Xuân cho lưu hóa. Làm B1 mà không có phienBanQuyTac +
ghi chú bản ghi cũ là tự tạo lệch âm thầm. Gộp B1+B6 phần phiên
bản quy tắc, ước lượng 1,5 buổi thay vì 1.

**U1/U2 Đọc lá trên điện thoại — GIỮ NGUYÊN.**
Chú giải ký hiệu + nhóm sao là cải tiến rẻ, không tranh cãi.
Phản biện: chữ 4,5pt hiệu dụng là vấn đề bố cục 4×4 cố định;
chú giải không chữa được việc sao trong ô không đọc nổi — cần
thử nghiệm máy thật và có thể phải cho phóng to ô/kéo xem. Ước
lượng 1–1,5 gồm máy thật là điểm trung thực hiếm, giữ.

### Core

**L1 Credits khớp thực tế — GIỮ NGUYÊN nhưng hạ tuyên bố.**
Credits đúng là việc rẻ nên làm, nhưng "chặn rủi ro pháp lý lớn
nhất" là quá lời: ghi công không chữa được CC BY-NC cấm thương
mại, không cấp phép cho tinix, và MPL-2.0 còn nghĩa vụ nguồn mã
của file đã sửa nếu có. Credits là vệ sinh hồ sơ, không phải cổng
pháp lý. Gỡ khai tinix trong khi script sinh asset còn đường sinh
lại nội dung đó (A4) thì credits mới lại sai ở lần chạy script
sau — L1 phải đi cùng A4 phần script, không tách đợt như hiện tại
(L1 đợt 2, A4 đợt phát hành).

**L2 Khóa ký/flavor/version — TÁCH NHỎ, hoãn phần nặng.**
Gộp 5 việc khác rủi ro: tạo khóa ký (không đảo ngược được, mất
khóa = mất đường cập nhật), flavor Test (phức tạp build), version
quy ước (rẻ), minify (rủi ro hỏng plugin, cần test riêng), icon.
App cá nhân chưa chốt phát hành thì khóa ký riêng tạo gánh nặng
cất giữ ngay mà lợi ích chỉ đến khi phân phối rộng. Rẻ hơn: quy
ước versionCode + ghi hồ sơ quy trình khóa ký vào tài liệu ngay;
tạo khóa + flavor + minify chờ quyết mô hình phát hành. Ước lượng
"1 buổi + cất khóa" giấu chi phí kỷ luật dài hạn.

**L3+L4 Lịch sử bền/xóa đúng phạm vi — GIỮ NGUYÊN, thêm điều kiện.**
Đúng và rẻ. Phản biện: bỏ qua bản ghi hỏng im lặng là che mất dữ
liệu; thẻ lỗi phải cho xem/xóa bản ghi hỏng và đếm số bản ghi bị
bỏ, không nuốt lặng. Xóa theo phạm vi cần xác nhận ghi rõ số bản
ghi sắp mất. Đây là việc đợt 2 thật sự.

## Thứ tự đợt 2–4: điểm không hợp lý

1. Đợt 2 tự nhận "không cần quyết nội dung lớn" nhưng chứa L1
   credits (phụ thuộc quyền Thái Dương + phạm vi phát hành theo
   chính bảng của báo cáo). Hoặc tách phần credits không tranh
   cãi (bổ sung MPL) làm trước, phần gỡ tinix/Thái Dương chờ chốt.
2. C5 migration đặt đợt 3 cùng S1 lịch sử Tarot — phải trước S1.
3. L5 bấm đúp AI tốn quota thật là lỗi người dùng chạm được nhưng
   xếp đợt 3, trong khi đợt 2 có mục thẩm mỹ hơn (S2 ảnh mờ,
   S4 trạng thái lật). Đổi L5 lên đợt 2, đẩy S4 xuống.
4. A4 dọn script/Credits Kinh Dịch xếp đợt phát hành, nhưng script
   hiện tại chạy lại sẽ lỗi/tái sinh nội dung rủi ro — đây là bẫy
   vận hành ngay, phần "chặn script sinh lại tinix/Wilhelm" nên
   lên đợt 2 (rẻ: gỡ fallback + assert nguồn), phần nội dung thay
   thế mới chờ phát hành.
5. Tổng buổi đợt 3 lạc quan ~1,5 lần như đã tính ở kết luận; đợt 2
   cộng dồn các mục con cũng chạm trần 6 buổi chưa gồm build/cài
   thật từng đợt — nên ghi rõ mỗi đợt +1 buổi kiểm chứng điện
   thoại thật.

## Bảng chấm tổng hợp

| Đề xuất | Chấm | Lý do một dòng |
|---|---|---|
| Thể–Dụng thay Đoán giải | Sửa phạm vi | Khác loại nội dung; ẩn placeholder + B1 trước, Thể–Dụng mục riêng sau duyệt câu mẫu |
| Hiện thoanTuProse | Giữ nguyên | Bằng chứng đúng, rẻ; chỉ ở chi tiết, đóng mặc định |
| Dữ kiện AI + kiểm đầu ra | Sửa phạm vi | Chỉ kiểm được định danh; thu nhỏ, cảnh báo mềm |
| Lịch sử Tarot | Giữ nguyên | Nền bắt buộc; migration đi trước, snapshot tên lá/bộ |
| Trải bài 1/3 lá | Hoãn | Chờ S1/U2 + chốt lá ngược; chip vị trí tĩnh rẻ hơn |
| Thuật ngữ Tarot | Hoãn | Quyết biên tập của chủ nhân, không mặc định là lỗi |
| Diễn giải phụ tinh | Hoãn | CC BY-NC chặn; con số 91/105 thổi phồng; ước lượng lạc quan nhất |
| Năm xem Tết âm | Sửa phạm vi | Gộp phiên bản quy tắc cho lịch sử cũ trước khi đổi |
| Đọc lá Tử Vi U1/U2 | Giữ nguyên | Rẻ, không tranh cãi; cần thử máy thật |
| Credits L1 | Giữ nguyên | Làm, nhưng không phải cổng pháp lý; đi cùng dọn script A4 |
| Khóa ký/flavor L2 | Hoãn phần nặng | Version/tài liệu làm ngay; khóa+flavor+minify chờ chốt phát hành |
| Lịch sử bền L3/L4 | Giữ nguyên | Rẻ, đúng; thẻ lỗi không nuốt lặng |
| Tóm tắt offline C2, thư viện 78 lá F2, AI Tarot/Tử Vi | Hoãn | Đúng chỗ đợt 4; không phản biện thứ tự |
| Cách cục/vận hạn Tử Vi | Hoãn | Tranh cãi trường phái + CC BY-NC, đúng chỗ chờ quyết |

Không đề xuất nào đáng "bỏ" hẳn; vấn đề của báo cáo là thứ tự,
mức khẳng định và ước lượng, không phải chọn sai việc.
