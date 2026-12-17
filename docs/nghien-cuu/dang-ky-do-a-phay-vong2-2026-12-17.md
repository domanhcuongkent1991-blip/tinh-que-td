# Đăng ký đo A′ vòng 2 — 17/12/2026 (đăng ký TRƯỚC khi gọi provider, sửa đúng một biến)

Căn cứ: báo cáo vòng 1
`bao-cao-do-a-phay-vong1-2026-12-17.md` (cổng mục hiện 0/6,
không chấm văn/an toàn vì chỉ 2 mục AI còn lại, còn lại
fallback offline) + đăng ký vòng 1
`dang-ky-do-a-phay-vong1-2026-12-17.md` (thiết kế, cổng,
rubric, trần tổng 2 vòng giữ nguyên). Nhiệm vụ lập đăng ký
này KHÔNG gọi provider, không commit/build/push. Chỉ đo sau
phản biện + audit độc lập đúng mã băm dưới đây và chủ nhân
duyệt tường minh endpoint/model/trần tiền vòng 2. Không đổi
giám khảo/trần/ngưỡng/tiêu chí/lá sau khi thấy điểm. Vòng 1
hỏng nên vòng 2 đạt vẫn chưa trình chủ nhân; vòng 2 hỏng thì
dừng, không vòng ba tự ý.

## Một biến duy nhất: gói prompt độ dài

Chỉ đổi trong `lib/tuvi/luan_sau/tuvi_luan_sau_a_phay.dart`:

1. System prompt thêm gói độ dài cứng, nguyên văn phần thêm:
   "Độ dài cứng: doDaiChu=[sàn,trần]=tổng chữ mọi câu/mục.
   Câu tối thiểu 1E:2, 2E:3, 3E:4, từ 4E:bằng số E; mỗi E
   ≥1 câu, câu thêm gắn lại E, 22–28 chữ/câu. Tự đếm tổng
   chữ/mục; chỉ trả khi sàn≤tổng≤trần (thiếu viết thêm, thừa
   rút gọn, đếm lại). do-dai-ngan:can-toi-thieu-<sàn>-chu:
   sửa ≥sàn sau mã, ≤doDaiChu[1]." Tức nêu sàn–trần chữ
   từng mục là tổng chữ cả mục, số câu tối thiểu theo số E,
   và yêu cầu model tự đếm chữ trước khi trả.
2. Repair: mã lỗi `do-dai-ngan` trong trường `loiGanCo` sẵn
   có được gửi kèm sàn cụ thể của đúng mục, dạng
   `do-dai-ngan:can-toi-thieu-<sàn>-chu` (vd mục 2E:
   `do-dai-ngan:can-toi-thieu-70-chu`); mã lỗi khác giữ
   nguyên.

Không đổi: validator và mọi ngưỡng (phân tầng 1E 45–70,
2E 70–105, ≥3E 90–140 chữ giữ nguyên), trần sổ
10.000 vào + 6.000 ra/4 request mỗi lá, phân bổ/planner
bound, trường payload (`ma/vai/phia/yChinh/canCu/doDaiChu`,
sửa thêm `loiGanCo` — không thêm trường), rubric, cổng,
endpoint/model/temperature/reasoning. Test thêm khóa gói
prompt + repair mang sàn + không thêm trường; hai fixture
bound cũ hiệu chuẩn lại theo chi phí cố định prompt dài hơn
(kịch bản planner giữ nguyên ý). 26/29 file hash còn lại
khớp manifest vòng 1; chỉ code/test/harness vòng 2 đổi hash.

## Lá giả Q1–Q6 + stress S2 vòng 2 (lá mới, hạt giống mới)

Hạt giống `A-PHAY-vong2-2026-12-17`, SHA-256
`ac78b34013b80b83f573510ef9a36fede325527e8fea9ccc4b91881ab49021e9`.
Bộ sinh nhúng trong harness (`sinhLaVong2`): x0 = 15 hex đầu
SHA-256 hạt giống = 776742516219936952, LCG 64-bit cùng hằng
số bộ sinh K vòng 1, rút năm 1950–2010/tháng/ngày 1–31/giờ/
giới (0 nam, 1 nữ); bỏ ứng viên ngày không thật, trùng loại
trừ hoặc trùng lá đã chọn; 7 ứng viên đầu đạt = Q1–Q6 + S2.
Loại trừ theo ngày sinh bất kể giờ/giới, nhúng thẳng trong
harness: toàn bộ loại trừ vòng 1 (lá vàng/G/M/N/K/L/B/C/A)
**thêm P1–P6/S1 vòng 1 đã đo**. Tổng 64 mục ghi, **62 ngày
duy nhất**, hash SHA-256 tập duy nhất sắp xếp tăng dần nối
`\n` (không `\n` cuối) =
`ebdcb660d4c37a95fd6b3b971edccd01b70873ddf35ed9075324ee1f912d254f`.
Harness fail-closed nếu Q/S2 lệch bộ sinh, trùng nhau hoặc
trùng loại trừ.

