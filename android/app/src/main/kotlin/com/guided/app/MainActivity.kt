package com.guided.app

import android.Manifest
import android.content.pm.PackageManager
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val ATTENTION_CHANNEL = "com.guided.attention_monitor"
    private val NLU_CHANNEL = "com.guided.nlu_processor"
    private val ATTENTION_EVENTS_CHANNEL = "com.guided.attention_monitor/events"
    private val NLU_EVENTS_CHANNEL = "com.guided.nlu_processor/events"
    
    private val PERMISSION_REQUEST_CODE = 1001
    
    private lateinit var guidedPlatformPlugin: GuidedPlatformPlugin

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Initialize plugin
        guidedPlatformPlugin = GuidedPlatformPlugin(this, flutterEngine.dartExecutor.binaryMessenger)
        
        // Register method channels
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ATTENTION_CHANNEL)
            .setMethodCallHandler { call, result ->
                guidedPlatformPlugin.handleAttentionMethod(call, result)
            }
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NLU_CHANNEL)
            .setMethodCallHandler { call, result ->
                guidedPlatformPlugin.handleNLUMethod(call, result)
            }
        
        // Register event channels
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, ATTENTION_EVENTS_CHANNEL)
            .setStreamHandler(guidedPlatformPlugin.attentionStreamHandler)
        
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, NLU_EVENTS_CHANNEL)
            .setStreamHandler(guidedPlatformPlugin.nluStreamHandler)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        
        if (requestCode == PERMISSION_REQUEST_CODE) {
            guidedPlatformPlugin.handlePermissionsResult(grantResults)
        }
    }
    
    override fun onDestroy() {
        super.onDestroy()
        guidedPlatformPlugin.cleanup()
    }
}
