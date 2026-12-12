# Nghiên cứu Tarot cho app Tinh Quẻ

> Ngày lập: 2026-12-09. Phạm vi: tài liệu tra cứu để đối chiếu thiết kế/nội dung, không sửa code.
> Đây không phải tư vấn pháp lý. Mục giấy phép chỉ tóm tắt điều nguồn công khai tuyên bố; trước khi phát hành/thương mại hoá vẫn cần kiểm chứng chuỗi quyền của đúng file đang đóng gói.

## 0. Cách đọc mức tin cậy

- **[Đã xác minh]** — kiểm trực tiếp trong repo Tinh Quẻ ngày 2026-12-09, hoặc nhiều nguồn độc lập cùng ghi một dữ kiện cấu trúc/lịch sử.
- **[Nguồn tổng hợp]** — quy ước diễn giải phổ biến trong sách/web Tarot hiện đại; dùng được làm khung nội dung nhưng không phải sự thật thực nghiệm.
- **[Còn tranh cãi / khác trường phái]** — các hệ Tarot không thống nhất; app phải chọn một quy ước và ghi rõ, không trộn lặng lẽ.

Kết luận ngắn:

1. **[Đã xác minh]** App đã đúng khung 78 lá: 22 lá nhóm `Trọng` + 4 chất × 14 lá; hai bộ đóng gói `rws_1910` và `thai_duong`, mỗi bộ đủ 78 ảnh lá + mặt lưng.
2. **[Đã xác minh]** App hiện là **rút tự do 1–10 lá** (mặc định 3), chưa phải hệ trải bài có vị trí: chưa có tên vị trí, câu hỏi, bố cục Celtic Cross hay diễn giải theo vị trí.
3. **[Đã xác minh]** Lá ngược đã có dữ liệu và hiển thị, nhưng đang tắt toàn cục bằng `kRutLaNguoc = false` theo quyết định ghi trong code ngày 2026-12-02.
4. **[Nguồn tổng hợp]** Nếu bổ sung trải bài, thứ tự hợp lý là 1 lá → 3 lá có vị trí → 5 lá → Celtic Cross 10 lá; không cần nhảy thẳng Celtic Cross.
5. **[Đã xác minh từ nguồn]** Nguồn dữ liệu tiếng Việt có giấy phép rõ nhất tìm được là Nhật Nguyệt: 22 Ẩn chính + 56 Ẩn phụ, CC BY 4.0. Các trang Tarot tiếng Việt phổ biến khác không thấy tuyên bố giấy phép tái sử dụng trong lượt tra này nên chỉ nên tham khảo ý, không sao chép nguyên văn.

---

## 1. Cấu trúc 78 lá

### 1.1 Khung chuẩn

**[Đã xác minh]**

| Phần | Số lá | Cấu tạo | Vai trò diễn giải thường gặp [Nguồn tổng hợp] |
|---|---:|---|---|
| Ẩn chính (Major Arcana) | 22 | Đánh số 0–21, từ The Fool đến The World | Chủ đề lớn, bước ngoặt, bài học/động lực bao trùm |
| Ẩn phụ (Minor Arcana) | 56 | 4 chất × 14 lá | Tình huống đời thường, hành động, cảm xúc, suy nghĩ, nguồn lực |
| Lá số trong Ẩn phụ | 40 | Mỗi chất Át (Ace) đến 10 | Tiến trình/giai đoạn trong lĩnh vực của chất |
| Lá triều đình/court cards | 16 | Mỗi chất 4 lá: Page, Knight, Queen, King | Người, vai trò, phong cách hành xử hoặc mức làm chủ |
| **Tổng** | **78** | 22 + 56 |  |

Thuật ngữ tiếng Việt chưa có một chuẩn duy nhất:

- Major Arcana thường gọi **Ẩn chính**; app gọi **Trọng**.
- Minor Arcana thường gọi **Ẩn phụ**; app không có nhãn chung này, chỉ ghi từng chất.
- Wands = Gậy; Cups = Cốc/Chén; Swords = Kiếm; Pentacles = Tiền/Đồng Tiền/Đĩa.
- Court cards dịch rất khác nhau: Page có thể là Tiểu Đồng, Thị Đồng, Cận Vệ, Người Hầu, Hoàng Tử; Knight là Hiệp Sĩ/Tráng Sĩ/Kỵ Sĩ; Queen là Nữ Hoàng/Hoàng Hậu; King là Vua/Quân Vương/Đức Vua. **[Đã xác minh: chính nguồn Nhật Nguyệt ghi tên court tiếng Việt chưa có chuẩn thống nhất.]**

### 1.2 Bốn chất và nguyên tố

**[Nguồn tổng hợp]** Liên hệ chất–nguyên tố dưới đây là quy ước huyền học phương Tây hiện đại, đặc biệt qua Golden Dawn/Rider–Waite–Smith; không nên trình bày như thuộc tính vật lý hay quy luật đã chứng minh.

| Chất (EN) | Tên trong app | Nguyên tố quy ước | Lĩnh vực thường đọc |
|---|---|---|---|
| Wands | Gậy | Lửa | Ý chí, đam mê, sáng tạo, khởi xướng, công việc theo hướng hành động |
| Cups | Chén | Nước | Cảm xúc, quan hệ, trực giác, tưởng tượng |
| Swords | Kiếm | Khí | Tư duy, lời nói, sự thật, quyết định, xung đột |
| Pentacles | Đồng Tiền (Thái Dương rút gọn thành Tiền trong tên lá) | Đất | Tiền bạc, lao động, cơ thể, nhà cửa, nguồn lực, kết quả vật chất |

