package com.lifelog.lifelog_app

import android.content.ContentValues
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.media.ExifInterface
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.speech.tts.TextToSpeech
import java.util.Locale
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.max
import kotlin.math.roundToInt
import kotlin.math.sin
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val DEVICE_CHANNEL = "lifelog/device_bridge"
    }

    private var textToSpeech: TextToSpeech? = null
    private var ttsReady: Boolean = false
    private var pendingSpeechText: String? = null
    private var pendingSpeechRate: Float = 0.92f
    private var pendingSpeechLocale: String = "vi-VN"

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

                    "saveFileToDownloads" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val fileName = call.argument<String>("fileName")
                            ?: "lifelog_backup_${System.currentTimeMillis()}.json"
                        val mimeType = call.argument<String>("mimeType") ?: "application/json"

                        if (bytes == null || bytes.isEmpty()) {
                            result.error("EMPTY_BYTES", "Dữ liệu tệp trống", null)
                            return@setMethodCallHandler
                        }

                        try {
                            val savedPath = saveBytesToDownloads(
                                bytes = bytes,
                                fileName = fileName,
                                mimeType = mimeType
                            )
                            result.success(savedPath)
                        } catch (e: Exception) {
                            result.error("SAVE_DOWNLOAD_FAILED", e.message ?: "Không thể lưu vào Downloads", null)
                        }
                    }

                    "playFeedbackSound" -> {
                        val kind = call.argument<String>("kind") ?: "ting"
                        playSynthChimeAsync(kind)
                        result.success(true)
                    }

                    "compressImageForCloud" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val maxDim = call.argument<Int>("maxDim") ?: 960
                        val maxBytes = call.argument<Int>("maxBytes") ?: 460000
                        if (bytes == null || bytes.isEmpty()) {
                            result.success(null)
                            return@setMethodCallHandler
                        }
                        try {
                            val compressed = compressAvatarHd(bytes, maxDim, maxBytes)
                            result.success(compressed)
                        } catch (_: Exception) {
                            result.success(null)
                        }
                    }

                    "speakText" -> {
                        val text = (call.argument<String>("text") ?: "").trim()
                        val rate = (call.argument<Double>("speechRate") ?: 0.92).toFloat()
                            .coerceIn(0.45f, 1.5f)
                        val languageTag = (call.argument<String>("languageTag") ?: "vi-VN").trim()
                            .ifEmpty { "vi-VN" }
                        if (text.isEmpty()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        speakTextNative(text, rate, languageTag)
                        result.success(true)
                    }

                    "stopSpeaking" -> {
                        pendingSpeechText = null
                        try {
                            textToSpeech?.stop()
                        } catch (_: Exception) {}
                        result.success(true)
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

    private fun saveBytesToDownloads(
        bytes: ByteArray,
        fileName: String,
        mimeType: String
    ): String {
        val folder = "${Environment.DIRECTORY_DOWNLOADS}/LifeLog"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, folder)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            val resolver = applicationContext.contentResolver
            val uri = resolver.insert(collection, values)
                ?: throw IllegalStateException("Không tạo được tệp trong Downloads")
            try {
                resolver.openOutputStream(uri)?.use { out ->
                    out.write(bytes)
                    out.flush()
                } ?: throw IllegalStateException("Không mở được luồng ghi tệp Downloads")
                values.clear()
                values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                resolver.update(uri, values, null, null)
            } catch (e: Exception) {
                resolver.delete(uri, null, null)
                throw e
            }
            return "$folder/$fileName"
        } else {
            @Suppress("DEPRECATION")
            val baseDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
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
            return "$folder/$fileName"
        }
    }

    private fun compressAvatarHd(
        bytes: ByteArray,
        maxDim: Int,
        maxBytes: Int
    ): ByteArray {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        val rawLongest = max(bounds.outWidth, bounds.outHeight)
        var sampleSize = 1
        while (rawLongest / (sampleSize * 2) >= maxDim * 2) {
            sampleSize *= 2
        }

        val decodeOpts = BitmapFactory.Options().apply { inSampleSize = sampleSize }
        var bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size, decodeOpts)
            ?: return bytes

        // Giữ đúng hướng xoay ảnh theo EXIF của camera điện thoại
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            try {
                val exif = ExifInterface(ByteArrayInputStream(bytes))
                val orientation = exif.getAttributeInt(
                    ExifInterface.TAG_ORIENTATION,
                    ExifInterface.ORIENTATION_NORMAL
                )
                val degrees = when (orientation) {
                    ExifInterface.ORIENTATION_ROTATE_90 -> 90f
                    ExifInterface.ORIENTATION_ROTATE_180 -> 180f
                    ExifInterface.ORIENTATION_ROTATE_270 -> 270f
                    else -> 0f
                }
                if (degrees != 0f) {
                    val m = Matrix().apply { postRotate(degrees) }
                    val rotated = Bitmap.createBitmap(
                        bitmap, 0, 0, bitmap.width, bitmap.height, m, true
                    )
                    if (rotated != bitmap) bitmap.recycle()
                    bitmap = rotated
                }
            } catch (_: Exception) {}
        }

        var currentDim = maxDim
        while (currentDim >= 512) {
            val longest = max(bitmap.width, bitmap.height)
            val working = if (longest > currentDim) {
                val scale = currentDim.toFloat() / longest.toFloat()
                val newW = max(1, (bitmap.width * scale).roundToInt())
                val newH = max(1, (bitmap.height * scale).roundToInt())
                Bitmap.createScaledBitmap(bitmap, newW, newH, true)
            } else {
                bitmap
            }

            var bestAttempt: ByteArray? = null
            for (q in intArrayOf(92, 88, 84, 78, 72)) {
                val out = ByteArrayOutputStream()
                working.compress(Bitmap.CompressFormat.JPEG, q, out)
                val candidate = out.toByteArray()
                bestAttempt = candidate
                if (candidate.size <= maxBytes) {
                    if (working != bitmap) working.recycle()
                    bitmap.recycle()
                    return candidate
                }
            }
            if (working != bitmap) working.recycle()
            if (currentDim == 512 && bestAttempt != null) {
                bitmap.recycle()
                return bestAttempt
            }
            currentDim = if (currentDim > 720) 720 else 512
        }

        bitmap.recycle()
        return bytes
    }

    /// Tổng hợp âm thanh phản hồi nhẹ (ting / pop / chime / levelUp) trực tiếp qua AudioTrack,
    /// chỉ tự im khi điện thoại đang ở chế độ Im lặng hoàn toàn (`RINGER_MODE_SILENT`).
    private fun playSynthChimeAsync(kind: String) {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        if (audioManager != null && audioManager.ringerMode == AudioManager.RINGER_MODE_SILENT) {
            return
        }
        Thread {
            try {
                val sampleRate = 22050
                val pcm: ShortArray = when (kind) {
                    "pop" -> buildGlideTone(sampleRate, 540.0, 920.0, 95, 0.28)
                    "chime" -> buildSequenceTones(
                        sampleRate,
                        listOf(Pair(783.99, 95), Pair(1046.50, 140)),
                        0.24
                    )
                    "levelUp" -> buildSequenceTones(
                        sampleRate,
                        listOf(
                            Pair(523.25, 90),
                            Pair(659.25, 90),
                            Pair(783.99, 95),
                            Pair(1046.50, 195)
                        ),
                        0.32
                    )
                    else -> buildSequenceTones(
                        sampleRate,
                        listOf(Pair(1046.50, 75), Pair(1318.51, 125)),
                        0.26
                    )
                }
                val bufferBytes = pcm.size * 2
                val track = AudioTrack.Builder()
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_MEDIA)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build()
                    )
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setSampleRate(sampleRate)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                            .build()
                    )
                    .setBufferSizeInBytes(bufferBytes)
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .build()
                track.write(pcm, 0, pcm.size)
                track.play()
                val durationMs = (pcm.size * 1000L) / sampleRate + 60L
                Thread.sleep(durationMs)
                track.stop()
                track.release()
            } catch (_: Exception) {
            }
        }.start()
    }

    private fun buildGlideTone(
        sampleRate: Int,
        startFreq: Double,
        endFreq: Double,
        durationMs: Int,
        volume: Double
    ): ShortArray {
        val count = (sampleRate * durationMs) / 1000
        val out = ShortArray(count)
        var phase = 0.0
        for (i in 0 until count) {
            val t = i.toDouble() / count
            val freq = startFreq + (endFreq - startFreq) * t
            phase += 2.0 * PI * freq / sampleRate
            val env = sin(PI * t) * exp(-2.0 * t)
            val sample = (sin(phase) * env * volume * Short.MAX_VALUE).toInt()
            out[i] = sample.coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt()).toShort()
        }
        return out
    }

    private fun buildSequenceTones(
        sampleRate: Int,
        notes: List<Pair<Double, Int>>,
        volume: Double
    ): ShortArray {
        val totalSamples = notes.sumOf { (sampleRate * it.second) / 1000 }
        val out = ShortArray(totalSamples)
        var offset = 0
        for ((freq, durMs) in notes) {
            val count = (sampleRate * durMs) / 1000
            for (i in 0 until count) {
                val t = i.toDouble() / count
                val attack = if (t < 0.08) t / 0.08 else 1.0
                val decay = exp(-3.2 * t)
                val wave = sin(2.0 * PI * freq * i / sampleRate) +
                    0.22 * sin(4.0 * PI * freq * i / sampleRate)
                val sample = (wave * attack * decay * volume * Short.MAX_VALUE).toInt()
                out[offset + i] = sample
                    .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
                    .toShort()
            }
            offset += count
        }
        return out
    }

    private fun applyTtsLanguage(tts: TextToSpeech, languageTag: String) {
        val primary = Locale.forLanguageTag(languageTag)
        val res = tts.setLanguage(primary)
        if (res == TextToSpeech.LANG_MISSING_DATA || res == TextToSpeech.LANG_NOT_SUPPORTED) {
            val baseLang = languageTag.substringBefore('-').substringBefore('_')
            if (baseLang.isNotEmpty() && baseLang != languageTag) {
                val baseRes = tts.setLanguage(Locale(baseLang))
                if (baseRes != TextToSpeech.LANG_MISSING_DATA &&
                    baseRes != TextToSpeech.LANG_NOT_SUPPORTED
                ) {
                    return
                }
            }
            tts.setLanguage(Locale.getDefault())
        }
    }

    private fun speakTextNative(text: String, rate: Float, languageTag: String) {
        runOnUiThread {
            if (textToSpeech == null) {
                pendingSpeechText = text
                pendingSpeechRate = rate
                pendingSpeechLocale = languageTag
                textToSpeech = TextToSpeech(applicationContext) { status ->
                    if (status == TextToSpeech.SUCCESS) {
                        ttsReady = true
                        val tts = textToSpeech ?: return@TextToSpeech
                        tts.setAudioAttributes(
                            AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_MEDIA)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                                .build()
                        )
                        applyTtsLanguage(tts, pendingSpeechLocale)
                        val queued = pendingSpeechText
                        pendingSpeechText = null
                        if (!queued.isNullOrBlank()) {
                            tts.setSpeechRate(pendingSpeechRate)
                            tts.speak(
                                queued,
                                TextToSpeech.QUEUE_FLUSH,
                                null,
                                "lifelog_tts_${System.currentTimeMillis()}"
                            )
                        }
                    } else {
                        ttsReady = false
                        pendingSpeechText = null
                    }
                }
                return@runOnUiThread
            }

            if (!ttsReady) {
                pendingSpeechText = text
                pendingSpeechRate = rate
                pendingSpeechLocale = languageTag
                return@runOnUiThread
            }

            try {
                val tts = textToSpeech ?: return@runOnUiThread
                applyTtsLanguage(tts, languageTag)
                tts.setSpeechRate(rate)
                tts.speak(
                    text,
                    TextToSpeech.QUEUE_FLUSH,
                    null,
                    "lifelog_tts_${System.currentTimeMillis()}"
                )
            } catch (_: Exception) {}
        }
    }

    override fun onDestroy() {
        pendingSpeechText = null
        try {
            textToSpeech?.stop()
            textToSpeech?.shutdown()
        } catch (_: Exception) {}
        textToSpeech = null
        ttsReady = false
        super.onDestroy()
    }
}
