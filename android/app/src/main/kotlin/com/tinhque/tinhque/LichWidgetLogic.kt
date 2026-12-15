package com.tinhque.tinhque

import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

/**
 * Logic thuần của widget tờ lịch bloc: ngày đang xem, nút ‹ › kẹp
 * ±[SO_NGAY_TOI_DA] ngày quanh hôm nay, tự về hôm nay khi sang ngày
 * mới. Không đụng Android để test JVM (LichWidgetLogicTest) chạy
 * được; LichWidget.kt lo phần RemoteViews + SharedPreferences.
 *
 * Ngày dạng chuỗi `yyyy-MM-dd` (giờ địa phương của máy). Mọi phép
 * cộng/trừ ngày làm trên Calendar UTC để không lệch vì đổi giờ mùa
 * (DST) — chuỗi ngày không mang múi giờ.
 */
object LichWidgetLogic {

    /** Nút ‹ › chỉ xem được trong ±30 ngày quanh hôm nay. */
    const val SO_NGAY_TOI_DA = 30

    /** Kích thước widget đang hiển thị, đơn vị dp; 0 = launcher chưa báo. */
    data class KichThuocWidget(val rongDp: Int, val caoDp: Int)

    /**
     * Chọn đúng cặp kích thước hiện tại từ AppWidget options.
     *
     * Bốn số min/max KHÔNG phải "rộng hiện tại = minWidth, cao hiện
     * tại = minHeight". Android/Glance quy ước: dọc màn hình là
     * (minWidth × maxHeight), ngang màn hình là (maxWidth ×
     * minHeight) — minHeight là chiều cao ở hướng ngang, thường
     * thấp hơn nhiều chiều cao thật khi cầm dọc. Bản 2010 đọc
     * minHeight làm chiều cao dọc nên widget kéo cao trên realme
     * vẫn bị coi là dưới 125dp và ẩn mất dải Giờ hoàng đạo
     * (máy thật 13/12/2026).
     *
     * Launcher thiếu số của hướng hiện tại (0) thì rơi thẳng về
     * kích thước khai báo tối thiểu của provider; không mượn số
     * của hướng kia vì đó là kích thước màn hình xoay, rộng/cao
     * hơn thật và làm cỡ chữ/ẩn hiện sai.
     */
    fun kichThuocHienTai(
        minWidth: Int,
        minHeight: Int,
        maxWidth: Int,
        maxHeight: Int,
        ngangManHinh: Boolean,
        rongMacDinh: Int,
        caoMacDinh: Int,
    ): KichThuocWidget {
        val rong = if (ngangManHinh) maxWidth else minWidth
        val cao = if (ngangManHinh) minHeight else maxHeight
        return KichThuocWidget(
            rongDp = rong.takeIf { it > 0 } ?: rongMacDinh,
            caoDp = cao.takeIf { it > 0 } ?: caoMacDinh,
        )
    }

    /**
     * Dải Giờ hoàng đạo chỉ ẩn khi chiều cao THẬT (đúng hướng màn
     * hình) dưới 110dp — khổ ngang cực thấp. Sàn 4×2 thực tế
     * 117dp trên ColorOS vẫn hiện dải giờ (phản biện B1: ngưỡng
     * 118 cũ làm mất dải giờ đúng khổ mặc định thấp). Chưa biết
     * chiều cao (0) thì hiện: layout tự co phần giữa, thà hiện đủ
     * như mẫu còn hơn mất hẳn dải giờ như lỗi 2010.
     */
    fun hienDaiGio(caoDp: Int): Boolean = caoDp == 0 || caoDp >= 110

    // ---- Hướng A (2012): tầng hiển thị, dải tuần, giờ gần nhất ----

    /**
     * Cỡ chữ danh nghĩa (sp) của widget lớn theo khổ thật. Một nguồn
     * duy nhất cho cả ngân sách dọc trong [tangLon] lẫn
     * LichWidget.datCoChuBanLon, tránh hai nơi lệch nhau làm test
     * số học xanh giả. Cỡ vật lý = cỡ danh nghĩa × [heSoPhongChu].
     */
    data class CoChuLon(
        val am: Float,
        val canChi: Float,
        val vienThuoc: Float,
        val suKien: Float,
        val gio: Float,
        val tuan: Float,
    )

    fun coChuLon(rongDp: Int, caoDp: Int): CoChuLon {
        val hep = rongDp in 1 until 300
        val cao = if (caoDp == 0) 190 else caoDp
        return CoChuLon(
            am = when {
                cao < 140 -> if (hep) 13.5f else 15f
                cao < 170 -> if (hep) 15f else 17f
                else -> if (hep) 15f else 19f
            },
            canChi = when {
                cao < 140 -> if (hep) 11.5f else 12.5f
                cao < 170 -> if (hep) 12.5f else 13.5f
                else -> if (hep) 12.5f else 14f
            },
            vienThuoc = if (cao < 140) {
                if (hep) 11.5f else 12.5f
            } else {
                if (hep) 12f else 13f
            },
            suKien = if (cao < 140) {
                if (hep) 11f else 12f
            } else {
                if (hep) 12f else 13f
            },
            gio = if (cao < 140) {
                if (hep) 11f else 12f
            } else {
                if (hep) 11.5f else 12.5f
            },
            // Ô tuần 2 dòng (phản biện B2): chữ nhỏ hơn bản 3 dòng cũ.
            tuan = if (hep) 11f else 12f,
        )
    }

    /** Hệ số cỡ chữ vật lý so với danh nghĩa sau bù phóng chữ. */
    fun heSoPhongChu(fontScale: Float): Float =
        fontScale.coerceAtLeast(0.5f) * buPhongChu(fontScale)

