import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/platform/platform_channel_manager.dart';
import '../../../../core/platform/platform_detector.dart';
import '../../../../providers.dart';
import '../../../auth/presentation/widgets/guided_logo.dart';
import '../widgets/attention_visualization.dart';
import '../widgets/metrics_panel.dart';
import '../widgets/web_camera_preview.dart';

class MonitoringPage extends ConsumerStatefulWidget {
  const MonitoringPage({Key? key}) : super(key: key);

  @override
  ConsumerState<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends ConsumerState<MonitoringPage> {
  final _logger = AppLogger();
  final _platformChannel = PlatformChannelManager();
  
  bool _isMonitoring = false;
  bool _hasPermissions = false;
  StreamSubscription? _attentionEventsSubscription;

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndStart();
  }

  @override
  void dispose() {
    _attentionEventsSubscription?.cancel();
    _attentionEventsSubscription = null;
    super.dispose();
  }

  /// Check permissions and auto-start monitoring
  Future<void> _checkPermissionsAndStart() async {
    try {
      if (!PlatformDetector.supportsCameraAccess) {
        _logger.warning(
          'Platform does not support camera access',
          logger: 'MonitoringPage',
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Camera access not supported on this platform'),
            ),
          );
        }
        return;
      }

      _logger.info(
        'Requesting permissions',
        logger: 'MonitoringPage',
        tags: ['permissions'],
      );

      final granted = await _platformChannel.requestPermissions();

      if (mounted) {
        setState(() {
          _hasPermissions = granted;
        });
      }

