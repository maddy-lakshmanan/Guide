import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/login_user.dart';
import 'features/auth/domain/usecases/logout_user.dart';
import 'features/auth/domain/usecases/get_user_profile.dart';
import 'features/auth/domain/usecases/update_user_profile.dart';
import 'features/auth/domain/usecases/switch_user.dart';
import 'features/auth/domain/usecases/get_all_user_profiles.dart';
import 'features/learning/data/datasources/learning_local_datasource.dart';
import 'features/learning/data/datasources/content_cache_datasource.dart';
import 'features/learning/data/repositories/learning_repository_impl.dart';
import 'features/learning/domain/repositories/learning_repository.dart';
import 'features/learning/domain/usecases/get_lesson_progress.dart';
import 'features/learning/domain/usecases/update_progress.dart';
import 'features/learning/domain/usecases/complete_lesson.dart';
import 'features/learning/domain/usecases/cache_content.dart';
import 'features/learning/domain/usecases/get_cached_content.dart';
import 'features/learning/domain/usecases/get_all_lesson_progress.dart';
import 'features/attention_monitoring/data/datasources/attention_local_datasource.dart';
import 'features/attention_monitoring/data/repositories/attention_repository_impl.dart';
import 'features/attention_monitoring/domain/repositories/attention_repository.dart';
import 'features/attention_monitoring/domain/usecases/monitor_attention.dart';
import 'features/attention_monitoring/domain/usecases/stop_monitoring.dart';
import 'features/attention_monitoring/domain/usecases/get_attention_history.dart';
import 'features/attention_monitoring/domain/usecases/export_attention_data.dart';
import 'features/attention_monitoring/domain/usecases/get_attention_statistics.dart';
import 'features/nlu/data/datasources/nlu_local_datasource.dart';
import 'features/nlu/data/repositories/nlu_repository_impl.dart';
import 'features/nlu/domain/repositories/nlu_repository.dart';
import 'features/nlu/domain/usecases/process_voice_command.dart';
import 'features/nlu/domain/usecases/process_text_input.dart';
import 'features/nlu/domain/usecases/get_command_history.dart';
import 'core/platform/platform_channel_manager.dart';

// =============================================================================
// DATA SOURCE PROVIDERS
// =============================================================================

/// Auth Local Data Source Provider
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  final dataSource = AuthLocalDataSource();
  // Initialize asynchronously
  dataSource.init();
  return dataSource;
});

/// Learning Local Data Source Provider
final learningLocalDataSourceProvider = Provider<LearningLocalDataSource>((ref) {
  final dataSource = LearningLocalDataSource();
  dataSource.init();
  return dataSource;
});

/// Content Cache Data Source Provider
final contentCacheDataSourceProvider = Provider<ContentCacheDataSource>((ref) {
  final dataSource = ContentCacheDataSource();
  dataSource.init();
  return dataSource;
});

/// Attention Local Data Source Provider
final attentionLocalDataSourceProvider = Provider<AttentionLocalDataSource>((ref) {
  return AttentionLocalDataSource();
});

/// Platform Channel Manager Provider
final platformChannelManagerProvider = Provider<PlatformChannelManager>((ref) {
  return PlatformChannelManager();
});

/// NLU Local Data Source Provider
final nluLocalDataSourceProvider = Provider<NLULocalDataSource>((ref) {
  final platformChannelManager = ref.watch(platformChannelManagerProvider);
  return NLULocalDataSource(platformChannelManager: platformChannelManager);
});

// =============================================================================
// REPOSITORY PROVIDERS
// =============================================================================

/// Auth Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final localDataSource = ref.watch(authLocalDataSourceProvider);
  return AuthRepositoryImpl(localDataSource: localDataSource);
});

/// Learning Repository Provider
final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  final localDataSource = ref.watch(learningLocalDataSourceProvider);
  final cacheDataSource = ref.watch(contentCacheDataSourceProvider);
  return LearningRepositoryImpl(
    localDataSource: localDataSource,
    cacheDataSource: cacheDataSource,
  );
});

