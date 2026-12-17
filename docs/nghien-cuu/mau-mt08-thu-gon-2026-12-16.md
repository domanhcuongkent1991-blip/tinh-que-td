# Mẫu MT-08 — Thu gọn Luận nhanh/Luận sâu (16/12/2026)

Mốc code nền: `00fc12e` (1.0.0-2017). Thiết kế:
`~/workspace/your_files/ai-luan-sau/thiet-ke-mt08-09-10-2026-12-15.md`
mục 1 + quyết gom mục 5 (dải nhịp ẩn khi đóng, không nhớ mở/đóng
chuyến đầu — chủ nhân đã duyệt).

## Thay đổi phạm vi theo làm rõ của chủ nhân (16/12/2026)

Thay phạm vi tóm tắt đóng trong thiết kế cũ: app không tự luận
giải ngay sau lập lá số. Mặc định chỉ hiện lá số + nút Luận
nhanh/Luận sâu đóng; **mọi phần luận tự sinh (nhanh, sâu,
offline, AI) không hiện nội dung cho tới khi bấm mở từng phần**.
Trạng thái đóng chỉ có:

- Luận nhanh: tiêu đề "Luận nhanh — cung X · khung Y" (cung/khung
  đang chọn, đổi cung trên bàn khi đóng cập nhật tiêu đề ngay),
  nhãn nguồn "Thử nghiệm — chưa duyệt chuyên gia · kiểm mã căn
  cứ", nút "Mở Luận nhanh". Cung ngoài thí điểm dòng "chưa có
  luận nhanh" cũng chỉ hiện khi mở.
- Luận sâu: tiêu đề "Luận sâu — năm YYYY", nhãn nguồn đầy đủ
  (bài AI: "AI diễn đạt · kiểm mã căn cứ (bản thử nghiệm)"),
  badge trạng thái AI tập đóng 6 trạng thái nguyên văn, nút
  "Mở Luận sâu", kèm nút "Hủy lượt AI" khi đang chạy. Thông báo
  trạng thái chi tiết chỉ hiện khi mở; khi đóng badge (liveRegion)
  nói trạng thái. Thẻ hỏi hiện/ẩn tháng lần đầu và nút thu hồi
  đồng ý cũng chỉ hiện khi mở.

Mở độc lập từng thẻ, nút "Thu gọn" cuối thẻ đã mở, trạng thái
mở/đóng sống trong State trang lá số (rời trang vào lại về đóng,
không SharedPreferences chuyến đầu), phần ẩn không dựng khi đóng,
chụp ảnh lá số giữ nguyên phạm vi bàn lá số. Cấm ellipsis dòng
lõi/tiêu đề/nhãn nguồn/badge ở phóng 100/130/200% (xuống dòng tự
nhiên), vùng chạm nút mở/hủy ≥48dp, TalkBack nút mở/đóng
button+expanded nhãn sạch, thứ tự đọc Luận nhanh đóng → Luận sâu
đóng → bàn lá số; trong thẻ Luận sâu tiêu đề → nhãn nguồn →
badge → nút mở → nút hủy (sortKey), badge liveRegion.

## Mẫu màn 360×640dp (lá 12/3/1975 8:30 nam, năm xem 2026)

Ảnh: `mau-mt08-360x640-phong-{100,130,200}-{dong,mo-luan-nhanh,mo-luan-sau}.png`
cùng thư mục. Số đo chiều cao thẻ thật trong widget test
(`test/tuvi/mt08_thu_gon_test.dart`, font Noto đóng gói):

| Phóng chữ | Luận nhanh đóng | Luận sâu đóng | Hai thẻ đóng | % màn 640dp* | Mở Luận nhanh | Mở Luận sâu |
|---|---|---|---|---|---|---|
| 100% | 166,0dp | 149,0dp | 315,0dp | 49,2% | 905,0dp | 9.635,0dp |
| 130% | 197,0dp | 169,4dp | 366,4dp | 57,3% | 1.184,0dp | 14.885,0dp |
| 200% | 358,0dp | 353,4dp | 711,4dp | 111,2% | 2.294,0dp | 33.589,4dp |

