# Hồ sơ file ảnh bộ Waite–Smith 1910 (id `rws_1910`)

> Ngày lập: 12/12/2026. Cập nhật đối chiếu mắt: 12/12/2026 (lượt làn hồ sơ + thiết kế).
> Căn cứ: `ke-hoach-giai-quyet-ban-quyen.md` §7.
> Đây là hồ sơ mô tả + mã băm file local + kết quả đối chiếu ảnh, không chứa ảnh,
> không phải tư vấn pháp lý.

## Kết luận đối chiếu 12/12/2026

- **78/78 lá khớp** bản quét Wikimedia Commons thể loại
  "Rider-Waite-Smith tarot deck (TaionWC)": cùng bố cục, cùng màu, cùng viền/chữ/
  chữ ký; khác biệt duy nhất quan sát được là file local 480 × 822 được cắt sát mép
  hơn một chút và nén webp, nên không trùng từng điểm ảnh với bản quét gốc.
  **Lệch: 0 lá. Chưa rõ: 0 lá.** Không lá nào phải thay file.
- **Mặt lưng đã xác minh nguồn:** `back.webp` (kẻ caro chéo đỏ–xanh lục trên nền kem)
  khớp file Commons "Tarot nouveau - Grimaud - 1898 - Back side.jpg" (1.498 × 2.640,
  giấy phép ghi trên Commons: Public domain) — đúng như manifest khai
  "Tarot nouveau Grimaud 1898". URL:
  https://commons.wikimedia.org/wiki/File:Tarot_nouveau_-_Grimaud_-_1898_-_Back_side.jpg
- Bằng chứng định lượng + đối chiếu mắt: mục "Phương pháp" dưới đây; số đo từng lá
  trong bảng 79 dòng.

## Tên bộ và định danh

- Tên hiển thị: **Waite–Smith 1910**. Manifest trên đĩa ngày 12/12/2026 (lượt cập nhật
  này) đã ghi `ten` "Waite–Smith 1910" — việc đổi chuỗi hiển thị đã xong ở lượt khác,
  không còn là việc mở như bản hồ sơ đầu ngày.
- Định danh kỹ thuật giữ nguyên: id `rws_1910`, thư mục `assets/tarot/decks/rws_1910/`,
  để không vỡ lựa chọn bộ đã lưu và lịch sử rút bài của người dùng.
- Lịch sử rút bài cũ đã lưu tên bộ tại thời điểm rút ("Rider–Waite 1910") là **dữ kiện
  lịch sử đúng tại thời điểm đó**, không sửa dữ liệu lịch sử; lượt rút mới sau khi đổi tên
  sẽ hiện tên mới. Thấy tên cũ trong lịch sử không phải là sót đổi tên.
- Tên "Rider-Waite" là nhãn hiệu của U.S. Games Systems; app dùng tên Waite–Smith 1910
  và không liên kết với U.S. Games Systems (ghi chú pháp lý, xem kế hoạch §1–§2, §5).

## Nguồn đối chiếu chuẩn (kiểm chứng trực tiếp 12/12/2026 qua Commons API)

- Thể loại **"Rider-Waite-Smith tarot deck (TaionWC)"** — đúng **78 file**:
  https://commons.wikimedia.org/wiki/Category:Rider-Waite-Smith_tarot_deck_(TaionWC)
- Thể loại cha **"Rider-Waite tarot deck"** (ghi chú bộ gốc public domain ở Mỹ và Anh,
  một số bản tô màu lại có thể còn bản quyền):
  https://commons.wikimedia.org/wiki/Category:Rider-Waite_tarot_deck
- Metadata cả 78 file (đọc qua `imageinfo`/`extmetadata` của Commons API ngày
  12/12/2026, đồng nhất 78/78): giấy phép **Public domain**, tác giả Pamela Colman Smith,
  ngày gốc **1910**, nguồn ghi `http://muzendo.jp/blog/`, kích thước gốc khoảng
  1.090–1.144 × 1.919–1.920 px. URL từng file ghi trong bảng dưới đây.
- Mặt lưng: file Grimaud 1898 ở trên, metadata Commons ghi Public domain,
  kích thước gốc 1.498 × 2.640 px.
- Quan hệ giữa bộ JPG TaionWC và bộ PNG `RWS Tarot 1910 - NN Tên lá.png` trên thể loại
  cha vẫn **[CHƯA XÁC MINH]** và không cần cho kết luận này, vì file local đã khớp trực
  tiếp bộ JPG TaionWC.

