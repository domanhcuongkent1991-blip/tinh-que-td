package com.tinhque.tinhque

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

/**
 * Nhận alarm lịch báo (do LichBaoNative đặt) và hiện thông báo.
 *
 * Dùng framework Notification.Builder + NotificationChannel, KHÔNG dùng
 * NotificationCompat (không thêm dependency). minSdk 24 nên kênh thông
 * báo chỉ tạo từ SDK 26; dưới 26 dùng Builder cũ + priority.
 *
 * Bấm thông báo mở MainActivity kèm extra 'lich_ngay' = ngayMo để phía
 * Dart nhảy tới đúng ngày (đọc qua method layNgayMoApp).
 */
class LichBaoReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("id", 0)
        val tieuDe = intent.getStringExtra("tieuDe").orEmpty()
            .ifEmpty { "Tinh Quẻ" }
        val noiDung = intent.getStringExtra("noiDung").orEmpty()
        val ngayMo = intent.getStringExtra("ngayMo").orEmpty()

        // SDK 33+: chưa được cấp POST_NOTIFICATIONS thì notify() bị hệ
        // thống bỏ qua lặng lẽ (và một số ROM ghi log lỗi) — kiểm trước.
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }

        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                ?: return

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // createNotificationChannel gọi lại nhiều lần vô hại: kênh đã
            // có thì hệ thống giữ nguyên cài đặt người dùng đã chỉnh.
            val kenh = NotificationChannel(
                KENH_ID,
                "Nhắc việc & giỗ",
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply {
                description = "Nhắc sự kiện, ngày giỗ, rằm, mùng một và tiết khí đã hẹn"
            }
            manager.createNotificationChannel(kenh)
        }

        val moApp = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(LichBaoNative.EXTRA_NGAY, ngayMo)
        }
        val contentIntent = PendingIntent.getActivity(
            context,
            id,
            moApp,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, KENH_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
                .setPriority(Notification.PRIORITY_DEFAULT)
        }
        val thongBao = builder
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(tieuDe)
            .setContentText(noiDung)
            .setStyle(Notification.BigTextStyle().bigText(noiDung))
            .setAutoCancel(true)
            .setContentIntent(contentIntent)
            .setColor(0xFFA93226.toInt()) // đỏ son Hướng 1
            .build()

        manager.notify(id, thongBao)
    }

    private companion object {
        const val KENH_ID = "lich_bao"
    }
}