Pentacles còn được gọi Coins hoặc Disks ở một số hệ. Vì vậy khi nhập dữ liệu ngoài, phải ánh xạ theo **id/chất chuẩn**, không dựa vào tên hiển thị.

### 1.3 Lá số Át–10: đọc theo lưới chất × số

**[Nguồn tổng hợp]** Cách học/ghi nội dung bền nhất là không coi 56 lá Ẩn phụ là 56 định nghĩa rời nhau: nghĩa thường được tạo từ **lĩnh vực của chất + giai đoạn của số + hình vẽ riêng của lá**.

| Số | Khung nghĩa thường dùng |
|---|---|
| Át (1) | Hạt giống, mở đầu, tiềm năng tập trung của chất |
| 2 | Cân bằng, lựa chọn, gặp gỡ/đối cực |
| 3 | Phát triển, kết quả đầu tiên, hợp tác/mở rộng |
| 4 | Ổn định, nền móng, giữ lại; cũng có thể trì trệ |
| 5 | Thử thách, va chạm, mất mát/xáo trộn |
| 6 | Hài hoà trở lại, trao–nhận, điều chỉnh, tiến lên |
| 7 | Đánh giá, thử thách nội tâm, lựa chọn/chiến lược |
| 8 | Chuyển động, nỗ lực, tăng tốc hoặc bị giới hạn tuỳ chất |
| 9 | Gần trọn vẹn, đỉnh điểm, tự chủ hoặc quá tải |
| 10 | Khép một vòng, đầy đủ, hệ quả cuối hoặc gánh nặng |

Đây chỉ là khung ghi nhớ. Ví dụ 5 không phải lúc nào cũng “xấu” như nhau ở mọi chất, và hình vẽ Rider–Waite–Smith có thể làm nghĩa lệch khỏi công thức số học.

### 1.4 Court cards

**[Nguồn tổng hợp]** Bốn bậc thường đọc như thang vai trò/mức làm chủ, nhưng một lá court có thể chỉ người thật, một mặt của người hỏi, phong cách ứng xử, tin tức/sự kiện, hoặc giai đoạn phát triển. Không nên mặc định giới tính/tuổi của nhân vật trong tranh là giới tính/tuổi của người được nói tới.

| Bậc EN | `so` trong app | Khung nghĩa | Tên bộ nghĩa chung/RWS | Tên Thái Dương |
|---|---:|---|---|---|
| Page | 11 | Học hỏi, quan sát, tin tức, bắt đầu tò mò | Bà | Tiểu Đồng |
| Knight | 12 | Theo đuổi, di chuyển, hành động | Hiệp Sĩ | Tráng Sĩ |
| Queen | 13 | Thấu hiểu, nuôi dưỡng, làm chủ từ bên trong | Nữ Hoàng | Hoàng Hậu |
| King | 14 | Quyết định, trách nhiệm, làm chủ ra bên ngoài | Vua | Quân Vương |

**Điểm cần rà soát nội dung:** gọi Page là **“Bà”** trong bộ nghĩa chung dễ gây nhầm với Queen/Nữ Hoàng, nhất là khi lá kế tiếp trong cùng chất cũng có Nữ Hoàng. Đây là nhận xét biên tập từ đối chiếu repo, không phải kết luận rằng tên đó sai trong mọi truyền thống. Nếu giữ, nên có giải thích thuật ngữ; nếu đổi, phải đổi đồng bộ dữ liệu/test/hiển thị trong một việc riêng.

### 1.5 Hai mươi hai Ẩn chính và đối chiếu tên trong app

Thứ tự dưới đây là thứ tự Rider–Waite–Smith (RWS) mà app đang dùng: Strength VIII, Justice XI. Tên tiếng Việt ở hai cột cuối chép từ dữ liệu hiện tại để thấy độ lệch thuật ngữ giữa hai bộ.

| id/số | Tên EN chuẩn RWS | Nghĩa chung dùng cho RWS trong app | Thái Dương |
|---:|---|---|---|
| 0 | The Fool | Người Ngốc | Kẻ Khờ |
| 1 | The Magician | Nhà Ảo Ranh | Nhà Ảo Thuật |
| 2 | The High Priestess | Nữ Thần Tốc Cao | Nữ Tư Tế |
| 3 | The Empress | Hoàng Hậu | Mẫu Hậu |
| 4 | The Emperor | Hoàng Đế | Vua |
| 5 | The Hierophant | Giáo Sư | Thầy Cả |
| 6 | The Lovers | Tình Nhân | Đôi Lứa |
| 7 | The Chariot | Xe Xa | Chiến Xa |
| 8 | Strength | Sức Mạnh | Sức Mạnh |
| 9 | The Hermit | Ẩn Sĩ | Ẩn Sĩ |
| 10 | Wheel of Fortune | Bánh Xe Xa Số | Bánh Xe Số Phận |
| 11 | Justice | Công Lý | Công Lý |
| 12 | The Hanged Man | Kẻ Treo | Người Treo Ngược |
| 13 | Death | Tử Thần | Tử Thần |
| 14 | Temperance | Kẻ Kiểm Hãn | Tiết Chế |
| 15 | The Devil | Ma Quỷ | Ác Quỷ |
| 16 | The Tower | Tháp | Tháp Đổ |
| 17 | The Star | Sao | Ngôi Sao |
| 18 | The Moon | Trăng | Mặt Trăng |
| 19 | The Sun | Mặt Trời | Mặt Trời |
| 20 | Judgement | Tòa Xét | Phán Xét |
| 21 | The World | Thế Giới | Thế Giới |

