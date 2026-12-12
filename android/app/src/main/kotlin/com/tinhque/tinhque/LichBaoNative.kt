package com.tinhque.tinhque

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import org.json.JSONArray
import org.json.JSONObject

/**
 * Lõi lịch báo phía native (module Lịch, đợt 2+3).
 *
 * Phía Dart (làn A) gọi qua MethodChannel 'com.tinhque.tinhque/lich_bao'
 * (xem MainActivity). File này giữ phần dùng chung giữa kênh đó và
 * LichBaoBootReceiver: lưu mốc báo vào SharedPreferences, hủy alarm cũ,
 * đặt alarm mới.
 *
 * Quyết định kỹ thuật (đã chốt trong hợp đồng):
 * - Alarm KHÔNG exact: AlarmManager.setAndAllowWhileIdle(RTC_WAKEUP, ...)
 *   — không cần quyền USE_EXACT_ALARM (Play siết quyền này), đổi lại hệ
 *   thống có thể dời giờ báo trong cửa sổ tiết kiệm pin (Doze). Mốc báo
 *   lịch (giờ tốt, sự kiện) chịu được lệch ít phút.
 * - Mỗi mốc một PendingIntent broadcast explicit tới LichBaoReceiver,
 *   requestCode = id của mốc, FLAG_UPDATE_CURRENT | FLAG_IMMUTABLE.
 *   Danh tính PendingIntent gồm component + requestCode (extras không
 *   tính), nên hủy alarm cũ chỉ cần dựng lại đúng cặp đó.
 * - JSON bằng org.json có sẵn trong Android, không thêm dependency.
 */
object LichBaoNative {

    /**
     * Trần số alarm chờ gửi hệ thống: Android giới hạn ~500 alarm mỗi
     * app, vượt trần setAndAllowWhileIdle ném SecurityException. Phía
     * Dart đã cắt 400 mốc gần nhất; native cắt lại phòng bản Dart cũ
     * hoặc dữ liệu lưu từ bản trước còn quá trần.
     */
    const val TRAN_MOC_BAO = 400

    const val PREFS_BAO = "tinhque_lich_bao"
    const val KEY_MOC_JSON = "moc_json"
    const val PREFS_WIDGET = "tinhque_lich_widget"
    const val KEY_ANH_CHUP_JSON = "anh_chup_json"

    /**
     * Khóa trạng thái CŨ dùng chung của bản 2008 — không còn đọc, chỉ
     * còn để xóa khi đồng bộ. Trạng thái hiện tại riêng theo
     * appWidgetId, xem LichWidgetLogic.khoaNgayDangXem.
     */
    const val KEY_NGAY_DANG_XEM = "ngay_dang_xem"
    const val KEY_NGAY_GOC = "ngay_goc"

    /** Extra ngày mở app ('yyyy-MM-dd') đi kèm thông báo/widget. */
    const val EXTRA_NGAY = "lich_ngay"

    data class MocBao(
        val id: Int,
        val tieuDe: String,
        val noiDung: String,
        val thoiGianMs: Long,
        val ngayMo: String,
    )

    /**
     * Lưu danh sách mốc mới (ghi đè bản cũ, cắt trần [TRAN_MOC_BAO] mốc
     * gần nhất), hủy mọi alarm của danh sách cũ, rồi đặt alarm cho các
     * mốc còn ở tương lai. Trả false nếu không ghi được
     * SharedPreferences hoặc có alarm đặt/hủy lỗi (phía Dart báo người
     * dùng), không bao giờ ném lỗi ra ngoài.
     */
    fun datLichBao(context: Context, mocMoi: List<MocBao>): Boolean {
        val prefs = context.getSharedPreferences(PREFS_BAO, Context.MODE_PRIVATE)
        // Đọc id cũ TRƯỚC khi ghi đè để hủy alarm cũ theo đúng id đã lưu.
        val idCu = docMocDaLuu(context).map { it.id }
        val mocCat = mocMoi.sortedBy { it.thoiGianMs }.take(TRAN_MOC_BAO)
        val json = JSONArray()
        for (moc in mocCat) {
            json.put(
                JSONObject()
                    .put("id", moc.id)
                    .put("tieuDe", moc.tieuDe)
                    .put("noiDung", moc.noiDung)
                    .put("thoiGianMs", moc.thoiGianMs)
                    .put("ngayMo", moc.ngayMo),
            )
        }
        // commit() đồng bộ như kho khóa API: boot receiver phải đọc được
        // bản mới nhất kể cả khi tiến trình bị giết ngay sau đó.
        val ok = prefs.edit().putString(KEY_MOC_JSON, json.toString()).commit()
        if (!ok) return false
        var thanhCong = true
        for (id in idCu) {
            if (!huyAlarm(context, id)) thanhCong = false
        }
        if (!datAlarmChoMocTuongLai(context, mocCat)) thanhCong = false
        return thanhCong
    }

