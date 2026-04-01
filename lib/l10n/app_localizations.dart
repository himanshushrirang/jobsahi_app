import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @skills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skills;

  /// No description provided for @experience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experience;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get education;

  /// No description provided for @aboutMe.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get aboutMe;

  /// No description provided for @noSkillsAdded.
  ///
  /// In en, this message translates to:
  /// **'No Skills Added'**
  String get noSkillsAdded;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @dobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dobLabel;

  /// No description provided for @passwordChange.
  ///
  /// In en, this message translates to:
  /// **'Password Change'**
  String get passwordChange;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @signInWith.
  ///
  /// In en, this message translates to:
  /// **'Sign in with'**
  String get signInWith;

  /// No description provided for @signInWelcome.
  ///
  /// In en, this message translates to:
  /// **'Log in to reach your dream job'**
  String get signInWelcome;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithLinkedIn.
  ///
  /// In en, this message translates to:
  /// **'Continue with LinkedIn'**
  String get continueWithLinkedIn;

  /// No description provided for @notAMember.
  ///
  /// In en, this message translates to:
  /// **'Not a member?'**
  String get notAMember;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailHint;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @orLoginWith.
  ///
  /// In en, this message translates to:
  /// **'Or Login with'**
  String get orLoginWith;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @allJobs.
  ///
  /// In en, this message translates to:
  /// **'All Jobs'**
  String get allJobs;

  /// No description provided for @savedJobs.
  ///
  /// In en, this message translates to:
  /// **'Saved Jobs'**
  String get savedJobs;

  /// No description provided for @noJobsFound.
  ///
  /// In en, this message translates to:
  /// **'No jobs found'**
  String get noJobsFound;

  /// No description provided for @adjustSearchFilters.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search or filters'**
  String get adjustSearchFilters;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @pageInfo.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String pageInfo(int current, int total);

  /// No description provided for @salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @jobType.
  ///
  /// In en, this message translates to:
  /// **'Job Type'**
  String get jobType;

  /// No description provided for @workMode.
  ///
  /// In en, this message translates to:
  /// **'Work Mode'**
  String get workMode;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @exitApp.
  ///
  /// In en, this message translates to:
  /// **'Exit App'**
  String get exitApp;

  /// No description provided for @exitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit Jobsahi?'**
  String get exitConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @searchJobs.
  ///
  /// In en, this message translates to:
  /// **'Search Jobs'**
  String get searchJobs;

  /// No description provided for @searchCourses.
  ///
  /// In en, this message translates to:
  /// **'Search Courses'**
  String get searchCourses;

  /// No description provided for @campusDrive.
  ///
  /// In en, this message translates to:
  /// **'Campus Drive'**
  String get campusDrive;

  /// No description provided for @jobStatus.
  ///
  /// In en, this message translates to:
  /// **'Job Status'**
  String get jobStatus;

  /// No description provided for @profileDetails.
  ///
  /// In en, this message translates to:
  /// **'Profile Details'**
  String get profileDetails;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @courses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get courses;

  /// No description provided for @tracker.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get tracker;

  /// No description provided for @resumeSyncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Resume synced successfully to your profile!'**
  String get resumeSyncSuccess;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String syncFailed(String error);

  /// No description provided for @profileImageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Profile image removed successfully!'**
  String get profileImageRemoved;

  /// No description provided for @profileImageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile image updated successfully!'**
  String get profileImageUpdated;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading {fileName}...'**
  String uploading(String fileName);

  /// No description provided for @locationNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Location not provided'**
  String get locationNotProvided;

  /// No description provided for @resumeBuilder.
  ///
  /// In en, this message translates to:
  /// **'Resume Builder'**
  String get resumeBuilder;

  /// No description provided for @resumeBuilderLockMsg.
  ///
  /// In en, this message translates to:
  /// **'Please fill {fields} to use Resume Builder'**
  String resumeBuilderLockMsg(String fields);

  /// No description provided for @downloadResume.
  ///
  /// In en, this message translates to:
  /// **'Download your Resume'**
  String get downloadResume;

  /// No description provided for @allDrives.
  ///
  /// In en, this message translates to:
  /// **'All Drives'**
  String get allDrives;

  /// No description provided for @myApplications.
  ///
  /// In en, this message translates to:
  /// **'My Applications'**
  String get myApplications;

  /// No description provided for @failedLoadCampus.
  ///
  /// In en, this message translates to:
  /// **'Failed to load campus drives. Please check your connection.'**
  String get failedLoadCampus;

  /// No description provided for @noCampusAvailable.
  ///
  /// In en, this message translates to:
  /// **'No Campus Drives Available'**
  String get noCampusAvailable;

  /// No description provided for @noCampusSub.
  ///
  /// In en, this message translates to:
  /// **'There are no campus drives available at the moment.'**
  String get noCampusSub;

  /// No description provided for @lastDate.
  ///
  /// In en, this message translates to:
  /// **'Last Date: {date}'**
  String lastDate(String date);

  /// No description provided for @lastDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Last Date'**
  String get lastDateLabel;

  /// No description provided for @companiesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Companies'**
  String companiesCount(Object count);

  /// No description provided for @applicantsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Applicants'**
  String applicantsCount(Object count);

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @applyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply Now'**
  String get applyNow;

  /// No description provided for @applied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get applied;

  /// No description provided for @shortlisted.
  ///
  /// In en, this message translates to:
  /// **'Shortlisted'**
  String get shortlisted;

  /// No description provided for @hired.
  ///
  /// In en, this message translates to:
  /// **'Hired'**
  String get hired;

  /// No description provided for @noAppliedJobs.
  ///
  /// In en, this message translates to:
  /// **'No Applied Jobs'**
  String get noAppliedJobs;

  /// No description provided for @noAppliedJobsSub.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t applied to any jobs yet.\nBrowse jobs and apply to the ones you\'re interested in.'**
  String get noAppliedJobsSub;

  /// No description provided for @browseJobs.
  ///
  /// In en, this message translates to:
  /// **'Browse Jobs'**
  String get browseJobs;

  /// No description provided for @appliedOn.
  ///
  /// In en, this message translates to:
  /// **'Applied On'**
  String appliedOn(String date);

  /// No description provided for @viewingApplication.
  ///
  /// In en, this message translates to:
  /// **'Viewing application: {id}'**
  String viewingApplication(String id);

  /// No description provided for @appliedSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Successfully Applied!'**
  String get appliedSuccessTitle;

  /// No description provided for @appliedSuccessMsg.
  ///
  /// In en, this message translates to:
  /// **'Your application for this campus drive has been submitted successfully. Good luck!'**
  String get appliedSuccessMsg;

  /// No description provided for @jobApplicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Job Application'**
  String get jobApplicationTitle;

  /// No description provided for @coverLetterOptional.
  ///
  /// In en, this message translates to:
  /// **'Cover Letter (Optional)'**
  String get coverLetterOptional;

  /// No description provided for @coverLetterHint.
  ///
  /// In en, this message translates to:
  /// **'Introduce yourself, highlight your strengths, and explain how you can add value.'**
  String get coverLetterHint;

  /// No description provided for @directApply.
  ///
  /// In en, this message translates to:
  /// **'Direct apply'**
  String get directApply;

  /// No description provided for @submitAndApply.
  ///
  /// In en, this message translates to:
  /// **'Submit and apply'**
  String get submitAndApply;

  /// No description provided for @invalidJobInfo.
  ///
  /// In en, this message translates to:
  /// **'Invalid job information. Please try again later.'**
  String get invalidJobInfo;

  /// No description provided for @profileErrorLogAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not determine student profile. Please log in again.'**
  String get profileErrorLogAgain;

  /// No description provided for @submitFailedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit application. Please try again.'**
  String get submitFailedTryAgain;

  /// No description provided for @driveDetails.
  ///
  /// In en, this message translates to:
  /// **'Drive Details'**
  String get driveDetails;

  /// No description provided for @organizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get organizer;

  /// No description provided for @venue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get venue;

  /// No description provided for @searchHintCampus.
  ///
  /// In en, this message translates to:
  /// **'Search companies, roles, location...'**
  String get searchHintCampus;

  /// No description provided for @companiesCountHeader.
  ///
  /// In en, this message translates to:
  /// **'Companies ({count})'**
  String companiesCountHeader(int count);

  /// No description provided for @noCompanies.
  ///
  /// In en, this message translates to:
  /// **'No Companies'**
  String get noCompanies;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No Results Found'**
  String get noResultsFound;

  /// No description provided for @noCompaniesSub.
  ///
  /// In en, this message translates to:
  /// **'No companies have been added to this drive yet.'**
  String get noCompaniesSub;

  /// No description provided for @adjustSearch.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search.'**
  String get adjustSearch;

  /// No description provided for @applyNowCount.
  ///
  /// In en, this message translates to:
  /// **'Apply Now ({current}/{total})'**
  String applyNowCount(int current, int total);

  /// No description provided for @applyNowSelected.
  ///
  /// In en, this message translates to:
  /// **'Apply Now ({count} selected)'**
  String applyNowSelected(int count);

  /// No description provided for @appLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Application Limit Reached ({max} Max)'**
  String appLimitReached(int max);

  /// No description provided for @driveClosed.
  ///
  /// In en, this message translates to:
  /// **'This drive is closed'**
  String get driveClosed;

  /// No description provided for @invalidDriveLink.
  ///
  /// In en, this message translates to:
  /// **'Invalid campus drive link'**
  String get invalidDriveLink;

  /// No description provided for @appliedAtPref.
  ///
  /// In en, this message translates to:
  /// **'Applied at {pref} Preference'**
  String appliedAtPref(String pref);

  /// No description provided for @selectedAsPref.
  ///
  /// In en, this message translates to:
  /// **'Selected as {pref} Preference'**
  String selectedAsPref(String pref);

  /// No description provided for @addAsPref.
  ///
  /// In en, this message translates to:
  /// **'Add as {pref} Preference'**
  String addAsPref(String pref);

  /// No description provided for @addPreference.
  ///
  /// In en, this message translates to:
  /// **'Add Preference'**
  String get addPreference;

  /// No description provided for @ordinalFirst.
  ///
  /// In en, this message translates to:
  /// **'{number}st'**
  String ordinalFirst(Object number);

  /// No description provided for @ordinalSecond.
  ///
  /// In en, this message translates to:
  /// **'{number}nd'**
  String ordinalSecond(Object number);

  /// No description provided for @ordinalThird.
  ///
  /// In en, this message translates to:
  /// **'{number}rd'**
  String ordinalThird(Object number);

  /// No description provided for @ordinalOther.
  ///
  /// In en, this message translates to:
  /// **'{number}th'**
  String ordinalOther(Object number);

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @loadingProfile.
  ///
  /// In en, this message translates to:
  /// **'Loading profile...'**
  String get loadingProfile;

  /// No description provided for @userNameLabel.
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get userNameLabel;

  /// No description provided for @trackApplication.
  ///
  /// In en, this message translates to:
  /// **'Track Application'**
  String get trackApplication;

  /// No description provided for @faqs.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get faqs;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutUs;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirm;

  /// No description provided for @loggingOut.
  ///
  /// In en, this message translates to:
  /// **'Logging out'**
  String get loggingOut;

  /// No description provided for @jobDetails.
  ///
  /// In en, this message translates to:
  /// **'Job Details'**
  String get jobDetails;

  /// No description provided for @aboutTab.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTab;

  /// No description provided for @companyTab.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get companyTab;

  /// No description provided for @aboutRole.
  ///
  /// In en, this message translates to:
  /// **'About the role'**
  String get aboutRole;

  /// No description provided for @jobInformation.
  ///
  /// In en, this message translates to:
  /// **'Job Information'**
  String get jobInformation;

  /// No description provided for @keyRequirements.
  ///
  /// In en, this message translates to:
  /// **'Key Requirements'**
  String get keyRequirements;

  /// No description provided for @jobNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Job Name'**
  String get jobNameLabel;

  /// No description provided for @expRequired.
  ///
  /// In en, this message translates to:
  /// **'Experience Required'**
  String get expRequired;

  /// No description provided for @shareLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareLabel;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @alreadyApplied.
  ///
  /// In en, this message translates to:
  /// **'Already Applied'**
  String get alreadyApplied;

  /// No description provided for @viewApplication.
  ///
  /// In en, this message translates to:
  /// **'View Application'**
  String get viewApplication;

  /// No description provided for @noOfVacancies.
  ///
  /// In en, this message translates to:
  /// **'Number of Vacancies'**
  String get noOfVacancies;

  /// No description provided for @appDeadline.
  ///
  /// In en, this message translates to:
  /// **'Application Deadline'**
  String get appDeadline;

  /// No description provided for @totalViews.
  ///
  /// In en, this message translates to:
  /// **'Total Views'**
  String get totalViews;

  /// No description provided for @aboutCompany.
  ///
  /// In en, this message translates to:
  /// **'About Company'**
  String get aboutCompany;

  /// No description provided for @companyInfo.
  ///
  /// In en, this message translates to:
  /// **'Company Information'**
  String get companyInfo;

  /// No description provided for @headquarters.
  ///
  /// In en, this message translates to:
  /// **'Headquarters'**
  String get headquarters;

  /// No description provided for @industry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get industry;

  /// No description provided for @founded.
  ///
  /// In en, this message translates to:
  /// **'Founded'**
  String get founded;

  /// No description provided for @sizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sizeLabel;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @noCompanyInfo.
  ///
  /// In en, this message translates to:
  /// **'No company information available'**
  String get noCompanyInfo;

  /// No description provided for @detailsProvidedInInterview.
  ///
  /// In en, this message translates to:
  /// **'Details will be provided during the interview process.'**
  String get detailsProvidedInInterview;

  /// No description provided for @continueToApply.
  ///
  /// In en, this message translates to:
  /// **'Continue to apply'**
  String get continueToApply;

  /// No description provided for @trackAppBtn.
  ///
  /// In en, this message translates to:
  /// **'Track Application'**
  String get trackAppBtn;

  /// No description provided for @applicationSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Application Submitted!'**
  String get applicationSubmittedTitle;

  /// No description provided for @applicationSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your application has been successfully sent to {company} for the {job} position.'**
  String applicationSubmittedMessage(String company, String job);

  /// No description provided for @takeTestBtn.
  ///
  /// In en, this message translates to:
  /// **'Take Test'**
  String get takeTestBtn;

  /// No description provided for @skillTestNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'The skill test is not available or required. Once available, it will appear in your application tracking details.'**
  String get skillTestNotAvailable;

  /// No description provided for @skillTestReady.
  ///
  /// In en, this message translates to:
  /// **'Skill Test Ready'**
  String get skillTestReady;

  /// No description provided for @skillTestCreated.
  ///
  /// In en, this message translates to:
  /// **'Skill Test Created'**
  String get skillTestCreated;

  /// No description provided for @hiredJobDetails.
  ///
  /// In en, this message translates to:
  /// **'Hired Job Details'**
  String get hiredJobDetails;

  /// No description provided for @applicationDetail.
  ///
  /// In en, this message translates to:
  /// **'Application Detail'**
  String get applicationDetail;

  /// No description provided for @failedToLoadAppDetail.
  ///
  /// In en, this message translates to:
  /// **'Failed to load application detail.'**
  String get failedToLoadAppDetail;

  /// No description provided for @applicationInformation.
  ///
  /// In en, this message translates to:
  /// **'Application Information'**
  String get applicationInformation;

  /// No description provided for @appStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Application Status'**
  String get appStatusLabel;

  /// No description provided for @coverLetterLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Cover Letter'**
  String get coverLetterLabel;

  /// No description provided for @skillTestLabel.
  ///
  /// In en, this message translates to:
  /// **'Skill Test'**
  String get skillTestLabel;

  /// No description provided for @takeSkillTest.
  ///
  /// In en, this message translates to:
  /// **'Take Skill Test'**
  String get takeSkillTest;

  /// No description provided for @completedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed on {date}'**
  String completedOn(String date);

  /// No description provided for @notStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get notStarted;

  /// No description provided for @skillsRequired.
  ///
  /// In en, this message translates to:
  /// **'Skills Required'**
  String get skillsRequired;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createAccountTitle;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your Jobsahi account'**
  String get createAccountSubtitle;

  /// No description provided for @orSignUpWith.
  ///
  /// In en, this message translates to:
  /// **'Or Sign up with'**
  String get orSignUpWith;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name*'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameHint;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get fullNameRequired;

  /// No description provided for @fullNameTwoWords.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name with at least 2 words'**
  String get fullNameTwoWords;

  /// No description provided for @fullNameLetters.
  ///
  /// In en, this message translates to:
  /// **'Each word must be at least 3 letters long'**
  String get fullNameLetters;

  /// No description provided for @phoneDigits.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be exactly 10 digits'**
  String get phoneDigits;

  /// No description provided for @phoneNumbersOnly.
  ///
  /// In en, this message translates to:
  /// **'Phone number must contain only numbers'**
  String get phoneNumbersOnly;

  /// No description provided for @passwordComplexity.
  ///
  /// In en, this message translates to:
  /// **'Password must include uppercase, lowercase, number, and special character'**
  String get passwordComplexity;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password*'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordHint;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms, privacy policy, and fees'**
  String get acceptTerms;

  /// No description provided for @signUpBtn.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpBtn;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @signInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInLink;

  /// No description provided for @pleaseAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the terms, privacy policy, and fees'**
  String get pleaseAcceptTerms;

  /// No description provided for @emailAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Email already exists. Please use a different email or try signing in.'**
  String get emailAlreadyExists;

  /// No description provided for @phoneAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Phone number already exists. Please use a different phone number or try signing in.'**
  String get phoneAlreadyExists;

  /// No description provided for @introduceYourself.
  ///
  /// In en, this message translates to:
  /// **'Introduce yourself'**
  String get introduceYourself;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get yourName;

  /// No description provided for @bioOptional.
  ///
  /// In en, this message translates to:
  /// **'Bio (Optional)'**
  String get bioOptional;

  /// No description provided for @edu10th.
  ///
  /// In en, this message translates to:
  /// **'10th'**
  String get edu10th;

  /// No description provided for @edu12th.
  ///
  /// In en, this message translates to:
  /// **'12th'**
  String get edu12th;

  /// No description provided for @eduGraduate.
  ///
  /// In en, this message translates to:
  /// **'Graduate'**
  String get eduGraduate;

  /// No description provided for @enterEduDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter {edu} details'**
  String enterEduDetails(String edu);

  /// No description provided for @expFresher.
  ///
  /// In en, this message translates to:
  /// **'Fresher'**
  String get expFresher;

  /// No description provided for @expExperienced.
  ///
  /// In en, this message translates to:
  /// **'Experienced'**
  String get expExperienced;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @tellUsAboutYourself.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get tellUsAboutYourself;

  /// No description provided for @nextBtn.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextBtn;

  /// No description provided for @forgotPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to reset your password'**
  String get forgotPasswordDesc;

  /// No description provided for @sendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get sendResetCode;

  /// No description provided for @rememberPassword.
  ///
  /// In en, this message translates to:
  /// **'Remember your password? '**
  String get rememberPassword;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter New Password'**
  String get enterNewPassword;

  /// No description provided for @newPasswordMustBeDifferent.
  ///
  /// In en, this message translates to:
  /// **'Your new password must be different from previous used passwords'**
  String get newPasswordMustBeDifferent;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password*'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordHint;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password*'**
  String get confirmNewPasswordLabel;

  /// No description provided for @reEnterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get reEnterPasswordHint;

  /// No description provided for @passwordRequirementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Requirements'**
  String get passwordRequirementsTitle;

  /// No description provided for @pwdReq1.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters long'**
  String get pwdReq1;

  /// No description provided for @pwdReq2.
  ///
  /// In en, this message translates to:
  /// **'Include uppercase and lowercase letters'**
  String get pwdReq2;

  /// No description provided for @pwdReq3.
  ///
  /// In en, this message translates to:
  /// **'Include numbers and special characters'**
  String get pwdReq3;

  /// No description provided for @pwdReq4.
  ///
  /// In en, this message translates to:
  /// **'Avoid common passwords'**
  String get pwdReq4;

  /// No description provided for @loginBtn.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginBtn;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Verification Code'**
  String get enterVerificationCode;

  /// No description provided for @otpSentToMobile.
  ///
  /// In en, this message translates to:
  /// **'We have sent a 4-digit OTP to your mobile'**
  String get otpSentToMobile;

  /// No description provided for @otpSentToEmail.
  ///
  /// In en, this message translates to:
  /// **'We have sent a 4-digit verification code to your email'**
  String get otpSentToEmail;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// No description provided for @didntGetCode.
  ///
  /// In en, this message translates to:
  /// **'Didn’t get the verification code? '**
  String get didntGetCode;

  /// No description provided for @resendBtn.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resendBtn;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @choosePreferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language'**
  String get choosePreferredLanguage;

  /// No description provided for @hindiLabel.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindiLabel;

  /// No description provided for @autoDetect.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect'**
  String get autoDetect;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @otpVerified.
  ///
  /// In en, this message translates to:
  /// **'OTP verified successfully'**
  String get otpVerified;

  /// No description provided for @otpSent.
  ///
  /// In en, this message translates to:
  /// **'OTP sent successfully'**
  String get otpSent;

  /// No description provided for @enterValid4DigitCode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 4-digit code'**
  String get enterValid4DigitCode;

  /// No description provided for @phoneNotFoundErr.
  ///
  /// In en, this message translates to:
  /// **'Phone number not found. Please go back and check.'**
  String get phoneNotFoundErr;

  /// No description provided for @loginSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Login Successful!'**
  String get loginSuccessful;

  /// No description provided for @loginSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! You have successfully logged in. Let\'s continue your job search journey.'**
  String get loginSuccessDesc;

  /// No description provided for @continueToApp.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueToApp;

  /// No description provided for @otpSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'OTP sent successfully'**
  String get otpSentSuccess;

  /// No description provided for @mobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get mobileNumberLabel;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumberHint;

  /// No description provided for @enterMobileNumberErr.
  ///
  /// In en, this message translates to:
  /// **'Please enter mobile number'**
  String get enterMobileNumberErr;

  /// No description provided for @mobileNumber10DigitsErr.
  ///
  /// In en, this message translates to:
  /// **'Mobile number must be 10 digits'**
  String get mobileNumber10DigitsErr;

  /// No description provided for @sendOtpBtn.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtpBtn;

  /// No description provided for @enterEmailAddressErr.
  ///
  /// In en, this message translates to:
  /// **'Please enter email address'**
  String get enterEmailAddressErr;

  /// No description provided for @enterValidEmailAddressErr.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get enterValidEmailAddressErr;

  /// No description provided for @enterPasswordErr.
  ///
  /// In en, this message translates to:
  /// **'Please enter password'**
  String get enterPasswordErr;

  /// No description provided for @password6CharsErr.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get password6CharsErr;

  /// No description provided for @userIdNotFound.
  ///
  /// In en, this message translates to:
  /// **'User ID not found. Please try again.'**
  String get userIdNotFound;

  /// No description provided for @phoneNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Phone number not available for resending OTP'**
  String get phoneNotAvailable;

  /// No description provided for @emailNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Email not available for resending OTP'**
  String get emailNotAvailable;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordRequired;

  /// No description provided for @changeYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Change your password'**
  String get changeYourPassword;

  /// No description provided for @changePasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep your password safe and change it regularly'**
  String get changePasswordDesc;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Password*'**
  String get currentPasswordLabel;

  /// No description provided for @currentPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPasswordHint;

  /// No description provided for @currentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Current password is required'**
  String get currentPasswordRequired;

  /// No description provided for @newPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'New password is required'**
  String get newPasswordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @changePasswordBtn.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordBtn;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get successTitle;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed successfully!'**
  String get passwordChangedSuccess;

  /// No description provided for @okBtn.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okBtn;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorTitle;

  /// No description provided for @failedToChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Failed to change password'**
  String get failedToChangePassword;

  /// No description provided for @failedToChangePasswordErr.
  ///
  /// In en, this message translates to:
  /// **'Failed to change password: {error}'**
  String failedToChangePasswordErr(String error);

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Your Skills Deserve the Right Opportunity'**
  String get onboardingTitle1;

  /// No description provided for @onboardingSub1.
  ///
  /// In en, this message translates to:
  /// **'Bridge the gap between your talent and the right job'**
  String get onboardingSub1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Built for Graduates, Backed by Industry'**
  String get onboardingTitle2;

  /// No description provided for @onboardingSub2.
  ///
  /// In en, this message translates to:
  /// **'Start your career with ease'**
  String get onboardingSub2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Smarter Job Matching. Better Results.'**
  String get onboardingTitle3;

  /// No description provided for @onboardingSub3.
  ///
  /// In en, this message translates to:
  /// **'No need to search repeatedly, jobs will find you automatically'**
  String get onboardingSub3;

  /// No description provided for @skipBtn.
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get skipBtn;

  /// No description provided for @letsGetStartedBtn.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Get Started'**
  String get letsGetStartedBtn;

  /// No description provided for @onboardingTagCivil.
  ///
  /// In en, this message translates to:
  /// **'#Civil'**
  String get onboardingTagCivil;

  /// No description provided for @onboardingTagDieselMech.
  ///
  /// In en, this message translates to:
  /// **'#Diesel Mechanic'**
  String get onboardingTagDieselMech;

  /// No description provided for @onboardingTagMechanical.
  ///
  /// In en, this message translates to:
  /// **'#Mechanical'**
  String get onboardingTagMechanical;

  /// No description provided for @onboardingTagElectrician.
  ///
  /// In en, this message translates to:
  /// **'#Electrician'**
  String get onboardingTagElectrician;

  /// No description provided for @onboardingTagFitter.
  ///
  /// In en, this message translates to:
  /// **'#Fitter'**
  String get onboardingTagFitter;

  /// No description provided for @onboardingTagElectrical.
  ///
  /// In en, this message translates to:
  /// **'#Electrical'**
  String get onboardingTagElectrical;

  /// No description provided for @onboardingTagMining.
  ///
  /// In en, this message translates to:
  /// **'#Mining'**
  String get onboardingTagMining;

  /// No description provided for @onboardingTagCopa.
  ///
  /// In en, this message translates to:
  /// **'#COPA'**
  String get onboardingTagCopa;

  /// No description provided for @interviewDetails.
  ///
  /// In en, this message translates to:
  /// **'Interview Details'**
  String get interviewDetails;

  /// No description provided for @retryBtn.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryBtn;

  /// No description provided for @failedToParseInterviewDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to parse interview details: {error}'**
  String failedToParseInterviewDetails(String error);

  /// No description provided for @interviewInformation.
  ///
  /// In en, this message translates to:
  /// **'Interview Information'**
  String get interviewInformation;

  /// No description provided for @dateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateAndTime;

  /// No description provided for @modeLabel.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get modeLabel;

  /// No description provided for @onlineInterview.
  ///
  /// In en, this message translates to:
  /// **'Online Interview'**
  String get onlineInterview;

  /// No description provided for @onsiteInterview.
  ///
  /// In en, this message translates to:
  /// **'On-site Interview'**
  String get onsiteInterview;

  /// No description provided for @locationLabel2.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel2;

  /// No description provided for @interviewInfoInfo.
  ///
  /// In en, this message translates to:
  /// **'Interview Info'**
  String get interviewInfoInfo;

  /// No description provided for @jobInformation2.
  ///
  /// In en, this message translates to:
  /// **'Job Information'**
  String get jobInformation2;

  /// No description provided for @jobType2.
  ///
  /// In en, this message translates to:
  /// **'Job Type'**
  String get jobType2;

  /// No description provided for @salaryLabel2.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salaryLabel2;

  /// No description provided for @experienceReq.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experienceReq;

  /// No description provided for @skillsRequired2.
  ///
  /// In en, this message translates to:
  /// **'Skills Required'**
  String get skillsRequired2;

  /// No description provided for @vacanciesLabel2.
  ///
  /// In en, this message translates to:
  /// **'Vacancies'**
  String get vacanciesLabel2;

  /// No description provided for @companyInformation2.
  ///
  /// In en, this message translates to:
  /// **'Company Information'**
  String get companyInformation2;

  /// No description provided for @companyName2.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName2;

  /// No description provided for @addressLabel2.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel2;

  /// No description provided for @interviewPanel.
  ///
  /// In en, this message translates to:
  /// **'Interview Panel'**
  String get interviewPanel;

  /// No description provided for @applicationInfo2.
  ///
  /// In en, this message translates to:
  /// **'Application Information'**
  String get applicationInfo2;

  /// No description provided for @applicationStatus2.
  ///
  /// In en, this message translates to:
  /// **'Application Status'**
  String get applicationStatus2;

  /// No description provided for @appliedOn2.
  ///
  /// In en, this message translates to:
  /// **'Applied On'**
  String get appliedOn2;

  /// No description provided for @yourCoverLetter.
  ///
  /// In en, this message translates to:
  /// **'Your Cover Letter'**
  String get yourCoverLetter;

  /// No description provided for @platformLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get platformLabel;

  /// No description provided for @joinMeetingBtn.
  ///
  /// In en, this message translates to:
  /// **'Join Meeting'**
  String get joinMeetingBtn;

  /// No description provided for @couldNotOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open: {url}'**
  String couldNotOpenUrl(String url);

  /// No description provided for @errorOpeningLink.
  ///
  /// In en, this message translates to:
  /// **'Error opening link: {error}'**
  String errorOpeningLink(String error);

  /// No description provided for @courseDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Course Details'**
  String get courseDetailsTitle;

  /// No description provided for @shareBtn.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareBtn;

  /// No description provided for @courseId.
  ///
  /// In en, this message translates to:
  /// **'Course ID: {id}'**
  String courseId(String id);

  /// No description provided for @instituteTab.
  ///
  /// In en, this message translates to:
  /// **'Institute'**
  String get instituteTab;

  /// No description provided for @aboutTheCourse.
  ///
  /// In en, this message translates to:
  /// **'About the course'**
  String get aboutTheCourse;

  /// No description provided for @noDescAvailable.
  ///
  /// In en, this message translates to:
  /// **'No description available.'**
  String get noDescAvailable;

  /// No description provided for @courseInformation.
  ///
  /// In en, this message translates to:
  /// **'Course Information'**
  String get courseInformation;

  /// No description provided for @courseName.
  ///
  /// In en, this message translates to:
  /// **'Course Name'**
  String get courseName;

  /// No description provided for @feeLabel.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get feeLabel;

  /// No description provided for @feeNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Fee not specified'**
  String get feeNotSpecified;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @durationNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Duration not specified'**
  String get durationNotSpecified;

  /// No description provided for @modeNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Mode not specified'**
  String get modeNotSpecified;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @categoryNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Category not specified'**
  String get categoryNotSpecified;

  /// No description provided for @instructorLabel.
  ///
  /// In en, this message translates to:
  /// **'Instructor'**
  String get instructorLabel;

  /// No description provided for @batchLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch Limit'**
  String get batchLimitLabel;

  /// No description provided for @certificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Certification'**
  String get certificationLabel;

  /// No description provided for @certProvided.
  ///
  /// In en, this message translates to:
  /// **'Certificate provided'**
  String get certProvided;

  /// No description provided for @skillsCovered.
  ///
  /// In en, this message translates to:
  /// **'Skills Covered'**
  String get skillsCovered;

  /// No description provided for @noSkillsInfo.
  ///
  /// In en, this message translates to:
  /// **'No skills information available.'**
  String get noSkillsInfo;

  /// No description provided for @instituteInformation.
  ///
  /// In en, this message translates to:
  /// **'Institute Information'**
  String get instituteInformation;

  /// No description provided for @instituteNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Institute Name'**
  String get instituteNameLabel;

  /// No description provided for @instituteIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Institute ID'**
  String get instituteIdLabel;

  /// No description provided for @enrollNow.
  ///
  /// In en, this message translates to:
  /// **'Enroll Now'**
  String get enrollNow;

  /// No description provided for @enrollmentComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Enrollment functionality coming soon'**
  String get enrollmentComingSoon;

  /// No description provided for @unableToShareCourse.
  ///
  /// In en, this message translates to:
  /// **'Unable to share course. Course ID not found.'**
  String get unableToShareCourse;

  /// No description provided for @failedToShareCourse.
  ///
  /// In en, this message translates to:
  /// **'Failed to share course: {error}'**
  String failedToShareCourse(String error);

  /// No description provided for @poweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by'**
  String get poweredBy;

  /// No description provided for @satpudaGroup.
  ///
  /// In en, this message translates to:
  /// **'Satpuda Group of Education'**
  String get satpudaGroup;

  /// No description provided for @skillsTestInfo.
  ///
  /// In en, this message translates to:
  /// **'Skills Test Info'**
  String get skillsTestInfo;

  /// No description provided for @byProvider.
  ///
  /// In en, this message translates to:
  /// **'By {provider}'**
  String byProvider(String provider);

  /// No description provided for @mins.
  ///
  /// In en, this message translates to:
  /// **'{count} Mins'**
  String mins(int count);

  /// No description provided for @mcqs.
  ///
  /// In en, this message translates to:
  /// **'{count} MCQs'**
  String mcqs(int count);

  /// No description provided for @instructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructionsLabel;

  /// No description provided for @goodLuckTest.
  ///
  /// In en, this message translates to:
  /// **'Good luck for test'**
  String get goodLuckTest;

  /// No description provided for @startTest.
  ///
  /// In en, this message translates to:
  /// **'Start Test'**
  String get startTest;

  /// No description provided for @startTestConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start Test?'**
  String get startTestConfirmTitle;

  /// No description provided for @startTestConfirmDesc.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to start the test? You won\'t be able to leave once started.'**
  String get startTestConfirmDesc;

  /// No description provided for @instruction1.
  ///
  /// In en, this message translates to:
  /// **'Each test has a fixed time limit.'**
  String get instruction1;

  /// No description provided for @instruction2.
  ///
  /// In en, this message translates to:
  /// **'Ensure a stable internet connection before starting.'**
  String get instruction2;

  /// No description provided for @instruction3.
  ///
  /// In en, this message translates to:
  /// **'You cannot leave the test after clicking \'Attempt Test\'.'**
  String get instruction3;

  /// No description provided for @instruction4.
  ///
  /// In en, this message translates to:
  /// **'Read all questions carefully and answer thoughtfully.'**
  String get instruction4;

  /// No description provided for @instruction5.
  ///
  /// In en, this message translates to:
  /// **'Results will be available shortly after the test ends.'**
  String get instruction5;

  /// No description provided for @timeIsUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up! Test submitted automatically.'**
  String get timeIsUp;

  /// No description provided for @answerAllQuestions.
  ///
  /// In en, this message translates to:
  /// **'Please answer all questions before submitting. {count} remaining.'**
  String answerAllQuestions(int count);

  /// No description provided for @skillsTestFaqHeader.
  ///
  /// In en, this message translates to:
  /// **'Skills Test FAQ'**
  String get skillsTestFaqHeader;

  /// No description provided for @noQuestionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No questions available for this skill test yet.'**
  String get noQuestionsAvailable;

  /// No description provided for @answeredStatus.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get answeredStatus;

  /// No description provided for @submitTest.
  ///
  /// In en, this message translates to:
  /// **'Submit Test'**
  String get submitTest;

  /// No description provided for @remainingQuestions.
  ///
  /// In en, this message translates to:
  /// **'Answer All Questions ({count} remaining)'**
  String remainingQuestions(int count);

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressLabel;

  /// No description provided for @testResults.
  ///
  /// In en, this message translates to:
  /// **'Test Results'**
  String get testResults;

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreLabel;

  /// No description provided for @timeSpentLabel.
  ///
  /// In en, this message translates to:
  /// **'Time Spent'**
  String get timeSpentLabel;

  /// No description provided for @questionsAnswered.
  ///
  /// In en, this message translates to:
  /// **'Questions Answered'**
  String get questionsAnswered;

  /// No description provided for @questionsRequired.
  ///
  /// In en, this message translates to:
  /// **'Attempted Questions'**
  String get questionsRequired;

  /// No description provided for @correctLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct Answers'**
  String get correctLabel;

  /// No description provided for @incorrectLabel.
  ///
  /// In en, this message translates to:
  /// **'Incorrect Answers'**
  String get incorrectLabel;

  /// No description provided for @unanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get unanswered;

  /// No description provided for @applicationDetails.
  ///
  /// In en, this message translates to:
  /// **'Application Details'**
  String get applicationDetails;

  /// No description provided for @noShortlistedJobs.
  ///
  /// In en, this message translates to:
  /// **'No Shortlisted Jobs'**
  String get noShortlistedJobs;

  /// No description provided for @noShortlistedJobsSub.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t been shortlisted for any jobs yet.\nBrowse jobs and apply to the ones you\'re interested in.'**
  String get noShortlistedJobsSub;

  /// No description provided for @noHiredJobs.
  ///
  /// In en, this message translates to:
  /// **'No Hired Jobs'**
  String get noHiredJobs;

  /// No description provided for @noHiredJobsSub.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t been hired for any jobs yet.\nKeep applying and improving your profile!'**
  String get noHiredJobsSub;

  /// No description provided for @profileImage.
  ///
  /// In en, this message translates to:
  /// **'Profile Image'**
  String get profileImage;

  /// No description provided for @fileSizeError.
  ///
  /// In en, this message translates to:
  /// **'File size should be less than 5MB'**
  String get fileSizeError;

  /// No description provided for @changeProfileImage.
  ///
  /// In en, this message translates to:
  /// **'Change Profile Image'**
  String get changeProfileImage;

  /// No description provided for @addProfileImage.
  ///
  /// In en, this message translates to:
  /// **'Add Profile Image'**
  String get addProfileImage;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name *'**
  String get fullName;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @emailLabelShort.
  ///
  /// In en, this message translates to:
  /// **'Email *'**
  String get emailLabelShort;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get invalidEmail;

  /// No description provided for @phoneLabelShort.
  ///
  /// In en, this message translates to:
  /// **'Phone *'**
  String get phoneLabelShort;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone is required'**
  String get phoneRequired;

  /// No description provided for @phoneDigitsOnly.
  ///
  /// In en, this message translates to:
  /// **'Phone number must contain only digits'**
  String get phoneDigitsOnly;

  /// No description provided for @phoneLengthError.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be exactly 10 digits'**
  String get phoneLengthError;

  /// No description provided for @cityAndState.
  ///
  /// In en, this message translates to:
  /// **'City and State'**
  String get cityAndState;

  /// No description provided for @gettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Getting location...'**
  String get gettingLocation;

  /// No description provided for @locationUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Location updated successfully'**
  String get locationUpdateSuccess;

  /// No description provided for @locationFetchError.
  ///
  /// In en, this message translates to:
  /// **'Failed to get location'**
  String get locationFetchError;

  /// No description provided for @gpsDisabled.
  ///
  /// In en, this message translates to:
  /// **'GPS is disabled. Please enable it.'**
  String get gpsDisabled;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @generalInfo.
  ///
  /// In en, this message translates to:
  /// **'General Information'**
  String get generalInfo;

  /// No description provided for @skillsExpertise.
  ///
  /// In en, this message translates to:
  /// **'Skills & Expertise'**
  String get skillsExpertise;

  /// No description provided for @workExperienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Work Experience'**
  String get workExperienceLabel;

  /// No description provided for @socials.
  ///
  /// In en, this message translates to:
  /// **'Socials'**
  String get socials;

  /// No description provided for @resumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeLabel;

  /// No description provided for @noInformationAdded.
  ///
  /// In en, this message translates to:
  /// **'No Information Added'**
  String get noInformationAdded;

  /// No description provided for @addGeneralInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your general information to complete your profile'**
  String get addGeneralInfoSubtitle;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @aadharNumber.
  ///
  /// In en, this message translates to:
  /// **'Aadhar Number'**
  String get aadharNumber;

  /// No description provided for @noSkillsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your skills to showcase your expertise'**
  String get noSkillsSubtitle;

  /// No description provided for @noExperienceAdded.
  ///
  /// In en, this message translates to:
  /// **'No Experience Added'**
  String get noExperienceAdded;

  /// No description provided for @addExperienceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your work experience to build your profile'**
  String get addExperienceSubtitle;

  /// No description provided for @noEducationAdded.
  ///
  /// In en, this message translates to:
  /// **'No Education Added'**
  String get noEducationAdded;

  /// No description provided for @addEducationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your educational background'**
  String get addEducationSubtitle;

  /// No description provided for @noResumeUploaded.
  ///
  /// In en, this message translates to:
  /// **'No Resume Uploaded'**
  String get noResumeUploaded;

  /// No description provided for @addResumeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload your resume to apply for jobs'**
  String get addResumeSubtitle;

  /// No description provided for @noCertificatesAdded.
  ///
  /// In en, this message translates to:
  /// **'No Certificates Added'**
  String get noCertificatesAdded;

  /// No description provided for @addCertificatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Showcase your certifications'**
  String get addCertificatesSubtitle;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @qualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get qualification;

  /// No description provided for @institute.
  ///
  /// In en, this message translates to:
  /// **'Institute'**
  String get institute;

  /// No description provided for @startYear.
  ///
  /// In en, this message translates to:
  /// **'Start Year'**
  String get startYear;

  /// No description provided for @endYear.
  ///
  /// In en, this message translates to:
  /// **'End Year'**
  String get endYear;

  /// No description provided for @resumeBuilderTitle.
  ///
  /// In en, this message translates to:
  /// **'Resume Builder'**
  String get resumeBuilderTitle;

  /// No description provided for @resumeBuilderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select fields to include in your PDF'**
  String get resumeBuilderSubtitle;

  /// No description provided for @rbProfileImage.
  ///
  /// In en, this message translates to:
  /// **'Profile Image'**
  String get rbProfileImage;

  /// No description provided for @rbGeneralInfo.
  ///
  /// In en, this message translates to:
  /// **'General Information'**
  String get rbGeneralInfo;

  /// No description provided for @rbBio.
  ///
  /// In en, this message translates to:
  /// **'About Me / Bio'**
  String get rbBio;

  /// No description provided for @rbEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get rbEducation;

  /// No description provided for @rbExperience.
  ///
  /// In en, this message translates to:
  /// **'Work Experience'**
  String get rbExperience;

  /// No description provided for @rbSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get rbSkills;

  /// No description provided for @rbLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get rbLanguages;

  /// No description provided for @rbSocialLinks.
  ///
  /// In en, this message translates to:
  /// **'Social Links'**
  String get rbSocialLinks;

  /// No description provided for @rbGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get rbGenerating;

  /// No description provided for @rbDownloadCustom.
  ///
  /// In en, this message translates to:
  /// **'Download Custom Resume'**
  String get rbDownloadCustom;

  /// No description provided for @rbDownloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download Resume with All Info'**
  String get rbDownloadAll;

  /// No description provided for @rbSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get rbSyncing;

  /// No description provided for @rbSyncWithProfile.
  ///
  /// In en, this message translates to:
  /// **'Sync Resume with Profile'**
  String get rbSyncWithProfile;

  /// No description provided for @rbSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Directly upload your generated resume to your Jobsahi profile for faster job applications.'**
  String get rbSyncDescription;

  /// No description provided for @rbSuccess.
  ///
  /// In en, this message translates to:
  /// **'Resume generated successfully!'**
  String get rbSuccess;

  /// No description provided for @rbError.
  ///
  /// In en, this message translates to:
  /// **'Error generating Resume: {error}'**
  String rbError(String error);

  /// No description provided for @rbSyncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Resume synced successfully to your Jobsahi profile!'**
  String get rbSyncSuccess;

  /// No description provided for @rbSyncError.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String rbSyncError(String error);

  /// No description provided for @pdfContact.
  ///
  /// In en, this message translates to:
  /// **'CONTACT'**
  String get pdfContact;

  /// No description provided for @pdfPersonal.
  ///
  /// In en, this message translates to:
  /// **'PERSONAL'**
  String get pdfPersonal;

  /// No description provided for @pdfLanguages.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGES'**
  String get pdfLanguages;

  /// No description provided for @pdfSocials.
  ///
  /// In en, this message translates to:
  /// **'SOCIAL LINKS'**
  String get pdfSocials;

  /// No description provided for @pdfAboutMe.
  ///
  /// In en, this message translates to:
  /// **'ABOUT ME'**
  String get pdfAboutMe;

  /// No description provided for @pdfEducation.
  ///
  /// In en, this message translates to:
  /// **'EDUCATION'**
  String get pdfEducation;

  /// No description provided for @pdfExperience.
  ///
  /// In en, this message translates to:
  /// **'WORK EXPERIENCE'**
  String get pdfExperience;

  /// No description provided for @pdfSkills.
  ///
  /// In en, this message translates to:
  /// **'SKILLS'**
  String get pdfSkills;

  /// No description provided for @pdfPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get pdfPresent;

  /// No description provided for @pdfScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score/CGPA'**
  String get pdfScoreLabel;

  /// No description provided for @pdfCreditLabel.
  ///
  /// In en, this message translates to:
  /// **'Generated by Jobsahi (Satpuda Group)'**
  String get pdfCreditLabel;

  /// No description provided for @resumeUrlNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Resume URL not available'**
  String get resumeUrlNotAvailable;

  /// No description provided for @documentUrlNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Document URL not available'**
  String get documentUrlNotAvailable;

  /// No description provided for @profileCompletion.
  ///
  /// In en, this message translates to:
  /// **'Profile Completion'**
  String get profileCompletion;

  /// No description provided for @completionMsgEx.
  ///
  /// In en, this message translates to:
  /// **'Excellent! Your profile is almost complete'**
  String get completionMsgEx;

  /// No description provided for @completionMsgHalf.
  ///
  /// In en, this message translates to:
  /// **'You\'re halfway there!'**
  String get completionMsgHalf;

  /// No description provided for @completionMsgStarted.
  ///
  /// In en, this message translates to:
  /// **'Getting started! Add more details'**
  String get completionMsgStarted;

  /// No description provided for @completionMsgNotice.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile to get noticed'**
  String get completionMsgNotice;

  /// No description provided for @completionBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Completion Breakdown'**
  String get completionBreakdown;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @noFileSelected.
  ///
  /// In en, this message translates to:
  /// **'No file selected'**
  String get noFileSelected;

  /// No description provided for @profileBuilderStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get profileBuilderStep1Title;

  /// No description provided for @profileBuilderStep1Sub.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get profileBuilderStep1Sub;

  /// No description provided for @profileBuilderNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get profileBuilderNameLabel;

  /// No description provided for @profileBuilderNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get profileBuilderNameHint;

  /// No description provided for @profileBuilderMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get profileBuilderMobileLabel;

  /// No description provided for @profileBuilderMobileHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get profileBuilderMobileHint;

  /// No description provided for @profileBuilderAddSkill.
  ///
  /// In en, this message translates to:
  /// **'Add a skill (e.g. Welding)'**
  String get profileBuilderAddSkill;

  /// No description provided for @profileBuilderEducationTitle.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get profileBuilderEducationTitle;

  /// No description provided for @profileBuilderStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Job Role'**
  String get profileBuilderStep2Title;

  /// No description provided for @profileBuilderStep2Sub.
  ///
  /// In en, this message translates to:
  /// **'What kind of job are you looking for?'**
  String get profileBuilderStep2Sub;

  /// No description provided for @profileBuilderExperienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Experience Level'**
  String get profileBuilderExperienceTitle;

  /// No description provided for @profileBuilderSelectRole.
  ///
  /// In en, this message translates to:
  /// **'Select Role'**
  String get profileBuilderSelectRole;

  /// No description provided for @profileBuilderFresher.
  ///
  /// In en, this message translates to:
  /// **'Fresher'**
  String get profileBuilderFresher;

  /// No description provided for @profileBuilderExperienced.
  ///
  /// In en, this message translates to:
  /// **'Experienced'**
  String get profileBuilderExperienced;

  /// No description provided for @profileBuilderStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Location Access'**
  String get profileBuilderStep3Title;

  /// No description provided for @profileBuilderStep3Sub.
  ///
  /// In en, this message translates to:
  /// **'Location access is required for finding jobs near you'**
  String get profileBuilderStep3Sub;

  /// No description provided for @profileBuilderLocationGranted.
  ///
  /// In en, this message translates to:
  /// **'Location Access Granted'**
  String get profileBuilderLocationGranted;

  /// No description provided for @profileBuilderLocationUpdate.
  ///
  /// In en, this message translates to:
  /// **'You can update your current location'**
  String get profileBuilderLocationUpdate;

  /// No description provided for @profileBuilderLocationAccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Your location helps us find the best jobs near you. This information is kept private.'**
  String get profileBuilderLocationAccessDesc;

  /// No description provided for @profileBuilderAllowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow Location Access'**
  String get profileBuilderAllowLocation;

  /// No description provided for @profileBuilderUpdateLocation.
  ///
  /// In en, this message translates to:
  /// **'Update Location'**
  String get profileBuilderUpdateLocation;

  /// No description provided for @profileBuilderSkipAndNext.
  ///
  /// In en, this message translates to:
  /// **'Skip and Next'**
  String get profileBuilderSkipAndNext;

  /// No description provided for @profileBuilderStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Preferred Location'**
  String get profileBuilderStep4Title;

  /// No description provided for @profileBuilderStep4Sub.
  ///
  /// In en, this message translates to:
  /// **'Select where you want to work'**
  String get profileBuilderStep4Sub;

  /// No description provided for @profileBuilderUseCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get profileBuilderUseCurrentLocation;

  /// No description provided for @profileBuilderDetectingLocation.
  ///
  /// In en, this message translates to:
  /// **'Detecting your location...'**
  String get profileBuilderDetectingLocation;

  /// No description provided for @profileBuilderDetectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Detected: {location}'**
  String profileBuilderDetectedLocation(String location);

  /// No description provided for @profileBuilderPreferredCity.
  ///
  /// In en, this message translates to:
  /// **'Preferred City'**
  String get profileBuilderPreferredCity;

  /// No description provided for @profileBuilderPreferredArea.
  ///
  /// In en, this message translates to:
  /// **'Preferred Area'**
  String get profileBuilderPreferredArea;

  /// No description provided for @profileBuilderCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get profileBuilderCompleteTitle;

  /// No description provided for @profileBuilderCompleteSub.
  ///
  /// In en, this message translates to:
  /// **'Your profile is complete. Now find your dream job quickly.'**
  String get profileBuilderCompleteSub;

  /// No description provided for @profileBuilderStartJobSearch.
  ///
  /// In en, this message translates to:
  /// **'Start Job Search'**
  String get profileBuilderStartJobSearch;

  /// No description provided for @profileBuilderFinish.
  ///
  /// In en, this message translates to:
  /// **'FINISH'**
  String get profileBuilderFinish;

  /// No description provided for @profileBuilderSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get profileBuilderSubmitting;

  /// No description provided for @tradeMechanical.
  ///
  /// In en, this message translates to:
  /// **'Mechanical'**
  String get tradeMechanical;

  /// No description provided for @tradeElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get tradeElectrical;

  /// No description provided for @tradeCivil.
  ///
  /// In en, this message translates to:
  /// **'Civil Trades'**
  String get tradeCivil;

  /// No description provided for @tradeWelder.
  ///
  /// In en, this message translates to:
  /// **'Welder'**
  String get tradeWelder;

  /// No description provided for @tradeMachineOperator.
  ///
  /// In en, this message translates to:
  /// **'Machine Operator'**
  String get tradeMachineOperator;

  /// No description provided for @tradeElectrician.
  ///
  /// In en, this message translates to:
  /// **'Electrician'**
  String get tradeElectrician;

  /// No description provided for @eduITI.
  ///
  /// In en, this message translates to:
  /// **'ITI'**
  String get eduITI;

  /// No description provided for @eduDiploma.
  ///
  /// In en, this message translates to:
  /// **'Diploma'**
  String get eduDiploma;

  /// No description provided for @eduPolytechnic.
  ///
  /// In en, this message translates to:
  /// **'Polytechnic'**
  String get eduPolytechnic;

  /// No description provided for @cgpa.
  ///
  /// In en, this message translates to:
  /// **'CGPA/Percentage'**
  String get cgpa;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job Title'**
  String get jobTitle;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @currentlyWorking.
  ///
  /// In en, this message translates to:
  /// **'Currently Working'**
  String get currentlyWorking;

  /// No description provided for @isPursuing.
  ///
  /// In en, this message translates to:
  /// **'Currently Pursuing'**
  String get isPursuing;

  /// No description provided for @addLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add Language'**
  String get addLanguage;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @aadharLengthError.
  ///
  /// In en, this message translates to:
  /// **'Aadhar number must be 12 digits'**
  String get aadharLengthError;

  /// No description provided for @aadharDigitsOnly.
  ///
  /// In en, this message translates to:
  /// **'Aadhar number must contain only digits'**
  String get aadharDigitsOnly;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @fillExperienceError.
  ///
  /// In en, this message translates to:
  /// **'Please fill company, position, and start date for each experience.'**
  String get fillExperienceError;

  /// No description provided for @fillEducationError.
  ///
  /// In en, this message translates to:
  /// **'Qualification and institute are required.'**
  String get fillEducationError;

  /// No description provided for @fileSizeError10MB.
  ///
  /// In en, this message translates to:
  /// **'File size should be less than 10MB'**
  String get fileSizeError10MB;

  /// No description provided for @uploadResume.
  ///
  /// In en, this message translates to:
  /// **'Upload Resume'**
  String get uploadResume;

  /// No description provided for @updateResume.
  ///
  /// In en, this message translates to:
  /// **'Update Resume'**
  String get updateResume;

  /// No description provided for @noImageSelected.
  ///
  /// In en, this message translates to:
  /// **'No image selected'**
  String get noImageSelected;

  /// No description provided for @uploadImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Image'**
  String get uploadImage;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @unsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Unsaved Changes'**
  String get unsavedChanges;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @addExperience.
  ///
  /// In en, this message translates to:
  /// **'Add Experience'**
  String get addExperience;

  /// No description provided for @currentlyPursuing.
  ///
  /// In en, this message translates to:
  /// **'Currently Pursuing'**
  String get currentlyPursuing;

  /// No description provided for @year1.
  ///
  /// In en, this message translates to:
  /// **'1st Year'**
  String get year1;

  /// No description provided for @year2.
  ///
  /// In en, this message translates to:
  /// **'2nd Year'**
  String get year2;

  /// No description provided for @year3.
  ///
  /// In en, this message translates to:
  /// **'3rd Year'**
  String get year3;

  /// No description provided for @year4.
  ///
  /// In en, this message translates to:
  /// **'4th Year'**
  String get year4;

  /// No description provided for @addEducation.
  ///
  /// In en, this message translates to:
  /// **'Add Education'**
  String get addEducation;

  /// No description provided for @uploadCertificate.
  ///
  /// In en, this message translates to:
  /// **'Upload Certificate'**
  String get uploadCertificate;

  /// No description provided for @addSocialLink.
  ///
  /// In en, this message translates to:
  /// **'Add Social Link'**
  String get addSocialLink;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @failedToLoadImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load image'**
  String get failedToLoadImage;

  /// No description provided for @unsavedChangesMsg.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. What would you like to do?'**
  String get unsavedChangesMsg;

  /// No description provided for @allCourses.
  ///
  /// In en, this message translates to:
  /// **'All Courses'**
  String get allCourses;

  /// No description provided for @savedCourses.
  ///
  /// In en, this message translates to:
  /// **'Saved Courses'**
  String get savedCourses;

  /// No description provided for @noCoursesFound.
  ///
  /// In en, this message translates to:
  /// **'No courses found'**
  String get noCoursesFound;

  /// No description provided for @noSavedCoursesFound.
  ///
  /// In en, this message translates to:
  /// **'No saved courses found'**
  String get noSavedCoursesFound;

  /// No description provided for @selectFilter.
  ///
  /// In en, this message translates to:
  /// **'Select {filter}'**
  String selectFilter(String filter);

  /// No description provided for @courseView.
  ///
  /// In en, this message translates to:
  /// **'Course View'**
  String get courseView;

  /// No description provided for @levelsLabel.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levelsLabel;

  /// No description provided for @browseCourses.
  ///
  /// In en, this message translates to:
  /// **'Browse Courses'**
  String get browseCourses;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @aboutJobsahi.
  ///
  /// In en, this message translates to:
  /// **'About JOBSAHI'**
  String get aboutJobsahi;

  /// No description provided for @ourMission.
  ///
  /// In en, this message translates to:
  /// **'Our Mission'**
  String get ourMission;

  /// No description provided for @companyInformation.
  ///
  /// In en, this message translates to:
  /// **'Company Information'**
  String get companyInformation;

  /// No description provided for @headquarter.
  ///
  /// In en, this message translates to:
  /// **'Headquarter'**
  String get headquarter;

  /// No description provided for @specialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get specialization;

  /// No description provided for @weAreHereToHelp.
  ///
  /// In en, this message translates to:
  /// **'We’re here to help'**
  String get weAreHereToHelp;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformation;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @visitWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit Website'**
  String get visitWebsite;

  /// No description provided for @quickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick Links'**
  String get quickLinks;

  /// No description provided for @openWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp'**
  String get openWhatsapp;

  /// No description provided for @visitFacebook.
  ///
  /// In en, this message translates to:
  /// **'Visit Facebook Page'**
  String get visitFacebook;

  /// No description provided for @visitInstagram.
  ///
  /// In en, this message translates to:
  /// **'Visit Instagram Profile'**
  String get visitInstagram;

  /// No description provided for @visitYoutube.
  ///
  /// In en, this message translates to:
  /// **'Visit Youtube Channel'**
  String get visitYoutube;

  /// No description provided for @tellUsImprove.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you like and how we can improve'**
  String get tellUsImprove;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get sendFeedback;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @hintFeedback.
  ///
  /// In en, this message translates to:
  /// **'Enter your feedback here...'**
  String get hintFeedback;

  /// No description provided for @submitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Submit Feedback'**
  String get submitFeedback;

  /// No description provided for @minCharsRequired.
  ///
  /// In en, this message translates to:
  /// **'Minimum {count} characters required'**
  String minCharsRequired(int count);

  /// No description provided for @charsCount.
  ///
  /// In en, this message translates to:
  /// **'Chars: {count}/{total}'**
  String charsCount(int count, int total);

  /// No description provided for @termsConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsConditions;

  /// No description provided for @consent.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get consent;

  /// No description provided for @infoWeCollect.
  ///
  /// In en, this message translates to:
  /// **'Information We Collect'**
  String get infoWeCollect;

  /// No description provided for @locationInfo.
  ///
  /// In en, this message translates to:
  /// **'Location Information (optional)'**
  String get locationInfo;

  /// No description provided for @weDoNotCollect.
  ///
  /// In en, this message translates to:
  /// **'We do NOT collect'**
  String get weDoNotCollect;

  /// No description provided for @howWeUseInfo.
  ///
  /// In en, this message translates to:
  /// **'How We Use Your Information'**
  String get howWeUseInfo;

  /// No description provided for @infoSharing.
  ///
  /// In en, this message translates to:
  /// **'Information Sharing'**
  String get infoSharing;

  /// No description provided for @dataRetention.
  ///
  /// In en, this message translates to:
  /// **'Data Retention'**
  String get dataRetention;

  /// No description provided for @dataControlDeletion.
  ///
  /// In en, this message translates to:
  /// **'Data Control and Deletion'**
  String get dataControlDeletion;

  /// No description provided for @childrensPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Children\'s Privacy'**
  String get childrensPrivacy;

  /// No description provided for @changesToPolicy.
  ///
  /// In en, this message translates to:
  /// **'Changes to Policy'**
  String get changesToPolicy;

  /// No description provided for @acceptanceOfTerms.
  ///
  /// In en, this message translates to:
  /// **'Acceptance of Terms'**
  String get acceptanceOfTerms;

  /// No description provided for @descriptionOfServices.
  ///
  /// In en, this message translates to:
  /// **'Description of Services'**
  String get descriptionOfServices;

  /// No description provided for @userAccounts.
  ///
  /// In en, this message translates to:
  /// **'User Accounts'**
  String get userAccounts;

  /// No description provided for @userContent.
  ///
  /// In en, this message translates to:
  /// **'User Content'**
  String get userContent;

  /// No description provided for @jobApplications.
  ///
  /// In en, this message translates to:
  /// **'Job Applications'**
  String get jobApplications;

  /// No description provided for @limitationOfLiability.
  ///
  /// In en, this message translates to:
  /// **'Limitation of Liability'**
  String get limitationOfLiability;

  /// No description provided for @termination.
  ///
  /// In en, this message translates to:
  /// **'Termination'**
  String get termination;

  /// No description provided for @governingLaw.
  ///
  /// In en, this message translates to:
  /// **'Governing Law'**
  String get governingLaw;

  /// No description provided for @changesToTerms.
  ///
  /// In en, this message translates to:
  /// **'Changes to Terms'**
  String get changesToTerms;

  /// No description provided for @dataDeletion.
  ///
  /// In en, this message translates to:
  /// **'Data Deletion'**
  String get dataDeletion;

  /// No description provided for @consentContent.
  ///
  /// In en, this message translates to:
  /// **'By using JobSahi, you agree to this Privacy Policy.'**
  String get consentContent;

  /// No description provided for @infoWeCollectContent.
  ///
  /// In en, this message translates to:
  /// **'2.1 Information provided directly by the user: Name, Email address, Mobile number, City/State, Educational qualifications, Work experience, Skills, Job preferences, Resume/CV, Profile image, Achievement certificates.'**
  String get infoWeCollectContent;

  /// No description provided for @locationInfoContent.
  ///
  /// In en, this message translates to:
  /// **'2.2 JobSahi may access your location only in the following condition: when you give permission for location access, to detect current location using GPS, only if you don\'t want to manually enter your address/location.'**
  String get locationInfoContent;

  /// No description provided for @weDoNotCollectContent.
  ///
  /// In en, this message translates to:
  /// **'2.3 We do NOT collect: IP tracking data, device identification for tracking, browser history, app usage analytics logs, pages viewed history.'**
  String get weDoNotCollectContent;

  /// No description provided for @howWeUseInfoContent.
  ///
  /// In en, this message translates to:
  /// **'3. To create and manage your account, to help you apply for jobs, to show nearby or relevant jobs, to share your profile with recruiters when you apply.'**
  String get howWeUseInfoContent;

  /// No description provided for @infoSharingContent.
  ///
  /// In en, this message translates to:
  /// **'4. Recruiters when you apply for jobs, authorities when required by law. We do not sell your personal data.'**
  String get infoSharingContent;

  /// No description provided for @dataRetentionContent.
  ///
  /// In en, this message translates to:
  /// **'5. Your information is stored as long as your account is active or until you request deletion.'**
  String get dataRetentionContent;

  /// No description provided for @dataControlDeletionContent.
  ///
  /// In en, this message translates to:
  /// **'6. You can manage your data in your account. To permanently delete your account and all data: Email: Info@jobsahi.com, Phone: 6262604110.'**
  String get dataControlDeletionContent;

  /// No description provided for @childrensPrivacyContent.
  ///
  /// In en, this message translates to:
  /// **'JobSahi is not intended for users under 16 years of age.'**
  String get childrensPrivacyContent;

  /// No description provided for @changesToPolicyContent.
  ///
  /// In en, this message translates to:
  /// **'This policy may be updated from time to time.'**
  String get changesToPolicyContent;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @contactContent.
  ///
  /// In en, this message translates to:
  /// **'For any questions, contact us: Email: Info@jobsahi.com, Phone: 6262604110'**
  String get contactContent;

  /// No description provided for @acceptanceOfTermsContent.
  ///
  /// In en, this message translates to:
  /// **'By accessing or using JobSahi, you agree to be bound by these Terms and Conditions.'**
  String get acceptanceOfTermsContent;

  /// No description provided for @descriptionOfServicesContent.
  ///
  /// In en, this message translates to:
  /// **'JobSahi provides a job portal platform including: job search and applications, resume upload and profile creation, and core recruiter communication.'**
  String get descriptionOfServicesContent;

  /// No description provided for @userAccountsContent.
  ///
  /// In en, this message translates to:
  /// **'You must provide accurate details, minimum age must be 16 years. You are responsible for your account activity and confidentiality.'**
  String get userAccountsContent;

  /// No description provided for @locationPermissionContent.
  ///
  /// In en, this message translates to:
  /// **'Location is used only when you allow GPS access, it is used only to detect current location for jobs near you.'**
  String get locationPermissionContent;

  /// No description provided for @userContentContent.
  ///
  /// In en, this message translates to:
  /// **'Resume/CV, profile image, achievement certificates, education and experience information. You retain ownership of uploaded content.'**
  String get userContentContent;

  /// No description provided for @jobApplicationsContent.
  ///
  /// In en, this message translates to:
  /// **'JobSahi does not guarantee employment. Recruiters are responsible for hiring decisions.'**
  String get jobApplicationsContent;

  /// No description provided for @privacyTermsContent.
  ///
  /// In en, this message translates to:
  /// **'Your information is handled according to our Privacy Policy.'**
  String get privacyTermsContent;

  /// No description provided for @dataDeletionTermsContent.
  ///
  /// In en, this message translates to:
  /// **'You may delete data from your profile or request full account deletion. Email: Info@jobsahi.com, Phone: 6262604110'**
  String get dataDeletionTermsContent;

  /// No description provided for @limitationOfLiabilityContent.
  ///
  /// In en, this message translates to:
  /// **'The platform is provided \'as is\' without warranties.'**
  String get limitationOfLiabilityContent;

  /// No description provided for @terminationContent.
  ///
  /// In en, this message translates to:
  /// **'Your account may be terminated for policy violations or misuse.'**
  String get terminationContent;

  /// No description provided for @governingLawContent.
  ///
  /// In en, this message translates to:
  /// **'These Terms are governed by the laws of India.'**
  String get governingLawContent;

  /// No description provided for @changesToTermsContent.
  ///
  /// In en, this message translates to:
  /// **'Terms may be updated from time to time.'**
  String get changesToTermsContent;

  /// No description provided for @optionAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get optionAll;

  /// No description provided for @optionFullTime.
  ///
  /// In en, this message translates to:
  /// **'Full-Time'**
  String get optionFullTime;

  /// No description provided for @optionPartTime.
  ///
  /// In en, this message translates to:
  /// **'Part-Time'**
  String get optionPartTime;

  /// No description provided for @optionInternship.
  ///
  /// In en, this message translates to:
  /// **'Internship'**
  String get optionInternship;

  /// No description provided for @optionRemote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get optionRemote;

  /// No description provided for @optionOnSite.
  ///
  /// In en, this message translates to:
  /// **'On-site'**
  String get optionOnSite;

  /// No description provided for @salaryRange1.
  ///
  /// In en, this message translates to:
  /// **'₹0 - ₹10K'**
  String get salaryRange1;

  /// No description provided for @salaryRange2.
  ///
  /// In en, this message translates to:
  /// **'₹10K - ₹15K'**
  String get salaryRange2;

  /// No description provided for @salaryRange3.
  ///
  /// In en, this message translates to:
  /// **'₹15K - ₹20K'**
  String get salaryRange3;

  /// No description provided for @salaryRange4.
  ///
  /// In en, this message translates to:
  /// **'₹20K - ₹30K'**
  String get salaryRange4;

  /// No description provided for @salaryRange5.
  ///
  /// In en, this message translates to:
  /// **'Above ₹30K'**
  String get salaryRange5;

  /// No description provided for @catElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get catElectrical;

  /// No description provided for @catMechanical.
  ///
  /// In en, this message translates to:
  /// **'Mechanical'**
  String get catMechanical;

  /// No description provided for @catWelding.
  ///
  /// In en, this message translates to:
  /// **'Welding'**
  String get catWelding;

  /// No description provided for @catMachining.
  ///
  /// In en, this message translates to:
  /// **'Machining'**
  String get catMachining;

  /// No description provided for @catTurning.
  ///
  /// In en, this message translates to:
  /// **'Turning'**
  String get catTurning;

  /// No description provided for @catWoodwork.
  ///
  /// In en, this message translates to:
  /// **'Woodwork'**
  String get catWoodwork;

  /// No description provided for @catPlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get catPlumbing;

  /// No description provided for @catDrafting.
  ///
  /// In en, this message translates to:
  /// **'Drafting'**
  String get catDrafting;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @dur1Month.
  ///
  /// In en, this message translates to:
  /// **'1 Month'**
  String get dur1Month;

  /// No description provided for @dur2Months.
  ///
  /// In en, this message translates to:
  /// **'2 Months'**
  String get dur2Months;

  /// No description provided for @dur3Months.
  ///
  /// In en, this message translates to:
  /// **'3 Months'**
  String get dur3Months;

  /// No description provided for @dur4Months.
  ///
  /// In en, this message translates to:
  /// **'4 Months'**
  String get dur4Months;

  /// No description provided for @dur5Months.
  ///
  /// In en, this message translates to:
  /// **'5 Months'**
  String get dur5Months;

  /// No description provided for @dur6Months.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get dur6Months;

  /// No description provided for @dur8Months.
  ///
  /// In en, this message translates to:
  /// **'8 Months'**
  String get dur8Months;

  /// No description provided for @dur10Months.
  ///
  /// In en, this message translates to:
  /// **'10 Months'**
  String get dur10Months;

  /// No description provided for @dur12Months.
  ///
  /// In en, this message translates to:
  /// **'12 Months'**
  String get dur12Months;

  /// No description provided for @selectOption.
  ///
  /// In en, this message translates to:
  /// **'Select {label}'**
  String selectOption(String label);

  /// No description provided for @cityPune.
  ///
  /// In en, this message translates to:
  /// **'Pune'**
  String get cityPune;

  /// No description provided for @cityNagpur.
  ///
  /// In en, this message translates to:
  /// **'Nagpur'**
  String get cityNagpur;

  /// No description provided for @cityMumbai.
  ///
  /// In en, this message translates to:
  /// **'Mumbai'**
  String get cityMumbai;

  /// No description provided for @cityDelhi.
  ///
  /// In en, this message translates to:
  /// **'Delhi'**
  String get cityDelhi;

  /// No description provided for @cityNoida.
  ///
  /// In en, this message translates to:
  /// **'Noida'**
  String get cityNoida;

  /// No description provided for @cityGurgaon.
  ///
  /// In en, this message translates to:
  /// **'Gurgaon'**
  String get cityGurgaon;

  /// No description provided for @cityBengaluru.
  ///
  /// In en, this message translates to:
  /// **'Bengaluru'**
  String get cityBengaluru;

  /// No description provided for @cityHyderabad.
  ///
  /// In en, this message translates to:
  /// **'Hyderabad'**
  String get cityHyderabad;

  /// No description provided for @cityChennai.
  ///
  /// In en, this message translates to:
  /// **'Chennai'**
  String get cityChennai;

  /// No description provided for @cityKolkata.
  ///
  /// In en, this message translates to:
  /// **'Kolkata'**
  String get cityKolkata;

  /// No description provided for @cityAhmedabad.
  ///
  /// In en, this message translates to:
  /// **'Ahmedabad'**
  String get cityAhmedabad;

  /// No description provided for @citySurat.
  ///
  /// In en, this message translates to:
  /// **'Surat'**
  String get citySurat;

  /// No description provided for @cityIndore.
  ///
  /// In en, this message translates to:
  /// **'Indore'**
  String get cityIndore;

  /// No description provided for @cityJaipur.
  ///
  /// In en, this message translates to:
  /// **'Jaipur'**
  String get cityJaipur;

  /// No description provided for @editSkills.
  ///
  /// In en, this message translates to:
  /// **'Edit Skills'**
  String get editSkills;

  /// No description provided for @editEducation.
  ///
  /// In en, this message translates to:
  /// **'Edit Education'**
  String get editEducation;

  /// No description provided for @editWorkExperience.
  ///
  /// In en, this message translates to:
  /// **'Edit Work Experience'**
  String get editWorkExperience;

  /// No description provided for @editGeneralInformation.
  ///
  /// In en, this message translates to:
  /// **'Edit General Information'**
  String get editGeneralInformation;

  /// No description provided for @editSocialLinks.
  ///
  /// In en, this message translates to:
  /// **'Edit Social Links'**
  String get editSocialLinks;

  /// No description provided for @editProfileInfo.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile Info'**
  String get editProfileInfo;

  /// No description provided for @editContactDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit Contact Details'**
  String get editContactDetails;

  /// No description provided for @editSection.
  ///
  /// In en, this message translates to:
  /// **'Edit Section'**
  String get editSection;

  /// No description provided for @noSkillsAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No skills added yet. Add your skills to improve your profile.'**
  String get noSkillsAddedYet;

  /// No description provided for @skillLabel.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get skillLabel;

  /// No description provided for @addSkill.
  ///
  /// In en, this message translates to:
  /// **'Add Skill'**
  String get addSkill;

  /// No description provided for @skillAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Skill already exists.'**
  String get skillAlreadyExists;

  /// No description provided for @companyAndPositionRequired.
  ///
  /// In en, this message translates to:
  /// **'Company and position are required.'**
  String get companyAndPositionRequired;

  /// No description provided for @qualificationAndInstituteRequired.
  ///
  /// In en, this message translates to:
  /// **'Qualification and institute are required.'**
  String get qualificationAndInstituteRequired;

  /// No description provided for @startDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDateLabel;

  /// No description provided for @endDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDateLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @cgpaPercentageLabel.
  ///
  /// In en, this message translates to:
  /// **'CGPA / Percentage'**
  String get cgpaPercentageLabel;

  /// No description provided for @experienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experienceLabel;

  /// No description provided for @deleteExperience.
  ///
  /// In en, this message translates to:
  /// **'Delete experience'**
  String get deleteExperience;

  /// No description provided for @deleteEducation.
  ///
  /// In en, this message translates to:
  /// **'Delete education'**
  String get deleteEducation;

  /// No description provided for @deleteSkill.
  ///
  /// In en, this message translates to:
  /// **'Delete skill'**
  String get deleteSkill;

  /// No description provided for @educationLabel.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get educationLabel;

  /// No description provided for @positionLabel.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get positionLabel;

  /// No description provided for @companyLabel.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get companyLabel;

  /// No description provided for @linkLabel.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get linkLabel;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @urlLabel.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get urlLabel;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'Title * (e.g., Portfolio, LinkedIn, GitHub)'**
  String get titleHint;

  /// No description provided for @certificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get certificates;

  /// No description provided for @viewJobDetails.
  ///
  /// In en, this message translates to:
  /// **'View Job Details'**
  String get viewJobDetails;

  /// No description provided for @featuredByJobsahi.
  ///
  /// In en, this message translates to:
  /// **'Featured by JobSahi'**
  String get featuredByJobsahi;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String daysLeft(int days);

  /// No description provided for @deadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadline;

  /// No description provided for @remote.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get remote;

  /// No description provided for @onSite.
  ///
  /// In en, this message translates to:
  /// **'On-site'**
  String get onSite;

  /// No description provided for @posted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get posted;

  /// No description provided for @experienceRequired.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experienceRequired;

  /// No description provided for @vacancies.
  ///
  /// In en, this message translates to:
  /// **'Vacancies'**
  String get vacancies;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get more;

  /// No description provided for @feed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feed;

  /// No description provided for @feedLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading feed…'**
  String get feedLoading;

  /// No description provided for @feedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No posts to show'**
  String get feedEmpty;

  /// No description provided for @feedDiscoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get feedDiscoverTitle;

  /// No description provided for @feedWatchNow.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get feedWatchNow;

  /// No description provided for @feedPopularVideos.
  ///
  /// In en, this message translates to:
  /// **'Popular videos'**
  String get feedPopularVideos;

  /// No description provided for @feedLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get feedLatest;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No feed posts yet'**
  String get feedEmptyTitle;

  /// No description provided for @feedEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh or check back later for new updates.'**
  String get feedEmptySubtitle;

  /// No description provided for @feedCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feedCategoryAll;

  /// No description provided for @feedSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search captions…'**
  String get feedSearchHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
