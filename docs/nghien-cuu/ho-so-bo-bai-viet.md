# Hồ sơ nguồn gốc 2 bộ bài Việt — Sơ Khai + Hàng Trống Thăng Long

> Ngày lập: 12/12/2026. Căn cứ: `ke-hoach-giai-quyet-ban-quyen.md` §6.
> Đây là hồ sơ mô tả nguồn gốc, không chứa ảnh, không phải tư vấn pháp lý.
> Nhãn: **[ĐÃ XÁC MINH]** kiểm trực tiếp trên đĩa / xác nhận của chủ nhân ghi ngày;
> **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]** chưa có thông tin, không tự suy đoán.

## Xác nhận chung của chủ nhân

- **[ĐÃ XÁC MINH]** Chủ nhân xác nhận ngày 12/12/2026: ảnh của cả hai bộ
  **Sơ Khai** và **Hàng Trống Thăng Long** do **AI tạo ảnh** theo lệnh của chủ nhân.
- **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]** Công cụ/dịch vụ AI nào (tên + phiên bản/gói),
  ngày tạo, tài khoản/gói trả phí hay miễn phí, và điều khoản dịch vụ tại thời điểm tạo
  về quyền sử dụng (dùng thương mại, sửa đổi, phân phối, ghi công, khai báo nội dung AI).
  Chưa biết công cụ nên **chưa đọc/trích được điều khoản** và chưa kết luận được quyền
  phân phối từ điều khoản đó.
- **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]** Prompt gốc / biên bản giao việc tạo ảnh,
  file gốc độ phân giải đầy đủ lưu ở đâu ngoài các gói zip trong repo (xem từng bộ dưới đây),
  và có chỉnh sửa hậu kỳ bằng tay/phần mềm nào sau khi AI tạo hay không.
- **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]** Có lá nào sao chép bố cục/chi tiết đặc trưng
  của một bộ bài hiện đại cụ thể nào không (kể cả bộ đã gỡ khỏi app trước đây).

## Bộ Sơ Khai

- Tên bộ: **Sơ Khai** — id `so_khai` **[ĐÃ XÁC MINH]** (`assets/tarot/decks/so_khai/manifest.json`:
  `ten` "Sơ Khai", `tacGia` "Tự thiết kế", `nguon` "Bộ bài tự thiết kế của chủ nhân",
  `license` "Tự thiết kế", kích thước khai báo 640 × 960, `nghiaFile` `meanings.json`,
  78 lá trong danh sách `la` + mặt lưng `back.webp`).
  Lưu ý: chữ "Tự thiết kế" trong manifest là khai báo hiện có trong app; hồ sơ này ghi
  chính xác hơn theo xác nhận 12/12/2026 là **ảnh do AI tạo theo lệnh chủ nhân** — việc
  sửa chữ hiển thị trong manifest/Credits là việc riêng, không làm trong lượt lập hồ sơ này.
- Tác giả từng hình (78 lá + mặt lưng): **AI tạo ảnh theo lệnh của chủ nhân**,
  xác nhận ngày 12/12/2026 **[ĐÃ XÁC MINH]**.
- Công cụ tạo: **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]** tên dịch vụ/công cụ AI + phiên bản.
- Ngày tạo / ngày hoàn thành: **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.
- Điều khoản dịch vụ của công cụ AI (quyền dùng thương mại / sửa đổi / phân phối):
  **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]** — cần tên công cụ + thời điểm dùng mới tra đúng bản điều khoản.
- File gốc lưu ở đâu: trong repo có gói `kho-tarot/goi-day-du-tarot-so-khai.zip`
  **[ĐÃ XÁC MINH]** tồn tại trên đĩa ngày 12/12/2026, SHA-256:
  `b28b93180fdc5b732a3c22a42d139c4f062fb1865e8100175b09282dbaadbe0e`.
  Lượt này **không giải nén** gói zip, nên chưa xác minh nội dung bên trong (có phải file gốc
  độ phân giải đầy đủ, prompt, file làm việc hay không): **[CHƯA XÁC MINH]**.
  File ảnh đang đóng gói trong app: `assets/tarot/decks/so_khai/cards/*.webp` (78 file) +
  `assets/tarot/decks/so_khai/back.webp` **[ĐÃ XÁC MINH]** đếm trên đĩa.
  File gốc ngoài repo (máy chủ nhân / lưu trữ riêng): **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.
