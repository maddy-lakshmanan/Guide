#ifndef GUIDED_PLATFORM_PLUGIN_H_
#define GUIDED_PLATFORM_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/event_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <optional>
#include <thread>
#include <atomic>
#include <vector>
#include <chrono>

namespace guided {

// Forward declarations
class AttentionMonitor;
class NLUProcessor;

class GuidedPlatformPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  GuidedPlatformPlugin(flutter::PluginRegistrarWindows *registrar);

  virtual ~GuidedPlatformPlugin();

  // Disallow copy and assign.
  GuidedPlatformPlugin(const GuidedPlatformPlugin&) = delete;
  GuidedPlatformPlugin& operator=(const GuidedPlatformPlugin&) = delete;

 private:
  // Method channel handler for attention monitoring
  void HandleAttentionMethod(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  // Method channel handler for NLU
  void HandleNLUMethod(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  // Event channel handlers
  std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> attention_event_sink_;
  std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> nlu_event_sink_;

  // Platform components
  std::unique_ptr<AttentionMonitor> attention_monitor_;
  std::unique_ptr<NLUProcessor> nlu_processor_;

  flutter::PluginRegistrarWindows *registrar_;
};

// Attention monitoring using Windows Media Foundation and OpenCV
class AttentionMonitor {
 public:
  AttentionMonitor();
  ~AttentionMonitor();

  bool Start(double threshold, int grade_level,
             std::function<void(const flutter::EncodableMap&)> callback);
  void Stop();
  bool RequestPermissions();
  bool IsMonitoring() const { return is_monitoring_; }

 private:
  void MonitoringLoop();
  flutter::EncodableMap ProcessFrame();
  double CalculateAttentionScore();

  std::atomic<bool> is_monitoring_;
  std::unique_ptr<std::thread> monitoring_thread_;
  std::function<void(const flutter::EncodableMap&)> event_callback_;
  
  double threshold_;
  int grade_level_;
  std::vector<double> attention_scores_;
  const size_t max_score_history_ = 60;
};

// NLU processing using Windows Speech API and ONNX Runtime
class NLUProcessor {
 public:
  NLUProcessor();
  ~NLUProcessor();

  bool Start(const std::string& model, const std::string& language);
  void Stop();
  flutter::EncodableMap ProcessVoiceCommand();
  flutter::EncodableMap ProcessTextInput(const std::string& text);
  bool IsReady() const { return is_ready_; }

 private:
  std::string DetermineIntent(const std::string& text);

  std::atomic<bool> is_ready_;
  std::string current_model_;
  std::string current_language_;
};

}  // namespace guided

#endif  // GUIDED_PLATFORM_PLUGIN_H_