**[Còn tranh cãi / khác trường phái]**

- Marseille/Thoth giữ **Justice VIII, Strength XI**; RWS/Golden Dawn đổi thành **Strength VIII, Justice XI**. App đang theo RWS ở cả hai bộ.
- “Hành trình của Kẻ Khờ” qua 22 lá là cách diễn giải hiện đại hữu ích cho học/nội dung, không phải bằng chứng rằng bộ bài thế kỷ 15 được thiết kế cho hành trình tâm lý đó.
- Một số tên bộ nghĩa chung như “Nhà Ảo Ranh”, “Nữ Thần Tốc Cao”, “Xe Xa”, “Bánh Xe Xa Số”, “Kẻ Kiểm Hãn” lệch mạnh khỏi cách dịch phổ biến và tên Thái Dương. Cần chủ nhân/biên tập xác nhận đây là chủ ý phong cách hay lỗi dữ liệu trước khi coi là thuật ngữ chuẩn của app.

### 1.6 Ánh xạ id ổn định của app

**[Đã xác minh trong spec + dữ liệu]**

| id | Nhóm |
|---:|---|
| 0–21 | Ẩn chính/Trọng, `so` 0–21 |
| 22–35 | Gậy, `so` 1–14 |
| 36–49 | Chén, `so` 1–14 |
| 50–63 | Kiếm, `so` 1–14 |
| 64–77 | Đồng Tiền, `so` 1–14 |

Giữ id này làm khoá liên bộ là đúng hướng: tên, hình và nghĩa có thể đổi theo bộ mà vẫn biết hai lá là cùng một vị trí trong hệ 78 lá.

---

## 2. Nghĩa xuôi và nghĩa ngược

### 2.1 Nghĩa xuôi (upright)

**[Nguồn tổng hợp]** Lá xuôi là chiều tranh đứng đúng hướng với người đọc. Nội dung tối thiểu nên có:

- từ khoá;
- nghĩa cốt lõi;
- biểu hiện trong tình huống/vị trí trải bài;
- mặt sáng và mặt khó của cùng một năng lượng, tránh chia lá thành “tốt tuyệt đối/xấu tuyệt đối”;
- gợi ý hành động hoặc câu hỏi tự soi, nếu app muốn đi theo hướng tham khảo/suy ngẫm.

Ví dụ Death xuôi trong truyền thống RWS thường được đọc là kết thúc/chuyển hoá hơn là dự báo cái chết thể chất; The Tower là đổ vỡ cấu trúc cũ. Cách viết an toàn là nói “thường được diễn giải là…”, không khẳng định sự kiện tương lai.

### 2.2 Lá ngược (reversed) không có một nghĩa duy nhất

**[Còn tranh cãi / khác trường phái]** Lá ngược chỉ chắc chắn ở mức cơ học: tranh lộn đầu. Ý nghĩa là quy ước của người đọc/trường phái. Các cách đọc phổ biến:

| Cách đọc | Ý chính | Rủi ro nếu áp máy móc |
|---|---|---|
| Đối nghĩa/bóng tối | Mặt trái của nghĩa xuôi | Biến mọi lá thành tốt↔xấu; khó với lá không có đối cực rõ |
| Bị chặn/trì hoãn/yếu đi | Cùng năng lượng nhưng chưa chảy thông | Có thể làm mọi lá ngược nghe giống nhau |
| Hướng vào trong | Việc diễn ra nội tâm, chưa biểu hiện ra ngoài | Cần ngữ cảnh câu hỏi/vị trí |
| Quá nhiều/quá ít | Mất cân bằng của phẩm chất lá bài | Người đọc phải quyết phía nào dựa vào lá xung quanh |
| Giảm nhẹ/đang tháo gỡ | Đặc biệt với lá vốn nặng: khó khăn đang vơi | Không hợp mọi lá; nếu dùng phải ghi trong dữ liệu từng lá |

Nhiều người đọc không dùng lá ngược; Marseille và Thoth thường được mô tả là dựa nhiều hơn vào quan hệ lá kề/nguyên tố/biểu tượng thay vì đảo nghĩa. Ngược lại, Waite có nghĩa ngược cho từng lá nên truyền thống RWS phổ biến hoá cách đọc này.

**Hệ quả cho app:** tắt lá ngược là lựa chọn hợp lệ về trường phái, không phải thiếu tính năng bắt buộc. Nếu bật lại, cần chốt:

1. Tỉ lệ ngược: ngẫu nhiên từng lá khoảng 50% hay tỉ lệ thấp hơn?
2. Người dùng có được tự bật/tắt không?
3. Nghĩa ngược trong dữ liệu đang theo mô hình nào: đối nghĩa, bị chặn, hướng nội, hay hỗn hợp theo từng lá?
4. Từ khoá ngược có hiển thị không? Hiện Thái Dương có `tuKhoaNguoc` cho 78 lá nhưng model/repository không nạp trường này, nên dữ liệu đó chưa tới UI.
5. Trong Celtic Cross, lá “crossing” nằm ngang; cần phân biệt xoay ngang vì vị trí với xoay 180° vì lá ngược.

### 2.3 Đối chiếu dữ liệu nghĩa hiện tại

**[Đã xác minh]**