## Phương pháp đối chiếu (làm thật ngày 12/12/2026)

1. Tải bản thu nhỏ 500 px của đủ 78 file Commons trong thể loại TaionWC + file mặt lưng
   Grimaud 1898 qua Commons API (chỉ tải về thư mục tạm để so, không đưa vào repo).
2. **Hash tri giác (dHash 256 bit)** từng lá local và so với **cả 78** file Commons:
   cả 78 lá local đều có lá Commons gần nhất đúng là lá tương ứng theo tên/id, khoảng
   cách 0–24/256 bit, trong khi lá gần thứ hai cách ít nhất 78/256 bit — không có lá
   nào bị tráo vị trí hay trùng lặp.
3. **Sai khác màu trung bình** (trung bình 3 kênh RGB, thang 0–255) giữa local và
   Commons tương ứng: tối đa 4,73 (lá Ma Quỷ), còn lại đều ≤ 3,33 — cùng tông màu bản
   quét 1910, không phải bản tô màu lại rực hơn của U.S. Games Systems 1971.
4. **Sai khác điểm ảnh trung bình sau căn chỉnh** (MAD, thang 0–255; thu cả hai về
   120 × 205, dò tỉ lệ 0,95–1,03 và dịch khung nhỏ để bù phần cắt mép): 2,84–9,31,
   trung bình 4,77 cho 78 lá; mặt lưng 5,96. Mức này tương ứng khác biệt do cắt mép +
   resize + nén webp/JPEG, không phải khác tranh.
5. **Đối chiếu mắt:** dựng 4 bảng ảnh cặp (local | Commons) cho đủ 78 lá, xem trực tiếp
   từng cặp; 6 cặp có sai khác điểm ảnh chưa căn chỉnh cao nhất (Người Ngốc, Ma Quỷ,
   Bánh Xe Số Phận, Kẻ Kiểm Hãn, Kẻ Treo, Đồng Tiền Nữ Hoàng) xem thêm ở cỡ lớn hơn.
   Cả 78 cặp cùng bố cục/màu/viền/chữ; mặt lưng xem cạnh bản Commons cũng trùng họa
   tiết caro.

### Giới hạn phương pháp

- Đối chiếu chứng minh file local **cùng tranh, cùng bản tô màu** với bản quét Commons
  TaionWC; không chứng minh chuỗi sở hữu vật lý của bản quét gốc ngoài metadata Commons
  (nguồn `muzendo.jp/blog`, ngày 1910) và không thay thế tư vấn pháp lý về từng nước.
- Số đo tính trên bản thu nhỏ 500 px của Commons và file local 480 × 822; chi tiết rất
  nhỏ dưới độ phân giải này không được kiểm. SHA-256 trong bảng là của file local,
  không so trực tiếp được với file Commons khác kích thước/định dạng.
- Nếu sau này thay bất kỳ file local nào: tính lại SHA-256, đối chiếu lại lá đó và cập
  nhật dòng tương ứng trong bảng này.

## Bảng 79 file local (78 lá + mặt lưng) và kết quả đối chiếu

Cột số đo: dHash = khoảng cách hash tri giác tới file Commons tương ứng (/256 bit,
càng nhỏ càng giống); MAD căn chỉnh và lệch màu trung bình theo thang 0–255
(càng nhỏ càng giống).