/// Attention Repository Provider
final attentionRepositoryProvider = Provider<AttentionRepository>((ref) {
  final localDataSource = ref.watch(attentionLocalDataSourceProvider);
  return AttentionRepositoryImpl(localDataSource: localDataSource);
});

/// NLU Repository Provider
final nluRepositoryProvider = Provider<NLURepository>((ref) {
  final localDataSource = ref.watch(nluLocalDataSourceProvider);
  return NLURepositoryImpl(localDataSource: localDataSource);
});

// =============================================================================
// USE CASE PROVIDERS - Authentication
// =============================================================================

final loginUserProvider = Provider<LoginUser>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LoginUser(repository);
});

final logoutUserProvider = Provider<LogoutUser>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LogoutUser(repository);
});

final getUserProfileProvider = Provider<GetUserProfile>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return GetUserProfile(repository);
});

final updateUserProfileProvider = Provider<UpdateUserProfile>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return UpdateUserProfile(repository);
});

final switchUserProvider = Provider<SwitchUser>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SwitchUser(repository);
});

final getAllUserProfilesProvider = Provider<GetAllUserProfiles>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return GetAllUserProfiles(repository);
});

// =============================================================================
// USE CASE PROVIDERS - Learning
// =============================================================================

final getLessonProgressProvider = Provider<GetLessonProgress>((ref) {
  final repository = ref.watch(learningRepositoryProvider);
  return GetLessonProgress(repository);
});

final updateProgressProvider = Provider<UpdateProgress>((ref) {
  final repository = ref.watch(learningRepositoryProvider);
  return UpdateProgress(repository);
});

final completeLessonProvider = Provider<CompleteLesson>((ref) {
  final repository = ref.watch(learningRepositoryProvider);
  return CompleteLesson(repository);
});

final cacheContentProvider = Provider<CacheContent>((ref) {
  final repository = ref.watch(learningRepositoryProvider);
  return CacheContent(repository);
});

final getCachedContentProvider = Provider<GetCachedContent>((ref) {
  final repository = ref.watch(learningRepositoryProvider);
  return GetCachedContent(repository);
});

final getAllLessonProgressProvider = Provider<GetAllLessonProgress>((ref) {
  final repository = ref.watch(learningRepositoryProvider);
  return GetAllLessonProgress(repository);
});

// =============================================================================
// USE CASE PROVIDERS - Attention Monitoring
// =============================================================================

final monitorAttentionProvider = Provider<MonitorAttention>((ref) {
  final repository = ref.watch(attentionRepositoryProvider);
  return MonitorAttention(repository);
});

final stopMonitoringProvider = Provider<StopMonitoring>((ref) {
  final repository = ref.watch(attentionRepositoryProvider);
  return StopMonitoring(repository);
});

final getAttentionHistoryProvider = Provider<GetAttentionHistory>((ref) {
  final repository = ref.watch(attentionRepositoryProvider);
  return GetAttentionHistory(repository);
});

final exportAttentionDataProvider = Provider<ExportAttentionData>((ref) {
  final repository = ref.watch(attentionRepositoryProvider);
  return ExportAttentionData(repository);
});

final getAttentionStatisticsProvider = Provider<GetAttentionStatistics>((ref) {
  final repository = ref.watch(attentionRepositoryProvider);
  return GetAttentionStatistics(repository);
});

// =============================================================================
// USE CASE PROVIDERS - NLU
// =============================================================================

final processVoiceCommandProvider = Provider<ProcessVoiceCommand>((ref) {
  final repository = ref.watch(nluRepositoryProvider);
  return ProcessVoiceCommand(repository);
});

final processTextInputProvider = Provider<ProcessTextInput>((ref) {
  final repository = ref.watch(nluRepositoryProvider);
  return ProcessTextInput(repository);
});

final getCommandHistoryProvider = Provider<GetCommandHistory>((ref) {
  final repository = ref.watch(nluRepositoryProvider);
  return GetCommandHistory(repository);
});
