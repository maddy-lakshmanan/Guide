import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:html' as html;
import 'dart:ui' as ui;
import '../../../../core/camera/camera_service.dart';
import '../../../../core/camera/web_camera_factory.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/logger.dart';

/// Web camera preview widget with error handling and loading states
/// 
/// Displays live camera feed using HtmlElementView on web platform.
/// Provides graceful error handling and user-friendly status messages.
class WebCameraPreview extends StatefulWidget {
  final WebCameraService cameraService;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool showControls;
  final VoidCallback? onError;

  const WebCameraPreview({
    Key? key,
    required this.cameraService,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.showControls = true,
    this.onError,
  }) : super(key: key);

  @override
  State<WebCameraPreview> createState() => _WebCameraPreviewState();
}

class _WebCameraPreviewState extends State<WebCameraPreview> {
  final _logger = AppLogger();
  CameraState _state = CameraState.uninitialized;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _monitorCameraState();
  }

  void _monitorCameraState() {
    // Poll camera state
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        final newState = widget.cameraService.state;
        if (newState != _state) {
          setState(() {
            _state = newState;
          });
        }
        _monitorCameraState();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return _buildNotSupported();
    }

    final viewId = widget.cameraService.viewId;

    return Container(
      width: widget.width,
      height: widget.height ?? 300,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getBorderColor(),
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            // Camera view
            if (_state == CameraState.streaming && viewId != null)
              SizedBox.expand(
                child: HtmlElementView(
                  viewType: viewId,
                ),
              ),

            // Loading state
            if (_state == CameraState.initializing)
              _buildLoadingOverlay(),

            // Error state
            if (_state == CameraState.error)
              _buildErrorOverlay(),

            // Ready but not streaming
            if (_state == CameraState.ready)
              _buildReadyOverlay(),

            // Status indicator
            if (widget.showControls)
              Positioned(
                top: 8,
                right: 8,
                child: _buildStatusIndicator(),
              ),

            // Controls overlay
            if (widget.showControls && _state == CameraState.streaming)
              Positioned(
                bottom: 8,
                left: 8,
                right: 8,
                child: _buildControlsOverlay(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
            ),
            const SizedBox(height: 16),
            const Text(
              'Initializing camera...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: AppColors.error,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Camera error',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _retryCamera,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadyOverlay() {
    return Container(
      color: Colors.black87,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videocam_off,
              color: Colors.white54,
              size: 48,
            ),
            SizedBox(height: 16),
            Text(
              'Camera ready',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Start monitoring to begin',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotSupported() {
    return Container(
      width: widget.width,
      height: widget.height ?? 300,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text(
          'Camera preview only available on web',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
    final statusData = _getStatusData();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusData['color'],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusData['icon'],
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            statusData['text'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.videocam,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Camera Active',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
          Icon(
            Icons.circle,
            size: 8,
            color: AppColors.success,
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getStatusData() {
    switch (_state) {
      case CameraState.streaming:
        return {
          'icon': Icons.videocam,
          'text': 'LIVE',
          'color': AppColors.success,
        };
      case CameraState.initializing:
        return {
          'icon': Icons.sync,
          'text': 'INIT',
          'color': AppColors.warning,
        };
      case CameraState.ready:
        return {
          'icon': Icons.pause,
          'text': 'READY',
          'color': Colors.blue,
        };
      case CameraState.error:
        return {
          'icon': Icons.error,
          'text': 'ERROR',
          'color': AppColors.error,
        };
      default:
        return {
          'icon': Icons.videocam_off,
          'text': 'OFF',
          'color': Colors.grey,
        };
    }
  }

  Color _getBorderColor() {
    switch (_state) {
      case CameraState.streaming:
        return AppColors.success;
      case CameraState.error:
        return AppColors.error;
      case CameraState.initializing:
        return AppColors.warning;
      default:
        return Colors.grey;
    }
  }

  Future<void> _retryCamera() async {
    try {
      setState(() {
        _state = CameraState.initializing;
        _errorMessage = null;
      });

      await widget.cameraService.stop();
      await widget.cameraService.start();

      if (mounted) {
        setState(() {
          _state = widget.cameraService.state;
        });
      }
    } catch (e) {
      _logger.error(
        'Failed to retry camera',
        error: e,
        logger: 'WebCameraPreview',
      );

      if (mounted) {
        setState(() {
          _state = CameraState.error;
          _errorMessage = e.toString();
        });
        widget.onError?.call();
      }
    }
  }
}
