import 'package:get_it/get_it.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/auth/repository/auth_repository.dart';
import '../../features/home/bloc/home_bloc.dart';
import '../../features/jobs/bloc/jobs_bloc.dart';
import '../../features/profile/bloc/profile_bloc.dart';
import '../../features/courses/bloc/courses_bloc.dart';
import '../../features/courses/repository/courses_repository.dart';
import '../../features/jobs/repositories/jobs_repository.dart';
import '../../features/interviews/bloc/interviews_bloc.dart';
import '../../features/interviews/repositories/interviews_repository.dart';
import '../../features/settings/bloc/settings_bloc.dart';
import '../../features/skill_test/bloc/skill_test_bloc.dart';
import '../../features/feedback/bloc/feedback_bloc.dart';
import '../../features/feedback/repository/feedback_repository.dart';
import '../../features/campus_drive/bloc/campus_drive_bloc.dart';
import '../../features/campus_drive/repository/campus_drive_repository.dart';
import '../../features/feed/bloc/feed_bloc.dart';
import '../../features/feed/repository/feed_repository.dart';
import '../../features/support_chat/bloc/support_chat_bloc.dart';
import '../../features/support_chat/repository/support_chat_repository.dart';
import '../../shared/services/api_service.dart';
import '../../shared/services/app_preferences.dart';
import '../../shared/services/inactivity_service.dart';
import '../../shared/services/fcm_service.dart';
import '../services/app_update_service.dart';

/// Global service locator instance
final GetIt sl = GetIt.instance;

/// Initialize dependency injection
Future<void> initializeDependencies() async {
  // Register BLoCs
  _registerBlocs();

  // Register repositories
  _registerRepositories();

  // Register services
  _registerServices();
}

/// Register all BLoCs
void _registerBlocs() {
  // Auth BLoCs
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(authRepository: sl<AuthRepository>()),
  );

  // Jobs BLoCs (register first to avoid circular dependency)
  sl.registerLazySingleton<JobsBloc>(
    () => JobsBloc(
      jobsRepository: sl<JobsRepository>(),
      interviewsRepository: sl<InterviewsRepository>(),
    ),
  );

  // Home BLoCs (register after JobsBloc)
  sl.registerLazySingleton<HomeBloc>(() => HomeBloc(
    jobsBloc: sl<JobsBloc>(),
    jobsRepository: sl<JobsRepository>(),
  ));

  // Profile BLoCs
  sl.registerLazySingleton<ProfileBloc>(() => ProfileBloc());

  // Courses BLoCs
  sl.registerFactory<CoursesBloc>(
    () => CoursesBloc(coursesRepository: sl<CoursesRepository>()),
  );

  // Interviews BLoCs
  sl.registerFactory<InterviewsBloc>(
    () => InterviewsBloc(interviewsRepository: sl<InterviewsRepository>()),
  );

  // Settings BLoCs
  sl.registerLazySingleton<SettingsBloc>(
    () => SettingsBloc(apiService: sl<ApiService>()),
  );

  // Skill Test BLoCs
  sl.registerLazySingleton<SkillTestBloc>(() => SkillTestBloc());

  // Feedback BLoCs
  sl.registerFactory<FeedbackBloc>(
    () => FeedbackBloc(feedbackRepository: sl<FeedbackRepository>()),
  );

  // Campus Drive BLoCs
  sl.registerFactory<CampusDriveBloc>(
    () => CampusDriveBloc(repository: sl<CampusDriveRepository>()),
  );

  // Feed (student content)
  sl.registerLazySingleton<FeedBloc>(
    () => FeedBloc(feedRepository: sl<FeedRepository>()),
  );

  sl.registerLazySingleton<SupportChatBloc>(
    () => SupportChatBloc(repository: sl<SupportChatRepository>()),
  );
}

/// Register all repositories
void _registerRepositories() {
  // Auth repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      apiService: sl<ApiService>(),
      appPreferences: sl<AppPreferences>(),
    ),
  );

  // Job repositories
  sl.registerLazySingleton<JobsRepository>(
    () => JobsRepositoryImpl(apiService: sl<ApiService>()),
  );

  // Profile repositories
  // sl.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl());

  // Course repositories
  sl.registerLazySingleton<CoursesRepository>(
    () => CoursesRepositoryImpl(apiService: sl<ApiService>()),
  );

  // Interview repositories
  sl.registerLazySingleton<InterviewsRepository>(
    () => InterviewsRepositoryImpl(apiService: sl<ApiService>()),
  );

  // Feedback repositories
  sl.registerLazySingleton<FeedbackRepository>(
    () => FeedbackRepositoryImpl(apiService: sl<ApiService>()),
  );

  // Campus Drive repositories
  sl.registerLazySingleton<CampusDriveRepository>(
    () => CampusDriveRepositoryImpl(apiService: sl<ApiService>()),
  );

  sl.registerLazySingleton<FeedRepository>(
    () => FeedRepositoryImpl(apiService: sl<ApiService>()),
  );

  sl.registerLazySingleton<SupportChatRepository>(
    () => SupportChatRepositoryImpl(apiService: sl<ApiService>()),
  );

  // Message repositories
  // sl.registerLazySingleton<MessageRepository>(() => MessageRepositoryImpl());

  // Settings repositories
  // sl.registerLazySingleton<SettingsRepository>() => SettingsRepositoryImpl());

  // Skill Test repositories
  // sl.registerLazySingleton<SkillTestRepository>(() => SkillTestRepositoryImpl());
}

/// Register all services
void _registerServices() {
  // API Service
  sl.registerLazySingleton<ApiService>(() {
    final apiService = ApiService();
    // Note: initialize() is called in main.dart after dependencies are registered
    return apiService;
  });

  // App Preferences
  sl.registerLazySingleton<AppPreferences>(() {
    final appPreferences = AppPreferences.instance;
    // Note: initialize() is called in main.dart after dependencies are registered
    return appPreferences;
  });

  // Inactivity Service
  sl.registerLazySingleton<InactivityService>(() {
    final inactivityService = InactivityService.instance;
    inactivityService.initialize();
    return inactivityService;
  });

  // FCM Service
  sl.registerLazySingleton<FcmService>(() {
    final fcmService = FcmService();
    // Note: initialize() is called in main.dart after dependencies are registered
    return fcmService;
  });

  // App Update Service
  sl.registerLazySingleton<AppUpdateService>(() {
    return AppUpdateService.instance;
  });
}