- Nghĩa chung `assets/data/tarot/laconthe_78_vi.json`: đủ 78 lá; mỗi lá có `ten`, `nhom`, `so`, `tuKhoa`, `thuan`, `nguoc`, `yDien`; cả 78 `thuan` và 78 `nguoc` đều không rỗng.
- Thái Dương `assets/tarot/decks/thai_duong/meanings.json`: đủ 78 lá; thêm `tuKhoaNguoc`, `tinhYeu`, `suNghiep`; `tinhYeu` và `suNghiep` đều đủ 78/78 và đang được UI hiển thị khi có dữ liệu.
- RWS không khai báo `nghiaFile` nên dùng nghĩa chung. Thái Dương khai báo `nghiaFile: meanings.json`; lá thiếu trong file riêng sẽ rơi về nghĩa chung theo từng lá.
- `TarotCard.nghia(nguocLa)` đã chọn `nguoc`/`thuan`; widget đã xoay ảnh 180° và gắn nhãn “Ngược” khi `nguocLa=true`.
- Nhưng `rutBai()` và `tronLai()` đều dùng `kRutLaNguoc && rnd.nextBool()`, với `kRutLaNguoc=false`, nên hiện tại mọi lá rút ra đều xuôi.

---

## 3. Trải bài phổ biến

### 3.1 Nguyên tắc chung

**[Nguồn tổng hợp]** Một trải bài không chỉ là số lá. Nó gồm:

1. câu hỏi/phạm vi;
2. số lá;
3. tên và thứ tự từng vị trí;
4. bố cục hình học;
5. quy ước lá ngược;
6. cách tổng hợp các lá thành một câu chuyện.

Vì vậy “rút 3 lá” chưa tự động là trải 3 lá, và “rút 10 lá” chưa tự động là Celtic Cross. Vị trí phải được gán **trước** khi rút/lật để tránh gán nghĩa hậu nghiệm tuỳ tiện.

### 3.2 Bảng trải bài nên cân nhắc

| Trải | Số lá | Vị trí gợi ý | Hợp với | Ghi chú |
|---|---:|---|---|---|
| Một lá/ngày | 1 | Chủ đề/lời nhắc hôm nay | Kiểm tra nhanh, học lá | Dễ hiểu; không nên biến thành phán quyết có/không cứng |
| Ba lá thời gian | 3 | Quá khứ – Hiện tại – Hướng sắp tới | Bối cảnh một việc | “Tương lai” nên viết là hướng nếu giữ nguyên đà |
| Ba lá hành động | 3 | Tình huống – Trở ngại – Lời khuyên | Quyết định cụ thể | Thường hữu ích hơn quá khứ/hiện tại/tương lai cho app |
| Ba lá quan hệ | 3 | Mình – Người kia/đối tác – Mối liên hệ | Quan hệ hai phía | Tránh khẳng định đọc được suy nghĩ bí mật của người khác |
| Năm lá chữ thập | 5 | Trung tâm; gốc/quá khứ; hướng tới; mục tiêu/ý thức; ẩn dưới/tiềm thức | Việc có nhiều lớp vừa phải | Tên vị trí khác nhau theo nguồn; app phải chốt một bản |
| Quan hệ 5 lá | 5 | Mình – Người kia – Kết nối – Thử thách – Tiềm năng | Tình cảm/gia đình/công việc | Có nhiều biến thể 5 hoặc 7 lá |
| Quyết định 5 lá | 5 | Tình huống – Phương án A – Phương án B – Điều hỗ trợ – Điều cốt lõi | So hai lựa chọn | Không nên cộng điểm máy móc để tuyên bố phương án thắng |
| Móng ngựa/Horseshoe | 7 | Quá khứ – Hiện tại – Ảnh hưởng ẩn – Trở ngại – Ảnh hưởng bên ngoài – Lời khuyên – Kết quả hướng tới | Tổng quan một việc | Biến thể vị trí 3–6 khác nhau giữa các nguồn |
| Celtic Cross | 10 | Xem mục 3.3 | Việc phức tạp, nhiều lớp | Cần bố cục riêng; khó đọc trên màn hình dọc nếu thu nhỏ cả 10 lá |

Trải có/không (yes/no) có tồn tại nhưng **[còn tranh cãi]** về cách gán có/không/ có điều kiện cho từng lá và lá ngược. Nếu làm, nên ghi rõ đây là quy ước của app, kèm mức độ điều kiện, không trình bày như thuộc tính khách quan của lá bài.

### 3.3 Celtic Cross 10 lá

**[Nguồn tổng hợp; vị trí 3–6 có biến thể]** Một bản phổ biến, dễ triển khai và nhất quán nội bộ:

| # | Vị trí | Câu hỏi vị trí trả lời |
|---:|---|---|
| 1 | Hiện tại/trái tim vấn đề | Điều cốt lõi đang diễn ra là gì? |
| 2 | Điều cản/cắt ngang | Điều gì đối nghịch, gây ma sát hoặc làm phức tạp lá 1? Lá này đặt ngang qua lá 1. |
| 3 | Gốc rễ/nền dưới | Nguyên nhân sâu, thói quen cũ hoặc nền tảng vô thức là gì? |
| 4 | Quá khứ gần/phía sau | Điều gì vừa qua nhưng còn ảnh hưởng? |
| 5 | Mục tiêu/đỉnh trên | Điều người hỏi ý thức hướng tới hoặc khả năng tốt nhất là gì? |
| 6 | Tương lai gần/phía trước | Điều gì sắp bước vào trong giai đoạn tới? |
| 7 | Bản thân/thái độ | Người hỏi đang đứng ở đâu và tự nhìn mình thế nào? |
| 8 | Môi trường/người khác | Người khác, hoàn cảnh và áp lực bên ngoài tác động ra sao? |
| 9 | Hy vọng và nỗi sợ | Điều vừa mong vừa sợ là gì? |
| 10 | Kết quả hướng tới | Nếu giữ nguyên đà hiện tại, việc có xu hướng đi tới đâu? |

