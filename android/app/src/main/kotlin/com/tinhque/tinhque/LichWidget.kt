package com.tinhque.tinhque

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale

/**
 * Widget lịch màn hình chính "tờ lịch bloc giấy dó" (mẫu chủ nhân
 * duyệt 12/12/2026): bản lớn 4×2 và bản nhỏ 2×2.
 *
 * Bố cục 4×2: thứ • tháng • năm trên đầu, số dương rất lớn, âm lịch
 * + can chi, viên thuốc hoàng/hắc đạo, triện đỏ son "Quẻ" một điểm,
 * dải giờ hoàng đạo ở đáy. 2×2 rút còn thứ, số lớn, âm + can chi,
 * viên thuốc. Cả hai có nút ‹ › chuyển ngày trong ±30 ngày quanh hôm
 * nay và nút "Hôm nay" (chỉ hiện khi đang xem ngày khác); bấm thân
 * widget mở chi tiết ngày đang xem.
 *
 * Dữ liệu: phía Dart ghi "ảnh chụp" JSON ±30 ngày qua method
 * ghiAnhChupWidget (SharedPreferences 'tinhque_lich_widget' /
 * 'anh_chup_json', schema trong anhChupWidget ở lich_bao_logic.dart).
 * Ngày đang xem lưu bền cùng prefs, RIÊNG theo từng appWidgetId
 * (ngay_dang_xem_<id> + ngay_goc_<id>) để widget mới đặt luôn hiện
 * hôm nay và hai widget không đổi ngày lẫn nhau;
 * LichWidgetLogic quyết định hiệu lực: qua nửa đêm (ngay_goc khác hôm
 * nay) tự về hôm nay, ghi ảnh chụp mới (mở app đồng bộ) và cập nhật
 * app cũng xóa trạng thái về hôm nay. Thiếu mục của ngày đang xem thì
 * hiện số/thứ suy tại chỗ + "Mở Tinh Quẻ để cập nhật", nút ‹ › vẫn
 * chuyển được.
 *
 * Sáng/tối: màu qua res/values + res/values-night, launcher nạp
 * RemoteViews theo uiMode hệ thống nên widget tự đổi theo chế độ tối
 * của máy. Phông Noto đóng gói qua style values-v26 (API 26+), máy
 * cũ/launcher không hỗ trợ rơi về serif/sans-serif hệ thống.
 *
 * updatePeriodMillis 30 phút trong res/xml là nhịp dự phòng; cập
 * nhật chính qua ghiAnhChupWidget, boot/đổi ngày/đổi múi giờ
 * (LichBaoBootReceiver) và nút bấm trên widget.
 */
class LichWidgetProviderLon : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            try {
                LichWidget.capNhatMot(context, appWidgetManager, id, lon = true)
            } catch (e: Exception) {
                // Một widget lỗi không crash provider/các widget còn lại.
                continue
            }
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        LichWidget.xoaTrangThai(context, appWidgetIds)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        try {
            LichWidget.capNhatMot(context, appWidgetManager, appWidgetId, lon = true)
        } catch (e: Exception) {
            // Kéo giãn lỗi không crash provider; nhịp 30 phút vẽ lại.
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (!LichWidget.xuLyNutBam(context, intent)) super.onReceive(context, intent)
    }
}

class LichWidgetProviderNho : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            try {
                LichWidget.capNhatMot(context, appWidgetManager, id, lon = false)
            } catch (e: Exception) {
                // Một widget lỗi không crash provider/các widget còn lại.
                continue
            }
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        LichWidget.xoaTrangThai(context, appWidgetIds)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        try {
            LichWidget.capNhatMot(context, appWidgetManager, appWidgetId, lon = false)
        } catch (e: Exception) {
            // Kéo giãn lỗi không crash provider; nhịp 30 phút vẽ lại.
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (!LichWidget.xuLyNutBam(context, intent)) super.onReceive(context, intent)
    }
}

object LichWidget {

    /** Bấm ‹ trên widget (broadcast explicit về provider). */
    const val ACTION_NGAY_TRUOC = "com.tinhque.tinhque.widget.NGAY_TRUOC"

    /** Bấm › trên widget. */
    const val ACTION_NGAY_SAU = "com.tinhque.tinhque.widget.NGAY_SAU"