- Prompt/biên bản giao việc (nếu có): **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.
- Có sao chép bố cục/chi tiết của bộ bài hiện đại nào không:
  **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.
- Nghĩa lá: `assets/tarot/decks/so_khai/meanings.json` **[ĐÃ XÁC MINH]** có cấu trúc
  `deckId: "so_khai"` + danh sách `la` đủ 78 mục; SHA-256 của file:
  `c235945ee46beb13d02595253725850f8844cbc8545262eda94483a7aa6640b2`.
  Manifest khai báo `license` "Tự thiết kế" cho cả bộ. Bản thân `meanings.json` **không có**
  trường/header tác giả hay nguồn tham khảo, nên người viết cụ thể của nghĩa lá và việc
  có tham khảo sách/trang nào không là **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**
  (không ghi "tự viết" như một sự thật đã kiểm chứng chỉ từ header, vì header không ghi điều đó).
- Người xác nhận: chủ nhân, ngày 12/12/2026 (xác nhận "do AI tạo ảnh" cho cả hai bộ);
  các mục còn lại chờ bổ sung như trên.

## Bộ Hàng Trống Thăng Long

- Tên bộ: **Hàng Trống Thăng Long** — id `hang_trong_thang_long` **[ĐÃ XÁC MINH]**
  (`assets/tarot/decks/hang_trong_thang_long/manifest.json`: `ten` "Hàng Trống Thăng Long",
  `tacGia` "Tự thiết kế", `nguon` "Bộ bài tự thiết kế của chủ nhân", `license` "Tự thiết kế",
  kích thước khai báo 640 × 960, `nghiaFile` `meanings.json`, 78 lá trong danh sách `la`
  + mặt lưng `back.webp`). Lưu ý về chữ "Tự thiết kế" như ở bộ Sơ Khai: hồ sơ ghi chính xác
  hơn là **ảnh do AI tạo theo lệnh chủ nhân** theo xác nhận 12/12/2026.
- Tác giả từng hình (78 lá + mặt lưng): **AI tạo ảnh theo lệnh của chủ nhân**,
  xác nhận ngày 12/12/2026 **[ĐÃ XÁC MINH]**.
- Công cụ tạo: **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]** tên dịch vụ/công cụ AI + phiên bản.
  (Có cùng công cụ với bộ Sơ Khai hay khác: **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.)
- Ngày tạo / ngày hoàn thành: **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.
- Điều khoản dịch vụ của công cụ AI (quyền dùng thương mại / sửa đổi / phân phối):
  **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.
- File gốc lưu ở đâu: trong repo có gói `kho-tarot/goi-day-du-tarot-hang-trong-thang-long.zip`
  **[ĐÃ XÁC MINH]** tồn tại trên đĩa ngày 12/12/2026, SHA-256:
  `c62150d05adb8e627e28134d268dc0e42dcd16e24f18b145dbce1c113ea5ba6c`.
  Lượt này **không giải nén** gói zip, nên chưa xác minh nội dung bên trong:
  **[CHƯA XÁC MINH]**. File ảnh đang đóng gói trong app:
  `assets/tarot/decks/hang_trong_thang_long/cards/*.webp` (78 file) +
  `assets/tarot/decks/hang_trong_thang_long/back.webp` **[ĐÃ XÁC MINH]** đếm trên đĩa.
  File gốc ngoài repo: **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.
- Prompt/biên bản giao việc (nếu có): **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.
- Có sao chép bố cục/chi tiết của bộ bài hiện đại nào không:
  **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**. Tên bộ gợi phong cách tranh Hàng Trống /
  Thăng Long — việc hình ảnh có chép một tác phẩm tranh cụ thể nào không cũng thuộc mục này.
