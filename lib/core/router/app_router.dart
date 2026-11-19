import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
// Import route constants
import '../constants/app_routes.dart';
import '../utils/app_constants.dart';

// Import services for authentication check
import '../../shared/services/app_preferences.dart';
import '../../shared/services/inactivity_service.dart';
import '../../shared/services/api_service.dart';
import '../di/injection_container.dart';
import '../utils/application_utils.dart';

// Import all screen classes
// Authentication screens
import '../../features/auth/views/splash_screen.dart';
import '../../features/auth/views/onboarding.dart';
import '../../features/auth/views/login_otp_email.dart';
import '../../features/auth/views/login_otp_code.dart';
import '../../features/auth/views/create_account.dart';
import '../../features/auth/views/introduce_yourself.dart';
import '../../features/auth/views/success_popup.dart';
import '../../features/auth/views/forgot_password.dart';
import '../../features/auth/views/set_password_code.dart';
import '../../features/auth/views/set_new_password.dart';
import '../../features/auth/views/change_password.dart';
// Recruiter screens
import '../../features/recruiter/models/recruiter_models.dart';
import '../../features/recruiter/views/recruiter_scaffold.dart';
import '../../features/recruiter/views/recruiter_home_screen.dart';
import '../../features/recruiter/views/recruiter_jobs_screen.dart';
import '../../features/recruiter/views/post_job_screen.dart';
import '../../features/recruiter/views/recruiter_candidates_screen.dart';
import '../../features/recruiter/views/recruiter_interviews_screen.dart';
import '../../features/recruiter/views/recruiter_profile_screen.dart';
import '../../features/recruiter/views/schedule_interview_screen.dart';
import '../../features/recruiter/views/recruiter_campus_drives_screen.dart';
import '../../features/recruiter/views/recruiter_analytics_screen.dart';
import '../../features/recruiter/views/recruiter_skill_tests_screen.dart';
import '../../features/recruiter/views/edit_company_profile_screen.dart';

// Institute screens
import '../../features/institute/views/institute_scaffold.dart';
import '../../features/institute/views/institute_home_screen.dart';
import '../../features/institute/views/institute_students_screen.dart';
import '../../features/institute/views/add_student_screen.dart';
import '../../features/institute/views/institute_drives_screen.dart';
import '../../features/institute/views/institute_academics_screen.dart';
import '../../features/institute/views/institute_settings_screen.dart';
import '../../features/institute/views/request_campus_drive_screen.dart';
import '../../features/institute/views/placement_records_screen.dart';
import '../../features/institute/views/institute_faculty_screen.dart';
import '../../features/institute/views/institute_alerts_screen.dart';

// Main app screens
import '../../features/home/views/home.dart'; // Jobs screen (was home screen)

// Import MainScaffold for ShellRoute
import '../../shared/widgets/common/main_scaffold.dart';
import '../../features/jobs/views/job_details.dart';
import '../../features/jobs/views/saved_jobs.dart';
import '../../features/jobs/views/application_tracker.dart';
import '../../features/jobs/views/student_application_detail.dart';
import '../../features/jobs/views/calendar_view.dart';
import '../../features/jobs/views/write_review.dart';
import '../../features/jobs/views/about_company.dart';
import '../../features/jobs/views/job_application_success.dart';
import '../../features/jobs/views/job_step.dart';

// Interview screens
import '../../features/interviews/views/interview_detail.dart';

// Profile screens
import '../../features/profile/views/your_location.dart';
import '../../features/profile/views/location_permission.dart';
import '../../features/profile/views/profile_builder_steps.dart';
import '../../features/profile/views/profile_builder_complete.dart';
import '../../features/profile/views/menu.dart';
import '../../features/profile/views/profile_details.dart';
import '../../features/profile/views/personalize_jobfeed.dart';

// Settings screens
import '../../features/settings/views/settings.dart';
import '../../features/settings/views/about_page.dart';
import '../../features/settings/views/contact_us.dart';
import '../../features/support_chat/views/support_chat_page.dart';
import '../../features/settings/views/feedback_page.dart';
import '../../features/settings/views/faqs_page.dart';
import '../../features/settings/views/help_center.dart';
import '../../features/settings/views/privacy_policy.dart';
import '../../features/settings/views/terms_conditions.dart';
import '../../features/settings/views/notification_permission.dart';
import '../../features/settings/views/notification_preferences.dart';
import '../../features/settings/views/notification_settings.dart';
import '../../features/settings/views/notification_history.dart';

// Course screens
import '../../features/courses/views/courses_learning_center.dart';
import '../../features/courses/views/course_details.dart';
import '../../features/courses/views/saved_courses.dart';

// Skill test screens
import '../../features/skill_test/views/skill_test_details.dart';
import '../../features/skill_test/views/skill_test_instructions.dart';
import '../../features/skill_test/views/skills_test_faq.dart';

// Campus Drive screens
import '../../features/campus_drive/views/campus_drive_list.dart';
import '../../features/campus_drive/views/campus_drive_details.dart';
import '../../features/campus_drive/views/campus_company_details.dart';
import '../../features/campus_drive/views/application_details_screen.dart';
import '../../features/campus_drive/presentation/pages/campus_calendar_page.dart';

// Feed
import '../../features/feed/views/feed_landing_screen.dart';
import '../../features/feed/views/feed_reels_screen.dart';
import '../../features/feed/utils/feed_share_codec.dart';