    /**
     * Đặt lại alarm từ moc_json đã lưu (sau BOOT_COMPLETED /
     * MY_PACKAGE_REPLACED — alarm bị hệ thống xóa khi tắt máy/cập nhật).
     * Trả false nếu có alarm lỗi; không ném lỗi (boot receiver không
     * được crash).
     */
    fun datLaiTuLuuTru(context: Context): Boolean =
        datAlarmChoMocTuongLai(context, docMocDaLuu(context))

    /** Đọc moc_json đã lưu; dữ liệu hỏng/thiếu thì trả danh sách rỗng. */
    fun docMocDaLuu(context: Context): List<MocBao> {
        val raw = context.getSharedPreferences(PREFS_BAO, Context.MODE_PRIVATE)
            .getString(KEY_MOC_JSON, null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            buildList {
                for (i in 0 until arr.length()) {
                    val o = arr.optJSONObject(i) ?: continue
                    add(
                        MocBao(
                            id = o.optInt("id"),
                            tieuDe = o.optString("tieuDe"),
                            noiDung = o.optString("noiDung"),
                            thoiGianMs = o.optLong("thoiGianMs"),
                            ngayMo = o.optString("ngayMo"),
                        ),
                    )
                }
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    /**
     * Đặt alarm cho tối đa [TRAN_MOC_BAO] mốc tương lai gần nhất. Từng
     * alarm bọc try/catch riêng: một mốc lỗi (vd SecurityException khi
     * chạm trần hệ thống) không chặn các mốc còn lại và không làm
     * crash boot receiver. Trả false nếu có mốc lỗi.
     */
    private fun datAlarmChoMocTuongLai(
        context: Context,
        danhSach: List<MocBao>,
    ): Boolean {
        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                ?: return false
        val bayGio = System.currentTimeMillis()
        val mocTuongLai = danhSach
            .filter { it.thoiGianMs > bayGio }
            .sortedBy { it.thoiGianMs }
            .take(TRAN_MOC_BAO)
        var thanhCong = true
        for (moc in mocTuongLai) {
            try {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    moc.thoiGianMs,
                    pendingIntentChoMoc(context, moc),
                )
            } catch (e: Exception) {
                thanhCong = false
            }
        }
        return thanhCong
    }

    private fun huyAlarm(context: Context, id: Int): Boolean {
        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                ?: return false
        return try {
            // Dựng PendingIntent cùng danh tính (component + requestCode
            // = id); extras không tham gia danh tính nên không cần điền.
            val intent = Intent(context, LichBaoReceiver::class.java)
            val pi = PendingIntent.getBroadcast(
                context,
                id,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            alarmManager.cancel(pi)
            pi.cancel()
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun pendingIntentChoMoc(context: Context, moc: MocBao): PendingIntent {
        val intent = Intent(context, LichBaoReceiver::class.java).apply {
            putExtra("id", moc.id)
            putExtra("tieuDe", moc.tieuDe)
            putExtra("noiDung", moc.noiDung)
            putExtra("ngayMo", moc.ngayMo)
        }
        return PendingIntent.getBroadcast(
            context,
            moc.id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /**
     * Lưu ảnh chụp dữ liệu lịch cho widget rồi cập nhật mọi widget đang
     * đặt trên màn hình chính. Trả false nếu không ghi được.
     */
    fun ghiAnhChupWidget(context: Context, json: String): Boolean {
        // Ảnh chụp mới (mở app đồng bộ) = cập nhật mới: widget về
        // hôm nay, bỏ ngày đang xem dở bằng nút ‹ ›.
        val prefs = context.getSharedPreferences(PREFS_WIDGET, Context.MODE_PRIVATE)
        val editor = prefs.edit().putString(KEY_ANH_CHUP_JSON, json)
        // Xóa trạng thái của MỌI widget (khóa riêng theo appWidgetId)
        // lẫn khóa cũ dùng chung của bản 2008.
        for (khoa in prefs.all.keys) {
            if (LichWidgetLogic.laKhoaTrangThaiWidget(khoa)) editor.remove(khoa)
        }
        val ok = editor.commit()
        if (!ok) return false
        return try {
            LichWidget.capNhatMoiWidget(context)
            true
        } catch (e: Exception) {
            false
        }
    }
}