    // ---- MT-01: trần cỡ số ngày theo glyph (thiết kế gộp 1.2–1.3) ----

    /**
     * Bề rộng thiết kế của ngày hai chữ số: 1,28em. Bảng đo font
     * thật 15/12/2026: Noto Serif Bold đóng gói 1,118em, Noto Sans
     * Bold đóng gói 1,144em; cổng đo ảnh máy thật realme 8 Pro kết
     * luận launcher bỏ font đóng gói, fallback sans hệ thống rộng
     * ước lượng 1,10–1,13em (docs/nghien-cuu/mt01-do-fallback/).
     * 1,28em bao phủ fallback + bold tổng hợp, thay biên 8% cũ.
     */
    const val BE_RONG_HAI_CHU_SO_EM = 1.28f

    /** Hộp số ngày widget lớn (dp), nới 72 → 80 ở MT-01. */
    const val HOP_SO_NGAY_LON_DP = 80

    /**
     * Trần cỡ danh nghĩa (sp) của số ngày để bề rộng bảo thủ
     * 1,28em vừa [khaDungDp] trừ 2dp biên mép, ở hệ số phóng chữ
     * vật lý hiện tại. Cỡ vật lý = danh nghĩa × [heSoPhongChu]
     * (= sqrt(fontScale) khi fontScale ≥ 1).
     */
    fun tranCoSoNgay(khaDungDp: Float, fontScale: Float): Float =
        // M1 phản biện 2014: KHÔNG sàn 20sp — khổ cực hẹp/phóng
        // cực đoan sàn cũ vượt khả dụng và cắt lại hai chữ số.
        // Chỉ chặn âm khi khả dụng ≤ biên mép; cỡ nhỏ dần theo
        // đúng công thức, trọn chữ số quan trọng hơn cỡ tối thiểu.
        ((khaDungDp - 2f) / (BE_RONG_HAI_CHU_SO_EM * heSoPhongChu(fontScale)))
            .coerceAtLeast(0f)

    /**
     * Cỡ số ngày widget lớn: bậc theo khổ hiện tại, kẹp trần động
     * hộp 80dp. Phóng 100% trần 60,9sp giữ bậc 60sp; 130% trần
     * 53,4sp trọn hai chữ số thay vì cắt "15" thành "1" (MT-01).
     */
    fun coSoNgayLon(rongDp: Int, caoDp: Int, fontScale: Float): Float {
        val hep = rongDp in 1 until 300
        val thap = caoDp in 1 until 170
        val bac = when {
            caoDp in 1..124 -> 38f
            thap -> 44f
            hep -> 52f
            else -> 60f
        }
        return minOf(
            bac,
            tranCoSoNgay(HOP_SO_NGAY_LON_DP.toFloat(), fontScale),
        )
    }

    /**
     * Cỡ số ngày widget nhỏ: khả dụng = rộng − 64dp (padding gốc
     * 8+8 + padding số ngày 24+24), trần (rộng − 66)/(1,28 × hệ
     * số phóng) theo thiết kế 1.3 sửa công thức B1. Rộng chưa biết
     * (0) lấy sàn provider 110dp.
     */
    fun coSoNgayNho(rongDp: Int, caoDp: Int, fontScale: Float): Float {
        val rong = if (rongDp == 0) 110 else rongDp
        val hep = rong in 1 until 130
        val thap = caoDp in 1 until 130
        val cao = caoDp >= 180
        val bac = if (hep && thap) {
            32f
        } else if (hep || thap) {
            34f
        } else if (cao) {
            56f
        } else {
            48f
        }
        return minOf(bac, tranCoSoNgay((rong - 64).toFloat(), fontScale))
    }

    /** Mô tả TalkBack số ngày + nhãn hoàng/hắc đạo (MT-01 1.5). */
    fun moTaSoNgay(soNgay: String, nhanHoangHac: String): String =
        if (nhanHoangHac.isEmpty()) {
            "Ngày $soNgay"
        } else {
            "Ngày $soNgay, $nhanHoangHac"
        }

    // ---- MT-04: tiêu đề widget lớn không cắt dòng hai ----

    /**
     * Bảng glyph (advance, em) đo fontTools 15/12/2026 trên
     * noto_sans_bold.ttf đóng gói — một nguồn duy nhất cho dự đoán
     * số dòng/cỡ tiêu đề/ngân sách dọc (thiết kế MT-04 mục 3).
     * Launcher ColorOS bỏ font đóng gói dùng fallback sans hệ
     * thống (cổng đo MT-01) nên bề rộng thiết kế nhân biên 1,12.
     */
    private val GLYPH_TIEU_DE: Map<Char, Float> = mapOf(
        ' ' to 0.260f, '.' to 0.285f, '/' to 0.413f, '·' to 0.285f,
        '0' to 0.572f, '1' to 0.572f, '2' to 0.572f, '3' to 0.572f,
        '4' to 0.572f, '5' to 0.572f, '6' to 0.572f, '7' to 0.572f,
        '8' to 0.572f, '9' to 0.572f,
        'B' to 0.672f, 'C' to 0.637f, 'H' to 0.765f, 'N' to 0.813f,
        'S' to 0.551f, 'T' to 0.579f,
        'a' to 0.604f, 'g' to 0.633f, 'h' to 0.657f, 'i' to 0.305f,
        'm' to 0.982f, 'n' to 0.657f, 't' to 0.434f, 'u' to 0.657f,
        'y' to 0.569f,
        'á' to 0.604f, 'ă' to 0.604f, 'ư' to 0.760f, 'ả' to 0.604f,
        'ậ' to 0.604f, 'ủ' to 0.657f, 'ứ' to 0.760f,
    )

