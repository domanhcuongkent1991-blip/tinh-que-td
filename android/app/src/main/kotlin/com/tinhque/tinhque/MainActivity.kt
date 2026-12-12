package com.tinhque.tinhque

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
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
        const val KEYSTORE = "AndroidKeyStore"
        const val KEY_ALIAS = "tinhque_ai_api_key_aes"
        const val PREFS_NAME = "tinhque_secure_store"
        const val KEY_CIPHERTEXT = "aiApiKey.ciphertext"
        const val KEY_IV = "aiApiKey.iv"
        const val TRANSFORMATION = "AES/GCM/NoPadding"
        const val GCM_TAG_BITS = 128
    }
}
