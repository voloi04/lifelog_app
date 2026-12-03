package com.lifelog.lifelog_app

import android.content.ContentValues
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val DEVICE_CHANNEL = "lifelog/device_bridge"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canAuthenticateBiometrics" -> {
                        val manager = BiometricManager.from(this)
                        val authenticators = BiometricManager.Authenticators.BIOMETRIC_STRONG or
                            BiometricManager.Authenticators.BIOMETRIC_WEAK
                        val status = manager.canAuthenticate(authenticators)
                        result.success(status == BiometricManager.BIOMETRIC_SUCCESS)
                    }

                    "authenticateBiometrics" -> {
                        val title = call.argument<String>("title") ?: "Mở khóa LifeLog"
                        val subtitle = call.argument<String>("subtitle")
                            ?: "Chạm cảm biến vân tay để mở ứng dụng"
                        val negativeButton = call.argument<String>("negativeButton")
                            ?: "Dùng mã PIN"

                        val manager = BiometricManager.from(this)
                        val authenticators = BiometricManager.Authenticators.BIOMETRIC_STRONG or
                            BiometricManager.Authenticators.BIOMETRIC_WEAK
                        if (manager.canAuthenticate(authenticators) != BiometricManager.BIOMETRIC_SUCCESS) {
                            result.success(false)
                            return@setMethodCallHandler
                        }

                        var replied = false
                        val executor = ContextCompat.getMainExecutor(this)
                        val prompt = BiometricPrompt(
                            this,
                            executor,
                            object : BiometricPrompt.AuthenticationCallback() {
                                override fun onAuthenticationSucceeded(
                                    authResult: BiometricPrompt.AuthenticationResult
                                ) {
                                    super.onAuthenticationSucceeded(authResult)
                                    if (!replied) {
                                        replied = true
                                        result.success(true)
                                    }
                                }

                                override fun onAuthenticationError(
                                    errorCode: Int,
                                    errString: CharSequence
                                ) {
                                    super.onAuthenticationError(errorCode, errString)
                                    if (!replied) {
                                        replied = true
                                        result.success(false)
                                    }
                                }

                                override fun onAuthenticationFailed() {
                                    super.onAuthenticationFailed()
                                    // Hệ thống tự cho thử lại vân tay; không kết thúc sớm
                                }
                            }
                        )

                        val promptInfo = BiometricPrompt.PromptInfo.Builder()
                            .setTitle(title)
                            .setSubtitle(subtitle)
                            .setNegativeButtonText(negativeButton)
                            .setAllowedAuthenticators(authenticators)
                            .build()

                        runOnUiThread {
                            try {
                                prompt.authenticate(promptInfo)
                            } catch (_: Exception) {
                                if (!replied) {
                                    replied = true
                                    result.success(false)
                                }
                            }
                        }
                    }

                    "saveMediaToGallery" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val fileName = call.argument<String>("fileName")
                            ?: "lifelog_${System.currentTimeMillis()}.jpg"
                        val mimeType = call.argument<String>("mimeType") ?: "image/jpeg"
                        val isVideo = call.argument<Boolean>("isVideo") ?: false

                        if (bytes == null || bytes.isEmpty()) {
                            result.error("EMPTY_BYTES", "Dữ liệu tệp trống", null)
                            return@setMethodCallHandler
                        }

                        try {
                            val savedPath = saveBytesToMediaStore(
                                bytes = bytes,
                                fileName = fileName,
                                mimeType = mimeType,
                                isVideo = isVideo
                            )
                            result.success(savedPath)
                        } catch (e: Exception) {
                            result.error("SAVE_FAILED", e.message ?: "Không thể lưu tệp", null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun saveBytesToMediaStore(
        bytes: ByteArray,
        fileName: String,
        mimeType: String,
        isVideo: Boolean
    ): String {
        val albumFolder = if (isVideo) {
            "${Environment.DIRECTORY_MOVIES}/LifeLog"
        } else {
            "${Environment.DIRECTORY_PICTURES}/LifeLog"
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val collection = if (isVideo) {
                MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            } else {
                MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            }
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, albumFolder)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val resolver = applicationContext.contentResolver
            val uri = resolver.insert(collection, values)
                ?: throw IllegalStateException("Không tạo được mục MediaStore")
            try {
                resolver.openOutputStream(uri)?.use { out ->
                    out.write(bytes)
                    out.flush()
                } ?: throw IllegalStateException("Không mở được luồng ghi tệp")
                values.clear()
                values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            } catch (e: Exception) {
                resolver.delete(uri, null, null)
                throw e
            }
            return "$albumFolder/$fileName"
        } else {
            @Suppress("DEPRECATION")
            val baseDir = Environment.getExternalStoragePublicDirectory(
                if (isVideo) Environment.DIRECTORY_MOVIES else Environment.DIRECTORY_PICTURES
            )
            val targetDir = File(baseDir, "LifeLog")
            if (!targetDir.exists()) targetDir.mkdirs()
            val targetFile = File(targetDir, fileName)
            FileOutputStream(targetFile).use { out ->
                out.write(bytes)
                out.flush()
            }
            MediaScannerConnection.scanFile(
                applicationContext,
                arrayOf(targetFile.absolutePath),
                arrayOf(mimeType),
                null
            )
            return targetFile.absolutePath
        }
    }
}