    /**
     * Bề rộng thiết kế (em) của một chuỗi tiêu đề: glyph đo thật +
     * letterSpacing 0,02em/ký tự (khai trong layout), nhân biên
     * fallback 1,12. Ký tự ngoài bảng lấy 0,55em bảo thủ. Chuỗi
     * dài nhất "Chủ nhật · Tháng 12 · 2026" = 15,14em khớp bảng
     * đo thiết kế MT-04 mục 3.
     */
    fun emThietKeTieuDe(chuoi: String): Float {
        val glyph = chuoi.sumOf {
            (GLYPH_TIEU_DE[it] ?: 0.55f).toDouble()
        }.toFloat()
        return (glyph + 0.02f * chuoi.length) * 1.12f
    }

    /** Trần cỡ vật lý tiêu đề (dp), duyệt 15/12/2026 (MT-04). */
    const val TRAN_VAT_LY_TIEU_DE_DP = 14f

    /** Sàn cỡ vật lý tiêu đề (dp): phóng lớn chữ không nhỏ dần. */
    const val SAN_VAT_LY_TIEU_DE_DP = 12f

    /**
     * Hệ số chiều cao dòng tiêu đề: hhea font đóng gói 1,362em,
     * lấy 1,40 biên fallback + dấu tiếng Việt chồng tầng. Giữ
     * includeFontPadding mặc định, không lineSpacingMultiplier.
     */
    const val HE_SO_DONG_TIEU_DE = 1.40f

    /**
     * Kết quả thuật toán tiêu đề MT-04: số dòng dự đoán, cỡ danh
     * nghĩa đã gồm mọi trần (tầng điền áp qua bù phóng chữ đúng
     * một lần), chiều cao hàng đầu theo công thức, dạng rút
     * "Th.12/2026" hay không, bề ngang chừa cụm nút phủ.
     */
    data class TieuDeLon(
        val soDong: Int,
        val coDanhNghiaSp: Float,
        val coVatLyDp: Float,
        val caoHangDauDp: Float,
        val dangRut: Boolean,
        val cheNutDp: Int,
        val khaDungDp: Float,
    )

    /**
     * Thuật toán tiêu đề một nguồn (thiết kế MT-04 mục 4B/C):
     * khả dụng = rộng − 20 padding gốc − chừa nút (100dp hôm nay;
     * 172dp ngày khác khổ ≥300 giữ chữ "Hôm nay"; 148dp ngày khác
     * khổ <300 nút ↩ 48dp — nút Hôm nay quay về không còn ép tiêu
     * đề cắt dòng hai như ảnh máy thật 2014). Thứ tự cố định:
     * 1 dòng đầy đủ → ngắt cấu trúc 2 dòng (thứ / tháng-năm) →
     * dòng hai rút. Cỡ danh nghĩa = min(bậc 12/13,5sp theo ngưỡng
     * rộng <300/≥300, trần bề ngang, trần vật lý 14/heSo); chỉ
     * nhận dạng khi cỡ vật lý ≥ sàn 12dp, dạng rút cuối cùng giữ
     * sàn vật lý 12dp. Hàng đầu cao max(34, dòng × 1,40 × vật lý)
     * nên hai dòng tối đa 39,2dp mọi phóng chữ kể cả 200%.
     */
    fun tieuDeLon(
        rongDp: Int,
        fontScale: Float,
        xemNgayKhac: Boolean,
        emDong1: Float,
        emDong2: Float,
        emDong2Rut: Float,
    ): TieuDeLon {
        val rong = if (rongDp == 0) 340 else rongDp
        val heSo = heSoPhongChu(fontScale)
        val cheNut = when {
            !xemNgayKhac -> 100
            rong < 300 -> 148
            else -> 172
        }
        val khaDung = (rong - 20 - cheNut).toFloat()
        val bac = if (rong < 300) 12f else 13.5f
        val tranDanhNghia = TRAN_VAT_LY_TIEU_DE_DP / heSo
        fun coTheoEm(em: Float): Float =
            minOf(bac, khaDung / (em * heSo), tranDanhNghia)
        val emDayDu = emDong1 + emThietKeTieuDe(" · ") + emDong2
        val coMotDong = coTheoEm(emDayDu)
        val coHaiDong = coTheoEm(maxOf(emDong1, emDong2))
        // Nhận dạng đầy đủ khi cỡ vật lý ≥ sàn 12dp VÀ bề rộng
        // dòng còn biên mép 2dp: ca 276dp ngày khác cấu trúc đầy
        // đủ cần 106,6dp sát khả dụng 108dp thì rút cho chắc
        // (bảng thiết kế MT-04), hôm nay khả dụng rộng vẫn giữ
        // cấu trúc đầy đủ ở phóng 100%.
        fun nhanDang(co: Float, em: Float): Boolean =
            co * heSo >= SAN_VAT_LY_TIEU_DE_DP - 0.001f &&
                em * co * heSo <= khaDung - 2f
        val (soDong, co, dangRut) = when {
            nhanDang(coMotDong, emDayDu) ->
                Triple(1, coMotDong, false)
            nhanDang(coHaiDong, maxOf(emDong1, emDong2)) ->
                Triple(2, coHaiDong, false)
            else -> Triple(
                2,
                maxOf(
                    coTheoEm(maxOf(emDong1, emDong2Rut)),
                    minOf(SAN_VAT_LY_TIEU_DE_DP / heSo, tranDanhNghia),
                ),
                true,
            )
        }
        val coVatLy = co * heSo
        return TieuDeLon(
            soDong = soDong,
            coDanhNghiaSp = co,
            coVatLyDp = coVatLy,
            caoHangDauDp = maxOf(
                34f,
                soDong * HE_SO_DONG_TIEU_DE * coVatLy,
            ),
            dangRut = dangRut,
            cheNutDp = cheNut,
            khaDungDp = khaDung,
        )
    }

