package com.mamastoria.app

import android.content.ContentValues
import android.content.Context
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.net.Uri
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import android.graphics.BitmapFactory

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.mamastoria.app/file_saver"
    private val CHANNEL_ID = "download_channel"
    private val NOTIFICATION_ID = 1001

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Create notification channel for Android 8.0+
        createNotificationChannel()
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveFile" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val filePath = call.argument<String>("filePath")
                    val fileName = call.argument<String>("fileName")
                    val mimeType = call.argument<String>("mimeType")
                    val title = call.argument<String>("title")
                    val body = call.argument<String>("body")
                    
                    if ((bytes != null || filePath != null) && fileName != null && mimeType != null) {
                        try {
                            val path = saveFileToDownloads(bytes, filePath, fileName, mimeType)
                            showDownloadNotification(fileName, path, title, body)
                            result.success(path)
                        } catch (e: Exception) {
                            result.error("SAVE_ERROR", e.message, null)
                        }
                    } else {
                        result.error("INVALID_ARGS", "Missing required arguments", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun saveFileToDownloads(bytes: ByteArray?, filePath: String?, fileName: String, mimeType: String): String {
        val sourceFile = if (filePath != null) File(filePath) else null
        
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // Android 10+ (API 29+) - Use MediaStore API
            saveFileUsingMediaStore(sourceFile, bytes, fileName, mimeType)
        } else {
            // Android 9 and below - Use direct file write
            saveFileDirectly(sourceFile, bytes, fileName)
        }
    }

    private fun saveFileUsingMediaStore(sourceFile: File?, bytes: ByteArray?, fileName: String, mimeType: String): String {
        val resolver = contentResolver
        
        // Use MediaStore.Downloads for generic files or MediaStore.Files
        // Most compatible way for generic files on Android 10+
        val volumeUri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Downloads.EXTERNAL_CONTENT_URI
        } else {
            MediaStore.Files.getContentUri("external")
        }

        val contentValues = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
            // Ensure RELATIVE_PATH ends with / for some OS versions
            put(MediaStore.MediaColumns.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
        }

        val uri = resolver.insert(volumeUri, contentValues)
            ?: throw Exception("Failed to create MediaStore entry for $fileName")

        try {
            resolver.openOutputStream(uri)?.use { outputStream ->
                if (sourceFile != null) {
                    sourceFile.inputStream().use { input -> input.copyTo(outputStream) }
                } else if (bytes != null) {
                    outputStream.write(bytes)
                }
                outputStream.flush()
            } ?: throw Exception("Failed to open output stream for $uri")

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                contentValues.clear()
                contentValues.put(MediaStore.MediaColumns.IS_PENDING, 0)
                resolver.update(uri, contentValues, null, null)
            }
        } catch (e: Exception) {
            // Delete failed entry
            resolver.delete(uri, null, null)
            throw e
        }

        return uri.toString()
    }

    private fun saveFileDirectly(sourceFile: File?, bytes: ByteArray?, fileName: String): String {
        val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        if (!downloadsDir.exists()) {
            downloadsDir.mkdirs()
        }

        val file = File(downloadsDir, fileName)
        FileOutputStream(file).use { outputStream ->
            if (sourceFile != null) {
                sourceFile.inputStream().use { input -> input.copyTo(outputStream) }
            } else if (bytes != null) {
                outputStream.write(bytes)
            }
            outputStream.flush()
        }

        // Notify media scanner
        val mediaScanIntent = android.content.Intent(android.content.Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
        mediaScanIntent.data = android.net.Uri.fromFile(file)
        sendBroadcast(mediaScanIntent)

        return file.absolutePath
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val name = "Download Notifications"
            val descriptionText = "Notifications for downloaded files"
            val importance = NotificationManager.IMPORTANCE_DEFAULT
            val channel = NotificationChannel(CHANNEL_ID, name, importance).apply {
                description = descriptionText
            }
            
            val notificationManager: NotificationManager =
                getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun showDownloadNotification(fileName: String, filePath: String, customTitle: String? = null, customBody: String? = null) {
        // Create intent to open Downloads folder - Use a more standard approach
        val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
            type = "*/*"
            addCategory(Intent.CATEGORY_OPENABLE)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        // Load logo for Large Icon
        val logoResId = resources.getIdentifier("ic_notification_logo", "drawable", packageName)
        val largeIcon = if (logoResId != 0) {
            BitmapFactory.decodeResource(resources, logoResId)
        } else {
            null
        }

        val notificationTitle = customTitle ?: "Download Selesai"
        val notificationBody = customBody ?: "File tersimpan di folder Download"

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.stat_sys_download_done)
            .setLargeIcon(largeIcon)
            .setContentTitle(notificationTitle)
            .setContentText(notificationBody)
            .setStyle(NotificationCompat.BigTextStyle()
                .bigText(notificationBody))
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)

        with(NotificationManagerCompat.from(this)) {
            try {
                notify(NOTIFICATION_ID, builder.build())
            } catch (e: SecurityException) {
                // Handle permission denial
                e.printStackTrace()
            }
        }
    }
}
