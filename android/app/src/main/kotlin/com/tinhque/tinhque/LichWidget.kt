package com.tinhque.tinhque

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/**
 * Widget lịch màn hình chính (module Lịch, đợt 3): bản lớn 4×2 và bản
 * nhỏ 2×2, phong cách giấy dó.
 *
 * Dữ liệu: phía Dart ghi "ảnh chụp" JSON qua method ghiAnhChupWidget
 * (SharedPreferences 'tinhque_lich_widget' / 'anh_chup_json'). Widget
 * chọn mục có ngay == hôm nay (yyyy-MM-dd giờ địa phương); không có mục
 * hôm nay (chưa ghi, ảnh chụp hết hạn, JSON hỏng) thì hiện
 * "Mở Tinh Quẻ để cập nhật" kèm ngày dương hôm nay suy tại chỗ.
 *
 * Schema phía Dart ghi (anhChupWidget trong lich_bao_logic.dart):
 * {
 *   "capNhat":"2026-12-12T16:40:00.000",
 *   "ngay": [
 *     {"ngay":"2026-12-12","thu":"Thứ Bảy","duong":"12/12/2026",
 *      "duongNgan":"12/12","am":"24/10","canChi":"Canh Thân",
 *      "hoangDao":true,"than":"Thanh Long","cham":"Tốt",
 *      "gioTot":"Tý 23–1 · Thìn 7–9 · ...","suKien":"..."}
 * Widget nhỏ hiện duongNgan (bỏ năm, tránh tràn 110dp ở 24sp);
 * gioTot dạng ngắn đủ 6 giờ, widget lớn cho xuống 2 dòng.
 *   ]
 * }
 * Bộ đọc dưới đây khoan dung thêm vài tên khóa thay thế (ngayDuong,
 * amLich, hoangHac, suKien dạng mảng...) để hai làn không kẹt nhau khi
 * schema đổi, nhưng khóa chuẩn là như trên.
 *
 * Bấm widget mở MainActivity kèm extra 'lich_ngay' = hôm nay.
 * updatePeriodMillis 30 phút trong res/xml chỉ là nhịp dự phòng — nguồn
 * cập nhật chính là ghiAnhChupWidget + boot receiver.
 */
class LichWidgetProviderLon : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) LichWidget.capNhatMot(context, appWidgetManager, id, lon = true)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        LichWidget.capNhatMot(context, appWidgetManager, appWidgetId, lon = true)
    }
}

class LichWidgetProviderNho : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) LichWidget.capNhatMot(context, appWidgetManager, id, lon = false)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        LichWidget.capNhatMot(context, appWidgetManager, appWidgetId, lon = false)
    }
}

object LichWidget {

    // Màu giấy dó (đồng bộ theme app; layout XML ghi hex trực tiếp).
    private const val MAU_CHU_PHU = 0xFF6B5636.toInt()
    private const val MAU_XANH_TOT = 0xFF256B4C.toInt()

    /** Cập nhật mọi widget lớn + nhỏ đang đặt (gọi sau ghi ảnh chụp/boot). */
    fun capNhatMoiWidget(context: Context) {
        val manager = AppWidgetManager.getInstance(context) ?: return
        val lon = manager.getAppWidgetIds(
            ComponentName(context, LichWidgetProviderLon::class.java),
        )
        // Một widget lỗi không chặn các widget còn lại (boot receiver
        // gọi hàm này, crash ở đây là crash cả receiver).
        for (id in lon) {
            try {
                capNhatMot(context, manager, id, lon = true)
            } catch (e: Exception) {
                continue
            }
        }
        val nho = manager.getAppWidgetIds(
            ComponentName(context, LichWidgetProviderNho::class.java),
        )
        for (id in nho) {
            try {
                capNhatMot(context, manager, id, lon = false)
            } catch (e: Exception) {
                continue
            }
        }
    }

    fun capNhatMot(
        context: Context,
        manager: AppWidgetManager,
        appWidgetId: Int,
        lon: Boolean,
    ) {
        val homNay = ngayHomNay()
        val muc = docMucHomNay(context, homNay)
        val views = RemoteViews(
            context.packageName,
            if (lon) R.layout.widget_lich_lon else R.layout.widget_lich_nho,
        )
        if (lon) dienBanLon(views, homNay, muc) else dienBanNho(views, homNay, muc)

        val moApp = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(LichBaoNative.EXTRA_NGAY, homNay)
        }
        val pi = PendingIntent.getActivity(
            context,
            appWidgetId,
            moApp,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        views.setOnClickPendingIntent(R.id.widget_goc, pi)
        manager.updateAppWidget(appWidgetId, views)
    }

    // ---- Điền nội dung -------------------------------------------------

