package com.pfpprinter.pfp_printer

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var mediaBridge: PfpPrinterMediaBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val bridge = PfpPrinterMediaBridge(this)
        bridge.attach(flutterEngine)
        mediaBridge = bridge
    }

    override fun onDestroy() {
        mediaBridge?.dispose()
        mediaBridge = null
        super.onDestroy()
    }
}
