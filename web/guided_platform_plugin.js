// Guided Platform Plugin for Web
// Handles attention monitoring and NLU processing using Web APIs

class GuidedPlatformPlugin {
  constructor() {
    this.isMonitoring = false;
    this.attentionScores = [];
    this.maxScoreHistory = 60;
    this.threshold = 0.75;
    this.gradeLevel = 5;
    
    this.videoElement = null;
    this.stream = null;
    this.faceDetectionModel = null;
    this.animationFrameId = null;
    
    // Speech recognition
    this.recognition = null;
    this.isListening = false;
    
    // Event callbacks
    this.attentionEventCallback = null;
    this.nluEventCallback = null;
  }

  // Initialize TensorFlow.js face detection model
  async initializeFaceDetection() {
    try {
      // Load blazeface model for face detection
      if (typeof tf !== 'undefined' && tf.blazeface) {
        this.faceDetectionModel = await tf.blazeface.load();
        console.log('Face detection model loaded');
        return true;
      } else {
        console.error('TensorFlow.js blazeface not available');
        return false;
      }
    } catch (error) {
      console.error('Failed to load face detection model:', error);
      return false;
    }
  }

  // Request camera and microphone permissions
  async requestPermissions() {
    try {
      const stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: 'user' },
        audio: true
      });
      
      // Stop the stream immediately after getting permissions
      stream.getTracks().forEach(track => track.stop());
      
      return true;
    } catch (error) {
      console.error('Permission denied:', error);
      return false;
    }
  }

  // Start attention monitoring
  async startAttentionMonitoring(config) {
    if (this.isMonitoring) {
      console.warn('Already monitoring');
      return false;
    }

    this.threshold = config.threshold || 0.75;
    this.gradeLevel = config.gradeLevel || 5;

    try {
      // Initialize face detection model if not already loaded
      if (!this.faceDetectionModel) {
        const modelLoaded = await this.initializeFaceDetection();
        if (!modelLoaded) {
          throw new Error('Failed to load face detection model');
        }
      }

      // Get camera stream
      this.stream = await navigator.mediaDevices.getUserMedia({
        video: {
          facingMode: 'user',
          width: { ideal: 640 },
          height: { ideal: 480 }
        }
      });

      // Create video element
      this.videoElement = document.createElement('video');
      this.videoElement.srcObject = this.stream;
      this.videoElement.autoplay = true;
      this.videoElement.playsInline = true;

      await this.videoElement.play();

      this.isMonitoring = true;
      this.startProcessingLoop();

      return true;
    } catch (error) {
      console.error('Failed to start attention monitoring:', error);
      return false;
    }
  }

  // Stop attention monitoring
  stopAttentionMonitoring() {
    this.isMonitoring = false;
    
    if (this.animationFrameId) {
      cancelAnimationFrame(this.animationFrameId);
      this.animationFrameId = null;
    }

    if (this.stream) {
      this.stream.getTracks().forEach(track => track.stop());
      this.stream = null;
    }

    if (this.videoElement) {
      this.videoElement.srcObject = null;
      this.videoElement = null;
    }

    this.attentionScores = [];
    return true;
  }

  // Processing loop for face detection
  async startProcessingLoop() {
    const processFrame = async () => {
      if (!this.isMonitoring) return;

      try {
        const predictions = await this.faceDetectionModel.estimateFaces(
          this.videoElement,
          false
        );

        const event = this.processFacePredictions(predictions);
        
        if (this.attentionEventCallback) {
          this.attentionEventCallback(event);
        }
      } catch (error) {
        console.error('Face detection error:', error);
      }

      // Process at ~10 FPS for performance
      setTimeout(() => {
        this.animationFrameId = requestAnimationFrame(processFrame);
      }, 100);
    };

    processFrame();
  }

  // Process face detection predictions
  processFacePredictions(predictions) {
    const faceDetected = predictions && predictions.length > 0;
    let score = 0.0;
    let additionalMetrics = {};

    if (faceDetected) {
      const face = predictions[0];
      
      // Calculate attention score based on face probability and position
      const probability = face.probability ? face.probability[0] : 0.5;
      
      // Check if face is centered (simple heuristic)
      const bbox = face.topLeft && face.bottomRight;
      let centerScore = 0.7;
      
      if (bbox) {
        const faceCenter = {
          x: (face.topLeft[0] + face.bottomRight[0]) / 2,
          y: (face.topLeft[1] + face.bottomRight[1]) / 2
        };
        const videoCenter = {
          x: this.videoElement.videoWidth / 2,
          y: this.videoElement.videoHeight / 2
        };
        
        // Calculate how centered the face is
        const xDiff = Math.abs(faceCenter.x - videoCenter.x) / videoCenter.x;
        const yDiff = Math.abs(faceCenter.y - videoCenter.y) / videoCenter.y;
        centerScore = Math.max(0.3, 1.0 - (xDiff + yDiff) / 2);
      }

      // Combine scores
      score = (probability * 0.6) + (centerScore * 0.4);
      
      additionalMetrics = {
        facePosition: bbox ? 'centered' : 'unknown',
        faceProbability: probability
      };
    }

    // Update history
    this.attentionScores.push(score);
    if (this.attentionScores.length > this.maxScoreHistory) {
      this.attentionScores.shift();
    }

    // Calculate average
    const averageScore = this.attentionScores.length > 0
      ? this.attentionScores.reduce((a, b) => a + b) / this.attentionScores.length
      : 0.0;

    // Determine status
    let status;
    if (!faceDetected || score < 0.4) {
      status = 'idle';
    } else if (score >= this.threshold) {
      status = 'focused';
    } else {
      status = 'distracted';
    }

    return {
      currentScore: score,
      averageScore: averageScore,
      status: status,
      faceDetected: faceDetected,
      timestamp: Date.now() / 1000.0,
      additionalMetrics: additionalMetrics
    };
  }

  // Start NLU processing with Web Speech API
  startNLUProcessing(model, language) {
    try {
      const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
      
      if (!SpeechRecognition) {
        console.error('Speech recognition not supported');
        return false;
      }

      this.recognition = new SpeechRecognition();
      this.recognition.continuous = true;
      this.recognition.interimResults = true;
      this.recognition.lang = language === 'es' ? 'es-ES' : language === 'fr' ? 'fr-FR' : 'en-US';

      this.recognition.onresult = (event) => {
        const transcript = Array.from(event.results)
          .map(result => result[0].transcript)
          .join('');
        
        if (event.results[event.results.length - 1].isFinal) {
          const nluResult = this.processTextInput(transcript);
          
          if (this.nluEventCallback) {
            this.nluEventCallback(nluResult);
          }
        }
      };

      this.recognition.onerror = (event) => {
        console.error('Speech recognition error:', event.error);
      };

      this.recognition.start();
      this.isListening = true;

      return true;
    } catch (error) {
      console.error('Failed to start NLU processing:', error);
      return false;
    }
  }

  // Stop NLU processing
  stopNLUProcessing() {
    if (this.recognition) {
      this.recognition.stop();
      this.recognition = null;
    }
    this.isListening = false;
    return true;
  }

  // Process voice command
  processVoiceCommand() {
    // This would typically return the most recent recognition result
    return {
      intent: 'navigate_next',
      confidence: 0.92,
      entities: {},
      response: 'Moving to next lesson'
    };
  }

  // Process text input
  processTextInput(text) {
    const intent = this.determineIntent(text);
    
    return {
      intent: intent,
      confidence: 0.85,
      entities: {},
      response: `Understood: ${text}`
    };
  }

  // Simple intent determination
  determineIntent(text) {
    const lowercased = text.toLowerCase();
    
    if (lowercased.includes('next')) {
      return 'navigate_next';
    } else if (lowercased.includes('pause')) {
      return 'control_pause';
    } else if (lowercased.includes('help')) {
      return 'request_help';
    } else if (lowercased.includes('back') || lowercased.includes('previous')) {
      return 'navigate_back';
    } else if (lowercased.includes('repeat')) {
      return 'control_repeat';
    } else {
      return 'unknown';
    }
  }

  // Set event callbacks
  setAttentionEventCallback(callback) {
    this.attentionEventCallback = callback;
  }

  setNLUEventCallback(callback) {
    this.nluEventCallback = callback;
  }
}

// Register plugin with Flutter
window.guidedPlatformPlugin = new GuidedPlatformPlugin();

// Expose methods to Flutter web through JavaScript interop
if (window.flutter_js) {
  console.log('Guided Platform Plugin registered for Flutter Web');
}
