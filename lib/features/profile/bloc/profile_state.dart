import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';

/// Profile states
abstract class ProfileState extends Equatable {
  const ProfileState();
}

/// Initial profile state
class ProfileInitial extends ProfileState {
  const ProfileInitial();

  @override
  List<Object?> get props => [];
}

/// Profile loading state
class ProfileLoading extends ProfileState {
  const ProfileLoading();

  @override
  List<Object?> get props => [];
}

/// Profile loaded state
class ProfileLoaded extends ProfileState {
  final Map<String, dynamic> userProfile;
  final List<String> skills;
  final List<Map<String, dynamic>> education;
  final List<Map<String, dynamic>> experience;
  final Map<String, dynamic> jobPreferences;

  const ProfileLoaded({
    required this.userProfile,
    required this.skills,
    required this.education,
    required this.experience,
    required this.jobPreferences,
  });

  @override
  List<Object?> get props => [
    userProfile,
    skills,
    education,
    experience,
    jobPreferences,
  ];

  /// Copy with method for immutable state updates
  ProfileLoaded copyWith({
    Map<String, dynamic>? userProfile,
    List<String>? skills,
    List<Map<String, dynamic>>? education,
    List<Map<String, dynamic>>? experience,
    Map<String, dynamic>? jobPreferences,
  }) {
    return ProfileLoaded(
      userProfile: userProfile ?? this.userProfile,
      skills: skills ?? this.skills,
      education: education ?? this.education,
      experience: experience ?? this.experience,
      jobPreferences: jobPreferences ?? this.jobPreferences,
    );
  }
}

/// Profile error state
class ProfileError extends ProfileState {
  final String message;

  const ProfileError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Profile update success state
class ProfileUpdateSuccess extends ProfileState {
  final String message;

  const ProfileUpdateSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Profile image update success state
class ProfileImageUpdateSuccess extends ProfileState {
  final String imagePath;