Bố cục: lá 1–6 tạo thập tự; lá 7–10 tạo cột dọc bên phải, đọc từ dưới lên. Một số nguồn hoán đổi cách gọi/thứ tự của gốc rễ, quá khứ, mục tiêu và tương lai gần. Đây không nhất thiết là “sai”, nhưng app phải đóng băng một sơ đồ, lưu `spreadId + positionIndex` cùng kết quả rút để sau này đổi sơ đồ không làm sai lịch sử.

### 3.4 App hiện đang làm gì

**[Đã xác minh trong `lib/tarot/`]**

- Người dùng nhập số lá; mặc định 3; code kẹp 1–10 (`kSoLaToiDa = 10`).
- Rút không trùng bằng cách xáo toàn bộ pool rồi lấy n lá đầu.
- Có lật lá, trộn lại cùng tập lá, chọn bộ bài, xem chi tiết từng lá.
- Lá đã rút giữ `deckId` gốc, nên đổi bộ sau khi rút không làm đổi ảnh/nghĩa của lá đã rút.
- Chưa thấy model trải bài/vị trí, nhập câu hỏi, bố cục Celtic Cross, lịch sử lần rút, hay đoạn tổng hợp theo vị trí trong `lib/tarot/`.
- UI xếp lá theo hàng/wrap và liệt kê nghĩa từng lá; có dòng lưu ý nghĩa là diễn giải truyền thống, mang tính tham khảo chứ không phải dự đoán chắc chắn.

**Khoảng trống lớn nhất không phải dữ liệu 78 lá** — phần đó đã đủ khung — mà là **ngữ nghĩa vị trí**: cùng một lá ở vị trí “trở ngại” phải được đọc khác ở vị trí “lời khuyên” hoặc “kết quả”.

---

## 4. Bộ bài: public domain và tự thiết kế

### 4.1 Rider–Waite–Smith (RWS)

**[Đã xác minh từ nguồn công khai]**

- Bộ bài do Arthur Edward Waite thiết kế chương trình biểu tượng, Pamela Colman Smith vẽ 78 lá, nhà Rider phát hành lần đầu tháng 12/1909. Bản in lớn/Pam-A thường được ghi 1910; app gọi `Waite–Smith 1910` (tên cũ: Rider–Waite 1910, đổi 12/12/2026 vì "Rider-Waite" là nhãn hiệu của U.S. Games Systems) theo bộ scan Pam-A mà manifest khai báo.
- Smith mất năm 1951, Waite mất năm 1942. Các file scan Pam-A trên Wikimedia Commons được gắn public domain/Public Domain Mark; lý do thường nêu gồm xuất bản trước mốc public domain của Hoa Kỳ và hết hạn ở nước dùng đời tác giả + 70 năm hoặc ngắn hơn.
- Điều này **không** có nghĩa mọi sản phẩm mang tên Rider-Waite đều tự do sao chép. Bản tô màu lại, mặt lưng, hộp, chữ, logo và phần sáng tạo mới của các bản hiện đại có thể có quyền riêng. Muốn an toàn phải dùng đúng scan lịch sử có nguồn gốc rõ, không lấy ảnh từ bộ thương mại hiện đại rồi ghi public domain.
- Tên gọi nên ghi đủ **Rider–Waite–Smith** để ghi nhận Smith, manifest hiện ghi `Waite–Smith 1910` (tên cũ Rider–Waite 1910) và tác giả Pamela Colman Smith.

**Đối chiếu app:** manifest `rws_1910` ghi nguồn Wikimedia Commons, license Public domain, kích thước 480×822, đủ 78 lá; mặt lưng ghi riêng là Tarot nouveau Grimaud 1898. Mặt lưng là một tác phẩm/nguồn riêng nên cần giữ bằng chứng nguồn/giấy phép riêng, không suy từ giấy phép 78 mặt lá. Repo hiện có spec ghi pipeline và nguồn, nhưng tài liệu này không kiểm chứng từng file ảnh có đúng scan Pam-A hay không.

### 4.2 Marseille và Thoth

- **Tarot de Marseille:** **[Đã xác minh]** là một mẫu hình lịch sử thế kỷ 17–18, không phải một bộ duy nhất. Bản Conver 1760 thuộc miền công cộng về tuổi tác phẩm, nhưng bản phục dựng/tô màu/chỉnh sửa hiện đại có thể phát sinh quyền đối với phần mới. Lá số Marseille không có cảnh truyện như RWS; nghĩa chung viết theo cảnh RWS sẽ không khớp hoàn toàn nếu đóng gói Marseille.
- **Thoth:** **[Đã xác minh]** do Aleister Crowley thiết kế, Lady Frieda Harris vẽ 1938–1943, phát hành thành bộ năm 1969. Harris mất năm 1962; tranh Thoth không nên coi là public domain ở các nước đời + 70. Không đóng gói ảnh Thoth nếu chưa có giấy phép.

### 4.3 Bộ tự thiết kế như Thái Dương

