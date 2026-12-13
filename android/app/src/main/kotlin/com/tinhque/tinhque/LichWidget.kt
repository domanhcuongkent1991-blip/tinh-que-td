package com.tinhque.tinhque

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.net.Uri
import android.os.Bundle
import android.util.TypedValue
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
 * Sáng/tối: mẫu duyệt giữ nền kem giấy dó cả trên nền sáng và tối,
 * nên values-night dùng cùng palette sáng; widget không tự đổi
 * sang nâu tối sau cập nhật RemoteViews (lỗi máy thật 13/12/2026).
 * Phông Noto đóng gói qua style values-v26 (API 26+), máy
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
            LichWidget.capNhatMot(
                context, appWidgetManager, appWidgetId, lon = true,
                optionsSanCo = newOptions,
            )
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
            LichWidget.capNhatMot(
                context, appWidgetManager, appWidgetId, lon = false,
                optionsSanCo = newOptions,
            )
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
        optionsSanCo: Bundle? = null,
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
        // Ưu tiên bundle launcher vừa truyền trong
        // onAppWidgetOptionsChanged; đọc lại từ manager có thể
        // nhận options cũ một nhịp trên một số launcher.
        val options = optionsSanCo ?: try {
            manager.getAppWidgetOptions(appWidgetId)
        } catch (e: Exception) {
            null
        }
        // Options là khoảng kích thước hai hướng màn hình, không
        // phải cặp rộng/cao hiện tại: dọc = minWidth×maxHeight,
        // ngang = maxWidth×minHeight (xem LichWidgetLogic). Đọc
        // minHeight làm chiều cao dọc từng ẩn mất dải giờ khi
        // widget đang kéo cao trên realme/ColorOS.
        val kichThuoc = LichWidgetLogic.kichThuocHienTai(
            minWidth = options?.getInt(
                AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0,
            ) ?: 0,
            minHeight = options?.getInt(
                AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0,
            ) ?: 0,
            maxWidth = options?.getInt(
                AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, 0,
            ) ?: 0,
            maxHeight = options?.getInt(
                AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0,
            ) ?: 0,
            ngangManHinh = context.resources.configuration.orientation ==
                Configuration.ORIENTATION_LANDSCAPE,
            rongMacDinh = if (lon) 250 else 110,
            caoMacDinh = if (lon) 130 else 110,
        )
        val rongDp = kichThuoc.rongDp
        val caoDp = kichThuoc.caoDp

        val views = RemoteViews(
            context.packageName,
            if (lon) R.layout.widget_lich_lon else R.layout.widget_lich_nho,
        )
        if (lon) {
            dienBanLon(context, views, ngayXem, homNay, muc, rongDp, caoDp)
        } else {
            dienBanNho(context, views, ngayXem, homNay, muc, rongDp, caoDp)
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
        datCoChuBanLon(
            views, rongDp, caoDp,
            context.resources.configuration.fontScale,
            context.resources.displayMetrics.density,
        )
        // Triện chồng góc, không bóp cột chữ; chỉ ẩn khi cực hẹp.
        val coTrien = LichWidgetLogic.hienTrien(rongDp, caoDp)
        views.setViewVisibility(
            R.id.tv_trien,
            if (coTrien) View.VISIBLE else View.GONE,
        )
        // Triện ẩn thì dòng âm dùng trọn cột, không chừa 14dp.
        val matDoAm = context.resources.displayMetrics.density
        views.setViewPadding(
            R.id.tv_am_lich, 0, 0,
            if (coTrien) (14 * matDoAm).toInt() else 0, 0,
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

        val amNgan = chuoi(muc, "am", "amLich", "ngayAm")
        val amDayDu = chuoi(muc, "amDayDu").ifEmpty {
            amNgan.let { if (it.isEmpty()) "" else "Âm lịch $it" }
        }
        // Khổ hẹp dưới 320dp: dạng rút "Âm 30/12 nhuận" giữ đủ
        // nghĩa tháng nhuận trong 2 dòng; dạng đầy đủ cần 3 dòng
        // và bị maxLines cắt mất chữ "nhuận" (soát lại 2011).
        datDong(
            views,
            R.id.tv_am_lich,
            if ((rongDp in 1 until 320 || (rongDp in 320 until 340 && caoDp in 1 until 170)) &&
                amNgan.isNotEmpty()) {
                "Âm $amNgan"
            } else {
                amDayDu
            },
        )
        val canChi = chuoi(muc, "canChi")
        val suKien = chuoiHoacMang(muc, "suKien", "suKienNgay")
        // Ngân sách chiều cao (soát độc lập 2011): phần giữa chỉ
        // còn khoảng caoDp-78dp. Thấp mà có sự kiện thì ẩn dòng
        // can chi phụ và sự kiện còn 1 dòng, giữ âm lịch + viên
        // thuốc + dải giờ không bị kẹp; cao dần mới mở 2-3 dòng.
        datDong(
            views,
            R.id.tv_can_chi,
            if (canChi.isEmpty() || (suKien.isNotEmpty() && caoDp in 1 until 220) ||
                (caoDp in 1 until 190 && rongDp in 1 until 320)) {
                ""
            } else {
                "Ngày $canChi"
            },
        )
        dienVienThuoc(context, views, muc, kemThan = true, rongDp = rongDp, caoDp = caoDp)
        views.setInt(
            R.id.tv_su_kien,
            "setMaxLines",
            when {
                caoDp >= 220 && rongDp >= 320 -> 3
                caoDp >= 205 -> 2
                else -> 1
            },
        )
        datDong(views, R.id.tv_su_kien, suKien)

        val gioNgan = chuoi(muc, "gioTotNgan")
            .ifEmpty { chuoiHoacMang(muc, "gioTot", "gioHoangDao") }
        if (gioNgan.isEmpty() || !LichWidgetLogic.hienDaiGio(caoDp)) {
            views.setViewVisibility(R.id.tv_gio_tot, View.GONE)
        } else {
            views.setViewVisibility(R.id.tv_gio_tot, View.VISIBLE)
            views.setTextViewText(R.id.tv_gio_tot, "Giờ hoàng đạo: $gioNgan")
            // Nút Hôm nay chồng góc phải dải giờ khi xem ngày khác:
            // chừa chỗ cuối dòng và căn trái để chữ không chui dưới nút.
            val xemNgayKhac = ngayXem != homNay
            val matDo = context.resources.displayMetrics.density
            val demDoc = if (caoDp in 1 until 190) 2 else 4
            views.setViewPadding(
                R.id.tv_gio_tot,
                (10 * matDo).toInt(),
                (demDoc * matDo).toInt(),
                ((if (xemNgayKhac) 84 else 10) * matDo).toInt(),
                (demDoc * matDo).toInt(),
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
        rongDp: Int,
        caoDp: Int,
    ) {
        datCoChuBanNho(views, rongDp, caoDp, context.resources.configuration.fontScale)
        // Khổ sàn dưới 150dp cả hai chiều: vòng nút ‹ › chồng lên
        // dòng âm lịch căn giữa (soát vòng năm 2011) nên ẩn nút;
        // kéo widget lớn hơn là nút hiện lại, bấm thân vẫn mở app.
        val anNut = rongDp in 1 until 130 ||
            (rongDp in 1 until 150 && caoDp in 1 until 150)
        views.setViewVisibility(
            R.id.btn_ngay_truoc, if (anNut) View.GONE else View.VISIBLE,
        )
        views.setViewVisibility(
            R.id.btn_ngay_sau, if (anNut) View.GONE else View.VISIBLE,
        )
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
            if (xemNgayKhac) (54 * matDo).toInt() else 0,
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
                // Khổ sàn 110dp bỏ can chi để viên thuốc không bị
                // kẹp; can chi vẫn có trong chi tiết ngày.
                if (rongDp in 1 until 150 || caoDp in 1 until 150) "" else canChi,
            ).filter { it.isNotEmpty() }.joinToString(" · "),
        )
        if (rongDp in 1 until 150 || caoDp in 1 until 150) {
            views.setViewPadding(
                R.id.tv_am_lich,
                (6 * matDo).toInt(), 0, (6 * matDo).toInt(), 0,
            )
        }
        dienVienThuoc(context, views, muc, kemThan = false)
    }

    /**
     * Đặt cỡ chữ THẬT theo kích thước widget. Không dựa
     * autoSizeTextType: launcher ColorOS bỏ qua thuộc tính đó nên
     * bản 2010 chữ âm lịch/viên thuốc bị ellipsis dù đã khai
     * autoSizeMinTextSize (máy thật 13/12/2026).
     *
     * Bề ngang quyết định cột chữ: ở 250dp cột chữ còn khoảng
     * 103dp sau padding/nút/số ngày, nên hạ cỡ và để xuống dòng;
     * 300-339dp cỡ trung gian, từ 340dp giữ cỡ mẫu. Chiều cao
     * thấp hạ cỡ tiếp để phần giữa không bị kẹp; kéo cao thì tăng
     * nhẹ số/chữ để nội dung không bé lại giữa khoảng trống.
     */
    private fun datCoChuBanLon(
        views: RemoteViews,
        rongDp: Int,
        caoDp: Int,
        fontScale: Float,
        matDo: Float,
    ) {
        val hep = rongDp in 1 until 300
        val vua = rongDp in 300 until 340
        val thap = caoDp in 1 until 170
        // Dải 170–189 vẫn dùng cỡ thấp cho chữ phụ: nhảy cỡ ngay tại
        // 170 từng làm tràn đúng chiều cao 2 hàng ô của nhiều máy.
        val vuaThap = caoDp in 1 until 190
        val cao = caoDp >= 190
        // Bù phóng chữ hệ thống có trần: sp tự nhân fontScale nên
        // không bù thì hình học dp đứng yên mà chữ dài thêm, vượt
        // maxLines và cắt lặng. Sàn 0,5 bù đủ tới phóng chữ 2,0× trong widget cố định.
        val bu = (1f / fontScale.coerceAtLeast(1f)).coerceIn(0.5f, 1f)
        fun co(id: Int, sp: Float) =
            views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, sp * bu)
        // Thấp: thu padding dọc để phần giữa đủ chỗ ở khổ tối thiểu.
        val demDoc = if (vuaThap) 4 else 8
        views.setViewPadding(
            R.id.widget_noi_dung,
            (10 * matDo).toInt(),
            (demDoc * matDo).toInt(),
            (10 * matDo).toInt(),
            (demDoc * matDo).toInt(),
        )
        co(R.id.tv_dau_to, if (vuaThap) 11f else if (hep) 12.5f else 13.5f)
        co(R.id.tv_so_ngay, if (thap) 38f else if (hep) 46f else 54f)
        co(
            R.id.tv_am_lich,
            if (hep && vuaThap) 12.5f else if (vuaThap) 13f else if (hep) 13.5f else if (vua) 16f else if (cao) 18f else 17f,
        )
        co(R.id.tv_can_chi, if (vuaThap || hep) 11.5f else 13.5f)
        co(R.id.tv_vien_thuoc, if (vuaThap || hep) 11f else 13f)
        co(R.id.tv_su_kien, if (vuaThap) 10.5f else if (hep) 12f else 12.5f)
        co(R.id.tv_gio_tot, if (vuaThap || hep) 10.5f else 12.5f)
        co(R.id.tv_cap_nhat, if (hep) 12f else 12.5f)
        // Triện/nút cũng bù phóng chữ, không đè nhau ở fontScale lớn.
        co(R.id.tv_trien, 12.5f)
        co(R.id.btn_hom_nay, 12.5f)
        co(R.id.btn_ngay_truoc, 20f)
        co(R.id.btn_ngay_sau, 20f)
    }

    /** Cỡ chữ widget nhỏ theo kích thước thật; bù fontScale có trần. */
    private fun datCoChuBanNho(
        views: RemoteViews,
        rongDp: Int,
        caoDp: Int,
        fontScale: Float,
    ) {
        val hep = rongDp in 1 until 130
        val thap = caoDp in 1 until 130
        val cao = caoDp >= 180
        val bu = (1f / fontScale.coerceAtLeast(1f)).coerceIn(0.5f, 1f)
        fun co(id: Int, sp: Float) =
            views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, sp * bu)
        co(R.id.tv_dau_to, if (hep || thap) 11f else 13f)
        co(R.id.tv_so_ngay, if (hep || thap) 20f else if (cao) 56f else 48f)
        co(R.id.tv_am_lich, if (hep || thap) 10f else 12.5f)
        co(R.id.tv_vien_thuoc, if (hep || thap) 10.5f else 12.5f)
        co(R.id.tv_cap_nhat, 11.5f)
        co(R.id.btn_hom_nay, 11.5f)
        co(R.id.btn_ngay_truoc, 20f)
        co(R.id.btn_ngay_sau, 20f)
        // Âm lịch nhỏ khổ hẹp/thấp được 3 dòng để không mất can chi
        // tháng nhuận; khổ thường giữ 2 dòng như mẫu.
        views.setInt(
            R.id.tv_am_lich,
            "setMaxLines",
            if (hep || thap) 3 else 2,
        )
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
        rongDp: Int = 0,
        caoDp: Int = 0,
    ) {
        val hoang = hoangDaoCua(muc)
        if (hoang == null) {
            views.setViewVisibility(R.id.tv_vien_thuoc, View.GONE)
            return
        }
        // Khổ hẹp + thấp: bỏ tên thần, viên thuốc còn một dòng
        // "Hoàng đạo/Hắc đạo" để ngân sách chiều cao vừa khổ tối
        // thiểu; tên thần vẫn có trong chi tiết ngày khi bấm vào.
        val boThan = rongDp in 1 until 320 && caoDp in 1 until 190
        val than = if (kemThan && !boThan) chuoi(muc, "thanNgay", "than") else ""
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
        // Màu chữ viên thuốc tra @color; values-night giữ cùng
        // palette giấy dó sáng như mẫu nên màu tra trong tiến trình
        // app khớp nền viên thuốc launcher vẽ, cả khi máy tối.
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
