# Tổng hợp nghiên cứu dữ liệu đặc thù — Tinh Quẻ

> Lập ngày 09/12/2026 theo yêu cầu chủ nhân. Chỉ nghiên cứu/tra cứu,
> không sửa code `lib/`, không đẩy GitHub. Mỗi mảng có file riêng;
> file này là bản đồ tra cứu + bảng nguồn/giấy phép gộp.
> Nhãn độ tin cậy trong từng file: **[ĐÃ XÁC MINH]** (đối chiếu
> code/asset/nguồn gốc) / **[TỔNG HỢP]** (nhiều nguồn thứ cấp) /
> **[TRANH CÃI]** (khác trường phái, app đã chốt một lối).

## Bản đồ tài liệu

| File | Nội dung | Dùng khi |
|---|---|---|
| [tu-vi.md](tu-vi.md) | Lập lá số, 12 cung, chính/phụ tinh, tạp diệu, tứ hóa/lưu hóa, khác biệt Việt/Trung, chốt Q1–Q7 của app | Sửa/mở rộng module Tử Vi, diễn giải phụ tinh, AI Tử Vi |
| [tarot.md](tarot.md) | 78 lá, nghĩa xuôi/ngược, trải bài, bộ bài, thuật ngữ hai bộ | Bật lá ngược, thêm trải bài/lịch sử/AI Tarot |
| [kinh-dich-mai-hoa.md](kinh-dich-mai-hoa.md) | 64 quẻ/384 hào, bát quái, Mai Hoa giờ/số, thể–dụng, quẻ hỗ/biến | Thêm thể–dụng/ngũ hành/quẻ hỗ, nội dung Đoán giải |
| [repo-github.md](repo-github.md) | 11 repo/dataset liên quan, giấy phép, bảo trì, rủi ro | Cân nhắc thư viện/dữ liệu ngoài, đối chiếu fixture |

## Kết luận chính theo mảng

### Tử Vi
- App đúng khung Nam Phái lối Việt: GMT+7, giờ Tý 23h mở ngày mới,
  tháng nhuận như tháng trước, tứ hóa can Canh Đồng Khoa–Âm Kỵ.
- Diễn giải offline đợt 1: 2.016 mục (14 chính tinh × 12 chi × 12
  cung); phụ tinh/tạp diệu chưa có diễn giải; chưa sao lưu/tiểu
  vận/phi hóa/cách cục tự động.
- Cảnh báo: app cố định GMT+7, không hỏi nơi sinh — sinh ngoài Việt
  Nam hoặc miền Nam trước 1975 có thể lệch, chưa có cảnh báo.

### Tarot
- App đúng khung 78 lá, id 0–77, hai bộ RWS 1910 + Thái Dương đủ
  nghĩa xuôi/ngược 78/78; lá ngược tắt toàn cục `kRutLaNguoc=false`.
- Chưa có vị trí trải bài/câu hỏi/Celtic Cross; lộ trình đề xuất
  1 → 3 → 5 → 7 → 10 lá.
- Thuật ngữ hai bộ chưa thống nhất; vài tên dịch lệch phổ biến cần
  xác nhận chủ ý hay lỗi dữ liệu; `tuKhoaNguoc` Thái Dương chưa nạp.

### Kinh Dịch + Mai Hoa
- Công thức Mai Hoa giờ/số của app đúng; asset Ngô Tất Tố đủ 386
  mục hào (384 + Dụng Cửu/Dụng Lục).
- Chưa có Thể–Dụng/ngũ hành/quẻ hỗ trong code.
- `que_64_vi.json` hiện placeholder (không còn tinix) nhưng script
  sinh asset + Credits vẫn theo nguồn cũ, file nguồn đã mất —
  chạy lại script sẽ lỗi, cần dọn cho khớp thực tế.

### Repo GitHub
- Giữ nguyên kiến trúc hiện tại; không repo ngoài nào đáng thay lõi.
- Nhat-Nguyet + iztro (MIT) hợp làm nguồn đối chiếu/fixture kiểm
  chứng; phần giá trị đều lấy dạng file dữ liệu tĩnh, không cần
  chạy script/gói lạ. Tránh SDK API trả phí (phá offline, rủi ro key).

## Bảng nguồn — giấy phép — được phép dùng (gộp)

| Nguồn | Mảng | Giấy phép | Được phép dùng |
|---|---|---|---|
| ziwei_core + ephemeris_lite | Tử Vi | MPL-2.0 | Dùng nguyên bản qua lớp phủ; **Credits app chưa có mục này — cần bổ sung** |
| nhatnguyet (mã) | Tử Vi | MIT | Dùng/đối chiếu |
| ziwei-knowledge (diễn giải) | Tử Vi | CC BY-NC 4.0 | Phi thương mại; thu phí/quảng cáo phải xin phép hoặc thay dữ liệu |
| vnlunar | Tử Vi/Kinh Dịch | BSD-3-Clause | Dùng |
| iztro / dart_iztro | Tử Vi | MIT | Tham khảo/fixture, không thay lõi |
| tuvivietnam.vn | Tử Vi | Không rõ | Chỉ tham chiếu kiểm chứng, không chép |
| Ngô Tất Tố, Kinh Dịch | Kinh Dịch | Tác giả mất 1954, quyền tài sản hết hạn 31/12/2004 (đời+50) | Dùng, ghi tên tác giả; lưu ý quyền ấn bản/số hóa |
| tinix (luận giải cũ) | Kinh Dịch | Không LICENSE | Không dùng khi phát hành; ghi credit không thay giấy phép |
| Wilhelm–Baynes | Kinh Dịch | Còn bản quyền (~2045–2047) | Không dùng; đường sạch: Legge 1899/Hán văn CC0 |
| RWS Pam-A 1910 (Wikimedia) | Tarot | Public domain (scan lịch sử) | Dùng; không áp cho bản tô màu/mặt lưng/hộp hiện đại |
| Bộ Thái Dương | Tarot | "Tự thiết kế" | Cần xác nhận quyền trước phát hành |
| Nhật Nguyệt Tarot 22+56 | Tarot | CC BY 4.0 | Dùng kèm ghi nguồn |
| Tarotoo dataset | Tarot | MIT | Dùng, lưu ý nghĩa do AI sinh |
| ekelen/tarot-api | Tarot | Không thấy LICENSE | Không dùng |
| muyen/meihua-yishu | Mai Hoa | CC BY-NC-SA | Không dùng cho bản thương mại |

## Điểm nghẽn phát hành (xuyên mảng)

1. **CC BY-NC ziwei-knowledge** — chặn thương mại hóa Tử Vi.
2. **tinix/Wilhelm** — đã gỡ khỏi asset nhưng Credits/script còn
   khai nguồn cũ, cần rà soát khớp thực tế.
3. **Credits thiếu ziwei_core/ephemeris_lite (MPL-2.0)**.
4. Quyền bộ Thái Dương + mặt lưng bài cần hồ sơ riêng.

## Giới hạn nghiên cứu

- Rà soát repo ở mức đọc: chưa kiểm OSV/Advisory, chưa đọc toàn bộ
  mã nguồn repo ngoài; số sao/fork tại thời điểm 09/12/2026.
- Nội dung luận giải là tri thức trường phái: phần [TRANH CÃI]
  ghi rõ app đang chốt lối nào, không khẳng định lối duy nhất đúng.
