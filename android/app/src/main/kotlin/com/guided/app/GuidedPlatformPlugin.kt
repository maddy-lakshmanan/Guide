package com.guided.app

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import androidx.camera.core.*
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.Face
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetectorOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import kotlin.math.abs

/**
 * Enhanced Guided Platform Plugin for Android
 * Handles attention monitoring with CameraX and ML Kit face detection, and NLU processing
 */
class GuidedPlatformPlugin(
    private val activity: MainActivity,
    private val messenger: BinaryMessenger
) {
    private var attentionEventSink: EventChannel.EventSink? = null
    private var nluEventSink: EventChannel.EventSink? = null
    
    private var isMonitoring = false
    private val attentionScores = mutableListOf<Double>()
    private val maxScoreHistory = 60
    
    private var threshold = 0.75
    private var gradeLevel = 5
    
    private var permissionResult: MethodChannel.Result? = null
    
    // CameraX
    private var cameraProvider: ProcessCameraProvider? = null
    private var imageAnalysis: ImageAnalysis? = null
    private lateinit var cameraExecutor: ExecutorService
    
    // ML Kit Face Detector
    private val faceDetectorOptions = FaceDetectorOptions.Builder()
        .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
        .setLandmarkMode(FaceDetectorOptions.LANDMARK_MODE_ALL)
        .setClassificationMode(FaceDetectorOptions.CLASSIFICATION_MODE_ALL)
        .setMinFaceSize(0.15f)
        .enableTracking()
        .build()
    
    private val faceDetector = FaceDetection.getClient(faceDetectorOptions)
    
    // Performance tracking
    private var frameCounter = 0
    private val frameSkip = 2 // Process every 3rd frame
    private var lastProcessingTime = System.currentTimeMillis()

    init {
        cameraExecutor = Executors.newSingleThreadExecutor()
    }

    // Stream Handlers
    val attentionStreamHandler = object : EventChannel.StreamHandler {
        override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
            attentionEventSink = events
        }

        override fun onCancel(arguments: Any?) {
            attentionEventSink = null
        }
    }

    val nluStreamHandler = object : EventChannel.StreamHandler {
        override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
            nluEventSink = events
        }

        override fun onCancel(arguments: Any?) {
            nluEventSink = null
        }
    }

    // Handle Attention Monitoring Methods
    fun handleAttentionMethod(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startAttentionMonitoring" -> {
                val config = call.arguments as? Map<String, Any>
                startAttentionMonitoring(config, result)
            }
            "stopAttentionMonitoring" -> {
                stopAttentionMonitoring(result)
            }
            "requestPermissions" -> {
                requestPermissions(result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    // Handle NLU Methods
    fun handleNLUMethod(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startNLUProcessing" -> {
                val model = call.argument<String>("model") ?: "voice_model_v2"
                val language = call.argument<String>("language") ?: "en"
                startNLUProcessing(model, language, result)
            }
            "stopNLUProcessing" -> {
                stopNLUProcessing(result)
            }
            "processVoiceCommand" -> {
                processVoiceCommand(call, result)
            }
            "processTextInput" -> {
                val text = call.argument<String>("text") ?: ""
                processTextInput(text, result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    // Start Attention Monitoring with CameraX
    private fun startAttentionMonitoring(config: Map<String, Any>?, result: MethodChannel.Result) {
        if (!hasPermissions()) {
            result.error("PERMISSION_DENIED", "Required permissions not granted", null)
            return
        }

        threshold = (config?.get("threshold") as? Double) ?: 0.75
        gradeLevel = (config?.get("gradeLevel") as? Int) ?: 5

        // Initialize CameraX
        val cameraProviderFuture = ProcessCameraProvider.getInstance(activity)
        cameraProviderFuture.addListener({
            try {
                cameraProvider = cameraProviderFuture.get()
                startCamera()
                isMonitoring = true
                result.success(true)
            } catch (e: Exception) {
                result.error("CAMERA_ERROR", "Failed to initialize camera: ${e.message}", null)
            }
        }, ContextCompat.getMainExecutor(activity))
    }
    
    private fun startCamera() {
        val cameraProvider = cameraProvider ?: return
        
        // Unbind all use cases before rebinding
        cameraProvider.unbindAll()
        
        // Select front camera
        val cameraSelector = CameraSelector.DEFAULT_FRONT_CAMERA
        
        // Set up image analysis
        imageAnalysis = ImageAnalysis.Builder()
            .setTargetResolution(android.util.Size(640, 480))
            .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
            .build()
            .also {
                it.setAnalyzer(cameraExecutor) { imageProxy ->
                    processImageProxy(imageProxy)
                }
            }
        
        try {
            // Bind use cases to camera
            cameraProvider.bindToLifecycle(
                activity as LifecycleOwner,
                cameraSelector,
                imageAnalysis
            )
        } catch (e: Exception) {
            println("Camera binding failed: ${e.message}")
        }
    }
    
    @androidx.annotation.OptIn(androidx.camera.core.ExperimentalGetImage::class)
    private fun processImageProxy(imageProxy: ImageProxy) {
        if (!isMonitoring) {
            imageProxy.close()
            return
        }
        
        // Frame skipping for performance
        frameCounter++
        if (frameCounter % (frameSkip + 1) != 0) {
            imageProxy.close()
            return
        }
        
        // Rate limiting
        val now = System.currentTimeMillis()
        if (now - lastProcessingTime < 100) { // Max 10 FPS
            imageProxy.close()
            return
        }
        lastProcessingTime = now
        
        val mediaImage = imageProxy.image
        if (mediaImage != null) {
            val image = InputImage.fromMediaImage(mediaImage, imageProxy.imageInfo.rotationDegrees)
            
            faceDetector.process(image)
                .addOnSuccessListener { faces ->
                    processFaces(faces)
                }
                .addOnFailureListener { e ->
                    println("Face detection failed: ${e.message}")
                    sendEnhancedAttentionEvent(0.0, false, null, null)
                }
                .addOnCompleteListener {
                    imageProxy.close()
                }
        } else {
            imageProxy.close()
        }
    }
    
    private fun processFaces(faces: List<Face>) {
        if (faces.isEmpty()) {
            sendEnhancedAttentionEvent(0.0, false, null, null)
            return
        }
        
        val face = faces.first() // Use first detected face
        
        // Calculate attention score from multiple factors
        val baseScore = calculateFaceConfidence(face)
        val gazeScore = calculateGazeScore(face)
        val headPoseScore = calculateHeadPoseScore(face)
        
        // Combine scores with weights
        val combinedScore = (baseScore * 0.4) + (gazeScore * 0.4) + (headPoseScore * 0.2)
        
        val headPose = mapOf(
            "yaw" to face.headEulerAngleY.toDouble(),
            "pitch" to face.headEulerAngleX.toDouble(),
            "roll" to face.headEulerAngleZ.toDouble()
        )
        
        sendEnhancedAttentionEvent(combinedScore, true, gazeScore, headPose)
    }
    
    private fun calculateFaceConfidence(face: Face): Double {
        // Combine tracking ID confidence with face size
        val bounds = face.boundingBox
        val faceSize = (bounds.width() * bounds.height()).toDouble()
        val normalizedSize = (faceSize / (640.0 * 480.0)).coerceIn(0.0, 1.0)
        return normalizedSize.coerceIn(0.3, 1.0)
    }
    
    private fun calculateGazeScore(face: Face): Double {
        // Use eye open probabilities and head pose
        val leftEyeOpen = face.leftEyeOpenProbability ?: 0.5f
        val rightEyeOpen = face.rightEyeOpenProbability ?: 0.5f
        
        // Average eye open probability
        val eyeScore = ((leftEyeOpen + rightEyeOpen) / 2.0).toDouble()
        
        // Penalize if eyes are closed
        return if (eyeScore < 0.3) 0.2 else eyeScore.coerceIn(0.5, 1.0)
    }
    
    private fun calculateHeadPoseScore(face: Face): Double {
        // Calculate score based on head orientation
        val yaw = abs(face.headEulerAngleY)
        val pitch = abs(face.headEulerAngleX)
        val roll = abs(face.headEulerAngleZ)
        
        val yawScore = (1.0 - (yaw / 45.0)).coerceIn(0.0, 1.0)
        val pitchScore = (1.0 - (pitch / 30.0)).coerceIn(0.0, 1.0)
        val rollScore = (1.0 - (roll / 30.0)).coerceIn(0.0, 1.0)
        
        return (yawScore * 0.5) + (pitchScore * 0.3) + (rollScore * 0.2)
    }
    
    private fun sendEnhancedAttentionEvent(score: Double, faceDetected: Boolean, gazeScore: Double?, headPose: Map<String, Double>?) {
        attentionScores.add(score)
        if (attentionScores.size > maxScoreHistory) {
            attentionScores.removeAt(0)
        }

        val averageScore = if (attentionScores.isEmpty()) 0.0 
            else attentionScores.average()

        val status = when {
            !faceDetected || score < 0.4 -> "idle"
            score >= threshold -> "focused"
            else -> "distracted"
        }

        val event = mutableMapOf<String, Any>(
            "currentScore" to score,
            "averageScore" to averageScore,
            "status" to status,
            "faceDetected" to faceDetected,
            "timestamp" to System.currentTimeMillis() / 1000.0
        )
        
        // Add additional metrics
        val additionalMetrics = mutableMapOf<String, Any>()
        gazeScore?.let { additionalMetrics["gazeScore"] = it }
        headPose?.let { additionalMetrics["headPose"] = it }
        
        if (additionalMetrics.isNotEmpty()) {
            event["additionalMetrics"] = additionalMetrics
        }

        activity.runOnUiThread {
            attentionEventSink?.success(event)
        }
    }

    // Stop Attention Monitoring
    private fun stopAttentionMonitoring(result: MethodChannel.Result) {
        isMonitoring = false
        attentionScores.clear()
        
        // Unbind camera
        cameraProvider?.unbindAll()
        
        result.success(true)
    }
    
    fun cleanup() {
        cameraExecutor.shutdown()
        faceDetector.close()
    }

    // Request Permissions
    private fun requestPermissions(result: MethodChannel.Result) {
        permissionResult = result
        
        val permissions = arrayOf(
            Manifest.permission.CAMERA,
            Manifest.permission.RECORD_AUDIO
        )
        
        ActivityCompat.requestPermissions(activity, permissions, 1001)
    }

    // Handle Permission Results
    fun handlePermissionsResult(grantResults: IntArray) {
        val allGranted = grantResults.all { it == PackageManager.PERMISSION_GRANTED }
        permissionResult?.success(allGranted)
        permissionResult = null
    }

    // Check if permissions are granted
    private fun hasPermissions(): Boolean {
        val cameraPermission = ContextCompat.checkSelfPermission(
            activity,
            Manifest.permission.CAMERA
        ) == PackageManager.PERMISSION_GRANTED
        
        val audioPermission = ContextCompat.checkSelfPermission(
            activity,
            Manifest.permission.RECORD_AUDIO
        ) == PackageManager.PERMISSION_GRANTED
        
        return cameraPermission && audioPermission
    }

    // Start NLU Processing
    private fun startNLUProcessing(model: String, language: String, result: MethodChannel.Result) {
        // TODO: Initialize NLU model (TensorFlow Lite)
        println("Starting NLU with model: $model, language: $language")
        result.success(true)
    }

    // Stop NLU Processing
    private fun stopNLUProcessing(result: MethodChannel.Result) {
        // TODO: Stop NLU processing
        result.success(true)
    }

    // Process Voice Command
    private fun processVoiceCommand(call: MethodCall, result: MethodChannel.Result) {
        // TODO: Process voice through NLU
        // Mock implementation
        val mockResult = mapOf(
            "intent" to "navigate_next",
            "confidence" to 0.92,
            "entities" to mapOf<String, Any>(),
            "response" to "Moving to next lesson"
        )
        result.success(mockResult)
    }

    // Process Text Input
    private fun processTextInput(text: String, result: MethodChannel.Result) {
        // TODO: Process text through NLU
        val intent = determineIntent(text)
        val mockResult = mapOf(
            "intent" to intent,
            "confidence" to 0.85,
            "entities" to mapOf<String, Any>(),
            "response" to "Understood: $text"
        )
        result.success(mockResult)
    }

    // Determine intent from text (simple mock)
    private fun determineIntent(text: String): String {
        val lowercased = text.toLowerCase()
        return when {
            lowercased.contains("next") -> "navigate_next"
            lowercased.contains("pause") -> "control_pause"
            lowercased.contains("help") -> "request_help"
            else -> "unknown"
        }
    }
}