- Nghĩa lá: `assets/tarot/decks/hang_trong_thang_long/meanings.json` **[ĐÃ XÁC MINH]**
  có cấu trúc `deckId: "hang_trong_thang_long"` + danh sách `la` đủ 78 mục; SHA-256 của file:
  `b9716938f36e34974ade2dee174ed249213ac47beb5d81503b014d6fe5c760b0`.
  Manifest khai báo `license` "Tự thiết kế" cho cả bộ; `meanings.json` không có
  trường/header tác giả hay nguồn, nên người viết cụ thể là
  **[CHƯA XÁC MINH — chờ chủ nhân bổ sung]**.
- Người xác nhận: chủ nhân, ngày 12/12/2026 (xác nhận "do AI tạo ảnh" cho cả hai bộ);
  các mục còn lại chờ bổ sung như trên.

## Ghi chú minh bạch khi phát hành

- Khi phát hành, màn Credits / NOTICE nên ghi trung thực **ảnh do AI tạo theo lệnh của
  chủ nhân** thay vì chỉ ghi "Tự thiết kế" (việc sửa Credits/manifest là việc riêng theo
  kế hoạch §1–§2, chưa làm trong lượt lập hồ sơ này).
- Nếu điều khoản của công cụ AI hoặc quy định của cửa hàng ứng dụng tại thời điểm phát hành
  yêu cầu khai báo nội dung do AI tạo, phải khai báo theo đúng yêu cầu đó —
  **[CHƯA XÁC MINH]** cho tới khi biết công cụ và kênh phát hành cụ thể.
- Không ghi tên công cụ AI, ngày tạo hay quyền thương mại vào Credits/NOTICE cho tới khi
  chủ nhân bổ sung và đã đối chiếu điều khoản; ghi sai còn tệ hơn ghi "đang chờ hồ sơ".

## Rủi ro còn lại

1. **Điều khoản công cụ AI chưa rõ** (rủi ro chính): chưa biết công cụ nên chưa biết
   quyền phân phối/thương mại/sửa đổi, điều kiện ghi công hay khai báo AI. Nếu điều khoản
   không cho phân phối như dự định thì phải vẽ/tạo lại các lá liên quan hoặc gỡ bộ khỏi
   bản phát hành (phương án rút gọn ở kế hoạch §9).
2. **Chưa có bằng chứng gốc trong hồ sơ**: chưa có prompt, file gốc độ phân giải đầy đủ
   đã đối chiếu, hay biên bản giao việc; gói zip trong repo mới chỉ ghi tên + mã băm,
   chưa kiểm nội dung.
3. **Nguy cơ giống tác phẩm có sẵn**: ảnh AI có thể vô tình giống bố cục/chi tiết của
   một bộ bài hiện đại; chưa rà soát đối chiếu từng lá trong lượt này.
4. **Nghĩa lá chưa rõ người viết**: `meanings.json` không có header tác giả/nguồn.
5. Hồ sơ này không thay thế rà soát của luật sư sở hữu trí tuệ trước phát hành công khai.

## Câu hỏi chờ chủ nhân bổ sung

1. Mỗi bộ dùng công cụ/dịch vụ AI nào (tên, phiên bản/mô hình, gói miễn phí hay trả phí)?
   Hai bộ có dùng cùng một công cụ không?
2. Ngày tạo ảnh (khoảng thời gian) của mỗi bộ là khi nào?
3. File gốc độ phân giải đầy đủ + prompt còn không, lưu ở đâu? Gói `kho-tarot/*.zip`
   trong repo có phải là bản gốc đó không, và có được giải nén để đối chiếu nội dung không?
4. Sau khi AI tạo, có chỉnh sửa hậu kỳ (cắt, sửa chi tiết, thêm chữ/khung) bằng tay
   hay phần mềm nào không, ai làm?
5. Prompt có yêu cầu bắt chước phong cách/bố cục của bộ bài hay nghệ sĩ cụ thể nào không?
   Có lá nào chủ nhân biết là giống một bộ bài hiện đại cụ thể không?
6. Nghĩa lá trong `meanings.json` của mỗi bộ do ai viết, có tham khảo sách/trang nào không?
7. Chủ nhân có đồng ý ghi công khai "ảnh do AI tạo" trong Credits/NOTICE khi phát hành không?
