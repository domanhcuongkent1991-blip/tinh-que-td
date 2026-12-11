# Trải bài Tarot — nghiên cứu ngắn và bộ cốt lõi đã triển khai

> Ngày lập: 2026-12-09 (làn C, vấn đề test đợt 2 mục 5).
> Nguồn quy ước: `tarot.md` mục 3 (đã đối chiếu nguồn công khai ở đó).
> Đây là quy ước diễn giải truyền thống, mang tính tham khảo.

## Nguyên tắc

Một trải bài không chỉ là số lá: gồm câu hỏi/phạm vi, số lá, tên và
thứ tự vị trí, bố cục, quy ước lá ngược và cách tổng hợp. Vị trí phải
gán **trước** khi rút/lật. App trước đây rút tự do 1–10 lá không vị
trí; rút 3 lá chưa phải trải 3 lá, rút 10 lá chưa phải Celtic Cross.

## Các cách trải đã cân nhắc (theo tarot.md mục 3.2)

| Trải | Số lá | Quyết định đợt này |
|---|---:|---|
| Một lá/chủ đề hôm nay | 1 | **Làm** (`mot_la`) |
| Ba lá hành động: Tình huống–Trở ngại–Lời khuyên | 3 | **Làm** (`ba_la_hanh_dong`) |
| Ba lá thời gian: Quá khứ–Hiện tại–Hướng sắp tới | 3 | **Làm** (`ba_la_thoi_gian`) |
| Năm lá chữ thập / quan hệ 5 / quyết định 5 | 5 | Hoãn — nhiều biến thể vị trí, cần chốt bản |
| Móng ngựa (Horseshoe) | 7 | Hoãn — biến thể vị trí 3–6 khác nhau giữa nguồn |
| Celtic Cross | 10 | **Làm** (`celtic_cross`), vị trí đóng băng dưới đây |
| Có/không (yes/no) | 1–3 | Không làm — cách gán có/không còn tranh cãi |

Rút tự do 1–10 lá không vị trí vẫn giữ làm lựa chọn mặc định.

## Celtic Cross — bản đóng băng của app

Vị trí 3–6 có biến thể giữa các nguồn; app chốt một bản (tarot.md
mục 3.3) và lưu theo `spreadId + positionIndex`. Đổi thứ tự/tên vị
trí sau này phải tạo id trải mới, không sửa lặng lẽ bản đã phát hành.

1. Hiện tại — điều cốt lõi đang diễn ra.
2. Điều cản — điều đối nghịch/làm phức tạp lá 1.
3. Gốc rễ — nguyên nhân sâu, thói quen cũ, nền tảng ẩn.
4. Quá khứ gần — điều vừa qua còn ảnh hưởng.
5. Mục tiêu — điều ý thức hướng tới/khả năng tốt nhất.
6. Tương lai gần — điều sắp bước vào.
7. Bản thân — người hỏi đang đứng ở đâu.
8. Môi trường — người khác/hoàn cảnh bên ngoài.
9. Hy vọng và nỗi sợ — điều vừa mong vừa sợ.
10. Kết quả hướng tới — xu hướng nếu giữ nguyên đà.

## Quyết định triển khai

- Định nghĩa trải ở `lib/tarot/model/tarot_spread.dart`; mỗi vị trí có
  tên + câu hỏi ý nghĩa, hiển thị trên ô lá và trong thẻ nghĩa.
- Lá rút theo trải mang `spreadId + viTriIndex`; trộn lại thì vị trí
  thuộc về ô, lá rơi vào ô nào mang vị trí ô đó. Rút không trùng,
  lật lá và nghĩa theo bộ gốc (`deckId`) giữ nguyên như trước.
- Lá ngược vẫn tắt toàn cục (`kRutLaNguoc = false`, chốt 2026-12-02)
  nên lá "Điều cản" không xoay ngang — tránh nhầm với lá ngược.
- Bố cục Celtic Cross hiện xếp lưới theo thứ tự vị trí 1→10 kèm nhãn,
  chưa vẽ hình thập tự + cột dọc; trên màn hình dọc nhãn vị trí đọc
  rõ hơn hình thu nhỏ. Vẽ bố cục hình học là việc riêng nếu chủ nhân
  yêu cầu.
- Chưa làm: ô nhập câu hỏi, lịch sử lần rút, đoạn tổng hợp theo vị
  trí, trải 5/7 lá. Lịch sử khi làm phải lưu `spreadId`,
  `positionIndex`, `deckId`, `cardId`, chiều lá, câu hỏi, thời gian.

## Cấu trúc trả lời bài của AI (bổ sung 09/12/2026)

Sự cố ảnh test 16:45 ngày 09/12/2026: kết quả AI hiện nguyên JSON
`{"tongQuan": ...}` ra giao diện. Nguyên nhân: parser chỉ nhận JSON
hợp lệ trọn vẹn; JSON cụt/hỏng (model cắt cụt, dấu ngoặc kép chưa
thoát, xuống dòng thật trong chuỗi) thì fallback hiện nguyên văn —
mẫu fallback mượn từ Kinh Dịch (`HienThiLuanGiaiAI`), nơi text thô
thường là văn xuôi nên ít lộ, còn Tarot thì lộ code.

Cách đọc bài trên mạng (đối chiếu 09/12/2026): làm rõ câu hỏi →
chọn trải → đọc từng lá trong vị trí (vị trí hỏi gì + nghĩa lõi của
lá + ngữ cảnh người hỏi) → nhìn bức tranh chung (chủ đề lặp/mâu
thuẫn, tỉ lệ Ẩn Chính/Ẩn Phụ, chất bài áp đảo) → liên kết thành một
câu chuyện, không đọc các lá rời nhau → trả lời câu hỏi dạng xu
hướng có điều kiện, không phán tương lai cố định → lời khuyên hành
động. Nguồn: ORAE Tarot "How to Read Tarot: 7 Steps"
(https://orae.tw/en/blog/tarot-reading-step-by-step), Hunch Tarot
trải 3 lá (https://www.hunchtarot.com/tarot-spreads/three-card/),
Astra Tarot "One Story, Not a List"
(https://astratarot.net/blog/spiritual/tarot-spread-as-story),
hieu.asia học Tarot (https://www.hieu.asia/learn/tarot).

Áp vào prompt AI Tarot: 5 trường `tongQuan` (bức tranh chung) →
`chiTiet` (từng lá theo vị trí) → `lienKet` (liên kết/diễn biến) →
`cauHoi` (trả lời thẳng, nêu điều kiện) → `loiKhuyen` (hành động
cụ thể); viết gọn từng trường để tránh bị cắt cụt; cấm bịa lá/vị
trí, cấm khẳng định số phận. Parser cứu hộ từng trường khi JSON
cụt/hỏng, `chiTiet` dạng mảng ghép thành đoạn văn; không trích
được thì báo lỗi rõ — không bao giờ hiện JSON/code thô.