    /** Chuỗi tiêu đề hiển thị theo dạng đã chọn (ngắt cấu trúc). */
    fun chuTieuDeLon(
        thu: String,
        thangNam: String,
        thangNamRut: String,
        tieuDe: TieuDeLon,
    ): String = when {
        tieuDe.soDong == 1 ->
            listOf(thu, thangNam).filter { it.isNotEmpty() }
                .joinToString(" · ")
        tieuDe.dangRut -> "$thu\n$thangNamRut"
        else -> "$thu\n$thangNam"
    }

    /** TalkBack tiêu đề luôn dạng đầy đủ dù hiển thị rút (MT-04). */
    fun moTaTieuDeLon(thu: String, thang: Int, nam: Int): String =
        "$thu, tháng $thang năm $nam"

    /**
     * Phần phụ nào hiện trên widget lớn theo NGÂN SÁCH DỌC THẬT
     * (phản biện lại B1/B2 15/12/2026), không theo ngưỡng cao tuyệt
     * đối như bản đầu 2012: trừ cố định (padding dọc 10dp + hàng
     * đầu theo công thức MT-04 + dải giờ + dải tuần nếu hiện) khỏi
     * chiều cao thật, rồi chọn tập dòng cột phải vừa phần giữa còn
     * lại, ước số dòng theo bề ngang cột phải và hệ số phóng chữ
     * vật lý. Bất đẳng thức tổng bắt buộc mọi ô ma trận:
     * 10 + hàng đầu + phần giữa + dải giờ (+ dải tuần) ≤ cao thật;
     * thiếu chỗ hy sinh theo thứ tự cứng dòng phụ → dải tuần → cỡ
     * số ngày theo trần dọc → cỡ âm tới sàn 10,5sp, không cắt tiêu
     * đề/âm/nhãn/dải giờ kể cả phóng 200% khổ sàn (MT-04 mục 4A).
     * Ưu tiên giữ: can chi ngày (mang nhãn hoàng/hắc) > viên thuốc
     * > sự kiện > can chi tháng > tiết khí. Nhãn hoàng/hắc đạo
     * LUÔN có chỗ: ở viên thuốc, hoặc gộp dòng can chi, hoặc gộp
     * dòng âm lịch ([nhanGopDongAm]) khi cả hai dòng kia bị hy
     * sinh ở khổ sàn 117–121dp. Dải tuần hiện ở khổ 4×3 thì tiết
     * khí/can chi tháng/sự kiện bị hy sinh trước (phần giữa dưới
     * 105dp, tức khổ 4×3); chỉ khi kéo cao hẳn (4×4) mới xét lại
     * theo ngân sách. Đầu vào em hai dòng tiêu đề do tầng điền
     * tính từ chuỗi thứ/tháng-năm thật bằng [emThietKeTieuDe]
     * (mặc định chuỗi dài nhất chỉ cho test cũ); không đoán chuỗi.
     * [nganSachGiuaDp]/[chieuCaoCotPhaiDp] phơi ra để test số học
     * khóa bất đẳng thức tổng, không chỉ ngưỡng bật/tắt.
     */
    data class TangLon(
        val hienTietKhi: Boolean,
        val hienCanChiThang: Boolean,
        val hienCanChiNgay: Boolean,
        val hienSuKien: Boolean,
        val hienVienThuoc: Boolean,
        val hienDaiTuan: Boolean,
        val amRutGon: Boolean,
        val vienThuocKemThan: Boolean,
        val nhanGopDongAm: Boolean,
        val coAmSp: Float,
        val coCanChiSp: Float,
        val coSuKienSp: Float,
        val nganSachGiuaDp: Float,
        val chieuCaoCotPhaiDp: Float,
        /** Bề ngang cột phải thật = rộng − 115dp (MT-01), không sàn giả. */
        val cotPhaiDp: Float,
        /** Tiêu đề MT-04 đã chọn dạng/cỡ/chiều cao hàng đầu. */
        val tieuDe: TieuDeLon,
        /** Chiều cao dải giờ trong ngân sách (0 khi ẩn khổ cực thấp). */
        val caoDaiGioDp: Float,
        /** Chiều cao dải tuần trong ngân sách (0 khi ẩn). */
        val caoDaiTuanDp: Float,
        /**
         * Cỡ số ngày đã kẹp trần dọc chốt lõi giữa (MT-04): glyph
         * ≈0,75×cỡ vật lý không vượt phần giữa trừ 1dp biên.
         */
        val coSoNgaySp: Float,
    )