    /** Bấm "Hôm nay" trên widget. */
    const val ACTION_VE_HOM_NAY = "com.tinhque.tinhque.widget.VE_HOM_NAY"

    /** Extra appWidgetId đích của nút bấm (chỉ đổi đúng widget đó). */
    const val EXTRA_APP_WIDGET_ID = "lich_app_widget_id"

    /** Extra widget lớn/nhỏ của nút bấm, để vẽ lại đúng bản. */
    const val EXTRA_WIDGET_LON = "lich_widget_lon"

    /**
     * Xử lý nút bấm trên widget; trả true nếu intent là nút của
     * widget (provider không chuyển tiếp cho AppWidgetProvider nữa).
     * Trạng thái ngày RIÊNG theo appWidgetId: bấm ở widget nào chỉ
     * đổi và vẽ lại widget đó. Intent thiếu id (PendingIntent cũ của
     * bản 2008 còn treo sau cập nhật) kích hoạt vẽ lại mọi widget để
     * gắn PendingIntent mới có id; lần bấm sau có tác dụng.
     */
    fun xuLyNutBam(context: Context, intent: Intent): Boolean {
        val delta = when (intent.action) {
            ACTION_NGAY_TRUOC -> -1
            ACTION_NGAY_SAU -> 1
            ACTION_VE_HOM_NAY -> 0
            else -> return false
        }
        try {
            val appWidgetId = intent.getIntExtra(
                EXTRA_APP_WIDGET_ID,
                AppWidgetManager.INVALID_APPWIDGET_ID,
            )
            if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
                // PendingIntent cũ của 2008 thiếu id: vẽ lại mọi widget
                // để gắn PendingIntent mới, lần bấm sau có tác dụng
                // (không im lặng chết tới nhịp 30 phút).
                capNhatMoiWidget(context)
                return true
            }
            val lon = intent.getBooleanExtra(EXTRA_WIDGET_LON, false)
            val homNay = LichWidgetLogic.ngayHomNay()
            val prefs = context.getSharedPreferences(
                LichBaoNative.PREFS_WIDGET,
                Context.MODE_PRIVATE,
            )
            val moi = LichWidgetLogic.ngaySauNutBam(
                prefs.getString(LichWidgetLogic.khoaNgayDangXem(appWidgetId), null),
                prefs.getString(LichWidgetLogic.khoaNgayGoc(appWidgetId), null),
                homNay,
                delta,
            )
            prefs.edit()
                .putString(LichWidgetLogic.khoaNgayDangXem(appWidgetId), moi)
                .putString(LichWidgetLogic.khoaNgayGoc(appWidgetId), homNay)
                // Dọn khóa cũ dùng chung của 2008 nếu còn sót.
                .remove(LichBaoNative.KEY_NGAY_DANG_XEM)
                .remove(LichBaoNative.KEY_NGAY_GOC)
                // commit đồng bộ: tiến trình bị giết ngay sau bấm cũng
                // không mất trạng thái (apply async từng là rủi ro
                // widget tự nhảy về hôm nay / id tái dùng thừa hưởng +1).
                .commit()
            val manager = AppWidgetManager.getInstance(context)
            if (manager != null) capNhatMot(context, manager, appWidgetId, lon)
        } catch (e: Exception) {
            // Bấm nút lỗi không được làm crash tiến trình; nhịp cập
            // nhật 30 phút/mở app sẽ vẽ lại đúng.
        }
        return true
    }

    /** Xóa ngày đang xem của MỌI widget về hôm nay (cập nhật app). */
    fun veHomNay(context: Context) {
        val prefs = context.getSharedPreferences(
            LichBaoNative.PREFS_WIDGET,
            Context.MODE_PRIVATE,
        )
        val editor = prefs.edit()
        for (khoa in prefs.all.keys) {
            if (LichWidgetLogic.laKhoaTrangThaiWidget(khoa)) editor.remove(khoa)
        }
        editor.commit()
    }

    /** Widget bị gỡ khỏi màn hình chính: xóa trạng thái riêng của nó. */
    fun xoaTrangThai(context: Context, appWidgetIds: IntArray) {
        try {
            val editor = context.getSharedPreferences(
                LichBaoNative.PREFS_WIDGET,
                Context.MODE_PRIVATE,
            ).edit()
            for (id in appWidgetIds) {
                editor.remove(LichWidgetLogic.khoaNgayDangXem(id))
                editor.remove(LichWidgetLogic.khoaNgayGoc(id))
            }
            // commit đồng bộ: id tái dùng cùng ngày không thừa hưởng
            // ngày đang xem của widget vừa xóa.
            editor.commit()
        } catch (e: Exception) {
            // Dọn trạng thái lỗi không crash provider.
        }
    }

    /** Cập nhật mọi widget lớn + nhỏ đang đặt (ghi ảnh chụp/boot/nút). */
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
        val homNay = LichWidgetLogic.ngayHomNay()
        val prefs = context.getSharedPreferences(
            LichBaoNative.PREFS_WIDGET,
            Context.MODE_PRIVATE,
        )
        // Trạng thái RIÊNG của widget này; widget mới đặt chưa có
        // trạng thái → hôm nay, không thừa hưởng ngày của widget khác
        // hay khóa cũ dùng chung của bản 2008.
        val khoaDangXem = LichWidgetLogic.khoaNgayDangXem(appWidgetId)
        val khoaGoc = LichWidgetLogic.khoaNgayGoc(appWidgetId)
        val ngayXem = LichWidgetLogic.ngayDangXemHieuLuc(
            prefs.getString(khoaDangXem, null),
            prefs.getString(khoaGoc, null),
            homNay,
        )
        // Qua nửa đêm trạng thái cũ hết hiệu lực: ghi lại mốc hôm nay
        // để lần bấm ‹ › sau tính từ đúng ngày gốc; đồng thời dọn khóa
        // cũ dùng chung nếu còn sót từ 2008.
        if (prefs.getString(khoaGoc, null) != homNay ||
            prefs.getString(khoaDangXem, null) != ngayXem ||
            prefs.contains(LichBaoNative.KEY_NGAY_DANG_XEM) ||
            prefs.contains(LichBaoNative.KEY_NGAY_GOC)
        ) {
            prefs.edit()
                .putString(khoaDangXem, ngayXem)
                .putString(khoaGoc, homNay)
                .remove(LichBaoNative.KEY_NGAY_DANG_XEM)
                .remove(LichBaoNative.KEY_NGAY_GOC)
                .apply()
        }
        val muc = docMucTheoNgay(context, ngayXem)
        val options = try {
            manager.getAppWidgetOptions(appWidgetId)
        } catch (e: Exception) {
            null
        }
        val rongDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0) ?: 0
        val caoDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0) ?: 0

        val views = RemoteViews(
            context.packageName,
            if (lon) R.layout.widget_lich_lon else R.layout.widget_lich_nho,
        )
        if (lon) {
            dienBanLon(context, views, ngayXem, homNay, muc, rongDp, caoDp)
        } else {
            dienBanNho(context, views, ngayXem, homNay, muc)
        }
        dienNutChuyenNgay(context, views, appWidgetId, lon, ngayXem, homNay)

        val moApp = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(LichBaoNative.EXTRA_NGAY, ngayXem)
            // data riêng để không va chạm danh tính PendingIntent với
            // contentIntent thông báo lịch báo (cùng MainActivity).
            data = Uri.parse("tinhque://widget/$appWidgetId/mo")
        }
        val pi = PendingIntent.getActivity(
            context,
            appWidgetId,
            moApp,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        views.setOnClickPendingIntent(R.id.widget_goc, pi)
        views.setContentDescription(
            R.id.widget_goc,
            moTaNgay(ngayXem, muc, ngayXem == homNay),
        )
        manager.updateAppWidget(appWidgetId, views)
    }

    // ---- Nút ‹ › / Hôm nay ---------------------------------------------

    private fun dienNutChuyenNgay(
        context: Context,
        views: RemoteViews,
        appWidgetId: Int,
        lon: Boolean,
        ngayXem: String,
        homNay: String,
    ) {
        val provider = if (lon) {
            LichWidgetProviderLon::class.java
        } else {
            LichWidgetProviderNho::class.java
        }
        fun nut(action: String, ma: Int): PendingIntent {
            val intent = Intent(context, provider).apply {
                this.action = action
                putExtra(EXTRA_APP_WIDGET_ID, appWidgetId)
                putExtra(EXTRA_WIDGET_LON, lon)
                // data vào danh tính PendingIntent (extras thì không):
                // mỗi widget/nút một PendingIntent riêng, không va chạm.
                data = Uri.parse("tinhque://widget/$appWidgetId/$ma")
            }
            return PendingIntent.getBroadcast(
                context,
                appWidgetId * 10 + ma,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
        views.setOnClickPendingIntent(
            R.id.btn_ngay_truoc,
            nut(ACTION_NGAY_TRUOC, 1),
        )
        views.setOnClickPendingIntent(R.id.btn_ngay_sau, nut(ACTION_NGAY_SAU, 2))
        views.setOnClickPendingIntent(
            R.id.btn_hom_nay,
            nut(ACTION_VE_HOM_NAY, 3),
        )
        // Chạm biên ±30 thì mờ + khóa nút phía đó.
        datTrangThaiNut(
            views,
            R.id.btn_ngay_truoc,
            LichWidgetLogic.conNgayTruoc(ngayXem, homNay),
        )
        datTrangThaiNut(
            views,
            R.id.btn_ngay_sau,
            LichWidgetLogic.conNgaySau(ngayXem, homNay),
        )
        views.setViewVisibility(
            R.id.btn_hom_nay,
            if (ngayXem == homNay) View.GONE else View.VISIBLE,
        )
    }

    private fun datTrangThaiNut(views: RemoteViews, id: Int, bat: Boolean) {
        views.setBoolean(id, "setEnabled", bat)
        views.setFloat(id, "setAlpha", if (bat) 1f else 0.35f)
    }

    // ---- Điền nội dung -------------------------------------------------

    private fun dienBanLon(
        context: Context,
        views: RemoteViews,
        ngayXem: String,
        homNay: String,
        muc: JSONObject?,
        rongDp: Int,
        caoDp: Int,
    ) {
        val thu = chuoi(muc, "thu").ifEmpty { thuCuaNgay(ngayXem) }
        val thangNam = chuoi(muc, "thangNam").ifEmpty { thangNamCua(ngayXem) }
        views.setTextViewText(
            R.id.tv_dau_to,
            listOf(hoaDau(thu), chuanHoaThangNam(thangNam))
                .filter { it.isNotEmpty() }
                .joinToString(" · "),
        )
        views.setTextViewText(R.id.tv_so_ngay, soNgayCua(muc, ngayXem))
        // Cỡ tối thiểu 250dp: ẩn triện để âm lịch không bị bóp;
        // chiều cao dưới 125dp: ẩn dải giờ, giữ phần lõi tờ lịch.
        views.setViewVisibility(
            R.id.tv_trien,
            if (rongDp in 1 until 300) View.GONE else View.VISIBLE,
        )

        if (muc == null) {
            an(
                views, R.id.tv_am_lich, R.id.tv_can_chi, R.id.tv_vien_thuoc,
                R.id.tv_su_kien, R.id.tv_gio_tot,
            )
            views.setViewVisibility(R.id.tv_cap_nhat, View.VISIBLE)
            return
        }
        views.setViewVisibility(R.id.tv_cap_nhat, View.GONE)

        val amDayDu = chuoi(muc, "amDayDu").ifEmpty {
            chuoi(muc, "am", "amLich", "ngayAm")
                .let { if (it.isEmpty()) "" else "Âm lịch $it" }
        }
        datDong(views, R.id.tv_am_lich, amDayDu)
        val canChi = chuoi(muc, "canChi")
        datDong(
            views,
            R.id.tv_can_chi,
            if (canChi.isEmpty()) "" else "Ngày $canChi",
        )
        dienVienThuoc(context, views, muc, kemThan = true)
        datDong(views, R.id.tv_su_kien, chuoiHoacMang(muc, "suKien", "suKienNgay"))

        val gioNgan = chuoi(muc, "gioTotNgan")
            .ifEmpty { chuoiHoacMang(muc, "gioTot", "gioHoangDao") }
        if (gioNgan.isEmpty() || caoDp in 1 until 125) {
            views.setViewVisibility(R.id.tv_gio_tot, View.GONE)
        } else {
            views.setViewVisibility(R.id.tv_gio_tot, View.VISIBLE)
            views.setTextViewText(R.id.tv_gio_tot, "Giờ hoàng đạo: $gioNgan")
            // Nút Hôm nay chồng góc phải dải giờ khi xem ngày khác:
            // chừa chỗ cuối dòng và căn trái để chữ không chui dưới nút.
            val xemNgayKhac = ngayXem != homNay
            val matDo = context.resources.displayMetrics.density
            views.setViewPadding(
                R.id.tv_gio_tot,
                (10 * matDo).toInt(),
                (4 * matDo).toInt(),
                ((if (xemNgayKhac) 84 else 10) * matDo).toInt(),
                (4 * matDo).toInt(),
            )
            views.setInt(
                R.id.tv_gio_tot,
                "setGravity",
                if (xemNgayKhac) {
                    Gravity.START or Gravity.CENTER_VERTICAL
                } else {
                    Gravity.CENTER
                },
            )
        }
    }

    private fun dienBanNho(
        context: Context,
        views: RemoteViews,
        ngayXem: String,
        homNay: String,
        muc: JSONObject?,
    ) {
        val thu = chuoi(muc, "thu").ifEmpty { thuCuaNgay(ngayXem) }
        views.setTextViewText(R.id.tv_dau_to, hoaDau(thu))
        // Nút Hôm nay chồng góc trên phải khi xem ngày khác: dòng thứ
        // căn trái để không chui dưới nút.
        val xemNgayKhac = ngayXem != homNay
        views.setInt(
            R.id.tv_dau_to,
            "setGravity",
            if (xemNgayKhac) Gravity.START or Gravity.CENTER_VERTICAL else Gravity.CENTER,
        )
        val matDo = context.resources.displayMetrics.density
        views.setViewPadding(
            R.id.tv_dau_to,
            0,
            0,
            if (xemNgayKhac) (64 * matDo).toInt() else 0,
            0,
        )
        views.setTextViewText(R.id.tv_so_ngay, soNgayCua(muc, ngayXem))
        if (muc == null) {
            an(views, R.id.tv_am_lich, R.id.tv_vien_thuoc)
            views.setViewVisibility(R.id.tv_cap_nhat, View.VISIBLE)
            return
        }
        views.setViewVisibility(R.id.tv_cap_nhat, View.GONE)
        val am = chuoi(muc, "am", "amLich", "ngayAm")
        val canChi = chuoi(muc, "canChi")
        datDong(
            views,
            R.id.tv_am_lich,
            listOf(
                if (am.isEmpty()) "" else "Âm $am",
                canChi,
            ).filter { it.isNotEmpty() }.joinToString(" · "),
        )
        dienVienThuoc(context, views, muc, kemThan = false)
    }

    /**
     * Viên thuốc hoàng/hắc đạo: nền + chữ đổi theo loại ngày, chữ
     * ghi rõ "hoàng đạo"/"hắc đạo" (không dựa màu đơn độc). Bản lớn
     * kèm tên thần (vd "Thanh Long hoàng đạo") như mẫu.
     */
    private fun dienVienThuoc(
        context: Context,
        views: RemoteViews,
        muc: JSONObject,
        kemThan: Boolean,
    ) {
        val hoang = hoangDaoCua(muc)
        if (hoang == null) {
            views.setViewVisibility(R.id.tv_vien_thuoc, View.GONE)
            return
        }
        val than = if (kemThan) chuoi(muc, "thanNgay", "than") else ""
        val nhan = if (hoang) "hoàng đạo" else "hắc đạo"
        views.setViewVisibility(R.id.tv_vien_thuoc, View.VISIBLE)
        views.setTextViewText(
            R.id.tv_vien_thuoc,
            if (than.isEmpty()) {
                nhan.replaceFirstChar { it.uppercase(Locale.forLanguageTag("vi")) }
            } else {
                "$than $nhan"
            },
        )
        views.setInt(
            R.id.tv_vien_thuoc,
            "setBackgroundResource",
            if (hoang) {
                R.drawable.widget_vien_thuoc_hoang
            } else {
                R.drawable.widget_vien_thuoc_hac
            },
        )
        // Màu chữ viên thuốc tra @color theo values/values-night
        // của máy (cùng chế độ tối hệ thống mà launcher dùng để vẽ
        // nền viên thuốc).
        views.setTextColor(
            R.id.tv_vien_thuoc,
            context.getColor(
                if (hoang) {
                    R.color.widget_vien_thuoc_hoang_chu
                } else {
                    R.color.widget_vien_thuoc_hac_chu
                },
            ),
        )
    }

    private fun datDong(views: RemoteViews, id: Int, noiDung: String) {
        if (noiDung.isEmpty()) {
            views.setViewVisibility(id, View.GONE)
        } else {
            views.setViewVisibility(id, View.VISIBLE)
            views.setTextViewText(id, noiDung)
        }
    }

    private fun an(views: RemoteViews, vararg ids: Int) {
        for (id in ids) views.setViewVisibility(id, View.GONE)
    }

    /** Mô tả trợ năng cho thân widget (đọc màn hình). */
    private fun moTaNgay(ngayXem: String, muc: JSONObject?, laHomNay: Boolean): String {
        val thu = chuoi(muc, "thu").ifEmpty { thuCuaNgay(ngayXem) }
        val duong = chuoi(muc, "duong").ifEmpty { ngayDuongCua(ngayXem) }
        val am = chuoi(muc, "amDayDu")
        val canChi = chuoi(muc, "canChi")
        val hoang = muc?.let { hoangDaoCua(it) }
        val phan = mutableListOf<String>()
        phan += if (laHomNay) "Hôm nay, $thu $duong" else "${hoaDau(thu)} $duong"
        if (am.isNotEmpty()) phan += am
        if (canChi.isNotEmpty()) phan += "ngày $canChi"
        if (hoang != null) phan += if (hoang) "hoàng đạo" else "hắc đạo"
        phan += "Bấm để mở chi tiết ngày"
        return phan.joinToString(", ")
    }

    // ---- Đọc ảnh chụp --------------------------------------------------

    /** Mục của [ngay] trong ảnh chụp, hoặc null nếu không có/hỏng. */
    private fun docMucTheoNgay(context: Context, ngay: String): JSONObject? {
        val raw = context
            .getSharedPreferences(LichBaoNative.PREFS_WIDGET, Context.MODE_PRIVATE)
            .getString(LichBaoNative.KEY_ANH_CHUP_JSON, null) ?: return null
        return try {
            val danhSach = danhSachMuc(raw) ?: return null
            for (i in 0 until danhSach.length()) {
                val muc = danhSach.optJSONObject(i) ?: continue
                if (muc.optString("ngay") == ngay) return muc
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

    // ---- Ngày tháng tại chỗ (khi ảnh chụp thiếu mục) -------------------

    private fun soNgayCua(muc: JSONObject?, ngay: String): String {
        val tuAnhChup = muc?.optInt("soNgay", 0) ?: 0
        if (tuAnhChup in 1..31) return tuAnhChup.toString()
        val cal = LichWidgetLogic.lichUtc(ngay) ?: return ""
        return cal.get(Calendar.DAY_OF_MONTH).toString()
    }

    private fun thuCuaNgay(ngay: String): String {
        val cal = LichWidgetLogic.lichUtc(ngay) ?: return ""
        return when (cal.get(Calendar.DAY_OF_WEEK)) {
            Calendar.MONDAY -> "thứ Hai"
            Calendar.TUESDAY -> "thứ Ba"
            Calendar.WEDNESDAY -> "thứ Tư"
            Calendar.THURSDAY -> "thứ Năm"
            Calendar.FRIDAY -> "thứ Sáu"
            Calendar.SATURDAY -> "thứ Bảy"
            else -> "Chủ nhật"
        }
    }

    private fun thangNamCua(ngay: String): String {
        val cal = LichWidgetLogic.lichUtc(ngay) ?: return ""
        return "Tháng ${cal.get(Calendar.MONTH) + 1} · ${cal.get(Calendar.YEAR)}"
    }

    /** Hoa chữ đầu khi thứ đứng đầu dòng ("Thứ Bảy…", "Chủ nhật…"). */
    private fun hoaDau(chuoi: String): String =
        chuoi.replaceFirstChar { it.uppercase(Locale.forLanguageTag("vi")) }

    /**
     * Ảnh chụp cũ trên máy có thể còn "THÁNG 12 • 2026" cho tới lần
     * đồng bộ kế tiếp; chuẩn hóa về sentence case ngay khi vẽ.
     */
    private fun chuanHoaThangNam(thangNam: String): String =
        thangNam.replace("THÁNG", "Tháng").replace(" • ", " · ")

    private fun ngayDuongCua(ngay: String): String {
        val cal = LichWidgetLogic.lichUtc(ngay) ?: return ngay
        return "%d/%d/%d".format(
            cal.get(Calendar.DAY_OF_MONTH),
            cal.get(Calendar.MONTH) + 1,
            cal.get(Calendar.YEAR),
        )
    }
}
