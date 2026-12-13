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
     * hình) quá thấp để chứa phần lõi + dải giờ. Chưa biết chiều
     * cao (0) thì hiện: layout tự co phần giữa, thà hiện đủ như mẫu
     * còn hơn mất hẳn dải giờ như lỗi 2010.
     */
    fun hienDaiGio(caoDp: Int): Boolean = caoDp == 0 || caoDp >= 118

    /**
     * Triện chồng góc không còn bóp cột chữ; ẩn khi cực hẹp, hoặc
     * khi chiều cao thấp tới mức triện (y khoảng 38–66dp) bị vòng
     * tròn nút › ở giữa chiều cao vẽ đè (4×2 chuẩn cao 130–150dp,
     * soát độc lập 2011). Kéo cao từ khoảng 180dp triện tách hẳn kể cả phóng chữ.
     */
    fun hienTrien(rongDp: Int, caoDp: Int): Boolean =
        (rongDp == 0 || rongDp >= 240) && (caoDp == 0 || caoDp >= 180)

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