    fun tangLon(
        rongDp: Int,
        caoDp: Int,
        fontScale: Float,
        xemNgayKhac: Boolean = false,
        emDong1: Float = emThietKeTieuDe("Chủ nhật"),
        emDong2: Float = emThietKeTieuDe("Tháng 12 · 2026"),
        emDong2Rut: Float = emThietKeTieuDe("Th.12/2026"),
    ): TangLon {
        val cao = if (caoDp == 0) 190 else caoDp
        val rong = if (rongDp == 0) 340 else rongDp
        val heSo = heSoPhongChu(fontScale)
        val co = coChuLon(rong, cao)
        // Bề ngang cột chữ phải: trừ padding ngang 20dp, hộp số
        // dương 80dp (MT-01), kẻ dọc + margin 15dp
        // (widget_lich_lon.xml) = rộng − 115dp. Bỏ coerceAtLeast(80)
        // che số học: khổ cực hẹp cột dưới 80dp phải lộ rõ để ngân
        // sách hy sinh dòng phụ theo thứ tự, không dùng số giả.
        val cotPhaiDp = (rong - 115).toFloat()
        fun dong(chu: Int, sp: Float): Int {
            if (cotPhaiDp <= 0f) return 3
            val beChu = chu * 0.55f * sp * heSo
            return kotlin.math.ceil(beChu / cotPhaiDp).toInt()
                .coerceIn(1, 3)
        }
        fun caoDong(sp: Float, heSoDong: Float = 1.22f): Float =
            sp * heSoDong * heSo

        // Tiêu đề MT-04: dạng/cỡ/hàng đầu từ em chuỗi thật; hàng
        // đầu cao theo công thức thay hằng số 34dp cắt dòng hai.
        var tieuDe = tieuDeLon(
            rong, fontScale, xemNgayKhac, emDong1, emDong2, emDong2Rut,
        )
        // Dải giờ: margin 4 + padding 6 + padding ô 4 + một dòng.
        val caoDaiGio = if (hienDaiGio(cao)) {
            14f + caoDong(co.gio)
        } else {
            0f
        }
        // Dải tuần 4×3: ngưỡng 185dp (N1) + ô tuần đủ rộng cho
        // dòng "14/25" ở phóng chữ hiện tại, không thì ẩn hẳn thay
        // vì cắt chữ ô tuần. Thứ tự suy giảm MT-04: dải tuần hy
        // sinh trước lõi giữa — phần giữa còn lại sau hàng đầu +
        // dải giờ + dải tuần mà dưới lõi âm/nhãn sàn 10,5sp hai
        // dòng thì tắt dải tuần, không cắt lõi.
        val oTuanDp = (rong - 20) / 7f
        var hienDaiTuan = cao >= 185 && rong >= 260 &&
            fontScale <= 1.3f &&
            oTuanDp >= 5 * 0.58f * co.tuan * heSo
        var caoTuan = if (hienDaiTuan) {
            12f + 2 * caoDong(co.tuan)
        } else {
            0f
        }
        val loiAmSanDp = 2 * 10.5f * 1.16f * heSo
        if (hienDaiTuan &&
            cao - 10f - tieuDe.caoHangDauDp - caoDaiGio - caoTuan <
            loiAmSanDp
        ) {
            hienDaiTuan = false
            caoTuan = 0f
        }
        val amRutGon = rong < 300 || cao < 150 || hienDaiTuan
        // Cỡ âm lịch: dải tuần ăn chiều cao nên trần 15sp; phóng
        // chữ lớn hạ thêm để dòng âm không tràn cột phải.
        var coAm = minOf(co.am, if (hienDaiTuan) 15f else co.am)
        if (heSo > 1.05f) coAm -= 1.5f
        coAm = coAm.coerceAtLeast(12f)
        // Phóng chữ lớn hạ can chi/sự kiện 1sp: tránh can chi
        // xuống 2 dòng ăn mất sự kiện ở khổ mặc định 130%.
        val coCanChi = co.canChi - if (heSo > 1.05f) 1f else 0f
        val coSuKien = co.suKien - if (heSo > 1.05f) 1f else 0f

        // Cố định dọc: padding 4+6, hàng đầu theo công thức
        // MT-04 (max 34, dòng × 1,40 × cỡ vật lý ≤39,2dp), dải
        // giờ, dải tuần (margin 4 + padding ô 8 + 2 dòng).
        var giua = cao - 10f - tieuDe.caoHangDauDp - caoDaiGio -
            caoTuan
        // Lõi âm/nhãn sàn 10,5sp thiếu chỗ (vd 340×117 ngày khác
        // phóng 200%: hàng đầu 39,2 + dải giờ 34,7 để phần giữa
        // 33,1 < lõi 34,4dp): hạ cỡ tiêu đề trong [sàn 12, trần
        // 14]dp nhường lõi, không cắt tiêu đề/âm/nhãn/dải giờ.
        if (giua < loiAmSanDp) {
            val caoHangMoi = maxOf(
                34f,
                cao - 10f - caoDaiGio - caoTuan - loiAmSanDp,
            )
            if (caoHangMoi < tieuDe.caoHangDauDp) {
                val coVatLyMoi = maxOf(
                    SAN_VAT_LY_TIEU_DE_DP,
                    caoHangMoi /
                        (tieuDe.soDong * HE_SO_DONG_TIEU_DE),
                )
                tieuDe = tieuDe.copy(
                    coVatLyDp = coVatLyMoi,
                    coDanhNghiaSp = coVatLyMoi / heSo,
                    caoHangDauDp = maxOf(
                        34f,
                        tieuDe.soDong * HE_SO_DONG_TIEU_DE *
                            coVatLyMoi,
                    ),
                )
                giua = cao - 10f - tieuDe.caoHangDauDp -
                    caoDaiGio - caoTuan
            }
        }
        // Chốt lõi giữa (MT-04): cỡ số ngày thêm trần dọc danh
        // nghĩa ≤ (phần giữa − 1dp biên)/(0,75 × heSo) bên cạnh
        // trần ngang MT-01, glyph số ngày không vượt phần giữa
        // (276×117 phóng 200%: hạ bậc 38 → 31,9sp).
        val coSoNgay = minOf(
            coSoNgayLon(rong, cao, fontScale),
            ((giua - 1f) / (0.75f * heSo)).coerceAtLeast(0f),
        )

        // Chuỗi dài nhất dự kiến: âm rút "Âm 15/6 nhuận · Rằm"
        // (tháng nhuận + Rằm), âm đầy đủ dài hơn; nhãn gộp thêm
        // " · Hoàng đạo". Hạ cỡ âm dần nếu riêng dòng âm + nhãn đã
        // vượt phần giữa (phóng chữ cực lớn ở khổ sàn).
        val chuAm = if (amRutGon) 19 else 38
        while (coAm > 10.5f &&
            dong(chuAm + 12, coAm) * caoDong(coAm, 1.16f) > giua
        ) {
            coAm -= 0.5f
        }

        val kemThan = rong >= 320 && cao >= 165
        // Chiều cao cột phải của một tập dòng ứng viên.
        fun chieuCaoCot(
            canChi: Boolean,
            thang: Boolean,
            vien: Boolean,
            tiet: Boolean,
            suKien: Boolean,
        ): Float {
            val nhanGopAm = !canChi && !vien
            var tong = dong(chuAm + if (nhanGopAm) 12 else 0, coAm) *
                caoDong(coAm, 1.16f)
            if (canChi) {
                // "Ngày Giáp Tý · Hoàng đạo" khi nhãn gộp dòng này;
                // thêm tháng thì "Ngày Giáp Tý · tháng Bính Dần".
                val chu = when {
                    thang -> 29
                    vien -> 14
                    else -> 24
                }
                tong += dong(chu, coCanChi) * caoDong(coCanChi)
            }
            if (vien || tiet) {
                val caoVien = if (vien) {
                    val chuVien = if (kemThan) 20 else 9
                    val beVien = chuVien * 0.55f * co.vienThuoc *
                        heSo + 20f
                    val beTiet = if (tiet) {
                        13 * 0.55f * co.vienThuoc * heSo + 28f
                    } else {
                        0f
                    }
                    val dongVien = if (beVien + beTiet > cotPhaiDp) {
                        2
                    } else {
                        1
                    }
                    dongVien * caoDong(co.vienThuoc) + 6f
                } else {
                    0f
                }
                val caoTiet = if (tiet) {
                    caoDong(co.vienThuoc) + 6f
                } else {
                    0f
                }
                tong += 5f + maxOf(caoVien, caoTiet)
            }
            if (suKien) tong += 4f + caoDong(coSuKien)
            return tong
        }

        // Cổng cứng ngoài ngân sách: viên thuốc/tiết khí chỉ từ
        // 150dp như mẫu, can chi tháng/tiết khí cần cột rộng;
        // dải tuần ở 4×3 hy sinh tiết/tháng/sự kiện trước (B2).
        val hySinhViTuan = hienDaiTuan && giua < 105f
        val duocVien = cao >= 150
        val duocThang = rong >= 300 && !hySinhViTuan
        val duocTiet = rong >= 300 && cao >= 150 && !hySinhViTuan &&
            13 * 0.55f * co.vienThuoc * heSo + 28f <= cotPhaiDp
        val duocSuKien = !hySinhViTuan

        var totNhat: BooleanArray? = null
        var diemTotNhat = -1
        var caoTotNhat = Float.MAX_VALUE
        for (mat in 0 until 32) {
            val canChi = mat and 1 != 0
            val vien = mat and 2 != 0
            val suKien = mat and 4 != 0
            val thang = mat and 8 != 0
            val tiet = mat and 16 != 0
            if (vien && !duocVien) continue
            if (suKien && !duocSuKien) continue
            if (thang && (!duocThang || !canChi)) continue
            if (tiet && !duocTiet) continue
            val tong = chieuCaoCot(canChi, thang, vien, tiet, suKien)
            if (tong > giua) continue
            val diem = (if (canChi) 100 else 0) +
                (if (vien) 45 else 0) +
                (if (suKien) 30 else 0) +
                (if (thang) 12 else 0) +
                (if (tiet) 6 else 0)
            if (diem > diemTotNhat ||
                (diem == diemTotNhat && tong < caoTotNhat)
            ) {
                diemTotNhat = diem
                caoTotNhat = tong
                totNhat = booleanArrayOf(canChi, vien, suKien, thang, tiet)
            }
        }
        // Không tập nào vừa (phóng chữ cực đoan): giữ lõi âm lịch +
        // nhãn gộp dòng âm, chấp nhận tràn ghi rõ qua số đo trả về.
        val chon = totNhat ?: booleanArrayOf(false, false, false, false, false)
        val caoCot = if (totNhat != null) {
            caoTotNhat
        } else {
            chieuCaoCot(false, false, false, false, false)
        }
        return TangLon(
            hienTietKhi = chon[4],
            hienCanChiThang = chon[3],
            hienCanChiNgay = chon[0],
            hienSuKien = chon[2],
            hienVienThuoc = chon[1],
            hienDaiTuan = hienDaiTuan,
            amRutGon = amRutGon,
            vienThuocKemThan = kemThan && chon[1],
            nhanGopDongAm = !chon[0] && !chon[1],
            coAmSp = coAm,
            coCanChiSp = coCanChi,
            coSuKienSp = coSuKien,
            nganSachGiuaDp = giua,
            chieuCaoCotPhaiDp = caoCot,
            cotPhaiDp = cotPhaiDp,
            tieuDe = tieuDe,
            caoDaiGioDp = caoDaiGio,
            caoDaiTuanDp = caoTuan,
            coSoNgaySp = coSoNgay,
        )
    }

