// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settings => 'Settings';

  @override
  String get profile => 'Profile';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System Default';

  @override
  String get english => 'English';

  @override
  String get hindi => 'Hindi';

  @override
  String get resume => 'Resume';

  @override
  String get skills => 'Skills';

  @override
  String get experience => 'Experience';

  @override
  String get education => 'Education';

  @override
  String get aboutMe => 'About me';

  @override
  String get noSkillsAdded => 'No Skills Added';

  @override
  String get nameLabel => 'Name';

  @override
  String get genderLabel => 'Gender';

  @override
  String get dobLabel => 'Date of Birth';

  @override
  String get passwordChange => 'Password Change';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsAndConditions => 'Terms & Conditions';

  @override
  String get signInWith => 'Sign in with';

  @override
  String get signInWelcome => 'Log in to reach your dream job';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithLinkedIn => 'Continue with LinkedIn';

  @override
  String get notAMember => 'Not a member?';

  @override
  String get createAnAccount => 'Create an account';

  @override
  String get emailLabel => 'Email Address';

  @override
  String get emailHint => 'Email address';

  @override
  String get phoneLabel => 'Phone Number';

  @override
  String get phoneHint => 'Mobile number';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get orLoginWith => 'Or Login with';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get createAccount => 'Create Account';

  @override
  String get allJobs => 'All Jobs';

  @override
  String get savedJobs => 'Saved Jobs';

  @override
  String get noJobsFound => 'No jobs found';

  @override
  String get adjustSearchFilters => 'Try adjusting your search or filters';

  @override
  String get clearAll => 'Clear All';

  @override
  String pageInfo(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get salary => 'Salary';

  @override
  String get location => 'Location';

  @override
  String get jobType => 'Job Type';

  @override
  String get workMode => 'Work Mode';

  @override
  String get retry => 'Retry';

  @override
  String get exitApp => 'Exit App';

  @override
  String get exitConfirm => 'Are you sure you want to exit Jobsahi?';

  @override
  String get cancel => 'Cancel';

  @override
  String get exit => 'Exit';

  @override
  String get searchJobs => 'Search Jobs';

  @override
  String get searchCourses => 'Search Courses';

  @override
  String get campusDrive => 'Campus Drive';

  @override
  String get jobStatus => 'Job Status';

  @override
  String get profileDetails => 'Profile Details';

  @override
  String get home => 'Home';

  @override
  String get courses => 'Courses';

  @override
  String get tracker => 'Tracker';

  @override
  String get resumeSyncSuccess => 'Resume synced successfully to your profile!';

  @override
  String syncFailed(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get profileImageRemoved => 'Profile image removed successfully!';

  @override
  String get profileImageUpdated => 'Profile image updated successfully!';

  @override
  String uploading(String fileName) {
    return 'Uploading $fileName...';
  }

  @override
  String get locationNotProvided => 'Location not provided';

  @override
  String get resumeBuilder => 'Resume Builder';

  @override
  String resumeBuilderLockMsg(String fields) {
    return 'Please fill $fields to use Resume Builder';
  }

  @override
  String get downloadResume => 'Download your Resume';

  @override
  String get allDrives => 'All Drives';

  @override
  String get myApplications => 'My Applications';

  @override
  String get failedLoadCampus =>
      'Failed to load campus drives. Please check your connection.';

  @override
  String get noCampusAvailable => 'No Campus Drives Available';

  @override
  String get noCampusSub =>
      'There are no campus drives available at the moment.';

  @override
  String lastDate(String date) {
    return 'Last Date: $date';
  }

  @override
  String get lastDateLabel => 'Last Date';

  @override
  String companiesCount(Object count) {
    return '$count Companies';
  }

  @override
  String applicantsCount(Object count) {
    return '$count Applicants';
  }

  @override
  String get closed => 'Closed';

  @override
  String get applyNow => 'Apply Now';

  @override
  String get applied => 'Applied';

  @override
  String get shortlisted => 'Shortlisted';

  @override
  String get hired => 'Hired';

  @override
  String get noAppliedJobs => 'No Applied Jobs';

  @override
  String get noAppliedJobsSub =>
      'You haven\'t applied to any jobs yet.\nBrowse jobs and apply to the ones you\'re interested in.';

  @override
  String get browseJobs => 'Browse Jobs';

  @override
  String appliedOn(String date) {
    return 'Applied On';
  }

  @override
  String viewingApplication(String id) {
    return 'Viewing application: $id';
  }

  @override
  String get appliedSuccessTitle => 'Successfully Applied!';

  @override
  String get appliedSuccessMsg =>
      'Your application for this campus drive has been submitted successfully. Good luck!';

  @override
  String get jobApplicationTitle => 'Job Application';

  @override
  String get coverLetterOptional => 'Cover Letter (Optional)';

  @override
  String get coverLetterHint =>
      'Introduce yourself, highlight your strengths, and explain how you can add value.';

  @override
  String get directApply => 'Direct apply';

  @override
  String get submitAndApply => 'Submit and apply';

  @override
  String get invalidJobInfo =>
      'Invalid job information. Please try again later.';

  @override
  String get profileErrorLogAgain =>
      'Could not determine student profile. Please log in again.';

  @override
  String get submitFailedTryAgain =>
      'Failed to submit application. Please try again.';

  @override
  String get driveDetails => 'Drive Details';

  @override
  String get organizer => 'Organizer';

  @override
  String get venue => 'Venue';

  @override
  String get searchHintCampus => 'Search companies, roles, location...';

  @override
  String companiesCountHeader(int count) {
    return 'Companies ($count)';
  }

  @override
  String get noCompanies => 'No Companies';

  @override
  String get noResultsFound => 'No Results Found';

  @override
  String get noCompaniesSub =>
      'No companies have been added to this drive yet.';

  @override
  String get adjustSearch => 'Try adjusting your search.';

  @override
  String applyNowCount(int current, int total) {
    return 'Apply Now ($current/$total)';
  }

  @override
  String applyNowSelected(int count) {
    return 'Apply Now ($count selected)';
  }

  @override
  String appLimitReached(int max) {
    return 'Application Limit Reached ($max Max)';
  }

  @override
  String get driveClosed => 'This drive is closed';

  @override
  String get invalidDriveLink => 'Invalid campus drive link';

  @override
  String appliedAtPref(String pref) {
    return 'Applied at $pref Preference';
  }

  @override
  String selectedAsPref(String pref) {
    return 'Selected as $pref Preference';
  }

  @override
  String addAsPref(String pref) {
    return 'Add as $pref Preference';
  }

  @override
  String get addPreference => 'Add Preference';

  @override
  String ordinalFirst(Object number) {
    return '${number}st';
  }

  @override
  String ordinalSecond(Object number) {
    return '${number}nd';
  }

  @override
  String ordinalThird(Object number) {
    return '${number}rd';
  }

  @override
  String ordinalOther(Object number) {
    return '${number}th';
  }

  @override
  String get menu => 'Menu';

  @override
  String get loadingProfile => 'Loading profile...';

  @override
  String get userNameLabel => 'User Name';

  @override
  String get trackApplication => 'Track Application';

  @override
  String get faqs => 'FAQs';

  @override
  String get aboutUs => 'About';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get feedback => 'Feedback';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirm => 'Are you sure you want to logout?';

  @override
  String get loggingOut => 'Logging out';

  @override
  String get jobDetails => 'Job Details';

  @override
  String get aboutTab => 'About';

  @override
  String get companyTab => 'Company';

  @override
  String get aboutRole => 'About the role';

  @override
  String get jobInformation => 'Job Information';

  @override
  String get keyRequirements => 'Key Requirements';

  @override
  String get jobNameLabel => 'Job Name';

  @override
  String get expRequired => 'Experience Required';

  @override
  String get shareLabel => 'Share';

  @override
  String get notSpecified => 'Not specified';

  @override
  String get alreadyApplied => 'Already Applied';

  @override
  String get viewApplication => 'View Application';

  @override
  String get noOfVacancies => 'Number of Vacancies';

  @override
  String get appDeadline => 'Application Deadline';

  @override
  String get totalViews => 'Total Views';

  @override
  String get aboutCompany => 'About Company';

  @override
  String get companyInfo => 'Company Information';

  @override
  String get headquarters => 'Headquarters';

  @override
  String get industry => 'Industry';

  @override
  String get founded => 'Founded';

  @override
  String get sizeLabel => 'Size';

  @override
  String get revenue => 'Revenue';

  @override
  String get noCompanyInfo => 'No company information available';

  @override
  String get detailsProvidedInInterview =>
      'Details will be provided during the interview process.';

  @override
  String get continueToApply => 'Continue to apply';

  @override
  String get trackAppBtn => 'Track Application';

  @override
  String get applicationSubmittedTitle => 'Application Submitted!';

  @override
  String applicationSubmittedMessage(String company, String job) {
    return 'Your application has been successfully sent to $company for the $job position.';
  }

  @override
  String get takeTestBtn => 'Take Test';

  @override
  String get skillTestNotAvailable =>
      'The skill test is not available or required. Once available, it will appear in your application tracking details.';

  @override
  String get skillTestReady => 'Skill Test Ready';

  @override
  String get skillTestCreated => 'Skill Test Created';

  @override
  String get hiredJobDetails => 'Hired Job Details';

  @override
  String get applicationDetail => 'Application Detail';

  @override
  String get failedToLoadAppDetail => 'Failed to load application detail.';

  @override
  String get applicationInformation => 'Application Information';

  @override
  String get appStatusLabel => 'Application Status';

  @override
  String get coverLetterLabel => 'Your Cover Letter';

  @override
  String get skillTestLabel => 'Skill Test';

  @override
  String get takeSkillTest => 'Take Skill Test';

  @override
  String completedOn(String date) {
    return 'Completed on $date';
  }

  @override
  String get notStarted => 'Not started';

  @override
  String get skillsRequired => 'Skills Required';

  @override
  String get createAccountTitle => 'Create your account';

  @override
  String get createAccountSubtitle => 'Create your Jobsahi account';

  @override
  String get orSignUpWith => 'Or Sign up with';

  @override
  String get fullNameLabel => 'Full Name*';

  @override
  String get fullNameHint => 'Full Name';

  @override
  String get fullNameRequired => 'Full name is required';

  @override
  String get fullNameTwoWords =>
      'Please enter your full name with at least 2 words';

  @override
  String get fullNameLetters => 'Each word must be at least 3 letters long';

  @override
  String get phoneDigits => 'Phone number must be exactly 10 digits';

  @override
  String get phoneNumbersOnly => 'Phone number must contain only numbers';

  @override
  String get passwordComplexity =>
      'Password must include uppercase, lowercase, number, and special character';

  @override
  String get confirmPasswordLabel => 'Confirm Password*';

  @override
  String get confirmPasswordHint => 'Confirm Password';

  @override
  String get acceptTerms => 'I agree to the terms, privacy policy, and fees';

  @override
  String get signUpBtn => 'Sign Up';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get signInLink => 'Sign In';

  @override
  String get pleaseAcceptTerms =>
      'Please agree to the terms, privacy policy, and fees';

  @override
  String get emailAlreadyExists =>
      'Email already exists. Please use a different email or try signing in.';

  @override
  String get phoneAlreadyExists =>
      'Phone number already exists. Please use a different phone number or try signing in.';

  @override
  String get introduceYourself => 'Introduce yourself';

  @override
  String get yourName => 'Your Name';

  @override
  String get bioOptional => 'Bio (Optional)';

  @override
  String get edu10th => '10th';

  @override
  String get edu12th => '12th';

  @override
  String get eduGraduate => 'Graduate';

  @override
  String enterEduDetails(String edu) {
    return 'Enter $edu details';
  }

  @override
  String get expFresher => 'Fresher';

  @override
  String get expExperienced => 'Experienced';

  @override
  String get companyName => 'Company Name';

  @override
  String get tellUsAboutYourself => 'Tell us about yourself';

  @override
  String get nextBtn => 'Next';

  @override
  String get forgotPasswordDesc => 'Enter your email to reset your password';

  @override
  String get sendResetCode => 'Send Reset Code';

  @override
  String get rememberPassword => 'Remember your password? ';

  @override
  String get enterNewPassword => 'Enter New Password';

  @override
  String get newPasswordMustBeDifferent =>
      'Your new password must be different from previous used passwords';

  @override
  String get newPasswordLabel => 'New Password*';

  @override
  String get newPasswordHint => 'New Password';

  @override
  String get confirmNewPasswordLabel => 'Confirm New Password*';

  @override
  String get reEnterPasswordHint => 'Re-enter password';

  @override
  String get passwordRequirementsTitle => 'Password Requirements';

  @override
  String get pwdReq1 => 'At least 6 characters long';

  @override
  String get pwdReq2 => 'Include uppercase and lowercase letters';

  @override
  String get pwdReq3 => 'Include numbers and special characters';

  @override
  String get pwdReq4 => 'Avoid common passwords';

  @override
  String get loginBtn => 'Login';

  @override
  String get enterVerificationCode => 'Enter Verification Code';

  @override
  String get otpSentToMobile => 'We have sent a 4-digit OTP to your mobile';

  @override
  String get otpSentToEmail =>
      'We have sent a 4-digit verification code to your email';

  @override
  String get verifyCode => 'Verify Code';

  @override
  String get didntGetCode => 'Didn’t get the verification code? ';

  @override
  String get resendBtn => 'Resend';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get choosePreferredLanguage => 'Choose your preferred language';

  @override
  String get hindiLabel => 'Hindi';

  @override
  String get autoDetect => 'Auto-detect';

  @override
  String get defaultLabel => 'Default';

  @override
  String get otpVerified => 'OTP verified successfully';

  @override
  String get otpSent => 'OTP sent successfully';

  @override
  String get enterValid4DigitCode => 'Please enter a valid 4-digit code';

  @override
  String get phoneNotFoundErr =>
      'Phone number not found. Please go back and check.';

  @override
  String get loginSuccessful => 'Login Successful!';

  @override
  String get loginSuccessDesc =>
      'Welcome back! You have successfully logged in. Let\'s continue your job search journey.';

  @override
  String get continueToApp => 'Continue';

  @override
  String get otpSentSuccess => 'OTP sent successfully';

  @override
  String get mobileNumberLabel => 'Phone Number';

  @override
  String get mobileNumberHint => 'Mobile Number';

  @override
  String get enterMobileNumberErr => 'Please enter mobile number';

  @override
  String get mobileNumber10DigitsErr => 'Mobile number must be 10 digits';

  @override
  String get sendOtpBtn => 'Send OTP';

  @override
  String get enterEmailAddressErr => 'Please enter email address';

  @override
  String get enterValidEmailAddressErr => 'Please enter a valid email address';

  @override
  String get enterPasswordErr => 'Please enter password';

  @override
  String get password6CharsErr => 'Password must be at least 6 characters';

  @override
  String get userIdNotFound => 'User ID not found. Please try again.';

  @override
  String get phoneNotAvailable =>
      'Phone number not available for resending OTP';

  @override
  String get emailNotAvailable => 'Email not available for resending OTP';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get changeYourPassword => 'Change your password';

  @override
  String get changePasswordDesc =>
      'Keep your password safe and change it regularly';

  @override
  String get currentPasswordLabel => 'Current Password*';

  @override
  String get currentPasswordHint => 'Current Password';

  @override
  String get currentPasswordRequired => 'Current password is required';

  @override
  String get newPasswordRequired => 'New password is required';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get pleaseConfirmPassword => 'Please confirm your password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get changePasswordBtn => 'Change Password';

  @override
  String get successTitle => 'Success';

  @override
  String get passwordChangedSuccess =>
      'Your password has been changed successfully!';

  @override
  String get okBtn => 'OK';

  @override
  String get errorTitle => 'Error';

  @override
  String get failedToChangePassword => 'Failed to change password';

  @override
  String failedToChangePasswordErr(String error) {
    return 'Failed to change password: $error';
  }

  @override
  String get onboardingTitle1 => 'Your Skills Deserve the Right Opportunity';

  @override
  String get onboardingSub1 =>
      'Bridge the gap between your talent and the right job';

  @override
  String get onboardingTitle2 => 'Built for Graduates, Backed by Industry';

  @override
  String get onboardingSub2 => 'Start your career with ease';

  @override
  String get onboardingTitle3 => 'Smarter Job Matching. Better Results.';

  @override
  String get onboardingSub3 =>
      'No need to search repeatedly, jobs will find you automatically';

  @override
  String get skipBtn => 'SKIP';

  @override
  String get letsGetStartedBtn => 'Let\'s Get Started';

  @override
  String get onboardingTagCivil => '#Civil';

  @override
  String get onboardingTagDieselMech => '#Diesel Mechanic';

  @override
  String get onboardingTagMechanical => '#Mechanical';

  @override
  String get onboardingTagElectrician => '#Electrician';

  @override
  String get onboardingTagFitter => '#Fitter';

  @override
  String get onboardingTagElectrical => '#Electrical';

  @override
  String get onboardingTagMining => '#Mining';

  @override
  String get onboardingTagCopa => '#COPA';

  @override
  String get interviewDetails => 'Interview Details';

  @override
  String get retryBtn => 'Retry';

  @override
  String failedToParseInterviewDetails(String error) {
    return 'Failed to parse interview details: $error';
  }

  @override
  String get interviewInformation => 'Interview Information';

  @override
  String get dateAndTime => 'Date & Time';

  @override
  String get modeLabel => 'Mode';

  @override
  String get onlineInterview => 'Online Interview';

  @override
  String get onsiteInterview => 'On-site Interview';

  @override
  String get locationLabel2 => 'Location';

  @override
  String get interviewInfoInfo => 'Interview Info';

  @override
  String get jobInformation2 => 'Job Information';

  @override
  String get jobType2 => 'Job Type';

  @override
  String get salaryLabel2 => 'Salary';

  @override
  String get experienceReq => 'Experience';

  @override
  String get skillsRequired2 => 'Skills Required';

  @override
  String get vacanciesLabel2 => 'Vacancies';

  @override
  String get companyInformation2 => 'Company Information';

  @override
  String get companyName2 => 'Company Name';

  @override
  String get addressLabel2 => 'Address';

  @override
  String get interviewPanel => 'Interview Panel';

  @override
  String get applicationInfo2 => 'Application Information';

  @override
  String get applicationStatus2 => 'Application Status';

  @override
  String get appliedOn2 => 'Applied On';

  @override
  String get yourCoverLetter => 'Your Cover Letter';

  @override
  String get platformLabel => 'Platform';

  @override
  String get joinMeetingBtn => 'Join Meeting';

  @override
  String couldNotOpenUrl(String url) {
    return 'Could not open: $url';
  }

  @override
  String errorOpeningLink(String error) {
    return 'Error opening link: $error';
  }

  @override
  String get courseDetailsTitle => 'Course Details';

  @override
  String get shareBtn => 'Share';

  @override
  String courseId(String id) {
    return 'Course ID: $id';
  }

  @override
  String get instituteTab => 'Institute';

  @override
  String get aboutTheCourse => 'About the course';

  @override
  String get noDescAvailable => 'No description available.';

  @override
  String get courseInformation => 'Course Information';

  @override
  String get courseName => 'Course Name';

  @override
  String get feeLabel => 'Fee';

  @override
  String get feeNotSpecified => 'Fee not specified';

  @override
  String get durationLabel => 'Duration';

  @override
  String get durationNotSpecified => 'Duration not specified';

  @override
  String get modeNotSpecified => 'Mode not specified';

  @override
  String get categoryLabel => 'Category';

  @override
  String get categoryNotSpecified => 'Category not specified';

  @override
  String get instructorLabel => 'Instructor';

  @override
  String get batchLimitLabel => 'Batch Limit';

  @override
  String get certificationLabel => 'Certification';

  @override
  String get certProvided => 'Certificate provided';

  @override
  String get skillsCovered => 'Skills Covered';

  @override
  String get noSkillsInfo => 'No skills information available.';

  @override
  String get instituteInformation => 'Institute Information';

  @override
  String get instituteNameLabel => 'Institute Name';

  @override
  String get instituteIdLabel => 'Institute ID';

  @override
  String get enrollNow => 'Enroll Now';

  @override
  String get enrollmentComingSoon => 'Enrollment functionality coming soon';

  @override
  String get unableToShareCourse =>
      'Unable to share course. Course ID not found.';

  @override
  String failedToShareCourse(String error) {
    return 'Failed to share course: $error';
  }

  @override
  String get poweredBy => 'Powered by';

  @override
  String get satpudaGroup => 'Satpuda Group of Education';

  @override
  String get skillsTestInfo => 'Skills Test Info';

  @override
  String byProvider(String provider) {
    return 'By $provider';
  }

  @override
  String mins(int count) {
    return '$count Mins';
  }

  @override
  String mcqs(int count) {
    return '$count MCQs';
  }

  @override
  String get instructionsLabel => 'Instructions';

  @override
  String get goodLuckTest => 'Good luck for test';

  @override
  String get startTest => 'Start Test';

  @override
  String get startTestConfirmTitle => 'Start Test?';

  @override
  String get startTestConfirmDesc =>
      'Are you sure you want to start the test? You won\'t be able to leave once started.';

  @override
  String get instruction1 => 'Each test has a fixed time limit.';

  @override
  String get instruction2 =>
      'Ensure a stable internet connection before starting.';

  @override
  String get instruction3 =>
      'You cannot leave the test after clicking \'Attempt Test\'.';

  @override
  String get instruction4 =>
      'Read all questions carefully and answer thoughtfully.';

  @override
  String get instruction5 =>
      'Results will be available shortly after the test ends.';

  @override
  String get timeIsUp => 'Time is up! Test submitted automatically.';

  @override
  String answerAllQuestions(int count) {
    return 'Please answer all questions before submitting. $count remaining.';
  }

  @override
  String get skillsTestFaqHeader => 'Skills Test FAQ';

  @override
  String get noQuestionsAvailable =>
      'No questions available for this skill test yet.';

  @override
  String get answeredStatus => 'Answered';

  @override
  String get submitTest => 'Submit Test';

  @override
  String remainingQuestions(int count) {
    return 'Answer All Questions ($count remaining)';
  }

  @override
  String get progressLabel => 'Progress';

  @override
  String get testResults => 'Test Results';

  @override
  String get scoreLabel => 'Score';

  @override
  String get timeSpentLabel => 'Time Spent';

  @override
  String get questionsAnswered => 'Questions Answered';

  @override
  String get questionsRequired => 'Attempted Questions';

  @override
  String get correctLabel => 'Correct Answers';

  @override
  String get incorrectLabel => 'Incorrect Answers';

  @override
  String get unanswered => 'Unanswered';

  @override
  String get applicationDetails => 'Application Details';

  @override
  String get noShortlistedJobs => 'No Shortlisted Jobs';

  @override
  String get noShortlistedJobsSub =>
      'You haven\'t been shortlisted for any jobs yet.\nBrowse jobs and apply to the ones you\'re interested in.';

  @override
  String get noHiredJobs => 'No Hired Jobs';

  @override
  String get noHiredJobsSub =>
      'You haven\'t been hired for any jobs yet.\nKeep applying and improving your profile!';

  @override
  String get profileImage => 'Profile Image';

  @override
  String get fileSizeError => 'File size should be less than 5MB';

  @override
  String get changeProfileImage => 'Change Profile Image';

  @override
  String get addProfileImage => 'Add Profile Image';

  @override
  String get delete => 'Delete';

  @override
  String get fullName => 'Full Name *';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get emailLabelShort => 'Email *';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get phoneLabelShort => 'Phone *';

  @override
  String get phoneRequired => 'Phone is required';

  @override
  String get phoneDigitsOnly => 'Phone number must contain only digits';

  @override
  String get phoneLengthError => 'Phone number must be exactly 10 digits';

  @override
  String get cityAndState => 'City and State';

  @override
  String get gettingLocation => 'Getting location...';

  @override
  String get locationUpdateSuccess => 'Location updated successfully';

  @override
  String get locationFetchError => 'Failed to get location';

  @override
  String get gpsDisabled => 'GPS is disabled. Please enable it.';

  @override
  String get save => 'Save';

  @override
  String get generalInfo => 'General Information';

  @override
  String get skillsExpertise => 'Skills & Expertise';

  @override
  String get workExperienceLabel => 'Work Experience';

  @override
  String get socials => 'Socials';

  @override
  String get resumeLabel => 'Resume';

  @override
  String get noInformationAdded => 'No Information Added';

  @override
  String get addGeneralInfoSubtitle =>
      'Add your general information to complete your profile';

  @override
  String get gender => 'Gender';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get aadharNumber => 'Aadhar Number';

  @override
  String get noSkillsSubtitle => 'Add your skills to showcase your expertise';

  @override
  String get noExperienceAdded => 'No Experience Added';

  @override
  String get addExperienceSubtitle =>
      'Add your work experience to build your profile';

  @override
  String get noEducationAdded => 'No Education Added';

  @override
  String get addEducationSubtitle => 'Add your educational background';

  @override
  String get noResumeUploaded => 'No Resume Uploaded';

  @override
  String get addResumeSubtitle => 'Upload your resume to apply for jobs';

  @override
  String get noCertificatesAdded => 'No Certificates Added';

  @override
  String get addCertificatesSubtitle => 'Showcase your certifications';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get other => 'Other';

  @override
  String get qualification => 'Qualification';

  @override
  String get institute => 'Institute';

  @override
  String get startYear => 'Start Year';

  @override
  String get endYear => 'End Year';

  @override
  String get resumeBuilderTitle => 'Resume Builder';

  @override
  String get resumeBuilderSubtitle => 'Select fields to include in your PDF';

  @override
  String get rbProfileImage => 'Profile Image';

  @override
  String get rbGeneralInfo => 'General Information';

  @override
  String get rbBio => 'About Me / Bio';

  @override
  String get rbEducation => 'Education';

  @override
  String get rbExperience => 'Work Experience';

  @override
  String get rbSkills => 'Skills';

  @override
  String get rbLanguages => 'Languages';

  @override
  String get rbSocialLinks => 'Social Links';

  @override
  String get rbGenerating => 'Generating...';

  @override
  String get rbDownloadCustom => 'Download Custom Resume';

  @override
  String get rbDownloadAll => 'Download Resume with All Info';

  @override
  String get rbSyncing => 'Syncing...';

  @override
  String get rbSyncWithProfile => 'Sync Resume with Profile';

  @override
  String get rbSyncDescription =>
      'Directly upload your generated resume to your Jobsahi profile for faster job applications.';

  @override
  String get rbSuccess => 'Resume generated successfully!';

  @override
  String rbError(String error) {
    return 'Error generating Resume: $error';
  }

  @override
  String get rbSyncSuccess =>
      'Resume synced successfully to your Jobsahi profile!';

  @override
  String rbSyncError(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get pdfContact => 'CONTACT';

  @override
  String get pdfPersonal => 'PERSONAL';

  @override
  String get pdfLanguages => 'LANGUAGES';

  @override
  String get pdfSocials => 'SOCIAL LINKS';

  @override
  String get pdfAboutMe => 'ABOUT ME';

  @override
  String get pdfEducation => 'EDUCATION';

  @override
  String get pdfExperience => 'WORK EXPERIENCE';

  @override
  String get pdfSkills => 'SKILLS';

  @override
  String get pdfPresent => 'Present';

  @override
  String get pdfScoreLabel => 'Score/CGPA';

  @override
  String get pdfCreditLabel => 'Generated by Jobsahi (Satpuda Group)';

  @override
  String get resumeUrlNotAvailable => 'Resume URL not available';

  @override
  String get documentUrlNotAvailable => 'Document URL not available';

  @override
  String get profileCompletion => 'Profile Completion';

  @override
  String get completionMsgEx => 'Excellent! Your profile is almost complete';

  @override
  String get completionMsgHalf => 'You\'re halfway there!';

  @override
  String get completionMsgStarted => 'Getting started! Add more details';

  @override
  String get completionMsgNotice => 'Complete your profile to get noticed';

  @override
  String get completionBreakdown => 'Completion Breakdown';

  @override
  String get upload => 'Upload';

  @override
  String get noFileSelected => 'No file selected';

  @override
  String get profileBuilderStep1Title => 'Basic Information';

  @override
  String get profileBuilderStep1Sub => 'Tell us about yourself';

  @override
  String get profileBuilderNameLabel => 'Full Name';

  @override
  String get profileBuilderNameHint => 'Enter your full name';

  @override
  String get profileBuilderMobileLabel => 'Mobile Number';

  @override
  String get profileBuilderMobileHint => 'Enter your mobile number';

  @override
  String get profileBuilderAddSkill => 'Add a skill (e.g. Welding)';

  @override
  String get profileBuilderEducationTitle => 'Education';

  @override
  String get profileBuilderStep2Title => 'Job Role';

  @override
  String get profileBuilderStep2Sub => 'What kind of job are you looking for?';

  @override
  String get profileBuilderExperienceTitle => 'Experience Level';

  @override
  String get profileBuilderSelectRole => 'Select Role';

  @override
  String get profileBuilderFresher => 'Fresher';

  @override
  String get profileBuilderExperienced => 'Experienced';

  @override
  String get profileBuilderStep3Title => 'Location Access';

  @override
  String get profileBuilderStep3Sub =>
      'Location access is required for finding jobs near you';

  @override
  String get profileBuilderLocationGranted => 'Location Access Granted';

  @override
  String get profileBuilderLocationUpdate =>
      'You can update your current location';

  @override
  String get profileBuilderLocationAccessDesc =>
      'Your location helps us find the best jobs near you. This information is kept private.';

  @override
  String get profileBuilderAllowLocation => 'Allow Location Access';

  @override
  String get profileBuilderUpdateLocation => 'Update Location';

  @override
  String get profileBuilderSkipAndNext => 'Skip and Next';

  @override
  String get profileBuilderStep4Title => 'Preferred Location';

  @override
  String get profileBuilderStep4Sub => 'Select where you want to work';

  @override
  String get profileBuilderUseCurrentLocation => 'Use current location';

  @override
  String get profileBuilderDetectingLocation => 'Detecting your location...';

  @override
  String profileBuilderDetectedLocation(String location) {
    return 'Detected: $location';
  }

  @override
  String get profileBuilderPreferredCity => 'Preferred City';

  @override
  String get profileBuilderPreferredArea => 'Preferred Area';

  @override
  String get profileBuilderCompleteTitle => 'Congratulations!';

  @override
  String get profileBuilderCompleteSub =>
      'Your profile is complete. Now find your dream job quickly.';

  @override
  String get profileBuilderStartJobSearch => 'Start Job Search';

  @override
  String get profileBuilderFinish => 'FINISH';

  @override
  String get profileBuilderSubmitting => 'Submitting...';

  @override
  String get tradeMechanical => 'Mechanical';

  @override
  String get tradeElectrical => 'Electrical';

  @override
  String get tradeCivil => 'Civil Trades';

  @override
  String get tradeWelder => 'Welder';

  @override
  String get tradeMachineOperator => 'Machine Operator';

  @override
  String get tradeElectrician => 'Electrician';

  @override
  String get eduITI => 'ITI';

  @override
  String get eduDiploma => 'Diploma';

  @override
  String get eduPolytechnic => 'Polytechnic';

  @override
  String get cgpa => 'CGPA/Percentage';

  @override
  String get jobTitle => 'Job Title';

  @override
  String get company => 'Company';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get description => 'Description';

  @override
  String get currentlyWorking => 'Currently Working';

  @override
  String get isPursuing => 'Currently Pursuing';

  @override
  String get addLanguage => 'Add Language';

  @override
  String get selectDate => 'Select date';

  @override
  String get languages => 'Languages';

  @override
  String get aadharLengthError => 'Aadhar number must be 12 digits';

  @override
  String get aadharDigitsOnly => 'Aadhar number must contain only digits';

  @override
  String get add => 'Add';

  @override
  String get fillExperienceError =>
      'Please fill company, position, and start date for each experience.';

  @override
  String get fillEducationError => 'Qualification and institute are required.';

  @override
  String get fileSizeError10MB => 'File size should be less than 10MB';

  @override
  String get uploadResume => 'Upload Resume';

  @override
  String get updateResume => 'Update Resume';

  @override
  String get noImageSelected => 'No image selected';

  @override
  String get uploadImage => 'Upload Image';

  @override
  String get close => 'Close';

  @override
  String get unsavedChanges => 'Unsaved Changes';

  @override
  String get discard => 'Discard';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get addExperience => 'Add Experience';

  @override
  String get currentlyPursuing => 'Currently Pursuing';

  @override
  String get year1 => '1st Year';

  @override
  String get year2 => '2nd Year';

  @override
  String get year3 => '3rd Year';

  @override
  String get year4 => '4th Year';

  @override
  String get addEducation => 'Add Education';

  @override
  String get uploadCertificate => 'Upload Certificate';

  @override
  String get addSocialLink => 'Add Social Link';

  @override
  String get preview => 'Preview';

  @override
  String get download => 'Download';

  @override
  String get failedToLoadImage => 'Failed to load image';

  @override
  String get unsavedChangesMsg =>
      'You have unsaved changes. What would you like to do?';

  @override
  String get allCourses => 'All Courses';

  @override
  String get savedCourses => 'Saved Courses';

  @override
  String get noCoursesFound => 'No courses found';

  @override
  String get noSavedCoursesFound => 'No saved courses found';

  @override
  String selectFilter(String filter) {
    return 'Select $filter';
  }

  @override
  String get courseView => 'Course View';

  @override
  String get levelsLabel => 'Levels';

  @override
  String get browseCourses => 'Browse Courses';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get saved => 'Saved';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get aboutJobsahi => 'About JOBSAHI';

  @override
  String get ourMission => 'Our Mission';

  @override
  String get companyInformation => 'Company Information';

  @override
  String get headquarter => 'Headquarter';

  @override
  String get specialization => 'Specialization';

  @override
  String get weAreHereToHelp => 'We’re here to help';

  @override
  String get contactInformation => 'Contact Information';

  @override
  String get website => 'Website';

  @override
  String get visitWebsite => 'Visit Website';

  @override
  String get quickLinks => 'Quick Links';

  @override
  String get openWhatsapp => 'Open WhatsApp';

  @override
  String get visitFacebook => 'Visit Facebook Page';

  @override
  String get visitInstagram => 'Visit Instagram Profile';

  @override
  String get visitYoutube => 'Visit Youtube Channel';

  @override
  String get tellUsImprove => 'Tell us what you like and how we can improve';

  @override
  String get sendFeedback => 'Send Feedback';

  @override
  String get subject => 'Subject';

  @override
  String get hintFeedback => 'Enter your feedback here...';

  @override
  String get submitFeedback => 'Submit Feedback';

  @override
  String minCharsRequired(int count) {
    return 'Minimum $count characters required';
  }

  @override
  String charsCount(int count, int total) {
    return 'Chars: $count/$total';
  }

  @override
  String get termsConditions => 'Terms & Conditions';

  @override
  String get consent => 'Consent';

  @override
  String get infoWeCollect => 'Information We Collect';

  @override
  String get locationInfo => 'Location Information (optional)';

  @override
  String get weDoNotCollect => 'We do NOT collect';

  @override
  String get howWeUseInfo => 'How We Use Your Information';

  @override
  String get infoSharing => 'Information Sharing';

  @override
  String get dataRetention => 'Data Retention';

  @override
  String get dataControlDeletion => 'Data Control and Deletion';

  @override
  String get childrensPrivacy => 'Children\'s Privacy';

  @override
  String get changesToPolicy => 'Changes to Policy';

  @override
  String get acceptanceOfTerms => 'Acceptance of Terms';

  @override
  String get descriptionOfServices => 'Description of Services';

  @override
  String get userAccounts => 'User Accounts';

  @override
  String get userContent => 'User Content';

  @override
  String get jobApplications => 'Job Applications';

  @override
  String get limitationOfLiability => 'Limitation of Liability';

  @override
  String get termination => 'Termination';

  @override
  String get governingLaw => 'Governing Law';

  @override
  String get changesToTerms => 'Changes to Terms';

  @override
  String get dataDeletion => 'Data Deletion';

  @override
  String get consentContent =>
      'By using JobSahi, you agree to this Privacy Policy.';

  @override
  String get infoWeCollectContent =>
      '2.1 Information provided directly by the user: Name, Email address, Mobile number, City/State, Educational qualifications, Work experience, Skills, Job preferences, Resume/CV, Profile image, Achievement certificates.';

  @override
  String get locationInfoContent =>
      '2.2 JobSahi may access your location only in the following condition: when you give permission for location access, to detect current location using GPS, only if you don\'t want to manually enter your address/location.';

  @override
  String get weDoNotCollectContent =>
      '2.3 We do NOT collect: IP tracking data, device identification for tracking, browser history, app usage analytics logs, pages viewed history.';

  @override
  String get howWeUseInfoContent =>
      '3. To create and manage your account, to help you apply for jobs, to show nearby or relevant jobs, to share your profile with recruiters when you apply.';

  @override
  String get infoSharingContent =>
      '4. Recruiters when you apply for jobs, authorities when required by law. We do not sell your personal data.';

  @override
  String get dataRetentionContent =>
      '5. Your information is stored as long as your account is active or until you request deletion.';

  @override
  String get dataControlDeletionContent =>
      '6. You can manage your data in your account. To permanently delete your account and all data: Email: Info@jobsahi.com, Phone: 6262604110.';

  @override
  String get childrensPrivacyContent =>
      'JobSahi is not intended for users under 16 years of age.';

  @override
  String get changesToPolicyContent =>
      'This policy may be updated from time to time.';

  @override
  String get contact => 'Contact';

  @override
  String get contactContent =>
      'For any questions, contact us: Email: Info@jobsahi.com, Phone: 6262604110';

  @override
  String get acceptanceOfTermsContent =>
      'By accessing or using JobSahi, you agree to be bound by these Terms and Conditions.';

  @override
  String get descriptionOfServicesContent =>
      'JobSahi provides a job portal platform including: job search and applications, resume upload and profile creation, and core recruiter communication.';

  @override
  String get userAccountsContent =>
      'You must provide accurate details, minimum age must be 16 years. You are responsible for your account activity and confidentiality.';

  @override
  String get locationPermissionContent =>
      'Location is used only when you allow GPS access, it is used only to detect current location for jobs near you.';

  @override
  String get userContentContent =>
      'Resume/CV, profile image, achievement certificates, education and experience information. You retain ownership of uploaded content.';

  @override
  String get jobApplicationsContent =>
      'JobSahi does not guarantee employment. Recruiters are responsible for hiring decisions.';

  @override
  String get privacyTermsContent =>
      'Your information is handled according to our Privacy Policy.';

  @override
  String get dataDeletionTermsContent =>
      'You may delete data from your profile or request full account deletion. Email: Info@jobsahi.com, Phone: 6262604110';

  @override
  String get limitationOfLiabilityContent =>
      'The platform is provided \'as is\' without warranties.';

  @override
  String get terminationContent =>
      'Your account may be terminated for policy violations or misuse.';

  @override
  String get governingLawContent =>
      'These Terms are governed by the laws of India.';

  @override
  String get changesToTermsContent => 'Terms may be updated from time to time.';

  @override
  String get optionAll => 'All';

  @override
  String get optionFullTime => 'Full-Time';

  @override
  String get optionPartTime => 'Part-Time';

  @override
  String get optionInternship => 'Internship';

  @override
  String get optionRemote => 'Remote';

  @override
  String get optionOnSite => 'On-site';

  @override
  String get salaryRange1 => '₹0 - ₹10K';

  @override
  String get salaryRange2 => '₹10K - ₹15K';

  @override
  String get salaryRange3 => '₹15K - ₹20K';

  @override
  String get salaryRange4 => '₹20K - ₹30K';

  @override
  String get salaryRange5 => 'Above ₹30K';

  @override
  String get catElectrical => 'Electrical';

  @override
  String get catMechanical => 'Mechanical';

  @override
  String get catWelding => 'Welding';

  @override
  String get catMachining => 'Machining';

  @override
  String get catTurning => 'Turning';

  @override
  String get catWoodwork => 'Woodwork';

  @override
  String get catPlumbing => 'Plumbing';

  @override
  String get catDrafting => 'Drafting';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get dur1Month => '1 Month';

  @override
  String get dur2Months => '2 Months';

  @override
  String get dur3Months => '3 Months';

  @override
  String get dur4Months => '4 Months';

  @override
  String get dur5Months => '5 Months';

  @override
  String get dur6Months => '6 Months';

  @override
  String get dur8Months => '8 Months';

  @override
  String get dur10Months => '10 Months';

  @override
  String get dur12Months => '12 Months';

  @override
  String selectOption(String label) {
    return 'Select $label';
  }

  @override
  String get cityPune => 'Pune';

  @override
  String get cityNagpur => 'Nagpur';

  @override
  String get cityMumbai => 'Mumbai';

  @override
  String get cityDelhi => 'Delhi';

  @override
  String get cityNoida => 'Noida';

  @override
  String get cityGurgaon => 'Gurgaon';

  @override
  String get cityBengaluru => 'Bengaluru';

  @override
  String get cityHyderabad => 'Hyderabad';

  @override
  String get cityChennai => 'Chennai';

  @override
  String get cityKolkata => 'Kolkata';

  @override
  String get cityAhmedabad => 'Ahmedabad';

  @override
  String get citySurat => 'Surat';

  @override
  String get cityIndore => 'Indore';

  @override
  String get cityJaipur => 'Jaipur';

  @override
  String get editSkills => 'Edit Skills';

  @override
  String get editEducation => 'Edit Education';

  @override
  String get editWorkExperience => 'Edit Work Experience';

  @override
  String get editGeneralInformation => 'Edit General Information';

  @override
  String get editSocialLinks => 'Edit Social Links';

  @override
  String get editProfileInfo => 'Edit Profile Info';

  @override
  String get editContactDetails => 'Edit Contact Details';

  @override
  String get editSection => 'Edit Section';

  @override
  String get noSkillsAddedYet =>
      'No skills added yet. Add your skills to improve your profile.';

  @override
  String get skillLabel => 'Skill';

  @override
  String get addSkill => 'Add Skill';

  @override
  String get skillAlreadyExists => 'Skill already exists.';

  @override
  String get companyAndPositionRequired => 'Company and position are required.';

  @override
  String get qualificationAndInstituteRequired =>
      'Qualification and institute are required.';

  @override
  String get startDateLabel => 'Start Date';

  @override
  String get endDateLabel => 'End Date';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get cgpaPercentageLabel => 'CGPA / Percentage';

  @override
  String get experienceLabel => 'Experience';

  @override
  String get deleteExperience => 'Delete experience';

  @override
  String get deleteEducation => 'Delete education';

  @override
  String get deleteSkill => 'Delete skill';

  @override
  String get educationLabel => 'Education';

  @override
  String get positionLabel => 'Position';

  @override
  String get companyLabel => 'Company';

  @override
  String get linkLabel => 'Link';

  @override
  String get titleLabel => 'Title';

  @override
  String get urlLabel => 'URL';

  @override
  String get titleHint => 'Title * (e.g., Portfolio, LinkedIn, GitHub)';

  @override
  String get certificates => 'Certificates';

  @override
  String get viewJobDetails => 'View Job Details';

  @override
  String get featuredByJobsahi => 'Featured by JobSahi';

  @override
  String get today => 'Today';

  @override
  String daysLeft(int days) {
    return '$days days left';
  }

  @override
  String get deadline => 'Deadline';

  @override
  String get remote => 'Remote';

  @override
  String get onSite => 'On-site';

  @override
  String get posted => 'Posted';

  @override
  String get experienceRequired => 'Experience';

  @override
  String get vacancies => 'Vacancies';

  @override
  String get status => 'Status';

  @override
  String get more => 'more';

  @override
  String get feed => 'Feed';

  @override
  String get feedLoading => 'Loading feed…';

  @override
  String get feedEmpty => 'No posts to show';

  @override
  String get feedDiscoverTitle => 'Discover';

  @override
  String get feedWatchNow => 'Watch';

  @override
  String get feedPopularVideos => 'Popular videos';

  @override
  String get feedLatest => 'Latest';

  @override
  String get feedEmptyTitle => 'No feed posts yet';

  @override
  String get feedEmptySubtitle =>
      'Pull to refresh or check back later for new updates.';

  @override
  String get feedCategoryAll => 'All';

  @override
  String get feedSearchHint => 'Search captions…';
}