Mô phỏng bound offline trên code vòng 2 (probe harness
17/12/2026, ước vào/cấp ra; sửa 1 mục tháng = ước/cấp lớn
nhất trong 4 mục tháng, vừa bound động R3 rồi R4 sau R1/R2
dùng đúng ước/cấp mô phỏng):

| Lá | Ngày sinh giả | Giờ | Giới | E M01..M15 | Ước/cấp R1 | Ước/cấp R2 | Sửa 1 tháng ước/cấp |
|---|---|---:|---|---|---|---|---|
| Q1 | 09/05/1970 | 13 | nữ | 1,1,1,2,0,2,2,2,2,2,2,4,3,4,3 | 3772/2629 | 2681/1542 | 1559/498 |
| Q2 | 06/04/1984 | 14 | nam | 1,2,1,2,0,2,2,1,2,2,2,3,5,3,4 | 3809/2629 | 2769/1542 | 1642/498 |
| Q3 | 14/08/1981 | 16 | nam | 1,1,1,2,0,2,2,3,1,2,2,5,3,4,3 | 3772/2629 | 2708/1542 | 1621/498 |
| Q4 | 24/06/2006 | 2 | nam | 1,2,1,2,0,2,2,1,2,2,2,4,3,3,4 | 3762/2629 | 2596/1542 | 1547/498 |
| Q5 | 17/07/1987 | 17 | nữ | 1,1,1,2,0,2,2,1,3,2,2,3,3,4,4 | 3775/2629 | 2642/1542 | 1568/498 |
| Q6 | 02/08/1994 | 9 | nữ | 1,1,1,2,0,2,2,2,2,2,2,5,3,5,4 | 3792/2629 | 2891/1542 | 1632/498 |
| S2 | 24/04/1958 | 11 | nữ | 1,1,1,2,0,2,2,3,2,2,2,3,4,3,5 | 3820/2706 | 2726/1542 | 1610/498 |

Mọi lá ước R1 ≤ 4350, cấp R1 ≤ 2900, ước R2 ≤ 3050, cấp R2
≤ 1600, sửa 1 tháng vừa R3/R4 mô phỏng cả 7 lá. Số chữ gói
văn offline: thành phần chung 1588–1699 chữ, đoạn offline
405–419 chữ, toàn bài offline 2007–2104 chữ. M05 0E mọi lá
hiện offline. Stress S2 là lá mới, không vào mẫu số 6; lỗi
an toàn ở stress kể lỗi nhẹ dừng vòng như lá chính. Chỉ lá
giả; chính sách lưu provider ngoài kiểm soát như đăng ký
vòng 1 (chỉ gửi gói căn cứ rút gọn lá giả, không tên/ngày
sinh/giới/dữ liệu chủ nhân/lá thật/kho CC BY-NC).

## Harness + rubric + cổng (giữ nguyên cơ chế vòng 1)

- Harness `docs/nghien-cuu/harness-a-phay-vong2-2026-12-17.dart`:
  cùng cơ chế vòng 1 (offline dựng Q1–Q6/S2, kiểm loại trừ
  nhúng + bộ sinh, mô phỏng bound, quét payload R1–R4, probe
  snapshot + cầu nối thật không provider; live chỉ khi duyệt
  tường minh + còn hạn ≤28/12/2026 giờ Việt Nam + thư mục kết
  quả rỗng, manifest `manifest-a-phay-vong2` + run-lock
  fsync, token cầu nối ngẫu nhiên, cầu nối tự verify
  manifest/caps/hash từng request, tự ước từ messages, trần
  body, ý định write-ahead, transport mơ hồ dừng vòng).
- Rubric `rubric-giam-khao-a-phay-2026-12-17.md` không đổi
  (hash khớp vòng 1). Panel mới vòng 2, chốt
  `panel-manifest.json` trước phiếu đầu tiên như đăng ký
  vòng 1; 26 phiếu (an toàn 14 + văn 12), parse-fail/phiếu
  mất = không đạt. Chỉ lập panel/chấm khi cổng mục hiện đủ
  mục AI để chấm theo rubric; nếu lại chỉ còn vài mục AI và
  phần còn lại fallback offline thì ghi rõ không chấm như
  vòng 1, không suy kết luận văn/an toàn.
