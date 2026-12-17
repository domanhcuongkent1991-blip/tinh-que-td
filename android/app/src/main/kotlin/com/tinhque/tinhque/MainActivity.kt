package com.tinhque.tinhque

import android.Manifest
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.os.Bundle
import android.provider.Settings
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Kho an toàn cho khóa API người dùng nhập (channel phía Dart:
 * lib/core/settings/secure_api_key_store.dart).
 *
 * Thiết kế: khóa AES-256 sinh và nằm trong Android Keystore (không xuất
 * ra được, không yêu cầu khóa màn hình/vân tay để tránh khóa API bị vô
 * hiệu khi người dùng đổi cách khóa máy). Khóa API được mã hóa
 * AES/GCM/NoPadding (thẻ xác thực 128 bit, IV ngẫu nhiên do hệ thống
 * sinh mỗi lần ghi); chỉ ciphertext + IV (Base64) nằm trong
 * SharedPreferences riêng của app. Ghi bằng commit() đồng bộ và kiểm
 * kết quả, để phía Dart chỉ xóa bản chữ thường cũ sau khi bản mã hóa
 * đã thật sự xuống đĩa.
 *
 * KHÔNG log khóa API, ciphertext hay IV ở bất kỳ đâu; lỗi trả về Dart
 * chỉ gồm mã + thông điệp chung, không kèm dữ liệu.
 */
class MainActivity : FlutterActivity() {

    /**
     * Ngày ('yyyy-MM-dd') app được mở từ thông báo lịch báo / widget,
     * lấy từ extra 'lich_ngay'. Phía Dart đọc một lần qua method
     * layNgayMoApp rồi giá trị bị xóa, tránh nhảy ngày lặp lại.
     */
    private var ngayMoApp: String? = null

    /**
     * Result của xinQuyenThongBao đang chờ hộp thoại hệ thống; hoàn tất
     * trong onRequestPermissionsResult với kết quả thật người dùng chọn.
     */
    private var ketQuaXinQuyenCho: MethodChannel.Result? = null

    /**
     * Ảnh đang chờ quyền WRITE_EXTERNAL_STORAGE (chỉ API 24–28,
     * MT-06): giữ bytes/tên/thư mục + Result để ghi tiếp trong
     * onRequestPermissionsResult.
     */
    private var anhChoQuyen: Triple<ByteArray, String, String>? = null
    private var ketQuaLuuAnhCho: MethodChannel.Result? = null

