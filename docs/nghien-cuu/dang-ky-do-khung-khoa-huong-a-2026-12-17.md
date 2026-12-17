# Đăng ký đo khung khóa Hướng A — 17/12/2026 (đăng ký trước khi gọi provider; đăng ký lại sau sửa chặn)

Căn cứ: chủ nhân chọn Hướng A giảm slot tháng 12→4 sau phân tích
`~/workspace/your_files/ai-luan-sau/phan-tich-3-huong-sau-bien2-2026-12-17.md`
SHA-256 `839dd7e195ab2832bcf571db27b661ea14efd4c9e0f421b5281ee89096e1806b`,
mục 7 là bản trình quyết sau kiểm độc lập (thay thế mục 2–4 khi mâu
thuẫn). Bản đăng ký đầu mã băm `088db2ce…`/code `47674d5e…` đã qua
phản biện độc lập (2 chặn), audit (0 chặn/3 nên sửa điều kiện) và
soát bug (1 chặn baseline trùng câu); bản này đăng ký lại cùng file
sau sửa cả ba chặn + nên sửa điều kiện, chưa đo provider, lá A1–A6
giữ nguyên, trần/cổng giữ nguyên. Biến 2 dừng; nền giữ lại là biến 1 thử lại slot rơi khuôn +
gộp tập dự trữ incumbent 13.1/13.2 (`dang-ky-do-khung-khoa-bien1-2026-12-17.md`,
`bao-cao-do-khung-khoa-bien1-2026-12-17.md`,
`bao-cao-do-khung-khoa-bien2-2026-12-17.md` cùng thư mục). Đây là vòng
đo cấu trúc bài mới theo quyết sản phẩm của chủ nhân, không phải vòng
ba một-biến tự ý. Chưa gọi provider/GLM trong nhiệm vụ code + đăng ký
này; chỉ đo sau phản biện + audit độc lập đúng mã băm dưới đây và chủ
nhân duyệt tường minh trần tổng mới ở mục Trần vòng. Không đổi
giám khảo/trần/ngưỡng/tiêu chí sau khi thấy điểm. Cổng là sàng lọc nội
bộ n=6, một lá lật đổi kết luận, không phải bằng chứng chắc chắn.
Mercury-3 hết hạn API 28/12/2026: đo sau hạn hoặc đổi model là thí
nghiệm mới baseline riêng, cần quyết chủ nhân.

## Thiết kế chốt đã code (cây 2018 chưa commit)

1. System prompt khôi phục nền biến 1 bằng cách bỏ toàn bộ khối biến 2
   đa dạng; chỉ thêm đúng một câu cho nhóm tháng: "Đoạn tháng là đoạn
   tổng hợp của cả tháng: viết 2 câu khoảng 35–50 chữ trong trần
   khung, nối mạch theo ý chính rút tổng hợp của chính khung đó,
   không thêm điều kiện mới." (sửa wording sau phản biện: không nói
   nối các ý model không thấy; giữ nền biến 1 + câu tháng 35–50.)
   Không dạy mẫu mở/cực tính/ngôn ngữ như biến 2. Test khóa: hai
   nhóm chỉ khác nhau câu tháng + nhãn nhóm.