// Import data classes
import '../../shared/data/job_data.dart';

/// Printed QR / campus verification URLs must open in the phone browser, not in Jobsahi app.
bool _shouldOpenCampusVerificationInBrowser(Uri uri) {
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return false;
  final host = uri.host.toLowerCase();
  if (host != 'jobsahi.com' && host != 'www.jobsahi.com') return false;
  final p = uri.path.toLowerCase();
  return p.contains('/campus_panel') ||
      p.contains('campus_verification') ||
      p.contains('/verify-student');
}
/// App Router Configuration
/// Handles all navigation and deep linking for the app
class AppRouter {
  // Private constructor to prevent instantiation
  AppRouter._();

  /// Global router instance
  static final GoRouter _router = GoRouter(
    // Initial location when app starts
    initialLocation: AppRoutes.splash,

    // Debug logging for development
    debugLogDiagnostics: true,

    // Refresh listenable - will rebuild router when auth state changes
    refreshListenable: AuthStateNotifier.instance,

    // Central redirect to validate authentication and deep-link params
    redirect: (context, state) async {
           final uri = state.uri;
      // Normalize custom-scheme links like jobsahi://feed/post/{token}
      // where the host is "feed" and path is "/post/{token}".
      if (uri.scheme == 'jobsahi' &&
          uri.host == 'feed' &&
          uri.path.startsWith('/post/')) {
        final token = uri.path.substring('/post/'.length);
        if (token.isNotEmpty) {
          return AppRoutes.feedPostWith(token);
        }
      }
      // Universal Links may open the app for any jobsahi.com URL on iOS; send campus QR URLs to Safari/Chrome.
      if (_shouldOpenCampusVerificationInBrowser(uri)) {
        try {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } catch (e) {
          debugPrint('Campus verification → browser: $e');
        }
        final prefsEarly = sl<AppPreferences>();
        final ok = await prefsEarly.isLoggedIn() && await prefsEarly.hasToken();
        if (ok) return AppRoutes.home;
        return AppRoutes.splash;
      }
      final path = uri.path;

      // Public routes that don't require authentication
      const publicPaths = {
        AppRoutes.splash,
        AppRoutes.onboarding,
        AppRoutes.loginOtpEmail,
        AppRoutes.loginOtpCode,
        AppRoutes.loginVerifiedPopup,
        AppRoutes.createAccount,
        AppRoutes.createAccountPopup,
        AppRoutes.introduceYourself,
        AppRoutes.forgotPassword,
        AppRoutes.setPasswordCode,
        AppRoutes.setNewPassword,
        AppRoutes.changePassword,
      };

      // Check if current path is a public route
      final isPublicRoute = publicPaths.contains(path);

      // Get authentication status
      final appPrefs = sl<AppPreferences>();
      final isLoggedIn = await appPrefs.isLoggedIn();
      final hasToken = await appPrefs.hasToken();

      // If user is logged in, check for inactivity and forced password reset
      if (isLoggedIn && hasToken) {
        final userRole = (await appPrefs.getUserRole())?.toLowerCase().trim();
        final isRecruiter = userRole == AppConstants.recruiterRole;
        final isInstitute = userRole == AppConstants.instituteRole;

        final mustReset = await appPrefs.mustResetPassword();
        final passwordDeferred = await appPrefs.isPasswordResetDeferred();
        if (mustReset &&
            !passwordDeferred &&
            path != AppRoutes.changePassword &&
            !path.startsWith('${AppRoutes.changePassword}?')) {
          debugPrint('🔐 Must reset password — redirecting to change password.');
          return '${AppRoutes.changePassword}?required=true';
        }

        if (isRecruiter) {
          if (path == AppRoutes.splash ||
              path == AppRoutes.loginOtpEmail ||
              path == AppRoutes.onboarding ||
              path == AppRoutes.createAccount ||
              path == AppRoutes.home ||
              path == AppRoutes.jobs ||
              path.startsWith('/profile/builder')) {
            return AppRoutes.recruiterHome;
          }
        } else if (isInstitute) {
          if (path == AppRoutes.splash ||
              path == AppRoutes.loginOtpEmail ||
              path == AppRoutes.onboarding ||
              path == AppRoutes.createAccount ||
              path == AppRoutes.home ||
              path == AppRoutes.jobs ||
              path.startsWith('/profile/builder')) {
            return AppRoutes.instituteHome;
          }
        } else {
          final builderPaths = {
            AppRoutes.profileBuilderStep1,
            AppRoutes.profileBuilderStep2,
            AppRoutes.profileBuilderStep3,
            AppRoutes.profileBuilderComplete,
          };
          if (!mustReset &&
              !builderPaths.contains(path) &&
              path != AppRoutes.changePassword) {
            final isBuilderComplete =
                await _isProfileBuilderCompleteForCurrentUser(appPrefs);
            if (!isBuilderComplete) {
              return AppRoutes.profileBuilderStep1;
            }
          }
        }

        final inactivityService = InactivityService.instance;
        final isTokenExpired = await inactivityService.isTokenExpired();

        if (isTokenExpired) {
          // Token expired due to inactivity
          await inactivityService.handleTokenExpiry(context);
          return AppRoutes.loginOtpEmail;
        } else {
          // Update last active timestamp for current activity
          await inactivityService.updateLastActive();
        }
      }

      // If user is not logged in and trying to access protected route
      if (!isLoggedIn || !hasToken) {
        // Clear invalid session data
        if (!hasToken && isLoggedIn) {
          await appPrefs.clearAll();
        }

        // If trying to access a protected route, redirect to login with return path
        if (!isPublicRoute) {
          debugPrint(
            '🔒 Access denied: User not authenticated. Redirecting to login.',
          );
          // Store the intended destination in query params for redirect after login
          final returnPath = path;
          return '${AppRoutes.loginOtpEmail}?returnPath=${Uri.encodeComponent(returnPath)}';
        }
      }

      // If user is logged in and trying to access auth routes, redirect to appropriate screen
      if (isLoggedIn && hasToken && isPublicRoute && path != AppRoutes.splash) {
        // Check if trying to access auth routes (including success popups)
        const authRoutes = {
          AppRoutes.loginOtpEmail,
          AppRoutes.loginOtpCode,
          AppRoutes.loginVerifiedPopup,
          AppRoutes.createAccount,
          AppRoutes.createAccountPopup,
          AppRoutes.introduceYourself,
          AppRoutes.forgotPassword,
          AppRoutes.setPasswordCode,
          AppRoutes.setNewPassword,
        };

        if (authRoutes.contains(path)) {
          final userRole = (await appPrefs.getUserRole())?.toLowerCase().trim();
          if (userRole == AppConstants.recruiterRole) return AppRoutes.recruiterHome;
          if (userRole == AppConstants.instituteRole) return AppRoutes.instituteHome;

          final isBuilderComplete =
              await _isProfileBuilderCompleteForCurrentUser(appPrefs);
          return isBuilderComplete
              ? AppRoutes.home
              : AppRoutes.profileBuilderStep1;
        }

        return null;
      }

      // If on public route, allow access
      if (isPublicRoute) return null;

      // Prevent reopening profile builder once completed.
      final builderPaths = {
        AppRoutes.profileBuilderStep1,
        AppRoutes.profileBuilderStep2,
        AppRoutes.profileBuilderStep3,
        AppRoutes.profileBuilderComplete,
      };
      if (builderPaths.contains(path)) {
        final isBuilderComplete = await _isProfileBuilderCompleteForCurrentUser(
          appPrefs,
        );
        if (isBuilderComplete) {
          return AppRoutes.home;
        }
      }

      // For now, enforce the onboarding flow after splash:
      // Location permission screen should only be reachable after completing
      // Profile Builder Step 3 (passed via query param).
      if (path == AppRoutes.locationPermission) {
        // Allow location permission for testing
        return null;
      }

      // Validate dynamic id segments for known patterns
      if (path.startsWith('/jobs/details/')) {
        final id = state.pathParameters['id'];
        if (id == null || !_isValidId(id)) return AppRoutes.notFound;
      }
      if (path.startsWith('/jobs/review/')) {
        final id = state.pathParameters['id'];
        if (id == null || !_isValidId(id)) return AppRoutes.notFound;
      }
      if (path.startsWith('/jobs/company/')) {
        final id = state.pathParameters['id'];
        if (id == null || !_isValidId(id)) return AppRoutes.notFound;
      }
      if (path.startsWith('/jobs/application/step/')) {
        final id = state.pathParameters['id'];
        if (id == null || !_isValidId(id)) return AppRoutes.notFound;
      }
      if (path.startsWith('/courses/')) {
        if (path == AppRoutes.savedCourses) {
          // allow
        } else {
          final id = state.pathParameters['id'];
          if (id == null || !_isValidId(id)) return AppRoutes.notFound;
        }
      }
      if (path.startsWith('/skill-test/')) {
        final id = state.pathParameters['id'];
        if (id == null || !_isValidId(id)) return AppRoutes.notFound;
      }
      if (path.startsWith('/feed/post/')) {
        final id = state.pathParameters['id'];
        if (id == null || !_isValidId(id)) return AppRoutes.notFound;
      }
      if (path.startsWith('/campus-drive/')) {
        if (path == AppRoutes.campusCalendar || path == AppRoutes.myCampusApplications) {
          // allow
        } else {
          final id = state.pathParameters['id'];
          if (id == null || !_isValidId(id)) return AppRoutes.notFound;
        }
      }

      return null;
    },

    // Error handling for unknown routes
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found: ${state.uri}',
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go to Home'),
            ),
          ],
        ),
      ),
    ),

    // Route configuration
    routes: [
      // ==================== AUTHENTICATION ROUTES ====================
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      GoRoute(
        path: AppRoutes.loginOtpEmail,
        name: 'loginOtpEmail',
        builder: (context, state) {
          // Check if user came from splash (returning user) or onboarding (new user)
          final fromSplash = state.uri.queryParameters['fromSplash'] == 'true';
          // Get return path if user was trying to access a protected route
          final returnPath = state.uri.queryParameters['returnPath'];
          final role = state.uri.queryParameters['role'];
          final email = state.uri.queryParameters['email'];
          return LoginOtpEmailScreen(
            showBackButton: !fromSplash,
            returnPath: returnPath,
            initialRole: role,
            initialEmail: email,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.loginOtpCode,
        name: 'loginOtpCode',
        builder: (context, state) => const LoginOtpCodeScreen(),
      ),

      GoRoute(
        path: AppRoutes.loginVerifiedPopup,
        name: 'loginVerifiedPopup',
        builder: (context, state) =>
            SuccessPopupScreen.fromRoute(context, state),
      ),

      GoRoute(
        path: AppRoutes.createAccount,
        name: 'createAccount',
        builder: (context, state) {
          final role = state.uri.queryParameters['role'];
          return CreateAccountScreen(initialRole: role);
        },
      ),

      GoRoute(
        path: AppRoutes.createAccountPopup,
        name: 'createAccountPopup',
        builder: (context, state) => const SuccessPopupScreen(
          title: 'Account Created Successfully!',
          description:
              'Your account has been created successfully. You can now log in to access all features and start your job search journey.',
          buttonText: 'Continue',
          navigationRoute: AppRoutes.loginOtpEmail,
        ),
      ),

      GoRoute(
        path: AppRoutes.introduceYourself,
        name: 'introduceYourself',
        builder: (context, state) {
          final returnPath = state.uri.queryParameters['returnPath'];
          return IntroduceYourselfScreen(returnPath: returnPath);
        },
      ),

      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      GoRoute(
        path: AppRoutes.setPasswordCode,
        name: 'setPasswordCode',
        builder: (context, state) => const SetPasswordCodeScreen(),
      ),

      GoRoute(
        path: AppRoutes.setNewPassword,
        name: 'setNewPassword',
        builder: (context, state) => const SetNewPasswordScreen(),
      ),

      GoRoute(
        path: AppRoutes.changePassword,
        name: 'changePassword',
        builder: (context, state) {
          final requiredOnboarding =
              state.uri.queryParameters['required'] == 'true';
          return ChangePasswordPage(requiredOnboarding: requiredOnboarding);
        },
      ),

      // ==================== RECRUITER ROUTES WITH SHELL ====================
      ShellRoute(
        builder: (context, state, child) => RecruiterScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.recruiterHome,
            name: 'recruiterHome',
            builder: (context, state) => const RecruiterHomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.recruiterJobs,
            name: 'recruiterJobs',
            builder: (context, state) => const RecruiterJobsScreen(),
          ),
          GoRoute(
            path: AppRoutes.recruiterCandidates,
            name: 'recruiterCandidates',
            builder: (context, state) => const RecruiterCandidatesScreen(),
          ),
          GoRoute(
            path: AppRoutes.recruiterInterviews,
            name: 'recruiterInterviews',
            builder: (context, state) => const RecruiterInterviewsScreen(),
          ),
          GoRoute(
            path: AppRoutes.recruiterProfile,
            name: 'recruiterProfile',
            builder: (context, state) => const RecruiterProfileScreen(),
          ),
        ],
      ),

      // Post Job Standalone Route
      GoRoute(
        path: AppRoutes.recruiterPostJob,
        name: 'recruiterPostJob',
        builder: (context, state) => PostJobScreen(
          job: state.extra is RecruiterJob ? state.extra as RecruiterJob : null,
        ),
      ),

      // Schedule Interview Standalone Route
      GoRoute(
        path: AppRoutes.recruiterScheduleInterview,
        name: 'recruiterScheduleInterview',
        builder: (context, state) => const ScheduleInterviewScreen(),
      ),

      // Recruiter Campus Drive Mappings
      GoRoute(
        path: AppRoutes.recruiterCampusDrives,
        name: 'recruiterCampusDrives',
        builder: (context, state) => const RecruiterCampusDrivesScreen(),
      ),

      // Recruiter Analytics & Funnel Reports
      GoRoute(
        path: AppRoutes.recruiterAnalytics,
        name: 'recruiterAnalytics',
        builder: (context, state) => const RecruiterAnalyticsScreen(),
      ),

      GoRoute(
        path: AppRoutes.recruiterSkillTests,
        name: 'recruiterSkillTests',
        builder: (context, state) => const RecruiterSkillTestsScreen(),
      ),

      // Recruiter Edit Company Profile
      GoRoute(
        path: AppRoutes.recruiterEditCompany,
        name: 'recruiterEditCompany',
        builder: (context, state) => const EditCompanyProfileScreen(),
      ),

      // ==================== INSTITUTE ROUTES WITH SHELL ====================
      ShellRoute(
        builder: (context, state, child) => InstituteScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.instituteHome,
            name: 'instituteHome',
            builder: (context, state) => const InstituteHomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.instituteStudents,
            name: 'instituteStudents',
            builder: (context, state) => const InstituteStudentsScreen(),
          ),
          GoRoute(
            path: AppRoutes.instituteDrives,
            name: 'instituteDrives',
            builder: (context, state) => const InstituteDrivesScreen(),
          ),
          GoRoute(
            path: AppRoutes.instituteAcademics,
            name: 'instituteAcademics',
            builder: (context, state) => const InstituteAcademicsScreen(),
          ),
          GoRoute(
            path: AppRoutes.instituteSettings,
            name: 'instituteSettings',
            builder: (context, state) => const InstituteSettingsScreen(),
          ),
        ],
      ),

      // Add Student Standalone Route
      GoRoute(
        path: AppRoutes.instituteAddStudent,
        name: 'instituteAddStudent',
        builder: (context, state) => const AddStudentScreen(),
      ),

      // Request Campus Drive Standalone Route
      GoRoute(
        path: AppRoutes.instituteRequestDrive,
        name: 'instituteRequestDrive',
        builder: (context, state) => const RequestCampusDriveScreen(),
      ),

      // Institute Placement Records & Logging
      GoRoute(
        path: AppRoutes.institutePlacements,
        name: 'institutePlacements',
        builder: (context, state) => const PlacementRecordsScreen(),
      ),

      // Institute Faculty Directory
      GoRoute(
        path: AppRoutes.instituteFaculty,
        name: 'instituteFaculty',
        builder: (context, state) => const InstituteFacultyScreen(),
      ),

      // Institute Automated Drive Alerts
      GoRoute(
        path: AppRoutes.instituteAlerts,
        name: 'instituteAlerts',
        builder: (context, state) => const InstituteAlertsScreen(),
      ),

      // ==================== MAIN APP ROUTES WITH SHELL ROUTE ====================
      ShellRoute(
        builder: (context, state, child) {
          return MainScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/jobs',
            name: 'jobs',
            builder: (context, state) => const JobsScreen(),
          ),
          GoRoute(
            path: '/feed/landing',
            name: 'feedLanding',
            builder: (context, state) => const FeedLandingScreen(),
          ),
          GoRoute(
            path: '/learning',
            name: 'learning',
            builder: (context, state) => const LearningCenterPage(),
          ),
          GoRoute(
            path: '/campus-drive',
            name: 'campus-drive',
            builder: (context, state) => const CampusDriveListScreen(),
          ),
          GoRoute(
            path: '/application-tracker',
            name: 'application-tracker',
            builder: (context, state) {
              final fromProfile =
                  state.uri.queryParameters['fromProfile'] == 'true';
              final tabIndex =
                  int.tryParse(state.uri.queryParameters['tabIndex'] ?? '0') ??
                  0;
              return ApplicationTrackerScreen(
                isFromProfile: fromProfile,
                initialTabIndex: tabIndex,
              );
            },
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) =>
                const ProfileDetailsScreen(isFromBottomNavigation: true),
          ),
        ],
      ),

      // ==================== FEED (full-screen reels — outside shell) ====================
      GoRoute(
        path: AppRoutes.feedReels,
        name: 'feedReels',
        builder: (context, state) {
          final idx =
              int.tryParse(state.uri.queryParameters['initialIndex'] ?? '0') ??
              0;
          return FeedReelsScreen(initialIndex: idx);
        },
      ),

      // Shared feed post deep link (https://jobsahi.com/feed/post/{token})
      GoRoute(
        path: AppRoutes.feedPost,
        name: 'feedPost',
        builder: (context, state) {
          final token = state.pathParameters['id'] ?? '';
          return FeedReelsScreen(initialPostId: decodeFeedShareId(token));
        },
      ),

      // ==================== PROFILE ROUTES ====================
      GoRoute(
        path: AppRoutes.profile,
        name: 'profileMenu',
        builder: (context, state) => const MenuScreen(),
      ),

      GoRoute(
        path: AppRoutes.profileDetails,
        name: 'profileDetails',
        builder: (context, state) =>
            const ProfileDetailsScreen(isFromBottomNavigation: false),
      ),

      GoRoute(
        path: AppRoutes.personalizeJobfeed,
        name: 'personalizeJobfeed',
        builder: (context, state) => const PersonalizeJobfeedScreen(),
      ),

      GoRoute(
        path: AppRoutes.yourLocation,
        name: 'yourLocation',
        builder: (context, state) => const YourLocationScreen(),
      ),

      GoRoute(
        path: AppRoutes.locationPermission,
        name: 'locationPermission',
        builder: (context, state) {
          final isFromCurrentLocation =
              state.uri.queryParameters['isFromCurrentLocation'] == 'true';
          return LocationPermissionScreen(
            isFromCurrentLocation: isFromCurrentLocation,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.profileBuilderStep1,
        name: 'profileBuilderStep1',
        builder: (context, state) => const ProfileBuilderStep1Screen(),
      ),

      GoRoute(
        path: AppRoutes.profileBuilderStep2,
        name: 'profileBuilderStep2',
        builder: (context, state) => const ProfileBuilderStep2Screen(),
      ),

      // Profile builder is now 2 steps. Step 3/4 are backward-compatible
      // aliases to the current final builder step screen.
      GoRoute(
        path: AppRoutes.profileBuilderStep3,
        name: 'profileBuilderStep3',
        builder: (context, state) => const ProfileBuilderStep2Screen(),
      ),

      GoRoute(
        path: AppRoutes.profileBuilderStep4,
        name: 'profileBuilderStep4',
        builder: (context, state) => const ProfileBuilderStep2Screen(),
      ),

      GoRoute(
        path: AppRoutes.profileBuilderComplete,
        name: 'profileBuilderComplete',
        builder: (context, state) => const ProfileBuilderCompleteScreen(),
      ),

      // ==================== JOBS ROUTES ====================
      GoRoute(
        path: AppRoutes.jobDetails,
        name: 'jobDetails',
        builder: (context, state) {
          // Safely extract ID from path parameters
          final id = state.pathParameters['id'] ?? '';
          debugPrint('🔵 [Router] Job details route - ID from URL: $id');
          debugPrint('🔵 [Router] Full path: ${state.uri}');
          debugPrint('🔵 [Router] Path parameters: ${state.pathParameters}');
          Map<String, dynamic> job;
          if (state.extra is Map<String, dynamic>) {
            job = Map<String, dynamic>.from(
              state.extra as Map<String, dynamic>,
            );
            job['id'] = id;
          } else {
            // Create a job object with the correct ID from URL
            job = {
              'id': id,
              'title': 'Loading...',
              'company': 'Loading...',
              'location': 'Loading...',
              'salary': 'Loading...',
              'description': 'Loading job details...',
            };
          }
          debugPrint('🔵 [Router] Created job object: $job');
          return JobDetailsScreen(job: job);
        },
      ),

      GoRoute(
        path: AppRoutes.savedJobs,
        name: 'savedJobs',
        builder: (context, state) => const SavedJobsScreen(),
      ),

      GoRoute(
        path: AppRoutes.calendarView,
        name: 'calendarView',
        builder: (context, state) => const CalendarViewScreen(),
      ),

      GoRoute(
        path: AppRoutes.writeReview,
        name: 'writeReview',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final job = _findJobByIdOrDefault(id);
          return WriteReviewScreen(job: job);
        },
      ),

      GoRoute(
        path: AppRoutes.aboutCompany,
        name: 'aboutCompany',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final company = _findCompanyByIdOrDefault(id);
          return AboutCompanyScreen(company: company);
        },
      ),

      GoRoute(
        path: AppRoutes.jobApplicationSuccess,
        name: 'jobApplicationSuccess',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final extra = state.extra;
          Map<String, dynamic> job;
          if (extra is Map<String, dynamic>) {
            job = Map<String, dynamic>.from(extra);
            job['id'] = id;
          } else {
            job = Map<String, dynamic>.from(JobData.recommendedJobs.first);
            job['id'] = id.isNotEmpty ? id : job['id']?.toString() ?? '';
          }
          return JobApplicationSuccessScreen(job: job);
        },
      ),

      GoRoute(
        path: AppRoutes.jobStep,
        name: 'jobStep',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final extra = state.extra;

          // Prefer extra data if available (most reliable)
          if (extra is Map<String, dynamic>) {
            final job = Map<String, dynamic>.from(extra);
            job['id'] = id ?? job['id']?.toString() ?? '0';
            return JobStepScreen(job: job);
          }

          // Fallback to finding job by ID
          final job = _findJobByIdOrDefault(id);
          job['id'] = id ?? job['id']?.toString() ?? '0';
          return JobStepScreen(job: job);
        },
      ),

      GoRoute(
        path: AppRoutes.studentApplicationDetail,
        name: 'studentApplicationDetail',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          Map<String, dynamic>? initialData;
          if (state.extra is Map<String, dynamic>) {
            initialData = Map<String, dynamic>.from(
              state.extra as Map<String, dynamic>,
            );
          }
          return StudentApplicationDetailScreen(
            applicationId: id,
            initialData: initialData,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.interviewDetail,
        name: 'interviewDetail',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final interviewId = int.tryParse(id) ?? 0;
          if (interviewId == 0) {
            return const Scaffold(
              body: Center(child: Text('Invalid interview ID')),
            );
          }
          return InterviewDetailScreen(interviewId: interviewId);
        },
      ),

      // ==================== COURSES ROUTES ====================
      GoRoute(
        path: AppRoutes.courseDetails,
        name: 'courseDetails',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final extra = state.extra;

          // Prefer extra data if available (includes saved status)
          if (extra is Map<String, dynamic>) {
            final course = Map<String, dynamic>.from(extra);
            course['id'] = id ?? course['id']?.toString() ?? '0';
            return CourseDetailsPage(course: course);
          }

          // Fallback to generating course by ID
          final course = _generateCourseById(id);
          course['id'] = id ?? course['id']?.toString() ?? '0';
          return CourseDetailsPage(course: course);
        },
      ),

      GoRoute(
        path: AppRoutes.savedCourses,
        name: 'savedCourses',
        builder: (context, state) => const SavedCoursesPage(),
      ),

      // ==================== CAMPUS DRIVE ROUTES ====================
      GoRoute(
        path: AppRoutes.campusDriveList,
        name: 'campusDriveList',
        builder: (context, state) => const CampusDriveListScreen(),
      ),

      GoRoute(
        path: AppRoutes.campusCalendar,
        name: 'campusCalendar',
        builder: (context, state) => const CampusCalendarPage(),
      ),

      GoRoute(
        path: AppRoutes.campusDriveDetails,
        name: 'campusDriveDetails',
        builder: (context, state) {
          final encodedId = state.pathParameters['id'] ?? '0';
          final id = ApplicationUtils.decodeDriveId(encodedId);
          return CampusDriveDetailsScreen(driveId: id);
        },
      ),

      GoRoute(
        path: AppRoutes.campusCompanyDetails,
        name: 'campusCompanyDetails',
        builder: (context, state) {
          final encodedId = state.pathParameters['id'] ?? '0';
          final companyId = state.pathParameters['companyId'] ?? '0';
          return CampusCompanyDetailsScreen(
            driveId: encodedId,
            companyId: companyId,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.campusApplicationDetails,
        name: 'campusApplicationDetails',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '0';
          int? driveId;

          // When navigating from within the app we pass extra data that
          // includes the related driveId. Use it if available so that the
          // details API can send both application_id and drive_id.
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            final rawDriveId = extra['driveId'];
            if (rawDriveId != null) {
              driveId = int.tryParse(rawDriveId.toString());
            }
          }

          return ApplicationDetailsScreen(applicationId: id, driveId: driveId);
        },
      ),

      // ==================== SKILL TEST ROUTES ====================
      GoRoute(
        path: AppRoutes.skillTestDetails,
        name: 'skillTestDetails',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final extra = state.extra;
          Map<String, dynamic> job;
          if (extra is Map<String, dynamic>) {
            job = Map<String, dynamic>.from(extra);
            if (id != null) {
              job['id'] = id;
            }
          } else {
            job = _findJobByIdOrDefault(id);
          }
          return SkillTestDetailsScreen(job: job);
        },
      ),

      GoRoute(
        path: AppRoutes.skillTestInstructions,
        name: 'skillTestInstructions',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final extra = state.extra;
          Map<String, dynamic> job = _findJobByIdOrDefault(id);
          Map<String, dynamic> test = <String, dynamic>{};
          if (extra is Map<String, dynamic>) {
            final extraJob = extra['job'];
            final extraTest = extra['test'];
            if (extraJob is Map<String, dynamic>) {
              job = Map<String, dynamic>.from(extraJob);
              if (id != null) {
                job['id'] = id;
              }
            }
            if (extraTest is Map<String, dynamic>) {
              test = Map<String, dynamic>.from(extraTest);
              if (id != null) {
                test['id'] = id;
              }
            }
          }
          return SkillTestInstructionsScreen(job: job, test: test);
        },
      ),

      GoRoute(
        path: AppRoutes.skillsTestFAQ,
        name: 'skillsTestFAQ',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final extra = state.extra;
          Map<String, dynamic> job = _findJobByIdOrDefault(id);
          Map<String, dynamic> test = <String, dynamic>{};
          if (extra is Map<String, dynamic>) {
            final extraJob = extra['job'];
            final extraTest = extra['test'];
            if (extraJob is Map<String, dynamic>) {
              job = Map<String, dynamic>.from(extraJob);
              if (id != null) {
                job['id'] = id;
              }
            }
            if (extraTest is Map<String, dynamic>) {
              test = Map<String, dynamic>.from(extraTest);
              if (id != null) {
                test['id'] = id;
              }
            }
          }
          return SkillsTestFAQScreen(job: job, test: test);
        },
      ),

      // ==================== SETTINGS ROUTES ====================
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),

      GoRoute(
        path: AppRoutes.about,
        name: 'about',
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        path: AppRoutes.contactUs,
        name: 'contactUs',
        builder: (context, state) => const ContactUsPage(),
      ),
      GoRoute(
        path: AppRoutes.supportChat,
        name: 'supportChat',
        builder: (context, state) => const SupportChatPage(),
      ),

      GoRoute(
        path: AppRoutes.helpCenter,
        name: 'helpCenter',
        builder: (context, state) => const HelpCenterPage(),
      ),
      GoRoute(
        path: AppRoutes.feedback,
        name: 'feedback',
        builder: (context, state) => const FeedbackPage(),
      ),
      GoRoute(
        path: AppRoutes.faqs,
        name: 'faqs',
        builder: (context, state) => const FaqsPage(),
      ),

      GoRoute(
        path: AppRoutes.privacyPolicy,
        name: 'privacyPolicy',
        builder: (context, state) => const PrivacyPolicyPage(),
      ),

      GoRoute(
        path: AppRoutes.termsConditions,
        name: 'termsConditions',
        builder: (context, state) => const TermsConditionsPage(),
      ),

      // Combined notification settings (permission + preferences)
      GoRoute(
        path: AppRoutes.notificationSettings,
        name: 'notificationSettings',
        builder: (context, state) => const NotificationSettingsPage(),
      ),

      // Legacy routes (kept for backward compatibility)
      GoRoute(
        path: AppRoutes.notificationPermission,
        name: 'notificationPermission',
        builder: (context, state) => const NotificationPermissionPage(),
      ),

      GoRoute(
        path: AppRoutes.notificationPreferences,
        name: 'notificationPreferences',
        builder: (context, state) => const NotificationPreferencesPage(),
      ),

      GoRoute(
        path: AppRoutes.notificationHistory,
        name: 'notificationHistory',
        builder: (context, state) => const NotificationHistoryPage(),
      ),

      // ==================== NOT FOUND ROUTE ====================
      GoRoute(
        path: AppRoutes.notFound,
        name: 'notFound',
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Page Not Found')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'The page you are looking for does not exist.',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.go(AppRoutes.home),
                  child: const Text('Go to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  static Future<bool> _isProfileBuilderCompleteForCurrentUser(
    AppPreferences appPrefs,
  ) async {
    final role = (await appPrefs.getUserRole())?.toLowerCase().trim();
    if (role == AppConstants.recruiterRole || role == AppConstants.instituteRole) {
      return true;
    }

    final completedLocal = await appPrefs
        .isProfileBuilderCompletedForCurrentUser();
    if (completedLocal) return true;

    // Fallback: infer completion from server profile for returning users.
    try {
      final apiService = sl<ApiService>();
      final profileResponse = await apiService.getStudentProfile();
      if (profileResponse.data.profiles.isEmpty) return false;

      final profile = profileResponse.data.profiles.first;
      final hasName = profile.personalInfo.userName.trim().isNotEmpty;
      final hasPhone = profile.personalInfo.phoneNumber.trim().isNotEmpty;
      final hasGender = profile.personalInfo.gender.trim().isNotEmpty;
      final hasEducation = profile.professionalInfo.education.isNotEmpty;
      final hasRoles = profile.professionalInfo.trade.trim().isNotEmpty;
      final hasExperience = profile.professionalInfo.experience.isNotEmpty;
      final locationParts = profile.personalInfo.location
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      // 2-step builder saves city only (locality optional)
      final hasLocation = locationParts.isNotEmpty;

      final completed =
          hasName &&
          hasPhone &&
          hasGender &&
          hasEducation &&
          (hasRoles || hasExperience) &&
          hasLocation;

      if (completed) {
        await appPrefs.setProfileBuilderCompleted(true);
      }
      return completed;
    } catch (_) {
      return false;
    }
  }

  /// Get the router instance
  static GoRouter get router => _router;

  /// Navigate to a route with optional query parameters
  static void go(String route, {Map<String, String>? queryParameters}) {
    final uri = Uri(path: route, queryParameters: queryParameters);
    _router.go(uri.toString());
  }

  /// Push a new route onto the stack
  static void push(String route, {Map<String, String>? queryParameters}) {
    final uri = Uri(path: route, queryParameters: queryParameters);
    _router.push(uri.toString());
  }

  /// Replace the current route
  static void pushReplacement(
    String route, {
    Map<String, String>? queryParameters,
  }) {
    final uri = Uri(path: route, queryParameters: queryParameters);
    _router.pushReplacement(uri.toString());
  }

  /// Go back to the previous route
  static void pop() {
    _router.pop();
  }

  /// Check if we can go back
  static bool canPop() {
    return _router.canPop();
  }
}