**[Đã xác minh trong repo]** Thái Dương có 78 ảnh 640×960, mặt lưng riêng, nghĩa riêng đủ 78 lá, manifest ghi tác giả/nguồn/license là “Tự thiết kế”. Spec ngày 2026-12-02 lại ghi giấy phép bộ mới chưa rõ và cần chủ nhân xác nhận trước phát hành. Hai ghi chép này cần được khép bằng một xác nhận quyền rõ ràng.

Checklist quyền cho bộ tự thiết kế:

1. Ai là tác giả từng hình, mặt lưng, biểu tượng, font/chữ trên lá?
2. Nếu có người vẽ thuê/AI tạo hình: hợp đồng/điều khoản dịch vụ có cho dùng thương mại, sửa đổi, phân phối trong app không?
3. Hình có sao chép bố cục/nhân vật đặc trưng của một bộ hiện đại còn bản quyền không, hay chỉ dùng hệ 78 lá và biểu tượng truyền thống?
4. Có giữ file gốc, prompt/biên bản giao việc, hoá đơn/chuyển quyền để chứng minh chuỗi quyền không?
5. Tên bộ, logo và mặt lưng có trùng nhãn hiệu của bộ khác không?
6. Nghĩa lá là tự viết, dịch, hay biên tập từ nguồn nào? Nếu dựa trên dataset CC BY/MIT phải giữ ghi công/thông báo giấy phép tương ứng.

Ý tưởng hệ thống 78 lá, tên lá truyền thống và biểu tượng cổ không đồng nghĩa mọi cách thể hiện đều tự do. Phần cần bảo vệ là tranh vẽ, văn bản nghĩa, thiết kế mặt lưng và các yếu tố sáng tạo cụ thể.

### 4.4 Sách nghĩa gốc Waite

**[Đã xác minh từ nguồn]** *The Pictorial Key to the Tarot* của A. E. Waite (1910/1911) được nhiều kho văn bản ghi public domain tại Hoa Kỳ; bản Sacred-Texts ghi rõ text và minh hoạ public domain tại Hoa Kỳ vì xuất bản trước 1923. Đây là nguồn gốc tốt để đối chiếu nghĩa RWS và Celtic Cross, nhưng văn phong cổ, một số nghĩa ngược rất ngắn/đối nghĩa, và bản dịch tiếng Việt mới vẫn là tác phẩm phái sinh cần tự viết/biên tập cẩn thận.

Lưu ý: Project Gutenberg #43548 là bản *The Illustrated Key to the Tarot* gắn với L. W. de Laurence (1918), không nên trích dẫn như thể mọi chữ đều là bản Waite 1911 mà không đối chiếu ấn bản.

---

## 5. Nguồn dữ liệu và giấy phép

### 5.1 Bảng nguồn — giấy phép — được phép dùng

“Được phép dùng” dưới đây nghĩa là **theo tuyên bố giấy phép của nguồn tại thời điểm tra cứu**, vẫn phải tuân điều kiện ghi công/thông báo và kiểm lại trước khi phát hành.

| Nguồn | Nội dung/ngôn ngữ | Giấy phép tuyên bố | Được phép dùng cho Tinh Quẻ? | Điều kiện/cảnh báo |
|---|---|---|---|---|
| Wikimedia Commons — scan Pam-A RWS 1910 | Ảnh 78 mặt lá RWS, EN metadata | Public domain / Public Domain Mark trên từng file | **Có, nếu đúng file scan lịch sử** | Lưu URL/trang file, ngày tải, checksum; không thay bằng bản tô màu hiện đại; mặt lưng kiểm riêng |
| A. E. Waite, *The Pictorial Key to the Tarot* qua Sacred-Texts | Nghĩa RWS, trải bài, EN | Public domain tại Hoa Kỳ theo trang nguồn | **Có để đối chiếu/dịch/biên tập** | Kiểm ấn bản; ghi nguồn; bản dịch tự tạo vẫn cần biên tập, không sao chép bản dịch của người khác |
| Nhật Nguyệt — 22 Ẩn chính + 56 Ẩn phụ Tarot | Tên VI/EN, từ khoá, nghĩa xuôi/ngược; đủ 78 khi ghép hai bảng | CC BY 4.0 | **Có, kể cả thương mại theo CC BY 4.0** | Bắt buộc ghi công Nhật Nguyệt, liên kết giấy phép, nêu nếu đã sửa; nên lưu phiên bản/mã phát hành và DOI/trang nguồn |
| Tarotoo Tarot Dataset | 78 lá EN: từ khoá, nghĩa xuôi/ngược, tình yêu, sự nghiệp, tâm trạng, tâm linh, yes/no, nguyên tố/chiêm tinh | MIT | **Có theo MIT** | Giữ thông báo bản quyền/giấy phép MIT; nguồn tự ghi text ban đầu do AI tạo rồi được biên tập, nên cần rà chất lượng trước khi dịch dùng |
| Taro's Tarot — tarot-card-data | 78 lá EN, nghĩa 1 câu xuôi/ngược, yes/no, nguyên tố/chiêm tinh, ảnh RWS 1909 | Dữ liệu CC BY 4.0; ảnh public domain theo nguồn | **Có theo điều kiện từng phần** | Ghi công dữ liệu CC BY; ảnh vẫn phải kiểm đúng bản 1909, không phải bản 1971 |
| Love Oracle Tarot Dataset | Từ khoá tình yêu xuôi/ngược 22 ngôn ngữ, có tiếng Việt | CC BY 4.0 | **Có nhưng chỉ nên tham khảo/bổ sung hẹp** | Chỉ từ khoá tình yêu; tiếng Việt do máy dịch, chưa người bản ngữ rà soát theo chính nguồn |
| Hiểu Bản Thân (`hieuban.com/tarot`) | Trải bài, nghĩa 78 lá tiếng Việt | Không thấy giấy phép tái sử dụng trong lượt tra | **Không sao chép nguyên văn/dataset** | Chỉ tham khảo cấu trúc/chủ đề; muốn dùng cần xin phép hoặc tự viết lại từ nguồn có quyền |
| Thiên Tuệ (`thientue.vn`) | Hướng dẫn Tarot tiếng Việt | Không thấy giấy phép tái sử dụng trong lượt tra | **Không sao chép nguyên văn/dataset** | Chỉ tham khảo thuật ngữ/cách học; không suy “miễn phí đọc” thành “miễn phí tái sử dụng” |
| Bộ Thái Dương trong repo | 78 ảnh + nghĩa riêng tiếng Việt | Manifest ghi “Tự thiết kế”; spec ghi cần xác nhận trước phát hành | **Chưa khép pháp lý** | Cần xác nhận tác giả/chuyển quyền/điều khoản AI nếu có; không chỉ dựa nhãn manifest |
| Nghĩa chung trong repo | 78 lá tiếng Việt tự viết theo spec | Nội bộ dự án; spec ghi tự viết, không dùng dataset ngoài | **Dùng nội bộ theo hồ sơ dự án** | Cần giữ bằng chứng tự viết/biên tập; rà thuật ngữ bất thường ở mục 1.5 |
| Thoth / bộ hiện đại thương mại | Ảnh và sách hướng dẫn | Còn bản quyền/giấy phép riêng | **Không dùng nếu chưa xin phép** | Không lấy ảnh từ web/shop rồi đổi tên file |

