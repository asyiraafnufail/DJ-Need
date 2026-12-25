package com.djneed.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val METHOD_CHANNEL = "com.djneed.app/decoder"
        private const val EVENT_CHANNEL = "com.djneed.app/decoder_progress"
    }

    private val decoderHandler = AudioDecoderHandler()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, METHOD_CHANNEL).setMethodCallHandler(decoderHandler)
        EventChannel(messenger, EVENT_CHANNEL).setStreamHandler(decoderHandler)
    }
}