// ==================== ROUTER HELPERS ====================
Map<String, dynamic> _findJobByIdOrDefault(String? id) {
  // Create a default job object to prevent "Bad state: No element" error
  Map<String, dynamic> getDefaultJob() {
    return {
      'id': id ?? '0',
      'title': 'Job Application',
      'company': 'Company',
      'location': 'Location',
      'description': 'Job description',
      'salary': 'Not specified',
      'job_type': 'Full-time',
      'experience_required': '0-2 years',
    };
  }

  if (id == null || id.isEmpty) {
    // Check if recommendedJobs is not empty before accessing first
    if (JobData.recommendedJobs.isNotEmpty) {
      return JobData.recommendedJobs.first;
    }
    return getDefaultJob();
  }

  final allJobs = <Map<String, dynamic>>[
    ...JobData.recommendedJobs,
    ...JobData.savedJobs,
    ...JobData.appliedJobs,
  ];

  // If no jobs available, return default
  if (allJobs.isEmpty) {
    return getDefaultJob();
  }

  final match = allJobs.cast<Map<String, dynamic>?>().firstWhere(
    (job) => job?['id']?.toString() == id,
    orElse: () => null,
  );

  // Return match if found, otherwise return default job
  if (match != null) {
    return match;
  }

  // If no match found, check if recommendedJobs has items, otherwise return default
  if (JobData.recommendedJobs.isNotEmpty) {
    return JobData.recommendedJobs.first;
  }

  return getDefaultJob();
}

