package fr.odrevet.bide_et_musique

import android.content.Intent
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    companion object {
        private const val ACTION_PLAY_RADIO = "fr.odrevet.bide_et_musique.PLAY_RADIO"
        private const val CHANNEL = "fr.odrevet.bide_et_musique/intents"
    }

    private var methodChannel: MethodChannel? = null
    private var launchAction: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        launchAction = intent?.action
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            if (call.method == "getLaunchAction") {
                result.success(launchAction)
                launchAction = null
            } else {
                result.notImplemented()
            }
        }
        if (intent?.action == ACTION_PLAY_RADIO) {
            methodChannel?.invokeMethod("playRadio", null)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (intent.action == ACTION_PLAY_RADIO) {
            methodChannel?.invokeMethod("playRadio", null)
        }
    }
}
