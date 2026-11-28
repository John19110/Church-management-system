import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'locale_format.dart';
import 'weekday_l10n.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  /// Use when [BuildContext] is unavailable (e.g. error mappers with [Locale]).
  static AppLocalizations forLocale(Locale locale) => AppLocalizations(locale);

  static const delegate = _AppLocalizationsDelegate();

  static const supportedLocales = [Locale('en'), Locale('ar')];

  static const localizationsDelegates = <LocalizationsDelegate>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  String _t(String key) {
    return _translations[locale.languageCode]?[key] ??
        _translations['en']![key] ??
        key;
  }

  // ── Auth ──────────────────────────────────────────────────────────────────
  String get login => _t('login');
  String get register => _t('register');
  String get name => _t('name');
  String get password => _t('password');
  String get enterName => _t('enterName');
  String get enterPassword => _t('enterPassword');
  String get nameRequired => _t('nameRequired');
  String get passwordRequired => _t('passwordRequired');
  String get dontHaveAccount => _t('dontHaveAccount');
  String get createAccount => _t('createAccount');
  String get confirmPassword => _t('confirmPassword');
  String get enterConfirmPassword => _t('enterConfirmPassword');
  String get pleaseConfirmPassword => _t('pleaseConfirmPassword');
  String get phoneNumber => _t('phoneNumber');
  String get enterPhoneNumber => _t('enterPhoneNumber');
  String get phoneRequired => _t('phoneRequired');
  String get passwordTooShort => _t('passwordTooShort');
  String get passwordsDoNotMatch => _t('passwordsDoNotMatch');
  String get alreadyHaveAccount => _t('alreadyHaveAccount');

  // ── Dashboard ─────────────────────────────────────────────────────────────
  String get dashboard => _t('dashboard');
  String get welcome => _t('welcome');
  String get sundaySchoolManagement => _t('sundaySchoolManagement');
  String get quickAccess => _t('quickAccess');
  String get members => _t('members');
  String get attendance => _t('attendance');
  String get groups => _t('groups');
  String get classrooms => _t('classrooms');
  String get servants => _t('servants');
  String get logout => _t('logout');
  String get deleteAccount => _t('deleteAccount');
  String get deleteAccountTitle => _t('deleteAccountTitle');
  String get deleteAccountWarning => _t('deleteAccountWarning');
  String get deleteAccountSuccess => _t('deleteAccountSuccess');
  String get deleteAccountFailure => _t('deleteAccountFailure');
  String get deletingAccount => _t('deletingAccount');
  String get sundaySchool => _t('sundaySchool');
  String get managementSystem => _t('managementSystem');

  /// Product name shown as the browser tab title on web and the task-switcher
  /// label elsewhere. Drives `MaterialApp.title`, so it follows the locale.
  String get appTitle => _t('appTitle');

  // ── Children ──────────────────────────────────────────────────────────────
  String get noMembers => _t('noMembers');
  String get addMember => _t('addMember');
  String get editMember => _t('editMember');
  String get memberDetails => _t('memberDetails');
  String get search => _t('search');
  String get searchMembers => _t('searchMembers');
  String get firstName => _t('firstName');
  String get middleName => _t('middleName');
  String get lastName => _t('lastName');
  String get fullName => _t('fullName');
  String get gender => _t('gender');
  String get male => _t('male');
  String get female => _t('female');
  String get address => _t('address');
  String get dateOfBirth => _t('dateOfBirth');
  String get joiningDate => _t('joiningDate');
  String get classroomId => _t('classroomId');
  String get phoneNumbers => _t('phoneNumbers');
  String get relation => _t('relation');
  String get phone => _t('phone');
  String get save => _t('save');
  String get delete => _t('delete');
  String get cancel => _t('cancel');
  String get deleteMember => _t('deleteMember');
  String get confirmDeleteMember => _t('confirmDeleteMember');
  String get memberAddedSuccessfully => _t('memberAddedSuccessfully');
  String get memberUpdatedSuccessfully => _t('memberUpdatedSuccessfully');
  String get memberDeletedSuccessfully => _t('memberDeletedSuccessfully');
  String get firstNameRequired => _t('firstNameRequired');
  String get dobRequired => _t('dobRequired');
  String get joiningDateRequired => _t('joiningDateRequired');
  String get spiritualDateOfBirth => _t('spiritualDateOfBirth');
  String get haveBrothersInProgram => _t('haveBrothersInProgram');
  String get brothersNamesSection => _t('brothersNamesSection');
  String get brotherName => _t('brotherName');
  String get addBrotherName => _t('addBrotherName');
  String get memberNotesSection => _t('memberNotesSection');
  String get addNoteLine => _t('addNoteLine');
  String get noteLine => _t('noteLine');
  String get lastAttendanceDate => _t('lastAttendanceDate');
  String get totalDaysAttended => _t('totalDaysAttended');
  String get discipline => _t('discipline');
  String get fatherName => _t('fatherName');
  String get familyName => _t('familyName');
  String get memberSectionPersonal => _t('memberSectionPersonal');
  String get memberSectionDates => _t('memberSectionDates');
  String get disciplineStatus => _t('disciplineStatus');
  String get disciplineStatusHint => _t('disciplineStatusHint');
  String get fullNameComputedHint => _t('fullNameComputedHint');
  String get optionalLabel => _t('optionalLabel');
  String get clearLabel => _t('clearLabel');
  String get haveBrothersQuestion => _t('haveBrothersQuestion');
  String get addPhoneNumber => _t('addPhoneNumber');
  String get removePhoneNumber => _t('removePhoneNumber');
  String get selectFromContacts => _t('selectFromContacts');
  String get contactsPermissionDenied => _t('contactsPermissionDenied');
  String get contactsPermissionPermanentlyDenied =>
      _t('contactsPermissionPermanentlyDenied');
  String get openAppSettings => _t('openAppSettings');
  String get contactHasNoPhone => _t('contactHasNoPhone');
  String get selectContactPhoneNumber => _t('selectContactPhoneNumber');
  String get contactsPickerUnavailable => _t('contactsPickerUnavailable');
  String get contactsPickerFailed => _t('contactsPickerFailed');
  String get removeBrother => _t('removeBrother');
  String get removeNote => _t('removeNote');
  String get phoneRelationMember => _t('phoneRelationMember');
  String get phoneRelationFather => _t('phoneRelationFather');
  String get phoneRelationMother => _t('phoneRelationMother');
  String get phoneRelationBrother => _t('phoneRelationBrother');
  String get phoneRelationSister => _t('phoneRelationSister');
  String get phoneRelationGuardian => _t('phoneRelationGuardian');
  String get phoneRelationOther => _t('phoneRelationOther');
  String get invalidPhoneFormat => _t('invalidPhoneFormat');
  String get relationRequiredWhenPhone => _t('relationRequiredWhenPhone');
  String get classroomIdsOptional => _t('classroomIdsOptional');
  String get weeklyAppointmentHint => _t('weeklyAppointmentHint');
  String get invalidWeeklyAppointment => _t('invalidWeeklyAppointment');
  String get meetingDayOfWeek => _t('meetingDayOfWeek');
  String get weekdaySaturday => _t('weekdaySaturday');
  String get weekdaySunday => _t('weekdaySunday');
  String get weekdayMonday => _t('weekdayMonday');
  String get weekdayTuesday => _t('weekdayTuesday');
  String get weekdayWednesday => _t('weekdayWednesday');
  String get weekdayThursday => _t('weekdayThursday');
  String get weekdayFriday => _t('weekdayFriday');

  // ── Servants ──────────────────────────────────────────────────────────────
  String get noServants => _t('noServants');
  String get addServant => _t('addServant');
  String get editServant => _t('editServant');
  String get servantDetails => _t('servantDetails');
  String get birthDate => _t('birthDate');
  String get deleteServant => _t('deleteServant');
  String get confirmDeleteServant => _t('confirmDeleteServant');
  String get servantAddedSuccessfully => _t('servantAddedSuccessfully');
  String get servantUpdatedSuccessfully => _t('servantUpdatedSuccessfully');
  String get servantDeletedSuccessfully => _t('servantDeletedSuccessfully');
  String get deleteMeeting => _t('deleteMeeting');
  String get confirmDeleteMeeting => _t('confirmDeleteMeeting');
  String get meetingDeletedSuccessfully => _t('meetingDeletedSuccessfully');
  String get deleteClassroom => _t('deleteClassroom');
  String get confirmDeleteClassroom => _t('confirmDeleteClassroom');
  String get classroomDeletedSuccessfully => _t('classroomDeletedSuccessfully');
  String get leaderServantLabel => _t('leaderServantLabel');
  String get assignedServantsLabel => _t('assignedServantsLabel');
  String get noServantsAssigned => _t('noServantsAssigned');

  // ── Registration ──────────────────────────────────────────────────────────
  String get churchId => _t('churchId');
  String get enterChurchId => _t('enterChurchId');
  String get churchIdRequired => _t('churchIdRequired');
  String get churchOrMeetingIdLabel => _t('churchOrMeetingIdLabel');
  String get enterChurchOrMeetingId => _t('enterChurchOrMeetingId');
  String get churchOrMeetingIdRequired => _t('churchOrMeetingIdRequired');
  String get requestedMeetingNameChurchIdHint =>
      _t('requestedMeetingNameChurchIdHint');
  String get meetingAdminPhoneChurchIdHint =>
      _t('meetingAdminPhoneChurchIdHint');
  String get meetingId => _t('meetingId');
  String get enterMeetingId => _t('enterMeetingId');
  String get meetingIdRequired => _t('meetingIdRequired');
  String get churchName => _t('churchName');
  String get enterChurchName => _t('enterChurchName');
  String get churchNameRequired => _t('churchNameRequired');
  String get meetingName => _t('meetingName');
  String get enterMeetingName => _t('enterMeetingName');
  String get meetingNameRequired => _t('meetingNameRequired');
  String get selectRegistrationType => _t('selectRegistrationType');
  String get registerTypeServant => _t('registerTypeServant');
  String get registerTypeChurchAdmin => _t('registerTypeChurchAdmin');
  String get registerTypeMeetingAdmin => _t('registerTypeMeetingAdmin');
  String get churchExistsQuestion => _t('churchExistsQuestion');
  String get churchExistsYes => _t('churchExistsYes');
  String get churchExistsNo => _t('churchExistsNo');
  String get joinExistingChurchTitle => _t('joinExistingChurchTitle');
  String get meetingAdminPhone => _t('meetingAdminPhone');
  String get enterMeetingAdminPhone => _t('enterMeetingAdminPhone');
  String get meetingAdminPhoneRequired => _t('meetingAdminPhoneRequired');
  String get noMeetingsToAssign => _t('noMeetingsToAssign');
  String get weeklyAppointment => _t('weeklyAppointment');
  String get weeklyAppointmentRequired => _t('weeklyAppointmentRequired');
  String get phoneAlreadyUsed => _t('phoneAlreadyUsed');
  String get phoneInvalid => _t('phoneInvalid');
  String get churchNameAlreadyExists => _t('churchNameAlreadyExists');
  String get churchOrMeetingNotFound => _t('churchOrMeetingNotFound');
  String get churchOrMeetingIdInvalid => _t('churchOrMeetingIdInvalid');
  String get meetingAdminPhoneRequiredForServants =>
      _t('meetingAdminPhoneRequiredForServants');
  String get registrationUsernameConflict => _t('registrationUsernameConflict');
  String get meetingNotInChurch => _t('meetingNotInChurch');
  String get validationFailed => _t('validationFailed');
  String get confirmPasswordRequired => _t('confirmPasswordRequired');
  String get passwordRequiresDigit => _t('passwordRequiresDigit');
  String get passwordRequiresLower => _t('passwordRequiresLower');
  String get passwordRequiresUpper => _t('passwordRequiresUpper');
  String get passwordRequiresNonAlphanumeric =>
      _t('passwordRequiresNonAlphanumeric');
  String get registrationDataInvalid => _t('registrationDataInvalid');
  String get churchAlreadyExists => _t('churchAlreadyExists');
  String get passwordMustContainAtLeast6 => _t('passwordMustContainAtLeast6');

  // ── Attendance ────────────────────────────────────────────────────────────
  String get takeAttendance => _t('takeAttendance');
  String get viewAttendance => _t('viewAttendance');
  String get notes => _t('notes');
  String get sessionNotes => _t('sessionNotes');
  String get present => _t('present');
  String get absent => _t('absent');
  String get late => _t('late');
  String get excused => _t('excused');
  String get homework => _t('homework');
  String get tools => _t('tools');
  String get status => _t('status');
  String get submit => _t('submit');
  String get sessionId => _t('sessionId');
  String get load => _t('load');
  String get markAllPresent => _t('markAllPresent');
  String get enterClassroomAndLoad => _t('enterClassroomAndLoad');
  String get attendanceSaved => _t('attendanceSaved');
  String get loadMembersFirst => _t('loadMembersFirst');
  String get enterClassroomId => _t('enterClassroomId');
  String get sessionInfo => _t('sessionInfo');
  String get date => _t('date');
  String get records => _t('records');
  String get lightMode => _t('lightMode');
  String get darkMode => _t('darkMode');
  String get language => _t('language');
  String get english => _t('english');
  String get arabic => _t('arabic');

  // ── Roles / Admin ─────────────────────────────────────────────────────────
  String get admin => _t('admin');
  String get superAdmin => _t('superAdmin');
  String get pendingServants => _t('pendingServants');
  String get pendingAdmins => _t('pendingAdmins');
  String get openPendingServants => _t('openPendingServants');
  String get approve => _t('approve');
  String get reject => _t('reject');
  String get assign => _t('assign');
  String get assignClass => _t('assignClass');
  String get assignClassroom => _t('assignClassroom');
  String get classroom => _t('classroom');
  String get selectClassroom => _t('selectClassroom');
  String get pleaseSelectClassroom => _t('pleaseSelectClassroom');
  String get classAssigned => _t('classAssigned');
  String get noPendingServants => _t('noPendingServants');
  String get noPendingAdmins => _t('noPendingAdmins');
  String get noName => _t('noName');
  String get noPhone => _t('noPhone');
  String get rejectServantTitle => _t('rejectServantTitle');
  String get rejectAdminTitle => _t('rejectAdminTitle');
  String get rejectThisUser => _t('rejectThisUser');
  String get approvedUser => _t('approvedUser');
  String get rejectedUser => _t('rejectedUser');
  String get assignClassTooltip => _t('assignClassTooltip');
  // Church user approval workflow
  String get pendingUsers => _t('pendingUsers');
  String get noPendingUsers => _t('noPendingUsers');
  String get requestedMeetingName => _t('requestedMeetingName');
  String get enterRequestedMeetingName => _t('enterRequestedMeetingName');
  String get requestedMeetingNameRequired => _t('requestedMeetingNameRequired');
  String get requestedMeetingLabel => _t('requestedMeetingLabel');
  String get requestedRoleLabel => _t('requestedRoleLabel');
  String get registrationDateLabel => _t('registrationDateLabel');
  String get publicChurchIdLabel => _t('publicChurchIdLabel');
  String get approveUserTitle => _t('approveUserTitle');
  String get meetingSelectionRequired => _t('meetingSelectionRequired');
  String get rejectReasonOptional => _t('rejectReasonOptional');
  String get accountPendingApproval => _t('accountPendingApproval');
  String get accountRejected => _t('accountRejected');
  String get couldNotVerifyRole => _t('couldNotVerifyRole');
  String get adminOnlyScreen => _t('adminOnlyScreen');
  String get noRoleFoundPleaseRelogin => _t('noRoleFoundPleaseRelogin');

  // ── Meetings (Super Admin dialogs) ────────────────────────────────────────
  String get addMeeting => _t('addMeeting');
  String get add => _t('add');
  String get meetingAddedSuccessfully => _t('meetingAddedSuccessfully');
  String get meetingNameLabel => _t('meetingNameLabel');
  String get enterMeetingNameHint => _t('enterMeetingNameHint');
  String get meetingNameRequiredGeneric => _t('meetingNameRequiredGeneric');
  String get dayOfWeekRequired => _t('dayOfWeekRequired');
  String get weeklyAppointmentTime => _t('weeklyAppointmentTime');
  String get weeklyAppointmentTimeRequired =>
      _t('weeklyAppointmentTimeRequired');
  String get divideMeetingIntoClassroomsQuestion =>
      _t('divideMeetingIntoClassroomsQuestion');
  String get divideMeetingIntoClassroomsHint =>
      _t('divideMeetingIntoClassroomsHint');
  String get yesDivideIntoClassrooms => _t('yesDivideIntoClassrooms');
  String get noKeepMeetingWithoutClassrooms =>
      _t('noKeepMeetingWithoutClassrooms');
  String get meetingAttendance => _t('meetingAttendance');
  String get noMembersInMeetingYet => _t('noMembersInMeetingYet');
  String get meetingHome => _t('meetingHome');
  String get attendanceCriteria => _t('attendanceCriteria');
  String get addAttendanceCriterion => _t('addAttendanceCriterion');
  String get editAttendanceCriterion => _t('editAttendanceCriterion');
  String get deleteAttendanceCriterion => _t('deleteAttendanceCriterion');
  String get deleteAttendanceCriterionConfirm =>
      _t('deleteAttendanceCriterionConfirm');
  String get criterionDisplayName => _t('criterionDisplayName');
  String get criterionDisplayNameAr => _t('criterionDisplayNameAr');
  String get criterionDisplayNameRequired => _t('criterionDisplayNameRequired');
  String get criterionAddedSuccessfully => _t('criterionAddedSuccessfully');
  String get criterionUpdatedSuccessfully => _t('criterionUpdatedSuccessfully');
  String get criterionDeletedSuccessfully => _t('criterionDeletedSuccessfully');
  String get noAttendanceCriteriaYet => _t('noAttendanceCriteriaYet');
  String get active => _t('active');
  String get inactive => _t('inactive');

  // ── Servant ───────────────────────────────────────────────────────────────
  String get servant => _t('servant');
  String get servantOnlyScreen => _t('servantOnlyScreen');

  // ── Notifications ─────────────────────────────────────────────────────────
  String get notifications => _t('notifications');
  String get noNotificationsYet => _t('noNotificationsYet');

  // ── groups ────────────────────────────────────────────────────────────
  String get classroomsHome => _t('classroomsHome');
  String get classroomsTitleWithMeeting => _t('classroomsTitleWithMeeting');
  String get addClassroom => _t('addClassroom');
  String get classroomNameLabel => _t('classroomNameLabel');
  String get enterClassroomNameHint => _t('enterClassroomNameHint');
  String get classroomNameRequiredGeneric => _t('classroomNameRequiredGeneric');
  String get ageOfMembersLabel => _t('ageOfMembersLabel');
  String get numberOfDisciplineMembersLabel =>
      _t('numberOfDisciplineMembersLabel');
  String get totalMembersCountLabel => _t('totalMembersCountLabel');
  String get photoLabel => _t('photoLabel');
  String get enterAgeRangeHint => _t('enterAgeRangeHint');
  String get ageOfMembersRequiredGeneric => _t('ageOfMembersRequiredGeneric');
  String get classroomAddedSuccessfully => _t('classroomAddedSuccessfully');
  String get visibleClassrooms => _t('visibleClassrooms');
  String get noVisibleClassroomsFound => _t('noVisibleClassroomsFound');
  String get attendanceHistory => _t('attendanceHistory');

  // ── Members / Common actions ──────────────────────────────────────────────
  String get retry => _t('retry');
  String get couldNotLoadMembers => _t('couldNotLoadMembers');
  String get noMembersInClassroomYet => _t('noMembersInClassroomYet');
  String get memberNumber => _t('memberNumber');
  String get classroomInvalidMissingId => _t('classroomInvalidMissingId');
  String get membersHeading => _t('membersHeading');
  String get ageGroupLabel => _t('ageGroupLabel');
  String get pastAttendanceSessions => _t('pastAttendanceSessions');
  String get servantsLabel => _t('servantsLabel');

  // ── Meetings detail ───────────────────────────────────────────────────────
  String get meetingDetails => _t('meetingDetails');
  String get nameLabel => _t('nameLabel');
  String get dayOfWeekLabel => _t('dayOfWeekLabel');
  String get weeklyAppointmentLabel => _t('weeklyAppointmentLabel');
  String get servantsCountLabel => _t('servantsCountLabel');
  String get membersCountLabel => _t('membersCountLabel');
  String get addUpdateRemoveMembers => _t('addUpdateRemoveMembers');
  String get manageServants => _t('manageServants');
  String get home => _t('home');
  String get approvals => _t('approvals');
  String get approvalsSubtitle => _t('approvalsSubtitle');
  String get assignedMembersScopeHint => _t('assignedMembersScopeHint');
  String get allMembersScopeHint => _t('allMembersScopeHint');
  String get noMembersYetTitle => _t('noMembersYetTitle');
  String get noMembersYetBody => _t('noMembersYetBody');
  String get noMembersSearchTitle => _t('noMembersSearchTitle');
  String get noMembersSearchBody => _t('noMembersSearchBody');
  String get noMeetingsYetTitle => _t('noMeetingsYetTitle');
  String get noMeetingsYetBody => _t('noMeetingsYetBody');
  String get noServantsYetTitle => _t('noServantsYetTitle');
  String get noServantsYetBody => _t('noServantsYetBody');
  String get pendingRequests => _t('pendingRequests');
  String pendingRequestsCount(int count) =>
      _t('pendingRequestsCount').replaceAll('{count}', '$count');
  String get noPendingRequests => _t('noPendingRequests');
  String get noPendingRequestsBody => _t('noPendingRequestsBody');
  String get activeServants => _t('activeServants');
  String get searchServants => _t('searchServants');
  String get requestedAccess => _t('requestedAccess');
  String get approveRequestTitle => _t('approveRequestTitle');
  String approveRequestBody(String name, String role) => _t(
    'approveRequestBody',
  ).replaceAll('{name}', name).replaceAll('{role}', role);
  String get rejectRequestTitle => _t('rejectRequestTitle');
  String get rejectRequestBody => _t('rejectRequestBody');
  String get requestApproved => _t('requestApproved');
  String get requestRejected => _t('requestRejected');
  String get requestApproveFailed => _t('requestApproveFailed');
  String get requestAlreadyProcessed => _t('requestAlreadyProcessed');
  String get servantActive => _t('servantActive');
  String get churchLanguages => _t('churchLanguages');
  String get churchLanguagesDescription => _t('churchLanguagesDescription');
  String get defaultLanguage => _t('defaultLanguage');
  String get usersChoosePreferredLanguage => _t('usersChoosePreferredLanguage');
  String removeLanguageTitle(String language) =>
      _t('removeLanguageTitle').replaceAll('{language}', language);
  String removeLanguageBody(String language) =>
      _t('removeLanguageBody').replaceAll('{language}', language);
  String removeLanguageConfirm(String language) =>
      _t('removeLanguageConfirm').replaceAll('{language}', language);
  String get appLanguage => _t('appLanguage');
  String get applicationLanguage => _t('applicationLanguage');
  String get applicationLanguageDescription =>
      _t('applicationLanguageDescription');
  String get customizationLanguage => _t('customizationLanguage');
  String get customizationLanguageDescription =>
      _t('customizationLanguageDescription');
  String get customizationWorkingLanguageHint =>
      _t('customizationWorkingLanguageHint');
  String get customizationLanguagesTitle => _t('customizationLanguagesTitle');
  String get customizationLanguagesSetupIntro =>
      _t('customizationLanguagesSetupIntro');
  String get customizationLanguagesSetupPurpose =>
      _t('customizationLanguagesSetupPurpose');
  String customizationLanguagesYourLanguage(String language) => _t(
    'customizationLanguagesYourLanguage',
  ).replaceAll('{language}', language);
  String customizationLanguagesOtherQuestion(String language) => _t(
    'customizationLanguagesOtherQuestion',
  ).replaceAll('{language}', language);
  String get customizationLanguagesPreviewTitle =>
      _t('customizationLanguagesPreviewTitle');
  String get customizationLanguagesSummaryBody =>
      _t('customizationLanguagesSummaryBody');
  String get customizationLanguagesAnswerRequired =>
      _t('customizationLanguagesAnswerRequired');
  String get customizationLanguagesSaveFailed =>
      _t('customizationLanguagesSaveFailed');
  String get customizationNamePerLanguageHint =>
      _t('customizationNamePerLanguageHint');
  String get continueLabel => _t('continueLabel');
  String get editLabel => _t('editLabel');
  String get chooseYourLanguage => _t('chooseYourLanguage');
  String get chooseYourLanguageHint => _t('chooseYourLanguageHint');
  String get arabicTranslationOptional => _t('arabicTranslationOptional');
  String get translationMissing => _t('translationMissing');
  String get missingTranslationWarning => _t('missingTranslationWarning');
  String get saveAnyway => _t('saveAnyway');
  String get customization => _t('customization');
  String get customizeYourChurch => _t('customizeYourChurch');
  String get customizationIntro => _t('customizationIntro');
  String get customFieldsLanding => _t('customFieldsLanding');
  String get customFieldsExamples => _t('customFieldsExamples');
  String get customFeaturesLanding => _t('customFeaturesLanding');
  String get noCustomFeaturesYetBody => _t('noCustomFeaturesYetBody');
  String get optionalFeatures => _t('optionalFeatures');
  String get optionalFeaturesLanding => _t('optionalFeaturesLanding');
  String get noOptionalModulesYet => _t('noOptionalModulesYet');
  String get stockModule => _t('stockModule');
  String get addStockItem => _t('addStockItem');
  String get editStockItem => _t('editStockItem');
  String get deleteStockItem => _t('deleteStockItem');
  String confirmDeleteStockItem(String name) =>
      _t('confirmDeleteStockItem').replaceAll('{name}', name);
  String get noStockItemsYet => _t('noStockItemsYet');
  String get stockAmount => _t('stockAmount');
  String get stockDescription => _t('stockDescription');
  String get stockDescriptionAr => _t('stockDescriptionAr');
  String get stockItemCreated => _t('stockItemCreated');
  String get stockItemUpdated => _t('stockItemUpdated');
  String get stockItemDeleted => _t('stockItemDeleted');
  String get amountCannotBeNegative => _t('amountCannotBeNegative');
  String get stockInvalidAmount => _t('stockInvalidAmount');
  String get moduleNotEnabled => _t('moduleNotEnabled');
  String get arabicTranslationMissing => _t('arabicTranslationMissing');
  String get englishTranslationMissing => _t('englishTranslationMissing');
  String get fieldNameHelp => _t('fieldNameHelp');
  String get showPassword => _t('showPassword');
  String get hidePassword => _t('hidePassword');
  String get loginFailedNoToken => _t('loginFailedNoToken');
  String get close => _t('close');
  String get memberExcelConfirmUpdateTitle =>
      _t('memberExcelConfirmUpdateTitle');
  String get memberExcelConfirmUpdateBody => _t('memberExcelConfirmUpdateBody');
  String get englishShort => _t('englishShort');
  String get arabicShort => _t('arabicShort');

  // ── Profile / Forms ───────────────────────────────────────────────────────
  String get profile => _t('profile');
  String get editProfile => _t('editProfile');
  String get profileInformation => _t('profileInformation');
  String get servantInformation => _t('servantInformation');
  String get appSettings => _t('appSettings');
  String get accountSection => _t('accountSection');
  String get dangerZone => _t('dangerZone');
  String get appearance => _t('appearance');
  String get appearanceDescription => _t('appearanceDescription');
  String get appearanceLight => _t('appearanceLight');
  String get appearanceDark => _t('appearanceDark');
  String get appearanceSystem => _t('appearanceSystem');
  String get settings => _t('settings');
  String get memberExcelTitle => _t('memberExcelTitle');
  String get memberExcelChurchTitle => _t('memberExcelChurchTitle');
  String get memberExcelInstructionsTitle => _t('memberExcelInstructionsTitle');
  String get memberExcelInstructionsBody => _t('memberExcelInstructionsBody');
  String get memberExcelNameRequiredHint => _t('memberExcelNameRequiredHint');
  String get memberExcelDownloadTemplate => _t('memberExcelDownloadTemplate');
  String get memberExcelImportMembers => _t('memberExcelImportMembers');
  String get memberExcelExportMembers => _t('memberExcelExportMembers');
  String get memberExcelExportTitle => _t('memberExcelExportTitle');
  String get memberExcelExportHint => _t('memberExcelExportHint');
  String get memberExcelTemplateDownloaded =>
      _t('memberExcelTemplateDownloaded');
  String get memberExcelExportDownloaded => _t('memberExcelExportDownloaded');
  String get memberExcelExportNoFields => _t('memberExcelExportNoFields');
  String get memberExcelExportFieldsLoading =>
      _t('memberExcelExportFieldsLoading');
  String get memberExcelFileReadyTitle => _t('memberExcelFileReadyTitle');
  String get memberExcelFileReadyBody => _t('memberExcelFileReadyBody');
  String get memberExcelSaveFile => _t('memberExcelSaveFile');
  String get memberExcelSaveFailed => _t('memberExcelSaveFailed');
  String get memberExcelInvalidFile => _t('memberExcelInvalidFile');
  String get memberExcelTemplateOutdated => _t('memberExcelTemplateOutdated');
  String get memberExcelInvalidColumns => _t('memberExcelInvalidColumns');
  String get memberExcelImportPreview => _t('memberExcelImportPreview');
  String get memberExcelTotalRows => _t('memberExcelTotalRows');
  String get memberExcelValidRows => _t('memberExcelValidRows');
  String get memberExcelDuplicateRows => _t('memberExcelDuplicateRows');
  String get memberExcelInvalidRows => _t('memberExcelInvalidRows');
  String get memberExcelSkipDuplicates => _t('memberExcelSkipDuplicates');
  String get memberExcelUpdateDuplicates => _t('memberExcelUpdateDuplicates');
  String get memberExcelImportCompleted => _t('memberExcelImportCompleted');
  String get memberExcelSuccessfullyImported =>
      _t('memberExcelSuccessfullyImported');
  String get memberExcelUpdated => _t('memberExcelUpdated');
  String get memberExcelDuplicatesSkipped => _t('memberExcelDuplicatesSkipped');
  String get memberExcelFailed => _t('memberExcelFailed');
  String get memberExcelSettingsTile => _t('memberExcelSettingsTile');
  String get tapToChangePhoto => _t('tapToChangePhoto');
  String get takePhoto => _t('takePhoto');
  String get chooseFromGallery => _t('chooseFromGallery');
  String get cameraPermissionDenied => _t('cameraPermissionDenied');
  String get cameraPermissionPermanentlyDenied =>
      _t('cameraPermissionPermanentlyDenied');
  String get cameraUnavailable => _t('cameraUnavailable');
  String get cameraCaptureFailed => _t('cameraCaptureFailed');
  String get saveLabel => _t('saveLabel');
  String get done => _t('done');
  String get select => _t('select');
  String get failedToLoadOptions => _t('failedToLoadOptions');
  String get failedToLoadProfile => _t('failedToLoadProfile');
  String get profileUpdated => _t('profileUpdated');
  String get churchIdLabel => _t('churchIdLabel');
  String get copyLabel => _t('copyLabel');
  String get churchIdCopied => _t('churchIdCopied');
  String get meetingIdLabel => _t('meetingIdLabel');
  String get meetingIdCopied => _t('meetingIdCopied');
  String get meetingSettings => _t('meetingSettings');
  String get memberViews => _t('memberViews');
  String get memberViewAssignedOnlyTitle => _t('memberViewAssignedOnlyTitle');
  String get memberViewAssignedOnlyDesc => _t('memberViewAssignedOnlyDesc');
  String get memberViewAllAndAssignedTitle =>
      _t('memberViewAllAndAssignedTitle');
  String get memberViewAllAndAssignedDesc => _t('memberViewAllAndAssignedDesc');
  String get selectServantsForAllMembersView =>
      _t('selectServantsForAllMembersView');
  String get noServantsInMeetingYet => _t('noServantsInMeetingYet');
  String get memberViewModeUpdated => _t('memberViewModeUpdated');
  String get allMeetingMembers => _t('allMeetingMembers');
  String get myAssignedMembers => _t('myAssignedMembers');
  String get churchMeetingsIdsTitle => _t('churchMeetingsIdsTitle');
  String get publicMeetingIdLabel => _t('publicMeetingIdLabel');
  String get meetingLabel => _t('meetingLabel');
  String get selectMeeting => _t('selectMeeting');
  String get classroomsLabel => _t('classroomsLabel');
  String get selectClassrooms => _t('selectClassrooms');
  String get superAdminHome => _t('superAdminHome');
  String get loadingLabel => _t('loadingLabel');
  String get errorLabel => _t('errorLabel');
  String get pendingCount => _t('pendingCount');
  String get noVisibleMeetingsFound => _t('noVisibleMeetingsFound');
  String get failedToLoadVisibleMeetings => _t('failedToLoadVisibleMeetings');
  String get failedToLoadVisibleClassrooms =>
      _t('failedToLoadVisibleClassrooms');
  String get failedToLoadClassrooms => _t('failedToLoadClassrooms');
  String get editMeetingTitle => _t('editMeetingTitle');
  String get pageNotFound => _t('pageNotFound');
  String get missingRequiredData => _t('missingRequiredData');
  String get optional => _t('optional');
  String get visibleMeetings => _t('visibleMeetings');
  String get leaderServantOptional => _t('leaderServantOptional');
  String get classroomServantsOptional => _t('classroomServantsOptional');
  String get selectServant => _t('selectServant');
  String get meetingUpdated => _t('meetingUpdated');
  String get attendanceSessionsCount => _t('attendanceSessionsCount');
  String get ageLabel => _t('ageLabel');

  // ── Common ────────────────────────────────────────────────────────────────
  String get loading => _t('loading');
  String get error => _t('error');
  String get success => _t('success');
  String get required => _t('required');
  String get tapToSelectImage => _t('tapToSelectImage');

  // ── Custom fields (admin) ─────────────────────────────────────────────────
  String get customFields => _t('customFields');
  String customFieldsForEntity(String entityName) => _t(
    'customFieldsForEntity',
  ).replaceAll('{entity}', entityDisplayName(entityName));
  String entityDisplayName(String entityName) {
    switch (entityName) {
      case 'Member':
        return _t('entityMember');
      case 'Classroom':
        return _t('entityClassroom');
      case 'Servant':
        return _t('entityServant');
      case 'Meeting':
        return _t('entityMeeting');
      case 'Church':
        return _t('entityChurch');
      case 'StockItem':
        return _t('entityStockItem');
      default:
        return entityName;
    }
  }

  String get notAuthorized => _t('notAuthorized');
  String get noCustomFieldsYet => _t('noCustomFieldsYet');
  String get noFieldsConfigured => _t('noFieldsConfigured');
  String get systemFieldsSection => _t('systemFieldsSection');
  String get systemFieldsSectionHint => _t('systemFieldsSectionHint');
  String get customFieldsSection => _t('customFieldsSection');
  String get systemFieldBadge => _t('systemFieldBadge');
  String get fieldStatusRequired => _t('fieldStatusRequired');
  String get fieldStatusOptional => _t('fieldStatusOptional');
  String get fieldHiddenInForms => _t('fieldHiddenInForms');
  String get fieldHiddenLabel => _t('fieldHiddenLabel');
  String get fieldHiddenHint => _t('fieldHiddenHint');
  String get sortOrderLabel => _t('sortOrderLabel');
  String get fieldAppearancePositionLabel => _t('fieldAppearancePositionLabel');
  String fieldPositionOrdinal(int position) => fieldPositionName(position);
  String fieldPositionName(int position) {
    if (position <= 0) return '';
    switch (position) {
      case 1:
        return _t('fieldPos_1');
      case 2:
        return _t('fieldPos_2');
      case 3:
        return _t('fieldPos_3');
      case 4:
        return _t('fieldPos_4');
      case 5:
        return _t('fieldPos_5');
      case 6:
        return _t('fieldPos_6');
      case 7:
        return _t('fieldPos_7');
      case 8:
        return _t('fieldPos_8');
      case 9:
        return _t('fieldPos_9');
      case 10:
        return _t('fieldPos_10');
      default:
        return _t('fieldPositionNumber').replaceAll('{n}', '$position');
    }
  }

  String get fieldPositionLast => _t('fieldPositionLast');
  String get deleteFieldPermanently => _t('deleteFieldPermanently');
  String deleteFieldPermanentlyConfirm(String name) =>
      _t('deleteFieldPermanentlyConfirm').replaceAll('{name}', name);
  String get deletePermanently => _t('deletePermanently');
  String get fieldMoreOptions => _t('fieldMoreOptions');
  String get fieldDeletedPermanently => _t('fieldDeletedPermanently');
  String get systemFieldCannotDelete => _t('systemFieldCannotDelete');
  String get placeholderLabel => _t('placeholderLabel');
  String get validationRegexLabel => _t('validationRegexLabel');
  String get editSystemField => _t('editSystemField');
  String systemFieldNameLocked(String name) =>
      _t('systemFieldNameLocked').replaceAll('{name}', name);
  String systemFieldKeyLockedLabel(String label) =>
      _t('systemFieldKeyLockedLabel').replaceAll('{label}', label);
  String get systemFieldCannotDeactivate => _t('systemFieldCannotDeactivate');
  String get systemFieldNotProvisioned => _t('systemFieldNotProvisioned');
  String get editCustomField => _t('editCustomField');
  String get newCustomField => _t('newCustomField');
  String get displayNameLabel => _t('displayNameLabel');
  String get displayNameEnglishLabel => _t('displayNameEnglishLabel');
  String get displayNameArabicLabel => _t('displayNameArabicLabel');
  String get displayNameRequired => _t('displayNameRequired');
  String get englishNameRequired => _t('englishNameRequired');
  String get arabicNameRequired => _t('arabicNameRequired');
  String get fieldTypeLabel => _t('fieldTypeLabel');
  String get fieldRequiredLabel => _t('fieldRequiredLabel');
  String get fieldReadOnlyLabel => _t('fieldReadOnlyLabel');
  String get customFieldOptions => _t('customFieldOptions');
  String get addOption => _t('addOption');
  String get optionValueLabel => _t('optionValueLabel');
  String get optionLabelLabel => _t('optionLabelLabel');
  String get createField => _t('createField');
  String get deactivateField => _t('deactivateField');
  String deactivateFieldConfirm(String name) =>
      _t('deactivateFieldConfirm').replaceAll('{name}', name);
  String get deactivate => _t('deactivate');
  String get fieldDeactivated => _t('fieldDeactivated');
  String get reactivateField => _t('reactivateField');
  String reactivateFieldConfirm(String name) =>
      _t('reactivateFieldConfirm').replaceAll('{name}', name);
  String get reactivate => _t('reactivate');
  String get fieldActivated => _t('fieldActivated');
  String get fieldActive => _t('fieldActive');
  String get fieldInactive => _t('fieldInactive');
  String get selectOptionsRequired => _t('selectOptionsRequired');
  String customFieldDataTypeLabel(String typeKey) => _t('cfdt_$typeKey');
  String get manageCustomFields => _t('manageCustomFields');
  String get editEntityFields => _t('editEntityFields');
  String get changesSaved => _t('changesSaved');
  String get entityFieldsNotConfigured => _t('entityFieldsNotConfigured');
  String configureEntityAttributesTitle(String entityName) => _t(
    'configureEntityAttributesTitle',
  ).replaceAll('{entity}', entityDisplayName(entityName));
  String get customFieldsAdminDescription => _t('customFieldsAdminDescription');
  String get recommendedSyncKeysHint => _t('recommendedSyncKeysHint');

  String get customFeatures => _t('customFeatures');
  String get noCustomFeaturesYet => _t('noCustomFeaturesYet');
  String get newCustomFeature => _t('newCustomFeature');
  String get editCustomFeature => _t('editCustomFeature');
  String get deleteCustomFeature => _t('deleteCustomFeature');
  String get deleteCustomFeatureForever => _t('deleteCustomFeatureForever');
  String get customEntities => _t('customEntities');
  String get noCustomEntitiesYet => _t('noCustomEntitiesYet');
  String get newCustomEntity => _t('newCustomEntity');
  String get editCustomEntity => _t('editCustomEntity');
  String get deleteCustomEntity => _t('deleteCustomEntity');
  String get deleteCustomEntityForever => _t('deleteCustomEntityForever');
  String get pluralDisplayNameLabel => _t('pluralDisplayNameLabel');
  String get pluralDisplayNameEnglish => _t('pluralDisplayNameEnglish');
  String get pluralDisplayNameArabic => _t('pluralDisplayNameArabic');
  String get fields => _t('fields');
  String get permissions => _t('permissions');
  String get openRecords => _t('openRecords');
  String get uniqueField => _t('uniqueField');
  String get searchableField => _t('searchableField');
  String get showOnList => _t('showOnList');
  String get showOnForm => _t('showOnForm');
  String get showOnDetails => _t('showOnDetails');
  String get targetEntity => _t('targetEntity');
  String get deleteCustomFieldForever => _t('deleteCustomFieldForever');
  String get permissionRead => _t('permissionRead');
  String get permissionCreate => _t('permissionCreate');
  String get permissionUpdate => _t('permissionUpdate');
  String get permissionDelete => _t('permissionDelete');
  String get noRecordsYet => _t('noRecordsYet');
  String recordsCount(int count) =>
      _t('recordsCount').replaceAll('{count}', count.toString());
  String get newRecord => _t('newRecord');
  String get editRecord => _t('editRecord');
  String get deleteRecord => _t('deleteRecord');
  String get deleteRecordForever => _t('deleteRecordForever');
  String get manageFeature => _t('manageFeature');

  // ── Auth extras ─────────────────────────────────────────────────────────────
  String get registrationSuccessfulPleaseSignIn =>
      _t('registrationSuccessfulPleaseSignIn');
  String get registrationPendingApproval => _t('registrationPendingApproval');

  // ── Common booleans / placeholders ────────────────────────────────────────
  String get yes => _t('yes');
  String get no => _t('no');
  String get unknownName => _t('unknownName');
  String get notAvailable => _t('notAvailable');
  String get timeFormatHint => _t('timeFormatHint');
  String get churchBrand => _t('churchBrand');

  // ── Web landing page ──────────────────────────────────────────────────────
  String get landingBrandSubtitle => _t('landingBrandSubtitle');
  String get landingHeroHeadline => _t('landingHeroHeadline');
  String get landingHeroSubtitle => _t('landingHeroSubtitle');
  String get landingFeaturesTitle => _t('landingFeaturesTitle');
  String get landingFeaturesSubtitle => _t('landingFeaturesSubtitle');
  String get landingFeatureChurchTitle => _t('landingFeatureChurchTitle');
  String get landingFeatureChurchBody => _t('landingFeatureChurchBody');
  String get landingFeaturePeopleTitle => _t('landingFeaturePeopleTitle');
  String get landingFeaturePeopleBody => _t('landingFeaturePeopleBody');
  String get landingFeatureAttendanceTitle =>
      _t('landingFeatureAttendanceTitle');
  String get landingFeatureAttendanceBody => _t('landingFeatureAttendanceBody');
  String get landingFeatureClassroomsTitle =>
      _t('landingFeatureClassroomsTitle');
  String get landingFeatureClassroomsBody => _t('landingFeatureClassroomsBody');
  String get landingFeatureCustomFieldsTitle =>
      _t('landingFeatureCustomFieldsTitle');
  String get landingFeatureCustomFieldsBody =>
      _t('landingFeatureCustomFieldsBody');
  String get landingFeatureRolesTitle => _t('landingFeatureRolesTitle');
  String get landingFeatureRolesBody => _t('landingFeatureRolesBody');
  String get landingFeatureTenantTitle => _t('landingFeatureTenantTitle');
  String get landingFeatureTenantBody => _t('landingFeatureTenantBody');
  String get landingFeatureNotificationsTitle =>
      _t('landingFeatureNotificationsTitle');
  String get landingFeatureNotificationsBody =>
      _t('landingFeatureNotificationsBody');
  String get landingRegistrationTitle => _t('landingRegistrationTitle');
  String get landingRegistrationSubtitle => _t('landingRegistrationSubtitle');
  String get landingRegStep1 => _t('landingRegStep1');
  String get landingRegStep2 => _t('landingRegStep2');
  String get landingRegStep3 => _t('landingRegStep3');
  String get landingRegStep4 => _t('landingRegStep4');
  String get landingRegStep5 => _t('landingRegStep5');
  String get landingRegStep6 => _t('landingRegStep6');
  String get landingRegStep7 => _t('landingRegStep7');
  String get landingRegChurchPathTitle => _t('landingRegChurchPathTitle');
  String get landingRegChurchPathBody => _t('landingRegChurchPathBody');
  String get landingRegMeetingPathTitle => _t('landingRegMeetingPathTitle');
  String get landingRegMeetingPathBody => _t('landingRegMeetingPathBody');
  String get landingHowTitle => _t('landingHowTitle');
  String get landingHowSubtitle => _t('landingHowSubtitle');
  String get landingHowStep1Title => _t('landingHowStep1Title');
  String get landingHowStep1Body => _t('landingHowStep1Body');
  String get landingHowStep2Title => _t('landingHowStep2Title');
  String get landingHowStep2Body => _t('landingHowStep2Body');
  String get landingHowStep3Title => _t('landingHowStep3Title');
  String get landingHowStep3Body => _t('landingHowStep3Body');
  String get landingHowStep4Title => _t('landingHowStep4Title');
  String get landingHowStep4Body => _t('landingHowStep4Body');
  String get landingHowStep5Title => _t('landingHowStep5Title');
  String get landingHowStep5Body => _t('landingHowStep5Body');
  String get landingPlatformsTitle => _t('landingPlatformsTitle');
  String get landingPlatformsSubtitle => _t('landingPlatformsSubtitle');
  String get landingPlatformWeb => _t('landingPlatformWeb');
  String get landingPlatformMobile => _t('landingPlatformMobile');
  String get landingPlatformsNote => _t('landingPlatformsNote');
  String get landingContactTitle => _t('landingContactTitle');
  String get landingContactSubtitle => _t('landingContactSubtitle');
  String get landingContactPhone => _t('landingContactPhone');
  String get landingContactEmail => _t('landingContactEmail');
  String get landingContactHint => _t('landingContactHint');
  String get landingCtaTitle => _t('landingCtaTitle');
  String get landingCtaSubtitle => _t('landingCtaSubtitle');
  String get landingFooterTagline => _t('landingFooterTagline');
  String get landingPrivacyPolicy => _t('landingPrivacyPolicy');
  String get landingAccountDeletion => _t('landingAccountDeletion');
  String get landingBackToHome => _t('landingBackToHome');
  String landingFooterCopyright(int year) =>
      _t('landingFooterCopyright').replaceAll('{year}', '$year');

  // ── Errors (no context) ───────────────────────────────────────────────────
  String get genericErrorTryAgain => _t('genericErrorTryAgain');
  String get invalidCredentialsPleaseTryAgain =>
      _t('invalidCredentialsPleaseTryAgain');
  String get sessionExpiredPleaseSignIn => _t('sessionExpiredPleaseSignIn');
  String get networkErrorTryAgain => _t('networkErrorTryAgain');
  String get somethingWentWrongTryAgain => _t('somethingWentWrongTryAgain');
  String get serverErrorTryLater => _t('serverErrorTryLater');

  // ── Members / servants / IDs ──────────────────────────────────────────────
  String get invalidMemberId => _t('invalidMemberId');
  String get invalidMemberIdDetail => _t('invalidMemberIdDetail');
  String get memberIdMissingFromApi => _t('memberIdMissingFromApi');
  String get servantIdMissingFromApi => _t('servantIdMissingFromApi');

  // ── Attendance extras ───────────────────────────────────────────────────────
  String get noAttendanceSessionsYet => _t('noAttendanceSessionsYet');
  String get editMeeting => _t('editMeeting');
  String get editChurch => _t('editChurch');
  String get classroomDetails => _t('classroomDetails');
  String get customFieldValues => _t('customFieldValues');
  String get entityChurch => _t('entityChurch');

  // ── Custom fields extras ──────────────────────────────────────────────────
  String get additionalFields => _t('additionalFields');
  String get additionalFieldsSaved => _t('additionalFieldsSaved');
  String get saveAdditionalFields => _t('saveAdditionalFields');
  String get failedToLoadCustomFields => _t('failedToLoadCustomFields');
  String get isoDateTimeHint => _t('isoDateTimeHint');
  String get jsonExampleHint => _t('jsonExampleHint');

  // ── Admin confirm ─────────────────────────────────────────────────────────
  String rejectUserConfirm(String name) =>
      _t('rejectUserConfirm').replaceAll('{name}', name);

  // ── Validation templates ──────────────────────────────────────────────────
  String fieldIsRequired(String displayName) =>
      _t('fieldIsRequired').replaceAll('{name}', displayName);
  String fieldFormatInvalid(String displayName) =>
      _t('fieldFormatInvalid').replaceAll('{name}', displayName);
  String fieldMustBeWholeNumber(String displayName) =>
      _t('fieldMustBeWholeNumber').replaceAll('{name}', displayName);
  String fieldMustBeNumber(String displayName) =>
      _t('fieldMustBeNumber').replaceAll('{name}', displayName);
  String fieldMustBeBoolean(String displayName) =>
      _t('fieldMustBeBoolean').replaceAll('{name}', displayName);
  String fieldMustBeValidDate(String displayName) =>
      _t('fieldMustBeValidDate').replaceAll('{name}', displayName);
  String fieldMustBeValidDateTime(String displayName) =>
      _t('fieldMustBeValidDateTime').replaceAll('{name}', displayName);
  String fieldMustBeValidJson(String displayName) =>
      _t('fieldMustBeValidJson').replaceAll('{name}', displayName);
  String selectValidOptionFor(String displayName) =>
      _t('selectValidOptionFor').replaceAll('{name}', displayName);
  String fieldRequiresAtLeastOneOption(String displayName) =>
      _t('fieldRequiresAtLeastOneOption').replaceAll('{name}', displayName);
  String invalidSelectionFor(String displayName) =>
      _t('invalidSelectionFor').replaceAll('{name}', displayName);

  /// Locale-aware integer for UI (Western in EN, Eastern Arabic in AR).
  String formatNumber(num value) => LocaleFormat.number(value, locale);

  String formatInteger(int value) => LocaleFormat.integer(value, locale);

  /// Localizes Western digits inside arbitrary text (ages, IDs in labels, etc.).
  String formatDigitsIn(String text) => LocaleFormat.digitsIn(text, locale);

  /// Locale-aware date preview (short date, correct reading direction).
  String formatDate(String? raw) => LocaleFormat.formatDateString(raw, locale);

  /// Locale-aware date-time preview.
  String formatDateTime(String? raw) =>
      LocaleFormat.formatDateTimeString(raw, locale);

  /// Localized weekday label for a stored English/.NET day name (API value).
  String weekdayLabel(String? raw) => WeekdayL10n.label(this, raw);

  String memberNumberLabel(int id) =>
      _t('memberNumber').replaceAll('{id}', formatInteger(id));

  String sessionNumberLabel(int id) =>
      _t('sessionNumber').replaceAll('{id}', formatInteger(id));

  String recordsCountLabel(int count) =>
      _t('recordsCountLabel').replaceAll('{count}', formatInteger(count));

  String pendingCountText(int count) =>
      pendingCount.replaceAll('{count}', formatInteger(count));

  String ageLabelText(String? age) {
    final display = (age == null || age.trim().isEmpty)
        ? notAvailable
        : formatDigitsIn(age.trim());
    return ageLabel.replaceAll('{age}', display);
  }

  String attendanceSessionsCountText(int count) =>
      attendanceSessionsCount.replaceAll('{count}', formatInteger(count));

  String membersCountLine(int count) => '${formatInteger(count)} $members';

  String membersAndSessionsLine(int members, int sessions) =>
      '${membersCountLine(members)} · ${attendanceSessionsCountText(sessions)}';

  String meetingServantsMembersSummary(int servants, int members) =>
      _t('meetingServantsMembersSummary')
          .replaceAll('{servants}', formatInteger(servants))
          .replaceAll('{members}', formatInteger(members));
  String attendanceHistoryTitle(String? classroomName) {
    if (classroomName == null || classroomName.trim().isEmpty) {
      return attendanceHistory;
    }
    return _t(
      'attendanceHistoryWithClassroom',
    ).replaceAll('{classroom}', classroomName);
  }

  String entityAdditionalFieldsTitle(String entityName) => _t(
    'entityAdditionalFieldsTitle',
  ).replaceAll('{entity}', entityDisplayName(entityName));

  // ── Translation tables ────────────────────────────────────────────────────
  static const Map<String, Map<String, String>> _translations = {
    'en': {
      // Auth
      'login': 'Login',
      'register': 'Register',
      'name': 'Name',
      'password': 'Password',
      'enterName': 'Enter your name',
      'enterPassword': 'Enter your password',
      'nameRequired': 'Name is required',
      'passwordRequired': 'Password is required',
      'dontHaveAccount': "Don't have an account? Register",
      'createAccount': 'Create Account',
      'confirmPassword': 'Confirm Password',
      'enterConfirmPassword': 'Confirm your password',
      'pleaseConfirmPassword': 'Please confirm password',
      'phoneNumber': 'Phone Number',
      'enterPhoneNumber': 'Enter your phone number',
      'phoneRequired': 'Phone number is required',
      'passwordTooShort': 'Password must be at least 6 characters',
      'passwordsDoNotMatch': 'Passwords do not match',
      'alreadyHaveAccount': 'Already have an account? Login',
      // Dashboard
      'dashboard': 'Dashboard',
      'welcome': 'Welcome!',
      'quickAccess': 'Quick Access',
      'members': 'Members',
      'attendance': 'Attendance',
      'groups': 'groups',
      'classrooms': 'Classrooms',
      'servants': 'Servants',
      'logout': 'Logout',
      'deleteAccount': 'Delete Account',
      'deleteAccountTitle': 'Delete your account?',
      'deleteAccountWarning':
          'Deleting your account is permanent and cannot be undone. All personal data associated with your account will be permanently deleted.',
      'deleteAccountSuccess': 'Your account was permanently deleted.',
      'deleteAccountFailure':
          'We could not delete your account. Please try again.',
      'deletingAccount': 'Deleting account…',
      'sundaySchool': 'Sunday School',
      'appTitle': 'My Church',
      // Children
      'noMembers': 'No members yet. Tap + to add one.',
      'addMember': 'Add Member',
      'editMember': 'Edit Member',
      'memberDetails': 'Member Details',
      'search': 'Search',
      'searchMembers': 'Search members',
      'firstName': 'First Name',
      'middleName': 'Middle Name',
      'lastName': 'Last Name',
      'fullName': 'Full Name',
      'gender': 'Gender',
      'male': 'Male',
      'female': 'Female',
      'address': 'Address',
      'dateOfBirth': 'Date of Birth',
      'joiningDate': 'Joining Date',
      'classroomId': 'Classroom ID',
      'phoneNumbers': 'Phone Numbers',
      'relation': 'Relation',
      'phone': 'Phone',
      'save': 'Save Changes',
      'delete': 'Delete',
      'cancel': 'Cancel',
      'deleteMember': 'Delete Member',
      'confirmDeleteMember': 'Are you sure you want to delete this member?',
      'memberAddedSuccessfully': 'Member added successfully',
      'memberUpdatedSuccessfully': 'Member updated successfully',
      'memberDeletedSuccessfully': 'Member deleted successfully',
      'firstNameRequired': 'First name is required',
      'dobRequired': 'Date of birth is required',
      'joiningDateRequired': 'Joining date is required',
      'spiritualDateOfBirth': 'Spiritual date of birth',
      'haveBrothersInProgram': 'Has brothers in the program',
      'brothersNamesSection': 'Brothers\' names',
      'brotherName': 'Brother name',
      'addBrotherName': 'Add brother',
      'memberNotesSection': 'Notes',
      'addNoteLine': 'Add note',
      'noteLine': 'Note',
      'lastAttendanceDate': 'Last attendance date',
      'totalDaysAttended': 'Total days attended',
      'discipline': 'Discipline flag',
      'fatherName': 'Father name',
      'familyName': 'Family name',
      'memberSectionPersonal': 'Personal information',
      'memberSectionDates': 'Dates',
      'disciplineStatus': 'Discipline member',
      'disciplineStatusHint': 'Mark if this member is on the discipline list',
      'fullNameComputedHint':
          'Full name is generated automatically from the name fields',
      'optionalLabel': 'Optional',
      'clearLabel': 'Clear',
      'haveBrothersQuestion': 'Does the member have brothers in the program?',
      'addPhoneNumber': 'Add phone number',
      'removePhoneNumber': 'Remove phone number',
      'selectFromContacts': 'Select from Contacts',
      'contactsPermissionDenied':
          'Contacts permission is required to pick a phone number.',
      'contactsPermissionPermanentlyDenied':
          'Contacts access is blocked. Open app settings to allow contacts, then try again.',
      'openAppSettings': 'Open settings',
      'contactHasNoPhone': 'That contact has no phone number.',
      'selectContactPhoneNumber': 'Select a phone number',
      'contactsPickerUnavailable':
          'Contact selection is not supported in this browser. Enter or paste the phone number instead.',
      'contactsPickerFailed':
          'Could not open the contact picker. Enter or paste the phone number instead.',
      'removeBrother': 'Remove brother',
      'removeNote': 'Remove note',
      'phoneRelationMember': 'Member',
      'phoneRelationFather': 'Father',
      'phoneRelationMother': 'Mother',
      'phoneRelationBrother': 'Brother',
      'phoneRelationSister': 'Sister',
      'phoneRelationGuardian': 'Guardian',
      'phoneRelationOther': 'Other',
      'invalidPhoneFormat': 'Enter a valid phone number',
      'relationRequiredWhenPhone':
          'Select a relation when a phone number is entered',
      'classroomIdsOptional': 'Classroom IDs (comma-separated)',
      'weeklyAppointmentHint': 'Time only, e.g. 09:00',
      'invalidWeeklyAppointment': 'Enter a valid time',
      'meetingDayOfWeek': 'Day of week',
      'weekdaySaturday': 'Saturday',
      'weekdaySunday': 'Sunday',
      'weekdayMonday': 'Monday',
      'weekdayTuesday': 'Tuesday',
      'weekdayWednesday': 'Wednesday',
      'weekdayThursday': 'Thursday',
      'weekdayFriday': 'Friday',
      // Servants
      'noServants': 'No servants found.',
      'addServant': 'Add Servant',
      'editServant': 'Edit Servant',
      'servantDetails': 'Servant Details',
      'birthDate': 'Birth Date',
      'deleteServant': 'Delete Servant',
      'confirmDeleteServant': 'Are you sure you want to delete this servant?',
      'servantAddedSuccessfully': 'Servant added successfully',
      'servantUpdatedSuccessfully': 'Servant updated successfully',
      'servantDeletedSuccessfully': 'Servant deleted',
      'deleteMeeting': 'Delete Meeting',
      'confirmDeleteMeeting':
          'Deleting this meeting will permanently delete all groups and all members inside these groups. This action cannot be undone. Do you want to continue?',
      'meetingDeletedSuccessfully': 'Meeting deleted successfully',
      'deleteClassroom': 'Delete Classroom',
      'confirmDeleteClassroom':
          'Delete this classroom and all members assigned to it? This cannot be undone.',
      'classroomDeletedSuccessfully': 'Classroom deleted successfully',
      'leaderServantLabel': 'Leader Servant',
      'assignedServantsLabel': 'Assigned Servants',
      'noServantsAssigned': 'No servants assigned',
      // Registration
      'churchId': 'Church ID',
      'enterChurchId': 'Enter your church ID',
      'churchIdRequired': 'Church ID is required',
      'churchOrMeetingIdLabel': 'Church ID or Meeting ID',
      'enterChurchOrMeetingId': 'Enter church ID or meeting ID',
      'churchOrMeetingIdRequired': 'Church ID or Meeting ID is required',
      'requestedMeetingNameChurchIdHint':
          'Required only when registering with a Church ID (not a Meeting ID).',
      'meetingAdminPhoneChurchIdHint':
          'Required for servants registering with a Church ID only.',
      'meetingId': 'Meeting ID',
      'enterMeetingId': 'Enter your meeting ID',
      'meetingIdRequired': 'Meeting ID is required',
      'churchName': 'Church Name',
      'enterChurchName': 'Enter church name',
      'churchNameRequired': 'Church name is required',
      'meetingName': 'Meeting Name',
      'enterMeetingName': 'Enter meeting name',
      'meetingNameRequired': 'Meeting name is required',
      'selectRegistrationType': 'Select Registration Type',
      'registerTypeServant': 'Servant',
      'registerTypeChurchAdmin': 'Church Admin',
      'registerTypeMeetingAdmin': 'Meeting Admin',
      'churchExistsQuestion':
          'Does your church already exist in the application?',
      'churchExistsYes': 'Yes, my church already exists',
      'churchExistsNo': 'No, my church does not exist yet',
      'joinExistingChurchTitle': 'Join an Existing Church',
      'meetingAdminPhone': 'Meeting Admin Phone Number',
      'enterMeetingAdminPhone': 'Enter the meeting admin\'s phone number',
      'meetingAdminPhoneRequired': 'Meeting admin phone number is required',
      'noMeetingsToAssign':
          'No meetings exist yet. Create a meeting before approving this user.',
      'weeklyAppointment': 'Weekly Appointment',
      'weeklyAppointmentRequired': 'Weekly appointment is required',
      'phoneAlreadyUsed':
          'This phone number is already in use. Please sign in or use a different number.',
      'phoneInvalid': 'Enter a valid phone number (e.g. +201001234567).',
      'churchNameAlreadyExists': 'A church with this name already exists.',
      'churchOrMeetingNotFound': 'Church or meeting not found.',
      'churchOrMeetingIdInvalid':
          'A valid church or meeting identifier is required.',
      'meetingAdminPhoneRequiredForServants':
          'Meeting admin phone number is required for servants.',
      'registrationUsernameConflict':
          'Registration failed due to a username conflict. Please try again.',
      'meetingNotInChurch':
          'The selected meeting does not belong to the selected church.',
      'validationFailed': 'Validation failed',
      'confirmPasswordRequired': 'Confirm password is required.',
      'passwordRequiresDigit': 'Password must contain at least one digit.',
      'passwordRequiresLower':
          'Password must contain at least one lowercase letter.',
      'passwordRequiresUpper':
          'Password must contain at least one uppercase letter.',
      'passwordRequiresNonAlphanumeric':
          'Password must contain at least one non-alphanumeric character.',
      'registrationDataInvalid': 'Registration data is invalid.',
      'churchAlreadyExists': 'Church already exists.',
      'passwordMustContainAtLeast6':
          'Password must contain at least 6 characters.',
      // Attendance
      'takeAttendance': 'Take Attendance',
      'viewAttendance': 'View Attendance',
      'notes': 'Notes',
      'sessionNotes': 'Session Notes',
      'present': 'Present',
      'absent': 'Absent',
      'late': 'Late',
      'excused': 'Excused',
      'homework': 'Homework',
      'tools': 'Tools',
      'status': 'Status',
      'submit': 'Save Attendance',
      'sessionId': 'Session',
      'load': 'Load',
      'markAllPresent': 'Mark All Present',
      'enterClassroomAndLoad':
          'Enter a classroom ID and tap Load\nto see members.',
      'attendanceSaved': 'Attendance saved!',
      'loadMembersFirst': 'Load members first',
      'enterClassroomId': 'Enter a classroom ID',
      'sessionInfo': 'Session Info',
      'date': 'Date',
      'records': 'Records',
      'lightMode': 'Light mode',
      'darkMode': 'Dark mode',
      'language': 'Language',
      'english': 'English',
      'arabic': 'Arabic',

      // Roles / Admin
      'admin': 'Admin',
      'superAdmin': 'Super Admin',
      'pendingServants': 'Pending Servants',
      'pendingAdmins': 'Pending Admins',
      'openPendingServants': 'Open Pending Servants',
      'approve': 'Approve',
      'reject': 'Reject',
      'assign': 'Assign',
      'assignClass': 'Assign class',
      'assignClassroom': 'Assign classroom',
      'classroom': 'Classroom',
      'selectClassroom': 'Select classroom',
      'pleaseSelectClassroom': 'Please select a classroom.',
      'classAssigned': 'Class assigned.',
      'noPendingServants': 'No pending servants.',
      'noPendingAdmins': 'No pending admins.',
      'noName': '(no name)',
      'noPhone': '(no phone)',
      'rejectServantTitle': 'Reject servant?',
      'rejectAdminTitle': 'Reject admin?',
      'rejectThisUser': 'this user',
      'approvedUser': 'Approved',
      'rejectedUser': 'Rejected',
      'pendingUsers': 'Pending Users',
      'noPendingUsers': 'No pending users.',
      'requestedMeetingName': 'Requested Meeting Name',
      'enterRequestedMeetingName':
          'e.g. Preparatory Boys, College, Servants Meeting',
      'requestedMeetingNameRequired': 'Requested meeting name is required.',
      'requestedMeetingLabel': 'Requested Meeting',
      'requestedRoleLabel': 'Role',
      'registrationDateLabel': 'Registration Date',
      'publicChurchIdLabel': 'Public Church ID',
      'publicMeetingIdLabel': 'Public Meeting ID',
      'approveUserTitle': 'Approve User',
      'meetingSelectionRequired': 'Please select a meeting for this user.',
      'rejectReasonOptional': 'Reason (optional)',
      'accountPendingApproval':
          'Your account is waiting for approval from the church administrator.',
      'accountRejected': 'Your registration request was rejected.',
      'assignClassTooltip': 'Assign class',
      'couldNotVerifyRole': 'Could not verify your role:',
      'adminOnlyScreen': 'This screen is for Admin users only.',
      'noRoleFoundPleaseRelogin':
          'No role found in your session. Please log out and sign in again.',

      // Meetings (Super Admin dialogs)
      'addMeeting': 'Add Meeting',
      'add': 'Add',
      'meetingAddedSuccessfully': 'Meeting added successfully.',
      'meetingNameLabel': 'Meeting Name',
      'enterMeetingNameHint': 'Enter meeting name',
      'meetingNameRequiredGeneric': 'Meeting name is required',
      'dayOfWeekRequired': 'Day of week is required',
      'weeklyAppointmentTime': 'Weekly appointment time',
      'weeklyAppointmentTimeRequired': 'Weekly appointment time is required',
      'divideMeetingIntoClassroomsQuestion':
          'Would you like to divide this meeting into classrooms?',
      'divideMeetingIntoClassroomsHint':
          'If you choose No, members and attendance are managed directly on the meeting.',
      'yesDivideIntoClassrooms': 'Yes, use classrooms',
      'noKeepMeetingWithoutClassrooms': 'No, keep without classrooms',
      'meetingAttendance': 'Meeting attendance',
      'noMembersInMeetingYet': 'No members in this meeting yet.',
      'meetingHome': 'Meeting',
      'attendanceCriteria': 'Attendance criteria',
      'addAttendanceCriterion': 'Add criterion',
      'editAttendanceCriterion': 'Edit criterion',
      'deleteAttendanceCriterion': 'Delete criterion',
      'deleteAttendanceCriterionConfirm':
          'Remove this criterion from new attendance? Past records stay unchanged.',
      'criterionDisplayName': 'Display name',
      'criterionDisplayNameAr': 'Display name (Arabic)',
      'criterionDisplayNameRequired': 'Display name is required',
      'criterionAddedSuccessfully': 'Criterion added.',
      'criterionUpdatedSuccessfully': 'Criterion updated.',
      'criterionDeletedSuccessfully': 'Criterion deleted.',
      'noAttendanceCriteriaYet': 'No attendance criteria yet.',
      'active': 'Active',
      'inactive': 'Inactive',

      // Servant
      'servant': 'Servant',
      'servantOnlyScreen': 'This screen is for Servant users only.',

      // Notifications
      'notifications': 'Notifications',
      'noNotificationsYet': 'No notifications yet.',

      // groups
      'classroomsHome': 'groups Home',
      'classroomsTitleWithMeeting': 'groups — {meetingName}',
      'addClassroom': 'Add Classroom',
      'classroomNameLabel': 'Classroom Name',
      'enterClassroomNameHint': 'Enter classroom name',
      'classroomNameRequiredGeneric': 'Classroom name is required',
      'ageOfMembersLabel': 'Age of Members',
      'numberOfDisciplineMembersLabel': 'Number of discipline members',
      'totalMembersCountLabel': 'Total members count',
      'photoLabel': 'Photo',
      'enterAgeRangeHint': 'Enter age range',
      'ageOfMembersRequiredGeneric': 'Age of members is required',
      'classroomAddedSuccessfully': 'Classroom added successfully.',
      'visibleClassrooms': 'Visible groups',
      'noVisibleClassroomsFound': 'No visible groups found.',
      'attendanceHistory': 'Attendance history',

      // Members / Common actions
      'retry': 'Retry',
      'couldNotLoadMembers': 'Could not load members:',
      'noMembersInClassroomYet': 'No members in this classroom yet.',
      'memberNumber': 'Member #{id}',
      'classroomInvalidMissingId': 'Invalid classroom: missing id.',
      'membersHeading': 'Members',
      'ageGroupLabel': 'Age group: {age}',
      'pastAttendanceSessions': '{count} past attendance sessions',
      'servantsLabel': 'Servants: {names}',

      // Meetings detail
      'meetingDetails': 'Meeting Details',
      'nameLabel': 'Name',
      'dayOfWeekLabel': 'Day of week',
      'weeklyAppointmentLabel': 'Weekly appointment',
      'servantsCountLabel': 'Servants count',
      'membersCountLabel': 'Members count',
      'addUpdateRemoveMembers': 'Manage Members',
      'manageServants': 'Manage Servants',
      'home': 'Home',

      // Profile / Forms
      'profile': 'Profile',
      'editProfile': 'Edit profile',
      'profileInformation': 'Profile information',
      'servantInformation': 'Servant information',
      'appSettings': 'App settings',
      'accountSection': 'Account',
      'dangerZone': 'Danger zone',
      'appearance': 'Appearance',
      'appearanceDescription': 'Choose how My Church looks on your device.',
      'appearanceLight': 'Light',
      'appearanceDark': 'Dark',
      'appearanceSystem': 'System',
      'settings': 'Settings',
      'memberExcelTitle': 'Excel Import & Export',
      'memberExcelChurchTitle': 'Church Members Excel',
      'memberExcelInstructionsTitle': 'How to use',
      'memberExcelInstructionsBody':
          'Download the template generated from the current Member fields, fill it, then import it. If Member fields change later, the old template is no longer valid — download a new template before importing again.',
      'memberExcelNameRequiredHint':
          'First Name, Middle Name, and Last Name are all required. All other fields are optional.',
      'memberExcelDownloadTemplate': 'Download Template',
      'memberExcelImportMembers': 'Import Members',
      'memberExcelExportMembers': 'Export Members',
      'memberExcelExportTitle': 'Export fields',
      'memberExcelExportHint':
          'Choose which fields to include. All are selected by default.',
      'memberExcelTemplateDownloaded': 'Template downloaded.',
      'memberExcelExportDownloaded': 'Export downloaded.',
      'memberExcelExportNoFields': 'Select at least one field to export.',
      'memberExcelExportFieldsLoading': 'Loading export fields…',
      'memberExcelFileReadyTitle': 'File ready',
      'memberExcelFileReadyBody':
          'Your Excel file is ready. Click Save File to download it.',
      'memberExcelSaveFile': 'Save File',
      'memberExcelSaveFailed': 'Could not prepare the Excel file for download.',
      'memberExcelInvalidFile':
          'Please choose a valid Excel file (.xlsx or .xls).',
      'memberExcelTemplateOutdated':
          'This Excel template is outdated. Please download the latest template.',
      'memberExcelInvalidColumns': 'Invalid columns',
      'memberExcelImportPreview': 'Import preview',
      'memberExcelTotalRows': 'Total rows',
      'memberExcelValidRows': 'Valid rows',
      'memberExcelDuplicateRows': 'Duplicate rows',
      'memberExcelInvalidRows': 'Invalid rows',
      'memberExcelSkipDuplicates': 'Import (skip duplicates)',
      'memberExcelUpdateDuplicates': 'Import (update duplicates)',
      'memberExcelImportCompleted': 'Import completed',
      'memberExcelSuccessfullyImported': 'Successfully imported',
      'memberExcelUpdated': 'Updated',
      'memberExcelDuplicatesSkipped': 'Duplicates skipped',
      'memberExcelFailed': 'Failed',
      'memberExcelSettingsTile': 'Excel Import & Export',
      'tapToChangePhoto': 'Tap to change photo',
      'takePhoto': 'Take photo',
      'chooseFromGallery': 'Choose from gallery',
      'cameraPermissionDenied':
          'Camera permission is required to take a photo.',
      'cameraPermissionPermanentlyDenied':
          'Camera access is blocked. Open app settings to allow the camera, then try again.',
      'cameraUnavailable':
          'No camera is available on this device.',
      'cameraCaptureFailed':
          'Could not capture a photo. Please try again.',
      'saveLabel': 'Save',
      'done': 'Done',
      'select': 'Select',
      'failedToLoadOptions': 'Failed to load options:',
      'failedToLoadProfile': 'Failed to load profile:',
      'profileUpdated': 'Profile updated.',
      'churchIdLabel': 'Church ID',
      'copyLabel': 'Copy',
      'churchIdCopied': 'Church ID copied to clipboard',
      'meetingIdLabel': 'Meeting ID',
      'meetingIdCopied': 'Meeting ID copied to clipboard',
      'meetingSettings': 'Meeting settings',
      'memberViews': 'Member views',
      'memberViewAssignedOnlyTitle': 'Assigned members only',
      'memberViewAssignedOnlyDesc':
          'Servants can only view members they are assigned to.',
      'memberViewAllAndAssignedTitle':
          'Allow selected servants to view all members',
      'memberViewAllAndAssignedDesc':
          'Choose which servants can see all meeting members. Others only see their assigned members.',
      'selectServantsForAllMembersView': 'Servants allowed to view all members',
      'noServantsInMeetingYet': 'No servants in this meeting yet.',
      'memberViewModeUpdated': 'Member view setting updated',
      'allMeetingMembers': 'All members',
      'myAssignedMembers': 'My assigned members',
      'churchMeetingsIdsTitle': 'Meeting IDs in your church',
      'meetingLabel': 'Meeting',
      'selectMeeting': 'Select meeting',
      'classroomsLabel': 'groups',
      'selectClassrooms': 'Select groups',
      'superAdminHome': 'Super Admin Home',
      'loadingLabel': 'Loading...',
      'errorLabel': 'Error:',
      'pendingCount': '{count} pending',
      'noVisibleMeetingsFound': 'No visible meetings found.',
      'failedToLoadVisibleMeetings': 'Failed to load visible meetings:',
      'failedToLoadVisibleClassrooms': 'Failed to load visible groups:',
      'failedToLoadClassrooms': 'Failed to load groups:',
      'editMeetingTitle': 'Edit Meeting: {meeting}',
      'pageNotFound': 'Page not found:',
      'missingRequiredData': 'Missing required data for this screen.',
      'optional': 'optional',
      'visibleMeetings': 'Visible Meetings',
      'leaderServantOptional': 'Leader Servant ',
      'classroomServantsOptional': 'Servants ',
      'selectServant': 'Select servant',
      'meetingUpdated': 'Meeting updated.',
      'attendanceSessionsCount': '{count} attendance sessions',
      'ageLabel': 'Age: {age}',
      // Common
      'loading': 'Loading...',
      'error': 'Error',
      'success': 'Success',
      'required': 'This field is required',
      'tapToSelectImage': 'Tap to select image',
      // Custom fields
      'customFields': 'Custom fields',
      'customFieldsForEntity': '{entity} custom fields',
      'entityMember': 'Member',
      'entityClassroom': 'Classroom',
      'entityServant': 'Servant',
      'entityMeeting': 'Meeting',
      'notAuthorized': 'Not authorized',
      'noCustomFieldsYet': 'No custom fields yet.',
      'noFieldsConfigured': 'No fields configured yet.',
      'systemFieldsSection': 'System fields',
      'systemFieldsSectionHint':
          'Built-in model properties. You can rename labels, hide fields, reorder, and set validation. Database column names cannot be changed.',
      'customFieldsSection': 'Custom fields',
      'systemFieldBadge': 'System',
      'fieldStatusRequired': 'Required',
      'fieldStatusOptional': 'Optional',
      'fieldHiddenInForms': 'Hidden in forms',
      'fieldHiddenLabel': 'Hidden in forms',
      'fieldHiddenHint':
          'When enabled, this field is not shown on create/edit screens.',
      'sortOrderLabel': 'Sort order',
      'fieldAppearancePositionLabel': 'Appearance position',
      'fieldPos_1': 'First',
      'fieldPos_2': 'Second',
      'fieldPos_3': 'Third',
      'fieldPos_4': 'Fourth',
      'fieldPos_5': 'Fifth',
      'fieldPos_6': 'Sixth',
      'fieldPos_7': 'Seventh',
      'fieldPos_8': 'Eighth',
      'fieldPos_9': 'Ninth',
      'fieldPos_10': 'Tenth',
      'fieldPositionNumber': 'Position {n}',
      'fieldPositionLast': 'Last',
      'deleteFieldPermanently': 'Delete field permanently',
      'deleteFieldPermanentlyConfirm':
          'This will permanently delete "{name}" and all saved values. This action cannot be undone.',
      'deletePermanently': 'Delete permanently',
      'fieldMoreOptions': 'Field options',
      'fieldDeletedPermanently': 'Field deleted permanently',
      'systemFieldCannotDelete':
          'The entity name field cannot be permanently deleted.',
      'placeholderLabel': 'Placeholder',
      'validationRegexLabel': 'Validation pattern (regex)',
      'editSystemField': 'Edit system field',
      'systemFieldNameLocked':
          'Database key "{name}" is fixed and cannot be changed.',
      'systemFieldKeyLockedLabel':
          '"{label}" is a system field; its internal property name cannot be changed.',
      'systemFieldCannotDeactivate':
          'The entity name field cannot be deactivated.',
      'systemFieldNotProvisioned':
          'This system field is not saved on the server yet. Deploy the latest API and reopen this screen.',
      'editCustomField': 'Edit custom field',
      'newCustomField': 'New custom field',
      'displayNameLabel': 'Display name',
      'displayNameEnglishLabel': 'English name',
      'displayNameArabicLabel': 'Arabic name',
      'displayNameRequired': 'Name is required',
      'englishNameRequired': 'English name is required',
      'arabicNameRequired': 'Arabic name is required',
      'fieldTypeLabel': 'Field type',
      'fieldRequiredLabel': 'Required',
      'fieldReadOnlyLabel': 'Read only',
      'customFieldOptions': 'Options',
      'addOption': 'Add option',
      'optionValueLabel': 'Stored value',
      'optionLabelLabel': 'Shown label',
      'createField': 'Create field',
      'deactivateField': 'Deactivate field',
      'deactivateFieldConfirm':
          'Deactivate "{name}"? Existing values are preserved.',
      'deactivate': 'Deactivate',
      'fieldDeactivated': 'Field deactivated',
      'reactivateField': 'Reactivate field',
      'reactivateFieldConfirm':
          'Reactivate "{name}"? It will appear on forms and detail screens again.',
      'reactivate': 'Reactivate',
      'fieldActivated': 'Field activated',
      'fieldActive': 'Active',
      'fieldInactive': 'Inactive',
      'selectOptionsRequired': 'Add at least one option for this field type.',
      'manageCustomFields': 'Manage custom fields',
      'editEntityFields': 'Edit fields',
      'cfdt_text': 'Short text',
      'cfdt_longText': 'Long text',
      'cfdt_number': 'Whole number',
      'cfdt_decimal': 'Decimal number',
      'cfdt_boolean': 'Yes / No',
      'cfdt_date': 'Date',
      'cfdt_dateTime': 'Date and time',
      'cfdt_json': 'Structured data',
      'cfdt_singleSelect': 'Single choice',
      'cfdt_multiSelect': 'Multiple choice',
      'cfdt_time': 'Time',
      'cfdt_phone': 'Phone',
      'cfdt_email': 'Email',
      'cfdt_url': 'URL',
      'cfdt_dropdown': 'Dropdown',
      'cfdt_memberReference': 'Member',
      'cfdt_servantReference': 'Servant',
      'cfdt_entityReference': 'Entity reference',
      'cfdt_entityMultiReference': 'Entity multi-reference',
      'customFeatures': 'Features',
      'noCustomFeaturesYet': 'No custom features yet.',
      'newCustomFeature': 'New feature',
      'editCustomFeature': 'Edit feature',
      'deleteCustomFeature': 'Delete feature',
      'deleteCustomFeatureForever':
          'This permanently deletes the feature, its entities, and all records.',
      'customEntities': 'Entities',
      'noCustomEntitiesYet': 'No entities yet.',
      'newCustomEntity': 'New entity',
      'editCustomEntity': 'Edit entity',
      'deleteCustomEntity': 'Delete entity',
      'deleteCustomEntityForever':
          'This permanently deletes the entity, its fields, and all records.',
      'pluralDisplayNameLabel': 'Plural name',
      'pluralDisplayNameEnglish': 'English plural name',
      'pluralDisplayNameArabic': 'Arabic plural name',
      'fields': 'Fields',
      'permissions': 'Permissions',
      'openRecords': 'Open records',
      'uniqueField': 'Unique',
      'searchableField': 'Searchable',
      'showOnList': 'Show on list',
      'showOnForm': 'Show on form',
      'showOnDetails': 'Show on details',
      'targetEntity': 'Target entity',
      'deleteCustomFieldForever':
          'This permanently deletes the field and its stored values.',
      'permissionRead': 'Read',
      'permissionCreate': 'Create',
      'permissionUpdate': 'Update',
      'permissionDelete': 'Delete',
      'noRecordsYet': 'No records yet.',
      'recordsCount': '{count} records',
      'newRecord': 'New record',
      'editRecord': 'Edit record',
      'deleteRecord': 'Delete record',
      'deleteRecordForever': 'This permanently deletes the record.',
      'manageFeature': 'Manage feature',
      'changesSaved': 'Changes saved.',
      'entityFieldsNotConfigured':
          'An admin must define which attributes to store for this entity (Custom Fields).',
      'configureEntityAttributesTitle': 'Configure {entity} attributes',
      'customFieldsAdminDescription':
          'System fields from the backend model appear at the top. Custom fields you create appear below. Configure labels, visibility, order, and validation; active fields appear on create, edit, and detail screens.',
      'recommendedSyncKeysHint':
          'Tip: use internal keys like name, ageOfMembers, or leaderServantId (classroom) to also update list titles when auto-generated from display names.',
      // Auth
      'registrationSuccessfulPleaseSignIn':
          'Registration successful. Please sign in.',
      'registrationPendingApproval':
          'Registration submitted. An administrator must approve your account before you can sign in.',
      // Common
      'yes': 'Yes',
      'no': 'No',
      'unknownName': 'Unknown',
      'notAvailable': '—',
      'timeFormatHint': 'HH:mm',
      'churchBrand': 'MY Church',
      // Errors
      'genericErrorTryAgain': 'An error occurred. Please try again.',
      'invalidCredentialsPleaseTryAgain':
          'Wrong credentials. Please try again.',
      'sessionExpiredPleaseSignIn':
          'Your session has expired. Please sign in again.',
      'networkErrorTryAgain':
          'Network error. Please check your connection and try again.',
      'somethingWentWrongTryAgain': 'Something went wrong. Please try again.',
      'serverErrorTryLater': 'Server error. Please try again later.',
      // IDs / API
      'invalidMemberId': 'Invalid member id.',
      'invalidMemberIdDetail':
          'Invalid member id. Open this screen from the list after the API returns real ids.',
      'memberIdMissingFromApi':
          'Member id is missing from the server response. The API must include an id field on each member.',
      'servantIdMissingFromApi':
          'Servant id is missing from the server response. The API must include an id field on each servant.',
      // Attendance
      'noAttendanceSessionsYet': 'No attendance sessions yet.',
      'sessionNumber': 'Session #{id}',
      'recordsCountLabel': '{count} records',
      'attendanceHistoryWithClassroom': 'Attendance history • {classroom}',
      'meetingServantsMembersSummary':
          'Servants: {servants} • Members: {members}',
      // Routing / screens
      'editMeeting': 'Edit meeting',
      'editChurch': 'Edit church',
      'classroomDetails': 'Classroom details',
      'customFieldValues': 'Custom field values',
      'entityChurch': 'Church',
      // Custom fields extras
      'additionalFields': 'Additional fields',
      'additionalFieldsSaved': 'Additional fields saved',
      'saveAdditionalFields': 'Save additional fields',
      'entityAdditionalFieldsTitle': '{entity} — additional fields',
      'failedToLoadCustomFields': 'Failed to load custom fields:',
      'isoDateTimeHint': 'ISO date-time',
      'jsonExampleHint': '{"key": "value"}',
      // Admin
      'rejectUserConfirm': 'This will reject {name}.',
      // Validation templates
      'fieldIsRequired': '{name} is required',
      'fieldFormatInvalid': '{name} does not match the required format',
      'fieldMustBeWholeNumber': '{name} must be a whole number',
      'fieldMustBeNumber': '{name} must be a number',
      'fieldMustBeBoolean': '{name} must be true or false',
      'fieldMustBeValidDate': '{name} must be a valid date',
      'fieldMustBeValidDateTime': '{name} must be a valid date/time',
      'fieldMustBeValidJson': '{name} must be valid JSON',
      'selectValidOptionFor': 'Select a valid option for {name}',
      'fieldRequiresAtLeastOneOption': '{name} requires at least one option',
      'invalidSelectionFor': 'Invalid selection for {name}',
      // Web landing
      'landingBrandSubtitle': 'كنيستي',
      'landingHeroHeadline': 'Manage Your Church. Connect Your Community.',
      'landingHeroSubtitle':
          'My Church helps Church Admins, Meeting Admins, and servants organize meetings, classrooms, members, attendance, and custom information — with approval-based registration.',
      'landingFeaturesTitle': 'What you can do',
      'landingFeaturesSubtitle':
          'Built for real church workflows already available in My Church.',
      'landingFeatureChurchTitle': 'Church & meeting management',
      'landingFeatureChurchBody':
          'Church Admins manage church and meeting information. Meeting Admins organize their meeting. Public IDs make it easy to invite the right people.',
      'landingFeaturePeopleTitle': 'Members & servants',
      'landingFeaturePeopleBody':
          'Manage members and servants for your church or meeting according to your role and permissions.',
      'landingFeatureAttendanceTitle': 'Attendance',
      'landingFeatureAttendanceBody':
          'Take and review attendance for classrooms and meetings, including meeting-specific attendance criteria.',
      'landingFeatureClassroomsTitle': 'Classrooms',
      'landingFeatureClassroomsBody':
          'Organize classrooms (groups), assign servants, and keep members structured under each meeting.',
      'landingFeatureCustomFieldsTitle': 'Custom fields',
      'landingFeatureCustomFieldsBody':
          'Administrators can add custom fields to Members, Servants, Classrooms, Meetings, and Churches — including text, numbers, dates, booleans, and selections — beyond the default fields.',
      'landingFeatureRolesTitle': 'Role-based access',
      'landingFeatureRolesBody':
          'Church Admin, Meeting Admin, and Servant roles control what each person can see and manage.',
      'landingFeatureTenantTitle': 'Separated church environments',
      'landingFeatureTenantBody':
          'Each church has its own organized environment. Users only access the information they are authorized to use.',
      'landingFeatureNotificationsTitle': 'In-app notifications',
      'landingFeatureNotificationsBody':
          'Receive notifications in the app so you stay informed about important updates.',
      'landingRegistrationTitle': 'How registration works',
      'landingRegistrationSubtitle':
          'Registration is administrator-controlled. An admin registers first, shares a code, reviews requests, then grants access.',
      'landingRegStep1': 'Administrator',
      'landingRegStep2': 'Register church / meeting',
      'landingRegStep3': 'Get Public ID code',
      'landingRegStep4': 'Share the code',
      'landingRegStep5': 'Servant registers',
      'landingRegStep6': 'Admin reviews',
      'landingRegStep7': 'Access granted',
      'landingRegChurchPathTitle': 'For a church',
      'landingRegChurchPathBody':
          'A Church Admin registers the church first and receives a church Public ID. They share that code with servants or Meeting Admins who should join. Those users register with the code, then the Church Admin reviews and approves pending requests before access is granted.',
      'landingRegMeetingPathTitle': 'For a meeting',
      'landingRegMeetingPathBody':
          'A Meeting Admin registers (or is approved for) a meeting and can share the meeting Public ID. Servants register using the shared code. The Meeting Admin reviews pending servants and users, then approves them so they can access meeting features according to their role.',
      'landingHowTitle': 'Get started in five steps',
      'landingHowSubtitle':
          'From first registration to day-to-day church management.',
      'landingHowStep1Title': 'Register',
      'landingHowStep1Body':
          'Choose existing church or create a new church as Church Admin or Meeting Admin.',
      'landingHowStep2Title': 'Set up',
      'landingHowStep2Body':
          'Complete church or meeting details and receive your Public ID.',
      'landingHowStep3Title': 'Share the code',
      'landingHowStep3Body':
          'Share the church or meeting Public ID with the people who should join.',
      'landingHowStep4Title': 'Approve servants',
      'landingHowStep4Body':
          'Review registration requests and approve or reject them.',
      'landingHowStep5Title': 'Manage your church',
      'landingHowStep5Body':
          'Organize classrooms, members, servants, attendance, and custom fields.',
      'landingPlatformsTitle': 'Web and mobile',
      'landingPlatformsSubtitle':
          'Use My Church where you work — browser or mobile app.',
      'landingPlatformWeb': 'Web',
      'landingPlatformMobile': 'Mobile app',
      'landingPlatformsNote':
          'Web and mobile connect to the same My Church platform. This landing page is available on the web experience.',
      'landingContactTitle': 'Have a suggestion?',
      'landingContactSubtitle':
          "We'd love to hear your feedback and suggestions for improving My Church.",
      'landingContactPhone': 'Phone',
      'landingContactEmail': 'Email',
      'landingContactHint':
          'Tap phone or email to contact us about ideas and improvements.',
      'landingCtaTitle': 'Ready to organize your church?',
      'landingCtaSubtitle':
          'Create an account or sign in to continue to My Church.',
      'landingFooterTagline':
          'Church management for meetings, classrooms, members, attendance, and more.',
      'landingPrivacyPolicy': 'Privacy Policy',
      'landingAccountDeletion': 'Account Deletion',
      'landingBackToHome': 'Back to home',
      'landingFooterCopyright': '© {year} My Church (كنيستي)',
      'approvals': 'Approvals',
      'approvalsSubtitle':
          'Review people waiting to join this church or meeting.',
      'assignedMembersScopeHint':
          'You are viewing members assigned to your classroom or group — not every member in this meeting.',
      'allMembersScopeHint': 'You are viewing every member in this meeting.',
      'noMembersYetTitle': 'No members yet',
      'noMembersYetBody':
          'No members have been added here yet. Add a member if you have permission.',
      'noMembersSearchTitle': 'No matching members',
      'noMembersSearchBody': 'Try a different name or clear the search.',
      'noMeetingsYetTitle': 'No meetings yet',
      'noMeetingsYetBody':
          'Create the first meeting so servants and members have a place to belong.',
      'noServantsYetTitle': 'No servants yet',
      'noServantsYetBody':
          'No servants are listed here yet. New registration requests appear under Pending Requests.',
      'pendingRequests': 'Pending Requests',
      'pendingRequestsCount': '{count} people are waiting for approval.',
      'noPendingRequests': 'No pending requests.',
      'noPendingRequestsBody': 'New registration requests will appear here.',
      'activeServants': 'Active',
      'searchServants': 'Search servants...',
      'requestedAccess': 'Requested access',
      'approveRequestTitle': 'Approve this request?',
      'approveRequestBody':
          '{name} will be added as a {role} and will receive access according to the permissions configured for this meeting.',
      'rejectRequestTitle': 'Reject this request?',
      'rejectRequestBody':
          'This person will not be given access to this meeting.',
      'requestApproved': 'Request approved successfully.',
      'requestRejected': 'Request rejected.',
      'requestApproveFailed':
          "We couldn't approve this request. Please try again.",
      'requestAlreadyProcessed': 'This request has already been processed.',
      'servantActive': 'Active',
      'churchLanguages': 'Languages',
      'churchLanguagesDescription':
          'Choose which languages are available to people using this church.',
      'defaultLanguage': 'Default language',
      'usersChoosePreferredLanguage':
          'Users can choose their preferred language from the languages supported by this church.',
      'removeLanguageTitle': 'Remove {language} support?',
      'removeLanguageBody':
          'Existing translations will be kept, but {language} will no longer be available as a user language.',
      'removeLanguageConfirm': 'Remove {language}',
      'appLanguage': 'Application Language',
      'applicationLanguage': 'Application Language',
      'applicationLanguageDescription':
          'Choose the language used throughout the My Church application.',
      'customizationLanguage': 'Customization Language',
      'customizationLanguageDescription':
          'Choose the language used when creating and managing custom fields and custom features. This does not change the language of the My Church application.',
      'customizationWorkingLanguageHint':
          'The selected customization language is shown first when editing names.',
      'customizationLanguagesTitle': 'Customization Languages',
      'customizationLanguagesSetupIntro':
          'Custom Fields and Custom Features can have names in both English and Arabic. Tell us which languages are used by people in this meeting/church so we can show each user the appropriate name.',
      'customizationLanguagesSetupPurpose':
          'This setting is used for Custom Fields and Custom Features. If your meeting uses more than one language, you can provide names in each supported language. Users will see the name that matches their application language. This does not change the language of the My Church application.',
      'customizationLanguagesYourLanguage': 'Your language: {language}',
      'customizationLanguagesOtherQuestion':
          'Is {language} used by anyone in this meeting/church?',
      'customizationLanguagesPreviewTitle': 'Languages:',
      'customizationLanguagesSummaryBody':
          'Used for Custom Field and Feature names. Users will see the name matching their application language.',
      'customizationLanguagesAnswerRequired':
          'Please answer whether the other language is used.',
      'customizationLanguagesSaveFailed':
          'Could not save customization languages. Please try again.',
      'customizationNamePerLanguageHint':
          'Each name will appear only to users who use that language.',
      'continueLabel': 'Continue',
      'editLabel': 'Edit',
      'chooseYourLanguage': 'Choose your language',
      'chooseYourLanguageHint':
          'Select the language you would like to use in My Church.',
      'arabicTranslationOptional': 'Arabic translation is optional.',
      'translationMissing': 'Translation missing',
      'missingTranslationWarning':
          'A translation has not been added. Users who use the other language may see the default name.',
      'saveAnyway': 'Save anyway',
      'customization': 'Customization',
      'customizeYourChurch': 'Customize your church',
      'customizationIntro':
          'Custom Fields store additional information. Optional Features add predefined modules such as Stock.',
      'customFieldsLanding':
          'Add additional information that is specific to your church or meeting.',
      'customFieldsExamples':
          'For example: Birth Date, School, Address, or Service.',
      'customFeaturesLanding':
          'Customize your meeting with additional features that fit the way your church works.',
      'noCustomFeaturesYetBody':
          'Custom features can help you add information, workflows, or options that are not part of the standard setup.',
      'optionalFeatures': 'Optional Features',
      'optionalFeaturesLanding':
          'Enable predefined modules for your church or meeting. When enabled, they become available to authorized users.',
      'noOptionalModulesYet': 'No optional modules are available yet.',
      'stockModule': 'Stock',
      'addStockItem': 'Add item',
      'editStockItem': 'Edit item',
      'deleteStockItem': 'Delete item',
      'confirmDeleteStockItem':
          'Are you sure you want to delete "{name}" from stock?',
      'noStockItemsYet': 'No stock items yet. Add your first item.',
      'stockAmount': 'Amount',
      'stockDescription': 'Description',
      'stockDescriptionAr': 'Description (Arabic)',
      'stockItemCreated': 'Stock item created.',
      'stockItemUpdated': 'Stock item updated.',
      'stockItemDeleted': 'Stock item deleted.',
      'amountCannotBeNegative': 'Amount cannot be negative.',
      'stockInvalidAmount': 'Enter a valid amount.',
      'moduleNotEnabled':
          'This module is not enabled for your organization.',
      'entityStockItem': 'Stock item',
      'arabicTranslationMissing': 'Arabic translation missing',
      'englishTranslationMissing': 'English translation missing',
      'fieldNameHelp':
          'The field name is what servants and administrators will see when viewing or editing a member.',
      'showPassword': 'Show password',
      'hidePassword': 'Hide password',
      'loginFailedNoToken': 'Sign-in did not complete. Please try again.',
      'close': 'Close',
      'memberExcelConfirmUpdateTitle': 'Update existing members?',
      'memberExcelConfirmUpdateBody':
          'This will overwrite existing member records that match the imported file. This cannot be undone from here.',
      'englishShort': 'EN',
      'arabicShort': 'ع',
    },
    'ar': {
      // Auth
      'login': 'تسجيل الدخول',
      'register': 'تسجيل',
      'name': 'الاسم',
      'password': 'كلمة المرور',
      'enterName': 'أدخل اسمك',
      'enterPassword': 'أدخل كلمة المرور',
      'nameRequired': 'الاسم مطلوب',
      'passwordRequired': 'كلمة المرور مطلوبة',
      'dontHaveAccount': 'ليس لديك حساب؟ سجل الآن',
      'createAccount': 'إنشاء حساب',
      'confirmPassword': 'تأكيد كلمة المرور',
      'enterConfirmPassword': 'أدخل تأكيد كلمة المرور',
      'pleaseConfirmPassword': 'يرجى تأكيد كلمة المرور',
      'phoneNumber': 'رقم الهاتف',
      'enterPhoneNumber': 'أدخل رقم هاتفك',
      'phoneRequired': 'رقم الهاتف مطلوب',
      'passwordTooShort': 'كلمة المرور يجب أن تكون 6 أحرف على الأقل',
      'passwordsDoNotMatch': 'كلمتا المرور غير متطابقتين',
      'alreadyHaveAccount': 'لديك حساب بالفعل؟ سجل دخولك',
      // Dashboard
      'dashboard': 'لوحة التحكم',
      'welcome': 'مرحباً!',
      'sundaySchoolManagement': 'إدارة الكنيسه',
      'quickAccess': 'الوصول السريع',
      'members': 'الأعضاء',
      'attendance': 'الحضور',
      'groups': 'المجموعه',
      'classrooms': 'المجموعات',
      'servants': 'الخدام',
      'logout': 'تسجيل الخروج',
      'deleteAccount': 'حذف الحساب',
      'deleteAccountTitle': 'هل تريد حذف حسابك؟',
      'deleteAccountWarning':
          'حذف حسابك نهائي ولا يمكن التراجع عنه. سيتم حذف جميع البيانات الشخصية المرتبطة بحسابك نهائياً.',
      'deleteAccountSuccess': 'تم حذف حسابك نهائياً.',
      'deleteAccountFailure': 'تعذر حذف حسابك. يرجى المحاولة مرة أخرى.',
      'deletingAccount': 'جارٍ حذف الحساب…',
      'sundaySchool': 'كنيستي',
      'appTitle': 'كنيستي',
      'managementSystem': 'نظام الإدارة',
      // Children
      'noMembers': 'لا يوجد أعضاء بعد. اضغط + للإضافة.',
      'addMember': 'إضافة مخدوم',
      'editMember': 'تعديل مخدوم',
      'memberDetails': 'تفاصيل المخدوم',
      'search': 'بحث',
      'searchMembers': 'البحث عن الأعضاء',
      'firstName': 'الاسم الأول',
      'middleName': 'الاسم الأوسط',
      'lastName': 'الاسم الأخير',
      'fullName': 'الاسم الكامل',
      'gender': 'الجنس',
      'male': 'ذكر',
      'female': 'أنثى',
      'address': 'العنوان',
      'dateOfBirth': 'تاريخ الميلاد',
      'joiningDate': 'تاريخ الانضمام',
      'phoneNumbers': 'أرقام الهاتف',
      'relation': 'صلة القرابة',
      'phone': 'الهاتف',
      'save': 'حفظ التغييرات',
      'delete': 'حذف',
      'classroomId': 'المجموعه',
      'cancel': 'إلغاء',
      'deleteMember': 'حذف مخدوم',
      'confirmDeleteMember': 'هل أنت متأكد من حذف هذا المخدوم؟',
      'memberAddedSuccessfully': 'تمت إضافة المخدوم بنجاح',
      'memberUpdatedSuccessfully': 'تم تحديث المخدوم بنجاح',
      'memberDeletedSuccessfully': 'تم حذف المخدوم بنجاح',
      'firstNameRequired': 'الاسم الأول مطلوب',
      'dobRequired': 'تاريخ الميلاد مطلوب',
      'joiningDateRequired': 'تاريخ الانضمام مطلوب',
      'spiritualDateOfBirth': 'تاريخ الميلاد الروحي (اختياري)',
      'haveBrothersInProgram': 'لديه إخوة في البرنامج',
      'brothersNamesSection': 'أسماء الإخوة',
      'brotherName': 'اسم الأخ',
      'addBrotherName': 'إضافة أخ',
      'memberNotesSection': 'ملاحظات',
      'addNoteLine': 'إضافة ملاحظة',
      'noteLine': 'ملاحظة',
      'lastAttendanceDate': 'تاريخ آخر حضور',
      'totalDaysAttended': 'إجمالي أيام الحضور',
      'discipline': 'ملتزم',
      'fatherName': 'اسم الأب',
      'familyName': 'اسم العائلة',
      'memberSectionPersonal': 'المعلومات الشخصية',
      'memberSectionDates': 'التواريخ',
      'disciplineStatus': 'ملتزم',
      'disciplineStatusHint': 'حدّد إذا كان المخدوم ضمن قائمة الانضباط',
      'fullNameComputedHint': 'يُولَّد الاسم الكامل تلقائياً من معلومات الاسم',
      'optionalLabel': 'اختياري',
      'clearLabel': 'مسح',
      'haveBrothersQuestion': 'هل لدى المخدوم إخوة في البرنامج؟',
      'addPhoneNumber': 'إضافة رقم هاتف',
      'removePhoneNumber': 'إزالة رقم الهاتف',
      'selectFromContacts': 'اختيار من جهات الاتصال',
      'contactsPermissionDenied': 'يلزم إذن جهات الاتصال لاختيار رقم هاتف.',
      'contactsPermissionPermanentlyDenied':
          'تم حظر الوصول إلى جهات الاتصال. افتح إعدادات التطبيق للسماح ثم حاول مرة أخرى.',
      'openAppSettings': 'فتح الإعدادات',
      'contactHasNoPhone': 'جهة الاتصال هذه لا تحتوي على رقم هاتف.',
      'selectContactPhoneNumber': 'اختر رقم هاتف',
      'contactsPickerUnavailable':
          'اختيار جهات الاتصال غير مدعوم في هذا المتصفح. أدخل رقم الهاتف أو الصقه يدوياً.',
      'contactsPickerFailed':
          'تعذر فتح منتقي جهات الاتصال. أدخل رقم الهاتف أو الصقه يدوياً.',
      'removeBrother': 'إزالة أخ',
      'removeNote': 'إزالة ملاحظة',
      'phoneRelationMember': 'المخدوم',
      'phoneRelationFather': 'الأب',
      'phoneRelationMother': 'الأم',
      'phoneRelationBrother': 'الأخ',
      'phoneRelationSister': 'الأخت',
      'phoneRelationGuardian': 'ولي الأمر',
      'phoneRelationOther': 'أخرى',
      'invalidPhoneFormat': 'أدخل رقماً هاتفياً صالحاً',
      'relationRequiredWhenPhone': 'اختر صلة القرابة عند إدخال رقم هاتف',
      'classroomIdsOptional': ' المجموعه (مفصولة بفاصلة )',
      'weeklyAppointmentHint': 'وقت فقط، مثال 09:00',
      'invalidWeeklyAppointment': 'أدخل وقتاً صحيحاً',
      'meetingDayOfWeek': 'يوم الأسبوع',
      'weekdaySaturday': 'السبت',
      'weekdaySunday': 'الأحد',
      'weekdayMonday': 'الإثنين',
      'weekdayTuesday': 'الثلاثاء',
      'weekdayWednesday': 'الأربعاء',
      'weekdayThursday': 'الخميس',
      'weekdayFriday': 'الجمعة',
      // Servants
      'selectClassroom': 'المجموعه',

      'noServants': 'لا يوجد خدام.',
      'addServant': 'إضافة خادم',
      'editServant': 'تعديل خادم',
      'servantDetails': 'تفاصيل الخادم',
      'birthDate': 'تاريخ الميلاد',
      'deleteServant': 'حذف خادم',
      'confirmDeleteServant': 'هل أنت متأكد من حذف هذا الخادم؟',
      'servantAddedSuccessfully': 'تمت إضافة الخادم بنجاح',
      'servantUpdatedSuccessfully': 'تم تحديث الخادم بنجاح',
      'servantDeletedSuccessfully': 'تم حذف الخادم',
      'deleteMeeting': 'حذف الاجتماع',
      'confirmDeleteMeeting':
          'سيؤدي حذف هذا الاجتماع إلى حذف جميع المجموعه وجميع الأعضاء داخل هذه المجموعه نهائياً. لا يمكن التراجع عن هذا الإجراء. هل تريد المتابعة؟',
      'meetingDeletedSuccessfully': 'تم حذف الاجتماع بنجاح',
      'deleteClassroom': 'حذف المجموعه',
      'confirmDeleteClassroom':
          'حذف هذا المجموعه وجميع الأعضاء المعيّنين فيه؟ لا يمكن التراجع عن هذا الإجراء.',
      'classroomDeletedSuccessfully': 'تم حذف المجموعه بنجاح',
      'leaderServantLabel': 'الخادم المسؤول',
      'assignedServantsLabel': 'الخدام المعيّنون',
      'noServantsAssigned': 'لا يوجد خدام معيّنون',
      // Registration
      'churchId': 'كود الكنيسه (اطلبه من الراعي)',
      'enterChurchId': 'أدخل كود كنيستك',
      'churchIdRequired': 'كود الكنيسة مطلوب',
      'churchOrMeetingIdLabel': 'كود الكنيسة أو كود الاجتماع',
      'enterChurchOrMeetingId': 'أدخل كود الكنيسة أو كود الاجتماع',
      'churchOrMeetingIdRequired': 'كود الكنيسة أو كود الاجتماع مطلوب',
      'requestedMeetingNameChurchIdHint':
          'مطلوب فقط عند التسجيل بكود الكنيسة (وليس كود الاجتماع).',
      'meetingAdminPhoneChurchIdHint':
          'مطلوب للخدام المسجّلين بكود الكنيسة فقط.',
      'meetingId': 'كود الاجتماع',
      'enterMeetingId': 'أدخل كود الاجتماع',
      'meetingIdRequired': 'كود الاجتماع مطلوب',
      'churchName': 'اسم الكنيسة',
      'enterChurchName': 'أدخل اسم الكنيسة',
      'churchNameRequired': 'اسم الكنيسة مطلوب',
      'meetingName': 'اسم الاجتماع',
      'enterMeetingName': 'أدخل اسم الاجتماع',
      'meetingNameRequired': 'اسم الاجتماع مطلوب',
      'selectRegistrationType': 'اختر نوع التسجيل',
      'registerTypeServant': 'خادم',
      'registerTypeChurchAdmin': 'قائد الكنيسة',
      'registerTypeMeetingAdmin': 'قائد اجتماع',
      'churchExistsQuestion': 'هل كنيستك مسجّلة بالفعل في التطبيق؟',
      'churchExistsYes': 'نعم، كنيستي موجودة بالفعل',
      'churchExistsNo': 'لا، كنيستي غير موجودة بعد',
      'joinExistingChurchTitle': 'الانضمام إلى كنيسة موجودة',
      'meetingAdminPhone': 'رقم هاتف قائد الاجتماع',
      'enterMeetingAdminPhone': 'أدخل رقم هاتف قائد الاجتماع',
      'meetingAdminPhoneRequired': 'رقم هاتف قائد الاجتماع مطلوب',
      'noMeetingsToAssign':
          'لا توجد اجتماعات بعد. أنشئ اجتماعًا قبل الموافقة على هذا المستخدم.',
      'weeklyAppointment': 'الموعد الأسبوعي',
      'weeklyAppointmentRequired': 'الموعد الأسبوعي مطلوب',
      'phoneAlreadyUsed':
          'رقم الهاتف مستخدم بالفعل. يرجى تسجيل الدخول أو استخدام رقم آخر.',
      'phoneInvalid': 'أدخل رقم هاتف صالح (مثال: +201001234567).',
      'churchNameAlreadyExists': 'كنيسة بهذا الاسم موجودة بالفعل.',
      'churchOrMeetingNotFound': 'الكنيسة أو الاجتماع غير موجود.',
      'churchOrMeetingIdInvalid': 'يلزم إدخال معرّف كنيسة أو اجتماع صالح.',
      'meetingAdminPhoneRequiredForServants':
          'رقم هاتف قائد الاجتماع مطلوب للخدام.',
      'registrationUsernameConflict':
          'فشل التسجيل بسبب تعارض في اسم المستخدم. يرجى المحاولة مرة أخرى.',
      'meetingNotInChurch': 'الاجتماع المحدد لا ينتمي إلى الكنيسة المحددة.',
      'validationFailed': 'فشل التحقق من البيانات',
      'confirmPasswordRequired': 'تأكيد كلمة المرور مطلوب.',
      'passwordRequiresDigit':
          'يجب أن تحتوي كلمة المرور على رقم واحد على الأقل.',
      'passwordRequiresLower':
          'يجب أن تحتوي كلمة المرور على حرف صغير واحد على الأقل.',
      'passwordRequiresUpper':
          'يجب أن تحتوي كلمة المرور على حرف كبير واحد على الأقل.',
      'passwordRequiresNonAlphanumeric':
          'يجب أن تحتوي كلمة المرور على رمز خاص واحد على الأقل.',
      'registrationDataInvalid': 'بيانات التسجيل غير صالحة.',
      'churchAlreadyExists': 'الكنيسة موجودة بالفعل.',
      'passwordMustContainAtLeast6':
          'يجب أن تحتوي كلمة المرور على 6 أحرف على الأقل.',
      // Attendance
      'takeAttendance': 'تسجيل الحضور',
      'viewAttendance': 'عرض الحضور',
      'notes': 'ملاحظات',
      'sessionNotes': 'ملاحظات الجلسة (اختياري)',
      'present': 'حاضر',
      'absent': 'غائب',
      'late': 'متأخر',
      'excused': 'معذور',
      'homework': 'الواجب',
      'tools': 'الأدوات',
      'status': 'الحالة',
      'submit': 'حفظ الحضور',
      'sessionId': 'الجلسة',
      'load': 'تحميل',
      'markAllPresent': 'تحديد الكل حاضر',
      'enterClassroomAndLoad': 'أدخل  المجموعه واضغط تحميل\nلعرض الأعضاء.',
      'attendanceSaved': 'تم حفظ الحضور!',
      'loadMembersFirst': 'قم بتحميل الأعضاء أولاً',
      'enterClassroomId': 'أدخل  المجموعه',
      'sessionInfo': 'معلومات الجلسة',
      'date': 'التاريخ',
      'records': 'السجلات',
      'lightMode': 'الوضع الفاتح',
      'darkMode': 'الوضع الداكن',
      'language': 'اللغة',
      'english': 'الإنجليزية',
      'arabic': 'العربية',

      // Roles / Admin
      'admin': 'مسؤول',
      'superAdmin': 'مسؤول عام',
      'pendingServants': 'الخدام المعلّقون',
      'pendingAdmins': 'المسؤولون المعلّقون',
      'openPendingServants': 'فتح الخدام المعلّقين',
      'approve': 'قبول',
      'reject': 'رفض',
      'assign': 'تعيين',
      'assignClass': 'تعيين مجموعه',
      'assignClassroom': 'تعيين مجموعه',
      'classroom': 'المجموعه',
      'pleaseSelectClassroom': 'يرجى اختيار مجموعه.',
      'classAssigned': 'تم تعيين المجموعه.',
      'noPendingServants': 'لا يوجد خدام معلّقون.',
      'noPendingAdmins': 'لا يوجد مسؤولون معلّقون.',
      'noName': '(بدون اسم)',
      'noPhone': '(بدون رقم)',
      'rejectServantTitle': 'رفض الخادم؟',
      'rejectAdminTitle': 'رفض المسؤول؟',
      'rejectThisUser': 'هذا المستخدم',
      'approvedUser': 'تم القبول',
      'rejectedUser': 'تم الرفض',
      'pendingUsers': 'المستخدمون المعلّقون',
      'noPendingUsers': 'لا يوجد مستخدمون معلّقون.',
      'requestedMeetingName': 'اسم الاجتماع المطلوب',
      'enterRequestedMeetingName': 'مثال: إعدادي بنين، الجامعة، اجتماع الخدام',
      'requestedMeetingNameRequired': 'اسم الاجتماع المطلوب مطلوب.',
      'requestedMeetingLabel': 'الاجتماع المطلوب',
      'requestedRoleLabel': 'الدور',
      'registrationDateLabel': 'تاريخ التسجيل',
      'publicChurchIdLabel': 'معرّف الكنيسة العام',
      'publicMeetingIdLabel': 'معرّف الاجتماع العام',
      'approveUserTitle': 'قبول المستخدم',
      'meetingSelectionRequired': 'يرجى اختيار اجتماع لهذا المستخدم.',
      'rejectReasonOptional': 'السبب (اختياري)',
      'accountPendingApproval': 'حسابك في انتظار موافقة مسؤول الكنيسة.',
      'accountRejected': 'تم رفض طلب تسجيلك.',
      'assignClassTooltip': 'تعيين مجموعه',
      'couldNotVerifyRole': 'تعذر التحقق من الدور:',
      'adminOnlyScreen': 'هذه الصفحة خاصة بالقاده فقط.',
      'noRoleFoundPleaseRelogin':
          'لم يتم العثور على دور في جلستك. يرجى تسجيل الخروج ثم تسجيل الدخول مرة أخرى.',

      // Meetings (Super Admin dialogs)
      'addMeeting': 'إضافة اجتماع',
      'add': 'إضافة',
      'meetingAddedSuccessfully': 'تمت إضافة الاجتماع بنجاح.',
      'meetingNameLabel': 'اسم الاجتماع',
      'enterMeetingNameHint': 'أدخل اسم الاجتماع',
      'meetingNameRequiredGeneric': 'اسم الاجتماع مطلوب',
      'dayOfWeekRequired': 'يوم الأسبوع مطلوب',
      'weeklyAppointmentTime': 'وقت الموعد الأسبوعي',
      'weeklyAppointmentTimeRequired': 'وقت الموعد الأسبوعي مطلوب',
      'divideMeetingIntoClassroomsQuestion':
          'هل تريد تقسيم هذا الاجتماع إلى فصول؟',
      'divideMeetingIntoClassroomsHint':
          'إذا اخترت لا، تتم إدارة الأعضاء والحضور مباشرة على مستوى الاجتماع.',
      'yesDivideIntoClassrooms': 'نعم، استخدم الفصول',
      'noKeepMeetingWithoutClassrooms': 'لا، بدون فصول',
      'meetingAttendance': 'حضور الاجتماع',
      'noMembersInMeetingYet': 'لا يوجد أعضاء في هذا الاجتماع بعد.',
      'meetingHome': 'الاجتماع',
      'attendanceCriteria': 'معايير الحضور',
      'addAttendanceCriterion': 'إضافة معيار',
      'editAttendanceCriterion': 'تعديل المعيار',
      'deleteAttendanceCriterion': 'حذف المعيار',
      'deleteAttendanceCriterionConfirm':
          'إزالة هذا المعيار من الحضور الجديد؟ السجلات السابقة تبقى كما هي.',
      'criterionDisplayName': 'الاسم الظاهر',
      'criterionDisplayNameAr': 'الاسم الظاهر (عربي)',
      'criterionDisplayNameRequired': 'الاسم الظاهر مطلوب',
      'criterionAddedSuccessfully': 'تمت إضافة المعيار.',
      'criterionUpdatedSuccessfully': 'تم تحديث المعيار.',
      'criterionDeletedSuccessfully': 'تم حذف المعيار.',
      'noAttendanceCriteriaYet': 'لا توجد معايير حضور بعد.',
      'active': 'نشط',
      'inactive': 'غير نشط',

      // Servant
      'servant': 'خادم',
      'servantOnlyScreen': 'هذه الصفحة خاصة بالخدام فقط.',

      // Notifications
      'notifications': 'الإشعارات',
      'noNotificationsYet': 'لا توجد إشعارات بعد.',

      // groups
      'classroomsHome': 'صفحة المجموعه',
      'classroomsTitleWithMeeting': 'المجموعه — {meetingName}',
      'addClassroom': 'إضافة مجموعه',
      'classroomNameLabel': 'اسم المجموعه',
      'enterClassroomNameHint': 'أدخل اسم المجموعه',
      'classroomNameRequiredGeneric': 'اسم المجموعه مطلوب',
      'ageOfMembersLabel': 'أعمار الأعضاء',
      'numberOfDisciplineMembersLabel': 'عدد الأعضاء الملتزمين',
      'totalMembersCountLabel': 'إجمالي عدد الأعضاء',
      'photoLabel': 'الصورة',
      'enterAgeRangeHint': 'أدخل نطاق الأعمار',
      'ageOfMembersRequiredGeneric': 'أعمار الأعضاء مطلوبة',
      'classroomAddedSuccessfully': 'تمت إضافة المجموعه بنجاح.',
      'visibleClassrooms': 'المجموعه',
      'noVisibleClassroomsFound': 'لم يتم العثور على مجموعات ظاهرة.',
      'attendanceHistory': 'سجل الحضور',

      // Members / Common actions
      'retry': 'إعادة المحاولة',
      'couldNotLoadMembers': 'تعذر تحميل الأعضاء:',
      'noMembersInClassroomYet': 'لا يوجد أعضاء في هذا المجموعه بعد.',
      'memberNumber': ' رقم المخدوم {id}',
      'classroomInvalidMissingId': 'مجموعه غير صالح: الكود مفقود.',
      'membersHeading': 'الأعضاء',
      'ageGroupLabel': 'الفئة العمرية: {age}',
      'pastAttendanceSessions': '{count} سجلات حضور سابقة',
      'servantsLabel': 'الخدام: {names}',

      // Meetings detail
      'meetingDetails': 'تفاصيل الاجتماع',
      'nameLabel': 'الاسم',
      'dayOfWeekLabel': 'يوم الأسبوع',
      'weeklyAppointmentLabel': 'الموعد الأسبوعي',
      'servantsCountLabel': 'عدد الخدام',
      'membersCountLabel': 'عدد الأعضاء',
      'addUpdateRemoveMembers': 'إدارة الأعضاء',
      'manageServants': 'إدارة الخدام',
      'home': 'الرئيسية',

      // Profile / Forms
      'profile': 'الملف الشخصي',
      'editProfile': 'تعديل الملف الشخصي',
      'profileInformation': 'معلومات الملف الشخصي',
      'servantInformation': 'معلومات الخادم',
      'appSettings': 'إعدادات التطبيق',
      'accountSection': 'الحساب',
      'dangerZone': 'منطقة خطرة',
      'appearance': 'المظهر',
      'appearanceDescription': 'اختر شكل تطبيق كنيستي على جهازك.',
      'appearanceLight': 'فاتح',
      'appearanceDark': 'داكن',
      'appearanceSystem': 'حسب النظام',
      'settings': 'الإعدادات',
      'memberExcelTitle': 'استيراد وتصدير Excel',
      'memberExcelChurchTitle': 'Excel لأعضاء الكنيسة',
      'memberExcelInstructionsTitle': 'طريقة الاستخدام',
      'memberExcelInstructionsBody':
          'حمّل القالب المُنشأ حسب حقول الأعضاء الحالية، املأه، ثم استورده. إذا تغيّرت حقول الأعضاء لاحقاً يصبح القالب القديم غير صالح — حمّل قالباً جديداً قبل الاستيراد مرة أخرى.',
      'memberExcelNameRequiredHint':
          'الاسم الأول والأوسط والأخير مطلوبة جميعاً. باقي الحقول اختيارية.',
      'memberExcelDownloadTemplate': 'تحميل القالب',
      'memberExcelImportMembers': 'استيراد الأعضاء',
      'memberExcelExportMembers': 'تصدير الأعضاء',
      'memberExcelExportTitle': 'حقول التصدير',
      'memberExcelExportHint':
          'اختر الحقول المطلوب تضمينها. كل الحقول محددة افتراضياً.',
      'memberExcelTemplateDownloaded': 'تم تحميل القالب.',
      'memberExcelExportDownloaded': 'تم تحميل ملف التصدير.',
      'memberExcelExportNoFields': 'اختر حقلًا واحدًا على الأقل للتصدير.',
      'memberExcelExportFieldsLoading': 'جاري تحميل حقول التصدير…',
      'memberExcelFileReadyTitle': 'الملف جاهز',
      'memberExcelFileReadyBody': 'ملف Excel جاهز. اضغط "حفظ الملف" لتنزيله.',
      'memberExcelSaveFile': 'حفظ الملف',
      'memberExcelSaveFailed': 'تعذر تجهيز ملف Excel للتنزيل.',
      'memberExcelInvalidFile': 'يرجى اختيار ملف Excel صالح (.xlsx أو .xls).',
      'memberExcelTemplateOutdated': 'قالب Excel قديم. يرجى تحميل أحدث قالب.',
      'memberExcelInvalidColumns': 'أعمدة غير صالحة',
      'memberExcelImportPreview': 'معاينة الاستيراد',
      'memberExcelTotalRows': 'إجمالي الصفوف',
      'memberExcelValidRows': 'صفوف صالحة',
      'memberExcelDuplicateRows': 'صفوف مكررة',
      'memberExcelInvalidRows': 'صفوف غير صالحة',
      'memberExcelSkipDuplicates': 'استيراد (تجاهل المكرر)',
      'memberExcelUpdateDuplicates': 'استيراد (تحديث المكرر)',
      'memberExcelImportCompleted': 'اكتمل الاستيراد',
      'memberExcelSuccessfullyImported': 'تم الاستيراد بنجاح',
      'memberExcelUpdated': 'تم التحديث',
      'memberExcelDuplicatesSkipped': 'تم تجاهل المكرر',
      'memberExcelFailed': 'فشل',
      'memberExcelSettingsTile': 'استيراد وتصدير Excel',
      'tapToChangePhoto': 'اضغط لتغيير الصورة',
      'takePhoto': 'التقاط صورة',
      'chooseFromGallery': 'اختيار من المعرض',
      'cameraPermissionDenied': 'يلزم إذن الكاميرا لالتقاط صورة.',
      'cameraPermissionPermanentlyDenied':
          'تم حظر الوصول إلى الكاميرا. افتح إعدادات التطبيق للسماح ثم حاول مرة أخرى.',
      'cameraUnavailable': 'لا توجد كاميرا متاحة على هذا الجهاز.',
      'cameraCaptureFailed': 'تعذر التقاط الصورة. يرجى المحاولة مرة أخرى.',
      'saveLabel': 'حفظ',
      'done': 'تم',
      'select': 'اختر',
      'failedToLoadOptions': 'تعذر تحميل الخيارات:',
      'failedToLoadProfile': 'تعذر تحميل الملف الشخصي:',
      'profileUpdated': 'تم تحديث الملف الشخصي.',
      'churchIdLabel': 'كود الكنيسة',
      'copyLabel': 'نسخ',
      'churchIdCopied': 'تم نسخ كود الكنيسة',
      'meetingIdLabel': 'كود الاجتماع',
      'meetingIdCopied': 'تم نسخ كود الاجتماع',
      'meetingSettings': 'إعدادات الاجتماع',
      'memberViews': 'طرق عرض الأعضاء',
      'memberViewAssignedOnlyTitle': 'الأعضاء المعيَّنين فقط',
      'memberViewAssignedOnlyDesc':
          'يمكن للخدام رؤية الأعضاء المعيَّنين لهم فقط.',
      'memberViewAllAndAssignedTitle': 'السماح لخدام محددين برؤية كل الأعضاء',
      'memberViewAllAndAssignedDesc':
          'اختر الخدام الذين يمكنهم رؤية كل أعضاء الاجتماع. الباقون يرون أعضائهم المعيَّنين فقط.',
      'selectServantsForAllMembersView': 'الخدام المسموح لهم برؤية كل الأعضاء',
      'noServantsInMeetingYet': 'لا يوجد خدام في هذا الاجتماع بعد.',
      'memberViewModeUpdated': 'تم تحديث إعداد عرض الأعضاء',
      'allMeetingMembers': 'كل الأعضاء',
      'myAssignedMembers': 'أعضائي',
      'churchMeetingsIdsTitle': 'أكواد الاجتماعات في كنيستك',
      'meetingLabel': 'الاجتماع',
      'selectMeeting': 'اختر الاجتماع',
      'classroomsLabel': 'المجموعه',
      'selectClassrooms': 'اختر المجموعه',
      'superAdminHome': 'الصفحة الرئيسيه',
      'loadingLabel': 'جار التحميل...',
      'errorLabel': 'خطأ:',
      'pendingCount': '{count} معلّق',
      'noVisibleMeetingsFound': 'لم يتم العثور على اجتماعات ظاهرة.',
      'failedToLoadVisibleMeetings': 'تعذر تحميل الاجتماعات :',
      'failedToLoadVisibleClassrooms': 'تعذر تحميل المجموعه :',
      'failedToLoadClassrooms': 'تعذر تحميل المجموعه:',
      'editMeetingTitle': 'تعديل الاجتماع: {meeting}',
      'pageNotFound': 'الصفحة غير موجودة:',
      'missingRequiredData': 'بيانات مطلوبة مفقودة لهذه الصفحة.',
      'optional': 'اختياري',
      'visibleMeetings': 'الاجتماعات ',
      'leaderServantOptional': 'الخادم المسؤول',
      'classroomServantsOptional': 'الخدام ',
      'selectServant': 'اختر خادماً',
      'meetingUpdated': 'تم تحديث الاجتماع.',
      'attendanceSessionsCount': '{count} جلسات حضور',
      'ageLabel': 'العمر: {age}',
      // Common
      'loading': 'جار التحميل...',
      'error': 'خطأ',
      'success': 'نجاح',
      'required': 'هذا الحقل مطلوب',
      'tapToSelectImage': 'اضغط لاختيار صورة',
      // Custom fields
      'customFields': 'المعلومات الجديده',
      'customFieldsForEntity': 'معلومات جديده — {entity}',
      'entityMember': 'المخدوم',
      'entityClassroom': 'المجموعه',
      'entityServant': 'الخادم',
      'entityMeeting': 'الاجتماع',
      'notAuthorized': 'غير مصرح',
      'noCustomFieldsYet': 'لا توجد معلومات جديده بعد.',
      'noFieldsConfigured': 'لا توجد معلومات مُعدّة بعد.',
      'systemFieldsSection': 'معلومات النظام',
      'systemFieldsSectionHint':
          'خصائص النموذج المدمجة. يمكنك تغيير التسميات وإخفاء المعلومات وإعادة الترتيب وضبط التحقق. لا يمكن تغيير أسماء أعمدة قاعدة البيانات.',
      'customFieldsSection': 'المعلومات الجديده',
      'systemFieldBadge': 'نظام',
      'fieldStatusRequired': 'إلزامي',
      'fieldStatusOptional': 'اختياري',
      'fieldHiddenInForms': 'مخفي في النماذج',
      'fieldHiddenLabel': 'مخفي في النماذج',
      'fieldHiddenHint':
          'عند التفعيل، لا يظهر هذا الحقل في شاشات الإنشاء أو التعديل.',
      'sortOrderLabel': 'ترتيب العرض',
      'fieldAppearancePositionLabel': 'موضع الظهور',
      'fieldPos_1': 'الأول',
      'fieldPos_2': 'الثاني',
      'fieldPos_3': 'الثالث',
      'fieldPos_4': 'الرابع',
      'fieldPos_5': 'الخامس',
      'fieldPos_6': 'السادس',
      'fieldPos_7': 'السابع',
      'fieldPos_8': 'الثامن',
      'fieldPos_9': 'التاسع',
      'fieldPos_10': 'العاشر',
      'fieldPositionNumber': 'الموضع {n}',
      'fieldPositionLast': 'الأخير',
      'deleteFieldPermanently': 'حذف الحقل نهائياً',
      'deleteFieldPermanentlyConfirm':
          'سيؤدي هذا إلى حذف "{name}" وجميع القيم المحفوظة نهائياً. لا يمكن التراجع عن هذا الإجراء.',
      'deletePermanently': 'حذف نهائي',
      'fieldMoreOptions': 'خيارات الحقل',
      'fieldDeletedPermanently': 'تم حذف الحقل نهائياً',
      'systemFieldCannotDelete': 'لا يمكن حذف حقل اسم الكيان نهائياً.',
      'placeholderLabel': 'نص توضيحي',
      'validationRegexLabel': 'نمط التحقق (تعبير نمطي)',
      'editSystemField': 'تعديل حقل النظام',
      'systemFieldNameLocked':
          'مفتاح قاعدة البيانات "{name}" ثابت ولا يمكن تغييره.',
      'systemFieldKeyLockedLabel':
          '"{label}" حقل نظام؛ لا يمكن تغيير اسم الخاصية الداخلي له.',
      'systemFieldCannotDeactivate': 'لا يمكن إلغاء تفعيل حقل اسم الكيان.',
      'systemFieldNotProvisioned':
          'حقل النظام هذا غير محفوظ على الخادم بعد. انشر أحدث إصدار من الواجهة البرمجية وأعد فتح هذه الشاشة.',
      'editCustomField': 'تعديل حقل مخصص',
      'newCustomField': 'حقل مخصص جديد',
      'displayNameLabel': 'الاسم المعروض',
      'displayNameEnglishLabel': 'الاسم بالإنجليزية',
      'displayNameArabicLabel': 'الاسم بالعربية',
      'displayNameRequired': 'الاسم مطلوب',
      'englishNameRequired': 'الاسم بالإنجليزية مطلوب',
      'arabicNameRequired': 'الاسم بالعربية مطلوب',
      'fieldTypeLabel': 'نوع الحقل',
      'fieldRequiredLabel': 'إلزامي',
      'fieldReadOnlyLabel': 'للقراءة فقط',
      'customFieldOptions': 'الخيارات',
      'addOption': 'إضافة خيار',
      'optionValueLabel': 'القيمة المخزنة',
      'optionLabelLabel': 'النص المعروض',
      'createField': 'إنشاء الحقل',
      'deactivateField': 'إلغاء تفعيل الحقل',
      'deactivateFieldConfirm':
          'إلغاء تفعيل "{name}"؟ القيم الحالية تبقى محفوظة.',
      'deactivate': 'إلغاء التفعيل',
      'fieldDeactivated': 'تم إلغاء تفعيل الحقل',
      'reactivateField': 'إعادة تفعيل الحقل',
      'reactivateFieldConfirm':
          'إعادة تفعيل "{name}"؟ سيظهر مرة أخرى في النماذج وشاشات التفاصيل.',
      'reactivate': 'إعادة التفعيل',
      'fieldActivated': 'تم تفعيل الحقل',
      'fieldActive': 'مفعّل',
      'fieldInactive': 'غير مفعّل',
      'selectOptionsRequired': 'أضف خياراً واحداً على الأقل لهذا النوع.',
      'manageCustomFields': 'إدارة المعلومات الجديده',
      'editEntityFields': 'تعديل المعلومات',
      'cfdt_text': 'نص قصير',
      'cfdt_longText': 'نص طويل',
      'cfdt_number': 'عدد صحيح',
      'cfdt_decimal': 'عدد عشري',
      'cfdt_boolean': 'نعم / لا',
      'cfdt_date': 'تاريخ',
      'cfdt_dateTime': 'تاريخ ووقت',
      'cfdt_json': 'بيانات منظمة',
      'cfdt_singleSelect': 'اختيار واحد',
      'cfdt_multiSelect': 'اختيار متعدد',
      'cfdt_time': 'وقت',
      'cfdt_phone': 'هاتف',
      'cfdt_email': 'بريد إلكتروني',
      'cfdt_url': 'رابط',
      'cfdt_dropdown': 'قائمة',
      'cfdt_memberReference': 'مخدوم',
      'cfdt_servantReference': 'خادم',
      'cfdt_entityReference': 'مرجع كيان',
      'cfdt_entityMultiReference': 'مراجع كيان متعددة',
      'customFeatures': 'الميزات',
      'noCustomFeaturesYet': 'لا توجد ميزات بعد.',
      'newCustomFeature': 'ميزة جديدة',
      'editCustomFeature': 'تعديل الميزة',
      'deleteCustomFeature': 'حذف الميزة',
      'deleteCustomFeatureForever':
          'هيتمسح الميزة والكيانات والسجلات كلها نهائي.',
      'customEntities': 'الكيانات',
      'noCustomEntitiesYet': 'لا توجد كيانات بعد.',
      'newCustomEntity': 'كيان جديد',
      'editCustomEntity': 'تعديل الكيان',
      'deleteCustomEntity': 'حذف الكيان',
      'deleteCustomEntityForever': 'هيتمسح الكيان والحقول والسجلات كلها نهائي.',
      'pluralDisplayNameLabel': 'الاسم الجمع',
      'pluralDisplayNameEnglish': 'الاسم الجمع بالإنجليزية',
      'pluralDisplayNameArabic': 'الاسم الجمع بالعربية',
      'fields': 'الحقول',
      'permissions': 'الصلاحيات',
      'openRecords': 'فتح السجلات',
      'uniqueField': 'فريد',
      'searchableField': 'قابل للبحث',
      'showOnList': 'يظهر في القائمة',
      'showOnForm': 'يظهر في النموذج',
      'showOnDetails': 'يظهر في التفاصيل',
      'targetEntity': 'الكيان المستهدف',
      'deleteCustomFieldForever': 'هيتمسح الحقل وقيمه نهائي.',
      'permissionRead': 'قراءة',
      'permissionCreate': 'إنشاء',
      'permissionUpdate': 'تعديل',
      'permissionDelete': 'حذف',
      'noRecordsYet': 'لا توجد سجلات بعد.',
      'recordsCount': '{count} سجل',
      'newRecord': 'سجل جديد',
      'editRecord': 'تعديل السجل',
      'deleteRecord': 'حذف السجل',
      'deleteRecordForever': 'هيتمسح السجل نهائي.',
      'manageFeature': 'إدارة الميزة',
      'changesSaved': 'تم حفظ التغييرات.',
      'entityFieldsNotConfigured':
          'يجب على المسؤول تحديد السمات التي تُخزَّن لهذا الكيان (المعلومات الجديده).',
      'configureEntityAttributesTitle': 'إعداد سمات {entity}',
      'customFieldsAdminDescription':
          'معلومات النظام من نموذج الخادم تظهر في الأعلى. المعلومات الجديده التي تنشئها تظهر أدناه. اضبط التسميات والظهور والترتيب والتحقق؛ المعلومات النشطة تظهر في الإنشاء والتعديل والتفاصيل.',
      'recommendedSyncKeysHint':
          'نصيحة: المفاتيح الداخلية مثل name أو ageOfMembers أو leaderServantId (للفصل) تحدّث أيضاً عناوين القوائم عند توليدها من الاسم المعروض.',
      // Auth
      'registrationSuccessfulPleaseSignIn':
          'تم التسجيل بنجاح. يرجى تسجيل الدخول.',
      'registrationPendingApproval':
          'تم إرسال طلب التسجيل. يجب أن يوافق المسؤول على حسابك قبل تسجيل الدخول.',
      // Common
      'yes': 'نعم',
      'no': 'لا',
      'unknownName': 'غير معروف',
      'notAvailable': '—',
      'timeFormatHint': 'س:د',
      'churchBrand': 'كنيستي',
      // Errors
      'genericErrorTryAgain': 'حدث خطأ. يرجى المحاولة مرة أخرى.',
      'invalidCredentialsPleaseTryAgain':
          'بيانات الدخول غير صحيحة. يرجى المحاولة مرة أخرى.',
      'sessionExpiredPleaseSignIn': 'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.',
      'networkErrorTryAgain': 'خطأ في الشبكة. تحقق من الاتصال وحاول مرة أخرى.',
      'somethingWentWrongTryAgain': 'حدث خطأ ما. يرجى المحاولة مرة أخرى.',
      'serverErrorTryLater': 'خطأ في الخادم. يرجى المحاولة لاحقاً.',
      // IDs / API
      'invalidMemberId': 'كود المخدوم غير صالح.',
      'invalidMemberIdDetail':
          'كود المخدوم غير صالح. افتح هذه الشاشة من القائمة بعد أن يعيد الخادم كودات صحيحة.',
      'memberIdMissingFromApi':
          'كود المخدوم مفقود من استجابة الخادم. يجب أن يتضمن كل مخدوم حقل كود.',
      'servantIdMissingFromApi':
          'كود الخادم مفقود من استجابة الخادم. يجب أن يتضمن كل خادم حقل id.',
      // Attendance
      'noAttendanceSessionsYet': 'لا توجد جلسات حضور بعد.',
      'sessionNumber': 'جلسة رقم {id}',
      'recordsCountLabel': '{count} سجلات',
      'attendanceHistoryWithClassroom': 'سجل الحضور • {classroom}',
      'meetingServantsMembersSummary':
          'الخدام: {servants} • الأعضاء: {members}',
      // Routing / screens
      'editMeeting': 'تعديل الاجتماع',
      'editChurch': 'تعديل الكنيسة',
      'classroomDetails': 'تفاصيل المجموعه',
      'customFieldValues': 'قيم المعلومات الجديده',
      'entityChurch': 'الكنيسة',
      // Custom fields extras
      'additionalFields': 'معلومات إضافية',
      'additionalFieldsSaved': 'تم حفظ المعلومات الإضافية',
      'saveAdditionalFields': 'حفظ المعلومات الإضافية',
      'entityAdditionalFieldsTitle': '{entity} — معلومات إضافية',
      'failedToLoadCustomFields': 'تعذر تحميل المعلومات الجديده:',
      'isoDateTimeHint': 'تاريخ ووقت بصيغة ISO',
      'jsonExampleHint': '{"key": "value"}',
      // Admin
      'rejectUserConfirm': 'سيتم رفض {name}.',
      // Validation templates
      'fieldIsRequired': '{name} مطلوب',
      'fieldFormatInvalid': '{name} لا يطابق الصيغة المطلوبة',
      'fieldMustBeWholeNumber': '{name} يجب أن يكون عدداً صحيحاً',
      'fieldMustBeNumber': '{name} يجب أن يكون رقماً',
      'fieldMustBeBoolean': '{name} يجب أن يكون صحيحاً أو خاطئاً',
      'fieldMustBeValidDate': '{name} يجب أن يكون تاريخاً صالحاً',
      'fieldMustBeValidDateTime': '{name} يجب أن يكون تاريخاً/وقتاً صالحاً',
      'fieldMustBeValidJson': '{name} يجب أن يكون JSON صالحاً',
      'selectValidOptionFor': 'اختر خياراً صالحاً لـ {name}',
      'fieldRequiresAtLeastOneOption': '{name} يتطلب خياراً واحداً على الأقل',
      'invalidSelectionFor': 'اختيار غير صالح لـ {name}',
      // Web landing
      'landingBrandSubtitle': 'My Church',
      'landingHeroHeadline': 'أدر كنيستك وتواصل مع مجتمعك.',
      'landingHeroSubtitle':
          'تساعد كنيستي مسؤولي الكنيسة ومسؤولي الاجتماع والخدام على تنظيم الاجتماعات والفصول والمخدومين والحضور والمعلومات المخصصة — مع تسجيل يعتمد على موافقة المسؤول.',
      'landingFeaturesTitle': 'ماذا يمكنك أن تفعل',
      'landingFeaturesSubtitle':
          'مصمم لسير عمل الكنيسة الفعلي المتاح بالفعل في كنيستي.',
      'landingFeatureChurchTitle': 'إدارة الكنيسة والاجتماعات',
      'landingFeatureChurchBody':
          'يدير مسؤول الكنيسة بيانات الكنيسة والاجتماعات. ينظّم مسؤول الاجتماع اجتماعه. تسهل المعرّفات العامة دعوة الأشخاص المناسبين.',
      'landingFeaturePeopleTitle': 'المخدومون والخدام',
      'landingFeaturePeopleBody':
          'أدِر المخدومين والخدام لكنيستك أو اجتماعك وفقًا لدورك وصلاحياتك.',
      'landingFeatureAttendanceTitle': 'الحضور',
      'landingFeatureAttendanceBody':
          'سجّل وراجع حضور الفصول والاجتماعات، بما في ذلك معايير الحضور الخاصة بكل اجتماع.',
      'landingFeatureClassroomsTitle': 'الفصول / المجموعات',
      'landingFeatureClassroomsBody':
          'نظّم الفصول (المجموعات)، عيّن الخدام، واحفظ المخدومين ضمن كل اجتماع.',
      'landingFeatureCustomFieldsTitle': 'الحقول المخصصة',
      'landingFeatureCustomFieldsBody':
          'يمكن للمسؤولين إضافة حقول مخصصة للمخدومين والخدام والفصول والاجتماعات والكنائس — مثل النص والأرقام والتواريخ والاختيارات — بجانب الحقول الأساسية.',
      'landingFeatureRolesTitle': 'صلاحيات حسب الدور',
      'landingFeatureRolesBody':
          'أدوار مسؤول الكنيسة ومسؤول الاجتماع والخادم تحدد ما يمكن لكل شخص رؤيته وإدارته.',
      'landingFeatureTenantTitle': 'بيئات كنائس منفصلة',
      'landingFeatureTenantBody':
          'لكل كنيسة بيئة منظمة خاصة بها. يصل المستخدمون فقط إلى المعلومات المصرّح لهم بها.',
      'landingFeatureNotificationsTitle': 'الإشعارات داخل التطبيق',
      'landingFeatureNotificationsBody':
          'استقبل إشعارات داخل التطبيق للبقاء على اطلاع بالتحديثات المهمة.',
      'landingRegistrationTitle': 'كيف يعمل التسجيل',
      'landingRegistrationSubtitle':
          'التسجيل تحت إشراف المسؤول. يسجّل المسؤول أولاً، يشارك الرمز، يراجع الطلبات، ثم يمنح الوصول.',
      'landingRegStep1': 'المسؤول',
      'landingRegStep2': 'تسجيل الكنيسة / الاجتماع',
      'landingRegStep3': 'الحصول على الرمز',
      'landingRegStep4': 'مشاركة الرمز',
      'landingRegStep5': 'تسجيل الخادم',
      'landingRegStep6': 'مراجعة المسؤول',
      'landingRegStep7': 'منح الوصول',
      'landingRegChurchPathTitle': 'للكنيسة',
      'landingRegChurchPathBody':
          'يسجّل مسؤول الكنيسة الكنيسة أولاً ويحصل على المعرّف العام للكنيسة. يشارك الرمز مع الخدام أو مسؤولي الاجتماعات. يسجّلون بالرمز، ثم يراجع مسؤول الكنيسة الطلبات ويوافق عليها قبل منح الوصول.',
      'landingRegMeetingPathTitle': 'للاجتماع',
      'landingRegMeetingPathBody':
          'يسجّل مسؤول الاجتماع (أو يُوافق عليه) ويستطيع مشاركة المعرّف العام للاجتماع. يسجّل الخدام باستخدام الرمز. يراجع مسؤول الاجتماع الطلبات ويوافق عليها ليصلوا إلى وظائف الاجتماع حسب دورهم.',
      'landingHowTitle': 'ابدأ في خمس خطوات',
      'landingHowSubtitle': 'من أول تسجيل إلى إدارة الكنيسة اليومية.',
      'landingHowStep1Title': 'التسجيل',
      'landingHowStep1Body':
          'اختر كنيسة موجودة أو أنشئ كنيسة جديدة كمسؤول كنيسة أو مسؤول اجتماع.',
      'landingHowStep2Title': 'الإعداد',
      'landingHowStep2Body':
          'أكمل بيانات الكنيسة أو الاجتماع واحصل على المعرّف العام.',
      'landingHowStep3Title': 'مشاركة الرمز',
      'landingHowStep3Body':
          'شارك معرّف الكنيسة أو الاجتماع مع من يجب أن ينضموا.',
      'landingHowStep4Title': 'الموافقة على الخدام',
      'landingHowStep4Body': 'راجع طلبات التسجيل ووافق عليها أو ارفضها.',
      'landingHowStep5Title': 'إدارة كنيستك',
      'landingHowStep5Body':
          'نظّم الفصول والمخدومين والخدام والحضور والحقول المخصصة.',
      'landingPlatformsTitle': 'الويب والجوال',
      'landingPlatformsSubtitle':
          'استخدم كنيستي حيث تعمل — من المتصفح أو تطبيق الجوال.',
      'landingPlatformWeb': 'الويب',
      'landingPlatformMobile': 'تطبيق الجوال',
      'landingPlatformsNote':
          'الويب والجوال يتصلان بنفس منصة كنيستي. صفحة التعريف هذه متاحة في تجربة الويب.',
      'landingContactTitle': 'لديك اقتراح؟',
      'landingContactSubtitle':
          'يسعدنا الاستماع إلى آرائكم واقتراحاتكم لتطوير وتحسين كنيستي.',
      'landingContactPhone': 'الهاتف',
      'landingContactEmail': 'البريد الإلكتروني',
      'landingContactHint':
          'اضغط على الهاتف أو البريد للتواصل معنا بشأن الأفكار والتحسينات.',
      'landingCtaTitle': 'هل أنت مستعد لتنظيم كنيستك؟',
      'landingCtaSubtitle': 'أنشئ حسابًا أو سجّل الدخول للمتابعة إلى كنيستي.',
      'landingFooterTagline':
          'إدارة الكنيسة للاجتماعات والفصول والمخدومين والحضور والمزيد.',
      'landingPrivacyPolicy': 'سياسة الخصوصية',
      'landingAccountDeletion': 'حذف الحساب',
      'landingBackToHome': 'العودة للرئيسية',
      'landingFooterCopyright': '© {year} كنيستي (My Church)',
      'approvals': 'الموافقات',
      'approvalsSubtitle':
          'راجع الأشخاص الذين ينتظرون الانضمام إلى هذه الكنيسة أو هذا الاجتماع.',
      'assignedMembersScopeHint':
          'أنت تعرض الأعضاء المعيَّنين لفصلك أو مجموعتك فقط — وليس كل أعضاء الاجتماع.',
      'allMembersScopeHint': 'أنت تعرض كل أعضاء هذا الاجتماع.',
      'noMembersYetTitle': 'لا يوجد أعضاء بعد',
      'noMembersYetBody':
          'لم تتم إضافة أعضاء هنا بعد. يمكنك إضافة عضو إذا كان لديك صلاحية.',
      'noMembersSearchTitle': 'لا توجد نتائج',
      'noMembersSearchBody': 'جرّب اسماً آخر أو امسح البحث.',
      'noMeetingsYetTitle': 'لا توجد اجتماعات بعد',
      'noMeetingsYetBody':
          'أنشئ أول اجتماع حتى يتمكن الخدام والأعضاء من الانتماء إليه.',
      'noServantsYetTitle': 'لا يوجد خدام بعد',
      'noServantsYetBody':
          'لا يوجد خدام هنا بعد. تظهر طلبات التسجيل الجديدة في الطلبات المعلقة.',
      'pendingRequests': 'الطلبات المعلقة',
      'pendingRequestsCount': '{count} أشخاص ينتظرون الموافقة.',
      'noPendingRequests': 'لا توجد طلبات معلقة.',
      'noPendingRequestsBody': 'ستظهر طلبات التسجيل الجديدة هنا.',
      'activeServants': 'النشطون',
      'searchServants': 'ابحث عن الخدام...',
      'requestedAccess': 'الوصول المطلوب',
      'approveRequestTitle': 'الموافقة على هذا الطلب؟',
      'approveRequestBody':
          'ستتم إضافة {name} كـ {role} وسيحصل على الصلاحيات المعرّفة لهذا الاجتماع.',
      'rejectRequestTitle': 'رفض هذا الطلب؟',
      'rejectRequestBody': 'لن يُمنح هذا الشخص وصولاً إلى هذا الاجتماع.',
      'requestApproved': 'تمت الموافقة على الطلب بنجاح.',
      'requestRejected': 'تم رفض الطلب.',
      'requestApproveFailed': 'تعذرت الموافقة على هذا الطلب. حاول مرة أخرى.',
      'requestAlreadyProcessed': 'تمت معالجة هذا الطلب مسبقاً.',
      'servantActive': 'نشط',
      'churchLanguages': 'اللغات',
      'churchLanguagesDescription':
          'اختر اللغات المتاحة للأشخاص الذين يستخدمون هذه الكنيسة.',
      'defaultLanguage': 'اللغة الافتراضية',
      'usersChoosePreferredLanguage':
          'يمكن للمستخدمين اختيار لغتهم المفضلة من اللغات التي تدعمها هذه الكنيسة.',
      'removeLanguageTitle': 'إزالة دعم {language}؟',
      'removeLanguageBody':
          'سيتم الاحتفاظ بالترجمات الحالية، لكن {language} لن تبقى متاحة كلغة للمستخدم.',
      'removeLanguageConfirm': 'إزالة {language}',
      'appLanguage': 'لغة التطبيق',
      'applicationLanguage': 'لغة التطبيق',
      'applicationLanguageDescription':
          'اختر اللغة المستخدمة في واجهة تطبيق كنيستي.',
      'customizationLanguage': 'لغة التخصيص',
      'customizationLanguageDescription':
          'اختر اللغة المستخدمة عند إنشاء الحقول والميزات المخصصة وإدارتها. هذا لا يغيّر لغة تطبيق كنيستي.',
      'customizationWorkingLanguageHint':
          'تظهر لغة التخصيص المحددة أولاً عند تعديل الأسماء.',
      'customizationLanguagesTitle': 'لغات التخصيص',
      'customizationLanguagesSetupIntro':
          'يمكن أن يكون للحقول والميزات المخصصة أسماء بالإنجليزية والعربية. أخبرنا باللغات المستخدمة في هذا الاجتماع/الكنيسة حتى نعرض لكل مستخدم الاسم المناسب.',
      'customizationLanguagesSetupPurpose':
          'يُستخدم هذا الإعداد لأسماء الحقول والميزات المخصصة. إذا كان اجتماعك يستخدم أكثر من لغة، يمكنك إدخال اسم بكل لغة مدعومة. سيرى المستخدم الاسم المطابق للغة التطبيق. هذا لا يغيّر لغة تطبيق كنيستي.',
      'customizationLanguagesYourLanguage': 'لغتك: {language}',
      'customizationLanguagesOtherQuestion':
          'هل يستخدم أحد في هذا الاجتماع/الكنيسة اللغة {language}؟',
      'customizationLanguagesPreviewTitle': 'اللغات:',
      'customizationLanguagesSummaryBody':
          'تُستخدم لأسماء الحقول والميزات المخصصة. يرى المستخدمون الاسم المطابق للغة التطبيق لديهم.',
      'customizationLanguagesAnswerRequired':
          'يرجى الإجابة عما إذا كانت اللغة الأخرى مستخدمة.',
      'customizationLanguagesSaveFailed':
          'تعذر حفظ لغات التخصيص. يرجى المحاولة مرة أخرى.',
      'customizationNamePerLanguageHint':
          'سيظهر كل اسم فقط للمستخدمين الذين يستخدمون تلك اللغة.',
      'continueLabel': 'متابعة',
      'editLabel': 'تعديل',
      'chooseYourLanguage': 'اختر لغتك',
      'chooseYourLanguageHint': 'اختر اللغة التي تريد استخدامها في كنيستي.',
      'arabicTranslationOptional': 'الترجمة العربية اختيارية.',
      'translationMissing': 'الترجمة غير مكتملة',
      'missingTranslationWarning':
          'لم تُضف ترجمة. قد يرى مستخدمو اللغة الأخرى الاسم الافتراضي.',
      'saveAnyway': 'حفظ على أي حال',
      'customization': 'التخصيص',
      'customizeYourChurch': 'خصّص كنيستك',
      'customizationIntro':
          'الحقول المخصصة تخزن معلومات إضافية. الميزات الاختيارية تضيف وحدات جاهزة مثل المخزن.',
      'customFieldsLanding': 'أضف معلومات إضافية خاصة بكنيستك أو اجتماعك.',
      'customFieldsExamples':
          'مثال: تاريخ الميلاد، المدرسة، العنوان، أو الخدمة.',
      'customFeaturesLanding':
          'خصّص اجتماعك بميزات إضافية تناسب طريقة عمل كنيستك.',
      'noCustomFeaturesYetBody':
          'تساعد الميزات المخصصة على إضافة معلومات أو خطوات عمل أو خيارات ليست ضمن الإعداد القياسي.',
      'optionalFeatures': 'الميزات الاختيارية',
      'optionalFeaturesLanding':
          'فعّل وحدات جاهزة لكنيستك أو اجتماعك. عند التفعيل تصبح متاحة للمستخدمين المصرّح لهم.',
      'noOptionalModulesYet': 'لا توجد ميزات اختيارية متاحة حالياً.',
      'stockModule': 'المخزن',
      'addStockItem': 'إضافة صنف',
      'editStockItem': 'تعديل الصنف',
      'deleteStockItem': 'حذف الصنف',
      'confirmDeleteStockItem': 'هل أنت متأكد من حذف "{name}" من المخزن؟',
      'noStockItemsYet': 'لا توجد أصناف في المخزن بعد. أضف أول صنف.',
      'stockAmount': 'الكمية',
      'stockDescription': 'الوصف',
      'stockDescriptionAr': 'الوصف (عربي)',
      'stockItemCreated': 'تم إنشاء صنف المخزن.',
      'stockItemUpdated': 'تم تحديث صنف المخزن.',
      'stockItemDeleted': 'تم حذف صنف المخزن.',
      'amountCannotBeNegative': 'لا يمكن أن تكون الكمية سالبة.',
      'stockInvalidAmount': 'أدخل كمية صحيحة.',
      'moduleNotEnabled': 'هذه الوحدة غير مفعّلة لمؤسستك.',
      'entityStockItem': 'صنف المخزن',
      'arabicTranslationMissing': 'الترجمة العربية غير موجودة',
      'englishTranslationMissing': 'الترجمة الإنجليزية غير موجودة',
      'fieldNameHelp':
          'اسم الحقل هو ما يراه الخدام والمسؤولون عند عرض العضو أو تعديله.',
      'showPassword': 'إظهار كلمة المرور',
      'hidePassword': 'إخفاء كلمة المرور',
      'loginFailedNoToken': 'لم يكتمل تسجيل الدخول. حاول مرة أخرى.',
      'close': 'إغلاق',
      'memberExcelConfirmUpdateTitle': 'تحديث الأعضاء الحاليين؟',
      'memberExcelConfirmUpdateBody':
          'سيتم استبدال بيانات الأعضاء الحاليين المطابقة للملف المستورد. لا يمكن التراجع من هنا.',
      'englishShort': 'EN',
      'arabicShort': 'ع',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