    private fun dienBanLon(views: RemoteViews, homNay: String, muc: JSONObject?) {
        val thu = muc?.optString("thu").orEmpty().ifEmpty { thuCuaNgay(homNay) }
        val ngayDuong = chuoi(muc, "duong", "ngayDuong", "duongLich")
            .ifEmpty { ngayDuongCua(homNay) }
        views.setTextViewText(R.id.tv_thu, thu)
        views.setTextViewText(R.id.tv_ngay_duong, ngayDuong)

        if (muc == null) {
            an(views, R.id.tv_am_lich, R.id.tv_can_chi, R.id.tv_hoang_hac,
                R.id.tv_gio_tot, R.id.tv_su_kien)
            views.setViewVisibility(R.id.tv_cap_nhat, View.VISIBLE)
            views.setTextViewText(R.id.tv_cap_nhat, "Mở Tinh Quẻ để cập nhật")
            return
        }
        views.setViewVisibility(R.id.tv_cap_nhat, View.GONE)

        // Gộp âm lịch + can chi một dòng: widget 2 hàng cao hữu hạn,
        // tách hai dòng làm dòng cuối (sự kiện/giờ tốt) bị cắt.
        val amLich = chuoi(muc, "am", "amLich", "ngayAm")
        val canChi = chuoi(muc, "canChi")
        val dongAm = listOf(
            if (amLich.isNotEmpty()) "Âm lịch: $amLich" else "",
            canChi,
        ).filter { it.isNotEmpty() }.joinToString(" · ")
        datDong(views, R.id.tv_am_lich, dongAm)
        views.setViewVisibility(R.id.tv_can_chi, View.GONE)
        dienHoangHac(views, muc)
        val gioTot = chuoiHoacMang(muc, "gioTot", "gioHoangDao")
        datDong(views, R.id.tv_gio_tot, gioTot, tienTo = "Giờ tốt: ")
        datDong(views, R.id.tv_su_kien, chuoiHoacMang(muc, "suKien", "suKienNgay"))
    }

    private fun dienBanNho(views: RemoteViews, homNay: String, muc: JSONObject?) {
        // Chỉ ngày/tháng: "12/12/2026" ở 24sp tràn bề ngang 110dp.
        // Ưu tiên duongNgan từ ảnh chụp; ảnh chụp cũ chưa có trường
        // này thì rút gọn từ duong, không có nữa thì suy từ hôm nay.
        val ngayDuong = chuoi(muc, "duongNgan")
            .ifEmpty {
                chuoi(muc, "duong", "ngayDuong", "duongLich")
                    .substringBeforeLast('/', "")
            }
            .ifEmpty { ngayDuongNganCua(homNay) }
        views.setTextViewText(R.id.tv_ngay_duong, ngayDuong)
        if (muc == null) {
            an(views, R.id.tv_am_lich, R.id.tv_hoang_hac)
            views.setViewVisibility(R.id.tv_cap_nhat, View.VISIBLE)
            views.setTextViewText(R.id.tv_cap_nhat, "Mở Tinh Quẻ để cập nhật")
            return
        }
        views.setViewVisibility(R.id.tv_cap_nhat, View.GONE)
        datDong(views, R.id.tv_am_lich, chuoi(muc, "am", "amLich", "ngayAm"), tienTo = "Âm: ")
        dienHoangHac(views, muc)
    }

    /** Dòng hoàng/hắc đạo kèm chấm ●/○ như chip trong app. */
    private fun dienHoangHac(views: RemoteViews, muc: JSONObject) {
        val hoang = hoangDaoCua(muc)
        if (hoang == null) {
            views.setViewVisibility(R.id.tv_hoang_hac, View.GONE)
            return
        }
        val than = chuoi(muc, "thanNgay", "than")
        val cham = chuoi(muc, "cham")
        val nhan = if (hoang) "● Hoàng đạo" else "○ Hắc đạo"
        views.setViewVisibility(R.id.tv_hoang_hac, View.VISIBLE)
        views.setTextViewText(
            R.id.tv_hoang_hac,
            listOf(nhan, than, cham).filter { it.isNotEmpty() }
                .joinToString(" · "),
        )
        views.setTextColor(
            R.id.tv_hoang_hac,
            if (hoang) MAU_XANH_TOT else MAU_CHU_PHU,
        )
    }

    private fun datDong(
        views: RemoteViews,
        id: Int,
        noiDung: String,
        tienTo: String = "",
    ) {
        if (noiDung.isEmpty()) {
            views.setViewVisibility(id, View.GONE)
        } else {
            views.setViewVisibility(id, View.VISIBLE)
            views.setTextViewText(id, tienTo + noiDung)
        }
    }

    private fun an(views: RemoteViews, vararg ids: Int) {
        for (id in ids) views.setViewVisibility(id, View.GONE)
    }

    // ---- Đọc ảnh chụp --------------------------------------------------