    /**
     * Bề ngang tối thiểu (dp) của ô giờ nổi "Ngọ 11–13": nhân hệ
     * số phóng chữ vật lý (phản biện N-a) để phóng 130% ở rộng
     * 250dp không cắt lặng lẽ ô quan trọng nhất.
     */
    fun minWidthOGioNoi(rongDp: Int, fontScale: Float): Float {
        val hep = rongDp in 1 until 320
        val goc = if (hep) 58f else 64f
        return goc * heSoPhongChu(fontScale)
    }

    /** Mô tả TalkBack cho một ô dải tuần (phản biện N-b). */
    fun moTaONgayTuan(o: ONgayTuan, soDuong: String): String {
        val thuDayDu = when (o.thuNgan) {
            "T2" -> "Thứ Hai"
            "T3" -> "Thứ Ba"
            "T4" -> "Thứ Tư"
            "T5" -> "Thứ Năm"
            "T6" -> "Thứ Sáu"
            "T7" -> "Thứ Bảy"
            else -> "Chủ nhật"
        }
        val trangThai = when {
            o.laHomNay -> ", hôm nay"
            o.laNgayXem -> ", đang xem"
            else -> ""
        }
        return "$thuDayDu ngày $soDuong$trangThai, bấm để xem"
    }

    /** Widget nhỏ kéo cao: thêm can chi + giờ tốt gần nhất. */
    fun nhoMoRong(caoDp: Int, fontScale: Float): Boolean =
        caoDp >= 165 && fontScale <= 1.3f

