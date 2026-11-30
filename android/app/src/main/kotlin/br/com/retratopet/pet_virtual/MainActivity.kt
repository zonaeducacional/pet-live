package br.com.retratopet.pet_virtual

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "pet_virtual/storage"
        ).setMethodCallHandler { call, result ->
            if (call.method == "directory") {
                result.success(noBackupFilesDir.path)
            } else {
                result.notImplemented()
            }
        }
    }
}