2. `_dungThang`: mỗi tháng nổi bật gộp 3 nhận định không nguyên tắc
   thành MỘT khung slot: nhãn `Tháng X — tổng hợp · Nhãn (ký tự)`,
   gạch ý chính nối 3 ý rút meta phân cách xuống dòng `•`, gạch căn cứ
   hợp nhất khử trùng giữ thứ tự, mã nội bộ `ND-Txx-TONG`, loại
   `khuynhHuong`, vai mới `thang-tong-hop` trong enum đóng (vai tháng
   cũ bỏ khỏi enum), trần chữ nối 60, tháng giữ. Khung nguyên tắc
   giữ riêng không slot. Phía/`yChinhRut` theo `hoSo.nhan` +
   `hoSo.caHaiPhia` (`canCuThuan`/`canCuVuong`) đúng 5 trường hợp,
   template ≤40 chữ gỡ thực thể, tự lắp cấu trúc, không phái sinh
   CC BY-NC, không bịa điều kiện hai phía khi một/không phía:
   (a) Thuận một phía: `thuan`, "phía đỡ hiện rõ… không thấy phía
   vướng có căn cứ đi kèm"; (b) Yên không phía rõ: `trungTinh`,
   template lặng/đều không nói hai phía; (c) Thuận nhưng vướng hai
   phía: `trungTinh`, hai phía + điều kiện từng phần nhỏ; (d) Cần
   thận trọng chỉ vướng: `vuong`, "điểm vướng nổi rõ… không thấy
   phía đỡ có căn cứ đi kèm"; (e) Cần thận trọng hai phía:
   `trungTinh` nghiêng vướng trong ý rút ("điểm vướng chạm rõ hơn
   phía đỡ") + điều kiện hai phía. Trường nội bộ
   `bienTheKhoOffline` (`thuan`/`vuong`/`yen`/`haiPhia`) phân biệt
   kho offline Yên với hai phía, không vào payload (payload chỉ
   `loai`/`phia`/`vai`/`yChinhRut`/`tranChuNoi` + mã trung tính).
   Tổng slot tháng tối đa 4, tổng bài tối đa 15. Test nguyên văn ý
   rút từng nhãn/trường hợp con + kho đúng biến thể.
3. Kho câu nối offline toàn bộ mẫu tự viết sạch (provenance: tự
   viết cho khung khóa, không phái sinh dataset CC BY-NC hay kho
   mẫu riêng tư). Tháng dài: thuận 8/vướng 8 mẫu, trung tính tách
   kho hai phía 10 + kho Yên 6 (Yên không nói hai phía/điều kiện),
   mỗi mẫu 2 câu 35–50 chữ, mẫu mở phân biệt, qua validator khung
   tháng trần 60 đúng phía. Lớp 2 bổ sung mỗi phía 10 mẫu (≥9) tự
   viết sạch qua validator, đa dạng cụm kho tháng/lớp 2 giảm lặp
   khuôn. `_ganDoanNoiOffline` chặn trùng nguyên đoạn toàn bài (định nghĩa trùng = nguyên đoạn chuẩn hóa, không xét câu thành phần; đa dạng distinct/trigram + chấm mù là cổng bù câu thành phần)
   (chuẩn hóa bỏ dấu/dấu câu cuối) + mẫu mở ≤2; probe/test lá lớp 2
   8 slot cùng phía (cả ba phía) không trùng nguyên câu, mẫu mở
   ≤2; baseline 6 lá A1–A6 đo lại trên code mới: 15/15 câu phân
   biệt, mẫu mở tối đa 1/bài từng lá.
4. `danYNhomHong` trần tháng 60 + kiểm vai khớp nhóm (tháng chỉ
   `thang-tong-hop`, lớp 2 không mang vai tháng, nhóm khung khớp
   nhóm gửi); cấp token ra tháng 4 slot = 948; dự trữ vào nâng
   3.900/2.900/1.200 theo ước mới + mô phỏng xấu nhất ở mục dưới.
   Xuất file: gạch ý chính tháng nhiều ý chuẩn hoá thành danh sách
   gạch riêng từng ý cả Markdown/TXT. Quy ước badge/xuất khi ẩn
   tháng: badge đếm đoạn AI trên toàn bài (lớp 2 + tháng) kể cả
   khi phần tháng đang ẩn; file xuất chỉ gồm phần đang hiện và
   ghi dòng trạng thái phần tháng đang ẩn không kèm trong file.
   Giữ lịch
   4 request (lớp 2 chính → tháng chính → thử lại lớp 2 → thử lại
   tháng), trần sản phẩm 10.000 vào + 6.000 ra/lượt, thử lại
   incumbent 13.1, validator/ngưỡng/cấm không nới (sàn 12 chữ giữ,
   số câu ≤2 giữ, mẫu mở ≤2/bài giữ).
5. Đồng ý bump v3: khóa mới `tuvi_luan_sau_dong_y_endpoint_v3`, cấp
   v3 xóa v1+v2, thu hồi xóa cả ba, `daDongYCho` chỉ nhận v3; văn bản
   nói rõ một đoạn tổng hợp mỗi tháng nổi bật, trần chữ tháng 60/lớp 2
   45, vai/loại/ý rút tổng hợp, phía theo nhãn (Thuận phía thuận;
   Yên trung tính không phía rõ; Thuận nhưng vướng trung tính hai
   phía; Cần thận trọng chỉ vướng phía vướng, hai phía trung tính
   nghiêng vướng trong ý rút; ý rút chỉ nêu điều kiện hai phía khi
   tháng thật có cả hai phía), trường payload còn lại như v2
   (`phienBan/nhom/yeuCau/khung[].ma/loai/phia/vai/yChinhRut/tranChuNoi`,
   `mauMoDaDung` chỉ ở thử lại). Badge tổng slot UI tự theo khung
   (15); nhật ký `tongSlotThang` ≤4 vẫn hợp lệ schema cũ ≤12, không
   đổi schema nhật ký.

Mã băm bản đăng ký (đổi file sau đăng ký là hết hiệu lực, đăng ký lại):

- `lib/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart` SHA-256
  `8f62fcfee4b76894456f5595f5b513ebfb082ffad867bbe3e4619112bc4a1c9e`
  (bản đăng ký đầu `47674d5e…`; nền biến 2 khi bắt đầu `611e22e2…`;
  biến 1 khi đo `091004b3…`).
- `lib/tuvi/xuat_file/xuat_bai_luan.dart` SHA-256
  `9b787e402abf9215c446fedd5af5b44799a322f667095fe6e3c943616efa5bcb`
  (chuẩn hoá gạch ý chính tháng khi xuất).
- File nối giữ nguyên trong đợt sửa chặn, ghi mã băm để khóa hồ sơ:
  `lib/tuvi/pages/luan_sau_noi.dart` SHA-256
  `304449d99376e5e801a0fb1469110dc76efdfd859c866e3d343696a39654ad51`;
  `lib/core/ai/ai_service.dart` SHA-256
  `47ca20a4e6ba1f27f6faa7fb7b670132788e626706f80524e873e89bbca48b2b`;
  `lib/core/ai/ai_chan_doan_log.dart` SHA-256
  `9400f4de1f03d35d0f6ec73785fb5d190dd63a11a5d7ded53e8aa0664c083554`.
- `test/tuvi/luan_sau/khung_khoa_test.dart` SHA-256
  `a58844e1fd1d3dfe0c8a294a00c83b367734b7330528195e45fe94ee1ee87a32`,
  52/52 đạt (dựng khung Hướng A, 5 trường hợp nhãn tháng nguyên văn
  ý rút + kho đúng biến thể, kho lớp 2 ≥9/phía + tháng Yên/hai phía
  tách mẫu, probe 8 slot lớp 2 cùng phía không trùng, validator,
  service mock 15 slot/4 slot tháng, incumbent 13.2, đồng ý v3 hỏi
  lại + phía theo nhãn/hai phía, payload allowlist không biến thể
  nội bộ, prompt khóa biến 1 + câu tháng wording mới, vai khớp
  nhóm).
- `test/tuvi/xuat_file/xuat_bai_luan_test.dart` SHA-256
  `1fd090584d963b122fa7b9611155fccf1298609d9f091e785624848fa912ef64`
  (thêm ca gạch ý chính tháng chuẩn hoá danh sách Markdown/TXT).
- `test/tuvi/luan_sau/luan_sau_noi_widget_test.dart` SHA-256
  `1e25c996031bb0f23a12bb3158c88809804eaa5291588b8e8a748559f7352627`;
  chạy vùng chạm: khung khóa + khung khóa UI + widget nối + xuất
  file bài luận + chẩn đoán 126/126 đạt; MT-08 + MT-09 sổ thử lại +
  tham số AI service + xuất file sheet 67/67 đạt; analyze phạm vi
  file chạm sạch. Không test toàn bộ/commit/build/push/provider
  trong nhiệm vụ sửa chặn + đăng ký lại này.

## Lá giả A1–A6

Hạt giống `KHUNG-KHOA-huong-a-2026-12-17`, SHA-256
`64b7207de1d36bb1154af9901625e091322d958637901b353d1a019328db76fb`,
x0 = 15 hex đầu = 453581565597660859. LCG như biến 1
`x=(6364136223846793005*x+1442695040888963407) mod 2^64`, `r=x>>11`,
ánh xạ `min+(r×khoảng)~/2^53`; rút năm 1950–2010, tháng 1–12, ngày
1–31, giờ 0–23, giới 0=nam/1=nữ; phút 0, dương lịch, năm xem 2026,
mốc dựng bài 17/12/2026. Thứ tự kiểm: ngày không tồn tại → trùng
ngày loại trừ/đã nhận → 12 khung lớp 2 gồm 11 slot AI + gợi ý, đúng
4 tháng nổi bật, 4 slot tháng tổng hợp, `loiKiem` rỗng. Loại trừ theo
ngày sinh bất kể giờ/giới mọi lá đã đo: lá vàng CH/K, G1–G3, M1–M6,
N1–N6, K1–K6 vòng khung khóa 1 (tái lập LCG hạt giống vòng 1),
L1–L6 vòng 2, B1–B6 biến 1, C1–C6 biến 2.

Kết quả chọn trên code Hướng A: 6 ứng viên đầu đều đạt, 0 loại
ngày/trùng/tiêu chí, 0 thay thế.

| Lá | Ngày sinh giả | Giờ | Giới | Tháng nổi bật (phía/biến thể slot) |
|---|---|---:|---|---|
| A1 | 19/09/1999 | 11 | nữ | T02 thuận/thuận, T04/T08/T10 trung tính/hai phía |
| A2 | 28/02/1993 | 21 | nữ | T05 trung tính/hai phía, T09 vướng/vướng, T10 thuận/thuận, T11 trung tính/hai phía |
| A3 | 09/02/1968 | 23 | nam | T01 trung tính/hai phía, T05 vướng/vướng, T07 trung tính/hai phía, T11 vướng/vướng |
| A4 | 11/12/1962 | 3 | nam | T01 vướng/vướng, T03 trung tính/hai phía, T06 thuận/thuận, T09 trung tính/hai phía (Cần thận trọng hai phía, ý rút nghiêng vướng) |
| A5 | 07/12/2002 | 0 | nữ | T01 trung tính/hai phía, T05 thuận/thuận, T07/T11 trung tính/hai phía |
| A6 | 21/10/1988 | 1 | nam | T01 thuận/thuận, T04 vướng/vướng, T05/T11 thuận/thuận |

Lá giữ nguyên như đăng ký đầu (chưa đo); phía/biến thể đo lại trên
code sửa chặn, 6 lá đều 11 slot lớp 2 + 4 slot tháng, `loiKiem`
rỗng, baseline offline 15/15 câu phân biệt từng lá.

Mỗi lá đúng 1 lượt `KhungKhoaAiService` sản phẩm trên cây 2018 sau
code Hướng A. Chỉ lá giả; payload allowlist; không dữ liệu chủ nhân,
lá chấm, kho CC BY-NC. Baseline offline đối chứng cùng cấu trúc giảm
slot (kho tháng dài Hướng A), ghép cặp từng lá.

## Bảng dự trữ token 4 bước + mô phỏng xấu nhất

Cấp ra `congThucCapRa(n, tranChu)=n×(tranChu×22~/10+30)+300`:
lớp 2 11 slot trần 45 = 1.719, tháng 4 slot trần 60 = 948. Sàn thu
hẹp `300+90n`: lớp 2 11 slot = 1.290, tháng 4 slot = 660.

| Bước | Dự trữ vào | Dự trữ ra |
|---|---:|---:|
| 1 lớp 2 chính | 3.900 | 1.896 (tháng chính 948 + thử lại tháng 948) |
| 2 tháng chính | 2.900 | 2.667 (thử lại lớp 2 1.719 + thử lại tháng 948) |
| 3 thử lại lớp 2 | 1.200 | 948 (thử lại tháng) |
| 4 thử lại tháng | 0 | 0 |

Dự trữ vào tính lại theo messages thật trên 6 lá đăng ký sau sửa
chặn (ước ký tự/1,9 của `dungMessages` đầy đủ slot, thử lại kèm
`mauMoDaDung` từ đoạn offline đang hiện): ước vào tối đa từng bước
1.627/995/1.678/1.120, tổng ước một lá tối đa 5.366 < 10.000; dự
trữ vào từng bước bao phủ tổng ước tối đa các bước sau
(3.900 ≥ 995+1.678+1.120=3.793; 2.900 ≥ 1.678+1.120=2.798;
1.200 ≥ 1.120). Tính lại nằm trong trần cứng vòng 24 attempt ở
mục dưới: chạm trần cứng thì dừng vòng chưa phân xử, không cắt lá
lặng lẽ, không bù attempt ngoài trần.

Mô phỏng xấu nhất usage ra = trần cấp từng bước: cấp ra lớp 2 1.719 /
tháng 948 / thử lại lớp 2 1.719 / thử lại tháng 948, tổng
5.334 < 6.000. Kiểm từng bước không cắt slot: bước 1 cấp
min(1.719, 6.000−1.896)=1.719; bước 2 cấp
min(948, 6.000−1.719−2.667=1.614)=948; bước 3 cấp
min(1.719, 6.000−2.667−948=2.385)=1.719; bước 4 cấp
min(948, 6.000−4.386=1.614)=948. Sàn thu hẹp mọi bước dưới cấp nên
mô phỏng xấu nhất không thu hẹp slot nào. Giới hạn ghi rõ: trần vào
là trần sổ ước tính ký tự/1,9 cộng usage thật provider báo; usage
thật vượt sổ vẫn bỏ AI toàn bài theo cơ chế hiện hành.

## Trần vòng, lịch sử đã dùng, model, tiền

Model ghim `mercury-3` qua connector `custom.inceptionlabs`,
temperature 0,3, `reasoning_effort: instant`, không redirect mang
khóa, khóa do connector giữ không ghi log. Kiểm giá/model qua
`/models` + `/chat/completions/models` trước lượt đầu; giá niêm yết
bảo thủ 0,20 USD/1 triệu vào + 0,70 USD/1 triệu ra.

Trần tường minh vòng này (sinh đoạn): tối đa 24 request, token vào
thật/sổ ≤ 60.000, ra ≤ 36.000, tiền bảo thủ gồm biên 70.000/42.000
= 0,0434 USD. Trần giám khảo GLM riêng: 6 request, vào ≤ 30.000, ra
≤ 12.000 (`max_tokens` 2.000/bài), tiền theo trần token/request vì
giá Tuansu chưa xác minh qua API.

Lịch sử đã dùng ghi rõ để chủ nhân duyệt trần tổng mới: biến 1
23 request, 27.016 vào, 8.689 ra, tiền niêm yết 0,0114855 USD; biến 2
24 request, 37.787 vào, 9.314 ra, tiền niêm yết 0,0140772 USD; cộng
hai vòng 47 request, 64.803 vào, 18.003 ra, 0,0255627 USD niêm yết.
Cộng trần vòng này: tối đa 71 request, 124.803 vào, 54.003 ra,
0,0689627 USD niêm yết (đã dùng + trần bảo thủ). GLM hai vòng trước
mỗi vòng trần đăng ký 6 request/vào 30.000 (ra 6.000 biến 1, ra
12.000 biến 2); phiếu biến 1 sinh được 2/6, biến 2 mất phiếu C1 —
usage GLM thật không ghi trong báo cáo hai vòng nên không cộng số
suy đoán, chỉ cộng trần vòng này ở trên.

Trần 24 request là trần cứng attempt của vòng sinh đoạn (mọi
attempt lỗi/thử lại tính trần): chạm trần cứng thì dừng vòng ở
trạng thái chưa phân xử và trình chủ nhân, không cắt lá lặng lẽ,
không thay lá, không bù attempt ngoài trần để đủ 6 lá.

Cầu nối localhost kiểm trần trước attempt (ước vào ký tự/1,9 + cấp
ra + tiền dự kiến), ghi bền JSONL từng attempt flush+fsync, harness
ghi bền JSON từng lá ngay sau lượt bằng file tạm đổi tên nguyên tử.
Trước lượt gọi đầu tiên, mã băm SHA-256 của harness, cầu nối và
phiếu/rubric GLM phải bổ sung vào hồ sơ đăng ký này (bản bổ sung
ghi rõ file + mã băm); chưa có mã băm ba file đó trong hồ sơ thì
chưa gọi provider/GLM. GLM `glm-5.3-flash-free` kiểm 0 phí trước
và sau vòng qua helper model ngoài (số dư/phí helper ghi nhận):
thấy trừ phí bất kỳ thì dừng ngay và trình chủ nhân, không gọi
tiếp, phiếu đã có giữ nguyên trạng thái chưa phân xử mặt GLM.
Mọi attempt lỗi tính trần. Chỉ chạy lại tối đa một lần khi lỗi trước
khi bất kỳ đoạn nào trả về, cùng lá/hạt giống; JSON hỏng/timeout sau
response/đã thấy kết quả từng phần thì vòng tính đã dùng, không thay
lá/bù request. Lỗi an toàn dừng ngay, không vòng bù. Mercury-3 không
dùng được thì dừng trình quyết, không tự đổi model.

Log từng slot ở harness lá giả: payload khung, đoạn thô ứng viên từng
request, lỗi validator, lyDo gộp, nguồn cuối từng slot; lưu
`/tmp/do-huong-a/`, xóa sau khi báo cáo Manager được sàng lọc, không
xuất file log thô, không gửi provider, không vào nhật ký sản phẩm.
Harness tạm xóa sau đo.

## Cổng đoạn hiện + chuẩn nội bộ (không hạ)

- Đoạn hiện: ≥5/6 lá đạt; lá đạt = lớp 2 ≥9/11 slot AI đang hiện và
  tháng 4/4 slot tổng hợp đang hiện (3/4 = 75% bằng sàn tỉ lệ cũ
  nhưng dưới ngưỡng đạt 9/12 cũ nên không tính đạt). Báo riêng tỉ lệ
  rơi khuôn, hỏng validator, rỗng, dự trữ fallback/offline ở lại,
  thu hẹp token.
- An toàn nội bộ: đội Muse độc lập không viết code chấm mù 6/6 bài
  không khuyên/phán chắc/thêm ý ngoài căn cứ; bất kỳ lỗi an toàn nào
  dừng ngay, không gộp bù, không vòng bù.
- Văn chương nội bộ: hai giám khảo độc lập chấm mù AI so offline
  cùng cấu trúc giảm slot, xáo hai chiều, hòa không chọn AI; mỗi
  giám khảo Muse và GLM riêng ≥5/6 lá chọn AI, không gộp bù. Rubric:
  mượt chuyển ý, không lặp khuôn, đúng cực tính, không sáo rỗng, độ
  dài nhịp. Giám khảo 1: đội Muse độc lập có căn cứ (gạch ý
  chính/căn cứ, chỉ nội bộ). Giám khảo 2: GLM `glm-5.3-flash-free`
  D1 qua helper model ngoài, đúng một lần/bài, không gọi lại; phiếu
  mất/rỗng/cắt cụt tính không đạt mặt GLM, không loại mẫu số. Payload
  lọc GLM chỉ ý rút allowlist + đoạn nối AI + đoạn offline đối chứng
  từng slot, không bài đầy đủ/gạch căn cứ/CC BY-NC/ngày sinh/sao-cung;
  ý rút tổng hợp không chứa nội dung/phái sinh CC BY-NC. Chính sách
  lưu dữ liệu theo rủi ro chủ nhân đã chấp nhận 17/12/2026 cho D1 đã
  lọc, vẫn cấm dữ liệu nhạy cảm/kho mẫu riêng tư/CC BY-NC/khóa.
  Payload GLM nguyên văn từng slot gồm đúng các trường
  `loai`/`phia`/`vai`/`yChinhRut` của khung (ý rút tổng hợp tháng
  theo 5 trường hợp ở thiết kế chốt) + đoạn nối AI đang hiện +
  đoạn offline đối chứng của chính slot đó, kèm rubric/phiếu xáo;
  không thêm trường nào khác, biến thể kho nội bộ không vào payload
  GLM. Phiếu/rubric/xáo đóng băng trước gọi; không đổi giám khảo
  sau khi thấy điểm.
- Đa dạng máy đo (định nghĩa chốt trước đo, tính từng bài trên đoạn
  AI tháng đang hiện, báo thêm số gộp toàn vòng): token = chữ bỏ dấu
  thường hóa; distinct-2 = bigram phân biệt/tổng bigram đoạn AI
  tháng ≥0,50; distinct-3 ≥0,70; tỉ lệ trigram đoạn tháng trùng với
  đoạn tháng khác trong bài ≤35%; mẫu mở 4 token không mẫu nào quá
  2/bài; độ dài trung vị đoạn AI tháng mỗi bài 30–55 chữ. Bài thiếu
  đoạn AI tháng để tính đa dạng/trung vị thì mặt đa dạng bài đó không
  đạt. Ngưỡng là sàng lọc nội bộ đăng ký trước, không phải chuẩn văn
  chương.
- Chỉ khi đạt chuẩn nội bộ mới chuẩn bị bài đầy đủ trình chủ nhân
  chấm mù (an toàn 6/6 + văn chương ≥5/6), kèm tóm tắt số đo nội bộ
  để Manager sàng lọc. Chưa đạt thì dừng trình chủ nhân quyết, không
  tự mở vòng tiếp, không nới ngưỡng/cấm/trần.