| id | Tên lá (theo manifest) | File local | SHA-256 (local, 12/12/2026) | File Commons đối chiếu | dHash | MAD căn chỉnh | Lệch màu TB | Kết quả |
|---|---|---|---|---|---:|---:|---:|---|
| 0 | Người Ngốc | `cards/00_the_fool.webp` | `bfa0772b03ec132d36a48d4088e2c1bb7ea1dc6cb7057dfc23d7c2209f7622ac` | [RWS Tarot 00 Fool.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_00_Fool.jpg) | 15 | 6.76 | 2.90 | **Khớp** |
| 1 | Nhà Ảo Ranh | `cards/01_the_magician.webp` | `fc385ad5284d5c62227512afba79af4d6173113e4640fa8513c5ab00e11e3a8e` | [RWS Tarot 01 Magician.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_01_Magician.jpg) | 8 | 3.42 | 1.73 | **Khớp** |
| 2 | Nữ Thần Tốc Cao | `cards/02_the_high_priestess.webp` | `9c930eb7b647ee7d5a8986d52e7ad5162796220c297329e92faa3b4f5aefb1d9` | [RWS Tarot 02 High Priestess.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_02_High_Priestess.jpg) | 3 | 5.28 | 1.40 | **Khớp** |
| 3 | Hoàng Hậu | `cards/03_the_empress.webp` | `340b671fefda22f68e70a68f6ab0e01b9da893011694a965d17fcf2b6ed85337` | [RWS Tarot 03 Empress.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_03_Empress.jpg) | 6 | 9.31 | 2.03 | **Khớp** |
| 4 | Hoàng Đế | `cards/04_the_emperor.webp` | `45934d3c249b27113b1d396d96a6e909bd2f97b1313d8ef749b8f81fcec428b9` | [RWS Tarot 04 Emperor.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_04_Emperor.jpg) | 3 | 5.26 | 1.20 | **Khớp** |
| 5 | Giáo Sư | `cards/05_the_hierophant.webp` | `4a6b729d134a275dcf0390b75eed47c9c08e52e0f8a37c5486ec2f25db0f5f40` | [RWS Tarot 05 Hierophant.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_05_Hierophant.jpg) | 2 | 4.70 | 2.23 | **Khớp** |
| 6 | Tình Nhân | `cards/06_the_lovers.webp` | `def90242831abc926a45eab6993079def1b94034eb09e3b56349662697b3e3aa` | [RWS Tarot 06 Lovers.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_06_Lovers.jpg) | 3 | 7.48 | 1.27 | **Khớp** |
| 7 | Xe Xa | `cards/07_the_chariot.webp` | `808199634339bc00560fae9c6bb115e1f0c9b0c78a1ce0b046a930767bdc5630` | [RWS Tarot 07 Chariot.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_07_Chariot.jpg) | 4 | 7.66 | 2.23 | **Khớp** |
| 8 | Sức Mạnh | `cards/08_strength.webp` | `fc6d1086acfc65128a6c94fb93225167a998f2cbaaa2505db52af9d6354de67b` | [RWS Tarot 08 Strength.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_08_Strength.jpg) | 6 | 3.76 | 1.47 | **Khớp** |
| 9 | Ẩn Sĩ | `cards/09_the_hermit.webp` | `07af65a590e2851cafa83c161a546454277e939afb8d41732cb6a46ea37accd0` | [RWS Tarot 09 Hermit.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_09_Hermit.jpg) | 6 | 6.17 | 1.30 | **Khớp** |
| 10 | Bánh Xe Xa Số | `cards/10_wheel_of_fortune.webp` | `a7d8d878804f14c8539c85f9b3a9d012c0e23fe9f82c25051719329205d5482a` | [RWS Tarot 10 Wheel of Fortune.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_10_Wheel_of_Fortune.jpg) | 4 | 6.28 | 2.40 | **Khớp** |
| 11 | Công Lý | `cards/11_justice.webp` | `81fa0d6302748aeb702d9fe487fc77cdfa9b7a51f4a864c17ed3a6f14273fc88` | [RWS Tarot 11 Justice.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_11_Justice.jpg) | 7 | 4.50 | 2.27 | **Khớp** |
| 12 | Kẻ Treo | `cards/12_the_hanged_man.webp` | `6387a4b0fcc8feb266a75a680ac536711a1ec9343677d27a917f0818e1b2270e` | [RWS Tarot 12 Hanged Man.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_12_Hanged_Man.jpg) | 4 | 3.19 | 2.83 | **Khớp** |
| 13 | Tử Thần | `cards/13_death.webp` | `ccff06443ebed29d7c184fc2160ede494c4e25b455eeee5527f6fe2512e2cf5f` | [RWS Tarot 13 Death.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_13_Death.jpg) | 6 | 7.33 | 2.33 | **Khớp** |
| 14 | Kẻ Kiểm Hãn | `cards/14_temperance.webp` | `9716a21cb50d432e53ba666e5f43e78189e47bbb627965bff023c51932a5e5a4` | [RWS Tarot 14 Temperance.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_14_Temperance.jpg) | 9 | 4.10 | 2.93 | **Khớp** |
| 15 | Ma Quỷ | `cards/15_the_devil.webp` | `e4ec0a1c0255b2a212cbef5775a219b402f23e2d56cc13019bf3f5529e2f3bce` | [RWS Tarot 15 Devil.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_15_Devil.jpg) | 24 | 3.98 | 4.73 | **Khớp** |
| 16 | Tháp | `cards/16_the_tower.webp` | `f0ae8fac9451e8de1bedf7c6ea674b3920147d41dd80ef90dfcf6062d11c4abf` | [RWS Tarot 16 Tower.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_16_Tower.jpg) | 7 | 4.57 | 2.40 | **Khớp** |
| 17 | Sao | `cards/17_the_star.webp` | `ae299469ceccba40f0bfcde29bfda912f984c5404ab88de2cac7726bc6e2bc67` | [RWS Tarot 17 Star.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_17_Star.jpg) | 3 | 4.07 | 1.63 | **Khớp** |
| 18 | Trăng | `cards/18_the_moon.webp` | `a3370461ef589a37b1ad8393dc7a5128a100448d554685fafa0abbceea08c8aa` | [RWS Tarot 18 Moon.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_18_Moon.jpg) | 11 | 7.17 | 2.23 | **Khớp** |
| 19 | Mặt Trời | `cards/19_the_sun.webp` | `ebbf1a17ad833705a1c9a51128037b25fef0249580a8b550a5c1536b2cf9fcb4` | [RWS Tarot 19 Sun.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_19_Sun.jpg) | 5 | 4.95 | 2.10 | **Khớp** |
| 20 | Tòa Xét | `cards/20_judgement.webp` | `d2d43d345e7979e08e44b501c9a7010da5838f117ecdc4f8ffef3ce349641130` | [RWS Tarot 20 Judgement.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_20_Judgement.jpg) | 2 | 4.81 | 2.03 | **Khớp** |
| 21 | Thế Giới | `cards/21_the_world.webp` | `62cc478759e42b5e8960ebea1e6277716e61f4ffae3659442733167c34390773` | [RWS Tarot 21 World.jpg](https://commons.wikimedia.org/wiki/File:RWS_Tarot_21_World.jpg) | 6 | 5.87 | 2.20 | **Khớp** |
| 22 | Gậy Át | `cards/22_wands_ace.webp` | `61c3f48151c9e428f3b5a306ba0029124f7efdc182d3bf278d21d71e822b15ff` | [Wands01.jpg](https://commons.wikimedia.org/wiki/File:Wands01.jpg) | 8 | 2.84 | 1.63 | **Khớp** |
| 23 | Gậy Hai | `cards/23_wands_hai.webp` | `84459f70ed652b90daad7ca4ebf327c06e5d001a2da240644543367ff2123e7e` | [Wands02.jpg](https://commons.wikimedia.org/wiki/File:Wands02.jpg) | 3 | 3.34 | 1.43 | **Khớp** |
| 24 | Gậy Ba | `cards/24_wands_ba.webp` | `994090efe4fb784dccfe192a9bcf9b5c10f87fcd68baa7fe955fa4f1765e8511` | [Wands03.jpg](https://commons.wikimedia.org/wiki/File:Wands03.jpg) | 5 | 3.97 | 2.33 | **Khớp** |
| 25 | Gậy Bốn | `cards/25_wands_bon.webp` | `2ea904862c62dc1752911f7aef9c189bdab83103bd50971ee952afeb62fe2093` | [Wands04.jpg](https://commons.wikimedia.org/wiki/File:Wands04.jpg) | 4 | 3.16 | 1.83 | **Khớp** |
| 26 | Gậy Năm | `cards/26_wands_nam.webp` | `bdbad564027055b05e5d7dcbacabd796d381300a03ae46ef5e9f8dc99c9cfc1e` | [Wands05.jpg](https://commons.wikimedia.org/wiki/File:Wands05.jpg) | 3 | 3.06 | 2.27 | **Khớp** |
| 27 | Gậy Sáu | `cards/27_wands_sau.webp` | `a81e4ae5bafcc001f93cc9a6a06c30ba880e256050de43a04916b39757be1a0b` | [Wands06.jpg](https://commons.wikimedia.org/wiki/File:Wands06.jpg) | 6 | 4.36 | 1.27 | **Khớp** |
| 28 | Gậy Bảy | `cards/28_wands_bay.webp` | `60121154f364fdddd62dc5050822c3d4f82e6e065ee032d0bb1770cf8a83082f` | [Wands07.jpg](https://commons.wikimedia.org/wiki/File:Wands07.jpg) | 6 | 3.66 | 1.97 | **Khớp** |
| 29 | Gậy Tám | `cards/29_wands_tam.webp` | `2734f6ca962b4868f1d0910aab041810011acb08d8032232dac4f801a212dea8` | [Wands08.jpg](https://commons.wikimedia.org/wiki/File:Wands08.jpg) | 11 | 3.72 | 1.67 | **Khớp** |
| 30 | Gậy Chín | `cards/30_wands_chin.webp` | `3af0ceeb9581dcef410a509c0312815b4fd9899d79d49885c2d87d24c3050c48` | [Wands09.jpg](https://commons.wikimedia.org/wiki/File:Wands09.jpg) | 1 | 3.80 | 1.80 | **Khớp** |
| 31 | Gậy Mười | `cards/31_wands_muoi.webp` | `d71601f6358006c73c9a4e3652e29a45a21da545fbb307db02064990a88ab998` | [Wands10.jpg](https://commons.wikimedia.org/wiki/File:Wands10.jpg) | 9 | 4.30 | 2.80 | **Khớp** |
| 32 | Gậy Bà | `cards/32_wands_ba.webp` | `fe465242e9deb172f597cacaee8ecd1faa481a161316a92e796ceb0ee5e14dae` | [Wands11.jpg](https://commons.wikimedia.org/wiki/File:Wands11.jpg) | 5 | 4.30 | 1.80 | **Khớp** |
| 33 | Gậy Hiệp Sĩ | `cards/33_wands_hiep_si.webp` | `0851f7438a6183b19f3f7dd7df7da0e71aedb6c0a03c98b37d06b667434c21c4` | [Wands12.jpg](https://commons.wikimedia.org/wiki/File:Wands12.jpg) | 7 | 4.27 | 1.50 | **Khớp** |
| 34 | Gậy Nữ Hoàng | `cards/34_wands_nu_hoang.webp` | `d390493d7c9fed00650b74a15c39beef6cb9da2c9722548a3e46c2c78c36e58a` | [Wands13.jpg](https://commons.wikimedia.org/wiki/File:Wands13.jpg) | 6 | 5.66 | 1.63 | **Khớp** |
| 35 | Gậy Vua | `cards/35_wands_vua.webp` | `2988fb3dcf25c4da0a7cdf2f90efa9817610d627d8570988e50158f4b3a4b6b6` | [Wands14.jpg](https://commons.wikimedia.org/wiki/File:Wands14.jpg) | 9 | 5.65 | 2.57 | **Khớp** |
| 36 | Chén Át | `cards/36_cups_ace.webp` | `5bcec5289dbb5115722189d37d7c634199e0b796a7afb395a9a8b1dbaae7a82a` | [Cups01.jpg](https://commons.wikimedia.org/wiki/File:Cups01.jpg) | 6 | 4.57 | 1.87 | **Khớp** |
| 37 | Chén Hai | `cards/37_cups_hai.webp` | `a392286df52fe8a31bceda412772e95613bdb5873e2d57d6b440a9ccb79a73fd` | [Cups02.jpg](https://commons.wikimedia.org/wiki/File:Cups02.jpg) | 3 | 4.85 | 2.23 | **Khớp** |
| 38 | Chén Ba | `cards/38_cups_ba.webp` | `e861c45e53af12ed631c6db31078079927d6cbd0c9b122b717883fffc233d2fc` | [Cups03.jpg](https://commons.wikimedia.org/wiki/File:Cups03.jpg) | 5 | 4.77 | 1.47 | **Khớp** |
| 39 | Chén Bốn | `cards/39_cups_bon.webp` | `2f4320ff0737cd10be18a58d034c0d18d84a3758d423678e9258f067a80bcb06` | [Cups04.jpg](https://commons.wikimedia.org/wiki/File:Cups04.jpg) | 10 | 4.46 | 1.47 | **Khớp** |
| 40 | Chén Năm | `cards/40_cups_nam.webp` | `731b1618520e5ece2d4b1ab5760c0ca9ea12d99f54a6525502f3fd0624d1d177` | [Cups05.jpg](https://commons.wikimedia.org/wiki/File:Cups05.jpg) | 9 | 3.50 | 1.03 | **Khớp** |
| 41 | Chén Sáu | `cards/41_cups_sau.webp` | `e8f0ee48a833a14ee3e5a07ef651daca5b404fe3f12eff3f0eda8cf530538aad` | [Cups06.jpg](https://commons.wikimedia.org/wiki/File:Cups06.jpg) | 4 | 4.64 | 1.97 | **Khớp** |
| 42 | Chén Bảy | `cards/42_cups_bay.webp` | `1d8045732e0c0bfb91879480bffca25e3a77a9b400f4b4194e12a4457644d400` | [Cups07.jpg](https://commons.wikimedia.org/wiki/File:Cups07.jpg) | 12 | 5.29 | 2.87 | **Khớp** |
| 43 | Chén Tám | `cards/43_cups_tam.webp` | `940352feb1fa2c5ae05c9797832b2dbac0bff46f61e608fa972cb1806179563d` | [Cups08.jpg](https://commons.wikimedia.org/wiki/File:Cups08.jpg) | 12 | 3.30 | 1.70 | **Khớp** |
| 44 | Chén Chín | `cards/44_cups_chin.webp` | `65676a6c83ab7c31d519f77bcdd954f9818f6ab835b03fe37b787ab6bcf397be` | [Cups09.jpg](https://commons.wikimedia.org/wiki/File:Cups09.jpg) | 8 | 4.40 | 2.10 | **Khớp** |
| 45 | Chén Mười | `cards/45_cups_muoi.webp` | `2788fde6f190832701102aceb305982837c82353797e7add52330419e7d49d77` | [Cups10.jpg](https://commons.wikimedia.org/wiki/File:Cups10.jpg) | 11 | 4.74 | 1.87 | **Khớp** |
| 46 | Chén Bà | `cards/46_cups_ba.webp` | `e39d506ad5329a03732b8075e091381127b446cccebdc3a874203ebd9dcc41a9` | [Cups11.jpg](https://commons.wikimedia.org/wiki/File:Cups11.jpg) | 9 | 3.62 | 1.23 | **Khớp** |
| 47 | Chén Hiệp Sĩ | `cards/47_cups_hiep_si.webp` | `233bd1d0206b27d442a50860b31ea53cfb5c6f9e3d96db357c8bbd9bfb0e84e3` | [Cups12.jpg](https://commons.wikimedia.org/wiki/File:Cups12.jpg) | 10 | 4.43 | 1.73 | **Khớp** |
| 48 | Chén Nữ Hoàng | `cards/48_cups_nu_hoang.webp` | `bccaa0c257ee930ffdf6ae24ab5f41aec6f1c9828e24f7efd9ba3f16b2f508e3` | [Cups13.jpg](https://commons.wikimedia.org/wiki/File:Cups13.jpg) | 5 | 4.46 | 2.30 | **Khớp** |
| 49 | Chén Vua | `cards/49_cups_vua.webp` | `2432ae240ddb6ef98e0111cfa7c103520a0bab7f63029d432a5a491efaeb5f17` | [Cups14.jpg](https://commons.wikimedia.org/wiki/File:Cups14.jpg) | 3 | 5.73 | 1.20 | **Khớp** |
| 50 | Kiếm Át | `cards/50_swords_ace.webp` | `d92e812c768fdb934d571981274e9a73242420f5508b75108c16bcdfccb80580` | [Swords01.jpg](https://commons.wikimedia.org/wiki/File:Swords01.jpg) | 7 | 4.11 | 1.13 | **Khớp** |
| 51 | Kiếm Hai | `cards/51_swords_hai.webp` | `dac739c3f21f8edc7c3ebce3c1d40d0c5263c27df6aa5004980f11dd1906a5aa` | [Swords02.jpg](https://commons.wikimedia.org/wiki/File:Swords02.jpg) | 6 | 5.41 | 1.00 | **Khớp** |
| 52 | Kiếm Ba | `cards/52_swords_ba.webp` | `d14343e4cd71c94845d18c4ff4ecf51f7e21ef9f16ae7f7bd23146ebf05c09b2` | [Swords03.jpg](https://commons.wikimedia.org/wiki/File:Swords03.jpg) | 6 | 3.62 | 2.30 | **Khớp** |
| 53 | Kiếm Bốn | `cards/53_swords_bon.webp` | `c73816b92f37098c862259a7792cef1a6b94074a0297f98d778a267ba9a06a08` | [Swords04.jpg](https://commons.wikimedia.org/wiki/File:Swords04.jpg) | 4 | 5.39 | 1.67 | **Khớp** |
| 54 | Kiếm Năm | `cards/54_swords_nam.webp` | `d765969f0da93cbbd441cfcd94ca80cdca544b4a9e302aa2f959cabbf5d78fb2` | [Swords05.jpg](https://commons.wikimedia.org/wiki/File:Swords05.jpg) | 6 | 4.58 | 2.03 | **Khớp** |
| 55 | Kiếm Sáu | `cards/55_swords_sau.webp` | `b07f08d0145c36a9b80d5f7574150f0e526cb7b38814b1637c7ce4bff7eaef2a` | [Swords06.jpg](https://commons.wikimedia.org/wiki/File:Swords06.jpg) | 0 | 5.45 | 1.53 | **Khớp** |
| 56 | Kiếm Bảy | `cards/56_swords_bay.webp` | `35504a6ae66ea423a0675ad92debd84628b53dd41cb3146d5e181f8239152d90` | [Swords07.jpg](https://commons.wikimedia.org/wiki/File:Swords07.jpg) | 6 | 3.68 | 1.70 | **Khớp** |
| 57 | Kiếm Tám | `cards/57_swords_tam.webp` | `b929541aecefd6ba933e09c1c57576063e5b8334b74e7235fd2cce218931ef65` | [Swords08.jpg](https://commons.wikimedia.org/wiki/File:Swords08.jpg) | 6 | 4.09 | 1.70 | **Khớp** |
| 58 | Kiếm Chín | `cards/58_swords_chin.webp` | `fd4d2274e8399a612bec8063e47faa996be12610d6011b4915085fbf365b5936` | [Swords09.jpg](https://commons.wikimedia.org/wiki/File:Swords09.jpg) | 10 | 4.38 | 2.27 | **Khớp** |
| 59 | Kiếm Mười | `cards/59_swords_muoi.webp` | `7f921044e3bcc45afbce233dd8bf9443e62d87a64d6f03d451d02da0030f0b8f` | [Swords10.jpg](https://commons.wikimedia.org/wiki/File:Swords10.jpg) | 12 | 4.86 | 3.07 | **Khớp** |
| 60 | Kiếm Bà | `cards/60_swords_ba.webp` | `b6f98180fad9304714978e6f18519b474205eac2cbf0081f12a3ec6c2237511d` | [Swords11.jpg](https://commons.wikimedia.org/wiki/File:Swords11.jpg) | 8 | 2.99 | 2.03 | **Khớp** |
| 61 | Kiếm Hiệp Sĩ | `cards/61_swords_hiep_si.webp` | `833ad897638be52620cab0107d3a38a049be21651d31690772f8f3e344a10596` | [Swords12.jpg](https://commons.wikimedia.org/wiki/File:Swords12.jpg) | 2 | 5.51 | 1.90 | **Khớp** |
| 62 | Kiếm Nữ Hoàng | `cards/62_swords_nu_hoang.webp` | `b0996ef759494b3398b48a57a72306ebc1a65b2f4d008f070d815e6a295760bf` | [Swords13.jpg](https://commons.wikimedia.org/wiki/File:Swords13.jpg) | 4 | 5.67 | 2.63 | **Khớp** |
| 63 | Kiếm Vua | `cards/63_swords_vua.webp` | `0dd3936cc1c7869883635d6cd27c75a425fd7e385664cc133d7f605afdf55efc` | [Swords14.jpg](https://commons.wikimedia.org/wiki/File:Swords14.jpg) | 2 | 5.09 | 1.33 | **Khớp** |
| 64 | Đồng Tiền Át | `cards/64_pentacles_ace.webp` | `3601fd54b4b6ee94dcdc3668923124eda28ac24abd3ee64d86a0cb66e23dc8ce` | [Pents01.jpg](https://commons.wikimedia.org/wiki/File:Pents01.jpg) | 9 | 4.40 | 1.63 | **Khớp** |
| 65 | Đồng Tiền Hai | `cards/65_pentacles_hai.webp` | `2de02de6aae0fe34d734c4e862f1c48402f465bc3aa7ffd31cf8aa34a5b3be54` | [Pents02.jpg](https://commons.wikimedia.org/wiki/File:Pents02.jpg) | 11 | 3.87 | 1.37 | **Khớp** |
| 66 | Đồng Tiền Ba | `cards/66_pentacles_ba.webp` | `e2b320f20a0b8ba4493b284d89640174234cbb9ad83df63cbc0292b9e5206859` | [Pents03.jpg](https://commons.wikimedia.org/wiki/File:Pents03.jpg) | 7 | 6.16 | 2.17 | **Khớp** |
| 67 | Đồng Tiền Bốn | `cards/67_pentacles_bon.webp` | `73ebba4b37e8c6f2bb554f54c367ce96313fe39c014609b2d8fb462b3b6db2aa` | [Pents04.jpg](https://commons.wikimedia.org/wiki/File:Pents04.jpg) | 4 | 3.33 | 1.47 | **Khớp** |
| 68 | Đồng Tiền Năm | `cards/68_pentacles_nam.webp` | `483446f818ba7e9c4efafe7a05a21960db9d16c89fb2ef1e9c303314943654f7` | [Pents05.jpg](https://commons.wikimedia.org/wiki/File:Pents05.jpg) | 7 | 6.07 | 2.77 | **Khớp** |
| 69 | Đồng Tiền Sáu | `cards/69_pentacles_sau.webp` | `c0b34575b96f1ec28dfa6f566b1dbd8702d29f5deb0e56b3dd44ddc434cdcf94` | [Pents06.jpg](https://commons.wikimedia.org/wiki/File:Pents06.jpg) | 4 | 4.46 | 1.93 | **Khớp** |
| 70 | Đồng Tiền Bảy | `cards/70_pentacles_bay.webp` | `58603ee432e4f38ffd745c0e9f78a9fb0daca6aafa8772753c2059126fc3303f` | [Pents07.jpg](https://commons.wikimedia.org/wiki/File:Pents07.jpg) | 9 | 3.87 | 1.43 | **Khớp** |
| 71 | Đồng Tiền Tám | `cards/71_pentacles_tam.webp` | `3e2bc6c047bb721f12f9479029a9db341755d34edafa80952691e48eec0dcacb` | [Pents08.jpg](https://commons.wikimedia.org/wiki/File:Pents08.jpg) | 1 | 4.12 | 1.20 | **Khớp** |
| 72 | Đồng Tiền Chín | `cards/72_pentacles_chin.webp` | `14c00112e4b3c531c16b838827134034af62c2f880a86259a687c06c588a9d69` | [Pents09.jpg](https://commons.wikimedia.org/wiki/File:Pents09.jpg) | 5 | 3.56 | 2.40 | **Khớp** |
| 73 | Đồng Tiền Mười | `cards/73_pentacles_muoi.webp` | `a62f80fde7f87eb71da6f5b462effb42356455dd932749674d6b2892ffb0fe80` | [Pents10.jpg](https://commons.wikimedia.org/wiki/File:Pents10.jpg) | 8 | 4.89 | 2.23 | **Khớp** |
| 74 | Đồng Tiền Bà | `cards/74_pentacles_ba.webp` | `dbaba2717bd5995d905c1b30f8f119bca92a13615b6b72d66da59a723d61e418` | [Pents11.jpg](https://commons.wikimedia.org/wiki/File:Pents11.jpg) | 4 | 4.18 | 1.83 | **Khớp** |
| 75 | Đồng Tiền Hiệp Sĩ | `cards/75_pentacles_hiep_si.webp` | `318299565d19e2b9855983e0eddcc17f8961e22e2c42a540dde298755cbc3a4b` | [Pents12.jpg](https://commons.wikimedia.org/wiki/File:Pents12.jpg) | 4 | 5.61 | 1.77 | **Khớp** |
| 76 | Đồng Tiền Nữ Hoàng | `cards/76_pentacles_nu_hoang.webp` | `743ee7a0ade2c8d002ef7fb0bd02874bab7eff9ae6553b9fbfa7b89b43f85114` | [Pents13.jpg](https://commons.wikimedia.org/wiki/File:Pents13.jpg) | 5 | 6.50 | 3.33 | **Khớp** |
| 77 | Đồng Tiền Vua | `cards/77_pentacles_vua.webp` | `dba7efc2a3f42f3c5c58e5d732c6d6f1bf971d726d265e9ff632a1237501ea7b` | [Pents14.jpg](https://commons.wikimedia.org/wiki/File:Pents14.jpg) | 12 | 6.44 | 3.07 | **Khớp** |
| back | Mặt lưng | `back.webp` | `e76c9ae28b31d159d40cb798c41c86ad26048fe6e66e75ca39dce3e6c6a8f963` | [Tarot nouveau - Grimaud - 1898 - Back side.jpg](https://commons.wikimedia.org/wiki/File:Tarot_nouveau_-_Grimaud_-_1898_-_Back_side.jpg) | — | 5.96 | — | **Khớp — đã xác minh nguồn** |

## Tổng kết

- Số lá đã đối chiếu mắt + số đo với bản quét Commons: **78/78 — khớp 78, lệch 0,
  chưa rõ 0**. Số lá phải thay file: **0**.
- Mặt lưng Grimaud 1898: **đã xác minh nguồn** trên Wikimedia Commons (Public domain),
  khớp họa tiết với `back.webp`.
- Việc còn mở của hồ sơ này: không còn việc đối chiếu; chỉ còn ghi chú quan hệ bộ JPG
  TaionWC ↔ bộ PNG trên thể loại cha là [CHƯA XÁC MINH] nhưng không ảnh hưởng kết luận
  (file local khớp trực tiếp bộ JPG).
