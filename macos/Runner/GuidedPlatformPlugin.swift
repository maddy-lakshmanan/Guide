import FlutterMacOS
import Cocoa
import AVFoundation
import Vision
import Speech
import CoreML

/// Guided Platform Plugin for macOS - Enhanced Version
/// Handles attention monitoring with advanced face detection, gaze tracking, and NLU processing
class GuidedPlatformPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
    
    // MARK: - Properties
    
    private var attentionEventSink: FlutterEventSink?
    private var nluEventSink: FlutterEventSink?
    
    private var captureSession: AVCaptureSession?
    private var isMonitoring = false
    
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    private var attentionScores: [Double] = []
    private let maxScoreHistory = 60
    
    // Enhanced face tracking
    private var lastFaceObservation: VNFaceObservation?
    
    // Performance optimization
    private var frameCounter = 0
    private let frameSkip = 2
    private var lastProcessingTime = Date()
    
    // Configuration
    private var threshold: Double = 0.75
    private var gradeLevel: Int = 5
    
    // MARK: - Plugin Registration
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = GuidedPlatformPlugin()
        
        // Method Channel for attention monitoring
        let attentionChannel = FlutterMethodChannel(
            name: "com.guided.attention_monitor",
            binaryMessenger: registrar.messenger
        )
        registrar.addMethodCallDelegate(instance, channel: attentionChannel)
        
        // Event Channel for attention events
        let attentionEventsChannel = FlutterEventChannel(
            name: "com.guided.attention_monitor/events",
            binaryMessenger: registrar.messenger
        )
        attentionEventsChannel.setStreamHandler(instance)
        
        // Method Channel for NLU
        let nluChannel = FlutterMethodChannel(
            name: "com.guided.nlu_processor",
            binaryMessenger: registrar.messenger
        )
        registrar.addMethodCallDelegate(instance, channel: nluChannel)
        
        // Event Channel for NLU events
        let nluEventsChannel = FlutterEventChannel(
            name: "com.guided.nlu_processor/events",
            binaryMessenger: registrar.messenger
        )
        nluEventsChannel.setStreamHandler(instance)
    }
    
    // MARK: - Method Call Handling
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "startAttentionMonitoring":
            startAttentionMonitoring(call, result: result)
            
        case "stopAttentionMonitoring":
            stopAttentionMonitoring(result: result)
            
        case "requestPermissions":
            requestPermissions(result: result)
            
        case "startNLUProcessing":
            startNLUProcessing(call, result: result)
            
        case "stopNLUProcessing":
            stopNLUProcessing(result: result)
            
        case "processVoiceCommand":
            processVoiceCommand(call, result: result)
            
        case "processTextInput":
            processTextInput(call, result: result)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    // MARK: - FlutterStreamHandler
    
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.attentionEventSink = events
        return nil
    }
    
    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        attentionEventSink = nil
        nluEventSink = nil
        return nil
    }
    
    // MARK: - Attention Monitoring (macOS specific)
    
    private func startAttentionMonitoring(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any] else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }
        
        threshold = args["threshold"] as? Double ?? 0.75
        gradeLevel = args["gradeLevel"] as? Int ?? 5
        
        // Check camera permission
        let cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
        guard cameraStatus == .authorized else {
            result(FlutterError(code: "PERMISSION_DENIED", message: "Camera permission not granted", details: nil))
            return
        }
        
        setupCaptureSession { [weak self] success in
            if success {
                self?.isMonitoring = true
                result(true)
            } else {
                result(FlutterError(code: "CAMERA_ERROR", message: "Failed to setup camera", details: nil))
            }
        }
    }
    
    private func stopAttentionMonitoring(result: @escaping FlutterResult) {
        isMonitoring = false
        captureSession?.stopRunning()
        attentionScores.removeAll()
        result(true)
    }
    
    private func setupCaptureSession(completion: @escaping (Bool) -> Void) {
        captureSession = AVCaptureSession()
        captureSession?.sessionPreset = .high
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video),
              let videoInput = try? AVCaptureDeviceInput(device: videoCaptureDevice),
              let captureSession = captureSession else {
            completion(false)
            return
        }
        
        // Configure camera
        do {
            try videoCaptureDevice.lockForConfiguration()
            
            if videoCaptureDevice.isFocusModeSupported(.continuousAutoFocus) {
                videoCaptureDevice.focusMode = .continuousAutoFocus
            }
            
            if videoCaptureDevice.isExposureModeSupported(.continuousAutoExposure) {
                videoCaptureDevice.exposureMode = .continuousAutoExposure
            }
            
            videoCaptureDevice.unlockForConfiguration()
        } catch {
            print("Failed to configure camera: \\(error)")
        }
        
        if captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        }
        
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue", qos: .userInitiated))
        videoOutput.alwaysDiscardsLateVideoFrames = true
        
        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            captureSession.startRunning()
            completion(true)
        }
    }
    
    // MARK: - Permissions
    
    private func requestPermissions(result: @escaping FlutterResult) {
        var allGranted = true
        let group = DispatchGroup()
        
        // Request camera permission
        group.enter()
        AVCaptureDevice.requestAccess(for: .video) { granted in
            allGranted = allGranted && granted
            group.leave()
        }
        
        // Request microphone permission
        group.enter()
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            allGranted = allGranted && granted
            group.leave()
        }
        
        // Request speech recognition permission
        group.enter()
        SFSpeechRecognizer.requestAuthorization { status in
            allGranted = allGranted && (status == .authorized)
            group.leave()
        }
        
        group.notify(queue: .main) {
            result(allGranted)
        }
    }
    
    // MARK: - NLU Processing
    
    private func startNLUProcessing(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let model = args["model"] as? String,
              let language = args["language"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }
        
        print("Starting NLU processing with model: \\(model), language: \\(language)")
        result(true)
    }
    
    private func stopNLUProcessing(result: @escaping FlutterResult) {
        if audioEngine.isRunning {
            audioEngine.stop()
            recognitionRequest?.endAudio()
        }
        result(true)
    }
    
    private func processVoiceCommand(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let mockResult: [String: Any] = [
            "intent": "navigate_next",
            "confidence": 0.95,
            "entities": ["target": "lesson"],
            "response": "Moving to next lesson"
        ]
        result(mockResult)
    }
    
    private func processTextInput(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let text = args["text"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
            return
        }
        
        let intent = determineIntent(from: text)
        let mockResult: [String: Any] = [
            "intent": intent,
            "confidence": 0.88,
            "entities": [:],
            "response": "Understood: \\(text)"
        ]
        result(mockResult)
    }
    
    private func determineIntent(from text: String) -> String {
        let lowercased = text.lowercased()
        if lowercased.contains("next") {
            return "navigate_next"
        } else if lowercased.contains("pause") {
            return "control_pause"
        } else if lowercased.contains("help") {
            return "request_help"
        } else {
            return "unknown"
        }
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension GuidedPlatformPlugin: AVCaptureVideoDataOutputSampleBufferDelegate {
    
    public func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard isMonitoring else { return }
        
        frameCounter += 1
        if frameCounter % (frameSkip + 1) != 0 {
            return
        }
        
        let now = Date()
        let timeSinceLastProcessing = now.timeIntervalSince(lastProcessingTime)
        guard timeSinceLastProcessing >= 0.1 else { return }
        lastProcessingTime = now
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let faceRequest = VNDetectFaceLandmarksRequest { [weak self] request, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Face detection error: \\(error)")
                return
            }
            
            guard let results = request.results as? [VNFaceObservation],
                  let face = results.first else {
                self.sendEnhancedAttentionEvent(score: 0.0, faceDetected: false, gaze: nil, headPose: nil)
                return
            }
            
            self.lastFaceObservation = face
            
            let baseScore = Double(face.confidence)
            let gazeScore = self.estimateGazeScore(from: face)
            let headPose = self.estimateHeadPose(from: face)
            let headPoseScore = self.calculateHeadPoseScore(headPose)
            
            let combinedScore = (baseScore * 0.4) + (gazeScore * 0.4) + (headPoseScore * 0.2)
            
            self.sendEnhancedAttentionEvent(
                score: combinedScore,
                faceDetected: true,
                gaze: gazeScore,
                headPose: headPose
            )
        }
        
        faceRequest.revision = VNDetectFaceLandmarksRequestRevision3
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        try? handler.perform([faceRequest])
    }
    
    private func estimateGazeScore(from face: VNFaceObservation) -> Double {
        guard let landmarks = face.landmarks,
              let leftEye = landmarks.leftEye,
              let rightEye = landmarks.rightEye else {
            return 0.5
        }
        
        let leftEyeCenter = calculateCenter(of: leftEye.normalizedPoints)
        let rightEyeCenter = calculateCenter(of: rightEye.normalizedPoints)
        let eyeCenterY = (leftEyeCenter.y + rightEyeCenter.y) / 2
        
        let gazeScore: Double
        if eyeCenterY > 0.4 && eyeCenterY < 0.6 {
            gazeScore = 0.9
        } else if eyeCenterY > 0.3 && eyeCenterY < 0.7 {
            gazeScore = 0.7
        } else {
            gazeScore = 0.4
        }
        
        return gazeScore
    }
    
    private func estimateHeadPose(from face: VNFaceObservation) -> HeadPose {
        let faceCenter = CGPoint(
            x: face.boundingBox.midX,
            y: face.boundingBox.midY
        )
        
        let yaw = (faceCenter.x - 0.5) * 45.0
        let pitch = (0.5 - faceCenter.y) * 30.0
        let roll = Double(face.roll?.doubleValue ?? 0) * 180.0 / .pi
        
        return HeadPose(yaw: yaw, pitch: pitch, roll: roll)
    }
    
    private func calculateHeadPoseScore(_ headPose: HeadPose) -> Double {
        let yawScore = max(0, 1.0 - abs(headPose.yaw) / 45.0)
        let pitchScore = max(0, 1.0 - abs(headPose.pitch) / 30.0)
        let rollScore = max(0, 1.0 - abs(headPose.roll) / 30.0)
        
        return (yawScore * 0.5) + (pitchScore * 0.3) + (rollScore * 0.2)
    }
    
    private func calculateCenter(of points: [CGPoint]) -> CGPoint {
        guard !points.isEmpty else { return .zero }
        let sum = points.reduce(CGPoint.zero) { CGPoint(x: $0.x + $1.x, y: $0.y + $1.y) }
        return CGPoint(x: sum.x / CGFloat(points.count), y: sum.y / CGFloat(points.count))
    }
    
    private func sendEnhancedAttentionEvent(score: Double, faceDetected: Bool, gaze: Double?, headPose: HeadPose?) {
        attentionScores.append(score)
        if attentionScores.count > maxScoreHistory {
            attentionScores.removeFirst()
        }
        
        let averageScore = attentionScores.isEmpty ? 0.0 : attentionScores.reduce(0, +) / Double(attentionScores.count)
        
        let status: String
        if !faceDetected || score < 0.4 {
            status = "idle"
        } else if score >= threshold {
            status = "focused"
        } else {
            status = "distracted"
        }
        
        var event: [String: Any] = [
            "currentScore": score,
            "averageScore": averageScore,
            "status": status,
            "faceDetected": faceDetected,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        var additionalMetrics: [String: Any] = [:]
        if let gaze = gaze {
            additionalMetrics["gazeScore"] = gaze
        }
        if let headPose = headPose {
            additionalMetrics["headPose"] = [
                "yaw": headPose.yaw,
                "pitch": headPose.pitch,
                "roll": headPose.roll
            ]
        }
        if !additionalMetrics.isEmpty {
            event["additionalMetrics"] = additionalMetrics
        }
        
        DispatchQueue.main.async { [weak self] in
            self?.attentionEventSink?(event)
        }
    }
}

// MARK: - Helper Structures

struct HeadPose {
    let yaw: Double
    let pitch: Double
    let roll: Double
}