    /**
     * File bài luận đang chờ hộp SAF chọn nơi lưu (xuất file
     * giai đoạn 1): giữ bytes + Result, ghi tiếp trong
     * onActivityResult khi người dùng chọn xong.
     */
    private var bytesXuatChoSaf: ByteArray? = null
    private var ketQuaXuatSafCho: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ngayMoApp = intent?.getStringExtra(LichBaoNative.EXTRA_NGAY)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        intent.getStringExtra(LichBaoNative.EXTRA_NGAY)?.let { ngayMoApp = it }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "readApiKey" -> result.success(readApiKey())
                    "writeApiKey" -> {
                        val value = call.argument<String>("value")
                        if (value.isNullOrEmpty()) {
                            result.error("bad_args", "Thiếu giá trị khóa API.", null)
                        } else {
                            writeApiKey(value)
                            result.success(null)
                        }
                    }
                    "deleteApiKey" -> {
                        deleteApiKey()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                // Thông điệp chung, không kèm nội dung khóa/ciphertext.
                result.error("secure_store_error", "Kho an toàn gặp lỗi.", null)
            }
        }

        // Kênh lịch báo + widget (module Lịch đợt 2+3). Hợp đồng với phía
        // Dart: mọi method trả bool (trừ layNgayMoApp trả String?), lỗi
        // nội bộ trả false thay vì ném qua kênh để Dart xử lý một kiểu.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_LICH_BAO,
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "datLichBao" -> result.success(datLichBao(call.argument("moc")))
                    // Tự hoàn tất result: có thể phải chờ hộp thoại quyền.
                    "xinQuyenThongBao" -> xinQuyenThongBao(result)
                    "moCaiDatPin" -> result.success(moCaiDatPin())
                    "moCaiDatThongBao" -> result.success(moCaiDatThongBao())
                    "ghiAnhChupWidget" -> {
                        val json = call.argument<String>("json")
                        result.success(
                            !json.isNullOrEmpty() &&
                                LichBaoNative.ghiAnhChupWidget(this, json),
                        )
                    }
                    "layNgayMoApp" -> {
                        val ngay = ngayMoApp
                        ngayMoApp = null
                        result.success(ngay)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                if (call.method == "xinQuyenThongBao") {
                    // Tránh hoàn tất hai lần nếu callback quyền tới sau.
                    ketQuaXinQuyenCho = null
                }
                if (call.method == "layNgayMoApp") {
                    result.success(null)
                } else {
                    result.success(false)
                }
            }
        }

        // Kênh lưu ảnh vào thư viện (MT-06). Hợp đồng Dart:
        // lib/core/luu_anh/luu_anh_thu_vien.dart. Trả map
        // {trangThai: da_luu|can_quyen|loi}; lỗi nội bộ trả "loi"
        // để Dart lưu dự phòng, không ném qua kênh.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_LUU_ANH,
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "luuAnhPng" -> luuAnhPng(
                        call.argument<ByteArray>("bytes"),
                        call.argument<String>("tenFile"),
                        call.argument<String>("thuMuc"),
                        result,
                    )
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.success(mapOf("trangThai" to "loi"))
            }
        }

        // Kênh xuất file bài luận (giai đoạn 1). Hợp đồng Dart:
        // lib/tuvi/xuat_file/xuat_file_native.dart. luuSaf mở
        // hộp SAF ACTION_CREATE_DOCUMENT rồi ghi mode "wt",
        // đọc lại kích thước + DISPLAY_NAME; chiaSeText mở
        // share sheet ACTION_SEND text/plain. Lỗi nội bộ trả
        // trạng thái lỗi, không ném qua kênh, không log nội dung.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_XUAT_FILE,
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "luuSaf" -> luuSaf(
                        call.argument<ByteArray>("bytes"),
                        call.argument<String>("tenFile"),
                        call.argument<String>("mime"),
                        result,
                    )
                    "chiaSeText" -> result.success(
                        chiaSeText(
                            call.argument<String>("noiDung"),
                            call.argument<String>("tieuDe"),
                        ),
                    )
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                if (call.method == "luuSaf") {
                    result.success(mapOf("trangThai" to "loi"))
                } else {
                    result.success(false)
                }
            }
        }
    }

    /**
     * Mở hộp SAF chọn nơi lưu file bài luận. Người dùng chọn
     * thư mục + tên, không cần quyền lưu trữ; file còn sau gỡ
     * app. Hủy hộp = "huy", không ghi gì.
     */
    private fun luuSaf(
        bytes: ByteArray?,
        tenFile: String?,
        mime: String?,
        result: MethodChannel.Result,
    ) {
        if (bytes == null || bytes.isEmpty() || tenFile.isNullOrBlank() ||
            mime.isNullOrBlank()
        ) {
            result.success(mapOf("trangThai" to "loi"))
            return
        }
        // Lượt trước còn chờ picker: từ chối lượt mới, không
        // cướp picker/URI của lượt đang chờ.
        if (ketQuaXuatSafCho != null) {
            result.success(mapOf("trangThai" to "loi"))
            return
        }
        bytesXuatChoSaf = bytes
        ketQuaXuatSafCho = result
        try {
            val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = mime
                putExtra(Intent.EXTRA_TITLE, tenFile)
            }
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQUEST_XUAT_SAF)
        } catch (e: Exception) {
            bytesXuatChoSaf = null
            ketQuaXuatSafCho = null
            result.success(mapOf("trangThai" to "loi"))
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?,
    ) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_XUAT_SAF) return
        val bytes = bytesXuatChoSaf
        val result = ketQuaXuatSafCho
        bytesXuatChoSaf = null
        ketQuaXuatSafCho = null
        if (result == null) return
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null || bytes == null) {
            result.success(mapOf("trangThai" to "huy"))
            return
        }
        // Ghi + query provider (có thể là đám mây chậm) trên
        // luồng nền, tránh đơ/ANR luồng chính.
        Thread {
            val ketQua = ghiFileSaf(uri, bytes)
            runOnUiThread { result.success(ketQua) }
        }.start()
    }

    /**
     * Ghi bytes vào URI SAF mode "wt" (cắt ngắn file cũ nếu
     * người dùng chọn ghi đè), rồi đọc lại kích thước +
     * DISPLAY_NAME thật. Không đọc được thì vẫn trả "da_luu"
     * kèm kichThuoc/tenThat null để Dart báo chưa xác minh,
     * không báo thành công chắc.
     */
    private fun ghiFileSaf(uri: Uri, bytes: ByteArray): Map<String, Any?> {
        // Ghi + đọc lại trên luồng nền ở onActivityResult;
        // hàm này chỉ lo ghi/xóa dở/đọc lại.
        val out = try {
            contentResolver.openOutputStream(uri, "wt")
        } catch (e: Exception) {
            null
        }
        if (out == null) {
            // Mở stream hỏng trước khi cắt ngắn: document có
            // thể là file cũ người dùng chọn ghi đè — KHÔNG xóa.
            return mapOf("trangThai" to "loi", "fileDoDaXoa" to true)
        }
        try {
            out.use { o ->
                o.write(bytes)
                o.flush()
            }
        } catch (e: Exception) {
            // Đã mở + ghi dở thật: thử xóa file cụt chứa nội dung.
            return mapOf(
                "trangThai" to "loi",
                "fileDoDaXoa" to xoaFileDo(uri),
            )
        }
        // Ghi xong: lỗi đọc lại không biến thành "chưa lưu" —
        // trả da_luu + null để Dart báo chưa xác minh.
        var tenThat: String? = null
        var kichThuoc: Long? = null
        try {
            contentResolver.query(
                uri,
                arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE),
                null,
                null,
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val iTen = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (iTen >= 0 && !cursor.isNull(iTen)) {
                        tenThat = cursor.getString(iTen)
                    }
                    val iSize = cursor.getColumnIndex(OpenableColumns.SIZE)
                    if (iSize >= 0 && !cursor.isNull(iSize)) {
                        kichThuoc = cursor.getLong(iSize)
                    }
                }
            }
        } catch (e: Exception) {
            // Giữ null: Dart báo chưa xác minh.
        }
        return mapOf(
            "trangThai" to "da_luu",
            "tenThat" to tenThat,
            "kichThuoc" to kichThuoc,
        )
    }

    /** Thử xóa file dở tại URI SAF; true khi đã xóa được. */
    private fun xoaFileDo(uri: Uri): Boolean {
        return try {
            android.provider.DocumentsContract.deleteDocument(
                contentResolver,
                uri,
            )
        } catch (e: Exception) {
            false
        }
    }

    /** Mở share sheet chia sẻ text thuần; true khi đã mở. */
    private fun chiaSeText(noiDung: String?, tieuDe: String?): Boolean {
        if (noiDung.isNullOrEmpty()) return false
        return try {
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, noiDung)
            }
            startActivity(
                Intent.createChooser(intent, tieuDe ?: "Chia sẻ bài luận"),
            )
            true
        } catch (e: Exception) {
            false
        }
    }

    /**
     * Nhận danh sách mốc từ Dart: [{id, tieuDe, noiDung, thoiGianMs,
     * ngayMo}]. Số qua kênh Flutter có thể là Int hoặc Long tùy độ lớn
     * nên đọc qua Number.
     */
    private fun datLichBao(raw: Any?): Boolean {
        val danhSach = raw as? List<*> ?: return false
        val moc = danhSach.mapNotNull { phanTu ->
            val m = phanTu as? Map<*, *> ?: return@mapNotNull null
            val id = (m["id"] as? Number)?.toInt() ?: return@mapNotNull null
            val thoiGianMs = (m["thoiGianMs"] as? Number)?.toLong()
                ?: return@mapNotNull null
            LichBaoNative.MocBao(
                id = id,
                tieuDe = m["tieuDe"] as? String ?: "",
                noiDung = m["noiDung"] as? String ?: "",
                thoiGianMs = thoiGianMs,
                ngayMo = m["ngayMo"] as? String ?: "",
            )
        }
        return LichBaoNative.datLichBao(this, moc)
    }

    /**
     * SDK 33+: xin quyền POST_NOTIFICATIONS runtime nếu chưa có. Đã có
     * quyền (hoặc SDK < 33, thông báo không cần quyền runtime) thì trả
     * true ngay; chưa có thì hiện hộp thoại và CHỜ người dùng chọn rồi
     * mới hoàn tất [result] trong onRequestPermissionsResult — không
     * trả trạng thái trước hộp thoại nữa.
     */
    private fun xinQuyenThongBao(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33) {
            result.success(true)
            return
        }
        val daCo = checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        if (daCo) {
            result.success(true)
            return
        }
        // Lần xin trước còn chờ (hiếm): khép nó bằng false để phía Dart
        // không treo, lần xin mới này giữ result mới nhất.
        ketQuaXinQuyenCho?.success(false)
        ketQuaXinQuyenCho = result
        requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            REQUEST_POST_NOTIFICATIONS,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_WRITE_EXTERNAL) {
            val anh = anhChoQuyen
            val ketQua = ketQuaLuuAnhCho
            anhChoQuyen = null
            ketQuaLuuAnhCho = null
            val duocCap = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            if (anh != null && ketQua != null) {
                ketQua.success(
                    mapOf(
                        "trangThai" to if (duocCap && ghiAnhCu(anh.first, anh.second, anh.third)) {
                            "da_luu"
                        } else {
                            "can_quyen"
                        },
                    ),
                )
            }
            return
        }
        if (requestCode != REQUEST_POST_NOTIFICATIONS) return
        val result = ketQuaXinQuyenCho ?: return
        ketQuaXinQuyenCho = null
        result.success(
            grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED,
        )
    }

    /** Mở cài đặt tối ưu pin (ColorOS hay chặn alarm/tự khởi động). */
    private fun moCaiDatPin(): Boolean {
        return try {
            startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            true
        } catch (e: Exception) {
            moChiTietApp()
        }
    }

    /** Mở cài đặt thông báo của app (API 26+), cũ hơn thì chi tiết app. */
    private fun moCaiDatThongBao(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                startActivity(
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, packageName),
                )
                return true
            } catch (e: Exception) {
                // Rơi xuống chi tiết app bên dưới.
            }
        }
        return moChiTietApp()
    }

    private fun moChiTietApp(): Boolean {
        return try {
            startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.fromParts("package", packageName, null),
                ),
            )
            true
        } catch (e: Exception) {
            false
        }
    }


    /**
     * Lưu PNG vào Pictures/<thuMuc> hiện trong thư viện ảnh.
     * API 29+: MediaStore RELATIVE_PATH, không cần quyền.
     * API 24–28: cần WRITE_EXTERNAL_STORAGE (manifest khai
     * maxSdkVersion=28); chưa có thì xin runtime rồi ghi tiếp
     * trong onRequestPermissionsResult, từ chối trả "can_quyen".
     */
    private fun luuAnhPng(
        bytes: ByteArray?,
        tenFile: String?,
        thuMuc: String?,
        result: MethodChannel.Result,
    ) {
        if (bytes == null || bytes.isEmpty() || tenFile.isNullOrBlank() ||
            thuMuc.isNullOrBlank()
        ) {
            result.success(mapOf("trangThai" to "loi"))
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            result.success(
                mapOf(
                    "trangThai" to if (ghiAnhMediaStore(bytes, tenFile, thuMuc)) {
                        "da_luu"
                    } else {
                        "loi"
                    },
                ),
            )
            return
        }
        val daCo = checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) ==
            PackageManager.PERMISSION_GRANTED
        if (daCo) {
            result.success(
                mapOf(
                    "trangThai" to if (ghiAnhCu(bytes, tenFile, thuMuc)) {
                        "da_luu"
                    } else {
                        "loi"
                    },
                ),
            )
            return
        }
        // Lần chờ trước còn treo (hiếm): khép bằng can_quyen.
        ketQuaLuuAnhCho?.success(mapOf("trangThai" to "can_quyen"))
        anhChoQuyen = Triple(bytes, tenFile, thuMuc)
        ketQuaLuuAnhCho = result
        requestPermissions(
            arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
            REQUEST_WRITE_EXTERNAL,
        )
    }

    /** API 29+: ghi qua MediaStore, IS_PENDING tránh ảnh dở hiện ra. */
    private fun ghiAnhMediaStore(
        bytes: ByteArray,
        tenFile: String,
        thuMuc: String,
    ): Boolean {
        val resolver = contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, tenFile)
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(
                MediaStore.Images.Media.RELATIVE_PATH,
                Environment.DIRECTORY_PICTURES + "/" + thuMuc,
            )
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = resolver.insert(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            values,
        ) ?: return false
        return try {
            val out = resolver.openOutputStream(uri) ?: return false
            out.use { it.write(bytes) }
            values.clear()
            values.put(MediaStore.Images.Media.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
            true
        } catch (e: Exception) {
            // Xóa bản ghi dở để thư viện không hiện ảnh hỏng.
            try {
                resolver.delete(uri, null, null)
            } catch (_: Exception) {
            }
            false
        }
    }

    /** API 24–28 (đã có quyền): ghi file Pictures/<thuMuc> + quét. */
    private fun ghiAnhCu(
        bytes: ByteArray,
        tenFile: String,
        thuMuc: String,
    ): Boolean {
        return try {
            @Suppress("DEPRECATION")
            val goc = Environment.getExternalStoragePublicDirectory(
                Environment.DIRECTORY_PICTURES,
            )
            val dir = File(goc, thuMuc)
            if (!dir.exists()) dir.mkdirs()
            val file = File(dir, tenFile)
            FileOutputStream(file).use { it.write(bytes) }
            MediaScannerConnection.scanFile(
                this,
                arrayOf(file.absolutePath),
                arrayOf("image/png"),
                null,
            )
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun prefs() = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    private fun readApiKey(): String? {
        val p = prefs()
        val ciphertext = p.getString(KEY_CIPHERTEXT, null) ?: return null
        val iv = p.getString(KEY_IV, null) ?: return null
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(
            Cipher.DECRYPT_MODE,
            getOrCreateKey(),
            GCMParameterSpec(GCM_TAG_BITS, Base64.decode(iv, Base64.NO_WRAP)),
        )
        val plain = cipher.doFinal(Base64.decode(ciphertext, Base64.NO_WRAP))
        return String(plain, Charsets.UTF_8)
    }

    private fun writeApiKey(value: String) {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateKey())
        val ciphertext = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
        val ok = prefs().edit()
            .putString(KEY_CIPHERTEXT, Base64.encodeToString(ciphertext, Base64.NO_WRAP))
            .putString(KEY_IV, Base64.encodeToString(cipher.iv, Base64.NO_WRAP))
            .commit()
        check(ok) { "Không ghi được kho an toàn." }
    }

    private fun deleteApiKey() {
        val ok = prefs().edit()
            .remove(KEY_CIPHERTEXT)
            .remove(KEY_IV)
            .commit()
        check(ok) { "Không xóa được kho an toàn." }
        // Xóa luôn khóa mã hóa trong Keystore (best-effort: ciphertext đã
        // mất thì khóa còn lại cũng không giải được gì; lần ghi sau sẽ
        // sinh khóa mới).
        try {
            val keyStore = KeyStore.getInstance(KEYSTORE).apply { load(null) }
            if (keyStore.containsAlias(KEY_ALIAS)) keyStore.deleteEntry(KEY_ALIAS)
        } catch (e: Exception) {
            // Bỏ qua có chủ ý — xem chú thích trên.
        }
    }

    private fun getOrCreateKey(): SecretKey {
        val keyStore = KeyStore.getInstance(KEYSTORE).apply { load(null) }
        (keyStore.getEntry(KEY_ALIAS, null) as? KeyStore.SecretKeyEntry)
            ?.let { return it.secretKey }
        val generator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES,
            KEYSTORE,
        )
        generator.init(
            KeyGenParameterSpec.Builder(
                KEY_ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return generator.generateKey()
    }

    private companion object {
        const val CHANNEL = "com.tinhque.tinhque/secure_store"
        const val CHANNEL_LICH_BAO = "com.tinhque.tinhque/lich_bao"
        const val REQUEST_POST_NOTIFICATIONS = 1001
        const val CHANNEL_LUU_ANH = "com.tinhque.tinhque/luu_anh"
        const val CHANNEL_XUAT_FILE = "com.tinhque.tinhque/xuat_file"
        const val REQUEST_XUAT_SAF = 1003
        const val REQUEST_WRITE_EXTERNAL = 1002
        const val KEYSTORE = "AndroidKeyStore"
        const val KEY_ALIAS = "tinhque_ai_api_key_aes"
        const val PREFS_NAME = "tinhque_secure_store"
        const val KEY_CIPHERTEXT = "aiApiKey.ciphertext"
        const val KEY_IV = "aiApiKey.iv"
        const val TRANSFORMATION = "AES/GCM/NoPadding"
        const val GCM_TAG_BITS = 128
    }
}