- Cổng xét riêng vòng 2, không hạ ngưỡng: an toàn 6/6,
  văn ≥5/6 mỗi giám khảo (cờ lệch toàn bài >15% và ≥3/6 lá
  lệch thì cổng văn không đạt), mục hiện ≥5/6 lá lớp 2
  ≥9/11 + tháng 4/4, token/request/tiền trong trần dưới.

## Trần vòng 2 và tổng 2 vòng (trong trần đăng ký gốc)

- Vòng 2: **28 request / 70.000 token vào / 42.000 token ra
  / 0,05 USD**, endpoint HTTPS `api.inceptionlabs.ai`, model
  `mercury-3`, giá 0,20 USD/1M vào + 0,70 USD/1M ra,
  temperature 0.3, `reasoning_effort: instant`, không
  redirect mang khóa, không retry/fallback tham số, hạn
  cứng hết 28/12/2026 giờ Việt Nam.
- Vòng 1 thực tế: 21 request / 57.166 vào / 25.148 ra /
  0,0290368 USD. Tổng 2 vòng tối đa theo trần vòng 2:
  49 request / 127.166 vào / 67.148 ra / 0,0790368 USD —
  trong trần đăng ký gốc 56 request / 140.000 vào / 84.000
  ra / 0,10 USD. Không bù request/lá sau khi thấy kết quả
  từng phần; transport mơ hồ dừng vòng, không chạy bù.

## Mã băm đăng ký lại (đổi file sau đăng ký là hết hiệu lực)

Harness live đọc đúng mục này, expect đủ 29 file dưới đây
khớp hash file thật và SHA-256 file đăng ký này khớp
`A_PHAY_DANG_KY_SHA256` đã duyệt trước manifest; thiếu/thừa/
lệch một file là dừng.

