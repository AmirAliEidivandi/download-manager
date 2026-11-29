package com.downloadmanager.app

import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.IBinder
import android.provider.DocumentsContract
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import androidx.documentfile.provider.DocumentFile
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.io.OutputStream
import java.util.UUID
import java.util.concurrent.ConcurrentHashMap

class DownloadForegroundService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notification = notification()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        return START_STICKY
    }

    override fun onDestroy() {
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }

    private fun notification(): android.app.Notification {
        val manager = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "دانلودها",
                NotificationManager.IMPORTANCE_LOW,
            )
            manager.createNotificationChannel(channel)
        }
        val launch = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("مدیر دانلود")
            .setContentText("در حال دانلود")
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setOngoing(true)
            .setContentIntent(launch)
            .build()
    }

    companion object {
        const val CHANNEL_ID = "downloads"
        const val NOTIFICATION_ID = 41
    }
}

class PlatformBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private var pendingPermission: MethodChannel.Result? = null
    private var pendingPick: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "defaultLocation" -> result.success(defaultLocation())
                "pickFolder" -> pickFolder(result)
                "ensureLegacyPermission" -> ensureLegacyPermission(result)
                "exists" -> result.success(exists(call.locator(), call.fileName()))
                "partialLength" -> result.success(partialLength(call.locator(), call.fileName()))
                "deleteFile" -> {
                    deleteNamed(call.locator(), call.fileName())
                    result.success(null)
                }
                "openPartial" -> result.success(openPartial(call))
                "write" -> {
                    write(call)
                    result.success(null)
                }
                "closeWriter" -> {
                    closeWriter(call.argument<String>("session"))
                    result.success(null)
                }
                "commit" -> {
                    commit(call.argument<String>("session"))
                    result.success(null)
                }
                "discard" -> {
                    discard(call.argument<String>("session"), call.locatorOrNull(), call.fileNameOrNull())
                    result.success(null)
                }
                "openFile" -> {
                    openFile(call.locator(), call.fileName())
                    result.success(null)
                }
                "showInFolder" -> {
                    showInFolder(call.locator(), call.fileName())
                    result.success(null)
                }
                "startForeground" -> {
                    requestNotificationPermission()
                    ContextCompat.startForegroundService(
                        activity,
                        Intent(activity, DownloadForegroundService::class.java),
                    )
                    result.success(null)
                }
                "stopForeground" -> {
                    activity.stopService(Intent(activity, DownloadForegroundService::class.java))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: DiskFullException) {
            result.error("DISK_FULL", error.message, null)
        } catch (error: Exception) {
            result.error("IO", error.message, null)
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_FOLDER) return
        val pending = pendingPick
        pendingPick = null
        if (pending == null) return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pending.success(null)
            return
        }
        val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        activity.contentResolver.takePersistableUriPermission(uri, flags)
        val label = DocumentFile.fromTreeUri(activity, uri)?.name ?: "پوشه انتخاب‌شده"
        pending.success(mapOf("locator" to "saf:$uri", "label" to label))
    }

    fun onPermissionResult(grantResults: IntArray) {
        val pending = pendingPermission
        pendingPermission = null
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == android.content.pm.PackageManager.PERMISSION_GRANTED
        pending?.success(granted)
    }

    private fun defaultLocation(): Map<String, String> {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            mapOf(
                "locator" to "mediastore:$RELATIVE",
                "label" to "Downloads/مدیر دانلود",
            )
        } else {
            val dir = File(
                Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS),
                "مدیر دانلود",
            )
            dir.mkdirs()
            mapOf("locator" to "path:${dir.absolutePath}", "label" to dir.absolutePath)
        }
    }

    private fun pickFolder(result: MethodChannel.Result) {
        pendingPick = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PREFIX_URI_PERMISSION,
            )
        }
        activity.startActivityForResult(intent, PICK_FOLDER)
    }

    private fun ensureLegacyPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            result.success(true)
            return
        }
        val permission = android.Manifest.permission.WRITE_EXTERNAL_STORAGE
        if (ContextCompat.checkSelfPermission(activity, permission) ==
            android.content.pm.PackageManager.PERMISSION_GRANTED
        ) {
            result.success(true)
            return
        }
        pendingPermission = result
        ActivityCompat.requestPermissions(activity, arrayOf(permission), PERMISSION)
    }

    private fun requestNotificationPermission() {
        if (Build.VERSION.SDK_INT < 33) return
        val permission = android.Manifest.permission.POST_NOTIFICATIONS
        if (ContextCompat.checkSelfPermission(activity, permission) ==
            android.content.pm.PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        ActivityCompat.requestPermissions(activity, arrayOf(permission), NOTIFICATION)
    }

    private fun openPartial(call: MethodCall): String {
        val locator = call.locator()
        val fileName = call.fileName()
        val truncate = call.argument<Boolean>("truncate") ?: true
        val partName = "$fileName.part"
        if (truncate) deleteNamed(locator, partName)
        val session = createSession(locator, fileName, partName, truncate)
        sessions[session.id] = session
        return session.id
    }

    private fun createSession(
        locator: String,
        fileName: String,
        partName: String,
        truncate: Boolean,
    ): Session {
        return when {
            locator.startsWith("mediastore:") -> mediaSession(locator, fileName, partName, truncate)
            locator.startsWith("saf:") -> safSession(locator, fileName, partName, truncate)
            else -> pathSession(locator, fileName, partName, truncate)
        }
    }

    private fun pathSession(
        locator: String,
        fileName: String,
        partName: String,
        truncate: Boolean,
    ): Session {
        val dir = File(locator.removePrefix("path:"))
        dir.mkdirs()
        val file = File(dir, partName)
        val stream = FileOutputStream(file, !truncate)
        return Session(UUID.randomUUID().toString(), locator, fileName, partName, stream, null, file)
    }

    private fun mediaSession(
        locator: String,
        fileName: String,
        partName: String,
        truncate: Boolean,
    ): Session {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            throw IllegalStateException("mediastore needs api 29")
        }
        val relative = relativePath(locator.removePrefix("mediastore:"))
        val uri = findMedia(partName, relative) ?: insertMedia(partName, relative)
        val mode = if (truncate) "w" else "wa"
        val stream = activity.contentResolver.openOutputStream(uri, mode)
            ?: throw IllegalStateException("output stream is missing")
        return Session(UUID.randomUUID().toString(), locator, fileName, partName, stream, uri, null)
    }

    private fun safSession(
        locator: String,
        fileName: String,
        partName: String,
        truncate: Boolean,
    ): Session {
        val tree = Uri.parse(locator.removePrefix("saf:"))
        val dir = DocumentFile.fromTreeUri(activity, tree)
            ?: throw IllegalStateException("folder is missing")
        if (truncate) dir.findFile(partName)?.delete()
        val document = dir.findFile(partName)
            ?: dir.createFile("application/octet-stream", partName)
            ?: throw IllegalStateException("partial file was not created")
        val mode = if (truncate) "w" else "wa"
        val stream = activity.contentResolver.openOutputStream(document.uri, mode)
            ?: throw IllegalStateException("output stream is missing")
        return Session(
            UUID.randomUUID().toString(),
            locator,
            fileName,
            partName,
            stream,
            document.uri,
            null,
        )
    }

    private fun write(call: MethodCall) {
        val session = sessions[call.argument<String>("session")]
            ?: throw IllegalStateException("session is missing")
        val bytes = call.argument<ByteArray>("bytes") ?: return
        try {
            session.stream.write(bytes)
        } catch (error: java.io.IOException) {
            val message = error.message?.lowercase() ?: ""
            if (message.contains("enospc") || message.contains("no space")) {
                throw DiskFullException()
            }
            throw error
        }
    }

    private fun closeWriter(sessionId: String?) {
        val session = sessions[sessionId] ?: return
        session.stream.flush()
        session.stream.close()
        session.closed = true
    }

    private fun commit(sessionId: String?) {
        val session = sessions.remove(sessionId) ?: return
        if (!session.closed) {
            session.stream.flush()
            session.stream.close()
        }
        when {
            session.locator.startsWith("path:") -> {
                val dir = File(session.locator.removePrefix("path:"))
                val part = session.file ?: File(dir, session.partName)
                val target = File(dir, session.fileName)
                if (target.exists()) target.delete()
                if (!part.renameTo(target)) {
                    part.copyTo(target, overwrite = true)
                    part.delete()
                }
            }
            session.locator.startsWith("mediastore:") -> renameMedia(session)
            session.uri != null -> {
                deleteNamed(session.locator, session.fileName)
                DocumentsContract.renameDocument(
                    activity.contentResolver,
                    session.uri,
                    session.fileName,
                )
            }
        }
    }

    private fun discard(sessionId: String?, locator: String?, fileName: String?) {
        val session = if (sessionId == null) null else sessions.remove(sessionId)
        if (session != null && !session.closed) {
            session.stream.close()
        }
        val targetLocator = session?.locator ?: locator ?: return
        val targetName = session?.partName ?: fileName?.let { "$it.part" } ?: return
        deleteNamed(targetLocator, targetName)
    }

    private fun exists(locator: String, name: String): Boolean {
        return when {
            locator.startsWith("path:") -> File(locator.removePrefix("path:"), name).exists()
            locator.startsWith("mediastore:") ->
                findMedia(name, relativePath(locator.removePrefix("mediastore:"))) != null
            locator.startsWith("saf:") -> safDir(locator)?.findFile(name) != null
            else -> false
        }
    }

    private fun partialLength(locator: String, fileName: String): Long {
        val partName = "$fileName.part"
        return when {
            locator.startsWith("path:") -> {
                val file = File(locator.removePrefix("path:"), partName)
                if (file.exists()) file.length() else 0L
            }
            locator.startsWith("mediastore:") -> {
                val uri = findMedia(partName, relativePath(locator.removePrefix("mediastore:")))
                    ?: return 0L
                lengthOf(uri)
            }
            locator.startsWith("saf:") -> {
                val uri = safDir(locator)?.findFile(partName)?.uri ?: return 0L
                lengthOf(uri)
            }
            else -> 0L
        }
    }

    private fun deleteNamed(locator: String, name: String) {
        when {
            locator.startsWith("path:") -> File(locator.removePrefix("path:"), name).delete()
            locator.startsWith("mediastore:") -> {
                val uri = findMedia(name, relativePath(locator.removePrefix("mediastore:"))) ?: return
                activity.contentResolver.delete(uri, null, null)
            }
            locator.startsWith("saf:") -> safDir(locator)?.findFile(name)?.delete()
        }
    }

    private fun openFile(locator: String, fileName: String) {
        val uri = finalUri(locator, fileName) ?: throw IllegalStateException("file is missing")
        val intent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, mime(fileName))
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        activity.startActivity(intent)
    }

    private fun showInFolder(locator: String, fileName: String) {
        if (locator.startsWith("mediastore:")) {
            activity.startActivity(Intent(android.app.DownloadManager.ACTION_VIEW_DOWNLOADS))
            return
        }
        if (locator.startsWith("saf:")) {
            val tree = Uri.parse(locator.removePrefix("saf:"))
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(tree, DocumentsContract.Document.MIME_TYPE_DIR)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            activity.startActivity(intent)
            return
        }
        val file = File(locator.removePrefix("path:"), fileName)
        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.fileprovider", file)
        val intent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, mime(fileName))
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        activity.startActivity(intent)
    }

    private fun finalUri(locator: String, fileName: String): Uri? {
        return when {
            locator.startsWith("path:") -> {
                val file = File(locator.removePrefix("path:"), fileName)
                if (!file.exists()) null
                else FileProvider.getUriForFile(activity, "${activity.packageName}.fileprovider", file)
            }
            locator.startsWith("mediastore:") ->
                findMedia(fileName, relativePath(locator.removePrefix("mediastore:")))
            locator.startsWith("saf:") -> safDir(locator)?.findFile(fileName)?.uri
            else -> null
        }
    }

    private fun renameMedia(session: Session) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q || session.uri == null) return
        val relative = relativePath(session.locator.removePrefix("mediastore:"))
        findMedia(session.fileName, relative)?.let { activity.contentResolver.delete(it, null, null) }
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, session.fileName)
            put(MediaStore.Downloads.IS_PENDING, 0)
        }
        activity.contentResolver.update(session.uri, values, null, null)
    }

    private fun insertMedia(name: String, relative: String): Uri {
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, name)
            put(MediaStore.Downloads.MIME_TYPE, "application/octet-stream")
            put(MediaStore.Downloads.RELATIVE_PATH, relative)
            put(MediaStore.Downloads.IS_PENDING, 1)
        }
        return activity.contentResolver.insert(mediaCollection(), values)
            ?: throw IllegalStateException("mediastore insert failed")
    }

    private fun findMedia(name: String, relative: String): Uri? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        val projection = arrayOf(MediaStore.Downloads._ID)
        val selection = "${MediaStore.Downloads.DISPLAY_NAME}=? AND ${MediaStore.Downloads.RELATIVE_PATH}=?"
        val uri = mediaCollection().buildUpon().appendQueryParameter("includePending", "1").build()
        activity.contentResolver.query(uri, projection, selection, arrayOf(name, relative), null)
            ?.use { cursor ->
                if (!cursor.moveToFirst()) return null
                return ContentUris.withAppendedId(mediaCollection(), cursor.getLong(0))
            }
        return null
    }

    private fun mediaCollection(): Uri {
        return MediaStore.Downloads.EXTERNAL_CONTENT_URI
    }

    private fun lengthOf(uri: Uri): Long {
        activity.contentResolver.openFileDescriptor(uri, "r")?.use { descriptor ->
            return descriptor.statSize.coerceAtLeast(0)
        }
        return 0
    }

    private fun safDir(locator: String): DocumentFile? {
        return DocumentFile.fromTreeUri(activity, Uri.parse(locator.removePrefix("saf:")))
    }

    private fun relativePath(raw: String): String {
        return if (raw.endsWith("/")) raw else "$raw/"
    }

    private fun mime(name: String): String {
        return android.webkit.MimeTypeMap.getSingleton()
            .getMimeTypeFromExtension(name.substringAfterLast('.', ""))
            ?: "application/octet-stream"
    }

    private fun MethodCall.locator(): String = argument<String>("locator") ?: ""

    private fun MethodCall.fileName(): String = argument<String>("fileName") ?: "download"

    private fun MethodCall.locatorOrNull(): String? = argument<String>("locator")

    private fun MethodCall.fileNameOrNull(): String? = argument<String>("fileName")

    companion object {
        const val RELATIVE = "Download/مدیر دانلود"
        private const val PICK_FOLDER = 4001
        private const val PERMISSION = 4002
        private const val NOTIFICATION = 4003
        private val sessions = ConcurrentHashMap<String, Session>()
    }
}

class Session(
    val id: String,
    val locator: String,
    val fileName: String,
    val partName: String,
    val stream: OutputStream,
    val uri: Uri?,
    val file: File?,
) {
    var closed: Boolean = false
}

class DiskFullException : IllegalStateException("disk full")