Map<String, dynamic> _findCompanyByIdOrDefault(String? id) {
  // Try to resolve by job id to its company
  if (id != null && id.isNotEmpty) {
    final job = _findJobByIdOrDefault(id);
    final companyName = job['company']?.toString();
    if (companyName != null && JobData.companies.containsKey(companyName)) {
      return JobData.companies[companyName]!;
    }

    // Try direct company name key
    if (JobData.companies.containsKey(id)) {
      return JobData.companies[id]!;
    }

    // Try numeric index on companies list
    final index = int.tryParse(id);
    if (index != null && index >= 0 && index < JobData.companies.length) {
      return JobData.companies.values.elementAt(index);
    }
  }

  return JobData.companies.values.first;
}

Map<String, dynamic> _generateCourseById(String? id) {
  final safeId = id ?? 'unknown';
  return {
    'id': safeId,
    'title': 'Course $safeId',
    'category': 'General',
    'duration': '4 weeks',
    'fees': 0,
    'rating': 4,
    'totalRatings': 0,
    'description': 'Details for course $safeId will be loaded here.',
    'benefits': <String>[
      'Hands-on practice',
      'Mentor support',
      'Certificate of completion',
    ],
  };
}

// ==================== VALIDATION HELPERS ====================
bool _isValidId(String id) {
  // Allow URL-safe ids (letters, digits, dash, underscore), up to 64 chars
  return RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(id);
}

// ==================== AUTH STATE NOTIFIER ====================
/// Notifier that triggers router refresh when authentication state changes
class AuthStateNotifier extends ChangeNotifier {
  static final AuthStateNotifier _instance = AuthStateNotifier._internal();
  static AuthStateNotifier get instance => _instance;

  AuthStateNotifier._internal();

  /// Notify listeners when auth state changes (login/logout)
  void notify() {
    notifyListeners();
  }
}
