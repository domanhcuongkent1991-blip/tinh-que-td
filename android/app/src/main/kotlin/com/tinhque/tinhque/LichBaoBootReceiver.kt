package com.tinhque.tinhque

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Đặt lại alarm lịch báo + vẽ lại widget sau khi máy khởi động xong
 * (BOOT_COMPLETED) hoặc app vừa được cập nhật (MY_PACKAGE_REPLACED).
 * Cả hai sự kiện đều làm hệ thống xóa alarm đã đặt trước đó. Đổi
 * ngày/giờ/múi giờ (DATE_CHANGED/TIME_SET/TIMEZONE_CHANGED) chỉ vẽ
 * lại widget để qua nửa đêm widget tự về hôm nay.
 *
 * Lưu ý ROM (ColorOS trên realme): app bị "đóng băng"/tắt tự khởi động
 * trong cài đặt pin thì BOOT_COMPLETED không tới — phía Dart có method
 * moCaiDatPin để hướng người dùng mở cài đặt pin.
 */
class LichBaoBootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            // Đổi ngày/giờ/múi giờ: chỉ vẽ lại widget (tự về hôm nay
            // nhờ LichWidgetLogic), không đụng alarm lịch báo.
            Intent.ACTION_DATE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> {
                try {
                    LichWidget.capNhatMoiWidget(context)
                } catch (e: Exception) {
                    // Widget tự cập nhật theo updatePeriodMillis dự phòng.
                }
            }
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            -> {
                // Cập nhật app xong: widget về hôm nay.
                if (intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
                    try {
                        LichWidget.veHomNay(context)
                    } catch (e: Exception) {
                        // Qua nửa đêm trạng thái cũng tự hết hiệu lực.
                    }
                }
                // Hai việc độc lập, từng việc bọc riêng: đặt alarm lỗi
                // (vd chạm trần alarm hệ thống) không được làm crash
                // receiver và không chặn vẽ lại widget, và ngược lại.
                try {
                    LichBaoNative.datLaiTuLuuTru(context)
                } catch (e: Exception) {
                    // Mở app lại sẽ đồng bộ đặt lại toàn bộ.
                }
                try {
                    LichWidget.capNhatMoiWidget(context)
                } catch (e: Exception) {
                    // Widget tự cập nhật theo updatePeriodMillis dự phòng.
                }
            }
        }
    }
}
