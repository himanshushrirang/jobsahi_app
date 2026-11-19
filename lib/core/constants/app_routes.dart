/// App Routes Constants
/// Centralized route paths for deep linking and navigation
/// All routes are designed to be SEO-friendly and support deep linking
class AppRoutes {
  // Private constructor to prevent instantiation
  AppRoutes._();

  // ==================== AUTHENTICATION ROUTES ====================
  /// Splash screen - initial loading screen
  static const String splash = '/splash';

  /// Onboarding screen - app introduction
  static const String onboarding = '/onboarding';

  /// Login with OTP email
  static const String loginOtpEmail = '/auth/login';

  /// Login with OTP code verification
  static const String loginOtpCode = '/auth/verify';

  /// Login verified success popup
  static const String loginVerifiedPopup = '/auth/verified';

  /// Create new account
  static const String createAccount = '/auth/create-account';

  /// Create account success popup
  static const String createAccountPopup = '/auth/create-account-popup';

  /// Introduce yourself (after account creation)
  static const String introduceYourself = '/auth/introduce-yourself';

  /// Forgot password
  static const String forgotPassword = '/auth/forgot-password';

  /// Set password code verification
  static const String setPasswordCode = '/auth/set-password-code';

  /// Set new password
  static const String setNewPassword = '/auth/set-new-password';

  /// Change password
  static const String changePassword = '/auth/change-password';

  // ==================== RECRUITER & INSTITUTE ROUTES ====================
  /// Recruiter dashboard home
  static const String recruiterHome = '/recruiter/home';

  /// Recruiter job management
  static const String recruiterJobs = '/recruiter/jobs';

  /// Recruiter post new job
  static const String recruiterPostJob = '/recruiter/jobs/post';

  /// Recruiter candidates management
  static const String recruiterCandidates = '/recruiter/candidates';

  /// Recruiter interviews schedule & panel
  static const String recruiterInterviews = '/recruiter/interviews';

  /// Recruiter schedule interview form
  static const String recruiterScheduleInterview = '/recruiter/interviews/schedule';

  /// Recruiter company profile & team
  static const String recruiterProfile = '/recruiter/profile';

  /// Recruiter edit company profile
  static const String recruiterEditCompany = '/recruiter/profile/edit';

  /// Recruiter campus drive mappings
  static const String recruiterCampusDrives = '/recruiter/campus-drives';

  /// Recruiter hiring analytics and funnel reports
  static const String recruiterAnalytics = '/recruiter/analytics';

  static const String recruiterSkillTests = '/recruiter/skill-tests';

  /// Institute dashboard home
  static const String instituteHome = '/institute/home';

  /// Institute students directory
  static const String instituteStudents = '/institute/students';

  /// Institute add new student
  static const String instituteAddStudent = '/institute/students/add';

  /// Institute campus drives
  static const String instituteDrives = '/institute/drives';

  /// Institute request new campus drive
  static const String instituteRequestDrive = '/institute/drives/request';

  /// Institute campus drive details & student actions
  static const String instituteDriveDetail = '/institute/drives/details/:id';

  /// Institute academic structure (courses, batches, depts)
  static const String instituteAcademics = '/institute/academics';

  /// Institute placement records & logging
  static const String institutePlacements = '/institute/placements';

  /// Institute faculty members directory
  static const String instituteFaculty = '/institute/faculty';

  /// Institute notifications & automated drive alerts
  static const String instituteAlerts = '/institute/alerts';

  /// Institute profile & settings
  static const String instituteSettings = '/institute/settings';

  // ==================== MAIN APP ROUTES ====================
  /// Home screen - main dashboard (redirects to jobs)
  static const String home = '/jobs';

  /// Jobs screen - job listings (moved from home)
  static const String jobs = '/jobs';

  /// Learning center - courses overview
  static const String learning = '/learning';

  /// Feed discovery / landing (inside main shell — bottom nav visible)
  static const String feedLanding = '/feed/landing';

  /// Reels-style full-screen feed viewer
  static const String feedReels = '/feed/reels';

  /// Build feed reels route with optional start index and category filter.
  static String feedReelsWith({int initialIndex = 0, String? categoryId}) {
    final q = <String, String>{
      if (initialIndex > 0) 'initialIndex': '$initialIndex',
      if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
    };
    if (q.isEmpty) return feedReels;
    final qStr = q.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
    return '$feedReels?$qStr';
  }

  /// Single feed post opened via shared deep link
  /// (https://jobsahi.com/feed/post/{id})
  static const String feedPost = '/feed/post/:id';

  /// Build the in-app path for a specific shared feed post.
  static String feedPostWith(String postId) => '/feed/post/$postId';

  /// Application tracker
  static const String applicationTracker = '/application-tracker';

  /// Profile menu screen
  static const String profile = '/profile/menu';

  /// Profile details screen
  static const String profileDetails = '/profile/details';

  /// Personalize job feed
  static const String personalizeJobfeed = '/profile/personalize';

  /// Job status tracking
  static const String jobStatus = '/profile/job-status';

  /// User location setup
  static const String yourLocation = '/profile/location';

  /// Location permission screen
  static const String locationPermission = '/profile/location/permission';

  /// Profile builder step 1
  static const String profileBuilderStep1 = '/profile/builder/step1';

  /// Profile builder step 2
  static const String profileBuilderStep2 = '/profile/builder/step2';