    /** Mục của hôm nay trong ảnh chụp, hoặc null nếu không có/hết hạn. */
    private fun docMucHomNay(context: Context, homNay: String): JSONObject? {
        val raw = context
            .getSharedPreferences(LichBaoNative.PREFS_WIDGET, Context.MODE_PRIVATE)
            .getString(LichBaoNative.KEY_ANH_CHUP_JSON, null) ?: return null
        return try {
            val danhSach = danhSachMuc(raw) ?: return null
            for (i in 0 until danhSach.length()) {
                val muc = danhSach.optJSONObject(i) ?: continue
                if (muc.optString("ngay") == homNay) return muc
            }
            null
        } catch (e: Exception) {
            null
        }
    }

    /**
     * Chuẩn hóa các dạng gốc JSON có thể gặp: mảng trực tiếp, object chứa
     * mảng dưới khóa muc/ngay/danhSach/items, hoặc object một mục duy nhất.
     */
    private fun danhSachMuc(raw: String): JSONArray? {
        val trimmed = raw.trim()
        if (trimmed.startsWith("[")) return JSONArray(trimmed)
        val goc = JSONObject(trimmed)
        for (khoa in listOf("muc", "danhSach", "items", "lich")) {
            goc.optJSONArray(khoa)?.let { return it }
        }
        // Khóa "ngay" dạng mảng thì là danh sách, dạng chuỗi là một mục.
        goc.optJSONArray("ngay")?.let { return it }
        if (goc.has("ngay")) return JSONArray().put(goc)
        return null
    }

    private fun chuoi(muc: JSONObject?, vararg khoa: String): String {
        if (muc == null) return ""
        for (k in khoa) {
            val v = muc.optString(k).trim()
            if (v.isNotEmpty() && v != "null") return v
        }
        return ""
    }

    /** Giá trị chuỗi hoặc mảng chuỗi (nối bằng ", "). */
    private fun chuoiHoacMang(muc: JSONObject?, vararg khoa: String): String {
        if (muc == null) return ""
        for (k in khoa) {
            muc.optJSONArray(k)?.let { arr ->
                val phan = buildList {
                    for (i in 0 until arr.length()) {
                        val v = arr.optString(i).trim()
                        if (v.isNotEmpty()) add(v)
                    }
                }
                if (phan.isNotEmpty()) return phan.joinToString(", ")
            }
            val v = muc.optString(k).trim()
            if (v.isNotEmpty() && v != "null") return v
        }
        return ""
    }

    /** hoangDao bool, hoặc chuỗi hoangHac "hoang"/"hac"/"Hoàng đạo"... */
    private fun hoangDaoCua(muc: JSONObject): Boolean? {
        if (muc.has("hoangDao") && !muc.isNull("hoangDao")) {
            val v = muc.opt("hoangDao")
            if (v is Boolean) return v
            val s = v?.toString().orEmpty().lowercase(Locale.ROOT)
            if (s == "true") return true
            if (s == "false") return false
        }
        val s = chuoi(muc, "hoangHac", "loaiNgay").lowercase(Locale.ROOT)
        return when {
            s.contains("hoàng") || s.contains("hoang") -> true
            s.contains("hắc") || s.contains("hac") -> false
            else -> null
        }
    }

    // ---- Ngày tháng tại chỗ -------------------------------------------

    private fun ngayHomNay(): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)

    private fun lichCua(ngay: String): Calendar? = try {
        val cal = Calendar.getInstance()
        cal.time = SimpleDateFormat("yyyy-MM-dd", Locale.US).parse(ngay)!!
        cal
    } catch (e: Exception) {
        null
    }

    private fun thuCuaNgay(ngay: String): String {
        val cal = lichCua(ngay) ?: return ""
        return when (cal.get(Calendar.DAY_OF_WEEK)) {
            Calendar.MONDAY -> "Thứ Hai"
            Calendar.TUESDAY -> "Thứ Ba"
            Calendar.WEDNESDAY -> "Thứ Tư"
            Calendar.THURSDAY -> "Thứ Năm"
            Calendar.FRIDAY -> "Thứ Sáu"
            Calendar.SATURDAY -> "Thứ Bảy"
            else -> "Chủ Nhật"
        }
    }

    private fun ngayDuongCua(ngay: String): String {
        val cal = lichCua(ngay) ?: return ngay
        return "%d/%d/%d".format(
            cal.get(Calendar.DAY_OF_MONTH),
            cal.get(Calendar.MONTH) + 1,
            cal.get(Calendar.YEAR),
        )
    }

    private fun ngayDuongNganCua(ngay: String): String {
        val cal = lichCua(ngay) ?: return ngay
        return "%d/%d".format(
            cal.get(Calendar.DAY_OF_MONTH),
            cal.get(Calendar.MONTH) + 1,
        )
    }
}
