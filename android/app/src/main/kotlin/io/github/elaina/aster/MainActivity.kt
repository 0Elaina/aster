package io.github.elaina.aster

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.PersistableBundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CLIPBOARD_CHANNEL
        ).setMethodCallHandler { call, result ->
            if (call.method == METHOD_WRITE_SENSITIVE) {
                val text = call.argument<String>("text")
                if (text == null) {
                    result.error("INVALID_ARGS", "缺少剪贴板文本参数", null)
                    return@setMethodCallHandler
                }
                val clipboard =
                    getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                val clip = ClipData.newPlainText("Aster", text)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    clip.description.extras = PersistableBundle().apply {
                        putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
                    }
                }
                clipboard.setPrimaryClip(clip)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    private companion object {
        const val CLIPBOARD_CHANNEL = "io.github.elaina.aster/clipboard"
        const val METHOD_WRITE_SENSITIVE = "writeSensitiveText"
    }
}