### 5.2 Nguồn tiếng Việt đáng chú ý nhất

Nhật Nguyệt tách dữ liệu thành:

- **22 lá Ẩn Chính Tarot**: tên Việt/Anh, từ khoá, nghĩa xuôi/ngược.
- **56 lá Ẩn Phụ Tarot**: đủ bốn chất, tên Việt/Anh, từ khoá, nghĩa xuôi/ngược; trang nguồn ghi nghĩa theo RWS và tên court chưa có chuẩn thống nhất.

Trang dữ liệu mở ghi các bảng phát hành CC BY 4.0 và có trích dẫn/DOI. Đây là ứng viên tốt nhất nếu app cần một nguồn tiếng Việt có giấy phép rõ để đối chiếu hoặc thay/bổ sung nghĩa chung. Tuy nhiên, không nên trộn nguyên văn Nhật Nguyệt với nghĩa tự viết mà không ghi công và không ghi rõ phần nào đã sửa.

### 5.3 Điều không được suy diễn

- Trang web cho đọc miễn phí ≠ dữ liệu public domain.
- Repo công khai trên GitHub ≠ có giấy phép tái sử dụng; không có file LICENSE thì mặc định không nên sao chép.
- Dataset ghi MIT/CC BY cho **text** không tự động cấp quyền cho ảnh, logo, tên thương hiệu đi kèm.
- Ảnh RWS public domain không cấp quyền dùng bản tô màu, mặt lưng hoặc bao bì của nhà xuất bản hiện đại.
- “Tự thiết kế” là tuyên bố nguồn gốc, chưa phải bằng chứng chuyển quyền nếu có nhiều người/AI/dịch vụ tham gia.

---

## 6. Đối chiếu nhanh: chuẩn Tarot ↔ app hiện tại

| Hạng mục | Chuẩn/quy ước phổ biến | App hiện tại | Nhận xét |
|---|---|---|---|
| Tổng số lá | 78 | 78 ở cả hai bộ | Đạt |
| Ẩn chính | 22, số 0–21 | 22, nhóm `Trọng`, id 0–21 | Đạt cấu trúc; thuật ngữ riêng |
| Ẩn phụ | 4 chất × 14 | Gậy/Chén/Kiếm/Đồng Tiền × 14 | Đạt |
| Court | Page/Knight/Queen/King | `so` 11–14; tên khác nhau theo bộ | Đạt cấu trúc; cần chuẩn thuật ngữ hiển thị |
| Strength/Justice | RWS VIII/XI; Marseille XI/VIII | VIII/XI | Theo RWS nhất quán |
| Nghĩa xuôi | Có cho 78 lá | Có đủ ở nghĩa chung + Thái Dương | Đạt |
| Nghĩa ngược | Tuỳ trường phái | Dữ liệu đủ nhưng `kRutLaNguoc=false` | Đang chủ động tắt |
| Tình yêu/sự nghiệp | Tuỳ bộ/sách | Thái Dương đủ 78/78 và UI hiện | Hơn nghĩa chung |
| Từ khoá ngược | Tuỳ dữ liệu | Thái Dương có nhưng model không nạp | Dữ liệu chưa dùng |
| Trải 1 lá | 1 vị trí rõ | Rút 1 lá tự do | Gần đạt; thiếu nhãn vị trí/câu hỏi |
| Trải 3 lá | 3 vị trí gán trước | Mặc định rút 3 nhưng không vị trí | Chưa phải trải 3 lá đúng nghĩa |
| Celtic Cross | 10 vị trí + bố cục thập tự/cột | Rút tối đa 10 nhưng xếp wrap, không vị trí | Chưa có |
| Nhiều bộ bài | Mỗi bộ có thể có hình/nghĩa riêng | Waite–Smith 1910 + Thái Dương + bộ người dùng thêm qua manifest | Kiến trúc tốt |
| Giấy phép hình | Phải theo từng bộ/file | Waite–Smith 1910 ghi PD; Thái Dương ghi tự thiết kế | Waite–Smith 1910 cần hồ sơ file; Thái Dương cần khép quyền |