\* Chưa tính tiêu đề trang, lề và khoảng cách giữa hai thẻ; hàng
nút công cụ lá số (Thu nhỏ/Phóng to/Chụp ảnh…) vẫn nằm giữa hai
thẻ và bàn lá số như cũ, ngoài phạm vi MT-08. Ở phóng 100% bàn
lá số đã lộ phần trên ở đáy màn đầu, cuộn ngắn thấy trọn bàn.

Mục tiêu mềm thiết kế "hai thẻ đóng ≤~40% màn đầu" **không đạt**
kể cả ở 100% (49,2%): hai nút mở ≥48dp, nhãn nguồn đầy đủ xuống
2 dòng và tiêu đề cung·khung xuống 2 dòng ở khổ 360dp là phần
không cắt được theo luật cấm ellipsis/nhãn đầy đủ. Ghi số thật
theo thiết kế mục 1.2.2, không ép cắt chữ. Nếu muốn gọn hơn nữa
cần quyết riêng (vd nút "Mở" ngắn cạnh nhãn nguồn, hoặc chuyển
hàng nút công cụ xuống dưới bàn lá số).

Khối lớp 1 Luận sâu khi mở (mẫu nặng năm nhuận, chuỗi chạm trần,
`luan_sau_bo_cuc_test.dart`): 533,0dp ở 100%, 544,0dp ở 130%
(trần cũ 560dp vẫn đạt; badge cạnh nút mở không cộng chiều cao
khối), 1.128,0dp ở 200% (được cuộn, không cắt).

## Tương phản (đo từ màu giấy dó, test tự tính ≥4,5:1)

| Phần | Tỉ lệ |
|---|---|
| Badge chưa chạy/hủy (chuPhuDam trên theNoi) | 8,30:1 |
| Badge đang chạy/một phần (vangDam trên theNoi) | 6,23:1 |
| Badge bản AI (xanhTot trên theNoi) | 6,28:1 |
| Badge lỗi (doSonDam trên theNoi) | 8,29:1 |
| Nút mở (doSon trên the) | 6,31:1 |
| Nhãn nguồn (chuPhuDam trên the) | 8,06:1 |
| Tiêu đề (nauMuc trên the) | 13,58:1 |

## Kiểm chứng

- `test/tuvi/mt08_thu_gon_test.dart` (mới, 11 test): lập lá mới
  không lộ nội dung luận + phạm vi chụp ảnh; mở độc lập/thu gọn/
  tiêu điểm; rời trang về đóng; đổi cung/khung khi đóng chỉ đổi
  tiêu đề; badge 6 trạng thái nguyên văn + nhãn nguồn + hủy khi
  đóng + semantics expanded/liveRegion; đang chạy thu gọn rồi
  hủy khi đóng; lỗi khi đóng, AI một phần (thiếu 2/12 nhận định
  lớp 2 cả khi thử lại), đổi lá badge về chưa chạy + thẻ đóng;
  tương phản; mẫu 360×640 phóng 100/130/200 đóng + mở từng thẻ,
  không ellipsis ở 200%, vùng chạm ≥48dp.
- Test cũ cập nhật theo mặc định đóng: `luan_nhanh_bo_cuc_test.dart`,
  `luan_sau_bo_cuc_test.dart`, `luan_sau/luan_sau_noi_widget_test.dart`.

## Giới hạn

- Số đo font đóng gói trong widget test; font ColorOS trên
  realme 8 Pro có thể lệch vài dp — vẫn phải kiểm máy thật (thấy
  bàn lá số trong một cuộn ngắn, mở/đóng không nhảy offset khó
  chịu) trước bàn giao.
- Badge suy từ trạng thái lượt + mức gộp bài đang hiện, không lưu
  bền: rời trang vào lại bài về offline, badge về "Chưa chạy AI"
  (mất bài AI khi rời trang là giới hạn chấp nhận chuyến đầu).
- "Bản AI một phần" suy từ `lyDo` của lượt + tháng rơi khuôn ở
  tầng nối; không đụng `lib/tuvi/luan_sau/` (làn MT-09).