    /** Một ô dải tuần T2–CN. */
    data class ONgayTuan(
        val ngay: String,
        val thuNgan: String,
        val laHomNay: Boolean,
        val laNgayXem: Boolean,
    )

    /**
     * Bảy ngày T2–CN của tuần chứa [ngayXem]; hôm nay nổi son, ngày
     * đang xem (khác hôm nay) đánh dấu riêng. Ngày hỏng → rỗng.
     */
    fun daiTuan(ngayXem: String, homNay: String): List<ONgayTuan> {
        val cal = lichUtc(ngayXem) ?: return emptyList()
        // Calendar: CN=1..T7=7; lệch về thứ Hai đầu tuần.
        val lechVeThuHai = (cal.get(Calendar.DAY_OF_WEEK) + 5) % 7
        val thuNgan = listOf("T2", "T3", "T4", "T5", "T6", "T7", "CN")
        return (0..6).map { i ->
            val ngay = congNgay(ngayXem, i - lechVeThuHai) ?: ngayXem
            ONgayTuan(
                ngay = ngay,
                thuNgan = thuNgan[i],
                laHomNay = ngay == homNay,
                laNgayXem = ngay == ngayXem,
            )
        }
    }

    /** Một khung giờ hoàng đạo "Ngọ 11–13" tách từ chuỗi ảnh chụp. */
    data class KhungGio(val chi: String, val tuGio: Int, val denGio: Int) {
        val nhanDayDu: String get() = "$chi $tuGio–$denGio"
    }

    /** Tách `gioTot` dạng "Tý 23–1 · Sửu 1–3 · …" thành 6 khung. */
    fun khungGioTuChuoi(gioTot: String): List<KhungGio> =
        gioTot.split(" · ").mapNotNull { phan ->
            val m = Regex("""^(\S+) (\d{1,2})–(\d{1,2})$""")
                .matchEntire(phan.trim()) ?: return@mapNotNull null
            KhungGio(m.groupValues[1], m.groupValues[2].toInt(), m.groupValues[3].toInt())
        }

    /**
     * Chỉ số khung giờ gần nhất để nổi son: hôm nay thì khung đang
     * diễn ra, không thì khung sắp tới gần nhất (vòng qua nửa đêm,
     * vd 22h → Tý 23–1); ngày khác hôm nay lấy khung đầu ngày.
     * Rỗng → -1.
     */
    fun khungGioGanNhat(
        khung: List<KhungGio>,
        gioHienTai: Int,
        laHomNay: Boolean,
    ): Int {
        if (khung.isEmpty()) return -1
        if (!laHomNay) return 0
        khung.forEachIndexed { i, k ->
            val dangDienRa = if (k.tuGio < k.denGio) {
                gioHienTai in k.tuGio until k.denGio
            } else {
                gioHienTai >= k.tuGio || gioHienTai < k.denGio
            }
            if (dangDienRa) return i
        }
        // Khung sắp tới gần nhất theo khoảng cách vòng 24h.
        return khung.indices.minByOrNull { i ->
            (khung[i].tuGio - gioHienTai + 24) % 24
        } ?: 0
    }

    /**
     * Bù phóng chữ MỘT PHẦN (phản biện C3): chia hẳn cho fontScale
     * làm chữ vật lý đứng yên, người mắt kém không được chữ lớn
     * hơn. 1/sqrt(fontScale): phóng 130% thì chữ lớn thật ~14%,
     * phần còn lại nhường ngân sách khổ; sàn 0,7 ở phóng 2,0×.
     */
    fun buPhongChu(fontScale: Float): Float =
        (1f / kotlin.math.sqrt(fontScale.coerceAtLeast(1f)))
            .coerceIn(0.7f, 1f)

    /** Nhãn mùng một/rằm theo ngày âm; rỗng cho ngày thường (N4). */
    fun nhanNgayAm(amNgay: Int): String = when (amNgay) {
        1 -> "Mùng một"
        15 -> "Rằm"
        else -> ""
    }

    /**
     * Khóa trạng thái RIÊNG cho từng widget (theo appWidgetId).
     *
     * Bản 2008 dùng chung một cặp khóa cho mọi widget: widget mới đặt
     * thừa hưởng ngày đang xem của widget/trạng thái trước trong cùng
     * ngày (máy thật 12/12/2026: widget nhỏ mới đặt hiện Chủ nhật 13
     * trong khi hôm nay Thứ Bảy 12). Khóa riêng theo id thì widget mới
     * không có trạng thái → luôn hôm nay; hai widget không đổi lẫn
     * nhau. Khóa cũ dùng chung (ngay_dang_xem/ngay_goc không hậu tố)
     * không còn được đọc và bị xóa khi đồng bộ.
     */
    fun khoaNgayDangXem(appWidgetId: Int): String = "ngay_dang_xem_$appWidgetId"

    fun khoaNgayGoc(appWidgetId: Int): String = "ngay_goc_$appWidgetId"

