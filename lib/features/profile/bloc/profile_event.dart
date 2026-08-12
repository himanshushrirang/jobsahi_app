import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';

/// Profile events
abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
}

/// Load profile data event
class LoadProfileDataEvent extends ProfileEvent {
  final bool forceRefresh;

  const LoadProfileDataEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

/// Update profile event
class UpdateProfileEvent extends ProfileEvent {
  final String name;
  final String email;
  final String phone;
  final String location;
  final String bio;

  const UpdateProfileEvent({
    required this.name,
    required this.email,
    required this.phone,
    required this.location,
    required this.bio,
  });

  @override
  List<Object?> get props => [name, email, phone, location, bio];
}

/// Update profile image event
class UpdateProfileImageEvent extends ProfileEvent {
  final String imagePath;

  const UpdateProfileImageEvent({required this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}

/// Update job preferences event
class UpdateJobPreferencesEvent extends ProfileEvent {
  final List<String> preferredLocations;
  final List<String> preferredJobTypes;
  final String experienceLevel;
  final String salaryRange;

  const UpdateJobPreferencesEvent({
    required this.preferredLocations,
    required this.preferredJobTypes,
    required this.experienceLevel,
    required this.salaryRange,
  });

  @override
  List<Object?> get props => [
    preferredLocations,
    preferredJobTypes,
    experienceLevel,
    salaryRange,
  ];
}

/// Update skills event
class UpdateSkillsEvent extends ProfileEvent {
  final List<String> skills;

  const UpdateSkillsEvent({required this.skills});

  @override
  List<Object?> get props => [skills];
}

/// Update education event
class UpdateEducationEvent extends ProfileEvent {
  final String degree;
  final String institution;
  final String graduationYear;
  final String fieldOfStudy;

  const UpdateEducationEvent({
    required this.degree,
    required this.institution,
    required this.graduationYear,
    required this.fieldOfStudy,
  });

  @override
  List<Object?> get props => [
    degree,
    institution,
    graduationYear,
    fieldOfStudy,
  ];
}

/// Update experience event
class UpdateExperienceEvent extends ProfileEvent {
  final String company;
  final String position;
  final String startDate;
  final String? endDate;
  final String description;

  const UpdateExperienceEvent({
    required this.company,
    required this.position,
    required this.startDate,
    this.endDate,
    required this.description,
  });

  @override
  List<Object?> get props => [
    company,
    position,
    startDate,
    endDate,
    description,
  ];
}

/// Delete experience event
class DeleteExperienceEvent extends ProfileEvent {
  final int index;

  const DeleteExperienceEvent({required this.index});

  @override
  List<Object?> get props => [index];
}

/// Inline profile header update event
class UpdateProfileHeaderInlineEvent extends ProfileEvent {
  final String name;
  final String email;
  final String phone;
  final String location;
  final String? bio;
  final String? cgpa;

  const UpdateProfileHeaderInlineEvent({
    required this.name,
    required this.email,
    required this.phone,
    required this.location,
    this.bio,
    this.cgpa,
  });

  @override
  List<Object?> get props => [name, email, phone, location, bio, cgpa];
}

/// Inline resume update event
class UpdateProfileResumeInlineEvent extends ProfileEvent {
  final String fileName;
  final String? lastUpdated;
  final String? downloadUrl;

  const UpdateProfileResumeInlineEvent({
    required this.fileName,
    this.lastUpdated,
    this.downloadUrl,
  });

  @override
  List<Object?> get props => [fileName, lastUpdated, downloadUrl];
}

/// Inline contact details update event
class UpdateProfileContactInlineEvent extends ProfileEvent {
  final String email;
  final String phone;
  final String location;
  final String? gender;
  final String? dateOfBirth;
  final String? contactEmail;
  final String? contactPhone;

  const UpdateProfileContactInlineEvent({
    required this.email,
    required this.phone,
    required this.location,
    this.gender,
    this.dateOfBirth,
    this.contactEmail,
    this.contactPhone,
  });

  @override
  List<Object?> get props => [
    email,
    phone,
    location,
    gender,
    dateOfBirth,
    contactEmail,
    contactPhone,
  ];
}

/// Inline general information update event
class UpdateProfileGeneralInfoInlineEvent extends ProfileEvent {
  final String? gender;
  final String? dateOfBirth;
  final List<String> languages;
  final String? aadharNumber;

  const UpdateProfileGeneralInfoInlineEvent({
    this.gender,
    this.dateOfBirth,
    required this.languages,
    this.aadharNumber,
  });

  @override
  List<Object?> get props => [gender, dateOfBirth, languages, aadharNumber];
}

/// Inline social links update event
/// Supports array of social links with title and profile_url
class UpdateProfileSocialLinksInlineEvent extends ProfileEvent {
  final List<Map<String, dynamic>> socialLinks;

  const UpdateProfileSocialLinksInlineEvent({required this.socialLinks});

  @override
  List<Object?> get props => [socialLinks];
}

/// Inline certificates update event
class UpdateProfileCertificatesInlineEvent extends ProfileEvent {
  final List<Map<String, dynamic>> certificates;

  const UpdateProfileCertificatesInlineEvent({required this.certificates});

  @override
  List<Object?> get props => [certificates];
}

/// Inline skills update event
class UpdateProfileSkillsInlineEvent extends ProfileEvent {
  final List<String> skills;

  const UpdateProfileSkillsInlineEvent({required this.skills});

  @override
  List<Object?> get props => [skills];
}

/// Inline experience list update event
class UpdateProfileExperienceListEvent extends ProfileEvent {
  final List<Map<String, dynamic>> experience;

  const UpdateProfileExperienceListEvent({required this.experience});

  @override
  List<Object?> get props => [experience];
}

/// Inline education list update event
class UpdateProfileEducationListEvent extends ProfileEvent {
  final List<Map<String, dynamic>> education;

  const UpdateProfileEducationListEvent({required this.education});

  @override
  List<Object?> get props => [education];
}

/// Refresh profile data event
class RefreshProfileDataEvent extends ProfileEvent {
  const RefreshProfileDataEvent();

  @override
  List<Object?> get props => [];
}

/// Toggle section expand/collapse event
class ToggleSectionEvent extends ProfileEvent {
  final String section;

  const ToggleSectionEvent({required this.section});

  @override
  List<Object?> get props => [section];
}

/// Delete certificate event
class DeleteCertificateEvent extends ProfileEvent {
  final Map<String, dynamic> certificate;

  const DeleteCertificateEvent({required this.certificate});

  @override
  List<Object?> get props => [certificate];
}

/// Upload Profile Image Event
class UploadProfileImageEvent extends ProfileEvent {
  final PlatformFile file;

  const UploadProfileImageEvent(this.file);

  @override
  List<Object?> get props => [file];
}

/// Remove profile image event
class RemoveProfileImageEvent extends ProfileEvent {
  const RemoveProfileImageEvent();

  @override
  List<Object?> get props => [];
}

/// Profile builder (3-step onboarding) events
class UpdateProfileBuilderNameEvent extends ProfileEvent {
  final String name;
  const UpdateProfileBuilderNameEvent({required this.name});

  @override
  List<Object?> get props => [name];
}

class UpdateProfileBuilderMobileEvent extends ProfileEvent {
  final String mobile;
  const UpdateProfileBuilderMobileEvent({required this.mobile});

  @override
  List<Object?> get props => [mobile];
}

class UpdateProfileBuilderGenderEvent extends ProfileEvent {
  final String gender;
  const UpdateProfileBuilderGenderEvent({required this.gender});

  @override
  List<Object?> get props => [gender];
}

class UpdateProfileBuilderDobEvent extends ProfileEvent {
  final DateTime dateOfBirth;
  const UpdateProfileBuilderDobEvent({required this.dateOfBirth});

  @override
  List<Object?> get props => [dateOfBirth];
}

class ToggleProfileBuilderLanguageEvent extends ProfileEvent {
  final String language;
  final bool isSelected;
  const ToggleProfileBuilderLanguageEvent({
    required this.language,
    required this.isSelected,
  });

  @override
  List<Object?> get props => [language, isSelected];
}

class AddProfileBuilderSkillEvent extends ProfileEvent {
  final String skill;
  const AddProfileBuilderSkillEvent({required this.skill});

  @override
  List<Object?> get props => [skill];
}

class RemoveProfileBuilderSkillEvent extends ProfileEvent {
  final String skill;
  const RemoveProfileBuilderSkillEvent({required this.skill});

  @override
  List<Object?> get props => [skill];
}

class UpdateProfileBuilderSkillsEvent extends ProfileEvent {
  final List<String> skills;
  const UpdateProfileBuilderSkillsEvent({required this.skills});

  @override
  List<Object?> get props => [skills];
}

class UpdateProfileBuilderEducationEvent extends ProfileEvent {
  final String education;
  const UpdateProfileBuilderEducationEvent({required this.education});

  @override
  List<Object?> get props => [education];
}

class UpdateProfileBuilderExperienceLevelEvent extends ProfileEvent {
  final String experienceLevel; // Fresher / Experienced
  const UpdateProfileBuilderExperienceLevelEvent({
    required this.experienceLevel,
  });

  @override
  List<Object?> get props => [experienceLevel];
}

class ToggleProfileBuilderRoleEvent extends ProfileEvent {
  final String role;
  final bool isSelected;
  const ToggleProfileBuilderRoleEvent({
    required this.role,
    required this.isSelected,
  });

  @override
  List<Object?> get props => [role, isSelected];
}

class UpdateProfileBuilderRolesEvent extends ProfileEvent {
  final List<String> roles;
  const UpdateProfileBuilderRolesEvent({required this.roles});

  @override
  List<Object?> get props => [roles];
}

class UpdateProfileBuilderCompanyTypeEvent extends ProfileEvent {
  final String companyType; // Startup / MNC
  const UpdateProfileBuilderCompanyTypeEvent({required this.companyType});

  @override
  List<Object?> get props => [companyType];
}

class UpdateProfileBuilderPreferredCityEvent extends ProfileEvent {
  final String preferredCity;
  const UpdateProfileBuilderPreferredCityEvent({required this.preferredCity});

  @override
  List<Object?> get props => [preferredCity];
}

class UpdateProfileBuilderPreferredLocalityEvent extends ProfileEvent {
  final String preferredLocality;
  const UpdateProfileBuilderPreferredLocalityEvent({
    required this.preferredLocality,
  });

  @override
  List<Object?> get props => [preferredLocality];
}

class UpdateProfileBuilderWorkExperienceEvent extends ProfileEvent {
  final String companyName;
  final String jobTitle;
  final String yearsOfExperience;
  const UpdateProfileBuilderWorkExperienceEvent({
    required this.companyName,
    required this.jobTitle,
    required this.yearsOfExperience,
  });

  @override
  List<Object?> get props => [companyName, jobTitle, yearsOfExperience];
}

// class UpdateProfileBuilderResumeEvent extends ProfileEvent {
//   final String fileName;
//   final String filePath;

//   const UpdateProfileBuilderResumeEvent({
//     required this.fileName,
//     required this.filePath,
//   });

//   @override
//   List<Object?> get props => [fileName, filePath];
// }

class UpdateProfileBuilderResumeEvent extends ProfileEvent {
  final PlatformFile file;

  const UpdateProfileBuilderResumeEvent({required this.file});

  @override
  List<Object?> get props => [file];
}

class SubmitProfileBuilderEvent extends ProfileEvent {
  const SubmitProfileBuilderEvent();

  @override
  List<Object?> get props => [];
}

class InitializeProfileBuilderEvent extends ProfileEvent {
  final bool force;
  const InitializeProfileBuilderEvent({this.force = false});

  @override
  List<Object?> get props => [force];
}

class ResetProfileSessionEvent extends ProfileEvent {
  const ResetProfileSessionEvent();

  @override
  List<Object?> get props => [];
}

/// Personalize jobfeed events
class UpdateSelectedTradeEvent extends ProfileEvent {
  final String trade;

  const UpdateSelectedTradeEvent({required this.trade});

  @override
  List<Object?> get props => [trade];
}

class UpdateSelectedStateEvent extends ProfileEvent {
  final String state;

  const UpdateSelectedStateEvent({required this.state});

  @override
  List<Object?> get props => [state];
}

class UpdateSelectedCityEvent extends ProfileEvent {
  final String city;

  const UpdateSelectedCityEvent({required this.city});

  @override
  List<Object?> get props => [city];
}

class UpdateSelectedSalaryRangeEvent extends ProfileEvent {
  final String salaryRange;

  const UpdateSelectedSalaryRangeEvent({required this.salaryRange});

  @override
  List<Object?> get props => [salaryRange];
}

class UpdateAvailabilityEvent extends ProfileEvent {
  final String availability;

  const UpdateAvailabilityEvent({required this.availability});

  @override
  List<Object?> get props => [availability];
}

class ToggleJobSectorEvent extends ProfileEvent {
  final String sector;
  final bool isSelected;

  const ToggleJobSectorEvent({required this.sector, required this.isSelected});

  @override
  List<Object?> get props => [sector, isSelected];
}

class ToggleJobTypeEvent extends ProfileEvent {
  final String jobType;
  final bool isSelected;

  const ToggleJobTypeEvent({required this.jobType, required this.isSelected});

  @override
  List<Object?> get props => [jobType, isSelected];
}

class AddSkillEvent extends ProfileEvent {
  final String skill;

  const AddSkillEvent({required this.skill});

  @override
  List<Object?> get props => [skill];
}

class RemoveSkillEvent extends ProfileEvent {
  final String skill;

  const RemoveSkillEvent({required this.skill});

  @override
  List<Object?> get props => [skill];
}

/// Location events
class UpdateSearchQueryEvent extends ProfileEvent {
  final String searchQuery;

  const UpdateSearchQueryEvent({required this.searchQuery});

  @override
  List<Object?> get props => [searchQuery];
}

class SelectLocationEvent extends ProfileEvent {
  final String locationName;

  const SelectLocationEvent({required this.locationName});

  @override
  List<Object?> get props => [locationName];
}

/// Location permission events
class RequestLocationPermissionEvent extends ProfileEvent {
  const RequestLocationPermissionEvent();

  @override
  List<Object?> get props => [];
}

class LocationPermissionGrantedEvent extends ProfileEvent {
  const LocationPermissionGrantedEvent();

  @override
  List<Object?> get props => [];
}

class LocationPermissionDeniedEvent extends ProfileEvent {
  const LocationPermissionDeniedEvent();

  @override
  List<Object?> get props => [];
}

/// Change job status tab event
class ChangeJobStatusTabEvent extends ProfileEvent {
  final int tabIndex;

  const ChangeJobStatusTabEvent({required this.tabIndex});

  @override
  List<Object?> get props => [tabIndex];
}

/// Update profile edit form event
class UpdateProfileEditFormEvent extends ProfileEvent {
  final String name;
  final String email;
  final String phone;

  const UpdateProfileEditFormEvent({
    required this.name,
    required this.email,
    required this.phone,
  });

  @override
  List<Object?> get props => [name, email, phone];
}

/// Save profile changes event
class SaveProfileChangesEvent extends ProfileEvent {
  const SaveProfileChangesEvent();

  @override
  List<Object?> get props => [];
}

/// Update skills list event
class UpdateSkillsListEvent extends ProfileEvent {
  final List<String> skills;

  const UpdateSkillsListEvent({required this.skills});

  @override
  List<Object?> get props => [skills];
}

/// Save skills changes event
class SaveSkillsChangesEvent extends ProfileEvent {
  const SaveSkillsChangesEvent();

  @override
  List<Object?> get props => [];
}

/// Upload Resume Event
class UploadResumeEvent extends ProfileEvent {
  final PlatformFile file;

  const UploadResumeEvent(this.file);

  @override
  List<Object?> get props => [file];
}

/// Upload Certificate Event
class UploadCertificateEvent extends ProfileEvent {
  final PlatformFile file;

  const UploadCertificateEvent(this.file);

  @override
  List<Object?> get props => [file];
}