  /// Profile builder step 3 (legacy alias - builder is now 2 steps)
  static const String profileBuilderStep3 = '/profile/builder/step3';

  /// Profile builder step 4 (legacy alias - builder is now 2 steps)
  static const String profileBuilderStep4 = '/profile/builder/step4';

  /// Profile builder completion (shown after final step)
  static const String profileBuilderComplete = '/profile/builder/complete';


  // ==================== JOBS ROUTES ====================
  /// Job details screen with dynamic ID
  static const String jobDetails = '/jobs/details/:id';

  /// Saved jobs
  static const String savedJobs = '/jobs/saved';

  /// Calendar view for job applications
  static const String calendarView = '/jobs/applications/calendar';

  /// Write review for a job/company
  static const String writeReview = '/jobs/review/:id';

  /// About company page
  static const String aboutCompany = '/jobs/company/:id';

  /// Job application success
  static const String jobApplicationSuccess = '/jobs/application/success/:id';

  /// Job application step
  static const String jobStep = '/jobs/application/step/:id';

  /// Student application detail
  static const String studentApplicationDetail = '/application/details/:id';

  /// Interview detail
  static const String interviewDetail = '/interviews/details/:id';

  // ==================== COURSES ROUTES ====================

  /// Course details with dynamic ID
  static const String courseDetails = '/courses/:id';

  /// Saved courses
  static const String savedCourses = '/courses/saved';

  // ==================== CAMPUS DRIVE ROUTES ====================
  /// Campus drive list screen
  static const String campusDriveList = '/campus-drive';

  /// Campus calendar screen
  static const String campusCalendar = '/campus-drive/calendar';

  /// Campus drive details with dynamic ID
  static const String campusDriveDetails = '/campus-drive/:id';

  /// Campus company details
  static const String campusCompanyDetails = '/campus-drive/:id/company/:companyId';

  /// My campus applications
  static const String myCampusApplications = '/campus-drive/my-applications';

  /// Campus application details with dynamic ID
  static const String campusApplicationDetails = '/campus-drive/application/:id';

  // ==================== SKILL TEST ROUTES ====================
  /// Skill test details with dynamic ID
  static const String skillTestDetails = '/skill-test/:id/details';

  /// Skill test instructions
  static const String skillTestInstructions = '/skill-test/:id/instructions';

  /// Skills test FAQ
  static const String skillsTestFAQ = '/skill-test/:id/faq';

  // ==================== SETTINGS ROUTES ====================
  /// Settings main page
  static const String settings = '/settings';

  /// About page
  static const String about = '/settings/about';
  static const String contactUs = '/settings/contact-us';
  static const String supportChat = '/settings/support-chat';

  /// Help center
  static const String helpCenter = '/settings/help';
  static const String feedback = '/settings/feedback';
  static const String faqs = '/settings/faqs';

  /// Privacy policy
  static const String privacyPolicy = '/settings/privacy';

  /// Terms and conditions
  static const String termsConditions = '/settings/terms';

  /// Notification settings (combined permission + preferences)
  static const String notificationSettings = '/settings/notifications';

  /// Notification permission (legacy - kept for backward compatibility)
  static const String notificationPermission =
      '/settings/notifications/permission';

  /// Notification preferences (legacy - kept for backward compatibility)
  static const String notificationPreferences =
      '/settings/notifications/preferences';

  /// Notification history
  static const String notificationHistory = '/settings/notifications/history';

  // ==================== FALLBACK/ERROR ROUTES ====================
  /// Not found route
  static const String notFound = '/404';

  // ==================== UTILITY METHODS ====================

  /// Generate job details route with ID
  static String jobDetailsWithId(String id) => '/jobs/details/$id';

  /// Generate course details route with ID
  static String courseDetailsWithId(String id) => '/courses/$id';

  /// Generate skill test details route with ID
  static String skillTestDetailsWithId(String id) => '/skill-test/$id/details';

  /// Generate skill test instructions route with ID
  static String skillTestInstructionsWithId(String id) =>
      '/skill-test/$id/instructions';

  /// Generate skill test FAQ route with ID
  static String skillTestFAQWithId(String id) => '/skill-test/$id/faq';

  /// Generate write review route with ID
  static String writeReviewWithId(String id) => '/jobs/review/$id';

  /// Generate about company route with ID
  static String aboutCompanyWithId(String id) => '/jobs/company/$id';

  /// Generate job step route with ID
  static String jobStepWithId(String id) => '/jobs/application/step/$id';

  /// Generate job application success route with ID
  static String jobApplicationSuccessWithId(String id) =>
      '/jobs/application/success/$id';

  /// Generate student application detail route with ID
  static String studentApplicationDetailWithId(String id) =>
      '/application/details/$id';

  /// Generate interview detail route with ID
  static String interviewDetailWithId(String id) => '/interviews/details/$id';

  /// Generate campus drive details route with ID
  static String campusDriveDetailsWithId(String id) => '/campus-drive/$id';

  /// Generate institute campus drive detail route with ID
  static String instituteDriveDetailWithId(String id) => '/institute/drives/details/$id';

  /// Campus calendar route
  static String campusCalendarRoute() => campusCalendar;

  /// Generate campus application details route with ID
  static String campusApplicationDetailsWithId(String id) =>
      '/campus-drive/application/$id';
}