    /** Khóa prefs có phải trạng thái ngày widget (cũ dùng chung/riêng)? */
    fun laKhoaTrangThaiWidget(khoa: String): Boolean =
        khoa == "ngay_dang_xem" || khoa == "ngay_goc" ||
            khoa.startsWith("ngay_dang_xem_") || khoa.startsWith("ngay_goc_")

    /**
     * Ngày sau khi bấm nút trên MỘT widget: delta 0 (Hôm nay) → hôm
     * nay; delta ±1 → từ ngày hiệu lực của riêng widget đó cộng delta,
     * kẹp ±[SO_NGAY_TOI_DA]. Trạng thái trống (widget mới đặt) bấm ›
     * đi từ hôm nay sang ngày mai, bấm Hôm nay ở nguyên hôm nay.
     */
    fun ngaySauNutBam(
        ngayDangXemDaLuu: String?,
        ngayGocDaLuu: String?,
        homNay: String,
        delta: Int,
    ): String {
        if (delta == 0) return homNay
        val dangXem = ngayDangXemHieuLuc(ngayDangXemDaLuu, ngayGocDaLuu, homNay)
        return chuyenNgay(dangXem, delta, homNay)
    }

    private val UTC: TimeZone = TimeZone.getTimeZone("UTC")

    /** Hôm nay theo giờ địa phương, dạng `yyyy-MM-dd`. */
    fun ngayHomNay(): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)

    /**
     * Ngày đang xem có hiệu lực từ trạng thái đã lưu.
     *
     * - [ngayGocDaLuu] là "hôm nay" tại thời điểm người dùng bấm
     *   ‹ › lần gần nhất. Nếu khác [homNay] (đã qua nửa đêm, đổi múi
     *   giờ, hoặc chưa từng lưu) → tự về hôm nay.
     * - Ngày lưu hỏng/không đọc được → hôm nay.
     * - Ngày lưu ngoài ±[SO_NGAY_TOI_DA] quanh hôm nay (vd ảnh chụp
     *   cũ, đồng hồ máy bị chỉnh) → kẹp về biên gần nhất.
     */
    fun ngayDangXemHieuLuc(
        ngayDangXemDaLuu: String?,
        ngayGocDaLuu: String?,
        homNay: String,
    ): String {
        if (ngayDangXemDaLuu.isNullOrEmpty() || ngayGocDaLuu != homNay) {
            return homNay
        }
        if (lichUtc(ngayDangXemDaLuu) == null) return homNay
        return kepTrongKhoang(ngayDangXemDaLuu, homNay)
    }

    /**
     * Bấm ‹ (delta -1) / › (delta +1) từ [ngayDangXem]: cộng delta
     * rồi kẹp trong ±[SO_NGAY_TOI_DA] quanh [homNay]. Ngày đang xem
     * hỏng → coi như hôm nay rồi mới cộng.
     */
    fun chuyenNgay(ngayDangXem: String, delta: Int, homNay: String): String {
        val goc = if (lichUtc(ngayDangXem) == null) homNay else ngayDangXem
        val dich = congNgay(goc, delta) ?: homNay
        return kepTrongKhoang(dich, homNay)
    }

    /** Kẹp [ngay] trong [homNay] ± [SO_NGAY_TOI_DA] ngày. */
    fun kepTrongKhoang(ngay: String, homNay: String): String {
        val lech = hieuSoNgay(ngay, homNay) ?: return homNay
        return when {
            lech < -SO_NGAY_TOI_DA -> congNgay(homNay, -SO_NGAY_TOI_DA) ?: homNay
            lech > SO_NGAY_TOI_DA -> congNgay(homNay, SO_NGAY_TOI_DA) ?: homNay
            else -> ngay
        }
    }

    /** [ngay] cộng [delta] ngày; null nếu [ngay] không đọc được. */
    fun congNgay(ngay: String, delta: Int): String? {
        val cal = lichUtc(ngay) ?: return null
        cal.add(Calendar.DAY_OF_MONTH, delta)
        return SimpleDateFormat("yyyy-MM-dd", Locale.US)
            .apply { timeZone = UTC }
            .format(cal.time)
    }

    /** Số ngày từ [tuNgay] tới [denNgay] (dương nếu denNgay sau). */
    fun hieuSoNgay(denNgay: String, tuNgay: String): Int? {
        val den = lichUtc(denNgay) ?: return null
        val tu = lichUtc(tuNgay) ?: return null
        val ms = den.timeInMillis - tu.timeInMillis
        return (ms / 86_400_000L).toInt()
    }

    /** Có bấm ‹ tiếp được không (chưa chạm biên -30). */
    fun conNgayTruoc(ngayDangXem: String, homNay: String): Boolean =
        (hieuSoNgay(ngayDangXem, homNay) ?: 0) > -SO_NGAY_TOI_DA

    /** Có bấm › tiếp được không (chưa chạm biên +30). */
    fun conNgaySau(ngayDangXem: String, homNay: String): Boolean =
        (hieuSoNgay(ngayDangXem, homNay) ?: 0) < SO_NGAY_TOI_DA

    /**
     * Đọc `yyyy-MM-dd` thành Calendar UTC lúc 0:00. Kiểm chặt: chuỗi
     * phải khớp đúng định dạng và ngày phải có thật (31/02 bị loại
     * nhờ so lại chuỗi sau khi định dạng).
     */
    fun lichUtc(ngay: String): Calendar? {
        val dinhDang = SimpleDateFormat("yyyy-MM-dd", Locale.US).apply {
            timeZone = UTC
            isLenient = false
        }
        val date = try {
            dinhDang.parse(ngay)
        } catch (e: Exception) {
            null
        } ?: return null
        if (dinhDang.format(date) != ngay) return null
        return Calendar.getInstance(UTC).apply { time = date }
    }
}