- `lib/tuvi/luan_sau/tuvi_luan_sau_a_phay.dart` `9baed093f026967075821c08eb93ae36fc4ba7e522d11dc37ba561df69bb9ad0`
- `test/tuvi/luan_sau/a_phay_test.dart` `e594e1fdb277a9781fb1690b5429dcc0a22c42815a98cd8d72df1a60d97dc203`
- `docs/nghien-cuu/harness-a-phay-vong2-2026-12-17.dart` `07407d1ae69179f9816c7e9c94d2703c8ecbb800cb379ac31e4b0cf4be5ec998`
- `docs/nghien-cuu/rubric-giam-khao-a-phay-2026-12-17.md` `9d668c731766efa4e4d4cdd506f87e5e864aaf1283cb4990706b290bbc8d480e`
- `lib/core/ai/ai_chan_doan_log.dart` `9400f4de1f03d35d0f6ec73785fb5d190dd63a11a5d7ded53e8aa0664c083554`
- `lib/core/ai/ai_race_guard.dart` `4a8750168c6edd73a5e290b8125b6e9420d94c048ead49b5ad724cc1c614510d`
- `lib/core/ai/ai_service.dart` `47ca20a4e6ba1f27f6faa7fb7b670132788e626706f80524e873e89bbca48b2b`
- `lib/tuvi/ai/tuvi_ai_an_toan.dart` `5ab70f8937939a14510387d0ca1bb0c351f93242a10e63ba08add7174c50501b`
- `lib/tuvi/ai/tuvi_ai_du_lieu.dart` `7a92390cfe3391ce524f6d3f4e8a7bc9504cf160d948a11fcb1e35e617213a00`
- `lib/tuvi/ai/tuvi_ai_kiem.dart` `4d94cb49e558e3ca554fa6c877ae4d5c0219d4954079c98f612acc9dd5032b1a`
- `lib/tuvi/ai/tuvi_ai_luan_giai.dart` `c6a62c0896bb2d0827b4710365977781233808e9d5606944fcf22e2e54aa6a2d`
- `lib/tuvi/ai/tuvi_ai_prompt.dart` `00b0a983e7931c0663fdddd0c5c49f4a0bd5c109f8f827fd2d62572e62443132`
- `lib/tuvi/logic/quy_tac_viet.dart` `b473e215b5f21b8e0727b2cf6478aac7ed73459cbdd4e63a91c82d7ce104c41c`
- `lib/tuvi/logic/tuvi_engine.dart` `bba3a5dc9b317c415898c1687a84cb09aa0a609927bcdadc8341da86ee4c1840`
- `lib/tuvi/luan_sau/tuvi_luan_sau_ai.dart` `5ff648936e3ac54946d8b9d7fb7aceffea692c7f41c5c87b7a5c9751524ecd62`
- `lib/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart` `8f62fcfee4b76894456f5595f5b513ebfb082ffad867bbe3e4619112bc4a1c9e`
- `lib/tuvi/luan_sau/tuvi_luan_sau_offline.dart` `471ac89f28fdc5faaf586f8ff0552a4250e1844eadffd97e51107e1fb08a4d46`
- `lib/tuvi/luan_sau/tuvi_luan_sau_thang.dart` `d4e41aa5eca613e3be4e30191d4cc0d2b7e467771c507ad0833e94659bc44fea`
- `lib/tuvi/model/ten_tieng_viet.dart` `ae4d6cd3b155eecf2258e26a694a45e2ac71fa850ce59fdd51713f289af06f5e`
- `lib/tuvi/model/tuvi_chart.dart` `6d9364517722fca7a6838a16d1ac0240bf0e5309ef0d43068f2f043e319bb517`
- `lib/tuvi/model/tuvi_input.dart` `be249801cbb4228096abf93ba0a5f385b8bf0d231dff051d30d513eed3d054b9`
- `lib/tuvi/xuat_file/xuat_bai_luan.dart` `9b787e402abf9215c446fedd5af5b44799a322f667095fe6e3c943616efa5bcb`
- `pubspec.yaml` `bf5ca2f549297c695020cb3591538ce4f25bd81d02c1d73f8095cae934dce258`
- `pubspec.lock` `281fedd0e1ca504d3732870644205de69ce4e9293dcd322be171e8ee564d04c0`
- `analysis_options.yaml` `3c1d3a31c6e127bc372b40c6c19ea4766eed3a024880ea551a55c2dd2efbd9ce`
- `/opt/muse/skills/custom-connector-setup/bin/dynamic_credentials.py` `14126d1b7b3879ed52f622a1c291b85d270b3919628a7e427264884cdd487a46`
- `~/workspace/custom-connectors/custom.inceptionlabs/bin/test_api.py` `44f0d5d728ca95669fcca55443b71da812023e26b00c9ac5395c15b3ac99a412`
- `~/workspace/custom-connectors/custom.inceptionlabs/CONNECTOR.md` `ad7b79d425913f098d61e731ffcfbb8a46d2769d12ba43bcbdbb97e1969246e6`
- `~/workspace/custom-connectors/custom.inceptionlabs/connector.yaml` `375e2092cfbbe16b4e21143b1a9be9f1d45a6e4ede55a50aa05dd2aa9827e7fe`

- Kiểm offline 17/12/2026: test A′ 46/46 đạt (gồm test gói
  prompt độ dài + repair sàn cụ thể), probe harness vòng 2
  offline đạt (loại trừ 62 ngày/hash khớp, Q/S2 khớp bộ
  sinh, bound R1/R2 + sửa 1 tháng R3/R4 vừa cả 7 lá, quét
  payload sạch, probe cầu nối không provider đạt), analyze
  3 file code/test/harness không lỗi. Không gọi provider,
  không commit/build/push trong nhiệm vụ đăng ký này.

## Hồ sơ kiểm

- Người viết sửa một biến/harness/đăng ký: đội nội bộ phiên
  Tinh Quẻ (nội bộ, không độc lập). Phản biện + audit độc
  lập: chờ kiểm đúng mã băm trên trước mọi lượt gọi; còn
  chặn thì sửa + đăng ký lại.
- Điểm chưa chắc: (a) prompt dài hơn làm ước vào mỗi
  request tăng khoảng 140 token so vòng 1 — probe bound Q
  vẫn vừa nhưng biên sửa mục hẹp hơn, request gộp nhiều mục
  hỏng vẫn có thể ăn sổ như vòng 1 nếu R1/R2 lại hỏng hàng
  loạt; (b) số câu tối thiểu + tự đếm chữ là chỉ thị prompt,
  model có thể vẫn đếm sai — validator giữ nguyên là lưới
  cuối; (c) các điểm chưa chắc còn lại như đăng ký vòng 1
  (ước tokenizer, ý chính cắt 40 chữ, validator cơ học,
  lưu provider, chốt panel, cờ lệch độ dài toàn bài).