  const ProfileImageUpdateSuccess({required this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}

/// Skills update success state
class SkillsUpdateSuccess extends ProfileState {
  final List<String> skills;

  const SkillsUpdateSuccess({required this.skills});

  @override
  List<Object?> get props => [skills];
}

/// Education update success state
class EducationUpdateSuccess extends ProfileState {
  final String message;

  const EducationUpdateSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Experience update success state
class ExperienceUpdateSuccess extends ProfileState {
  final String message;

  const ExperienceUpdateSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Job preferences update success state
class JobPreferencesUpdateSuccess extends ProfileState {
  final String message;

  const JobPreferencesUpdateSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Profile details loaded state
class ProfileDetailsLoaded extends ProfileState {
  static const Object _noValue = Object();

  final Map<String, dynamic> userProfile;
  final List<String> skills;
  final List<Map<String, dynamic>> education;
  final List<Map<String, dynamic>> experience;
  final Map<String, dynamic> jobPreferences;
  final Map<String, bool> sectionExpansionStates;
  final List<Map<String, dynamic>> certificates;
  final String? profileImagePath;
  final String? profileImageName;
  final String? resumeFileName;
  final String? lastResumeUpdatedDate;
  final int resumeFileSize;
  final String? resumeDownloadUrl;
  final bool isSyncing;
  final String? statusMessage;
  final bool statusIsError;
  final int statusMessageKey;

  const ProfileDetailsLoaded({
    required this.userProfile,
    required this.skills,
    required this.education,
    required this.experience,
    required this.jobPreferences,
    required this.sectionExpansionStates,
    required this.certificates,
    this.profileImagePath,
    this.profileImageName,
    this.resumeFileName,
    this.lastResumeUpdatedDate,
    required this.resumeFileSize,
    this.resumeDownloadUrl,
    this.isSyncing = false,
    this.statusMessage,
    this.statusIsError = false,
    this.statusMessageKey = 0,
  });

  @override
  List<Object?> get props => [
    userProfile,
    skills,
    education,
    experience,
    jobPreferences,
    sectionExpansionStates,
    certificates,
    profileImagePath,
    profileImageName,
    resumeFileName,
    lastResumeUpdatedDate,
    resumeFileSize,
    resumeDownloadUrl,
    isSyncing,
    statusMessage,
    statusIsError,
    statusMessageKey,
  ];

  /// Copy with method for immutable state updates
  ProfileDetailsLoaded copyWith({
    Map<String, dynamic>? userProfile,
    List<String>? skills,
    List<Map<String, dynamic>>? education,
    List<Map<String, dynamic>>? experience,
    Map<String, dynamic>? jobPreferences,
    Map<String, bool>? sectionExpansionStates,
    List<Map<String, dynamic>>? certificates,
    Object? profileImagePath = _noValue,
    Object? profileImageName = _noValue,
    Object? resumeFileName = _noValue,
    Object? lastResumeUpdatedDate = _noValue,
    int? resumeFileSize,
    Object? resumeDownloadUrl = _noValue,
    bool? isSyncing,
    Object? statusMessage = _noValue,
    bool? statusIsError,
    int? statusMessageKey,
  }) {
    return ProfileDetailsLoaded(
      userProfile: userProfile ?? this.userProfile,
      skills: skills ?? this.skills,
      education: education ?? this.education,
      experience: experience ?? this.experience,
      jobPreferences: jobPreferences ?? this.jobPreferences,
      sectionExpansionStates:
          sectionExpansionStates ?? this.sectionExpansionStates,
      certificates: certificates ?? this.certificates,
      profileImagePath: profileImagePath == _noValue
          ? this.profileImagePath
          : profileImagePath as String?,
      profileImageName: profileImageName == _noValue
          ? this.profileImageName
          : profileImageName as String?,
      resumeFileName: resumeFileName == _noValue
          ? this.resumeFileName
          : resumeFileName as String?,
      lastResumeUpdatedDate: lastResumeUpdatedDate == _noValue
          ? this.lastResumeUpdatedDate
          : lastResumeUpdatedDate as String?,
      resumeFileSize: resumeFileSize ?? this.resumeFileSize,
      resumeDownloadUrl: resumeDownloadUrl == _noValue
          ? this.resumeDownloadUrl
          : resumeDownloadUrl as String?,
      isSyncing: isSyncing ?? this.isSyncing,
      statusMessage: statusMessage == _noValue
          ? this.statusMessage
          : statusMessage as String?,
      statusIsError: statusIsError ?? this.statusIsError,
      statusMessageKey: statusMessageKey ?? this.statusMessageKey,
    );
  }
}

/// Certificate deleted success state
class CertificateDeletedSuccess extends ProfileState {
  final String message;

  const CertificateDeletedSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Profile image removed success state
class ProfileImageRemovedSuccess extends ProfileState {
  const ProfileImageRemovedSuccess();

  @override
  List<Object?> get props => [];
}

/// Profile builder state
// class ProfileBuilderState extends ProfileState {
//   final String name;
//   final String mobile;
//   final String? gender;
//   final DateTime? dateOfBirth;
//   final List<String> languages;
//   final List<String> skills;
//   final String? education; // 10th / 12th / Graduate
//   final String? experienceLevel; // Fresher / Experienced

//   /// Step 2
//   final List<String> selectedRoles; // multi-select
//   final String? companyType; // Startup / MNC (experienced only)

//   /// Step 3
//   final String? preferredCity;
//   final String? preferredLocality;

//   /// Work Experience (captured in step 1 when Experienced)
//   final String? companyName;
//   final String? jobTitle;
//   final String? yearsOfExperience;

//   /// Resume (local pick)
//   final String? resumeFileName;
//   final String? resumeFilePath;

//   const ProfileBuilderState({
//     this.name = '',
//     this.mobile = '',
//     this.gender,
//     this.dateOfBirth,
//     this.languages = const [],
//     this.skills = const [],
//     this.education,
//     this.experienceLevel,
//     this.selectedRoles = const [],
//     this.companyType,
//     this.preferredCity,
//     this.preferredLocality,
//     this.companyName,
//     this.jobTitle,
//     this.yearsOfExperience,
//     this.resumeFileName,
//     this.resumeFilePath,
//   });

//   @override
//   List<Object?> get props => [
//     name,
//     mobile,
//     gender,
//     dateOfBirth,
//     languages,
//     skills,
//     education,
//     experienceLevel,
//     selectedRoles,
//     companyType,
//     preferredCity,
//     preferredLocality,
//     companyName,
//     jobTitle,
//     yearsOfExperience,
//     resumeFileName,
//     resumeFilePath,
//   ];

//   /// Copy with method for immutable state updates
//   ProfileBuilderState copyWith({
//     String? name,
//     String? mobile,
//     String? gender,
//     DateTime? dateOfBirth,
//     List<String>? languages,
//     List<String>? skills,
//     String? education,
//     String? experienceLevel,
//     List<String>? selectedRoles,
//     String? companyType,
//     String? preferredCity,
//     String? preferredLocality,
//     String? companyName,
//     String? jobTitle,
//     String? yearsOfExperience,
//     String? resumeFileName,
//     String? resumeFilePath,
//   }) {
//     return ProfileBuilderState(
//       name: name ?? this.name,
//       mobile: mobile ?? this.mobile,
//       gender: gender ?? this.gender,
//       dateOfBirth: dateOfBirth ?? this.dateOfBirth,
//       languages: languages ?? this.languages,
//       skills: skills ?? this.skills,
//       education: education ?? this.education,
//       experienceLevel: experienceLevel ?? this.experienceLevel,
//       selectedRoles: selectedRoles ?? this.selectedRoles,
//       companyType: companyType ?? this.companyType,
//       preferredCity: preferredCity ?? this.preferredCity,
//       preferredLocality: preferredLocality ?? this.preferredLocality,
//       companyName: companyName ?? this.companyName,
//       jobTitle: jobTitle ?? this.jobTitle,
//       yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
//       resumeFileName: resumeFileName ?? this.resumeFileName,
//       resumeFilePath: resumeFilePath ?? this.resumeFilePath,
//     );
//   }
// }

class ProfileBuilderState extends ProfileState {
  final String name;
  final String mobile;
  final String? gender;
  final DateTime? dateOfBirth;
  final List<String> languages;
  final List<String> skills;
  final String? education;
  final String? experienceLevel;

  /// Step 2
  final List<String> selectedRoles;
  final String? companyType;

  /// Step 3
  final String? preferredCity;
  final String? preferredLocality;

  /// Work Experience
  final String? companyName;
  final String? jobTitle;
  final String? yearsOfExperience;

  /// Resume
  final String? resumeFileName;
  final String? resumeFilePath;
  final PlatformFile? resumeFile;
  final String? resumeDownloadUrl;

  /// Submit status
  final bool isSubmitting;
  final bool submitSuccess;
  final String? submitError;

  /// Institute academic info (read-only)
  final String? studentUniqueId;
  final String? instituteDepartment;
  final String? instituteCourse;
  final String? instituteBatch;
  final String? instituteSection;
  final String? enrollmentNumber;
  final String? ownerUserId;

  const ProfileBuilderState({
    this.name = '',
    this.mobile = '',
    this.gender,
    this.dateOfBirth,
    this.languages = const [],
    this.skills = const [],
    this.education,
    this.experienceLevel,
    this.selectedRoles = const [],
    this.companyType,
    this.preferredCity,
    this.preferredLocality,
    this.companyName,
    this.jobTitle,
    this.yearsOfExperience,
    this.resumeFileName,
    this.resumeFilePath,
    this.resumeFile,
    this.resumeDownloadUrl,
    this.isSubmitting = false,
    this.submitSuccess = false,
    this.submitError,
    this.studentUniqueId,
    this.instituteDepartment,
    this.instituteCourse,
    this.instituteBatch,
    this.instituteSection,
    this.enrollmentNumber,
    this.ownerUserId,
  });

  @override
  List<Object?> get props => [
    name,
    mobile,
    gender,
    dateOfBirth,
    languages,
    skills,
    education,
    experienceLevel,
    selectedRoles,
    companyType,
    preferredCity,
    preferredLocality,
    companyName,
    jobTitle,
    yearsOfExperience,
    resumeFileName,
    resumeFilePath,
    resumeFile,
    resumeDownloadUrl,
    isSubmitting,
    submitSuccess,
    submitError,
    studentUniqueId,
    instituteDepartment,
    instituteCourse,
    instituteBatch,
    instituteSection,
    enrollmentNumber,
    ownerUserId,
  ];

  ProfileBuilderState copyWith({
    String? name,
    String? mobile,
    String? gender,
    DateTime? dateOfBirth,
    List<String>? languages,
    List<String>? skills,
    String? education,
    String? experienceLevel,
    List<String>? selectedRoles,
    String? companyType,
    String? preferredCity,
    String? preferredLocality,
    String? companyName,
    String? jobTitle,
    String? yearsOfExperience,
    String? resumeFileName,
    String? resumeFilePath,
    PlatformFile? resumeFile,
    String? resumeDownloadUrl,
    bool? isSubmitting,
    bool? submitSuccess,
    String? submitError,
    String? studentUniqueId,
    String? instituteDepartment,
    String? instituteCourse,
    String? instituteBatch,
    String? instituteSection,
    String? enrollmentNumber,
    String? ownerUserId,
  }) {
    return ProfileBuilderState(
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      languages: languages ?? this.languages,
      skills: skills ?? this.skills,
      education: education ?? this.education,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      selectedRoles: selectedRoles ?? this.selectedRoles,
      companyType: companyType ?? this.companyType,
      preferredCity: preferredCity ?? this.preferredCity,
      preferredLocality: preferredLocality ?? this.preferredLocality,
      companyName: companyName ?? this.companyName,
      jobTitle: jobTitle ?? this.jobTitle,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      resumeFileName: resumeFileName ?? this.resumeFileName,
      resumeFilePath: resumeFilePath ?? this.resumeFilePath,
      resumeFile: resumeFile ?? this.resumeFile,
      resumeDownloadUrl: resumeDownloadUrl ?? this.resumeDownloadUrl,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitSuccess: submitSuccess ?? this.submitSuccess,
      submitError: submitError,
      studentUniqueId: studentUniqueId ?? this.studentUniqueId,
      instituteDepartment: instituteDepartment ?? this.instituteDepartment,
      instituteCourse: instituteCourse ?? this.instituteCourse,
      instituteBatch: instituteBatch ?? this.instituteBatch,
      instituteSection: instituteSection ?? this.instituteSection,
      enrollmentNumber: enrollmentNumber ?? this.enrollmentNumber,
      ownerUserId: ownerUserId ?? this.ownerUserId,
    );
  }
}

/// Personalize jobfeed state
class PersonalizeJobfeedState extends ProfileState {
  final String? selectedTrade;
  final String? selectedState;
  final String? selectedCity;
  final String? selectedSalaryRange;
  final String availability;
  final List<String> selectedSectors;
  final List<String> selectedJobTypes;
  final List<String> skills;

  const PersonalizeJobfeedState({
    this.selectedTrade,
    this.selectedState,
    this.selectedCity,
    this.selectedSalaryRange,
    required this.availability,
    required this.selectedSectors,
    required this.selectedJobTypes,
    required this.skills,
  });

  @override
  List<Object?> get props => [
    selectedTrade,
    selectedState,
    selectedCity,
    selectedSalaryRange,
    availability,
    selectedSectors,
    selectedJobTypes,
    skills,
  ];

  /// Copy with method for immutable state updates
  PersonalizeJobfeedState copyWith({
    String? selectedTrade,
    String? selectedState,
    String? selectedCity,
    String? selectedSalaryRange,
    String? availability,
    List<String>? selectedSectors,
    List<String>? selectedJobTypes,
    List<String>? skills,
  }) {
    return PersonalizeJobfeedState(
      selectedTrade: selectedTrade ?? this.selectedTrade,
      selectedState: selectedState ?? this.selectedState,
      selectedCity: selectedCity ?? this.selectedCity,
      selectedSalaryRange: selectedSalaryRange ?? this.selectedSalaryRange,
      availability: availability ?? this.availability,
      selectedSectors: selectedSectors ?? this.selectedSectors,
      selectedJobTypes: selectedJobTypes ?? this.selectedJobTypes,
      skills: skills ?? this.skills,
    );
  }
}

/// Location state
class LocationState extends ProfileState {
  final String? selectedLocation;
  final String searchQuery;
  final List<Map<String, String>> locations;

  const LocationState({
    this.selectedLocation,
    required this.searchQuery,
    required this.locations,
  });

  @override
  List<Object?> get props => [selectedLocation, searchQuery, locations];

  /// Filtered locations based on search
  List<Map<String, String>> get filteredLocations {
    if (searchQuery.isEmpty) {
      return locations;
    }
    return locations.where((location) {
      return location['name']!.toLowerCase().contains(
            searchQuery.toLowerCase(),
          ) ||
          location['address']!.toLowerCase().contains(
            searchQuery.toLowerCase(),
          );
    }).toList();
  }

  /// Copy with method for immutable state updates
  LocationState copyWith({
    String? selectedLocation,
    String? searchQuery,
    List<Map<String, String>>? locations,
  }) {
    return LocationState(
      selectedLocation: selectedLocation ?? this.selectedLocation,
      searchQuery: searchQuery ?? this.searchQuery,
      locations: locations ?? this.locations,
    );
  }
}

/// Location permission state
class LocationPermissionState extends ProfileState {
  final bool isProcessing;
  final bool permissionGranted;
  final bool permissionDenied;

  const LocationPermissionState({
    required this.isProcessing,
    required this.permissionGranted,
    required this.permissionDenied,
  });

  @override
  List<Object?> get props => [
    isProcessing,
    permissionGranted,
    permissionDenied,
  ];

  /// Copy with method for immutable state updates
  LocationPermissionState copyWith({
    bool? isProcessing,
    bool? permissionGranted,
    bool? permissionDenied,
  }) {
    return LocationPermissionState(
      isProcessing: isProcessing ?? this.isProcessing,
      permissionGranted: permissionGranted ?? this.permissionGranted,
      permissionDenied: permissionDenied ?? this.permissionDenied,
    );
  }
}

/// Job status tab state
class JobStatusTabState extends ProfileState {
  final int selectedTabIndex;

  const JobStatusTabState({required this.selectedTabIndex});

  @override
  List<Object?> get props => [selectedTabIndex];

  JobStatusTabState copyWith({int? selectedTabIndex}) {
    return JobStatusTabState(
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
    );
  }
}

/// Profile edit form state
class ProfileEditFormState extends ProfileState {
  final String name;
  final String email;
  final String phone;
  final bool isSaving;

  const ProfileEditFormState({
    required this.name,
    required this.email,
    required this.phone,
    this.isSaving = false,
  });

  @override
  List<Object?> get props => [name, email, phone, isSaving];

  ProfileEditFormState copyWith({
    String? name,
    String? email,
    String? phone,
    bool? isSaving,
  }) {
    return ProfileEditFormState(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

/// Profile changes saved state
class ProfileChangesSavedState extends ProfileState {
  const ProfileChangesSavedState();

  @override
  List<Object?> get props => [];
}

/// Skills edit form state
class SkillsEditFormState extends ProfileState {
  final List<String> skills;
  final bool isSaving;

  const SkillsEditFormState({required this.skills, this.isSaving = false});

  @override
  List<Object?> get props => [skills, isSaving];

  SkillsEditFormState copyWith({List<String>? skills, bool? isSaving}) {
    return SkillsEditFormState(
      skills: skills ?? this.skills,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

/// Skills changes saved state
class SkillsChangesSavedState extends ProfileState {
  const SkillsChangesSavedState();

  @override
  List<Object?> get props => [];
}

/// Resume Upload Success State
class ResumeUploadSuccess extends ProfileState {
  final String message;

  const ResumeUploadSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Certificate Upload Success State
class CertificateUploadSuccess extends ProfileState {
  final String message;

  const CertificateUploadSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Uploading File State
class UploadingFileState extends ProfileState {
  final String fileName;

  const UploadingFileState({required this.fileName});

  @override
  List<Object?> get props => [fileName];
}
