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
 * Dữ liệu: phía Dart ghi "ảnh chụp" JSON ±37 ngày qua method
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
 * Sáng/tối: Hướng A khóa cứng một palette giấy dó sáng, không
 * values-night/colors_widget.xml; widget không tự đổi sang nâu
 * tối sau cập nhật RemoteViews (lỗi máy thật 13/12/2026).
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

    /** Bấm một ô dải tuần: nhảy tới ngày của ô đó (extra ngày). */
    const val ACTION_CHON_NGAY = "com.tinhque.tinhque.widget.CHON_NGAY"

    /** Extra ngày đích khi bấm ô dải tuần (yyyy-MM-dd). */
    const val EXTRA_NGAY_CHON = "lich_ngay_chon"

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
            ACTION_CHON_NGAY -> Int.MAX_VALUE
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
            val moi = if (delta == Int.MAX_VALUE) {
                // Ô dải tuần: nhảy thẳng ngày của ô, kẹp ±30 quanh
                // hôm nay; ngày hỏng thì về hôm nay.
                val chon = intent.getStringExtra(EXTRA_NGAY_CHON).orEmpty()
                if (LichWidgetLogic.lichUtc(chon) == null) {
                    homNay
                } else {
                    LichWidgetLogic.kepTrongKhoang(chon, homNay)
                }
            } else {
                LichWidgetLogic.ngaySauNutBam(
                    prefs.getString(LichWidgetLogic.khoaNgayDangXem(appWidgetId), null),
                    prefs.getString(LichWidgetLogic.khoaNgayGoc(appWidgetId), null),
                    homNay,
                    delta,
                )
            }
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
        val tatCaMuc = docTatCaMuc(context)
        val muc = tatCaMuc[ngayXem]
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
            dienBanLon(context, views, appWidgetId, ngayXem, homNay, muc, tatCaMuc, rongDp, caoDp)
        } else {
            dienBanNho(context, views, ngayXem, homNay, muc, rongDp, caoDp)
        }
        dienNutChuyenNgay(
            context, views, appWidgetId, lon, ngayXem, homNay, rongDp,
        )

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
        rongDp: Int,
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
        if (lon) {
            // Nút ↩ khổ hẹp (MT-04): cùng hành động về hôm nay.
            views.setOnClickPendingIntent(
                R.id.btn_hom_nay_rut,
                nut(ACTION_VE_HOM_NAY, 3),
            )
        }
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
        // Xem ngày khác nút Hôm nay quay về (MT-04): khổ lớn
        // <300dp rút biểu tượng ↩ 48dp để không ép tiêu đề xuống
        // dòng/cắt; khổ ≥300 và widget nhỏ giữ chữ đầy đủ.
        val xemNgayKhac = ngayXem != homNay
        val rutBieuTuong = lon && rongDp in 1 until 300
        views.setViewVisibility(
            R.id.btn_hom_nay,
            if (xemNgayKhac && !rutBieuTuong) {
                View.VISIBLE
            } else {
                View.GONE
            },
        )
        if (lon) {
            views.setViewVisibility(
                R.id.btn_hom_nay_rut,
                if (xemNgayKhac && rutBieuTuong) {
                    View.VISIBLE
                } else {
                    View.GONE
                },
            )
        }
    }

    private fun datTrangThaiNut(views: RemoteViews, id: Int, bat: Boolean) {
        views.setBoolean(id, "setEnabled", bat)
        views.setFloat(id, "setAlpha", if (bat) 1f else 0.35f)
    }

    // ---- Điền nội dung -------------------------------------------------

    private fun dienBanLon(
        context: Context,
        views: RemoteViews,
        appWidgetId: Int,
        ngayXem: String,
        homNay: String,
        muc: JSONObject?,
        tatCaMuc: Map<String, JSONObject>,
        rongDp: Int,
        caoDp: Int,
    ) {
        val fontScale = context.resources.configuration.fontScale
        val thu = hoaDau(
            chuoi(muc, "thu").ifEmpty { thuCuaNgay(ngayXem) },
        )
        val thangNam = chuanHoaThangNam(
            chuoi(muc, "thangNam").ifEmpty { thangNamCua(ngayXem) },
        )
        val calXem = LichWidgetLogic.lichUtc(ngayXem)
        val thang = (calXem?.get(Calendar.MONTH) ?: 0) + 1
        val nam = calXem?.get(Calendar.YEAR) ?: 0
        val thangNamRut = "Th.$thang/$nam"
        // MT-04: em hai dòng từ chuỗi thật một nguồn glyph trong
        // Logic; thuật toán chọn 1 dòng/ngắt cấu trúc/rút + trần
        // vật lý 14dp/sàn 12dp, hàng đầu cao theo nội dung nên
        // nút Hôm nay quay về không ép tiêu đề cắt dòng hai.
        val tang = LichWidgetLogic.tangLon(
            rongDp,
            caoDp,
            fontScale,
            xemNgayKhac = ngayXem != homNay,
            emDong1 = LichWidgetLogic.emThietKeTieuDe(thu),
            emDong2 = LichWidgetLogic.emThietKeTieuDe(thangNam),
            emDong2Rut = LichWidgetLogic.emThietKeTieuDe(thangNamRut),
        )
        views.setTextViewText(
            R.id.tv_dau_to,
            LichWidgetLogic.chuTieuDeLon(
                thu, thangNam, thangNamRut, tang.tieuDe,
            ),
        )
        // TalkBack luôn dạng đầy đủ dù hiển thị rút "Th.12/2026".
        views.setContentDescription(
            R.id.tv_dau_to,
            LichWidgetLogic.moTaTieuDeLon(thu, thang, nam),
        )
        // Dấu hiệu đang xem ngày khác: dòng đầu đổi đỏ son (nút
        // "Hôm nay"/↩ ở hàng đầu cũng hiện, xem dienNutChuyenNgay).
        views.setTextColor(
            R.id.tv_dau_to,
            context.getColor(
                if (ngayXem == homNay) R.color.widget_chu_phu
                else R.color.widget_do_son,
            ),
        )
        // Chừa bề ngang cho cụm nút phủ góc phải đúng số thuật
        // toán tiêu đề đã dùng (100 hôm nay; 148 ngày khác khổ
        // hẹp nút ↩; 172 ngày khác khổ rộng chữ "Hôm nay") để
        // tiêu đề không chui dưới nút ở cả hai dòng.
        val matDo = context.resources.displayMetrics.density
        views.setViewPadding(
            R.id.tv_dau_to, 0, 0,
            (tang.tieuDe.cheNutDp * matDo).toInt(), 0,
        )
        views.setTextViewText(R.id.tv_so_ngay, soNgayCua(muc, ngayXem))
        datCoChuBanLon(views, rongDp, caoDp, fontScale, tang)

        if (muc == null) {
            // Hết dữ liệu đệm: mời mở app, không hiện ngày cũ lặng lẽ.
            an(
                views, R.id.tv_am_lich, R.id.tv_can_chi, R.id.tv_vien_thuoc,
                R.id.tv_tiet_khi, R.id.tv_su_kien, R.id.dai_gio, R.id.dai_tuan,
                R.id.hang_vien_thuoc,
            )
            views.setViewVisibility(R.id.tv_cap_nhat, View.VISIBLE)
            return
        }
        views.setViewVisibility(R.id.tv_cap_nhat, View.GONE)

        val amNgan = chuoi(muc, "am", "amLich", "ngayAm")
        val amChu = chuoi(muc, "amChu")
        val amDayDu = when {
            amChu.isNotEmpty() -> "Âm lịch $amChu"
            else -> chuoi(muc, "amDayDu").ifEmpty {
                if (amNgan.isEmpty()) "" else "Âm lịch $amNgan"
            }
        }
        // Khổ hẹp: dạng rút "Âm 28/10" (tháng nhuận vẫn đủ chữ
        // "nhuận" trong amNgan) để không cắt nhãn nhuận.
        val nhanAm = LichWidgetLogic.nhanNgayAm(
            muc.optInt("amNgay", 0).takeIf { it in 1..30 }
                ?: amNgan.substringBefore("/").toIntOrNull() ?: 0,
        )
        val dongAm = if (tang.amRutGon && amNgan.isNotEmpty()) {
            "Âm $amNgan"
        } else {
            amDayDu
        }
        // Nhãn hoàng/hắc đạo LUÔN hiện (B1): viên thuốc, hoặc gộp
        // dòng can chi, hoặc gộp dòng âm lịch ở khổ sàn khi cả hai
        // dòng kia bị ngân sách dọc hy sinh.
        val nhanHoangHac = when (hoangDaoCua(muc)) {
            true -> "Hoàng đạo"
            false -> "Hắc đạo"
            null -> ""
        }
        // TalkBack đọc đúng số ngày + nhãn hoàng/hắc đạo (MT-01),
        // không phụ thuộc chữ hiển thị có bị gộp dòng hay không.
        views.setContentDescription(
            R.id.tv_so_ngay,
            LichWidgetLogic.moTaSoNgay(soNgayCua(muc, ngayXem), nhanHoangHac),
        )
        datDong(
            views,
            R.id.tv_am_lich,
            listOf(
                dongAm,
                nhanAm,
                if (tang.nhanGopDongAm) nhanHoangHac else "",
            ).filter { it.isNotEmpty() }
                .joinToString(" · "),
        )
        val canChi = chuoi(muc, "canChi")
        val canChiThang = chuoi(muc, "canChiThang")
        datDong(
            views,
            R.id.tv_can_chi,
            when {
                !tang.hienCanChiNgay -> ""
                canChi.isEmpty() ->
                    if (tang.hienVienThuoc) "" else nhanHoangHac
                tang.hienCanChiThang && canChiThang.isNotEmpty() ->
                    "Ngày $canChi · tháng $canChiThang"
                tang.hienVienThuoc -> "Ngày $canChi"
                nhanHoangHac.isEmpty() -> "Ngày $canChi"
                else -> "Ngày $canChi · $nhanHoangHac"
            },
        )
        if (tang.hienVienThuoc) {
            dienVienThuoc(
                context, views, muc,
                kemThan = tang.vienThuocKemThan,
            )
        } else {
            views.setViewVisibility(R.id.tv_vien_thuoc, View.GONE)
        }
        val tietKhi = chuoi(muc, "tietKhi")
        val tietHien = tang.hienTietKhi && tietKhi.isNotEmpty()
        datDong(
            views,
            R.id.tv_tiet_khi,
            if (tietHien) "Tiết $tietKhi" else "",
        )
        // Hàng viên thuốc ẩn HẲN khi cả viên lẫn tiết khí ẩn, để
        // marginTop 5dp không ăn ngân sách dọc (B1).
        val vienHien = tang.hienVienThuoc && hoangDaoCua(muc) != null
        views.setViewVisibility(
            R.id.hang_vien_thuoc,
            if (vienHien || tietHien) View.VISIBLE else View.GONE,
        )
        // Sự kiện: hôm đó trước, không có thì gần nhất sắp tới;
        // đúng 1 dòng + … (ellipsize trong layout).
        val suKien = chuoiHoacMang(muc, "suKien", "suKienNgay")
            .ifEmpty { chuoi(muc, "suKienGan") }
        datDong(
            views,
            R.id.tv_su_kien,
            if (tang.hienSuKien) suKien else "",
        )
        dienDaiGio(context, views, muc, ngayXem == homNay, rongDp, caoDp, fontScale)
        dienDaiTuan(context, views, appWidgetId, ngayXem, homNay, tatCaMuc, tang.hienDaiTuan)
    }

    /**
     * Dải Giờ hoàng đạo cố định đáy: 6 ô chi, khung gần nhất nổi
     * son kèm khoảng giờ. Chỉ ẩn ở khổ ngang cực thấp
     * ([LichWidgetLogic.hienDaiGio]) hoặc ảnh chụp cũ thiếu giờ.
     */
    private fun dienDaiGio(
        context: Context,
        views: RemoteViews,
        muc: JSONObject,
        laHomNay: Boolean,
        rongDp: Int,
        caoDp: Int,
        fontScale: Float,
    ) {
        val khung = LichWidgetLogic.khungGioTuChuoi(chuoi(muc, "gioTot"))
        if (khung.isEmpty() || !LichWidgetLogic.hienDaiGio(caoDp)) {
            views.setViewVisibility(R.id.dai_gio, View.GONE)
            return
        }
        views.setViewVisibility(R.id.dai_gio, View.VISIBLE)
        // Hẹp: nhãn rút "Giờ tốt" nhường bề ngang cho 6 ô (C2).
        val hep = rongDp in 1 until 320
        views.setTextViewText(
            R.id.tv_gio_nhan,
            if (hep) "Giờ tốt" else "Giờ hoàng đạo",
        )
        val ganNhat = LichWidgetLogic.khungGioGanNhat(
            khung,
            Calendar.getInstance().get(Calendar.HOUR_OF_DAY),
            laHomNay,
        )
        val ids = intArrayOf(
            R.id.tv_gio_0, R.id.tv_gio_1, R.id.tv_gio_2,
            R.id.tv_gio_3, R.id.tv_gio_4, R.id.tv_gio_5,
        )
        ids.forEachIndexed { i, id ->
            val k = khung.getOrNull(i)
            if (k == null) {
                views.setViewVisibility(id, View.GONE)
                return@forEachIndexed
            }
            views.setViewVisibility(id, View.VISIBLE)
            val noi = i == ganNhat
            // Ô nổi giữ đủ "Ngọ 11–13": RemoteViews không đặt được
            // layout_weight nên dùng minWidth tương đương weight 2,
            // nhân hệ số phóng chữ vật lý (N-a) để phóng 130% ở
            // rộng 250dp không cắt ô nổi; ô còn lại giờ rút
            // "Tý 23h" khi đủ rộng, hẹp chỉ tên chi.
            val matDo = context.resources.displayMetrics.density
            views.setInt(
                id,
                "setMinWidth",
                if (noi) {
                    (LichWidgetLogic.minWidthOGioNoi(rongDp, fontScale) *
                        matDo).toInt()
                } else {
                    0
                },
            )
            views.setTextViewText(
                id,
                when {
                    noi -> k.nhanDayDu
                    hep -> k.chi
                    else -> "${k.chi} ${k.tuGio}h"
                },
            )
            views.setInt(
                id,
                "setBackgroundResource",
                if (noi) R.drawable.widget_o_gio_son else R.drawable.widget_nut_trong,
            )
            views.setTextColor(
                id,
                context.getColor(
                    if (noi) R.color.widget_tren_do_son else R.color.widget_chu,
                ),
            )
        }
    }

    /**
     * Dải tuần T2–CN khi kéo 4×3: dương/âm từng ô, hôm nay nổi
     * son, ngày đang xem khác hôm nay viền son. Thiếu mục ngày nào
     * (ảnh chụp cũ ±30) thì ô đó chỉ hiện số dương suy tại chỗ.
     */
    private fun dienDaiTuan(
        context: Context,
        views: RemoteViews,
        appWidgetId: Int,
        ngayXem: String,
        homNay: String,
        tatCaMuc: Map<String, JSONObject>,
        hien: Boolean,
    ) {
        val tuan = if (hien) LichWidgetLogic.daiTuan(ngayXem, homNay) else emptyList()
        if (tuan.size != 7) {
            views.setViewVisibility(R.id.dai_tuan, View.GONE)
            return
        }
        views.setViewVisibility(R.id.dai_tuan, View.VISIBLE)
        val ids = intArrayOf(
            R.id.tv_tuan_0, R.id.tv_tuan_1, R.id.tv_tuan_2, R.id.tv_tuan_3,
            R.id.tv_tuan_4, R.id.tv_tuan_5, R.id.tv_tuan_6,
        )
        tuan.forEachIndexed { i, o ->
            val mucO = tatCaMuc[o.ngay]
            val soDuong = soNgayCua(mucO, o.ngay)
            val amNgay = mucO?.optInt("amNgay", 0) ?: 0
            // Ô tuần 2 dòng (B2): thứ / dương÷âm, nhường chiều
            // cao cho phần lõi khi kéo 4×3.
            views.setTextViewText(
                ids[i],
                "${o.thuNgan}\n$soDuong/${if (amNgay in 1..30) amNgay else "—"}",
            )
            views.setContentDescription(
                ids[i],
                LichWidgetLogic.moTaONgayTuan(o, soDuong),
            )
            views.setInt(
                ids[i],
                "setBackgroundResource",
                when {
                    o.laHomNay -> R.drawable.widget_o_tuan_hom_nay
                    o.laNgayXem -> R.drawable.widget_o_tuan_xem
                    else -> R.drawable.widget_nut_trong
                },
            )
            views.setTextColor(
                ids[i],
                context.getColor(
                    when {
                        o.laHomNay -> R.color.widget_tren_do_son
                        o.laNgayXem -> R.color.widget_do_son
                        else -> R.color.widget_chu
                    },
                ),
            )
            // Bấm ô nhảy tới ngày đó trên chính widget này (N2).
            val intent = Intent(context, LichWidgetProviderLon::class.java)
                .apply {
                    action = ACTION_CHON_NGAY
                    putExtra(EXTRA_APP_WIDGET_ID, appWidgetId)
                    putExtra(EXTRA_WIDGET_LON, true)
                    putExtra(EXTRA_NGAY_CHON, o.ngay)
                    data = Uri.parse("tinhque://widget/$appWidgetId/tuan$i")
                }
            views.setOnClickPendingIntent(
                ids[i],
                PendingIntent.getBroadcast(
                    context,
                    appWidgetId * 10 + 10 + i,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or
                        PendingIntent.FLAG_IMMUTABLE,
                ),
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
        // Nút ‹ › giữ ở mọi khổ kể cả 2×2 chuẩn (phản biện N3):
        // nền trong suốt + số ngày thu lại ở khổ sàn, dòng âm chừa
        // hai bên để chữ không chui dưới nút.
        views.setViewVisibility(R.id.btn_ngay_truoc, View.VISIBLE)
        views.setViewVisibility(R.id.btn_ngay_sau, View.VISIBLE)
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
            an(
                views, R.id.tv_am_lich, R.id.tv_vien_thuoc,
                R.id.tv_can_chi, R.id.tv_gio_gan,
            )
            views.setViewVisibility(R.id.tv_cap_nhat, View.VISIBLE)
            return
        }
        views.setViewVisibility(R.id.tv_cap_nhat, View.GONE)
        // 2×2 rút gọn: thứ + số lớn + âm chữ + nhãn hoàng/hắc đạo.
        // Nhãn tháng nhuận luôn hiện (amChu/amNgan đều mang "nhuận").
        val amChu = chuoi(muc, "amChu")
        val amNgan = chuoi(muc, "am", "amLich", "ngayAm")
        val nhanAm = LichWidgetLogic.nhanNgayAm(
            muc.optInt("amNgay", 0).takeIf { it in 1..30 }
                ?: amNgan.substringBefore("/").toIntOrNull() ?: 0,
        )
        val dongAm = when {
            amChu.isNotEmpty() ->
                if (amChu.contains("nhuận")) amChu else "$amChu âm"
            amNgan.isNotEmpty() -> "Âm $amNgan"
            else -> ""
        }
        datDong(
            views,
            R.id.tv_am_lich,
            listOf(dongAm, nhanAm).filter { it.isNotEmpty() }
                .joinToString(" · "),
        )
        if (rongDp in 1 until 150) {
            val matDoAm = context.resources.displayMetrics.density
            views.setViewPadding(
                R.id.tv_am_lich,
                (24 * matDoAm).toInt(), 0, (24 * matDoAm).toInt(), 0,
            )
            // Khổ sàn: viên thuốc thu padding ngang để hai mép
            // không chui dưới nút phủ 48dp hai bên (N-c).
            views.setViewPadding(
                R.id.tv_vien_thuoc,
                (6 * matDoAm).toInt(), (2 * matDoAm).toInt(),
                (6 * matDoAm).toInt(), (2 * matDoAm).toInt(),
            )
        }
        dienVienThuoc(context, views, muc, kemThan = false)
        // TalkBack số ngày + nhãn hoàng/hắc đạo (MT-01).
        views.setContentDescription(
            R.id.tv_so_ngay,
            LichWidgetLogic.moTaSoNgay(
                soNgayCua(muc, ngayXem),
                when (hoangDaoCua(muc)) {
                    true -> "Hoàng đạo"
                    false -> "Hắc đạo"
                    null -> ""
                },
            ),
        )
        // Kéo cao: thêm can chi + giờ tốt gần nhất.
        val moRong = LichWidgetLogic.nhoMoRong(
            caoDp,
            context.resources.configuration.fontScale,
        )
        val canChi = chuoi(muc, "canChi")
        datDong(
            views,
            R.id.tv_can_chi,
            if (moRong && canChi.isNotEmpty()) "Ngày $canChi" else "",
        )
        val khung = LichWidgetLogic.khungGioTuChuoi(chuoi(muc, "gioTot"))
        val ganNhat = LichWidgetLogic.khungGioGanNhat(
            khung,
            Calendar.getInstance().get(Calendar.HOUR_OF_DAY),
            ngayXem == homNay,
        )
        datDong(
            views,
            R.id.tv_gio_gan,
            if (moRong && ganNhat >= 0) {
                "Giờ tốt: ${khung[ganNhat].nhanDayDu}"
            } else {
                ""
            },
        )
    }

    /**
     * Đặt cỡ chữ THẬT theo kích thước widget. Không dựa
     * autoSizeTextType: launcher ColorOS bỏ qua thuộc tính đó nên
     * bản 2010 chữ âm lịch/viên thuốc bị ellipsis dù đã khai
     * autoSizeMinTextSize (máy thật 13/12/2026). Khổ thật đọc đúng
     * hướng màn hình ở capNhatMot (dọc minWidth×maxHeight, ngang
     * maxWidth×minHeight); bù phóng chữ qua
     * [LichWidgetLogic.buPhongChu].
     */
    private fun datCoChuBanLon(
        views: RemoteViews,
        rongDp: Int,
        caoDp: Int,
        fontScale: Float,
        tang: LichWidgetLogic.TangLon,
    ) {
        val hep = rongDp in 1 until 300
        val bu = LichWidgetLogic.buPhongChu(fontScale)
        // Cỡ chữ lấy từ cùng nguồn ngân sách dọc (coChuLon +
        // coAmSp của tang) để số học test khớp chữ thật trên máy.
        val coChu = LichWidgetLogic.coChuLon(rongDp, caoDp)
        fun co(id: Int, sp: Float) =
            views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, sp * bu)
        // Tiêu đề MT-04: cỡ danh nghĩa đã gồm trần bề ngang +
        // trần vật lý 14dp/sàn 12dp từ Logic, áp qua bù đúng một
        // lần ở co() — không nhân bù hai lần.
        co(R.id.tv_dau_to, tang.tieuDe.coDanhNghiaSp)
        // Số dương rất lớn trái; hộp 80dp + trần cỡ động 1,28em
        // (MT-01) trọn hai chữ số, thêm trần dọc chốt lõi giữa
        // (MT-04) glyph không vượt phần giữa ở phóng 200%.
        co(R.id.tv_so_ngay, tang.coSoNgaySp)
        co(R.id.tv_am_lich, tang.coAmSp)
        co(R.id.tv_can_chi, tang.coCanChiSp)
        co(R.id.tv_vien_thuoc, coChu.vienThuoc)
        co(R.id.tv_tiet_khi, coChu.vienThuoc)
        co(R.id.tv_su_kien, tang.coSuKienSp)
        co(R.id.tv_gio_nhan, coChu.gio)
        for (id in intArrayOf(
            R.id.tv_gio_0, R.id.tv_gio_1, R.id.tv_gio_2,
            R.id.tv_gio_3, R.id.tv_gio_4, R.id.tv_gio_5,
        )) {
            co(id, coChu.gio)
        }
        for (id in intArrayOf(
            R.id.tv_tuan_0, R.id.tv_tuan_1, R.id.tv_tuan_2, R.id.tv_tuan_3,
            R.id.tv_tuan_4, R.id.tv_tuan_5, R.id.tv_tuan_6,
        )) {
            co(id, coChu.tuan)
        }
        co(R.id.tv_cap_nhat, if (hep) 12f else 12.5f)
        co(R.id.btn_hom_nay, 13f)
        co(R.id.btn_hom_nay_rut, 20f)
        co(R.id.btn_ngay_truoc, 24f)
        co(R.id.btn_ngay_sau, 24f)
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
        val bu = LichWidgetLogic.buPhongChu(fontScale)
        fun co(id: Int, sp: Float) =
            views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, sp * bu)
        val san = hep && thap
        co(R.id.tv_dau_to, if (san) 10.5f else if (hep || thap) 11f else 13f)
        // Trần cỡ động khả dụng rộng − 64dp (MT-01): bậc cũ kẹp
        // theo glyph 1,28em, phóng lớn không cắt hai chữ số.
        co(
            R.id.tv_so_ngay,
            LichWidgetLogic.coSoNgayNho(rongDp, caoDp, fontScale),
        )
        co(R.id.tv_am_lich, if (san) 10f else if (hep || thap) 10.5f else 13f)
        co(
            R.id.tv_vien_thuoc,
            if (san) 10f else if (hep || thap) 10.5f else 12.5f,
        )
        co(R.id.tv_can_chi, 12.5f)
        co(R.id.tv_gio_gan, 12.5f)
        co(R.id.tv_cap_nhat, 11.5f)
        co(R.id.btn_hom_nay, 11.5f)
        co(R.id.btn_ngay_truoc, 20f)
        co(R.id.btn_ngay_sau, 20f)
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
    ) {
        val hoang = hoangDaoCua(muc)
        if (hoang == null) {
            views.setViewVisibility(R.id.tv_vien_thuoc, View.GONE)
            return
        }
        // Tên thần chỉ kèm khi tầng hiển thị cho phép (khổ đủ rộng/
        // cao); khổ hẹp viên thuốc còn "Hoàng đạo/Hắc đạo" một dòng.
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
        views.setContentDescription(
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
        // Màu chữ viên thuốc tra @color trong palette sáng duy
        // nhất (không values-night) nên khớp nền launcher vẽ.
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

    /** Mọi mục ảnh chụp theo khóa ngày; rỗng nếu thiếu/hỏng. */
    private fun docTatCaMuc(context: Context): Map<String, JSONObject> {
        val raw = context
            .getSharedPreferences(LichBaoNative.PREFS_WIDGET, Context.MODE_PRIVATE)
            .getString(LichBaoNative.KEY_ANH_CHUP_JSON, null) ?: return emptyMap()
        return try {
            val danhSach = danhSachMuc(raw) ?: return emptyMap()
            buildMap {
                for (i in 0 until danhSach.length()) {
                    val muc = danhSach.optJSONObject(i) ?: continue
                    val ngay = muc.optString("ngay")
                    if (ngay.isNotEmpty()) put(ngay, muc)
                }
            }
        } catch (e: Exception) {
            emptyMap()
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
