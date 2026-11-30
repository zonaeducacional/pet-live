package br.com.retratopet.pet_virtual

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "pet_virtual/storage"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "directory" -> result.success(noBackupFilesDir.path)
                "discardPickerCopy" -> {
                    try {
                        val path = call.arguments as? String
                        val file = path?.let { File(it).canonicalFile }
                        if (file != null &&
                            file.path.startsWith(cacheDir.canonicalPath + File.separator) &&
                            file.isFile
                        ) {
                            file.delete()
                        }
                        result.success(null)
                    } catch (error: IOException) {
                        result.error("picker_cache", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