      if (granted) {
        _logger.info(
          'Permissions granted',
          logger: 'MonitoringPage',
          tags: ['permissions'],
        );

        // Auto-start monitoring
        await _startMonitoring();
      } else {
        _logger.warning(
          'Permissions denied',
          logger: 'MonitoringPage',
          tags: ['permissions'],
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Camera and microphone permissions are required'),
              action: SnackBarAction(
                label: 'Retry',
                onPressed: () {
                  _checkPermissionsAndStart();
                },
              ),
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to check permissions',
        error: e,
        stackTrace: stackTrace,
        logger: 'MonitoringPage',
      );
    }
  }

  /// Start attention monitoring
  Future<void> _startMonitoring() async {
    if (_isMonitoring) return;

    try {
      final userSession = ref.read(userSessionProvider);

      // Get user profile to determine threshold
      final gradeLevel = 5; // TODO: Get from user profile
      
      final config = {
        'threshold': AppConstants.attentionThresholdGrade35,
        'updateIntervalMs': 1000,
        'enableFaceDetection': true,
        'enableGazeTracking': true,
        'gradeLevel': gradeLevel,
      };

      _logger.info(
        'Starting attention monitoring',
        logger: 'MonitoringPage',
        context: config,
        tags: ['attention', 'monitoring'],
      );

      final started = await _platformChannel.startAttentionMonitoring(config: config);

      if (started) {
        if (mounted) {
          setState(() {
            _isMonitoring = true;
          });
        }

        // Subscribe to attention events
        _attentionEventsSubscription = _platformChannel.attentionEventsStream.listen(
          (event) {
            _handleAttentionEvent(event);
          },
          onError: (error) {
            _logger.error(
              'Attention events stream error',
              error: error,
              logger: 'MonitoringPage',
            );
          },
        );

        // Start NLU processing
        await _startNLUProcessing();

        _logger.info(
          'Attention monitoring started successfully',
          logger: 'MonitoringPage',
          tags: ['attention', 'monitoring'],
        );
      } else {
        throw Exception('Failed to start attention monitoring');
      }
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to start monitoring',
        error: e,
        stackTrace: stackTrace,
        logger: 'MonitoringPage',
      );

      if (mounted) {
        setState(() {
          _isMonitoring = false;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start monitoring: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Start NLU processing
  Future<void> _startNLUProcessing() async {
    try {
      final userSession = ref.read(userSessionProvider);

      final started = await _platformChannel.startNLUProcessing(
        model: userSession.activeNLUModel,
        language: userSession.selectedLanguage,
      );

      if (started) {
        _logger.logNLU(
          'NLU processing started',
          model: userSession.activeNLUModel,
        );
      }
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to start NLU processing',
        error: e,
        stackTrace: stackTrace,
        logger: 'MonitoringPage',
      );
    }
  }

  /// Stop attention monitoring
  Future<void> _stopMonitoring() async {
    if (!_isMonitoring) return;

    try {
      _logger.info(
        'Stopping attention monitoring',
        logger: 'MonitoringPage',
        tags: ['attention', 'monitoring'],
      );

      await _attentionEventsSubscription?.cancel();
      _attentionEventsSubscription = null;
      await _platformChannel.stopAttentionMonitoring();
      await _platformChannel.stopNLUProcessing();

      if (mounted) {
        setState(() {
          _isMonitoring = false;
        });
      }

      // Reset attention data
      ref.read(attentionMonitoringProvider.notifier).reset();

      _logger.info(
        'Attention monitoring stopped',
        logger: 'MonitoringPage',
        tags: ['attention', 'monitoring'],
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to stop monitoring',
        error: e,
        stackTrace: stackTrace,
        logger: 'MonitoringPage',
      );
    }
  }

  /// Handle attention event from platform channel
  void _handleAttentionEvent(Map<String, dynamic> event) {
    try {
      final currentScore = (event['currentScore'] as num?)?.toDouble() ?? 0.0;
      final status = event['status'] as String? ?? 'idle';
      final faceDetected = event['faceDetected'] as bool? ?? false;

      // Update attention monitoring state
      ref.read(attentionMonitoringProvider.notifier).updateAttentionData(
        currentScore: currentScore,
        status: status,
        faceDetected: faceDetected,
        additionalMetrics: event,
      );

      // Update user session attention status
      ref.read(userSessionProvider.notifier).updateAttentionStatus(status);
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to handle attention event',
        error: e,
        stackTrace: stackTrace,
        logger: 'MonitoringPage',
        context: {'event': event},
      );
    }
  }

  /// Handle logout
  Future<void> _handleLogout() async {
    await _stopMonitoring();
    
    ref.read(userSessionProvider.notifier).logout();

    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userSession = ref.watch(userSessionProvider);
    final attentionData = ref.watch(attentionMonitoringProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        centerTitle: true,
        actions: [
          // User info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: Text(
                'Hi, ${userSession.userName ?? "User"}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Hero(
                    tag: 'guided_logo',
                    child: GuidedLogo(size: 60),
                  ),
                  _buildStatusChip(attentionData.status),
                ],
              ),
              const SizedBox(height: 24),

              // Monitoring status card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Attention Monitoring',
                            style: theme.textTheme.titleLarge,
                          ),
                          Icon(
                            _isMonitoring ? Icons.visibility : Icons.visibility_off,
                            color: _isMonitoring 
                                ? AppColors.success 
                                : AppColors.grey500,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isMonitoring 
                            ? 'Monitoring your attention in real-time'
                            : 'Monitoring is currently stopped',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Control buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _hasPermissions
                                  ? (_isMonitoring ? _stopMonitoring : _startMonitoring)
                                  : _checkPermissionsAndStart,
                              icon: Icon(_isMonitoring ? Icons.stop : Icons.play_arrow),
                              label: Text(_isMonitoring ? 'Stop' : 'Start'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isMonitoring
                                    ? AppColors.error
                                    : AppColors.success,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Web Camera Preview (Web only)
              if (PlatformDetector.isWeb && _isMonitoring)
                Column(
                  children: [
                    if (_platformChannel.webCameraService != null)
                      WebCameraPreview(
                        cameraService: _platformChannel.webCameraService!,
                        height: 300,
                        showControls: true,
                      ),
                    const SizedBox(height: 16),
                    Text(
                      'Real-time camera-based attention detection',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.grey500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),

              // Attention Visualization
              const AttentionVisualization(),
              const SizedBox(height: 24),

              // Metrics Panel
              const MetricsPanel(),
            ],
          ),
        ),
      ),
    );
  }

  /// Build status chip widget
  Widget _buildStatusChip(String status) {
    Color color;
    IconData icon;

    switch (status) {
      case 'focused':
        color = AppColors.attentionFocused;
        icon = Icons.check_circle;
        break;
      case 'distracted':
        color = AppColors.attentionDistracted;
        icon = Icons.warning;
        break;
      default:
        color = AppColors.attentionIdle;
        icon = Icons.remove_circle;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
