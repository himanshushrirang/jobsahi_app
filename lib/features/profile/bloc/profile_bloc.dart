import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'profile_event.dart';
import 'profile_state.dart';
import '../../../shared/data/user_data.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/services/location_service.dart';
import '../../../shared/services/app_preferences.dart';
import '../../../shared/services/profile_cache_service.dart';
import '../../../shared/services/file_upload_service.dart';
import '../../../shared/utils/file_picker_helper.dart';
import '../../../core/utils/network_error_helper.dart';
import '../../../core/utils/app_constants.dart';
import '../models/student_profile.dart';

/// Profile BLoC
/// Handles all profile-related business logic with proper caching
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ApiService _apiService = ApiService();
  final AppPreferences _appPreferences = AppPreferences.instance;
  final LocationService _locationService = LocationService.instance;
  final ProfileCacheService _cacheService = ProfileCacheService.instance;
  int _statusMessageCounter = 0;

  ProfileBloc() : super(const ProfileInitial()) {
    // Register event handlers
    on<LoadProfileDataEvent>(_onLoadProfileData);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<UpdateProfileImageEvent>(_onUpdateProfileImage);
    on<UpdateJobPreferencesEvent>(_onUpdateJobPreferences);
    on<UpdateSkillsEvent>(_onUpdateSkills);
    on<UpdateEducationEvent>(_onUpdateEducation);
    on<UpdateExperienceEvent>(_onUpdateExperience);
    on<DeleteExperienceEvent>(_onDeleteExperience);
    on<UpdateProfileHeaderInlineEvent>(_onInlineProfileHeaderUpdate);
    on<UpdateProfileResumeInlineEvent>(_onInlineResumeUpdate);
    on<UpdateProfileContactInlineEvent>(_onInlineContactUpdate);
    on<UpdateProfileGeneralInfoInlineEvent>(_onInlineGeneralInfoUpdate);
    on<UpdateProfileSocialLinksInlineEvent>(_onInlineSocialLinksUpdate);
    on<UpdateProfileCertificatesInlineEvent>(_onInlineCertificatesUpdate);
    on<UpdateProfileSkillsInlineEvent>(_onInlineSkillsUpdate);
    on<UpdateProfileExperienceListEvent>(_onInlineExperienceUpdate);
    on<UpdateProfileEducationListEvent>(_onInlineEducationUpdate);
    on<RefreshProfileDataEvent>(_onRefreshProfileData);
    on<ToggleSectionEvent>(_onToggleSection);
    on<DeleteCertificateEvent>(_onDeleteCertificate);
    on<UploadProfileImageEvent>(_onUploadProfileImage);
    on<RemoveProfileImageEvent>(_onRemoveProfileImage);
    on<UpdateProfileBuilderNameEvent>(_onUpdateProfileBuilderName);
    on<UpdateProfileBuilderMobileEvent>(_onUpdateProfileBuilderMobile);
    on<UpdateProfileBuilderGenderEvent>(_onUpdateProfileBuilderGender);
    on<UpdateProfileBuilderDobEvent>(_onUpdateProfileBuilderDob);
    on<ToggleProfileBuilderLanguageEvent>(_onToggleProfileBuilderLanguage);
    on<AddProfileBuilderSkillEvent>(_onAddProfileBuilderSkill);
    on<RemoveProfileBuilderSkillEvent>(_onRemoveProfileBuilderSkill);
    on<UpdateProfileBuilderSkillsEvent>(_onUpdateProfileBuilderSkills);
    on<UpdateProfileBuilderEducationEvent>(_onUpdateProfileBuilderEducation);
    on<UpdateProfileBuilderExperienceLevelEvent>(
      _onUpdateProfileBuilderExperienceLevel,
    );
    on<UpdateProfileBuilderWorkExperienceEvent>(
      _onUpdateProfileBuilderWorkExperience,
    );

    on<UpdateProfileBuilderResumeEvent>(_onUpdateProfileBuilderResume);
    on<ToggleProfileBuilderRoleEvent>(_onToggleProfileBuilderRole);
    on<UpdateProfileBuilderRolesEvent>(_onUpdateProfileBuilderRoles);
    on<UpdateProfileBuilderCompanyTypeEvent>(
      _onUpdateProfileBuilderCompanyType,
    );
    on<UpdateProfileBuilderPreferredCityEvent>(
      _onUpdateProfileBuilderPreferredCity,
    );
    on<UpdateProfileBuilderPreferredLocalityEvent>(
      _onUpdateProfileBuilderPreferredLocality,
    );
    on<SubmitProfileBuilderEvent>(_onSubmitProfileBuilder);
    on<InitializeProfileBuilderEvent>(_onInitializeProfileBuilder);
    on<ResetProfileSessionEvent>(_onResetProfileSession);
    on<UpdateSelectedTradeEvent>(_onUpdateSelectedTrade);
    on<UpdateSelectedStateEvent>(_onUpdateSelectedState);
    on<UpdateSelectedCityEvent>(_onUpdateSelectedCity);
    on<UpdateSelectedSalaryRangeEvent>(_onUpdateSelectedSalaryRange);
    on<UpdateAvailabilityEvent>(_onUpdateAvailability);
    on<ToggleJobSectorEvent>(_onToggleJobSector);
    on<ToggleJobTypeEvent>(_onToggleJobType);
    on<AddSkillEvent>(_onAddSkill);
    on<RemoveSkillEvent>(_onRemoveSkill);
    on<UpdateSearchQueryEvent>(_onUpdateSearchQuery);
    on<SelectLocationEvent>(_onSelectLocation);
    on<RequestLocationPermissionEvent>(_onRequestLocationPermission);
    on<LocationPermissionGrantedEvent>(_onLocationPermissionGranted);
    on<LocationPermissionDeniedEvent>(_onLocationPermissionDenied);
    on<ChangeJobStatusTabEvent>(_onChangeJobStatusTab);
    on<UpdateProfileEditFormEvent>(_onUpdateProfileEditForm);
    on<SaveProfileChangesEvent>(_onSaveProfileChanges);
    on<UpdateSkillsListEvent>(_onUpdateSkillsList);
    on<SaveSkillsChangesEvent>(_onSaveSkillsChanges);
    on<UploadResumeEvent>(_onUploadResume);
    on<UploadCertificateEvent>(_onUploadCertificate);
  }

  /// Handle load profile data with caching support
  Future<void> _onLoadProfileData(
    LoadProfileDataEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      // Initialize cache service
      await _cacheService.initialize();
      final currentUserId = (await _appPreferences.getUserId())?.trim();

      // Check cache first (unless force refresh)
      Map<String, dynamic>? cachedData;
      bool useCache = false;

      if (!event.forceRefresh) {
        final isCacheValid = await _cacheService.isCacheValid(
          maxAgeHours: 24,
          currentBaseUrl: AppConstants.baseUrl,
          currentUserId: currentUserId,
        );
        debugPrint('🔵 [ProfileBloc] Cache valid check: $isCacheValid');
        debugPrint('🔵 [ProfileBloc] Current BaseUrl: ${AppConstants.baseUrl}');
        if (isCacheValid) {
          cachedData = await _cacheService.getProfileDataForUser(currentUserId);
          debugPrint(
            '🔵 [ProfileBloc] Cached data exists: ${cachedData != null && cachedData.isNotEmpty}',
          );
          if (cachedData != null && cachedData.isNotEmpty) {
            // Check if cache has resume/certificates - if not, force API call
            final hasResume =
                cachedData['resumeDownloadUrl'] != null &&
                cachedData['resumeDownloadUrl'].toString().isNotEmpty;
            final hasCertificates =
                cachedData['certificates'] != null &&
                (cachedData['certificates'] as List).isNotEmpty;

            debugPrint(
              '🔵 [ProfileBloc] Cache check - Resume: $hasResume, Certificates: $hasCertificates',
            );

            // If cache doesn't have resume/certificates, don't use cache - fetch from API
            if (!hasResume && !hasCertificates) {
              debugPrint(
                '⚠️ [ProfileBloc] Cache missing resume/certificates - forcing API call',
              );
              useCache = false;
            } else {
              useCache = true;
              debugPrint('✅ [ProfileBloc] Using cached profile data');
            }

            // Emit cached data immediately
            emit(
              ProfileDetailsLoaded(
                userProfile: Map<String, dynamic>.from(
                  cachedData['userProfile'] ?? {},
                ),
                skills: List<String>.from(cachedData['skills'] ?? []),
                education: List<Map<String, dynamic>>.from(
                  cachedData['education'] ?? [],
                ),
                experience: List<Map<String, dynamic>>.from(
                  cachedData['experience'] ?? [],
                ),
                jobPreferences: Map<String, dynamic>.from(
                  cachedData['jobPreferences'] ?? {},
                ),
                sectionExpansionStates: {
                  'profile': false,
                  'summary': false,
                  'education': false,
                  'skills': false,
                  'experience': false,
                  'resume': false,
                  'certificates': false,
                  'contact': false,
                  'general_info': false,
                  'social': false,
                },
                certificates: List<Map<String, dynamic>>.from(
                  cachedData['certificates'] ?? [],
                ),
                profileImagePath: cachedData['profileImagePath'],
                profileImageName: cachedData['profileImageName'],
                resumeFileName: cachedData['resumeFileName'],
                lastResumeUpdatedDate: cachedData['lastResumeUpdatedDate'],
                resumeFileSize: cachedData['resumeFileSize'] ?? 0,
                resumeDownloadUrl: cachedData['resumeDownloadUrl'],
                isSyncing: false,
                statusMessage: null,
                statusIsError: false,
                statusMessageKey: 0,
              ),
            );
          }
        }
      }

      // If force refresh or no cache, show loading
      if (event.forceRefresh || !useCache) {
        debugPrint(
          '🔵 [ProfileBloc] Will call API (forceRefresh: ${event.forceRefresh}, useCache: $useCache)',
        );
        emit(const ProfileLoading());
      } else {
        debugPrint('⚠️ [ProfileBloc] Skipping API call - using cache');
      }

      // Initialize default values
      var userProfile = Map<String, dynamic>.from(UserData.currentUser);
      var skills = List<String>.from(UserData.currentUser['skills'] ?? []);
      var education = <Map<String, dynamic>>[];
      var experience = <Map<String, dynamic>>[];
      var jobPreferences = <String, dynamic>{
        'preferredJobTypes': UserData.currentUser['preferredJobTypes'] ?? [],
        'preferredLocation': UserData.currentUser['preferredLocation'] ?? '',
        'expectedSalary': UserData.currentUser['expectedSalary'] ?? '',
      };
      var certificates = <Map<String, dynamic>>[];

      String? profileImagePath = userProfile['profileImage'] as String?;
      String? profileImageName;
      String? resumeFileName = userProfile['resume_file_name'] as String?;
      String? lastResumeUpdatedDate =
          userProfile['resume_last_updated'] as String?;
      String? resumeDownloadUrl;
      final resumeFileSizeRaw = userProfile['resume_file_size'];
      var resumeFileSize = 0;
      if (resumeFileSizeRaw is num) {
        resumeFileSize = resumeFileSizeRaw.toInt();
      } else if (resumeFileSizeRaw is String) {
        final parsedSize = int.tryParse(resumeFileSizeRaw);
        if (parsedSize != null) {
          resumeFileSize = parsedSize;
        }
      }
      var loadedFromApi = false;

      try {
        debugPrint('🔵 [ProfileBloc] Calling getStudentProfile API...');
        debugPrint(
          '🔵 [ProfileBloc] API Endpoint: ${AppConstants.baseUrl}${AppConstants.studentProfileEndpoint}',
        );
        debugPrint('🔵 [ProfileBloc] Making GET request...');

        final studentProfileResponse = await _apiService.getStudentProfile();

        debugPrint('✅ [ProfileBloc] API call successful!');
        debugPrint('✅ [ProfileBloc] Response received');
        final profiles = studentProfileResponse.data.profiles;

        if (profiles.isNotEmpty) {
          final StudentProfile profile = profiles.first;

          debugPrint(
            '🔵 [ProfileBloc] Profile fetched for user_id: ${profile.userId}',
          );

          // Skills are now a List<String>
          skills = profile.professionalInfo.skills;

          // Parse experience - new structure
          experience = profile.professionalInfo.experience
              .map(
                (exp) => {
                  'company': exp.companyName,
                  'position': exp.position,
                  'startDate': exp.startDate,
                  'endDate': exp.endDate.isEmpty ? 'Present' : exp.endDate,
                  'companyLocation': exp.companyLocation ?? '',
                  'description': exp.description ?? '',
                },
              )
              .toList();

          // Parse education - new structure
          education = profile.professionalInfo.education
              .map(
                (edu) => {
                  'qualification': edu.qualification,
                  'institute': edu.institute,
                  'startYear': edu.startYear,
                  'endYear': edu.endYear,
                  'isPursuing': edu.isPursuing,
                  'pursuingYear': edu.pursuingYear,
                  'cgpa': edu.cgpa,
                },
              )
              .toList();

          // Parse projects
          final parsedProjects = profile.professionalInfo.projects
              .map((project) => {'name': project.name, 'link': project.link})
              .where(
                (project) =>
                    (project['name'] as String).isNotEmpty ||
                    (project['link'] as String).isNotEmpty,
              )
              .toList();

          // Parse social links - NEW STRUCTURE: Array of objects with title and profile_url
          // Backend sends: [{"title": "Portfolio", "profile_url": "https://..."}, ...]
          final socialLinksList = profile.socialLinks;
          debugPrint(
            '🟢 [ProfileBloc] Parsed ${socialLinksList.length} social links from API',
          );

          // Also extract individual links for backward compatibility with UI
          // NOTE: These individual fields are for UI display only, not for API payload
          String? portfolioLink;
          String? linkedinUrl;
          String? githubUrl;
          String? twitterUrl;

          for (final link in socialLinksList) {
            final title = link.title.toLowerCase();
            if (title.contains('portfolio')) {
              portfolioLink = link.profileUrl;
            } else if (title.contains('linkedin')) {
              linkedinUrl = link.profileUrl;
            } else if (title.contains('github')) {
              githubUrl = link.profileUrl;
            } else if (title.contains('twitter')) {
              twitterUrl = link.profileUrl;
            }
          }

          final jobType = profile.professionalInfo.jobType;
          final normalizedJobTypes = jobType.isNotEmpty
              ? <String>[jobType]
              : <String>[];

          final resumePath = profile.documents.resume;
          resumeFileName = (resumePath != null && resumePath.isNotEmpty)
              ? resumePath.split('/').last
              : null;
          lastResumeUpdatedDate = null; // API doesn't provide this
          resumeFileSize = 0;
          resumeDownloadUrl = (resumePath != null && resumePath.isNotEmpty)
              ? resumePath
              : null;

          debugPrint('📄 [ProfileBloc] Resume Path: $resumePath');
          debugPrint(
            '📄 [ProfileBloc] Resume Download URL: $resumeDownloadUrl',
          );
          debugPrint('📄 [ProfileBloc] Resume File Name: $resumeFileName');

          certificates = [];

          // Process certificates - now it's a List<Certificate>
          final certificatesList = profile.documents.certificates;
          debugPrint(
            '📜 [ProfileBloc] Certificates List Length: ${certificatesList.length}',
          );
          debugPrint('📜 [ProfileBloc] Certificates List: $certificatesList');

          if (certificatesList.isNotEmpty) {
            for (var cert in certificatesList) {
              debugPrint(
                '📜 [ProfileBloc] Processing Certificate: ${cert.name} - ${cert.url}',
              );
              certificates.add({
                'name': cert.name,
                'type': 'Certificate',
                'uploadDate': cert.uploadedAt ?? '',
                'size': 0,
                'extension': cert.name.split('.').last,
                'path': cert.url,
                'url': cert.url, // Add URL for direct access
              });
            }
          }

          debugPrint(
            '📜 [ProfileBloc] Final Certificates Count: ${certificates.length}',
          );
          debugPrint('📜 [ProfileBloc] Final Certificates: $certificates');

          // Contact info
          final contactEmail = profile.contactInfo?.contactEmail ?? '';
          final contactPhone = profile.contactInfo?.contactPhone ?? '';
          final primaryPhone = profile.personalInfo.phoneNumber.trim();
          final resolvedPhone = primaryPhone.isNotEmpty
              ? primaryPhone
              : contactPhone.trim();

          // Fix: If bio is same as user name (backend default), set it to empty
          final bioValue = profile.additionalInfo.bio.trim();
          final userName = profile.personalInfo.userName.trim();
          final finalBio = (bioValue == userName || bioValue.isEmpty)
              ? ''
              : bioValue;

          // Get profile image from documents or personal_info
          final profileImageUrl =
              profile.documents.profileImage ??
              profile.personalInfo.profileImage;

          profileImagePath = profileImageUrl?.isNotEmpty == true
              ? profileImageUrl
              : null;
          profileImageName = profileImagePath != null
              ? profileImagePath.split('/').last
              : null;

          // ✅ Get name and email from API, fallback to AppPreferences if empty
          // This ensures Google/LinkedIn login data is always displayed
          String? apiName = profile.personalInfo.userName.trim();
          String? apiEmail = profile.personalInfo.email.trim();

          // Fallback to AppPreferences if API doesn't provide name/email
          if (apiName.isEmpty) {
            apiName = await _appPreferences.getUserName();
            debugPrint(
              '⚠️ [ProfileBloc] Name empty in API, using AppPreferences: $apiName',
            );
          }
          if (apiEmail.isEmpty) {
            apiEmail = await _appPreferences.getUserEmail();
            debugPrint(
              '⚠️ [ProfileBloc] Email empty in API, using AppPreferences: $apiEmail',
            );
          }

          userProfile = {
            'id': profile.userId.toString(),
            'name': apiName ?? '',
            'email': apiEmail ?? '',
            'phone': resolvedPhone,
            'phone_number': resolvedPhone,
            'contactEmail': contactEmail,
            'contactPhone': contactPhone,
            'contact_phone': contactPhone,
            'location': profile.personalInfo.location,
            'gender': profile.personalInfo.gender,
            'dateOfBirth': profile.personalInfo.dateOfBirth,
            'bio': finalBio,
            'profileImage': profileImagePath,
            'portfolioLink': portfolioLink ?? '',
            'linkedinUrl': linkedinUrl ?? '',
            'githubUrl': githubUrl ?? '',
            'twitterUrl': twitterUrl ?? '',
            'aadharNumber': profile.documents.aadharNumber,
            'languages': profile.professionalInfo.languages,
            'jobType': profile.professionalInfo.jobType,
            'trade': profile.professionalInfo.trade,
            'latitude': profile.personalInfo.latitude,
            'longitude': profile.personalInfo.longitude,
            'projects': parsedProjects,
            'socialLinks': socialLinksList
                .map((l) => {'title': l.title, 'profile_url': l.profileUrl})
                .toList(),
            'studentUniqueId': profile.academicInfo.studentUniqueId,
            'department': profile.academicInfo.department,
            'course': profile.academicInfo.course,
            'batch': profile.academicInfo.batch,
            'section': profile.academicInfo.section,
            'enrollmentNumber': profile.academicInfo.enrollmentNumber,
            'cgpa': education.isNotEmpty ? education.first['cgpa'] : null,
          };

          jobPreferences = {
            'preferredJobTypes': normalizedJobTypes,
            'preferredLocation': profile.personalInfo.location,
            'expectedSalary': 'Not specified',
          };

          debugPrint(
            '✅ [ProfileBloc] Profile data loaded successfully from API',
          );
          debugPrint('🔵 [ProfileBloc] Skills count: ${skills.length}');
          debugPrint('🔵 [ProfileBloc] Experience count: ${experience.length}');
          loadedFromApi = true;

          // Store in cache after successful API load
          await _cacheService.storeProfileData(
            userProfile: userProfile,
            skills: skills,
            education: education,
            experience: experience,
            jobPreferences: jobPreferences,
            certificates: certificates,
            profileImagePath: profileImagePath,
            profileImageName: profileImageName,
            resumeFileName: resumeFileName,
            lastResumeUpdatedDate: lastResumeUpdatedDate,
            resumeFileSize: resumeFileSize,
            resumeDownloadUrl: resumeDownloadUrl,
            baseUrl: AppConstants.baseUrl,
            userId: currentUserId,
          );
          debugPrint('✅ [ProfileBloc] Profile data cached successfully');
        } else {
          debugPrint('⚠️ [ProfileBloc] API returned an empty profile list');
        }
      } catch (e, stackTrace) {
        debugPrint('🔴 [ProfileBloc] API call failed, using fallback data');
        debugPrint('🔴 [ProfileBloc] Error Type: ${e.runtimeType}');
        debugPrint('🔴 [ProfileBloc] Error: $e');
        debugPrint('🔴 [ProfileBloc] Error Message: ${e.toString()}');
        debugPrint('🔴 [ProfileBloc] StackTrace: $stackTrace');

        // Check if it's a network error
        if (e.toString().contains('SocketException') ||
            e.toString().contains('Failed host lookup') ||
            e.toString().contains('Connection refused')) {
          debugPrint('🔴 [ProfileBloc] Network Error Detected!');
        }

        // Check if it's an authentication error
        if (e.toString().contains('401') ||
            e.toString().contains('Unauthorized') ||
            e.toString().contains('not authenticated')) {
          debugPrint('🔴 [ProfileBloc] Authentication Error Detected!');
        }
      }

      final sectionExpansionStates = {
        'profile': false,
        'summary': false,
        'education': false,
        'skills': false,
        'experience': false,
        'resume': false,
        'certificates': false,
        'contact': false,
        'general_info': false,
        'academic_info': true,
        'social': false,
      };

      if (!loadedFromApi) {
        debugPrint('⚠️ [ProfileBloc] Loading mock/dummy data as fallback');
      }

      userProfile.putIfAbsent('latitude', () => 0.0);
      userProfile.putIfAbsent('longitude', () => 0.0);
      userProfile.putIfAbsent('projects', () => <Map<String, dynamic>>[]);

      // ✅ Final fallback to AppPreferences for name and email if they're missing or empty
      // This ensures Google/LinkedIn login data is always displayed even if API fails
      final storedName = await _appPreferences.getUserName();
      final storedEmail = await _appPreferences.getUserEmail();

      if ((userProfile['name'] == null ||
              (userProfile['name'] as String).isEmpty) &&
          storedName != null &&
          storedName.isNotEmpty) {
        userProfile['name'] = storedName;
        debugPrint(
          '✅ [ProfileBloc] Using name from AppPreferences: $storedName',
        );
      }

      if ((userProfile['email'] == null ||
              (userProfile['email'] as String).isEmpty) &&
          storedEmail != null &&
          storedEmail.isNotEmpty) {
        userProfile['email'] = storedEmail;
        debugPrint(
          '✅ [ProfileBloc] Using email from AppPreferences: $storedEmail',
        );
      }

      // Store in cache if loaded from API (even if it failed, store what we have)
      if (loadedFromApi || event.forceRefresh) {
        await _cacheService.storeProfileData(
          userProfile: userProfile,
          skills: skills,
          education: education,
          experience: experience,
          jobPreferences: jobPreferences,
          certificates: certificates,
          profileImagePath: profileImagePath,
          profileImageName: profileImageName,
          resumeFileName: resumeFileName,
          lastResumeUpdatedDate: lastResumeUpdatedDate,
          resumeFileSize: resumeFileSize,
          resumeDownloadUrl: resumeDownloadUrl,
          baseUrl: AppConstants.baseUrl,
          userId: currentUserId,
        );
      }

      // Only emit if we're not using cached data (already emitted above)
      if (!useCache || event.forceRefresh) {
        emit(
          ProfileDetailsLoaded(
            userProfile: userProfile,
            skills: skills,
            education: education,
            experience: experience,
            jobPreferences: jobPreferences,
            sectionExpansionStates: sectionExpansionStates,
            certificates: certificates,
            profileImagePath: profileImagePath,
            profileImageName: profileImageName,
            resumeFileName: resumeFileName,
            lastResumeUpdatedDate: lastResumeUpdatedDate,
            resumeFileSize: resumeFileSize,
            resumeDownloadUrl: resumeDownloadUrl,
            isSyncing: false,
            statusMessage: null,
            statusIsError: false,
            statusMessageKey: 0,
          ),
        );
      }
    } catch (e) {
      _handleError(e, emit, defaultMessage: 'Failed to load profile');
    }
  }

  /// Handle update profile
  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(const ProfileLoading());

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Update mock data (Note: In real app, this would be an API call)
      // UserData.currentUser = updatedProfile; // This is const, so we can't modify it

      emit(ProfileUpdateSuccess(message: 'Profile updated successfully'));
    } catch (e) {
      _handleError(e, emit, defaultMessage: 'Failed to update profile');
    }
  }

  /// Handle update profile image
  Future<void> _onUpdateProfileImage(
    UpdateProfileImageEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(const ProfileLoading());

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Update mock data (Note: In real app, this would be an API call)
      // UserData.currentUser = updatedProfile; // This is const, so we can't modify it

      emit(ProfileImageUpdateSuccess(imagePath: event.imagePath));
    } catch (e) {
      _handleError(e, emit, defaultMessage: 'Failed to update profile image');
    }
  }

  /// Handle update job preferences
  Future<void> _onUpdateJobPreferences(
    UpdateJobPreferencesEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(const ProfileLoading());

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Update mock data (Note: In real app, this would be an API call)
      // UserData.jobPreferences = updatedPreferences; // This is const, so we can't modify it

      emit(
        JobPreferencesUpdateSuccess(
          message: 'Job preferences updated successfully',
        ),
      );
    } catch (e) {
      emit(
        ProfileError(
          message: 'Failed to update job preferences: ${e.toString()}',
        ),
      );
    }
  }

  /// Handle update skills
  Future<void> _onUpdateSkills(
    UpdateSkillsEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(const ProfileLoading());

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Update skills (Note: In real app, this would be an API call)
      // UserData.userSkills = event.skills; // This is const, so we can't modify it

      emit(SkillsUpdateSuccess(skills: event.skills));
    } catch (e) {
      _handleError(e, emit, defaultMessage: 'Failed to update skills');
    }
  }

  /// Handle update education
  Future<void> _onUpdateEducation(
    UpdateEducationEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(const ProfileLoading());

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Add education (Note: In real app, this would be an API call)
      // UserData.userEducation.add(newEducation); // This is const, so we can't modify it

      emit(EducationUpdateSuccess(message: 'Education updated successfully'));
    } catch (e) {
      _handleError(e, emit, defaultMessage: 'Failed to update education');
    }
  }

  /// Handle update experience
  Future<void> _onUpdateExperience(
    UpdateExperienceEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(const ProfileLoading());

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Add experience (Note: In real app, this would be an API call)
      // UserData.userExperience.add(newExperience); // This is const, so we can't modify it

      emit(ExperienceUpdateSuccess(message: 'Experience updated successfully'));
    } catch (e) {
      _handleError(e, emit, defaultMessage: 'Failed to update experience');
    }
  }

  /// Handle delete experience
  Future<void> _onDeleteExperience(
    DeleteExperienceEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(const ProfileLoading());

      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 500));

      // Delete experience (Note: In real app, this would be an API call)
      // if (event.index >= 0 && event.index < UserData.userExperience.length) {
      //   UserData.userExperience.removeAt(event.index);
      // }

      emit(ExperienceUpdateSuccess(message: 'Experience deleted successfully'));
    } catch (e) {
      _handleError(e, emit, defaultMessage: 'Failed to delete experience');
    }
  }

  /// Handle refresh profile data (force reload from API)
  Future<void> _onRefreshProfileData(
    RefreshProfileDataEvent event,
    Emitter<ProfileState> emit,
  ) async {
    // Force refresh - clear cache and reload from API
    await _cacheService.clearCache();
    add(const LoadProfileDataEvent(forceRefresh: true));
  }

  /// Handle toggle section expand/collapse
  // void _onToggleSection(ToggleSectionEvent event, Emitter<ProfileState> emit) {
  //   if (state is ProfileDetailsLoaded) {
  //     final currentState = state as ProfileDetailsLoaded;
  //     final updatedExpansionStates = Map<String, bool>.from(
  //       currentState.sectionExpansionStates,
  //     );
  //     updatedExpansionStates[event.section] =
  //         !(updatedExpansionStates[event.section] ?? false);

  //     emit(
  //       currentState.copyWith(sectionExpansionStates: updatedExpansionStates),
  //     );
  //   }
  // }
  void _onToggleSection(ToggleSectionEvent event, Emitter<ProfileState> emit) {
    if (state is ProfileDetailsLoaded) {
      final currentState = state as ProfileDetailsLoaded;

      final updatedExpansionStates = <String, bool>{};

      for (final key in currentState.sectionExpansionStates.keys) {
        updatedExpansionStates[key] = false;
      }

      final wasOpen =
          currentState.sectionExpansionStates[event.section] ?? false;

      updatedExpansionStates[event.section] = !wasOpen;

      emit(
        currentState.copyWith(sectionExpansionStates: updatedExpansionStates),
      );
    }
  }

  Future<void> _onInlineProfileHeaderUpdate(
    UpdateProfileHeaderInlineEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is! ProfileDetailsLoaded) {
      return;
    }
    final currentState = state as ProfileDetailsLoaded;
    final updatedProfile = Map<String, dynamic>.from(currentState.userProfile);

    // Ensure correct field mapping - name goes to name, bio goes to bio
    updatedProfile['name'] = event.name.trim();
    updatedProfile['email'] = event.email.trim();
    updatedProfile['phone'] = event.phone.trim();
    updatedProfile['location'] = event.location.trim();
    // Only update bio if it's provided (can be null to clear it)
    if (event.bio != null) {
      updatedProfile['bio'] = event.bio!.trim();
    } else {
      updatedProfile['bio'] = null;
    }

    var updatedEducation =
        List<Map<String, dynamic>>.from(currentState.education);
    if (event.cgpa != null) {
      final cgpaValue = event.cgpa!.trim();
      updatedProfile['cgpa'] = cgpaValue.isNotEmpty ? cgpaValue : null;
      if (updatedEducation.isEmpty) {
        updatedEducation = [
          {
            'qualification': '',
            'institution': '',
            'year': '',
            'cgpa': cgpaValue.isNotEmpty ? cgpaValue : null,
          },
        ];
      } else {
        updatedEducation[0] = Map<String, dynamic>.from(updatedEducation[0])
          ..['cgpa'] = cgpaValue.isNotEmpty ? cgpaValue : null;
      }
    }

    // Debug: Verify values are correct
    debugPrint('🔵 [ProfileBloc] Updating profile header:');
    debugPrint('   name: ${updatedProfile['name']}');
    debugPrint('   email: ${updatedProfile['email']}');
    debugPrint('   phone: ${updatedProfile['phone']}');
    debugPrint('   location: ${updatedProfile['location']}');
    debugPrint('   bio: ${updatedProfile['bio']}');
    debugPrint('   cgpa: ${updatedProfile['cgpa']}');

    await _applyLocationCoordinates(updatedProfile);

    final updatedState = currentState.copyWith(
      userProfile: updatedProfile,
      education: updatedEducation,
    );
    await _syncProfileWithServer(updatedState, emit, source: 'profile_header');
  }

  Future<void> _onInlineResumeUpdate(
    UpdateProfileResumeInlineEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is ProfileDetailsLoaded) {
      final currentState = state as ProfileDetailsLoaded;
      final sanitizedName = event.fileName.trim();
      final sanitizedDate = event.lastUpdated?.trim() ?? '';
      final sanitizedUrl = event.downloadUrl?.trim() ?? '';

      final updatedCertificates =
          List<Map<String, dynamic>>.from(currentState.certificates)
            ..removeWhere(
              (cert) =>
                  (cert['type'] ?? '').toString().toLowerCase() == 'resume',
            );

      final updatedState = currentState.copyWith(
        resumeFileName: sanitizedName.isNotEmpty ? sanitizedName : null,
        lastResumeUpdatedDate: sanitizedDate.isNotEmpty ? sanitizedDate : null,
        resumeDownloadUrl: sanitizedUrl.isNotEmpty ? sanitizedUrl : null,
        certificates: updatedCertificates,
      );

      emit(updatedState);

      // Update cache
      await _updateCacheFromState(updatedState);
    }
  }

  Future<void> _onInlineContactUpdate(
    UpdateProfileContactInlineEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is! ProfileDetailsLoaded) {
      return;
    }
    final currentState = state as ProfileDetailsLoaded;
    final updatedProfile = Map<String, dynamic>.from(currentState.userProfile);

    updatedProfile['email'] = event.email;
    updatedProfile['phone'] = event.phone;
    updatedProfile['location'] = event.location;

    final gender = event.gender?.trim() ?? '';
    updatedProfile['gender'] = gender.isNotEmpty ? gender : null;

    final dob = event.dateOfBirth?.trim() ?? '';
    updatedProfile['dateOfBirth'] = dob.isNotEmpty ? dob : null;

    // Update contact_info fields
    final contactEmail = event.contactEmail?.trim() ?? '';
    updatedProfile['contactEmail'] = contactEmail.isNotEmpty
        ? contactEmail
        : null;

    final contactPhone = event.contactPhone?.trim() ?? '';
    updatedProfile['contactPhone'] = contactPhone.isNotEmpty
        ? contactPhone
        : null;

    await _applyLocationCoordinates(updatedProfile);

    final updatedState = currentState.copyWith(userProfile: updatedProfile);
    await _syncProfileWithServer(updatedState, emit, source: 'contact');
  }

  Future<void> _onInlineGeneralInfoUpdate(
    UpdateProfileGeneralInfoInlineEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is! ProfileDetailsLoaded) {
      debugPrint(
        '⚠️ [ProfileBloc] _onInlineGeneralInfoUpdate: State is not ProfileDetailsLoaded',
      );
      return;
    }
    final currentState = state as ProfileDetailsLoaded;
    final updatedProfile = Map<String, dynamic>.from(currentState.userProfile);

    // Update gender
    final gender = event.gender?.trim() ?? '';
    updatedProfile['gender'] = gender.isNotEmpty ? gender : null;

    // Update date of birth
    final dob = event.dateOfBirth?.trim() ?? '';
    updatedProfile['dateOfBirth'] = dob.isNotEmpty ? dob : null;

    // Update languages - already a List<String> from event
    updatedProfile['languages'] = List<String>.from(event.languages);

    // Update aadhar number
    final aadhar = event.aadharNumber?.trim() ?? '';
    updatedProfile['aadharNumber'] = aadhar.isNotEmpty ? aadhar : null;

    debugPrint('🟢 [ProfileBloc] _onInlineGeneralInfoUpdate: Updating profile');
    debugPrint('   Gender: ${updatedProfile['gender']}');
    debugPrint('   DateOfBirth: ${updatedProfile['dateOfBirth']}');
    debugPrint('   Languages: ${updatedProfile['languages']}');
    debugPrint('   AadharNumber: ${updatedProfile['aadharNumber']}');

    final updatedState = currentState.copyWith(userProfile: updatedProfile);
    await _syncProfileWithServer(updatedState, emit, source: 'general_info');
  }

  Future<void> _onInlineSocialLinksUpdate(
    UpdateProfileSocialLinksInlineEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is! ProfileDetailsLoaded) {
      return;
    }
    final currentState = state as ProfileDetailsLoaded;
    final updatedProfile = Map<String, dynamic>.from(currentState.userProfile);

    // Update social links array
    updatedProfile['socialLinks'] = event.socialLinks;

    // Also update individual fields for backward compatibility with UI
    String? portfolioLink;
    String? linkedinUrl;
    String? githubUrl;
    String? twitterUrl;

    for (final link in event.socialLinks) {
      final title = (link['title']?.toString() ?? '').toLowerCase();
      final url = link['profile_url']?.toString() ?? '';
      if (title.contains('portfolio')) {
        portfolioLink = url;
      } else if (title.contains('linkedin')) {
        linkedinUrl = url;
      } else if (title.contains('github')) {
        githubUrl = url;
      } else if (title.contains('twitter')) {
        twitterUrl = url;
      }
    }

    updatedProfile['portfolioLink'] = portfolioLink;
    updatedProfile['linkedinUrl'] = linkedinUrl;
    updatedProfile['githubUrl'] = githubUrl;
    updatedProfile['twitterUrl'] = twitterUrl;

    final updatedState = currentState.copyWith(userProfile: updatedProfile);
    await _syncProfileWithServer(updatedState, emit, source: 'social_links');
  }

  void _onInlineCertificatesUpdate(
    UpdateProfileCertificatesInlineEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is ProfileDetailsLoaded) {
      final currentState = state as ProfileDetailsLoaded;
      emit(currentState.copyWith(certificates: event.certificates));
    }
  }

  Future<void> _onInlineSkillsUpdate(
    UpdateProfileSkillsInlineEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is! ProfileDetailsLoaded) {
      return;
    }
    final currentState = state as ProfileDetailsLoaded;
    final updatedState = currentState.copyWith(skills: event.skills);

    await _syncProfileWithServer(updatedState, emit, source: 'skills');
  }

  Future<void> _onInlineExperienceUpdate(
    UpdateProfileExperienceListEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is! ProfileDetailsLoaded) {
      return;
    }
    final currentState = state as ProfileDetailsLoaded;
    final updatedState = currentState.copyWith(experience: event.experience);

    await _syncProfileWithServer(updatedState, emit, source: 'experience');
  }

  Future<void> _onInlineEducationUpdate(
    UpdateProfileEducationListEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is! ProfileDetailsLoaded) {
      return;
    }
    final currentState = state as ProfileDetailsLoaded;
    final updatedState = currentState.copyWith(education: event.education);

    await _syncProfileWithServer(updatedState, emit, source: 'education');
  }

  Future<void> _applyLocationCoordinates(Map<String, dynamic> profile) async {
    double? latitude = _parseDouble(profile['latitude']);
    double? longitude = _parseDouble(profile['longitude']);

    if (latitude != null && longitude != null) {
      profile['latitude'] = latitude;
      profile['longitude'] = longitude;
      if (latitude != 0.0 || longitude != 0.0) {
        return;
      }
    }

    try {
      await _locationService.initialize();
      final savedLocation = await _locationService.getSavedLocation();
      if (savedLocation != null) {
        profile['latitude'] = savedLocation.latitude;
        profile['longitude'] = savedLocation.longitude;
        return;
      }
    } catch (e) {
      debugPrint('⚠️ [ProfileBloc] Unable to fetch saved location: $e');
    }

    profile['latitude'] = latitude ?? 0.0;
    profile['longitude'] = longitude ?? 0.0;
  }

  Future<void> _syncProfileWithServer(
    ProfileDetailsLoaded pendingState,
    Emitter<ProfileState> emit, {
    String? source,
  }) async {
    debugPrint(
      '🔵 [ProfileBloc] Syncing profile${source != null ? ' ($source)' : ''}',
    );

    emit(pendingState.copyWith(isSyncing: true, statusMessage: null));

    try {
      final payload = await _buildProfileUpdatePayload(pendingState);
      final response = await _apiService.updateStudentProfile(payload);
      final message = response.message.isNotEmpty
          ? response.message
          : 'Student profile updated successfully';

      final updatedState = pendingState.copyWith(
        isSyncing: false,
        statusMessage: message,
        statusIsError: !response.isSuccessful,
        statusMessageKey: _nextStatusKey(),
      );

      emit(updatedState);

      // Update cache after successful sync
      if (response.isSuccessful) {
        await _updateCacheFromState(updatedState);
        debugPrint('✅ [ProfileBloc] Cache updated after profile sync');
      }
    } catch (e) {
      final errorMessage =
          'Failed to update profile: ${_formatErrorMessage(e)}';
      debugPrint('🔴 [ProfileBloc] $errorMessage');
      emit(
        pendingState.copyWith(
          isSyncing: false,
          statusMessage: errorMessage,
          statusIsError: true,
          statusMessageKey: _nextStatusKey(),
        ),
      );
    }
  }

  /// Helper method to update cache from current state
  Future<void> _updateCacheFromState(ProfileDetailsLoaded state) async {
    try {
      final currentUserId = (await _appPreferences.getUserId())?.trim();
      await _cacheService.storeProfileData(
        userProfile: state.userProfile,
        skills: state.skills,
        education: state.education,
        experience: state.experience,
        jobPreferences: state.jobPreferences,
        certificates: state.certificates,
        profileImagePath: state.profileImagePath,
        profileImageName: state.profileImageName,
        resumeFileName: state.resumeFileName,
        lastResumeUpdatedDate: state.lastResumeUpdatedDate,
        resumeFileSize: state.resumeFileSize,
        resumeDownloadUrl: state.resumeDownloadUrl,
        baseUrl: AppConstants.baseUrl,
        userId: currentUserId,
      );
    } catch (e) {
      debugPrint('⚠️ [ProfileBloc] Failed to update cache: $e');
    }
  }

  Future<Map<String, dynamic>> _buildProfileUpdatePayload(
    ProfileDetailsLoaded state,
  ) async {
    final userProfile = Map<String, dynamic>.from(state.userProfile);
    final userId = await _resolveUserId(userProfile);

    if (userId == null) {
      throw Exception('Unable to determine user ID for profile update');
    }

    double latitude = _parseDouble(userProfile['latitude']) ?? 0.0;
    double longitude = _parseDouble(userProfile['longitude']) ?? 0.0;

    if (latitude == 0.0 && longitude == 0.0) {
      try {
        await _locationService.initialize();
        final savedLocation = await _locationService.getSavedLocation();
        if (savedLocation != null) {
          latitude = savedLocation.latitude;
          longitude = savedLocation.longitude;
        }
      } catch (e) {
        debugPrint('⚠️ [ProfileBloc] Unable to load saved location: $e');
      }
    }

    // Build personal_info - backend accepts both flat and nested structure
    // Backend expects: dob OR date_of_birth in personal_info
    final dobValue = _normalizeDate(userProfile['dateOfBirth']);
    final genderValue = (userProfile['gender']?.toString() ?? '')
        .trim()
        .toLowerCase();
    final locationValue = (userProfile['location']?.toString() ?? '').trim();

    final personalInfo = <String, dynamic>{
      'email': userProfile['email']?.toString() ?? '',
      'user_name': userProfile['name']?.toString() ?? '',
      'phone_number': userProfile['phone']?.toString() ?? '',
    };

    // Add optional fields only if they have values (backend only updates non-null fields)
    if (dobValue.isNotEmpty) {
      personalInfo['dob'] = dobValue; // Backend checks for 'dob' first
      personalInfo['date_of_birth'] =
          dobValue; // Also send date_of_birth for compatibility
    }

    if (genderValue.isNotEmpty) {
      personalInfo['gender'] = genderValue;
    }

    // Always include location (even if empty) so backend can clear it when user empties the field
    personalInfo['location'] = locationValue;

    // Always include latitude/longitude (can be 0.0)
    personalInfo['latitude'] = latitude;
    personalInfo['longitude'] = longitude;

    // Skills - already a List<String>
    final skills = state.skills
        .map((skill) => skill.trim())
        .where((skill) => skill.isNotEmpty)
        .toList();

    // Education - new structure as array
    // Handle end_year: if is_pursuing is true, end_year should be empty string
    final educationPayload = state.education.map((edu) {
      final isPursuing =
          edu['isPursuing'] == true ||
          edu['isPursuing'] == 1 ||
          edu['isPursuing'] == '1' ||
          edu['isPursuing'] == 'true';
      final endYear = isPursuing ? '' : (edu['endYear']?.toString() ?? '');

      return {
        'qualification': edu['qualification']?.toString() ?? '',
        'institute': edu['institute']?.toString() ?? '',
        'start_year': edu['startYear']?.toString() ?? '',
        'end_year': endYear,
        'is_pursuing': isPursuing,
        'pursuing_year': edu['pursuingYear'],
        'cgpa': edu['cgpa'],
      };
    }).toList();

    // Experience - new structure as array
    // Handle endDate: if it's "Present", send empty string
    final experiencePayload = state.experience
        .map(
          (exp) => {
            'company_name': exp['company']?.toString() ?? '',
            'position': exp['position']?.toString() ?? '',
            'start_date': exp['startDate']?.toString() ?? '',
            'end_date':
                (exp['endDate']?.toString() ?? '').toLowerCase() == 'present'
                ? ''
                : (exp['endDate']?.toString() ?? ''),
            'company_location': exp['companyLocation']?.toString() ?? '',
            'description': exp['description']?.toString() ?? '',
          },
        )
        .toList();

    // Projects
    final projectsPayload = _normalizeProjects(userProfile['projects']);

    // Languages - should be List<String>
    final languages = _normalizeStringList(userProfile['languages']);

    // Documents - handle certificates as string (backend expects string, not array)
    final documents = _buildDocumentsPayload(userProfile, state);

    // Social Links - NEW STRUCTURE: Array of objects with title and profile_url
    // Backend expects: [{"title": "Portfolio", "profile_url": "https://..."}, ...]
    // Old structure (portfolio_link, linkedin_url) is no longer supported
    final socialLinksPayload = <Map<String, dynamic>>[];

    // Priority: Use socialLinks array if it exists (from backend - new structure)
    if (userProfile['socialLinks'] is List) {
      final existingLinks = userProfile['socialLinks'] as List;
      for (final link in existingLinks) {
        if (link is Map<String, dynamic>) {
          final title = link['title']?.toString() ?? '';
          final url = link['profile_url']?.toString() ?? '';
          if (title.isNotEmpty && url.isNotEmpty) {
            socialLinksPayload.add({'title': title, 'profile_url': url});
          }
        }
      }
      debugPrint(
        '🟢 [ProfileBloc] Building social_links payload: ${socialLinksPayload.length} links',
      );
    } else {
      // Fallback: Build from individual link fields (for backward compatibility during migration)
      // NOTE: This fallback can be removed once all data is migrated to new structure
      debugPrint(
        '⚠️ [ProfileBloc] Using fallback for social_links (old structure detected)',
      );
      final portfolioLink = userProfile['portfolioLink']?.toString() ?? '';
      if (portfolioLink.isNotEmpty) {
        socialLinksPayload.add({
          'title': 'Portfolio',
          'profile_url': portfolioLink,
        });
      }

      final linkedinUrl = userProfile['linkedinUrl']?.toString() ?? '';
      if (linkedinUrl.isNotEmpty) {
        socialLinksPayload.add({
          'title': 'LinkedIn',
          'profile_url': linkedinUrl,
        });
      }

      final githubUrl = userProfile['githubUrl']?.toString() ?? '';
      if (githubUrl.isNotEmpty) {
        socialLinksPayload.add({'title': 'GitHub', 'profile_url': githubUrl});
      }

      final twitterUrl = userProfile['twitterUrl']?.toString() ?? '';
      if (twitterUrl.isNotEmpty) {
        socialLinksPayload.add({'title': 'Twitter', 'profile_url': twitterUrl});
      }
    }

    // Always send an array (even if empty) to match backend structure
    debugPrint(
      '🔵 [ProfileBloc] Final social_links payload: ${jsonEncode(socialLinksPayload)}',
    );

    // Professional Info - only include fields with values
    final professionalInfo = <String, dynamic>{
      'skills': skills,
      'education': educationPayload,
      'experience': experiencePayload,
    };

    // Add optional fields only if they have values
    if (projectsPayload.isNotEmpty) {
      professionalInfo['projects'] = projectsPayload;
    }

    final jobTypeValue = (userProfile['jobType']?.toString() ?? '').trim();
    if (jobTypeValue.isNotEmpty) {
      professionalInfo['job_type'] = jobTypeValue;
    }

    final tradeValue = (userProfile['trade']?.toString() ?? '').trim();
    if (tradeValue.isNotEmpty) {
      professionalInfo['trade'] = tradeValue;
    }

    // Always include languages (even if empty list) so backend can clear removed languages
    professionalInfo['languages'] = languages;

    // Build payload - match backend structure exactly
    // Backend only updates fields that are provided (not null)
    final payload = <String, dynamic>{
      'personal_info': personalInfo,
      'professional_info': professionalInfo,
    };

    // Add documents only if it has any values
    if (documents.isNotEmpty) {
      payload['documents'] = documents;
    }

    // Always send social_links (even if empty array) - backend handles empty arrays
    payload['social_links'] = socialLinksPayload;

    // Always include additional_info with bio (even if empty) so backend can clear it when user empties the field
    final bioValue = (userProfile['bio']?.toString() ?? '').trim();
    if (bioValue.isNotEmpty) {
      // Validate: bio must have at least 15 letters
      final lettersOnly = bioValue.replaceAll(RegExp(r'[^a-zA-Z]'), '');
      if (lettersOnly.length >= 15) {
        payload['additional_info'] = {'bio': bioValue};
        debugPrint(
          '✅ [ProfileBloc] Bio meets requirement (${lettersOnly.length} letters), including in payload',
        );
      } else {
        // If bio has less than 15 letters, send empty string to clear it
        payload['additional_info'] = {'bio': ''};
        debugPrint(
          '⚠️ [ProfileBloc] Bio has less than 15 letters (${lettersOnly.length}), sending empty string to clear',
        );
      }
    } else {
      // Always send bio field (even if empty) so backend can clear it
      payload['additional_info'] = {'bio': ''};
      debugPrint(
        'ℹ️ [ProfileBloc] Bio is empty, sending empty string to clear in backend',
      );
    }

    // Add contact_info if either field has a value
    final contactEmailValue = (userProfile['contactEmail']?.toString() ?? '')
        .trim();
    final contactPhoneValue = (userProfile['contactPhone']?.toString() ?? '')
        .trim();
    if (contactEmailValue.isNotEmpty || contactPhoneValue.isNotEmpty) {
      final contactInfoPayload = <String, dynamic>{};
      if (contactEmailValue.isNotEmpty) {
        contactInfoPayload['contact_email'] = contactEmailValue;
      }
      if (contactPhoneValue.isNotEmpty) {
        contactInfoPayload['contact_phone'] = contactPhoneValue;
      }
      payload['contact_info'] = contactInfoPayload;
    }

    debugPrint('🔵 [ProfileBloc] Final payload structure:');
    debugPrint('   personal_info keys: ${personalInfo.keys.toList()}');
    debugPrint('   professional_info keys: ${professionalInfo.keys.toList()}');
    debugPrint('   documents keys: ${documents.keys.toList()}');
    debugPrint('   social_links count: ${socialLinksPayload.length}');

    return payload;
  }

  Map<String, dynamic> _buildDocumentsPayload(
    Map<String, dynamic> userProfile,
    ProfileDetailsLoaded state,
  ) {
    // Backend expects certificates as a string (comma-separated or single value)
    // If multiple certificates, join them; otherwise use the first one or empty string
    String certificatesValue = '';
    if (state.certificates.isNotEmpty) {
      final certificatePaths = state.certificates
          .map(
            (certificate) =>
                certificate['path']?.toString() ??
                certificate['name']?.toString(),
          )
          .whereType<String>()
          .where((value) => value.trim().isNotEmpty)
          .toList();

      // Join multiple certificates with comma, or use first one
      certificatesValue = certificatePaths.isNotEmpty
          ? certificatePaths.join(', ')
          : '';
    }

    final documents = <String, dynamic>{};

    // Add resume only if available
    final resumeValue = state.resumeDownloadUrl?.toString() ?? '';
    if (resumeValue.isNotEmpty) {
      documents['resume'] = resumeValue;
    }

    // Add certificates only if available
    if (certificatesValue.isNotEmpty) {
      documents['certificates'] = certificatesValue;
    }

    // Add aadhar_number only if available (backend checks both flat and nested)
    final aadharValue = (userProfile['aadharNumber']?.toString() ?? '').trim();
    if (aadharValue.isNotEmpty) {
      documents['aadhar_number'] = aadharValue;
    }

    return documents;
  }

  Future<int?> _resolveUserId(Map<String, dynamic> userProfile) async {
    final storedId = await _appPreferences.getUserId();
    final parsedStoredId = _parseInt(storedId);
    if (parsedStoredId != null) {
      return parsedStoredId;
    }

    final token = await _appPreferences.getToken();
    if (token != null && token.isNotEmpty) {
      final decodedToken = _decodeJwt(token);
      final tokenUserId = decodedToken?['user_id'] ?? decodedToken?['id'];
      final parsedTokenId = _parseInt(tokenUserId);
      if (parsedTokenId != null) {
        return parsedTokenId;
      }
    }

    final profileId = userProfile['userId'] ?? userProfile['id'];
    return _parseInt(profileId);
  }

  Map<String, dynamic>? _decodeJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return null;
      }
      final normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (e) {
      debugPrint('⚠️ [ProfileBloc] Failed to decode JWT: $e');
    }
    return null;
  }

  List<Map<String, dynamic>> _normalizeProjects(dynamic projects) {
    if (projects is List) {
      return projects
          .map((project) {
            if (project is Map) {
              final name = project['name']?.toString() ?? '';
              final link = project['link']?.toString() ?? '';
              if (name.trim().isEmpty && link.trim().isEmpty) {
                return null;
              }
              return {'name': name, 'link': link};
            }
            return null;
          })
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  List<String> _normalizeStringList(dynamic value) {
    if (value is List) {
      return value
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (value is String) {
      if (value.trim().isEmpty) {
        return <String>[];
      }
      return value
          .split(RegExp(r'[,\n]+'))
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return <String>[];
  }

  double? _parseDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString());
  }

  int? _parseInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    final sanitized = value.toString().replaceAll(RegExp(r'[^0-9-]'), '');
    return sanitized.isEmpty ? null : int.tryParse(sanitized);
  }

  int _nextStatusKey() {
    _statusMessageCounter += 1;
    return _statusMessageCounter;
  }

  String _normalizeDate(dynamic value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) {
      return '';
    }

    final isoPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (isoPattern.hasMatch(raw)) {
      return raw;
    }

    final slashPattern = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');
    final dashPattern = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$');
    RegExpMatch? match =
        slashPattern.firstMatch(raw) ?? dashPattern.firstMatch(raw);
    if (match != null) {
      final day = match.group(1);
      final month = match.group(2);
      final year = match.group(3);
      if (day != null && month != null && year != null) {
        return '$year-${month.padLeft(2, '0')}-${day.padLeft(2, '0')}';
      }
    }

    try {
      final parsed = DateTime.parse(raw);
      return '${parsed.year.toString().padLeft(4, '0')}-'
          '${parsed.month.toString().padLeft(2, '0')}-'
          '${parsed.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw;
    }
  }

  String _formatErrorMessage(Object error) {
    if (error is Exception) {
      final message = error.toString();
      if (message.startsWith('Exception: ')) {
        final extracted = message.substring('Exception: '.length);
        return extracted.isEmpty ? 'An unexpected error occurred' : extracted;
      }
      return message.isEmpty ? 'An unexpected error occurred' : message;
    }

    final message = error.toString();
    if (message.isEmpty || message == 'null') {
      return 'An unexpected error occurred';
    }

    return message.startsWith('Exception: ')
        ? message.substring('Exception: '.length)
        : message;
  }

  /// Handle delete certificate
  void _onDeleteCertificate(
    DeleteCertificateEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is ProfileDetailsLoaded) {
      final currentState = state as ProfileDetailsLoaded;
      final updatedCertificates = List<Map<String, dynamic>>.from(
        currentState.certificates,
      );
      updatedCertificates.remove(event.certificate);

      emit(currentState.copyWith(certificates: updatedCertificates));

      // Emit success state
      emit(
        const CertificateDeletedSuccess(
          message: 'Certificate deleted successfully!',
        ),
      );
    }
  }

  /// Handle Profile Image Upload Event
  Future<void> _onUploadProfileImage(
    UploadProfileImageEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! ProfileDetailsLoaded) {
        emit(ProfileError(message: 'Profile not loaded. Please refresh.'));
        return;
      }

      // Check file size (max 5MB for images)
      if (event.file.size > 5 * 1024 * 1024) {
        emit(ProfileError(message: 'File size should be less than 5MB'));
        return;
      }

      emit(UploadingFileState(fileName: event.file.name));

      final fileUploadService = FileUploadService();
      final result = await fileUploadService.uploadProfileImage(event.file);

      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final imageUrl = data['profile_image_url'] as String?;
        final fileName = data['file_name'] as String?;

        emit(
          currentState.copyWith(
            profileImagePath: imageUrl,
            profileImageName: fileName,
          ),
        );

        emit(ProfileImageUpdateSuccess(imagePath: imageUrl ?? ''));

        // Refresh profile data to get latest info
        add(RefreshProfileDataEvent());
      } else {
        emit(
          ProfileError(
            message:
                result['message'] ??
                'Profile image upload failed. Please try again.',
          ),
        );
      }
    } catch (e) {
      debugPrint('🔴 [ProfileBloc] Profile image upload error: $e');
      emit(
        ProfileError(message: 'Error uploading profile image: ${e.toString()}'),
      );
    }
  }

  /// Handle remove profile image
  Future<void> _onRemoveProfileImage(
    RemoveProfileImageEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! ProfileDetailsLoaded) {
        emit(ProfileError(message: 'Profile not loaded. Please refresh.'));
        return;
      }

      // Call API to delete profile image
      final result = await _apiService.deleteProfileImage();

      if (result['success'] == true) {
        // Update local state
        emit(
          currentState.copyWith(profileImagePath: null, profileImageName: null),
        );

        // Emit success state
        emit(const ProfileImageRemovedSuccess());

        // Refresh profile data to get latest info
        add(RefreshProfileDataEvent());
      } else {
        emit(
          ProfileError(
            message:
                result['message'] ??
                'Failed to delete profile image. Please try again.',
          ),
        );
      }
    } catch (e) {
      debugPrint('🔴 [ProfileBloc] Profile image delete error: $e');
      emit(
        ProfileError(message: 'Error deleting profile image: ${e.toString()}'),
      );
    }
  }

  // ==================== PROFILE BUILDER (3-STEP) HANDLERS ====================
  void _onUpdateProfileBuilderName(
    UpdateProfileBuilderNameEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(current.copyWith(name: event.name));
  }

  void _onUpdateProfileBuilderMobile(
    UpdateProfileBuilderMobileEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(current.copyWith(mobile: event.mobile));
  }

  void _onUpdateProfileBuilderGender(
    UpdateProfileBuilderGenderEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(current.copyWith(gender: event.gender));
  }

  void _onUpdateProfileBuilderDob(
    UpdateProfileBuilderDobEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(current.copyWith(dateOfBirth: event.dateOfBirth));
  }

  void _onToggleProfileBuilderLanguage(
    ToggleProfileBuilderLanguageEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    final updated = List<String>.from(current.languages);
    if (event.isSelected) {
      if (!updated.contains(event.language)) updated.add(event.language);
    } else {
      updated.remove(event.language);
    }
    emit(current.copyWith(languages: updated));
  }

  void _onAddProfileBuilderSkill(
    AddProfileBuilderSkillEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    final skill = event.skill.trim();
    if (skill.isEmpty) return;
    final updated = List<String>.from(current.skills);
    if (!updated.contains(skill)) updated.add(skill);
    emit(current.copyWith(skills: updated));
  }

  void _onRemoveProfileBuilderSkill(
    RemoveProfileBuilderSkillEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    final updated = List<String>.from(current.skills)..remove(event.skill);
    emit(current.copyWith(skills: updated));
  }

  void _onUpdateProfileBuilderSkills(
    UpdateProfileBuilderSkillsEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(current.copyWith(skills: event.skills));
  }

  void _onUpdateProfileBuilderEducation(
    UpdateProfileBuilderEducationEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(current.copyWith(education: event.education));
  }

  void _onUpdateProfileBuilderExperienceLevel(
    UpdateProfileBuilderExperienceLevelEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();

    // Changing experience resets step-2 specific fields to avoid mismatched data.
    emit(
      current.copyWith(
        experienceLevel: event.experienceLevel,
        companyType: null,
        companyName: null,
        jobTitle: null,
        yearsOfExperience: null,
      ),
    );
  }

  void _onUpdateProfileBuilderWorkExperience(
    UpdateProfileBuilderWorkExperienceEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(
      current.copyWith(
        companyName: event.companyName,
        jobTitle: event.jobTitle,
        yearsOfExperience: event.yearsOfExperience,
      ),
    );
  }

  // void _onUpdateProfileBuilderResume(
  //   UpdateProfileBuilderResumeEvent event,
  //   Emitter<ProfileState> emit,
  // ) {
  //   final current = state is ProfileBuilderState
  //       ? state as ProfileBuilderState
  //       : const ProfileBuilderState();
  //   emit(
  //     current.copyWith(
  //       resumeFileName: event.fileName,
  //       // resumeFilePath: event.filePath,
  //     ),
  //   );
  // }

  void _onUpdateProfileBuilderResume(
    UpdateProfileBuilderResumeEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();

    emit(
      current.copyWith(
        resumeFileName: event.file.name,
        // Web पर PlatformFile.path unavailable होता है; bytes-based file keep करो.
        resumeFilePath: kIsWeb ? null : event.file.path,
        resumeFile: event.file,
        submitError: null,
        submitSuccess: false,
      ),
    );
  }

  void _onToggleProfileBuilderRole(
    ToggleProfileBuilderRoleEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    final updated = List<String>.from(current.selectedRoles);
    if (event.isSelected) {
      if (!updated.contains(event.role)) updated.add(event.role);
    } else {
      updated.remove(event.role);
    }
    emit(current.copyWith(selectedRoles: updated));
  }

  void _onUpdateProfileBuilderRoles(
    UpdateProfileBuilderRolesEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(current.copyWith(selectedRoles: event.roles));
  }

  void _onUpdateProfileBuilderCompanyType(
    UpdateProfileBuilderCompanyTypeEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(current.copyWith(companyType: event.companyType));
  }

  void _onUpdateProfileBuilderPreferredCity(
    UpdateProfileBuilderPreferredCityEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    // City change resets locality.
    emit(
      current.copyWith(
        preferredCity: event.preferredCity,
        preferredLocality: null,
      ),
    );
  }

  void _onUpdateProfileBuilderPreferredLocality(
    UpdateProfileBuilderPreferredLocalityEvent event,
    Emitter<ProfileState> emit,
  ) {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();
    emit(current.copyWith(preferredLocality: event.preferredLocality));
  }

  Future<void> _onResetProfileSession(
    ResetProfileSessionEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      await _cacheService.clearCache();
      await _cacheService.clearProfileImageCache();
    } catch (_) {}
    emit(const ProfileInitial());
  }

  Future<void> _onInitializeProfileBuilder(
    InitializeProfileBuilderEvent event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    final currentUserId = (await _appPreferences.getUserId())?.trim();

    if (currentState is ProfileBuilderState && !event.force) {
      final sameUser = currentUserId != null &&
          currentUserId.isNotEmpty &&
          currentState.ownerUserId == currentUserId;
      if (sameUser) {
        final hasDraft =
            currentState.name.trim().isNotEmpty ||
            currentState.mobile.trim().isNotEmpty ||
            currentState.skills.isNotEmpty ||
            (currentState.education ?? '').trim().isNotEmpty ||
            currentState.selectedRoles.isNotEmpty ||
            (currentState.preferredCity ?? '').trim().isNotEmpty ||
            (currentState.preferredLocality ?? '').trim().isNotEmpty;
        if (hasDraft) return;
      }
    }

    ProfileBuilderState? hydrated;

    if (!event.force && currentState is ProfileDetailsLoaded) {
      hydrated = _mapProfileDetailsToBuilderState(currentState);
    } else if (!event.force) {
      try {
        await _cacheService.initialize();
        final cached = await _cacheService.getProfileDataForUser(currentUserId);
        if (cached != null && cached.isNotEmpty) {
          hydrated = _mapCachedProfileToBuilderState(cached);
        }
      } catch (_) {}
    }

    if (hydrated == null || event.force) {
      try {
        final response = await _apiService.getStudentProfile();
        if (response.data.profiles.isNotEmpty) {
          final profile = response.data.profiles.first;
          hydrated = _mapStudentProfileToBuilderState(profile);
        }
      } catch (_) {}
    }

    if (hydrated != null) {
      emit(
        hydrated.copyWith(
          ownerUserId: currentUserId,
        ),
      );
    }
  }

  ProfileBuilderState _mapProfileDetailsToBuilderState(
    ProfileDetailsLoaded details,
  ) {
    final userProfile = details.userProfile;
    final location = (userProfile['location']?.toString() ?? '').trim();
    final locationParts = location
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final genderRaw = (userProfile['gender']?.toString() ?? '').trim();
    final gender = genderRaw.isEmpty
        ? null
        : '${genderRaw[0].toUpperCase()}${genderRaw.substring(1).toLowerCase()}';

    final dobRaw = userProfile['dateOfBirth'] ?? userProfile['dob'];
    DateTime? dob;
    try {
      final normalizedDob = _normalizeDate(dobRaw);
      if (normalizedDob.isNotEmpty) {
        dob = DateTime.tryParse(normalizedDob);
      }
    } catch (_) {}

    final tradeRaw = (userProfile['trade']?.toString() ?? '').trim();
    final deptName = (userProfile['department']?.toString() ?? '').trim();
    final courseName = (userProfile['course']?.toString() ?? '').trim();
    final roles = deptName.isNotEmpty
        ? [deptName]
        : _normalizeStringList(tradeRaw);

    final firstExp = details.experience.isNotEmpty
        ? details.experience.first
        : null;
    final firstExpStartDate = (firstExp != null ? firstExp['startDate'] : null)
        ?.toString()
        .trim();
    final years = (firstExpStartDate ?? '').isNotEmpty
        ? firstExpStartDate
        : _extractYearsOfExperience(
            firstExp != null ? firstExp['description'] : null,
          );

    final educationFromDetails = details.education.isNotEmpty
        ? (details.education.first['qualification']?.toString() ?? '').trim()
        : null;

    return ProfileBuilderState(
      name: (userProfile['name']?.toString() ?? '').trim(),
      mobile: (userProfile['phone']?.toString() ?? '').trim(),
      gender: gender,
      dateOfBirth: dob,
      languages: _normalizeStringList(userProfile['languages']),
      skills: details.skills,
      education: courseName.isNotEmpty
          ? courseName
          : (educationFromDetails?.isNotEmpty == true
              ? educationFromDetails
              : null),
      experienceLevel: details.experience.isNotEmpty
          ? 'Experienced'
          : 'Fresher',
      selectedRoles: roles,
      preferredCity: locationParts.isNotEmpty ? locationParts.first : null,
      preferredLocality: locationParts.length > 1 ? locationParts[1] : null,
      companyName: firstExp?['company']?.toString(),
      jobTitle: firstExp?['position']?.toString(),
      yearsOfExperience: years,
      resumeFileName: details.resumeFileName,
      resumeDownloadUrl: _resolveAssetUrl(details.resumeDownloadUrl),
      studentUniqueId: userProfile['studentUniqueId']?.toString(),
      instituteDepartment: deptName.isNotEmpty ? deptName : null,
      instituteCourse: courseName.isNotEmpty ? courseName : null,
      instituteBatch: (userProfile['batch']?.toString() ?? '').trim().isNotEmpty
          ? userProfile['batch'].toString().trim()
          : null,
      instituteSection:
          (userProfile['section']?.toString() ?? '').trim().isNotEmpty
              ? userProfile['section'].toString().trim()
              : null,
      enrollmentNumber:
          (userProfile['enrollmentNumber']?.toString() ?? '').trim().isNotEmpty
              ? userProfile['enrollmentNumber'].toString().trim()
              : null,
      isSubmitting: false,
      submitSuccess: false,
      submitError: null,
    );
  }

  ProfileBuilderState _mapCachedProfileToBuilderState(
    Map<String, dynamic> cached,
  ) {
    final userProfile = Map<String, dynamic>.from(cached['userProfile'] ?? {});
    final skills = List<String>.from(cached['skills'] ?? []);
    final education = List<Map<String, dynamic>>.from(
      cached['education'] ?? [],
    );
    final experience = List<Map<String, dynamic>>.from(
      cached['experience'] ?? [],
    );
    final resumeFileName = cached['resumeFileName']?.toString();
    final resumeDownloadUrl = cached['resumeDownloadUrl']?.toString();

    final details = ProfileDetailsLoaded(
      userProfile: userProfile,
      skills: skills,
      education: education,
      experience: experience,
      jobPreferences: Map<String, dynamic>.from(cached['jobPreferences'] ?? {}),
      sectionExpansionStates: const {},
      certificates: const [],
      resumeFileName: resumeFileName,
      resumeDownloadUrl: resumeDownloadUrl,
      resumeFileSize: 0,
    );
    return _mapProfileDetailsToBuilderState(details);
  }

  ProfileBuilderState _mapStudentProfileToBuilderState(StudentProfile profile) {
    final location = profile.personalInfo.location.trim();
    final locationParts = location
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    DateTime? dob;
    final normalizedDob = _normalizeDate(profile.personalInfo.dateOfBirth);
    if (normalizedDob.isNotEmpty) {
      dob = DateTime.tryParse(normalizedDob);
    }

    final firstExp = profile.professionalInfo.experience.isNotEmpty
        ? profile.professionalInfo.experience.first
        : null;
    final years = firstExp?.startDate.trim().isNotEmpty == true
        ? firstExp?.startDate
        : _extractYearsOfExperience(firstExp?.description);

    final academic = profile.academicInfo;
    final courseName = academic.course.trim();
    final deptName = academic.department.trim();

    return ProfileBuilderState(
      name: profile.personalInfo.userName.trim(),
      mobile: profile.personalInfo.phoneNumber.trim(),
      gender: profile.personalInfo.gender.trim().isEmpty
          ? null
          : '${profile.personalInfo.gender.trim()[0].toUpperCase()}${profile.personalInfo.gender.trim().substring(1).toLowerCase()}',
      dateOfBirth: dob,
      languages: profile.professionalInfo.languages,
      skills: profile.professionalInfo.skills,
      education: courseName.isNotEmpty
          ? courseName
          : (profile.professionalInfo.education.isNotEmpty
              ? profile.professionalInfo.education.first.qualification.trim()
              : null),
      experienceLevel: profile.professionalInfo.experience.isNotEmpty
          ? 'Experienced'
          : 'Fresher',
      selectedRoles: deptName.isNotEmpty
          ? [deptName]
          : _normalizeStringList(profile.professionalInfo.trade),
      preferredCity: locationParts.isNotEmpty ? locationParts.first : null,
      preferredLocality: locationParts.length > 1 ? locationParts[1] : null,
      companyName: firstExp?.companyName,
      jobTitle: firstExp?.position,
      yearsOfExperience: years,
      resumeFileName: (profile.documents.resume?.isNotEmpty ?? false)
          ? profile.documents.resume!.split('/').last
          : null,
      resumeDownloadUrl: _resolveAssetUrl(profile.documents.resume),
      studentUniqueId: academic.studentUniqueId,
      instituteDepartment: deptName.isNotEmpty ? deptName : null,
      instituteCourse: courseName.isNotEmpty ? courseName : null,
      instituteBatch: academic.batch.trim().isNotEmpty ? academic.batch.trim() : null,
      instituteSection: academic.section.trim().isNotEmpty ? academic.section.trim() : null,
      enrollmentNumber: academic.enrollmentNumber.trim().isNotEmpty
          ? academic.enrollmentNumber.trim()
          : null,
      isSubmitting: false,
      submitSuccess: false,
      submitError: null,
    );
  }

  String? _extractYearsOfExperience(dynamic description) {
    final raw = (description?.toString() ?? '').trim();
    if (raw.isEmpty) return null;
    final match = RegExp(r'(\d+(\.\d+)?)').firstMatch(raw);
    return match?.group(1);
  }

  String? _resolveAssetUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final value = path.trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    final apiBase = AppConstants.baseUrl;
    final root = apiBase.endsWith('/api/')
        ? apiBase.substring(0, apiBase.length - 5)
        : apiBase.replaceAll(RegExp(r'/api/?$'), '');
    final normalizedRoot = root.endsWith('/') ? root : '$root/';
    return '${normalizedRoot}${value.replaceFirst(RegExp(r'^/'), '')}';
  }

  String? _validateProfileBuilder(ProfileBuilderState state) {
    if (state.name.trim().isEmpty) {
      return 'Name is required';
    }

    if (state.mobile.trim().isEmpty) {
      return 'Mobile number is required';
    }

    if (state.mobile.trim().length < 10) {
      return 'Enter a valid mobile number';
    }

    if ((state.gender ?? '').trim().isEmpty) {
      return 'Gender is required';
    }

    if ((state.education ?? '').trim().isEmpty) {
      return 'Education is required';
    }

    if ((state.experienceLevel ?? '').trim().isEmpty) {
      return 'Experience level is required';
    }

    final isExperienced =
        (state.experienceLevel ?? '').trim().toLowerCase() == 'experienced' ||
        state.experienceLevel == 'अनुभवी';
    if (!isExperienced && state.selectedRoles.isEmpty) {
      return 'Please select at least one role';
    }
    if (isExperienced) {
      if ((state.companyName ?? '').trim().isEmpty) {
        return 'Company name is required';
      }
      if ((state.jobTitle ?? '').trim().isEmpty) {
        return 'Designation is required';
      }
      if ((state.yearsOfExperience ?? '').trim().isEmpty) {
        return 'From date is required';
      }
    }

    if ((state.preferredCity ?? '').trim().isEmpty) {
      return 'Preferred city is required';
    }

    if ((state.preferredLocality ?? '').trim().isEmpty) {
      return 'Preferred locality is required';
    }

    return null;
  }

  Future<Map<String, dynamic>> _buildProfileBuilderPayload(
    ProfileBuilderState state, {
    String? resumeUrl,
  }) async {
    double latitude = 0.0;
    double longitude = 0.0;
    try {
      await _locationService.initialize();
      final saved = await _locationService.getSavedLocation();
      if (saved != null) {
        latitude = saved.latitude;
        longitude = saved.longitude;
      }
    } catch (_) {}

    final personalInfo = <String, dynamic>{
      'user_name': state.name.trim(),
      'phone_number': state.mobile.trim(),
      'gender': (state.gender ?? '').trim().toLowerCase(),
      'location':
          '${(state.preferredCity ?? '').trim()}, ${(state.preferredLocality ?? '').trim()}',
      'latitude': latitude,
      'longitude': longitude,
    };

    if (state.dateOfBirth != null) {
      final dob =
          '${state.dateOfBirth!.year.toString().padLeft(4, '0')}-'
          '${state.dateOfBirth!.month.toString().padLeft(2, '0')}-'
          '${state.dateOfBirth!.day.toString().padLeft(2, '0')}';

      personalInfo['dob'] = dob;
      personalInfo['date_of_birth'] = dob;
    }

    final profileResponse = await _apiService.getStudentProfile();
    final existingProfile = profileResponse.data.profiles.isNotEmpty
        ? profileResponse.data.profiles.first
        : null;

    final educationPayload = <Map<String, dynamic>>[];
    if (existingProfile != null &&
        existingProfile.professionalInfo.education.isNotEmpty) {
      for (final edu in existingProfile.professionalInfo.education) {
        educationPayload.add({
          'qualification': edu.qualification,
          'institute': edu.institute,
          'start_year': edu.startYear,
          'end_year': edu.endYear,
          'is_pursuing': edu.isPursuing,
          'pursuing_year': edu.pursuingYear,
          'cgpa': edu.cgpa,
        });
      }
    }
    if (educationPayload.isEmpty) {
      educationPayload.add({
        'qualification': '',
        'institute': '',
        'start_year': '',
        'end_year': '',
        'is_pursuing': false,
        'pursuing_year': null,
        'cgpa': null,
      });
    }
    educationPayload[0]['qualification'] = (state.education ?? '').trim();

    final experiencePayload = <Map<String, dynamic>>[];
    if (existingProfile != null &&
        existingProfile.professionalInfo.experience.isNotEmpty) {
      for (final exp in existingProfile.professionalInfo.experience) {
        experiencePayload.add({
          'company_name': exp.companyName,
          'position': exp.position,
          'start_date': exp.startDate,
          'end_date': exp.endDate,
          'company_location': exp.companyLocation,
          'description': exp.description,
        });
      }
    }

    final normalizedExperience = (state.experienceLevel ?? '')
        .trim()
        .toLowerCase();
    final isExperienced =
        normalizedExperience == 'experienced' ||
        state.experienceLevel == 'अनुभवी';
    if (isExperienced &&
        ((state.companyName ?? '').trim().isNotEmpty ||
            (state.jobTitle ?? '').trim().isNotEmpty ||
            (state.yearsOfExperience ?? '').trim().isNotEmpty)) {
      final updatedExperience = {
        'company_name': (state.companyName ?? '').trim(),
        'position': (state.jobTitle ?? '').trim(),
        'start_date': (state.yearsOfExperience ?? '').trim(),
        'end_date': '',
        'company_location': '',
        'description': '',
      };
      if (experiencePayload.isNotEmpty) {
        experiencePayload[0] = updatedExperience;
      } else {
        experiencePayload.add(updatedExperience);
      }
    }

    final existingLanguages =
        existingProfile?.professionalInfo.languages ?? const <String>[];
    final languagesToSend = state.languages.isNotEmpty
        ? state.languages
        : (existingLanguages.isNotEmpty
              ? existingLanguages
              : const ['Hindi', 'English']);
    final jobTypeToSend = (state.experienceLevel ?? '').trim().isNotEmpty
        ? state.experienceLevel
        : (existingProfile?.professionalInfo.jobType ?? '');

    final professionalInfo = <String, dynamic>{
      'skills': state.skills,
      'education': educationPayload,
      'experience': experiencePayload,
      'languages': languagesToSend,
      'trade': state.selectedRoles.isNotEmpty
          ? state.selectedRoles.join(', ')
          : (existingProfile?.professionalInfo.trade ?? ''),
      'job_type': jobTypeToSend,
    };

    final socialLinksPayload = <Map<String, dynamic>>[];
    if (existingProfile != null && existingProfile.socialLinks.isNotEmpty) {
      for (final link in existingProfile.socialLinks) {
        final title = link.title.trim();
        final url = link.profileUrl.trim();
        if (title.isNotEmpty && url.isNotEmpty) {
          socialLinksPayload.add({'title': title, 'profile_url': url});
        }
      }
    }

    final payload = <String, dynamic>{
      'personal_info': personalInfo,
      'professional_info': professionalInfo,
      'social_links': socialLinksPayload,
      'additional_info': {
        'bio': '',
        'preferred_roles': state.selectedRoles,
        'preferred_city': state.preferredCity ?? '',
        'preferred_locality': state.preferredLocality ?? '',
        'company_type': state.companyType ?? '',
      },
    };

    /// contact_info bhi bhejo taki contact_phone DB me save ho
    if (state.mobile.trim().isNotEmpty) {
      payload['contact_info'] = {'contact_phone': state.mobile.trim()};
    }

    /// documents me resume bhejo taki resume DB me save ho
    if (resumeUrl != null && resumeUrl.trim().isNotEmpty) {
      payload['documents'] = {'resume': resumeUrl.trim()};
    }

    return payload;
  }

  Future<void> _onSubmitProfileBuilder(
    SubmitProfileBuilderEvent event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state is ProfileBuilderState
        ? state as ProfileBuilderState
        : const ProfileBuilderState();

    final validationError = _validateProfileBuilder(current);
    if (validationError != null) {
      emit(
        current.copyWith(
          isSubmitting: false,
          submitSuccess: false,
          submitError: validationError,
        ),
      );
      return;
    }

    emit(
      current.copyWith(
        isSubmitting: true,
        submitSuccess: false,
        submitError: null,
      ),
    );

    try {
      String? uploadedResumeUrl;

      if (current.resumeFile != null) {
        final fileUploadService = FileUploadService();
        final result = await fileUploadService.uploadResume(
          current.resumeFile!,
        );

        if (result['success'] != true) {
          emit(
            current.copyWith(
              isSubmitting: false,
              submitSuccess: false,
              submitError: result['message'] ?? 'Resume upload failed',
            ),
          );
          return;
        }

        final data = result['data'] as Map<String, dynamic>?;
        uploadedResumeUrl =
            data?['resume_url'] as String? ??
            data?['url'] as String? ??
            data?['file_url'] as String? ??
            data?['resume'] as String?;
        debugPrint('🟣 Resume upload result data: $data');
        debugPrint('🟣 uploadedResumeUrl: $uploadedResumeUrl');
      }

      final payload = await _buildProfileBuilderPayload(
        current,
        resumeUrl: uploadedResumeUrl,
      );

      debugPrint('🟢 [ProfileBuilder] Submit payload: $payload');

      final response = await _apiService.updateStudentProfile(payload);

      if (response.isSuccessful) {
        await _appPreferences.setProfileBuilderCompleted(true);
        emit(
          current.copyWith(
            isSubmitting: false,
            submitSuccess: true,
            submitError: null,
            resumeFileName: current.resumeFile?.name ?? current.resumeFileName,
            resumeFilePath: kIsWeb
                ? current.resumeFilePath
                : (current.resumeFile?.path ?? current.resumeFilePath),
          ),
        );
        add(const RefreshProfileDataEvent());
      } else {
        emit(
          current.copyWith(
            isSubmitting: false,
            submitSuccess: false,
            submitError: response.message.isNotEmpty
                ? response.message
                : 'Profile update failed',
          ),
        );
      }
    } catch (e) {
      emit(
        current.copyWith(
          isSubmitting: false,
          submitSuccess: false,
          submitError: e.toString().replaceAll('Exception: ', ''),
        ),
      );
    }
  }

  /// Handle update selected trade
  void _onUpdateSelectedTrade(
    UpdateSelectedTradeEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is PersonalizeJobfeedState) {
      final currentState = state as PersonalizeJobfeedState;
      emit(currentState.copyWith(selectedTrade: event.trade));
    } else {
      emit(
        PersonalizeJobfeedState(
          selectedTrade: event.trade,
          availability: 'Immediately Available',
          selectedSectors: ['Power Plant'],
          selectedJobTypes: ['Full Time', 'Internship'],
          skills: ['Wiring'],
        ),
      );
    }
  }

  /// Handle update selected state
  void _onUpdateSelectedState(
    UpdateSelectedStateEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is PersonalizeJobfeedState) {
      final currentState = state as PersonalizeJobfeedState;
      emit(currentState.copyWith(selectedState: event.state));
    } else {
      emit(
        PersonalizeJobfeedState(
          selectedState: event.state,
          availability: 'Immediately Available',
          selectedSectors: ['Power Plant'],
          selectedJobTypes: ['Full Time', 'Internship'],
          skills: ['Wiring'],
        ),
      );
    }
  }

  /// Handle update selected city
  void _onUpdateSelectedCity(
    UpdateSelectedCityEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is PersonalizeJobfeedState) {
      final currentState = state as PersonalizeJobfeedState;
      emit(currentState.copyWith(selectedCity: event.city));
    } else {
      emit(
        PersonalizeJobfeedState(
          selectedCity: event.city,
          availability: 'Immediately Available',
          selectedSectors: ['Power Plant'],
          selectedJobTypes: ['Full Time', 'Internship'],
          skills: ['Wiring'],
        ),
      );
    }
  }

  /// Handle update selected salary range
  void _onUpdateSelectedSalaryRange(
    UpdateSelectedSalaryRangeEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is PersonalizeJobfeedState) {
      final currentState = state as PersonalizeJobfeedState;
      emit(currentState.copyWith(selectedSalaryRange: event.salaryRange));
    } else {
      emit(
        PersonalizeJobfeedState(
          selectedSalaryRange: event.salaryRange,
          availability: 'Immediately Available',
          selectedSectors: ['Power Plant'],
          selectedJobTypes: ['Full Time', 'Internship'],
          skills: ['Wiring'],
        ),
      );
    }
  }

  /// Handle update availability
  void _onUpdateAvailability(
    UpdateAvailabilityEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is PersonalizeJobfeedState) {
      final currentState = state as PersonalizeJobfeedState;
      emit(currentState.copyWith(availability: event.availability));
    } else {
      emit(
        PersonalizeJobfeedState(
          availability: event.availability,
          selectedSectors: ['Power Plant'],
          selectedJobTypes: ['Full Time', 'Internship'],
          skills: ['Wiring'],
        ),
      );
    }
  }

  /// Handle toggle job sector
  void _onToggleJobSector(
    ToggleJobSectorEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is PersonalizeJobfeedState) {
      final currentState = state as PersonalizeJobfeedState;
      final updatedSectors = List<String>.from(currentState.selectedSectors);

      if (event.isSelected) {
        if (!updatedSectors.contains(event.sector)) {
          updatedSectors.add(event.sector);
        }
      } else {
        updatedSectors.remove(event.sector);
      }

      emit(currentState.copyWith(selectedSectors: updatedSectors));
    } else {
      final sectors = event.isSelected ? <String>[event.sector] : <String>[];
      emit(
        PersonalizeJobfeedState(
          availability: 'Immediately Available',
          selectedSectors: sectors,
          selectedJobTypes: ['Full Time', 'Internship'],
          skills: ['Wiring'],
        ),
      );
    }
  }

  /// Handle toggle job type
  void _onToggleJobType(ToggleJobTypeEvent event, Emitter<ProfileState> emit) {
    if (state is PersonalizeJobfeedState) {
      final currentState = state as PersonalizeJobfeedState;
      final updatedJobTypes = List<String>.from(currentState.selectedJobTypes);

      if (event.isSelected) {
        if (!updatedJobTypes.contains(event.jobType)) {
          updatedJobTypes.add(event.jobType);
        }
      } else {
        updatedJobTypes.remove(event.jobType);
      }

      emit(currentState.copyWith(selectedJobTypes: updatedJobTypes));
    } else {
      final jobTypes = event.isSelected ? <String>[event.jobType] : <String>[];
      emit(
        PersonalizeJobfeedState(
          availability: 'Immediately Available',
          selectedSectors: ['Power Plant'],
          selectedJobTypes: jobTypes,
          skills: ['Wiring'],
        ),
      );
    }
  }

  /// Handle add skill
  void _onAddSkill(AddSkillEvent event, Emitter<ProfileState> emit) {
    if (state is PersonalizeJobfeedState) {
      final currentState = state as PersonalizeJobfeedState;
      final updatedSkills = List<String>.from(currentState.skills);
      if (!updatedSkills.contains(event.skill)) {
        updatedSkills.add(event.skill);
      }
      emit(currentState.copyWith(skills: updatedSkills));
    } else {
      emit(
        PersonalizeJobfeedState(
          availability: 'Immediately Available',
          selectedSectors: ['Power Plant'],
          selectedJobTypes: ['Full Time', 'Internship'],
          skills: [event.skill],
        ),
      );
    }
  }

  /// Handle remove skill
  void _onRemoveSkill(RemoveSkillEvent event, Emitter<ProfileState> emit) {
    if (state is PersonalizeJobfeedState) {
      final currentState = state as PersonalizeJobfeedState;
      final updatedSkills = List<String>.from(currentState.skills);
      updatedSkills.remove(event.skill);
      emit(currentState.copyWith(skills: updatedSkills));
    }
  }

  /// Handle update search query
  void _onUpdateSearchQuery(
    UpdateSearchQueryEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is LocationState) {
      final currentState = state as LocationState;
      emit(currentState.copyWith(searchQuery: event.searchQuery));
    } else {
      // Initialize with default locations
      final locations = [
        {
          'name': 'Baker Street Library',
          'address': '221B Baker Street London, NW1 6XE United Kingdom',
        },
        {
          'name': 'The Greenfield Mall',
          'address':
              '45 High Street Greenfield, Manchester, M1 2AB United Kingdom',
        },
        {
          'name': 'Riverbank Business Park',
          'address': 'Unit 12, Riverside Drive Bristol, BS1 5RT United Kingdom',
        },
        {
          'name': 'Elmwood Community Centre',
          'address': '78 Elmwood Avenue Birmingham, B12 3DF United Kingdom',
        },
      ];
      emit(LocationState(searchQuery: event.searchQuery, locations: locations));
    }
  }

  /// Handle select location
  void _onSelectLocation(
    SelectLocationEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is LocationState) {
      final currentState = state as LocationState;
      emit(currentState.copyWith(selectedLocation: event.locationName));
    } else {
      // Initialize with default locations
      final locations = [
        {
          'name': 'Baker Street Library',
          'address': '221B Baker Street London, NW1 6XE United Kingdom',
        },
        {
          'name': 'The Greenfield Mall',
          'address':
              '45 High Street Greenfield, Manchester, M1 2AB United Kingdom',
        },
        {
          'name': 'Riverbank Business Park',
          'address': 'Unit 12, Riverside Drive Bristol, BS1 5RT United Kingdom',
        },
        {
          'name': 'Elmwood Community Centre',
          'address': '78 Elmwood Avenue Birmingham, B12 3DF United Kingdom',
        },
      ];
      emit(
        LocationState(
          selectedLocation: event.locationName,
          searchQuery: '',
          locations: locations,
        ),
      );
    }
  }

  /// Handle request location permission
  void _onRequestLocationPermission(
    RequestLocationPermissionEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is LocationPermissionState) {
      final currentState = state as LocationPermissionState;
      emit(currentState.copyWith(isProcessing: true));
    } else {
      emit(
        const LocationPermissionState(
          isProcessing: true,
          permissionGranted: false,
          permissionDenied: false,
        ),
      );
    }
  }

  /// Handle location permission granted
  void _onLocationPermissionGranted(
    LocationPermissionGrantedEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is LocationPermissionState) {
      final currentState = state as LocationPermissionState;
      emit(
        currentState.copyWith(
          isProcessing: false,
          permissionGranted: true,
          permissionDenied: false,
        ),
      );
    } else {
      emit(
        const LocationPermissionState(
          isProcessing: false,
          permissionGranted: true,
          permissionDenied: false,
        ),
      );
    }
  }

  /// Handle location permission denied
  void _onLocationPermissionDenied(
    LocationPermissionDeniedEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is LocationPermissionState) {
      final currentState = state as LocationPermissionState;
      emit(
        currentState.copyWith(
          isProcessing: false,
          permissionGranted: false,
          permissionDenied: true,
        ),
      );
    } else {
      emit(
        const LocationPermissionState(
          isProcessing: false,
          permissionGranted: false,
          permissionDenied: true,
        ),
      );
    }
  }

  /// Handle change job status tab
  void _onChangeJobStatusTab(
    ChangeJobStatusTabEvent event,
    Emitter<ProfileState> emit,
  ) {
    emit(JobStatusTabState(selectedTabIndex: event.tabIndex));
  }

  /// Handle update profile edit form
  void _onUpdateProfileEditForm(
    UpdateProfileEditFormEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is ProfileEditFormState) {
      final currentState = state as ProfileEditFormState;
      emit(
        currentState.copyWith(
          name: event.name,
          email: event.email,
          phone: event.phone,
        ),
      );
    } else {
      emit(
        ProfileEditFormState(
          name: event.name,
          email: event.email,
          phone: event.phone,
        ),
      );
    }
  }

  /// Handle save profile changes
  Future<void> _onSaveProfileChanges(
    SaveProfileChangesEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is ProfileEditFormState) {
      final currentState = state as ProfileEditFormState;
      emit(currentState.copyWith(isSaving: true));

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      emit(currentState.copyWith(isSaving: false));
      emit(const ProfileChangesSavedState());
    }
  }

  /// Handle update skills list
  void _onUpdateSkillsList(
    UpdateSkillsListEvent event,
    Emitter<ProfileState> emit,
  ) {
    if (state is SkillsEditFormState) {
      final currentState = state as SkillsEditFormState;
      emit(currentState.copyWith(skills: event.skills));
    } else {
      emit(SkillsEditFormState(skills: event.skills));
    }
  }

  /// Handle save skills changes
  Future<void> _onSaveSkillsChanges(
    SaveSkillsChangesEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is SkillsEditFormState) {
      final currentState = state as SkillsEditFormState;
      emit(currentState.copyWith(isSaving: true));

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      emit(currentState.copyWith(isSaving: false));
      emit(const SkillsChangesSavedState());
    }
  }

  /// Handle Resume Upload Event
  Future<void> _onUploadResume(
    UploadResumeEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! ProfileDetailsLoaded) {
        emit(ProfileError(message: 'Profile not loaded. Please refresh.'));
        return;
      }

      // Check file size (max 10MB)
      if (event.file.size > 10 * 1024 * 1024) {
        emit(ProfileError(message: 'File size should be less than 10MB'));
        return;
      }

      emit(UploadingFileState(fileName: event.file.name));

      final fileUploadService = FileUploadService();
      final result = await fileUploadService.uploadResume(event.file);

      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final resumeUrl = data['resume_url'] as String?;
        final fileName = data['file_name'] as String?;

        // Update state with new resume info
        emit(
          currentState.copyWith(
            resumeDownloadUrl: resumeUrl,
            resumeFileName: fileName,
            lastResumeUpdatedDate: DateTime.now().toIso8601String(),
          ),
        );

        emit(
          ResumeUploadSuccess(
            message: result['message'] ?? 'Resume uploaded successfully!',
          ),
        );

        // Refresh profile data to get latest info
        add(RefreshProfileDataEvent());
      } else {
        emit(
          ProfileError(
            message:
                result['message'] ?? 'Resume upload failed. Please try again.',
          ),
        );
      }
    } catch (e) {
      debugPrint('🔴 [ProfileBloc] Resume upload error: $e');
      emit(ProfileError(message: 'Error uploading resume: ${e.toString()}'));
    }
  }

  /// Handle Certificate Upload Event
  Future<void> _onUploadCertificate(
    UploadCertificateEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! ProfileDetailsLoaded) {
        emit(ProfileError(message: 'Profile not loaded. Please refresh.'));
        return;
      }

      // Check file size (max 10MB)
      if (event.file.size > 10 * 1024 * 1024) {
        emit(ProfileError(message: 'File size should be less than 10MB'));
        return;
      }

      emit(UploadingFileState(fileName: event.file.name));

      final fileUploadService = FileUploadService();
      final result = await fileUploadService.uploadCertificate(event.file);

      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>;
        final certificateUrl = data['certificate_url'] as String?;
        final fileName = data['file_name'] as String?;

        // Add certificate to current state
        final newCertificate = {
          'name': fileName ?? 'Certificate',
          'type': 'Certificate',
          'uploadDate': DateTime.now().toIso8601String(),
          'path': certificateUrl,
          'extension': FilePickerHelper.getFileExtension(fileName ?? ''),
        };

        final updatedCertificates = List<Map<String, dynamic>>.from(
          currentState.certificates,
        );
        updatedCertificates.add(newCertificate);

        emit(currentState.copyWith(certificates: updatedCertificates));

        emit(
          CertificateUploadSuccess(
            message: result['message'] ?? 'Certificate uploaded successfully!',
          ),
        );

        // Refresh profile data to get latest info
        add(RefreshProfileDataEvent());
      } else {
        emit(
          ProfileError(
            message:
                result['message'] ??
                'Certificate upload failed. Please try again.',
          ),
        );
      }
    } catch (e) {
      debugPrint('🔴 [ProfileBloc] Certificate upload error: $e');
      emit(
        ProfileError(message: 'Error uploading certificate: ${e.toString()}'),
      );
    }
  }

  /// Helper method to handle errors and emit appropriate error state
  /// Detects network errors and formats messages accordingly
  void _handleError(
    dynamic error,
    Emitter<ProfileState> emit, {
    String? defaultMessage,
  }) {
    final errorMessage = NetworkErrorHelper.isNetworkError(error)
        ? NetworkErrorHelper.getNetworkErrorMessage(error)
        : NetworkErrorHelper.extractErrorMessage(
            error,
            defaultMessage: defaultMessage,
          );

    emit(ProfileError(message: errorMessage));
  }
}