---

## 7. Khuyến nghị thứ tự phát triển nội dung

Đây là khuyến nghị nghiên cứu, không phải quyết định sản phẩm:

1. **Chuẩn hoá thuật ngữ trước khi thêm tính năng:** quyết định dùng Ẩn chính/Ẩn phụ hay Trọng; Chén hay Cốc; Đồng Tiền hay Tiền; tên court Page/Knight/Queen/King; rà các tên Ẩn chính bất thường của nghĩa chung.
2. **Thêm trải có vị trí theo bậc:** 1 lá hôm nay; 3 lá Tình huống–Trở ngại–Lời khuyên và Quá khứ–Hiện tại–Hướng tới; sau đó 5 lá; cuối cùng Celtic Cross.
3. **Lưu kết quả theo `spreadId`, vị trí, deckId, cardId, nguocLa, câu hỏi và thời gian** để lịch sử không vỡ khi đổi bộ/đổi sơ đồ.
4. **Giữ lá ngược tắt mặc định nếu đó là lựa chọn của chủ nhân**, nhưng cân nhắc công tắc người dùng tự bật vì dữ liệu/hiển thị đã gần sẵn. Trước khi bật phải quyết tỉ lệ và mô hình nghĩa ngược.
5. **Khép hồ sơ giấy phép:** danh sách file RWS + mặt lưng; xác nhận quyền Thái Dương; nếu dùng Nhật Nguyệt/Tarotoo/Taro thì thêm trang ghi công/giấy phép trong app hoặc tài liệu phát hành.
6. **Viết tổng hợp theo vị trí, không chỉ nối nghĩa từng lá:** mỗi vị trí có câu dẫn riêng, rồi một đoạn nối quan hệ giữa các lá và lưu ý tham khảo.

---

## 8. Nguồn đã tra

### Repo Tinh Quẻ

- `lib/tarot/model/tarot_card.dart`
- `lib/tarot/tarot_controller.dart`
- `lib/tarot/data/tarot_deck_repository.dart`
- `lib/tarot/pages/tarot_home_page.dart`
- `assets/data/tarot/laconthe_78_vi.json`
- `assets/tarot/decks/rws_1910/manifest.json`
- `assets/tarot/decks/thai_duong/manifest.json`
- `assets/tarot/decks/thai_duong/meanings.json`
- `docs/superpowers/specs/2026-12-02-tarot-deck-spec.md`
- `docs/superpowers/specs/2026-12-02-tarot-nghia-theo-bo.md`

### Web công khai

- Cấu trúc 78 lá/chất/court: https://www.divinimagic.com/learn-tarot/what-you-need-to-know-about-tarot-cards ; https://tarot.ac/decks/tarot ; https://tarot.ac/decks/tarot/minor
- RWS/Pam-A/public domain: https://en.wikipedia.org/wiki/File:RWS_Tarot_00_Fool.jpg ; https://esotericwitch.com/tarot/decks-and-books/rider-waite-smith/
- Waite, *The Pictorial Key to the Tarot*: https://sacred-texts.com/book/the-pictorial-key-to-the-tarot ; https://archive.sacred-texts.com/tarot/pkt/pkttp.htm
- Lá ngược: https://tarotsmith.com/reversals/ ; https://aetherritual.com/wiki/tarot/reversals-explained.html ; https://www.mementoarcana.com/learn/reversals-explained
- Trải bài/Celtic Cross: https://aetherritual.com/wiki/tarot/tarot-spreads.html ; https://mysticindex.com/guides/tarot-spreads-for-beginners ; https://npcc.app/learn/tarot/celtic-cross-spread ; https://whispygypsy.com/pages/tarot-card-layouts
- Marseille/Strength–Justice: https://www.divinityatlas.com/tarot-decks/tarot-de-marseille ; https://www.tarot-universel.com/en/blog/tarot-de-marseille-rider-waite-correspondence/
- Thoth/bản quyền: https://www.divinityatlas.com/tarot-decks/thoth ; https://marselia.app/blog/thoth-tarot-vs-rider-waite
- Dữ liệu tiếng Việt Nhật Nguyệt: https://nhatnguyet.org/bang ; https://nhatnguyet.org/du-lieu ; https://nhatnguyet.org/bang/22-an-chinh-tarot ; https://nhatnguyet.org/en/bang/56-an-phu-tarot
- Dataset EN có giấy phép: https://github.com/tarotoo-com/tarotoo-tarot-dataset/blob/HEAD/README.md ; https://dev.to/tarostarot/free-tarot-card-data-for-your-app-json-csv-and-a-daily-card-embed-4g77 ; https://unyly.org/ru/mcp/love-oracle-tarot-dataset
- Trang tiếng Việt tham khảo, không thấy giấy phép tái sử dụng: https://hieuban.com/tarot ; https://thientue.vn/tarot-cho-nguoi-moi-bat-dau.html?la=1

> Không clone, cài đặt hay chạy code từ các nguồn trên; chỉ đọc trang/tài liệu công khai.
