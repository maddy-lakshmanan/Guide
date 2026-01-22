import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../utils/logger.dart';

/// Sync engine for offline-first data synchronization
class SyncEngine {
  final AppLogger _logger = AppLogger();
  final Connectivity _connectivity = Connectivity();
  
  final List<SyncOperation> _syncQueue = [];
  bool _isSyncing = false;
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  Timer? _periodicSyncTimer;

  // Callbacks
  final Future<void> Function()? onSyncStart;
  final Future<void> Function()? onSyncComplete;
  final Future<void> Function(String error)? onSyncError;

  SyncEngine({
    this.onSyncStart,
    this.onSyncComplete,
    this.onSyncError,
  });

  // ==================== INITIALIZATION ====================

  /// Initialize sync engine
  Future<void> initialize({
    Duration syncInterval = const Duration(minutes: 15),
    bool startAutoSync = true,
  }) async {
    _logger.info('Initializing SyncEngine');

    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (result) async {
        _logger.debug('Connectivity changed: $result');
        if (result != ConnectivityResult.none) {
          await syncAll();
        }
      },
    );

    // Start periodic sync
    if (startAutoSync) {
      startPeriodicSync(interval: syncInterval);
    }

    _logger.info('SyncEngine initialized');
  }

  /// Dispose sync engine
  Future<void> dispose() async {
    _connectivitySubscription?.cancel();
    _periodicSyncTimer?.cancel();
    _logger.info('SyncEngine disposed');
  }

  // ==================== SYNC QUEUE MANAGEMENT ====================

  /// Add operation to sync queue
  void addToQueue(SyncOperation operation) {
    _logger.debug('Adding to sync queue: ${operation.id}');
    
    // Check for duplicate operations
    final existingIndex = _syncQueue.indexWhere((op) => op.id == operation.id);
    if (existingIndex != -1) {
      _syncQueue[existingIndex] = operation;
      _logger.debug('Updated existing operation: ${operation.id}');
    } else {
      _syncQueue.add(operation);
      _logger.debug('Added new operation: ${operation.id}');
    }
  }

  /// Remove operation from queue
  void removeFromQueue(String operationId) {
    _syncQueue.removeWhere((op) => op.id == operationId);
    _logger.debug('Removed from sync queue: $operationId');
  }

  /// Get queue size
  int get queueSize => _syncQueue.length;

  /// Clear sync queue
  void clearQueue() {
    _syncQueue.clear();
    _logger.info('Sync queue cleared');
  }

  // ==================== SYNC OPERATIONS ====================

  /// Sync all pending operations
  Future<void> syncAll() async {
    if (_isSyncing) {
      _logger.debug('Sync already in progress, skipping');
      return;
    }

    if (_syncQueue.isEmpty) {
      _logger.debug('Sync queue is empty, nothing to sync');
      return;
    }

    // Check connectivity
    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      _logger.warning('No internet connection, sync postponed');
      return;
    }

    _isSyncing = true;
    _logger.info('Starting sync: ${_syncQueue.length} operations');
    await onSyncStart?.call();

    final errors = <String>[];
    final completedOperations = <String>[];

    // Process operations in order of priority
    _syncQueue.sort((a, b) => b.priority.compareTo(a.priority));

    for (final operation in _syncQueue) {
      try {
        _logger.debug('Syncing operation: ${operation.id}');
        
        // Execute the operation
        await operation.execute();
        
        completedOperations.add(operation.id);
        _logger.info('Successfully synced: ${operation.id}');
      } catch (e, stackTrace) {
        final errorMsg = 'Failed to sync ${operation.id}: $e';
        _logger.error(errorMsg, error: e, stackTrace: stackTrace);
        errors.add(errorMsg);

        // Handle retry logic
        operation.incrementRetryCount();
        if (operation.retryCount >= operation.maxRetries) {
          _logger.error('Max retries reached for ${operation.id}, removing from queue');
          completedOperations.add(operation.id);
        }
      }
    }

    // Remove completed operations
    for (final id in completedOperations) {
      removeFromQueue(id);
    }

    _isSyncing = false;
    _logger.info('Sync completed: ${completedOperations.length} successful, ${errors.length} errors');

    if (errors.isEmpty) {
      await onSyncComplete?.call();
    } else {
      await onSyncError?.call(errors.join(', '));
    }
  }

  /// Sync specific operation type
  Future<void> syncType(SyncOperationType type) async {
    final operations = _syncQueue.where((op) => op.type == type).toList();
    if (operations.isEmpty) return;

    _logger.info('Syncing ${operations.length} operations of type: ${type.name}');

    for (final operation in operations) {
      try {
        await operation.execute();
        removeFromQueue(operation.id);
      } catch (e) {
        _logger.error('Failed to sync ${operation.id}: $e');
      }
    }
  }

  // ==================== PERIODIC SYNC ====================

  /// Start periodic background sync
  void startPeriodicSync({
    Duration interval = const Duration(minutes: 15),
  }) {
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = Timer.periodic(interval, (_) async {
      _logger.debug('Periodic sync triggered');
      await syncAll();
    });
    _logger.info('Periodic sync started: every ${interval.inMinutes} minutes');
  }

  /// Stop periodic sync
  void stopPeriodicSync() {
    _periodicSyncTimer?.cancel();
    _logger.info('Periodic sync stopped');
  }

  // ==================== CONFLICT RESOLUTION ====================

  /// Resolve conflicts for an operation
  Future<void> resolveConflict(
    SyncOperation operation,
    ConflictResolutionStrategy strategy,
  ) async {
    _logger.info('Resolving conflict for ${operation.id} with strategy: ${strategy.name}');

    switch (strategy) {
      case ConflictResolutionStrategy.serverWins:
        // Server data takes precedence
        _logger.debug('Using server data');
        break;
      case ConflictResolutionStrategy.clientWins:
        // Client data takes precedence
        _logger.debug('Using client data');
        await operation.execute();
        break;
      case ConflictResolutionStrategy.merge:
        // Merge client and server data
        _logger.debug('Merging client and server data');
        // Custom merge logic would go here
        break;
      case ConflictResolutionStrategy.askUser:
        // Prompt user to resolve
        _logger.debug('User intervention required');
        // UI prompt logic would go here
        break;
    }
  }

  // ==================== BACKGROUND SYNC ====================

  /// Queue operation for background sync
  Future<void> queueForBackgroundSync(SyncOperation operation) async {
    addToQueue(operation);
    _logger.info('Queued for background sync: ${operation.id}');

    // Try to sync immediately if online
    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult != ConnectivityResult.none) {
      await syncAll();
    }
  }

  // ==================== STATUS ====================

  /// Check if currently syncing
  bool get isSyncing => _isSyncing;

  /// Get list of pending operations
  List<SyncOperation> get pendingOperations => List.unmodifiable(_syncQueue);

  /// Get sync status
  SyncStatus get status {
    if (_isSyncing) {
      return SyncStatus.syncing;
    } else if (_syncQueue.isEmpty) {
      return SyncStatus.synced;
    } else {
      return SyncStatus.pending;
    }
  }
}

// ==================== SYNC OPERATION ====================

/// Represents a sync operation
class SyncOperation {
  final String id;
  final SyncOperationType type;
  final Future<void> Function() execute;
  final int priority; // Higher = more important
  final int maxRetries;
  int retryCount;
  final DateTime createdAt;

  SyncOperation({
    required this.id,
    required this.type,
    required this.execute,
    this.priority = 0,
    this.maxRetries = 3,
    this.retryCount = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  void incrementRetryCount() {
    retryCount++;
  }

  bool get shouldRetry => retryCount < maxRetries;
}

// ==================== ENUMS ====================

enum SyncOperationType {
  userProfile,
  lessonProgress,
  attentionLog,
  contentDownload,
  exportFile,
  settings,
  achievement,
}

enum SyncStatus {
  syncing,
  synced,
  pending,
  error,
}

enum ConflictResolutionStrategy {
  serverWins,
  clientWins,
  merge,
  askUser,
}
