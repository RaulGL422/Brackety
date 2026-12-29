// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get liveNow => 'Now';

  @override
  String get liveLegendDone => 'Disputed';

  @override
  String get liveLegendLive => 'Under way';

  @override
  String get liveLegendTodo => 'To dispute';

  @override
  String liveAgendaEnds(String time) {
    return 'Ends about $time';
  }

  @override
  String liveAgendaDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups disputed',
      one: '1 group disputed',
    );
    return '$_temp0';
  }

  @override
  String liveAgendaTimes(String from, String to) {
    return '$from to $to';
  }

  @override
  String get liveNotStarted =>
      'The event has not started yet. On its day you will see here what is left to start it.';

  @override
  String liveFinishedAt(String time) {
    return 'Finished at $time';
  }

  @override
  String liveStartedAt(String time) {
    return 'Under way since $time';
  }

  @override
  String get liveRecentTitle => 'Latest results';

  @override
  String get liveRecentEmpty => 'No match has finished yet.';

  @override
  String liveRecentMore(int count) {
    return 'See more ($count left)';
  }

  @override
  String matShort(int mat) {
    return 'Mat $mat';
  }

  @override
  String get liveRecentAllMats => 'All';

  @override
  String get liveResultDraw => 'Draw';

  @override
  String liveResultDisqualified(String name) {
    return '$name disqualified';
  }

  @override
  String get liveTagDisqualified => 'Disqualification';

  @override
  String get liveTagMatManager => 'Mat manager decided';

  @override
  String liveResultLength(String length) {
    return 'Lasted $length';
  }

  @override
  String get matsMoveGroups => 'Move groups between mats';

  @override
  String get matsInUse => 'In use';

  @override
  String get matsChange => 'Change';

  @override
  String matsChooseMatManager(int mat) {
    return 'Mat manager of mat $mat';
  }

  @override
  String matsGroupsProgress(int groups, String progress) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups',
      one: '1 group',
    );
    return '$_temp0, $progress matches';
  }

  @override
  String get importOpsHint =>
      'If a mat manager\'s phone or tablet lost the connection, it saves its actions to a file from the cloud icon. Upload it here as it is, without opening or editing it: it is signed by that device.';

  @override
  String get importOpsPick => 'Upload the device\'s file';

  @override
  String get importOpsUnsigned =>
      'The file has no signature: it comes from an older version. Update the device\'s app and save it again.';

  @override
  String get importOpsBadSignature =>
      'The file was changed after it was saved, or it is not a device\'s. Nothing was imported.';

  @override
  String get importOpsOtherMat =>
      'The file has matches of a mat that is not that mat manager\'s. Nothing was imported.';

  @override
  String get importOpsNotStaff =>
      'Whoever signed the file cannot score in this event. Nothing was imported.';

  @override
  String get importOpsOutOfTime =>
      'The file has actions from before the event started or later than now. Nothing was imported.';

  @override
  String get resultsByGroup => 'By group';

  @override
  String get resultsByCategory => 'By category';

  @override
  String get resultsGlobal => 'Overall';

  @override
  String get resultsSearch => 'Search by name';

  @override
  String get resultsExport => 'Export standings';

  @override
  String get resultsNoMatch => 'Nobody with that name.';

  @override
  String resultsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get resultsShowLess => 'Show fewer';

  @override
  String resultsShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String get settingsSectionDownloads => 'Downloads and copies';

  @override
  String get settingsSectionDownloadsHint =>
      'The event\'s files and a full copy';

  @override
  String get settingsGroupEvent => 'The event';

  @override
  String get settingsGroupCompetition => 'Sport';

  @override
  String get settingsGroupPeople => 'People';

  @override
  String get settingsGroupData => 'Data';

  @override
  String get settingsAboutEvent =>
      'Its name, when and where it is, and how it is played.';

  @override
  String get settingsAboutRulebook =>
      'The rulebooks and other documents of the event.';

  @override
  String get settingsAboutCategories =>
      'Who competes in each category and how.';

  @override
  String get settingsAboutTests =>
      'The event\'s tests. Tap one to see and change everything about it.';

  @override
  String get settingsAboutStaff =>
      'Who helps at the event and what each one can do.';

  @override
  String get settingsAboutOrganizations => 'The clubs that enter participants.';

  @override
  String get settingsAboutDownloads =>
      'The event\'s files, its full copy and who downloaded personal data.';

  @override
  String get downloadsWebOnly =>
      'Downloads are made from the web, on a computer.';

  @override
  String get downloadsFiles => 'Files';

  @override
  String get downloadsCustomHint => 'Choose columns, filters and order';

  @override
  String get downloadsCopies => 'Copies';

  @override
  String get downloadsFullHint => 'The whole event in a .zip file';

  @override
  String get downloadsImportResultsHint => 'The results of the hall\'s server';

  @override
  String syncExportUnsigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count actions were not saved: this device never opened its mat online',
      one: '1 action was not saved: this device never opened its mat online',
    );
    return '$_temp0';
  }

  @override
  String get draftGhostTeamPanelHint =>
      'Up to 3 wildcard teams: they fight but do not score. A team of another group always is.';

  @override
  String get teamJoinsAsWildcard => 'Tap to join as a wildcard team';

  @override
  String get ghostTeamPageTitle => 'Make a wildcard team';

  @override
  String get ghostTeamSearch => 'Search a participant';

  @override
  String get formGhostTeam => 'Make a wildcard team with loose participants';

  @override
  String get teamPickWildcards => 'Pick wildcards';

  @override
  String get matLaterTest => 'Later: this mat finishes the earlier test first';

  @override
  String matReservedElsewhere(int mat) {
    return 'Someone in this match is expected on mat $mat now';
  }

  @override
  String get matAfterIndividual => 'After your individual group';

  @override
  String matPlannedAt(String time) {
    return 'Expected around $time';
  }

  @override
  String get controlMenu => 'Change';

  @override
  String get permissionMoveGroups => 'Move groups between mats';

  @override
  String get permissionPersonalData => 'Download personal data';

  @override
  String get matGroupsTitle => 'Groups by mat';

  @override
  String matGroupsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count finished',
      one: '1 finished',
    );
    return '$_temp0';
  }

  @override
  String get matGroupsEmpty => 'No groups left to finish';

  @override
  String matGroupsMoveGroup(int number) {
    return 'Move group $number';
  }

  @override
  String get matGroupsInProgress => 'Fighting: it cannot move';

  @override
  String matGroupsProgress(int played, int matches) {
    return '$played of $matches fought';
  }

  @override
  String get matGroupsDisabled => 'Disabled';

  @override
  String matGroupsDropHere(int number) {
    return 'Drop here to move it to mat $number';
  }

  @override
  String matGroupsGroup(int number, String category) {
    return 'Group $number · $category';
  }

  @override
  String get matGroupsDragHint =>
      'Press and hold a group and drag it to another mat, or use “Move to…”.';

  @override
  String get controlDone => 'Done';

  @override
  String get controlError =>
      'The change could not be made. Reload and try again.';

  @override
  String get controlMatchInProgress =>
      'A match of this group is in progress: wait until it ends.';

  @override
  String get controlMatchNotPending =>
      'That match has started: it cannot change.';

  @override
  String get controlMatIsDisabled =>
      'That mat is disabled: enable it or pick another.';

  @override
  String get controlOrderChanged =>
      'The matches changed meanwhile: reload and order them again.';

  @override
  String get controlTeamSize => 'Teams must stay of 2 or 3.';

  @override
  String get controlGroupStarted =>
      'The group of those teams has started: its teams no longer change.';

  @override
  String get controlSameFighter =>
      'That person already fights in the other team\'s group (as a wildcard).';

  @override
  String get controlMatInReview =>
      'A match on this mat waits for review: resolve it first.';

  @override
  String get controlMatBusy =>
      'A match is in progress on this mat: wait for it to end.';

  @override
  String get controlDisableMat => 'Disable mat';

  @override
  String controlDisableMatTitle(int number) {
    return 'Disable mat $number?';
  }

  @override
  String get controlDisableMatBody =>
      'Choose the mat each group with pending matches goes to (Automatic: the one that ends first). Team matches go to the other mats. To use it again, \"Enable mat\" in Mats gives it back its mat manager.';

  @override
  String controlMatDisabled(int groups, int pool) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups moved',
      one: '1 group moved',
      zero: 'no group moved',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pool,
      locale: localeName,
      other: ', $pool team matches back to the pool',
      one: ', 1 team match back to the pool',
      zero: '',
    );
    return 'Mat disabled: $_temp0$_temp1.';
  }

  @override
  String get controlPickMat => 'To which mat?';

  @override
  String get controlEnableMat => 'Enable mat';

  @override
  String controlMatEnabled(int number) {
    return 'Mat $number back in use with its mat manager.';
  }

  @override
  String get controlMatNotDisabled => 'This mat is already in use.';

  @override
  String get controlMatManagerTaken =>
      'Its mat manager is no longer free: assign one in Settings.';

  @override
  String get matDisabled => 'Out of use';

  @override
  String matDisabledSince(String time) {
    return 'Out of use since $time';
  }

  @override
  String matDisabledMatManager(String name) {
    return 'Mat manager: $name';
  }

  @override
  String get controlNoOtherMat => 'No other mat is in use.';

  @override
  String controlMatOption(int number, String matManager, int pending) {
    String _temp0 = intl.Intl.pluralLogic(
      pending,
      locale: localeName,
      other: '$pending pending',
      one: '1 pending',
      zero: 'nothing pending',
    );
    return 'Mat $number · $matManager · $_temp0';
  }

  @override
  String get controlMoveMatch => 'Move this match to another mat';

  @override
  String get controlWaiveRest => 'Let it start without waiting for the rest';

  @override
  String get controlWaiveRestTitle => 'Start without the least rest?';

  @override
  String controlWaiveRestBody(String red, String blue) {
    return '$red against $blue may start although someone has not rested. Who allowed it is recorded.';
  }

  @override
  String get controlConfirm => 'Yes, allow';

  @override
  String get controlMoveGroup => 'Move the group to another mat';

  @override
  String get controlReorder => 'Change the order of the matches';

  @override
  String get controlReorderHint =>
      'Drag to order the pending matches. The played ones do not change.';

  @override
  String get controlMoveMember => 'Move a participant to another team';

  @override
  String get controlMoveMemberWho => 'Who changes?';

  @override
  String get controlMoveMemberTo => 'To which team?';

  @override
  String get settingsMatNeedsMatManager =>
      'That mat has matches to play: it cannot be left without a mat manager. Assign another mat manager or wait until they finish.';

  @override
  String get refusalResting =>
      'Not yet: someone in this match has not had the least rest since their last match. Wait until the board unlocks it.';

  @override
  String cornerFightingNow(int mat) {
    return 'Fighting on mat $mat';
  }

  @override
  String cornerFighting(int mat, String time) {
    return 'Fighting on mat $mat · free around $time';
  }

  @override
  String cornerResting(String time) {
    return 'Resting until $time';
  }

  @override
  String cornerPending(int count, String mats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more matches',
      one: 'One more match',
    );
    return '$_temp0 on mat $mats';
  }

  @override
  String cornerPendingHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more matches',
      one: 'One more match',
    );
    return '$_temp0';
  }

  @override
  String get rulebookTitle => 'Rulebook and documents';

  @override
  String get rulebookTitleEvent => 'Rulebook and documents';

  @override
  String get rulebookHint =>
      'The PDF with the general rulebook. Mat managers open it from «Documents» on their mat, also on the sports hall laptop (it travels in the event package).';

  @override
  String get rulebookGeneralNone => 'There is no general rulebook yet.';

  @override
  String get rulebookPerTest => 'Rulebook of each test';

  @override
  String get rulebookPerTestHint =>
      'Each test\'s own rules. Whoever runs it opens them from there during the event.';

  @override
  String get rulebookNone => 'No rulebook';

  @override
  String get rulebookUpload => 'Upload PDF';

  @override
  String get rulebookReplace => 'Replace PDF';

  @override
  String get rulebookOpen => 'Open rulebook';

  @override
  String get rulebookRemove => 'Remove';

  @override
  String get rulebookChange => 'Change';

  @override
  String get rulebookUploaded => 'Rulebook uploaded';

  @override
  String get rulebookUploadError =>
      'Could not upload: it must be a PDF of up to 10 MB.';

  @override
  String get rulebookUploadFailed =>
      'Could not upload the rulebook. Check the connection and try again.';

  @override
  String get fileUploadWebOnly =>
      'Uploading files only works on the web for now.';

  @override
  String get rulebookRemoveError => 'Could not remove the rulebook.';

  @override
  String get rulebookOpenError =>
      'Could not open the rulebook. Check the connection.';

  @override
  String get appTitle => 'Brackety';

  @override
  String get navConnection => 'Connection';

  @override
  String get connectionSupportHint =>
      'Server, its version and its day. Support only.';

  @override
  String get loading => 'Loading…';

  @override
  String get noServer => 'Cannot reach the server.';

  @override
  String get unexpectedError => 'Something went wrong. Try again.';

  @override
  String tooManyRequests(int seconds) {
    return 'Too many requests. Wait $seconds s and try again.';
  }

  @override
  String get tooManyRequestsWait =>
      'Too many requests. Wait a moment and try again.';

  @override
  String get continueAction => 'Continue';

  @override
  String get fieldRequired => 'Required.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailInvalid => 'Enter a valid email.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'At least 10 characters.';

  @override
  String get passwordTooShort => 'The password needs at least 10 characters.';

  @override
  String get passwordTooLong => 'The password can have at most 128 characters.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get goToLogin => 'Go to sign in';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginInvalid => 'Wrong email or password.';

  @override
  String loginLocked(String lockId) {
    return 'Account locked for 15 minutes after too many failed attempts. If you need help, quote the code $lockId.';
  }

  @override
  String get loginForgot => 'Forgot your password?';

  @override
  String get loginNoAccount => 'No account yet?';

  @override
  String get loginPasswordChanged =>
      'Password changed. You can sign in with the new one.';

  @override
  String get loginDemoAccounts => 'Test accounts (development only)';

  @override
  String get restoreTitle => 'Account pending deletion';

  @override
  String restoreBody(String date) {
    return 'Your account will be deleted on $date. Do you want to restore it?';
  }

  @override
  String get restoreConfirm => 'Restore account';

  @override
  String get restoreExpired =>
      'Too much time has passed. Sign in again to restore the account.';

  @override
  String get registerTitle => 'Create an account';

  @override
  String get registerSubmit => 'Create the account';

  @override
  String get registerBirthDate => 'Date of birth';

  @override
  String get registerUnderage =>
      'Children under 14 cannot create their own account. A parent or guardian adds them from their own account by adding a minor profile (coming soon).';

  @override
  String get registerProfile => 'Account type';

  @override
  String get registerProfileRequired => 'Choose the account type.';

  @override
  String get profileClub => 'Club';

  @override
  String get profileClubHint => 'Organises events and registers its athletes.';

  @override
  String get profileExternalEntity => 'External entity';

  @override
  String get profileExternalEntityHint =>
      'Federation, city council or another body that organises events.';

  @override
  String get profileHelper => 'Helper';

  @override
  String get profileHelperHint =>
      'Helps at events: groups, table or running a mat.';

  @override
  String get profileExternal => 'External';

  @override
  String get profileExternalHint =>
      'Follows events and results without belonging to a club.';

  @override
  String get profileStudent => 'Student';

  @override
  String get profileStudentHint => 'Athlete who competes with their club.';

  @override
  String registerAccept(String terms, String privacy) {
    return 'I accept the $terms and the $privacy.';
  }

  @override
  String get registerAcceptRequired =>
      'You must accept them to create the account.';

  @override
  String get registerOrganizationName => 'Organization name';

  @override
  String get registerOrganizationNameLength => 'Between 2 and 200 characters.';

  @override
  String get registerTaxId => 'CIF (Spanish tax ID)';

  @override
  String get registerTaxIdHelper => 'We check it before it can publish events.';

  @override
  String get registerTaxIdInvalid => 'Invalid CIF.';

  @override
  String get registerRepresentative =>
      'I am of legal age and represent this organization.';

  @override
  String get registerRepresentativeRequired =>
      'You must confirm it to register the organization.';

  @override
  String get checkEmailTitle => 'Check your email';

  @override
  String get checkEmailBody =>
      'We have sent you an email. Open its link to verify the account; it expires in 24 hours.';

  @override
  String get resendEmail => 'Resend the email';

  @override
  String get resendSent => 'Email sent.';

  @override
  String get verifyBanner => 'Verify your email: some actions need it.';

  @override
  String get verifyTitle => 'Verify email';

  @override
  String get verifySuccess => 'Email verified. Thank you!';

  @override
  String get linkInvalid => 'The link is invalid or has expired.';

  @override
  String get forgotTitle => 'Forgot your password?';

  @override
  String get forgotIntro =>
      'Enter your account\'s email and we will send you a link to choose another.';

  @override
  String get forgotSubmit => 'Send the link';

  @override
  String get resetTitle => 'Choose another password';

  @override
  String get resetNewPassword => 'New password';

  @override
  String get resetConfirmPassword => 'Repeat it';

  @override
  String get resetMismatch => 'The passwords do not match.';

  @override
  String get resetSubmit => 'Save the password';

  @override
  String get resetRequestNew => 'Request another link';

  @override
  String get registerSubtitle =>
      'Brackety is free. What we ask depends on how you will use it.';

  @override
  String get registerHaveAccountQuestion => 'Already have an account?';

  @override
  String get registerProfileHint => 'Choose one';

  @override
  String get registerSectionClub => 'Your club';

  @override
  String get registerSectionOrganization => 'Your organization';

  @override
  String get registerSectionYou => 'About you';

  @override
  String get registerSectionAccount => 'Your account';

  @override
  String get registerClubName => 'Club name';

  @override
  String get registerRepresentativeClub =>
      'I am of legal age and represent this club.';

  @override
  String registerFormErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things left to check. We took you to the first.',
      one: 'One thing left to check. We took you to it.',
    );
    return '$_temp0';
  }

  @override
  String get registerAcceptTick => 'Tick the box to create the account.';

  @override
  String get emailMissingDomain =>
      'The end of the email is missing, like “.com”.';

  @override
  String passwordRuleLength(int min) {
    return 'At least $min characters';
  }

  @override
  String passwordRuleProgress(int min, int count) {
    return 'At least $min characters ($count so far)';
  }

  @override
  String get passwordRuleMatch => 'They match';

  @override
  String checkEmailSentTo(String email) {
    return 'We have sent a link to $email. Open it to activate the account: it expires in 24 hours.';
  }

  @override
  String get checkEmailSpam =>
      'If you can\'t see it, check spam or promotions.';

  @override
  String get checkEmailThenSignIn =>
      'Then sign in with your email and password.';

  @override
  String get forgotQrHint =>
      'Do you sign in with the username the club gave you? Ask the club for a new QR.';

  @override
  String get forgotRemembered => 'Remember it now?';

  @override
  String forgotSentTo(String email) {
    return 'If there is an account with $email, it now has an email with the link. It expires in 1 hour.';
  }

  @override
  String get forgotCloseHint =>
      'You can close this screen: the link brings you back.';

  @override
  String get forgotBackToLogin => 'Back to sign in';

  @override
  String get forgotOtherEmail => 'Try another email';

  @override
  String get resetSubtitle =>
      'Saving it ends every session opened with the old password; then you sign in with the new one.';

  @override
  String get resetLinkExpiredTitle => 'This link no longer works';

  @override
  String get resetLinkExpired =>
      'Links to change the password expire in 1 hour and work only once.';

  @override
  String get resetLinkExpiredNext =>
      'Request another and open it from the latest email you get.';

  @override
  String qrAccessOpenSession(String email) {
    return 'This device already has a session open as $email.';
  }

  @override
  String get qrAccessOpenSessionUnnamed =>
      'This device already has a session open.';

  @override
  String get qrAccessIfYouEnter => 'If you sign in with the QR:';

  @override
  String get qrAccessEndsSession => 'That session ends on this device.';

  @override
  String get qrAccessOnlyEvent =>
      'You only get into the club\'s event, and only while the phase lasts.';

  @override
  String get qrAccessKeepSession => 'Keep my account';

  @override
  String get logout => 'Sign out';

  @override
  String get eventsTitle => 'My events';

  @override
  String get homeLive => 'On now';

  @override
  String get homeUpcoming => 'Coming up';

  @override
  String get homeFinished => 'Finished';

  @override
  String homeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String get homeLiveToday => 'On now';

  @override
  String homePhase(int number) {
    return 'Phase $number';
  }

  @override
  String homePhaseOf(int number, int total) {
    return 'Phase $number of $total';
  }

  @override
  String get homePhaseDone => 'Finished';

  @override
  String get homePhaseLive => 'On now';

  @override
  String get homePhaseRail =>
      'League phases: swipe for more and tap one to open it';

  @override
  String homeOpenPhase(int number) {
    return 'Open phase $number';
  }

  @override
  String get homeOpenEvent => 'Open the event';

  @override
  String homePreparePhase(int number) {
    return 'Prepare phase $number';
  }

  @override
  String get homePrepareEvent => 'Prepare the event';

  @override
  String get homeSeeLeague => 'See the league and its phases';

  @override
  String get homeEnterEvent => 'Enter the event';

  @override
  String homeOpenMyMat(int number) {
    return 'Open my mat $number';
  }

  @override
  String get eventSections => 'Event sections';

  @override
  String get eventTabMatches => 'Matches';

  @override
  String get eventTabStandings => 'Standings';

  @override
  String get eventTabRulebook => 'Rulebook';

  @override
  String get eventTabMore => 'More';

  @override
  String get standingsOffline => 'Offline: the standings need the network.';

  @override
  String get standingsDraft => 'Provisional';

  @override
  String get standingsDone => 'Finished';

  @override
  String get homeMat => 'Mat';

  @override
  String get homeRoleClub => 'You organize it';

  @override
  String get homeRoleMatManager => 'Mat manager';

  @override
  String homeRoleMatManagerMat(int number) {
    return 'Mat manager of mat $number';
  }

  @override
  String get homeRoleHelper => 'Helper';

  @override
  String get homeTasks => 'Your tasks';

  @override
  String homeTasksMore(int count) {
    return 'and $count more';
  }

  @override
  String get homeTask => 'Task';

  @override
  String get homeTaskPending => 'Not decided yet';

  @override
  String homeClubNote(String date) {
    return 'It starts on $date. Until then you can prepare entries, groups and mats.';
  }

  @override
  String get homeClubNoteToday =>
      'It is today. Start it from its panel when you are ready; until then you can prepare entries, groups and mats.';

  @override
  String homeMatNote(String date) {
    return 'Your mat opens on $date, once the club starts.';
  }

  @override
  String homeSeeAllFinished(int count) {
    return 'See all $count finished';
  }

  @override
  String get homeSeeFewerFinished => 'See fewer';

  @override
  String homeLeaguePhases(int count) {
    return 'League of $count phases';
  }

  @override
  String get homeEmptyTitle => 'No events yet';

  @override
  String get homeEmptyOrganizer =>
      'Leagues and competitions you organize, help at or run a mat in will appear here.';

  @override
  String get homeEmptyHelper =>
      'When a club adds you to a league or a competition, it will appear here with what you can do there.';

  @override
  String get homeCreateFirst => 'Create your first event';

  @override
  String get homeChooseTask => 'What do you want to open?';

  @override
  String get newEventButton => 'New event';

  @override
  String get newEventTitle => 'New event';

  @override
  String get newEventHint =>
      'Categories, entries and mat managers are added afterwards from its panel.';

  @override
  String get newEventName => 'Event name';

  @override
  String get newEventMats => 'Mats';

  @override
  String newEventMatsInvalid(int max) {
    return 'From 1 to $max';
  }

  @override
  String get newEventCreate => 'Create tournament';

  @override
  String get newEventDone => 'Event created';

  @override
  String get newEventCreateLeague => 'Create league';

  @override
  String get newEventTournament => 'Tournament';

  @override
  String get newEventLeague => 'League';

  @override
  String get newEventTournamentHint => 'A single day.';

  @override
  String get newEventLeagueHint =>
      'Several matchdays that add up; this is the first.';

  @override
  String get optionTeamCategoriesInUse =>
      'Cannot turn it off: there are team categories. Make them individual or delete them first.';

  @override
  String get startReady => 'All set to start';

  @override
  String get startReview => 'Before starting, check';

  @override
  String get startBlocked => 'It cannot start';

  @override
  String get startFootReady =>
      'Until it starts, no groups are made and nobody runs a mat.';

  @override
  String get startFootWarnings => 'You can start anyway.';

  @override
  String get startFootBlocked => 'Tell whoever runs the server.';

  @override
  String get checkDone => 'Done.';

  @override
  String get checkWarning => 'Warning.';

  @override
  String get checkNote => 'Note.';

  @override
  String get checkBlocked => 'Blocked.';

  @override
  String get checkNoPrivacy => 'The server has no privacy contact.';

  @override
  String get checkNoEntries =>
      'Nobody entered yet: entries can be made on the day.';

  @override
  String checkEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String checkEntriesInCategories(int count, int categories) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0 in $categories categories';
  }

  @override
  String checkOutside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries outside the categories: will not join any group',
      one: '1 entry outside the categories: will not join any group',
    );
    return '$_temp0';
  }

  @override
  String checkNoHeight(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count without height: cannot join a group',
      one: '1 without height: cannot join a group',
    );
    return '$_temp0';
  }

  @override
  String checkNoWeight(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count without weight: cannot join a group',
      one: '1 without weight: cannot join a group',
    );
    return '$_temp0';
  }

  @override
  String checkRules(String length, int points) {
    return 'Matches of $length, to $points points';
  }

  @override
  String checkRulesNoLimit(String length) {
    return 'Matches of $length, no points limit';
  }

  @override
  String checkRulesWithTeams(String rules, String length) {
    return '$rules; teams of $length';
  }

  @override
  String get checkTests => 'Each category with its tests';

  @override
  String checkWithoutTests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count categories without tests: will fight on the event\'s rules',
      one: '1 category without tests: will fight on the event\'s rules',
    );
    return '$_temp0';
  }

  @override
  String checkMats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mats with a mat manager',
      one: '1 mat with a mat manager',
    );
    return '$_temp0';
  }

  @override
  String get checkNoMatManagers =>
      'No mat has a mat manager: groups cannot be handed out';

  @override
  String checkMatsWithoutMatManager(int count, String mats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mats $mats without a mat manager: will get no groups',
      one: 'Mat $mats without a mat manager: will get no groups',
    );
    return '$_temp0';
  }

  @override
  String get checkGroupsYou => 'Nobody else can make groups: you make them.';

  @override
  String get homeWaitsForStart => 'Opens when the club starts it';

  @override
  String get roleClub => 'Club';

  @override
  String get roleGrouper => 'Helper';

  @override
  String get roleMatManager => 'Mat manager';

  @override
  String get eventMakeGroups => 'Make groups';

  @override
  String eventMyMat(int number) {
    return 'Mat $number';
  }

  @override
  String get eventClubPanel => 'Club panel';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesEmpty => 'No registrations yet.';

  @override
  String categoryCounts(int participants, int grouped) {
    return '$participants registered · $grouped in groups';
  }

  @override
  String get sortByName => 'Name';

  @override
  String get sortByHeight => 'Height';

  @override
  String participantDetails(int age, String height) {
    return '$age years · $height';
  }

  @override
  String heightCm(int cm) {
    return '$cm cm';
  }

  @override
  String get heightUnknown => 'no height';

  @override
  String participantGrouped(int group, String mat) {
    return 'Group $group · $mat';
  }

  @override
  String draftGroup(int number) {
    return 'Group $number';
  }

  @override
  String get draftGhost => 'Wildcard';

  @override
  String get draftGhostHint =>
      'Up to 3 wildcards: they fight but do not score. Anyone already in a group and the 4th pick always are.';

  @override
  String get draftAddAs => 'Add as';

  @override
  String get draftAddAsReal => 'Normal';

  @override
  String get draftAddAsGhost => 'Wildcard';

  @override
  String createGroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create groups',
      one: 'Create group',
    );
    return '$_temp0';
  }

  @override
  String get groupsConflict =>
      'A participant is already in another group. The list has been refreshed.';

  @override
  String get groupsError => 'The group could not be created.';

  @override
  String get ok => 'OK';

  @override
  String get ghostBadge => 'Wildcard';

  @override
  String matTitle(int number) {
    return 'Mat $number';
  }

  @override
  String get matPool => 'Free mats';

  @override
  String queuedOffline(String what) {
    return 'Offline: $what will be sent when the network is back. Meanwhile its participants show as pending.';
  }

  @override
  String queuedSent(String what) {
    return 'Sent: $what';
  }

  @override
  String queuedRefused(String what) {
    return '$what could not be created: someone was already in another group or team. Check the list.';
  }

  @override
  String get queuedPending => 'Waiting to be sent (offline)';

  @override
  String queuedGroupLabel(String names) {
    return 'the group of $names';
  }

  @override
  String queuedTeamLabel(String names) {
    return 'the team of $names';
  }

  @override
  String get matEmpty => 'No groups on this mat yet.';

  @override
  String matGroupHeader(int number, String category) {
    return 'Group $number · $category';
  }

  @override
  String get matRecommended => 'Recommended match';

  @override
  String get matInProgress => 'In progress';

  @override
  String matAfterTest(String test) {
    return 'When $test is over';
  }

  @override
  String matAroundTime(String time) {
    return 'Around $time';
  }

  @override
  String get matNothingToPlay => 'Nothing to play';

  @override
  String get matNothingToPlayBody =>
      'Every match on this mat has been fought. If another group comes, it will show here.';

  @override
  String matTestNumber(int number, int tests) {
    return 'Test $number of $tests';
  }

  @override
  String get matToPlayTitle => 'To be fought';

  @override
  String get matInReviewShort => 'In review';

  @override
  String get matNoticeShort => 'Note';

  @override
  String get standingsColPlace => 'Place';

  @override
  String get standingsColName => 'Name';

  @override
  String get standingsColWins => 'W';

  @override
  String get standingsColWinsFull => 'Wins';

  @override
  String get standingsColPoints => 'Pts';

  @override
  String get standingsColPointsFull => 'Points';

  @override
  String get standingsColWarnings => 'Warn';

  @override
  String get standingsColWarningsFull => 'Warnings';

  @override
  String matToPlay(int count) {
    return '$count to play';
  }

  @override
  String get matOpenScoreboard => 'Open the scoreboard';

  @override
  String get matBackToScoreboard => 'Back to the scoreboard';

  @override
  String get matGroups => 'Groups on this mat';

  @override
  String get matFinished => 'Fought';

  @override
  String get matWaiting => 'A fighter is in a match right now';

  @override
  String matResting(String time) {
    return 'Resting until $time';
  }

  @override
  String matProposedElsewhere(int number) {
    return 'Proposed to mat $number';
  }

  @override
  String get matPoolOffline => 'Offline: another mat may be running it';

  @override
  String get matTeamPoolNotice =>
      'No individual groups pending: this mat takes team matches from the shared pool, spread over the free mats. The most rested go first.';

  @override
  String get matNoneAvailable => 'No match can start right now.';

  @override
  String get versus => 'vs';

  @override
  String scoreboardTitle(String mat, int group) {
    return '$mat, group $group';
  }

  @override
  String get cornerRed => 'Red';

  @override
  String get cornerBlue => 'Blue';

  @override
  String get clockStart => 'Start';

  @override
  String get clockStop => 'Stop';

  @override
  String get clockResume => 'Resume';

  @override
  String get finishMatch => 'Finish match';

  @override
  String get matchFinished => 'Match finished';

  @override
  String get backToMat => 'Back to the mat';

  @override
  String get undo => 'Undo';

  @override
  String get timeline => 'Timeline';

  @override
  String get addPoint => '+1';

  @override
  String addPointsFor(int points, String corner, String labels) {
    return '+$points $corner: $labels';
  }

  @override
  String removePointsFor(int points, String corner) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Take $points points from $corner',
      one: 'Take 1 point from $corner',
    );
    return '$_temp0';
  }

  @override
  String finishFor(String finish, String corner) {
    return '$finish: $corner';
  }

  @override
  String get extraTimeWon => 'Won the extra time';

  @override
  String extraTimeWonBy(String corner) {
    return '$corner won the extra time';
  }

  @override
  String winConfirmTitle(String what) {
    return '$what?';
  }

  @override
  String winConfirmBody(String corner) {
    return '$corner wins and the match ends. It can be undone.';
  }

  @override
  String get winConfirm => 'Give the win';

  @override
  String addPointFor(String corner) {
    return '+1 $corner';
  }

  @override
  String sanctionsFor(String corner) {
    return 'Warnings: $corner';
  }

  @override
  String warningsCount(int count) {
    return 'Warnings: $count';
  }

  @override
  String oneHandCount(int count) {
    return 'One hand: $count';
  }

  @override
  String get disqualified => 'Disqualified';

  @override
  String get actionWarning => 'Warning';

  @override
  String get actionOneHand => 'Warning for hitting with one hand';

  @override
  String get actionDisqualify => 'Disqualification';

  @override
  String reasonTitle(String action, String fighter) {
    return '$action: $fighter';
  }

  @override
  String get reasonLabel => 'Reason';

  @override
  String get reasonConfirm =>
      'Write the reason. It stays in the match history.';

  @override
  String get confirm => 'Confirm';

  @override
  String get endPoints => 'Ended on points';

  @override
  String get endTime => 'Time is up';

  @override
  String get endDisqualification => 'Ended by disqualification';

  @override
  String get endSuperiority => 'Ended by superiority';

  @override
  String get endWarnings => 'Ended by warnings';

  @override
  String get endSubmission => 'Ended by submission';

  @override
  String get endExtraTime => 'Ended in extra time';

  @override
  String get endMatManager => 'Mat manager\'s decision';

  @override
  String actionRefused(String detail) {
    return 'Could not record it. $detail';
  }

  @override
  String get tlStart => 'Clock started';

  @override
  String get tlStop => 'Stop';

  @override
  String tlPoints(int points) {
    return '$points points';
  }

  @override
  String tlPointsRemoved(int points) {
    return '$points points taken back';
  }

  @override
  String get tlPoint => 'Point';

  @override
  String get tlUndo => 'Undo';

  @override
  String get tlFinish => 'Match finished';

  @override
  String get tlAutomatic => 'automatic';

  @override
  String get tlOvertime => 'after time';

  @override
  String get tlUndone => 'undone';

  @override
  String get tlRivalPoint => 'point to the rival';

  @override
  String whatPointRemoved(int points, String corner) {
    return '−$points $corner';
  }

  @override
  String whatClockAdjust(String delta) {
    return '$delta s on the clock';
  }

  @override
  String clockAdjustBy(String delta) {
    return '$delta s';
  }

  @override
  String clockAdjustTooltip(String delta) {
    return 'Adjust the clock $delta s';
  }

  @override
  String get clockAdjustHint => 'Adjust the clock (stopped)';

  @override
  String get tlPointRemoved => 'Point taken back';

  @override
  String get tlClockAdjust => 'Clock adjusted';

  @override
  String get tlNextUndo => 'what Undo takes back next';

  @override
  String undoDetail(String what, String clock) {
    return 'Undo $what · $clock';
  }

  @override
  String get recentActions => 'Last actions';

  @override
  String get refusalNoPoints => 'There are no points to take back.';

  @override
  String get refusalClockRunning => 'Stop the clock before adjusting it.';

  @override
  String get refusalClockLimit => 'The clock cannot go further.';

  @override
  String get refusalNotInThisSport =>
      'This action does not exist in this sport.';

  @override
  String get refusalInvalidValue => 'No action of this sport is worth that.';

  @override
  String get refusalNoExtraTime =>
      'Extra time is only for a tie at the end that no tiebreaker settles.';

  @override
  String get refusalExtraTimePending =>
      'Tied after every tiebreaker: extra time first.';

  @override
  String get refusalReasonNeeded => 'Choose which action it was.';

  @override
  String get refusalLocked => 'This action cannot be scored again yet.';

  @override
  String get refusalMissingRequired => 'Score the actions it requires first.';

  @override
  String get refusalNoMatManagerDecision =>
      'The mat manager only decides a tie at the end of the time.';

  @override
  String get refusalMatManagerPending =>
      'Tied after every tiebreaker: the mat manager decides first.';

  @override
  String get settingsMatchRules => 'Matches';

  @override
  String get settingsMatchLength => 'Individual: match length (min:s)';

  @override
  String get settingsTeamMatchLength => 'Teams: match length (min:s)';

  @override
  String get settingsTeamPointsLimit => 'Teams: points that end the match';

  @override
  String get settingsTeamPointsLimitHint =>
      'Empty = no limit: the time ends it. A disqualification gives the rival 15 points, or theirs if higher.';

  @override
  String get settingsMinRest => 'Least rest between matches (seconds)';

  @override
  String get settingsMinRestHint =>
      'Nobody starts a match without this rest since their last one, on any mat. Until then the match waits.';

  @override
  String get settingsMinRestInvalid => 'Between 0 and 600 seconds.';

  @override
  String get settingsMatchLengthHint =>
      'From 0:30 to 20:00. It does not change while a match is in progress.';

  @override
  String get settingsMatchLengthInvalid =>
      'Type minutes and seconds between 0:30 and 20:00, for example 3:00.';

  @override
  String get settingsPointsLimit => 'Individual: points that end the match';

  @override
  String get settingsPointsLimitHint =>
      'The match ends when one fighter reaches them. Empty = no limit: the time ends it. A disqualification gives them to the rival. It does not change once a match has started.';

  @override
  String get settingsMatchRulesConflict =>
      'It cannot change now: a match is in progress or has started.';

  @override
  String get settingsPointsLimitInvalid =>
      'Between 0 and 99 (empty = no limit).';

  @override
  String get settingsSuperiorityGap => 'Points difference that ends the match';

  @override
  String get settingsSuperiorityGapHint =>
      'Whoever gets this lead wins (grappling: 15). Empty = it never ends on difference. It does not change once a match has started.';

  @override
  String get settingsSuperiorityGapInvalid =>
      'Between 0 and 100 (empty = it never ends on difference).';

  @override
  String get matWaitingTitle => 'Waiting';

  @override
  String get matStartRecommended => 'Start this match';

  @override
  String get matRecommendedWhy =>
      'Its fighters have rested the longest and none has just fought.';

  @override
  String get matAfterCurrent => 'When the match in progress ends.';

  @override
  String get undoGroup => 'Undo group';

  @override
  String undoGroupNumber(int number) {
    return 'Undo Group $number';
  }

  @override
  String undoGroupConfirm(int number) {
    return 'Group $number and its matches are undone. Its participants go back to the list to be grouped again.';
  }

  @override
  String undoGroupDone(int number) {
    return 'Group $number undone';
  }

  @override
  String get undoGroupStarted =>
      'A match of this group has already started: only the administrator can undo it.';

  @override
  String get undoGroupError => 'The group could not be undone.';

  @override
  String get clubStandings => 'Scores';

  @override
  String get clubMats => 'Mats';

  @override
  String get clubParticipants => 'Entries';

  @override
  String get clubSettings => 'Settings';

  @override
  String get allCategories => 'All categories';

  @override
  String get noCategory => 'No category';

  @override
  String get sortByPoints => 'Points';

  @override
  String get standingsEmpty => 'No scores yet.';

  @override
  String standingsClassification(int points) {
    return '$points class. pts';
  }

  @override
  String standingsWinsDetail(int wins, int points, int matches) {
    return 'Wins $wins · Technical points $points ($matches)';
  }

  @override
  String standingsMatchesDetail(int points, int matches) {
    return 'Matches $points ($matches)';
  }

  @override
  String standingsTotal(int total) {
    return '$total pts';
  }

  @override
  String standingsDetail(int attendance, int points, int matches) {
    return 'Attendance $attendance · Matches $points ($matches)';
  }

  @override
  String get matsEmpty => 'No mats.';

  @override
  String matSummary(int groups, int pending) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups',
      one: '1 group',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pending,
      locale: localeName,
      other: '$pending pending matches',
      one: '1 pending match',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get matNoMatManager => 'No mat manager';

  @override
  String matEstimatedEnd(String time) {
    return 'Estimated end $time';
  }

  @override
  String get matFighting => 'Match in progress';

  @override
  String get matIdle => 'Idle';

  @override
  String get participantAdd => 'Add student';

  @override
  String get participantEdit => 'Edit student';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get birthDate => 'Date of birth';

  @override
  String get heightOptional => 'Height in cm (optional)';

  @override
  String get heightInvalid => 'Between 50 and 250 cm';

  @override
  String get sexLabel => 'Sex';

  @override
  String get sexFemale => 'Female';

  @override
  String get sexMale => 'Male';

  @override
  String get sexUnknown => 'sex not declared';

  @override
  String get weightOptional => 'Weight in kg (optional)';

  @override
  String get weightInvalid => 'Between 10 and 250 kg, one decimal at most';

  @override
  String get weightUnknown => 'no weight';

  @override
  String get weightMissing => 'weight missing';

  @override
  String get heightMissing => 'height missing';

  @override
  String get measuresHint =>
      'Required: nobody goes into a group or team without it, and the helper can write it down on the day. Optional: the grouping screens say who lacks it.';

  @override
  String get measureWeight => 'Weight';

  @override
  String get measureHeight => 'Height';

  @override
  String requirementSport(String value) {
    return 'As the sport ($value)';
  }

  @override
  String get requirementOff => 'Not asked';

  @override
  String get requirementOptional => 'Optional';

  @override
  String get requirementRequired => 'Required';

  @override
  String measuresOf(String name) {
    return 'Weight and height of $name';
  }

  @override
  String get measuresWrite => 'Write down weight and height';

  @override
  String get measuresMissingError =>
      'Someone lacks the required weight or height: write it down before grouping.';

  @override
  String weightKg(String kg) {
    return '$kg kg';
  }

  @override
  String get guardianConsent => 'The legal guardian agrees';

  @override
  String get guardianConsentRequired => 'Required for under-18s.';

  @override
  String participantAgeCategory(int age, String category) {
    return '$age years · $category';
  }

  @override
  String deleteParticipantTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get saveConflict =>
      'Not possible: there are groups that depend on it.';

  @override
  String get saveInvalid => 'Check the data.';

  @override
  String get saveError => 'Could not save.';

  @override
  String get settingsName => 'Event name';

  @override
  String get settingsDate => 'Date';

  @override
  String get settingsAddMat => 'Add mat';

  @override
  String get settingsRemoveMat => 'Remove the last mat';

  @override
  String get settingsMatManager => 'Mat manager';

  @override
  String get settingsUnsaved => 'Unsaved changes';

  @override
  String get settingsDiscard => 'Discard';

  @override
  String settingsFixFields(String fields) {
    return 'Not saved. Check: $fields.';
  }

  @override
  String get settingsLeaveUnsaved =>
      'There are unsaved changes in Settings. If you leave, they are lost.';

  @override
  String get settingsLeaveWithoutSaving => 'Leave without saving';

  @override
  String categoryRange(String name, int min, int max) {
    return '$name · $min to $max years';
  }

  @override
  String get exportMenu => 'Export';

  @override
  String get exportStandings => 'Standings (CSV)';

  @override
  String get exportMatches => 'Matches (CSV)';

  @override
  String get exportTimeline => 'Timeline (CSV)';

  @override
  String get organizationsTitle => 'Clubs';

  @override
  String get organizationsEmpty =>
      'No clubs yet. Add them to set the club of each participant.';

  @override
  String get organizationAdd => 'Add club';

  @override
  String get organizationEdit => 'Edit club';

  @override
  String get organizationRemove => 'Remove club';

  @override
  String get organizationName => 'Club name';

  @override
  String get organizationShortName => 'Short name (optional)';

  @override
  String get organizationLabel => 'Club';

  @override
  String get organizationNone => 'No club';

  @override
  String get organizationsConflict =>
      'Not possible: that club has participants or another one has the same name.';

  @override
  String get exportParticipants => 'Participants (CSV)';

  @override
  String get exportFull => 'The whole event (.zip)';

  @override
  String get importResults => 'Import results from the sports hall';

  @override
  String get importResultsTitle => 'Import these results?';

  @override
  String importResultsBody(
    int groups,
    int matches,
    int actions,
    int participants,
  ) {
    return '$groups groups, $matches matches and $actions scoreboard actions will be added, and $participants participants who were not here. It cannot be undone.';
  }

  @override
  String get importResultsConfirm => 'Import';

  @override
  String get importResultsDone => 'Results imported.';

  @override
  String get importResultsAlready =>
      'These results were already imported: nothing changes.';

  @override
  String get importResultsOtherEvent =>
      'The file is from another event (another name or date).';

  @override
  String get importResultsConflict =>
      'This event already has groups of its own: results are only imported into an event without competition.';

  @override
  String get importResultsInvalid =>
      'The file is not a Brackety export (.zip or .brackety) with results.';

  @override
  String get importResultsError => 'The results could not be imported.';

  @override
  String get exportError => 'Could not export.';

  @override
  String get matchLive => 'In progress';

  @override
  String get matchNotStarted => 'Not started';

  @override
  String teamName(int number) {
    return 'Team $number';
  }

  @override
  String teamGhostName(int number) {
    return 'Team $number (wildcard)';
  }

  @override
  String get tabParticipants => 'Participants';

  @override
  String get tabTeams => 'Teams';

  @override
  String get individualGroup => 'Individual group';

  @override
  String get teamGroup => 'Team group';

  @override
  String get matPickerLabel => 'Mat';

  @override
  String get matAuto => 'Automatic';

  @override
  String get matAutoOption => 'The one free first';

  @override
  String get matAutoHint =>
      'It is assigned automatically to the mat that will be free first.';

  @override
  String matManualHint(String mat) {
    return 'It goes to $mat, picked by hand.';
  }

  @override
  String get individualGroupHint =>
      'For those left without a team: groups of 4 participants.';

  @override
  String categoryTeamCounts(int participants, int teams, int grouped) {
    return '$participants registered · $teams teams · $grouped in groups';
  }

  @override
  String newTeamCount(int count, int size) {
    return 'New team · $count/$size';
  }

  @override
  String get createTeam => 'Create team';

  @override
  String teamCreated(String team) {
    return '$team created';
  }

  @override
  String get teamConflict =>
      'A participant is already in a team or group. The list has been refreshed.';

  @override
  String get teamError => 'The team could not be created.';

  @override
  String get teamsEmpty => 'No teams yet: make them in Participants.';

  @override
  String get deleteTeam => 'Undo team';

  @override
  String deleteTeamConfirm(String team) {
    return 'Undo $team? Its participants become free.';
  }

  @override
  String get deleteTeamError => 'The team could not be undone.';

  @override
  String get draftGhostTeam => 'Wildcard team';

  @override
  String draftGhostTeamHint(int size) {
    return 'Wildcard teams (up to 3): 2 to $size participants of the category not in the group yet. They fight but do not score.';
  }

  @override
  String get addGhostTeam => 'Add wildcard team';

  @override
  String get teamGroupPoolHint =>
      'No mat: its matches are spread over the mats without individual groups.';

  @override
  String pickGhostTeam(int count, int size) {
    return 'Pick participants · $count/$size';
  }

  @override
  String get settingsTitle => 'My account';

  @override
  String get appSettingsTitle => 'App settings';

  @override
  String get menuAccountHint => 'Email, profiles, sign-in and your data';

  @override
  String get menuAppSettingsHint => 'Language, appearance and version';

  @override
  String get accountGroupAccess => 'Sign-in';

  @override
  String get accountGroupWho => 'Who you are in Brackety';

  @override
  String get accountGroupPrivacy => 'Privacy and data';

  @override
  String get appGroupAbout => 'About Brackety';

  @override
  String settingsEmailRowSummary(String email, String state) {
    return '$email · $state';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get settingsEmailRow => 'Email';

  @override
  String get settingsAccessRow => 'Password and ways to sign in';

  @override
  String get settingsDataRow => 'Download my data';

  @override
  String get settingsDataRowHint => 'A file with everything we keep about you';

  @override
  String get settingsLegalRow => 'Legal texts';

  @override
  String get settingsDeleteRow => 'Delete the account';

  @override
  String get appGroupPrefs => 'Preferences';

  @override
  String get appLanguageAppearance => 'Language and appearance';

  @override
  String get appGoToAccount => 'Go to my account';

  @override
  String get appGoToAppSettings => 'Go to app settings';

  @override
  String get prefsTextDevice => 'As on the device';

  @override
  String get prefsTextDeviceHint =>
      'Follows the size you choose on your phone or browser.';

  @override
  String get prefsTextOwn => 'Choose it here';

  @override
  String get prefsTextOwnHint => 'For Brackety only.';

  @override
  String get prefsContrast => 'Contrast';

  @override
  String get settingsAppearanceNote =>
      'Saved on this device only. The scoreboard follows it too.';

  @override
  String get prefsContrastNote =>
      'Even without it, all of Brackety\'s text and buttons meet the minimum accessibility contrast, in light and dark.';

  @override
  String get prefsBellShort => 'bell';

  @override
  String get prefsVibrateShort => 'vibration';

  @override
  String get prefsScreenOnShort => 'screen on';

  @override
  String get prefsAllOff => 'All off';

  @override
  String get prefsText => 'Text and contrast';

  @override
  String get prefsTextSize => 'Text size';

  @override
  String prefsTextSizePercent(int percent) {
    return '$percent %';
  }

  @override
  String get prefsTextPreview => 'This is how text will look in Brackety.';

  @override
  String get prefsMoreContrast => 'More contrast';

  @override
  String get prefsMoreContrastHint =>
      'Grey text turns black and outlines get stronger. Useful in the sun or with poor sight.';

  @override
  String get prefsFinished => 'Finished events shown';

  @override
  String get prefsFinishedLatest => 'The latest 3';

  @override
  String get prefsFinishedAll => 'All';

  @override
  String get prefsFinishedNone => 'None';

  @override
  String get prefsScoreboard => 'Scoreboard and mat';

  @override
  String get prefsScoreboardHint =>
      'For whoever runs a mat or keeps the table. Each device can have its own.';

  @override
  String get prefsBell => 'Bell';

  @override
  String get prefsBellHint =>
      'At the start, with 10 seconds left and at the end.';

  @override
  String get prefsVibrate => 'Vibrate 10 s before the end and at the end';

  @override
  String get prefsVibrateHint => 'On phones that allow it.';

  @override
  String get prefsScreenOn => 'Keep the screen on';

  @override
  String get prefsScreenOnHint => 'While the scoreboard or the mat is open.';

  @override
  String get settingsEmailVerified => 'Verified';

  @override
  String get settingsEmailUnverified => 'Not verified';

  @override
  String get settingsChangeEmail => 'Change email';

  @override
  String get changeEmailNew => 'New email';

  @override
  String get changeEmailSubmit => 'Send link';

  @override
  String changeEmailSent(String email) {
    return 'We have sent an email to $email. Open its link to finish the change (it expires in 24 hours).';
  }

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageHint =>
      'It is also the language of the emails we send you.';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsLanguageError => 'The language could not be changed.';

  @override
  String get settingsProfiles => 'Profiles';

  @override
  String get profileValidated => 'Validated';

  @override
  String get profilePendingValidation => 'Pending validation';

  @override
  String profileTaxId(String taxId) {
    return 'Tax ID (CIF): $taxId';
  }

  @override
  String get profileAdd => 'Add profile';

  @override
  String get profileAdded => 'Profile added.';

  @override
  String get profileRemove => 'Remove profile';

  @override
  String profileRemoveConfirm(String profile) {
    return 'Remove the $profile profile?';
  }

  @override
  String get profileRemoved => 'Profile removed.';

  @override
  String get removeAction => 'Remove';

  @override
  String get profileLast => 'Your account needs at least one profile.';

  @override
  String get profileCombination =>
      'That profile cannot be combined with the ones you have.';

  @override
  String get profileNeedsVerifiedEmail =>
      'Verify your email before adding profiles.';

  @override
  String get signInPassword => 'Email and password';

  @override
  String get signInGoogle => 'Google';

  @override
  String get googleUnlink => 'Unlink';

  @override
  String get googleUnlinkConfirm =>
      'Unlink your Google account? You will only be able to sign in with email and password.';

  @override
  String get googleUnlinked => 'Google unlinked.';

  @override
  String get passwordRemove => 'Remove password';

  @override
  String get passwordRemoveConfirm =>
      'You will only be able to sign in with Google, and all your sessions will be closed, this one too. To have a password again, use \"Forgot your password?\".';

  @override
  String get lastSignInMethod =>
      'This is your only way to sign in. Add another one first.';

  @override
  String get needsGoogle =>
      'This action needs you to confirm with Google, coming soon to the app.';

  @override
  String get settingsDataHint => 'Download a copy of your account data (JSON).';

  @override
  String get settingsExport => 'Export my data';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountHint =>
      'It is deleted for good after 30 days. Until then you can restore it by signing in.';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'All your sessions will be closed. The account, with its profiles and data, will be deleted for good after 30 days. Until then you can restore it by signing in.';

  @override
  String get deleteOwnsEvents =>
      'You are in charge of events. Hand them over to someone else or delete them before deleting your account.';

  @override
  String loginAccountDeleted(String date) {
    return 'Your account will be deleted on $date. Sign in before then to restore it.';
  }

  @override
  String get loginUserLabel => 'Email or sign-in';

  @override
  String get loginQrLostTitle => 'Your session closed';

  @override
  String get loginQrLostBody =>
      'Type the password the club gave you. No new QR needed.';

  @override
  String get loginQrUser => 'Your sign-in';

  @override
  String get loginOtherAccount => 'Sign in with another account';

  @override
  String get loginPasswordRemoved =>
      'Password removed and sessions closed. You can now only sign in with Google.';

  @override
  String get reauthTitle => 'Confirm it\'s you';

  @override
  String get reauthBody => 'Enter your password to continue.';

  @override
  String get reauthSubmit => 'Confirm';

  @override
  String get reauthFailed => 'Wrong password.';

  @override
  String get settingsLogout => 'Sign out';

  @override
  String get confirmEmailChangeTitle => 'Email change';

  @override
  String get confirmEmailChangeDone =>
      'Email changed. All sessions have been closed: sign in with the new email.';

  @override
  String get categoryIndividual => 'Individual';

  @override
  String get categoryTeams => 'Teams of 2 or 3';

  @override
  String get categoryAdd => 'Add category';

  @override
  String get categoryEdit => 'Edit category';

  @override
  String get categoryRemove => 'Remove the category';

  @override
  String get categoryNameLabel => 'Name';

  @override
  String get categoryMinAge => 'From';

  @override
  String get categoryMaxAge => 'To';

  @override
  String categoryOwnLength(String length) {
    return '$length per match';
  }

  @override
  String get categoryMatchLength => 'Own match length (min:s)';

  @override
  String get categoryMatchLengthHint =>
      'Empty: the event\'s. In grappling, 4:00 for U13, U15 and veterans.';

  @override
  String get categoryByTeams => 'By teams';

  @override
  String categoryGroupSizes(int min, int max) {
    return 'Groups of $min to $max';
  }

  @override
  String get categoryReturnLeg => 'Home and away';

  @override
  String get categoryGroups => 'Groups';

  @override
  String get categoryGroupFrom => 'From';

  @override
  String get categoryGroupTo => 'To';

  @override
  String categoryGroupLess(String label) {
    return '$label: one less';
  }

  @override
  String categoryGroupMore(String label) {
    return '$label: one more';
  }

  @override
  String get categoryReturnLegInUse =>
      'This category already has groups: its home and away cannot change.';

  @override
  String categoryGroupSize(int size) {
    return 'Groups of $size';
  }

  @override
  String get categoryAgesInvalid =>
      'The minimum age cannot be above the maximum.';

  @override
  String get categoriesInUse =>
      'A category with groups or teams can only change its name.';

  @override
  String get categoriesInvalid =>
      'Check the categories: their ages cannot overlap.';

  @override
  String standingTeam(String team, String detail) {
    return '$team · $detail';
  }

  @override
  String get categoryAgeSuffix => 'years';

  @override
  String get splitByAge => 'Split by age';

  @override
  String ageHeading(int age, int count) {
    return '$age years · $count';
  }

  @override
  String get categoryLabel => 'Category';

  @override
  String get categoryByAge => 'By age';

  @override
  String get importButton => 'Import participants';

  @override
  String get importFormatTitle => 'What the list should look like';

  @override
  String get importTemplate => 'Download template';

  @override
  String get importConsent =>
      'I confirm that every participant on this list, and their guardians if they are minors, agreed to register for this event without exception.';

  @override
  String importSummary(int total, int errors, int warnings) {
    return '$total participants · $errors with errors · $warnings to check';
  }

  @override
  String importRegister(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Register $count participants',
      one: 'Register 1 participant',
    );
    return '$_temp0';
  }

  @override
  String importRegistered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants registered',
      one: '1 participant registered',
    );
    return '$_temp0';
  }

  @override
  String get importRegisterRefused =>
      'Nobody was registered: check the marked rows.';

  @override
  String get importAddRow => 'Add participant';

  @override
  String get importEditRow => 'Edit participant';

  @override
  String get importRemoveRow => 'Remove from the list';

  @override
  String get importStartOver => 'Upload again';

  @override
  String get importEmpty => 'The list has no participants.';

  @override
  String importUseCategory(String name) {
    return 'Use $name';
  }

  @override
  String get fieldFirstName => 'the first name';

  @override
  String get fieldLastName => 'the last name';

  @override
  String get fieldBirthDate => 'the date of birth';

  @override
  String get fieldHeight => 'the height';

  @override
  String get fieldSex => 'the sex';

  @override
  String get fieldWeight => 'the weight';

  @override
  String issueWeight(String kg) {
    return 'Weight $kg: it must be between 10 and 250 kg, one decimal at most';
  }

  @override
  String get fieldCategory => 'the category';

  @override
  String issueMissing(String field) {
    return 'Missing $field';
  }

  @override
  String issueTooLong(String field) {
    return 'Too long: $field';
  }

  @override
  String issueInvalidDate(String text) {
    return 'Not a valid date: $text';
  }

  @override
  String get issueFutureDate => 'The date of birth must be before today';

  @override
  String issueHeight(String cm) {
    return 'Height $cm: it must be between 50 and 250 cm';
  }

  @override
  String issueNoCategory(String age) {
    return 'No category of the event is for age $age';
  }

  @override
  String issueUnknownCategory(String name) {
    return 'There is no category \"$name\" in the event';
  }

  @override
  String get issueChosenCategoryGone => 'The chosen category no longer exists';

  @override
  String issueCategoryMismatch(String written, String byAge) {
    return 'It says $written, but by age it is $byAge';
  }

  @override
  String issueDuplicate(String row) {
    return 'Repeated in the list (row $row)';
  }

  @override
  String get issueAlreadyRegistered => 'Already registered in the event';

  @override
  String issueUnsure(String field) {
    return 'Check $field: it was not read with certainty';
  }

  @override
  String get legalPrivacy => 'Privacy policy';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get legalCookies => 'Cookie policy';

  @override
  String get legalNotice => 'Legal notice';

  @override
  String get legalPrivacyShort => 'Privacy';

  @override
  String get legalTermsShort => 'Terms';

  @override
  String get legalCookiesShort => 'Cookies';

  @override
  String get legalLicenses => 'Licenses';

  @override
  String get legalPrivacyLink => 'privacy policy';

  @override
  String get legalTermsLink => 'terms of use';

  @override
  String get legalNotFound => 'This legal page does not exist.';

  @override
  String get registerLegalOutdated =>
      'The terms of use or the privacy policy have changed. Review them and accept them again.';

  @override
  String participantPrivacyNotice(String privacy) {
    return 'The student\'s data is handled according to the $privacy.';
  }

  @override
  String importPrivacyNotice(String privacy) {
    return 'The students\' data is handled according to the $privacy.';
  }

  @override
  String serverCurrent(String name) {
    return 'Server: $name';
  }

  @override
  String get serverChange => 'Change';

  @override
  String get serverDialogTitle => 'Choose server';

  @override
  String get serverHall => 'Sports hall';

  @override
  String get serverInternet => 'Internet';

  @override
  String get serverOther => 'Other URL';

  @override
  String get serverUrlLabel => 'Server URL';

  @override
  String get serverUrlHint => 'https://server.example';

  @override
  String get serverUrlInvalid =>
      'Type a URL starting with http:// or https:// with a host.';

  @override
  String get serverUrlCleartext =>
      'Without https the app only reaches the sports hall (192.168.137.1): this URL will not connect.';

  @override
  String get serverUse => 'Use';

  @override
  String get syncConnected => 'Connected';

  @override
  String get syncOffline => 'Offline';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions waiting',
      one: '1 action waiting',
    );
    return '$_temp0';
  }

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions refused',
      one: '1 action refused',
    );
    return '$_temp0';
  }

  @override
  String get syncRejectedShow => 'Show';

  @override
  String get syncRejectedTitle => 'Refused actions';

  @override
  String get syncRejectedBody =>
      'The server did not accept these actions and they do not count in the match. Tell the club if needed.';

  @override
  String get syncRejectedDismiss => 'Remove from the list';

  @override
  String get syncExport => 'Export pending actions';

  @override
  String get syncExportBody =>
      'If this device cannot connect again, give the file to the club: they import it from their panel and nothing is lost.';

  @override
  String get syncExportSave => 'Download CSV';

  @override
  String get importOps => 'Import actions from a device';

  @override
  String importOpsResult(
    int applied,
    int duplicates,
    int inReview,
    int skipped,
  ) {
    return 'Imported: $applied new · $duplicates already there · $inReview to review · $skipped refused';
  }

  @override
  String get importOpsError =>
      'Could not import: the file is not one of pending actions or is from another event.';

  @override
  String get matOfflineBoard =>
      'Offline: board saved on this device. No recommendation; you can start a pending match if none is in progress.';

  @override
  String get matSyncingTitle => 'Syncing matches';

  @override
  String matSyncingBody(int count, String mats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The mats have changed and mats $mats have not got it yet. Until they do, their proposed matches may change.',
      one:
          'The mats have changed and mat $mats has not got it yet. Until it does, its proposed match may change.',
    );
    return '$_temp0';
  }

  @override
  String get matInReview => 'Under the club\'s review';

  @override
  String get refusalFinished => 'The match is already finished.';

  @override
  String get refusalOver => 'The match is already over.';

  @override
  String get refusalRunning => 'The clock is already running.';

  @override
  String get refusalNotRunning => 'The clock is not running.';

  @override
  String get refusalNothingToUndo => 'Nothing to undo.';

  @override
  String get refusalNotOver => 'The match is not over yet.';

  @override
  String get refusalNotForAge =>
      'The one-hand warning is only for fighters aged 4 to 8.';

  @override
  String get refusalInReview => 'The match is under the club\'s review.';

  @override
  String get refusalMatBusy => 'Another match is in progress on this mat.';

  @override
  String get reviewBannerMatManager =>
      'Under the club\'s review: this match waits until the club applies or discards this phone\'s actions.';

  @override
  String get reviewTitle => 'Phone actions under review';

  @override
  String get reviewReasonKnownEvents =>
      'Another device wrote in the match while the phone was offline.';

  @override
  String get reviewReasonRules =>
      'The scoreboard rules did not allow one of the phone\'s actions.';

  @override
  String get reviewReasonAge => 'One-hand warning to someone not aged 4 to 8.';

  @override
  String get reviewReasonMatBusy => 'Another match was in progress on the mat.';

  @override
  String get reviewReasonFighterBusy =>
      'A fighter was in a match on another mat.';

  @override
  String get reviewReasonUnknown => 'Clash with the server.';

  @override
  String get reviewApply => 'Apply';

  @override
  String get reviewDiscard => 'Discard';

  @override
  String get reviewApplyConfirm =>
      'The phone\'s actions go in, in order and at their time. Those the rules do not allow are skipped.';

  @override
  String get reviewDiscardConfirm =>
      'The phone\'s actions do not count in the match. They stay in the log.';

  @override
  String reviewApplied(int applied, int skipped) {
    return 'Applied: $applied · Skipped: $skipped';
  }

  @override
  String get reviewDiscarded => 'Actions discarded.';

  @override
  String matsInReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches under review',
      one: '1 match under review',
    );
    return '$_temp0';
  }

  @override
  String logoutPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You have $count actions not sent yet; if you sign out they will be lost.',
      one: 'You have 1 action not sent yet; if you sign out it will be lost.',
    );
    return '$_temp0';
  }

  @override
  String get refusalNotStarted => 'Start the clock before scoring.';

  @override
  String undoneWhat(String what) {
    return 'Undone: $what';
  }

  @override
  String whatPoint(int points, String corner) {
    return '+$points $corner';
  }

  @override
  String whatFinish(String what, String corner) {
    return '$what $corner';
  }

  @override
  String whatWarning(String corner) {
    return '$corner warning';
  }

  @override
  String whatOneHand(String corner) {
    return '$corner one-hand warning';
  }

  @override
  String whatDisqualification(String corner) {
    return '$corner disqualification';
  }

  @override
  String get winner => 'Winner';

  @override
  String get draw => 'Draw';

  @override
  String get matLocked => 'Cannot open yet';

  @override
  String get needsGuardian => 'Guardian missing';

  @override
  String settingsRemoveMatConfirm(int number) {
    return 'Mat $number is removed; its mat manager is no longer assigned.';
  }

  @override
  String get draftSize => 'Size';

  @override
  String draftSizeOf(int size) {
    return 'Group of $size';
  }

  @override
  String get draftTitle => 'New group';

  @override
  String groupingCounts(int free, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups made',
      one: '1 group made',
    );
    return '$free without a group · $_temp0';
  }

  @override
  String get allGroupedTitle => 'Everyone has a group';

  @override
  String get allGroupedBody =>
      'If someone new of this category arrives, the club adds them and they show here.';

  @override
  String get measuresWriteShort => 'Write down';

  @override
  String get doneGroupsPending => 'Waiting to be sent';

  @override
  String get draftReady => 'Complete';

  @override
  String draftMissing(int count) {
    return '$count to go';
  }

  @override
  String draftSlot(int number) {
    return 'Slot $number';
  }

  @override
  String ghostOf(String name) {
    return '$name (wildcard)';
  }

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get accountSuspended =>
      'This account is suspended. If you think it is a mistake, write to the privacy contact on the legal pages.';

  @override
  String backTo(String place) {
    return 'Back to $place';
  }

  @override
  String get reasonApplyWarning => 'Give warning';

  @override
  String get reasonApplyDisqualify => 'Disqualify';

  @override
  String get accountMenu => 'Account';

  @override
  String get back => 'Back';

  @override
  String get clubLeague => 'League';

  @override
  String phaseNumber(int number) {
    return 'Phase $number';
  }

  @override
  String get leagueSwitchPhase => 'Switch phase';

  @override
  String leaguePodiumSummary(int firsts, int seconds, int thirds) {
    return 'Podium: $firsts golds, $seconds silvers and $thirds bronzes per category';
  }

  @override
  String get leagueEdit => 'Edit league';

  @override
  String get leaguePhases => 'Phases';

  @override
  String get leagueNewPhase => 'New phase';

  @override
  String leaguePhaseEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get leagueCurrentPhase => 'This phase';

  @override
  String disciplineSoon(String name) {
    return '$name (coming soon)';
  }

  @override
  String get leagueStandings => 'League standings';

  @override
  String get leagueStandingsCsv => 'Download CSV';

  @override
  String get leagueStandingsByCategory => 'One CSV per category (.zip)';

  @override
  String get leagueStandingsPdf => 'Standings as PDF';

  @override
  String leaguePhasePoints(int number, int total, int attendance, int matches) {
    return 'Phase $number: $total ($attendance for attending + $matches in matches)';
  }

  @override
  String leaguePhaseAbsent(int number) {
    return 'Phase $number: not entered';
  }

  @override
  String get leagueNoPoints => 'No points yet: no place';

  @override
  String leagueCategoryHeader(String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$category · $_temp0';
  }

  @override
  String get medalGold => 'Gold';

  @override
  String get medalSilver => 'Silver';

  @override
  String get medalBronze => 'Bronze';

  @override
  String leaguePhaseDefaultName(String league, int number) {
    return '$league · Phase $number';
  }

  @override
  String leagueNewPhaseTitle(int number) {
    return 'New phase $number';
  }

  @override
  String get leagueNewPhaseHint =>
      'Mats with their mat managers, helpers, categories, clubs and scoreboard rules are copied from this phase. Entries start empty: you can then enter people from other phases.';

  @override
  String get leaguePhaseName => 'Phase name';

  @override
  String get leagueDiscipline => 'Discipline';

  @override
  String get leagueAttendancePoints => 'Attendance points';

  @override
  String get leagueAttendanceInvalid => 'Between 0 and 100';

  @override
  String get leagueNewPhaseCreate => 'Create phase';

  @override
  String leagueNewPhaseDone(int number) {
    return 'Phase $number created';
  }

  @override
  String get leagueName => 'League name';

  @override
  String get leaguePodium => 'General podium';

  @override
  String get leaguePodiumHint =>
      'How many golds, silvers and bronzes each category gives on the final standings. Ties share the medal.';

  @override
  String get leagueCategoryPodiums => 'Categories with their own podium';

  @override
  String get leagueOwnPodium => 'Own podium';

  @override
  String get reenrolButton => 'Enter from other phases';

  @override
  String get reenrolTitle => 'Enter from other phases';

  @override
  String get reenrolEmpty =>
      'Everyone from other phases is already entered in this one.';

  @override
  String get reenrolHint =>
      'They are entered with their data from the latest phase; the category follows their age in this one.';

  @override
  String get reenrolSearch => 'Search by name, category or club';

  @override
  String reenrolSelectAll(int count) {
    return 'Select all ($count)';
  }

  @override
  String reenrolLastPhase(int number) {
    return 'Latest: phase $number';
  }

  @override
  String get reenrolGuardianConsent =>
      'I have the consent of the guardians of the selected minors';

  @override
  String reenrolConfirm(int count) {
    return 'Enter ($count)';
  }

  @override
  String reenrolDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entered',
      one: '1 entered',
    );
    return '$_temp0';
  }

  @override
  String get settingsAttendanceHint =>
      'Everyone competing in a group of this phase adds them to the standings. Changing them recalculates the standings.';

  @override
  String draftTakenElsewhere(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$names are already in another group: taken out of the new group.',
      one: '$names is already in another group: taken out of the new group.',
    );
    return '$_temp0';
  }

  @override
  String get teamGhostMember => 'joins as a wildcard';

  @override
  String get teamGhostHint =>
      'Whoever already has a team or a group joins as a wildcard: fights, but does not score for this team.';

  @override
  String ghostMemberName(String name) {
    return '$name (wildcard)';
  }

  @override
  String get teamOverlapTitle =>
      'Not possible: participants in two teams of the group';

  @override
  String teamOverlapLine(String name, String teams) {
    return '$name: $teams';
  }

  @override
  String groupCreatedBy(String name) {
    return 'by $name';
  }

  @override
  String get staffTitle => 'Staff';

  @override
  String get staffNameHint => 'Person\'s name';

  @override
  String get staffMatManager => 'mat manager';

  @override
  String get staffHelper => 'helper';

  @override
  String get cancelMatch => 'Cancel match';

  @override
  String get cancelMatchTitle =>
      'Cancel the match: back to pending, all at 0. Why?';

  @override
  String get cancelMatchDone => 'Match cancelled: pending again.';

  @override
  String get reopenMatch => 'Reopen match';

  @override
  String get reopenMatchTitle => 'Reopen the match to correct it. Why?';

  @override
  String get reopenMatchDone => 'Match reopened: correct it and finish again.';

  @override
  String get refusalNotFinished => 'The match is not finished.';

  @override
  String get tlCancel => 'Match cancelled';

  @override
  String get tlReopen => 'Match reopened';

  @override
  String get tlSubmission => 'Submission';

  @override
  String get tlExtraTime => 'Extra time won';

  @override
  String get tlMatManagerDecision => 'Mat manager\'s decision';

  @override
  String get tlPositionReset => 'Position reset';

  @override
  String get matOneAtATime =>
      'A match is in progress: the next one can start when it ends.';

  @override
  String get keepMatch => 'Keep the match';

  @override
  String get watchClockRunning => 'Clock running';

  @override
  String get watchClockStopped => 'Clock stopped';

  @override
  String placeInCategory(int place, String category, int age) {
    return '#$place in $category · $age years';
  }

  @override
  String recordTotals(int attendance, int matches, int total) {
    return 'Attendance $attendance + matches $matches = $total points';
  }

  @override
  String recordTotalOnly(int total) {
    return '$total points';
  }

  @override
  String get recordNoMatches => 'Not in a group yet.';

  @override
  String recordVs(String rival) {
    return 'Against $rival';
  }

  @override
  String recordWhere(String mat, int group) {
    return '$mat · Group $group';
  }

  @override
  String get recordWon => 'Won';

  @override
  String get recordLost => 'Lost';

  @override
  String get recordDraw => 'Draw';

  @override
  String get recordAsGhost => 'as a wildcard (no score)';

  @override
  String recordWarnings(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String recordOneHand(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count one-hand',
      one: '1 one-hand',
    );
    return '$_temp0';
  }

  @override
  String get recordDisqualified => 'Disqualified';

  @override
  String get recordNoIncidents => 'No warnings in this event.';

  @override
  String get recordNoIncidentsLeague => 'No warnings in the league.';

  @override
  String recordWarningsLeague(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings in the league',
      one: '1 warning in the league',
      zero: 'No warnings in the league',
    );
    return '$_temp0';
  }

  @override
  String get recordIncidentsHint =>
      'Tap to see in which match, the minute and the reason.';

  @override
  String recordPhase(int number, String name) {
    return 'Phase $number · $name';
  }

  @override
  String get incidentWarning => 'Warning';

  @override
  String get incidentOneHand => 'One-hand warning';

  @override
  String get incidentOvertimePoint => 'Point after time';

  @override
  String incidentBy(String who) {
    return 'given by $who';
  }

  @override
  String get incidentGavePoint => '+1 to the rival';

  @override
  String leagueDisqualifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count disqualifications',
      one: '1 disqualification',
    );
    return '$_temp0';
  }

  @override
  String get recordRivalDisqualified => 'Rival disqualified';

  @override
  String podiumPreset(int gold, int silver, int bronze) {
    return '$gold gold · $silver silver · $bronze bronze';
  }

  @override
  String get podiumOther => 'Other';

  @override
  String podiumAsGeneral(String podium) {
    return 'As the general one ($podium)';
  }

  @override
  String get podiumOwn => 'Its own';

  @override
  String podiumLess(String metal) {
    return 'One less: $metal';
  }

  @override
  String podiumMore(String metal) {
    return 'One more: $metal';
  }

  @override
  String get leagueCategoryPodiumsHint =>
      'Most use the general one; pick \"Its own\" only where other medals are given.';

  @override
  String get warningReasonsSportHint =>
      'The sport\'s. The mat manager picks one with a tap, or types another. Change the list for this event.';

  @override
  String get warningReasonsHint =>
      'This event\'s. The mat manager picks one with a tap, or types another.';

  @override
  String get warningReasonsAdd => 'New reason';

  @override
  String get warningReasonsAddButton => 'Add';

  @override
  String warningReasonsFull(int count) {
    return '$count reasons at most';
  }

  @override
  String warningReasonsRemove(String reason) {
    return 'Remove “$reason”';
  }

  @override
  String get warningReasonsUseSport => 'Back to the sport\'s';

  @override
  String get reasonPick => 'Pick the reason. It stays in the match history.';

  @override
  String get reasonOther => 'Other reason';

  @override
  String get invitationInvite => 'Invite';

  @override
  String get invitationHint =>
      'They get an email with a link. They sign in, or create their account, with that same email and accept. The link expires in 14 days.';

  @override
  String get invitationEmail => 'Email';

  @override
  String get invitationEmailInvalid => 'Write a valid email';

  @override
  String get invitationSend => 'Send invitation';

  @override
  String invitationSent(String email) {
    return 'Invitation sent to $email';
  }

  @override
  String get invitationPending => 'pending';

  @override
  String get invitationExpired => 'expired: invite again';

  @override
  String get invitationCancel => 'Cancel invitation';

  @override
  String get invitationCancelled => 'Invitation cancelled';

  @override
  String get staffRemove => 'Remove';

  @override
  String staffRemoveAs(String role) {
    return 'Remove as $role';
  }

  @override
  String staffRemoveTooltip(String name) {
    return 'Remove $name';
  }

  @override
  String staffRemoveConfirm(String name, String role) {
    return '$name is no longer a $role in this event. You can invite them again.';
  }

  @override
  String get staffRemoved => 'Removed from the event';

  @override
  String get staffErrorAlready => 'They already have that role in the event.';

  @override
  String get staffErrorTooSoon => 'Wait a minute before sending it again.';

  @override
  String get staffErrorTooMany => 'Too many pending invitations: cancel some.';

  @override
  String get reportErrorTooMany =>
      'You have sent too many reports today. Try again tomorrow.';

  @override
  String get staffErrorOnMat => 'Take them off their mat first.';

  @override
  String get invitationTitle => 'Invitation';

  @override
  String invitationFrom(String organizer, String role) {
    return '$organizer invites you as a $role to:';
  }

  @override
  String get invitationAccept => 'Accept';

  @override
  String get invitationAccepted => 'You are in the event';

  @override
  String invitationOtherEmail(String email) {
    return 'This invitation is for $email. Sign in with that account to accept it.';
  }

  @override
  String get invitationSwitchAccount => 'Sign in with another account';

  @override
  String get invitationInvalid =>
      'The invitation does not exist, was used or has expired. Ask the club to invite you again.';

  @override
  String get invitationVerifyFirst =>
      'Confirm your email first with the link we sent when you signed up.';

  @override
  String get leagueGlobalStandings => 'Global standings';

  @override
  String get leagueGlobalStandingsHint =>
      'Every category together in Scores and League. Off, one category at a time.';

  @override
  String get settingsMatHasGroups =>
      'That mat already has groups and keeps where they were played: it cannot be removed. If it is done, use \"Disable mat\" in the mats tab.';

  @override
  String get phaseInProgress => 'Phase in progress';

  @override
  String get phaseFinished => 'Phase finished: read only';

  @override
  String get phaseStart => 'Start phase';

  @override
  String get phaseFinish => 'Finish phase';

  @override
  String get phaseReopen => 'Reopen phase';

  @override
  String get phaseFinishTitle => 'Finish the phase?';

  @override
  String get phaseFinishBody =>
      'Nobody will be able to create groups, score or move matches. You can reopen it with a reason.';

  @override
  String phaseFinishPending(int count) {
    return '$count matches are left to play and will stay unplayed in the history. Nobody will be able to create groups, score or move matches. You can reopen it with a reason.';
  }

  @override
  String get phaseReopenTitle => 'Why do you reopen the phase?';

  @override
  String get phaseNotStartedError =>
      'It has not started yet: the club has to press \"Start\".';

  @override
  String get phaseFinishedError =>
      'It is already finished: the club has to press \"Reopen\" to change anything.';

  @override
  String get eventDeletedError =>
      'Brackety has deleted this event: nothing can be changed in it.';

  @override
  String get eventBlockedError =>
      'Brackety has blocked this event while reviewing it: you can only look at it.';

  @override
  String get competitionInProgress => 'Event in progress';

  @override
  String get competitionFinished => 'Event finished: read only';

  @override
  String get competitionStart => 'Start event';

  @override
  String get competitionFinish => 'Finish event';

  @override
  String get competitionReopen => 'Reopen event';

  @override
  String get competitionFinishTitle => 'Finish the event?';

  @override
  String get competitionFinishBody =>
      'Nobody will be able to create groups, score or move matches. You can reopen it with a reason.';

  @override
  String competitionFinishPending(int count) {
    return '$count matches are left to play and will stay unplayed in the history. Nobody will be able to create groups, score or move matches. You can reopen it with a reason.';
  }

  @override
  String get competitionReopenTitle => 'Why do you reopen the event?';

  @override
  String get eventKindLeague => 'League';

  @override
  String get eventKindCompetition => 'Competition';

  @override
  String get errorCompetitionHasNoPhases =>
      'A competition is a single event: it has no next phase.';

  @override
  String get phaseMatchInProgressError =>
      'A match is in progress or waits for review: finish it first.';

  @override
  String get legalGateError =>
      'The server has no privacy contact, so no phase can be started or created. Tell whoever runs it (PRIVACY_CONTACT_EMAIL).';

  @override
  String permissionsTooltip(String name) {
    return 'Permissions of $name';
  }

  @override
  String permissionsTitle(String name) {
    return 'What $name may do';
  }

  @override
  String get permissionsHint =>
      'The club may always do everything. Reopening the event and managing the staff are the club\'s alone.';

  @override
  String get permissionsSaved => 'Permissions saved';

  @override
  String get permissionGroups => 'Create and undo groups';

  @override
  String get permissionTeams => 'Form teams';

  @override
  String get permissionMeasures => 'Record weights and heights';

  @override
  String get permissionOwnMat => 'Run their mat';

  @override
  String get permissionPhase => 'Start and finish the event';

  @override
  String get permissionControl =>
      'Control panel: move groups and matches, reorder, skip the rest, disable mats';

  @override
  String get permissionReviews =>
      'Resolve matches in review and import a device\'s actions (CSV)';

  @override
  String get permissionParticipants => 'Add and edit participants';

  @override
  String get eventStaffPanel => 'Event panel';

  @override
  String get staffPanelNothing =>
      'With your permissions there is nothing to see in this panel.';

  @override
  String get permissionView => 'See groups, mats and matches (read only)';

  @override
  String get permissionsReadOnly =>
      'You can only look: the club has not let you change anything here.';

  @override
  String get qrAccessCreateHelper => 'Helper by QR';

  @override
  String qrAccessCreateMatManager(int mat) {
    return 'Mat manager of mat $mat by QR';
  }

  @override
  String get qrAccessHint =>
      'For someone helping without a Brackety account: type their name and let them scan the QR with their phone. They get in without signing up, only to this event and while it lasts.';

  @override
  String get qrAccessPermissions =>
      'What they may do: choose it now or change it later in «Staff».';

  @override
  String get qrAccessName => 'Full name';

  @override
  String get qrAccessCreate => 'Create QR';

  @override
  String get qrAccessPhaseFinished => 'The event is over: no more QR access.';

  @override
  String get qrAccessTooMany => 'This event already has too many QR accesses.';

  @override
  String qrAccessCodeLabel(String name) {
    return 'Access QR for $name';
  }

  @override
  String get qrAccessScan =>
      'Let them scan it with their phone camera. It works once.';

  @override
  String get qrAccessWaiting => 'Waiting for them to sign in…';

  @override
  String qrAccessSignedIn(String name) {
    return '$name is in.';
  }

  @override
  String get qrAccessTitle => 'QR access';

  @override
  String get qrAccessSectionHint =>
      'Helpers and mat managers without an account. Each QR works once; if their session closes, they sign in again with their sign-in and password. They stop working when the phase ends; a phase you create before it ends keeps them.';

  @override
  String get qrAccessSectionHintCompetition =>
      'Helpers and mat managers without an account. Each QR works once; if their session closes, they sign in again with their sign-in and password. They stop working when the event ends.';

  @override
  String get qrAccessSignInLabel => 'Sign-in';

  @override
  String get qrAccessPasswordLabel => 'Password';

  @override
  String get qrAccessCredentialsHint =>
      'If their session closes, they sign in with these in “Sign in”. Write them down: the password only shows now.';

  @override
  String qrAccessMatsWithoutMatManager(String mats) {
    return 'Mats without a mat manager: $mats. Use the QR next to each mat.';
  }

  @override
  String get qrAccessNoGrouper => 'Nobody but the club can create groups.';

  @override
  String qrAccessMatManagerOf(int mat) {
    return 'Mat manager of mat $mat';
  }

  @override
  String get qrAccessMatManager => 'Mat manager';

  @override
  String get qrAccessHelper => 'Helper';

  @override
  String get qrAccessEnded => 'no access';

  @override
  String qrAccessSignedInAt(String time) {
    return 'signed in at $time';
  }

  @override
  String get qrAccessNotYet => 'not signed in yet';

  @override
  String get qrAccessRenew => 'New QR (signs them out)';

  @override
  String get qrAccessEnd => 'Remove access';

  @override
  String qrAccessEndConfirm(String name) {
    return '$name will no longer be able to sign in and will be signed out.';
  }

  @override
  String get qrAccessSignInTitle => 'Sign in with the club\'s QR';

  @override
  String get qrAccessInvalid =>
      'This QR no longer works: ask the club for a new one.';

  @override
  String get qrAccessGoToLogin => 'Go to sign in';

  @override
  String get qrAccessEnter => 'Sign in with the QR';

  @override
  String get exportCustom => 'Custom export';

  @override
  String get exportAuditTitle => 'Downloads with personal data';

  @override
  String get exportAuditHint =>
      'Who downloaded personal data, when and which. The files are not kept.';

  @override
  String get exportAuditEmpty => 'Nobody has downloaded personal data.';

  @override
  String get exportForPublishing => 'For publishing';

  @override
  String get exportForPublishingHelp =>
      'First name and the initial of the last name, no personal data. For the club\'s website or social media.';

  @override
  String get exportStepData => 'Which data';

  @override
  String get exportStepColumns => 'Columns';

  @override
  String get exportStepRows => 'Rows';

  @override
  String get exportStepFile => 'File';

  @override
  String get exportStepPreview => 'Preview';

  @override
  String exportStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get exportNext => 'Next';

  @override
  String get exportBack => 'Back';

  @override
  String get exportSheetHelp =>
      'Each one brings its own columns. Changing it starts again.';

  @override
  String get exportColumnsHelp =>
      'Drag to change the order. Tap the title to change it.';

  @override
  String get exportAddColumn => 'Add column';

  @override
  String get exportNoColumns => 'Choose at least one column.';

  @override
  String get exportPersonal => 'Personal data';

  @override
  String get exportMinors => 'Data about minors';

  @override
  String exportMoveUp(String column) {
    return 'Move $column up';
  }

  @override
  String exportMoveDown(String column) {
    return 'Move $column down';
  }

  @override
  String exportRename(String column) {
    return 'Change the title of $column';
  }

  @override
  String exportRemove(String column) {
    return 'Remove $column';
  }

  @override
  String get exportRenameTitle => 'Column title';

  @override
  String exportRenameHelp(String original) {
    return 'Empty, it goes back to “$original”.';
  }

  @override
  String get exportFilters => 'Filter rows';

  @override
  String get exportFiltersHelp => 'Only the rows that pass every filter.';

  @override
  String get exportAddFilter => 'Add filter';

  @override
  String get exportFilterValues => 'Is one of (comma-separated)';

  @override
  String get exportFilterMin => 'From';

  @override
  String get exportFilterMax => 'To';

  @override
  String exportRemoveFilter(String column) {
    return 'Remove the filter on $column';
  }

  @override
  String get exportSort => 'Sort rows';

  @override
  String get exportSortHelp =>
      'Without a sort, rows keep the sheet\'s order. The first one leads; the others break ties.';

  @override
  String get exportAddSort => 'Add sort';

  @override
  String get exportAscending => 'Lowest first';

  @override
  String get exportDescending => 'Highest first';

  @override
  String exportRaiseSort(String column) {
    return 'Give $column more priority';
  }

  @override
  String exportRemoveSort(String column) {
    return 'Remove the sort by $column';
  }

  @override
  String get exportSplit => 'Split by';

  @override
  String get exportNoSplit => 'Don\'t split';

  @override
  String get exportSplitCsv => 'One CSV per value, in a .zip.';

  @override
  String get exportSplitExcel => 'One worksheet per value.';

  @override
  String get exportSplitPdf => 'One page per value.';

  @override
  String get exportFormat => 'Format';

  @override
  String get exportHeaders => 'Header language';

  @override
  String get exportSpanish => 'Spanish';

  @override
  String get exportEnglish => 'English';

  @override
  String get exportPdfTitle => 'PDF title';

  @override
  String get exportPdfTitleHelp => 'Empty, the name of the data.';

  @override
  String get exportOrientation => 'Orientation';

  @override
  String get exportAutomatic => 'Automatic';

  @override
  String get exportPortrait => 'Portrait';

  @override
  String get exportLandscape => 'Landscape';

  @override
  String get exportPreviewEmpty => 'No row passes the filters.';

  @override
  String get exportPreviewError =>
      'The preview could not be prepared. Check the filters.';

  @override
  String get exportDownload => 'Download';

  @override
  String get exportReset => 'Reset';

  @override
  String exportRowsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return '$_temp0';
  }

  @override
  String exportMoreRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more rows',
      one: 'and 1 more row',
    );
    return '$_temp0';
  }

  @override
  String get exportPersonalTitle => 'It has personal data';

  @override
  String exportPersonalBody(String columns) {
    return 'It includes $columns. Keep it only where needed and delete it when you no longer need it.';
  }

  @override
  String get exportChooseColumn => 'Choose a column';

  @override
  String legalVersion(String version) {
    return 'Version $version';
  }

  @override
  String legalVersionOn(String date) {
    return 'Version of $date';
  }

  @override
  String get legalContents => 'On this page';

  @override
  String get legalBackToContents => 'Back to contents';

  @override
  String get legalOtherTexts => 'Other texts';

  @override
  String legalUpdateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count legal texts have changed',
      one: 'A legal text has changed',
    );
    return '$_temp0';
  }

  @override
  String legalUpdateBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'To keep using Brackety, read and accept them.',
      one: 'To keep using Brackety, read and accept it.',
    );
    return '$_temp0';
  }

  @override
  String get legalUpdateRead => 'Read';

  @override
  String get legalUpdateWasRead => 'Already read';

  @override
  String legalUpdateAcceptDocuments(String documents) {
    return 'I have read and accept $documents.';
  }

  @override
  String legalListAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String get legalAcceptPrivacy => 'the privacy policy';

  @override
  String get legalAcceptTerms => 'the terms of use';

  @override
  String get legalAcceptCookies => 'the cookie policy';

  @override
  String get legalAcceptNotice => 'the legal notice';

  @override
  String get legalUpdateSubmit => 'Accept and continue';

  @override
  String get legalUpdateDisagree => 'Don\'t agree?';

  @override
  String get legalUpdateSignOut => 'Sign out';

  @override
  String get legalUpdateChangedAgain =>
      'The texts changed again while you were reading. Check the new version and accept it.';

  @override
  String get loginSubtitle =>
      'With your email or the sign-in your club gave you.';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get legalFooterLabel => 'Legal texts';

  @override
  String get errorAlreadyGrouped =>
      'Someone is already in a group or team: take them out first.';

  @override
  String get errorCategoryAgesInverted =>
      'A category\'s minimum age is above its maximum.';

  @override
  String get errorCategoryAgesOverlap =>
      'Two categories share ages: each age goes to one only.';

  @override
  String get errorGroupNotOver =>
      'The mat manager breaks a tie once every match of the group is over.';

  @override
  String get errorLeagueCategoryNotOver =>
      'The category still fights in the last phase: its prizes are handed out when it ends.';

  @override
  String get errorNotInGroup => 'That student is not in this group.';

  @override
  String get errorNotTheTie => 'Order exactly those tied for first or second.';

  @override
  String get errorTestsInUse => 'A category with groups keeps its tests.';

  @override
  String get errorTestInUse => 'A test some category fights cannot be removed.';

  @override
  String get errorTestNameRepeated => 'Two tests have the same name.';

  @override
  String get errorUnknownTest =>
      'A category’s tests must be the event’s, each once.';

  @override
  String get errorCategoryInUse =>
      'That category already has groups or teams: it cannot be removed.';

  @override
  String get errorCategoryOnlyName =>
      'That category already has groups or teams: only its name can change.';

  @override
  String get errorConsentRequired =>
      'Accept the current import terms to go on.';

  @override
  String get errorDateLocked =>
      'There are groups or teams already: the date cannot change, as it sets everyone\'s age and category.';

  @override
  String get errorExportFilterNotANumber =>
      'A number filter has something that is not a number.';

  @override
  String get errorExportRepeatedColumn => 'A column is repeated.';

  @override
  String get errorExportUnknownColumn =>
      'A column no longer exists: choose the columns again.';

  @override
  String get errorExportUnknownSheet =>
      'That sheet no longer exists: choose another.';

  @override
  String get errorExportUnknownPreset =>
      'That download does not exist in this event.';

  @override
  String get errorExportPresetSheet =>
      'That download is of another sheet: reset it.';

  @override
  String get errorGroupSize =>
      'The group is not the size of its category (wildcards included) or has nobody but wildcards.';

  @override
  String get errorGroupSizeInverted =>
      'A category\'s smallest group is above its largest.';

  @override
  String get errorGuardianConsentRequired =>
      'A minor\'s guardian consent is missing.';

  @override
  String get errorImportTooManyRows =>
      'At most 200 people per import: split the list.';

  @override
  String get errorInvitationOtherEmail =>
      'This invitation is for another email: sign in with the account that got it.';

  @override
  String get errorMatchNotInReview =>
      'That match is no longer waiting for review: someone has resolved it.';

  @override
  String get errorMatchStale =>
      'The match changed on another device: check the scoreboard and try again.';

  @override
  String get errorMatHasIndividual =>
      'This mat has individual matches to play first.';

  @override
  String get errorNoMatManagerOnMats =>
      'No mat has a mat manager yet: assign one in Settings.';

  @override
  String get errorOrganizationDuplicate => 'Two clubs have the same name.';

  @override
  String get errorOrganizationInUse =>
      'That club has participants: it cannot be removed.';

  @override
  String get errorParticipantInGroup =>
      'They are in a group or team: they cannot be removed.';

  @override
  String get errorParticipantLocked =>
      'They are in a group or team: their birth date and category cannot change.';

  @override
  String get errorPhaseAlreadyStarted => 'The phase has already started.';

  @override
  String get errorPhaseNotFinished => 'The phase is not finished yet.';

  @override
  String get errorPodiumTwice => 'A category has two podiums.';

  @override
  String get errorReenrolInvalid =>
      'Someone is not in another phase of the league or is already entered.';

  @override
  String get errorMatManagerGone =>
      'That mat manager is no longer in the event.';

  @override
  String get errorMatManagerWithoutMat =>
      'That mat manager no longer has a mat.';

  @override
  String get errorRulebookNotPdf => 'The rulebook must be a PDF.';

  @override
  String get errorRulebookTooLarge => 'The rulebook can be up to 10 MB.';

  @override
  String get errorTeamAlreadyGrouped => 'That team is already in a group.';

  @override
  String get errorTeamInGroup =>
      'That team is in a group: it cannot be undone.';

  @override
  String get errorFighterResting => 'Someone in this match is still resting.';

  @override
  String get clockUntimed => 'No clock';

  @override
  String get positionReset => 'Reset position';

  @override
  String get positionResetShort => 'Reset';

  @override
  String get matManagerWins => 'Wins by decision';

  @override
  String matManagerWinsFor(String corner) {
    return '$corner wins by the mat manager\'s decision';
  }

  @override
  String chooseActionTitle(int points, String corner) {
    return '+$points for $corner: what did they do?';
  }

  @override
  String get lockOnce => 'Once per match';

  @override
  String lockUntil(String actions) {
    return 'Until $actions or a reset';
  }

  @override
  String lockRequires(String actions) {
    return 'First: $actions';
  }

  @override
  String lockedAction(String action, String why) {
    return '$action locked: $why';
  }

  @override
  String get testsTitle => 'Tests';

  @override
  String get testsHint =>
      'Each test has its own time, limit and actions. Each category picks which it plays and in what order; with none, it plays on the event\'s rules.';

  @override
  String get eventModeOne => 'One sport';

  @override
  String get eventModeOneHint => 'The same sport for the whole event.';

  @override
  String get eventModeSeveral => 'Several tests';

  @override
  String get eventModeSeveralHint => 'Several sports within the same event.';

  @override
  String get testsCardTitle => 'Tests of the event';

  @override
  String get testsAdd => 'Add test';

  @override
  String get testNewTitle => 'New test';

  @override
  String get testEditTitle => 'Edit test';

  @override
  String get testName => 'Test name';

  @override
  String get testNameRepeated => 'There is already a test with that name.';

  @override
  String get testLength => 'Length';

  @override
  String get testLengthHint =>
      'm:ss, for example 1:30. 0: no clock, it ends by points.';

  @override
  String get testLengthInvalid => 'Enter 0 or a length between 0:30 and 20:00.';

  @override
  String get testLimit => 'First to reach';

  @override
  String get testLimitHint => 'Points. Empty or 0: no limit.';

  @override
  String get testPointsAfterTime => 'The last action\'s point counts at 0:00';

  @override
  String get testTimeTitle => 'Time and points';

  @override
  String get testActions => 'Scoring actions';

  @override
  String get testActionsHint =>
      'Each with its value. If several are worth the same, the mat manager picks which it was.';

  @override
  String get testAddAction => 'Add action';

  @override
  String get testTiebreaks => 'Tiebreakers, in order';

  @override
  String get testTiebreaksNone => 'None: the tie stands';

  @override
  String testSummaryLimit(int points) {
    return 'first to $points';
  }

  @override
  String testSummaryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions',
      one: '1 action',
    );
    return '$_temp0';
  }

  @override
  String get testRemove => 'Remove test';

  @override
  String testRemoveConfirm(String name) {
    return '\"$name\" is removed. If a category plays it, take it out of the category first.';
  }

  @override
  String get testsByCategory => 'Tests of each category';

  @override
  String get testsByCategoryHint =>
      'Tap a category with several tests to change their order. Who plays each test is chosen inside the test.';

  @override
  String get testsNone => 'Event\'s rules';

  @override
  String testsPickTitle(String category) {
    return 'Tests of $category';
  }

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get actionNew => 'New action';

  @override
  String get actionEdit => 'Edit action';

  @override
  String get actionValue => 'Points';

  @override
  String get actionValueInvalid => 'Between 1 and 20.';

  @override
  String get actionLabel => 'What it is, for example Takedown';

  @override
  String get actionLabelRepeated =>
      'There is already an action with that name.';

  @override
  String get actionRepeat => 'How often';

  @override
  String get repeatFree => 'No limit';

  @override
  String get repeatOnce => 'Once per match';

  @override
  String get repeatUntil => 'Not again until another action or a reset';

  @override
  String get actionUnlockedBy =>
      'Allowed again by (besides \"Reset position\")';

  @override
  String get actionRequires => 'Needs first';

  @override
  String get actionRemove => 'Remove action';

  @override
  String get tiebreakBestAction => 'Best action';

  @override
  String get tiebreakFewerWarnings => 'Fewer warnings';

  @override
  String get tiebreakLastToScore => 'Last to score';

  @override
  String get tiebreakExtraTime => 'Extra time';

  @override
  String get tiebreakMatManager => 'The mat manager decides';

  @override
  String get groupStandingsAction => 'Standings';

  @override
  String groupStandingsTitle(int number) {
    return 'Group $number standings';
  }

  @override
  String get standingsProvisional =>
      'Provisional: some matches are still to play.';

  @override
  String get standingsTieLater =>
      'Provisional, with a tie: the mat manager will decide it when the group ends.';

  @override
  String standingsPlace(int place) {
    return '#$place';
  }

  @override
  String standingsLine(int wins, int points, int warnings) {
    String _temp0 = intl.Intl.pluralLogic(
      wins,
      locale: localeName,
      other: '$wins wins',
      one: '1 win',
    );
    String _temp1 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    String _temp2 = intl.Intl.pluralLogic(
      warnings,
      locale: localeName,
      other: '$warnings warnings',
      one: '1 warning',
    );
    return '$_temp0, $_temp1, $_temp2';
  }

  @override
  String get standingsTied => 'Tied';

  @override
  String get standingsDecided => 'tiebreak decided';

  @override
  String get standingsTieTitle => 'Tie: the mat manager decides the order';

  @override
  String get standingsTieHint =>
      'Order the tied ones from best to worst and save.';

  @override
  String get standingsTieSave => 'Save the order';

  @override
  String get standingsTieSaved => 'Order saved';

  @override
  String bandMatchOf(int match, int matches) {
    return 'Match $match of $matches';
  }

  @override
  String bandTestOf(int test, int tests) {
    return 'test $test of $tests';
  }

  @override
  String bandMat(int number) {
    return 'Mat $number';
  }

  @override
  String bandGroup(int number) {
    return 'Group $number';
  }

  @override
  String cornerOfClub(String corner, String club) {
    return '$corner · $club';
  }

  @override
  String get winnerBadge => 'Wins';

  @override
  String orList(String rest, String last) {
    return '$rest or $last';
  }

  @override
  String lockMissing(String actions) {
    return 'Missing: $actions';
  }

  @override
  String lockedCaption(int points, String label, String why) {
    return '+$points $label: $why';
  }

  @override
  String decideWins(String name) {
    return '$name wins';
  }

  @override
  String get decideByMatManager => 'by the mat manager\'s decision';

  @override
  String get decideByExtraTime => 'with the extra time';

  @override
  String noteLimit(int points) {
    return 'First to $points wins';
  }

  @override
  String get noteStopped => 'Clock stopped';

  @override
  String get noteTimeUpLastPoint =>
      'Time is up: the last point can still be given';

  @override
  String get noteTimeUp => 'Time is up';

  @override
  String get noteMatManagerTie => 'Tie: the mat manager decides';

  @override
  String get noteExtraTimeTie => 'Tie: the extra time decides';

  @override
  String noteWins(String name, String how, int red, int blue) {
    return '$name wins $how, $red to $blue';
  }

  @override
  String noteDraw(int red, int blue) {
    return 'Draw, $red to $blue';
  }

  @override
  String get howPoints => 'on points';

  @override
  String get howSuperiority => 'by superiority';

  @override
  String get howDisqualification => 'by disqualification';

  @override
  String get howWarnings => 'by warnings';

  @override
  String howFinish(String finish) {
    return 'by $finish';
  }

  @override
  String get howExtraTime => 'in the extra time';

  @override
  String get howMatManager => 'by the mat manager\'s decision';

  @override
  String get clockFinished => 'End';

  @override
  String get stripFinish => 'Finish';

  @override
  String get nextMatch => 'Next match';

  @override
  String get adjustClock => 'Adjust the clock';

  @override
  String get clockTapToAdjust => 'Clock stopped · tap to adjust';

  @override
  String clockAdjustNow(String clock) {
    return 'Adjust the clock, now $clock';
  }

  @override
  String get clockAdjustRules =>
      'Only with the clock stopped. It stays in the history.';

  @override
  String clockAdjustDone(String from, String to) {
    return 'Done · $from → $to';
  }

  @override
  String get bandMore => 'More: cancel the match';

  @override
  String get finishConfirmTitle => 'Finish the match?';

  @override
  String get finishConfirmNote => 'Afterwards only Correct changes it.';

  @override
  String finishConfirmWins(String name) {
    return 'Finish: $name wins';
  }

  @override
  String get finishConfirmBack => 'Back to the scoreboard';

  @override
  String get footerCallFighters => 'Call both to the mat';

  @override
  String footerLast(String what) {
    return 'Last: $what';
  }

  @override
  String footerLastPoint(int points, String reason, String name) {
    return '+$points $reason, $name';
  }

  @override
  String footerWinsIfFinish(String name, String how) {
    return '$name wins $how if you finish';
  }

  @override
  String get footerMissingPoint => 'A point missing from the end?';

  @override
  String get footerSaved => 'Match saved';

  @override
  String get footerQueued => 'It will be sent when the connection is back';

  @override
  String get correct => 'Correct';

  @override
  String warnSheetTitle(String name) {
    return 'Warnings for $name';
  }

  @override
  String get warnHintNone =>
      'Warning: pick the reason. It gives the rival no points.';

  @override
  String warnHintPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'It gives the rival $points points.',
      one: 'It gives the rival 1 point.',
    );
    return 'Warning: pick the reason. $_temp0';
  }

  @override
  String get warnHintDisqualifies =>
      'Warning: pick the reason. This one disqualifies.';

  @override
  String get warnOtherReason => 'Other reason…';

  @override
  String get warnOneHand => 'One-hand warning';

  @override
  String warnDisqualify(String name) {
    return 'Disqualify $name…';
  }

  @override
  String get flagShort => 'Warnings';

  @override
  String flagWarnings(String corner, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return 'Warnings of $corner: $_temp0';
  }

  @override
  String get clubLive => 'Live';

  @override
  String get clubEntries => 'Entries';

  @override
  String get clubResults => 'Results';

  @override
  String get liveTitle => 'Live';

  @override
  String get livePlayed => 'Played';

  @override
  String liveOf(int done, int all) {
    return '$done of $all';
  }

  @override
  String get liveEnd => 'Expected end';

  @override
  String get liveMatsInUse => 'Mats in use';

  @override
  String get liveUngrouped => 'Without a group';

  @override
  String get liveAssignMatManager => 'Assign a mat manager';

  @override
  String get liveReview => 'Review result';

  @override
  String get liveAssign => 'Assign';

  @override
  String get liveTimelineTitle => 'The day ahead';

  @override
  String get liveTimelineEmpty => 'No groups on any mat yet.';

  @override
  String liveTimelineMat(int mat, String stretches) {
    return 'Mat $mat: $stretches';
  }

  @override
  String liveTimelineStretch(int group, String from, String to, String state) {
    return 'group $group, $from to $to, $state';
  }

  @override
  String get liveStretchDone => 'played';

  @override
  String get liveStretchLive => 'under way';

  @override
  String get liveStretchTodo => 'to play';

  @override
  String get liveStateLive => 'Under way';

  @override
  String get liveStateReview => 'Stopped: review';

  @override
  String get liveStateNoMatManager => 'No mat manager';

  @override
  String get liveStateIdle => 'Free';

  @override
  String get liveStateDone => 'Done';

  @override
  String get liveGroup => 'Group';

  @override
  String liveGroupValue(int number, String category) {
    return 'Group $number, $category';
  }

  @override
  String liveGroupNumber(int number) {
    return 'Group $number';
  }

  @override
  String get liveTest => 'Test';

  @override
  String liveTestValue(String test, int number, int of) {
    return '$test, test $number of $of';
  }

  @override
  String get liveProgress => 'Progress';

  @override
  String get liveMatManager => 'Mat manager';

  @override
  String liveVs(String red, String blue) {
    return '$red against $blue';
  }

  @override
  String get liveNothingQueued => 'Nothing queued';

  @override
  String get liveNoGroupsHint => 'No groups. The next group may come here.';

  @override
  String get liveNoMatManagerHint =>
      'Nobody can referee here until you assign a mat manager.';

  @override
  String get liveSectionNext => 'Next';

  @override
  String get liveSectionMat => 'Whole mat';

  @override
  String liveStartedAtTime(String time) {
    return 'Started at $time';
  }

  @override
  String liveMatchesOf(int done, int all) {
    return '$done of $all matches';
  }

  @override
  String liveMatEnds(String time) {
    return 'Ends around $time';
  }

  @override
  String liveDoneNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It has finished its $count matches.',
      one: 'It has finished its only match.',
    );
    return '$_temp0';
  }

  @override
  String liveLastAt(String time) {
    return 'Last one at $time';
  }

  @override
  String get liveIdleNote =>
      'No match. Waiting for the mat manager to start the next one.';

  @override
  String liveMatManagerIs(String name) {
    return 'Mat manager: $name';
  }

  @override
  String get liveInReviewHint =>
      'A phone sent a result that differs from the server\'s. The mat waits until you decide which one stands.';

  @override
  String liveOpenBoard(int mat) {
    return 'Open mat $mat board';
  }

  @override
  String get settingsMissingTitle => 'Still to do before the day';

  @override
  String get settingsMissingCategories => 'Create the categories';

  @override
  String get settingsMissingCategoriesHint => 'Groups need categories';

  @override
  String get settingsMissingTests => 'Each category\'s tests';

  @override
  String settingsMissingTestsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories without tests',
      one: '1 category without tests',
    );
    return '$_temp0';
  }

  @override
  String get settingsMissingMatManagers => 'Mats with a mat manager';

  @override
  String get settingsMissingParticipants => 'Enter students';

  @override
  String get settingsMissingParticipantsHint => 'Nobody entered yet';

  @override
  String get settingsSectionEvent => 'Event';

  @override
  String get settingsSectionEventHint => 'Name, date, venue and format';

  @override
  String settingsSectionStaffHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people and the club',
      one: '1 person and the club',
      zero: 'Nobody yet',
    );
    return '$_temp0';
  }

  @override
  String settingsSectionCategoriesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
      zero: 'None yet',
    );
    return '$_temp0';
  }

  @override
  String settingsSectionTestsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tests and ties',
      one: '1 test and ties',
      zero: 'No tests: one match per pair',
    );
    return '$_temp0';
  }

  @override
  String settingsSectionOrganizationsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clubs',
      one: '1 club',
      zero: 'None yet',
    );
    return '$_temp0';
  }

  @override
  String get settingsSectionRulebookHint =>
      'The rulebook and documents of interest';

  @override
  String get settingsBackToIndex => 'Settings';

  @override
  String get settingsMissingOpen => 'Open';

  @override
  String get permissionPodiums => 'See the podiums of finished groups';

  @override
  String get podiumsTitle => 'Podiums';

  @override
  String get podiumsEmpty =>
      'No group has finished yet. They will show up here on their own, the latest on top.';

  @override
  String podiumGroup(String category, int number) {
    return '$category, group $number';
  }

  @override
  String podiumMatAt(int mat, String time) {
    return 'Mat $mat, finished at $time';
  }

  @override
  String podiumAt(String time) {
    return 'Finished at $time';
  }

  @override
  String get errorMedalsDelivered =>
      'This group\'s medals are handed out, so its result cannot change. If you must, undo «Handed out» in Podiums.';

  @override
  String get liveMedalsTitle => 'Medals to hand out';

  @override
  String get liveMedalsDeliver => 'Handed out';

  @override
  String get liveMedalsNotYet => 'Not yet';

  @override
  String get liveMedalsTieWaits => 'The mat manager still has to break a tie';

  @override
  String liveMedalsOpen(int count) {
    return 'See podiums and handed out ($count)';
  }

  @override
  String liveMedalsAllDone(int count) {
    return 'Medals: all handed out ($count)';
  }

  @override
  String get liveMedalsSeePodiums => 'See podiums';

  @override
  String podiumsCount(int pending, int done) {
    return '$pending to hand out · $done handed out';
  }

  @override
  String get podiumDeliver => 'Medals handed out';

  @override
  String get podiumDeliverAfterTie => 'Can be marked once the tie is decided';

  @override
  String podiumsDelivered(int count) {
    return 'Handed out ($count)';
  }

  @override
  String podiumDeliveredBy(String time, String who) {
    return 'Handed out at $time by $who';
  }

  @override
  String podiumDeliveredAt(String time) {
    return 'Handed out at $time';
  }

  @override
  String get podiumDeliveryPending =>
      'Handed out. Not sent yet: it goes when the connection is back.';

  @override
  String podiumDeliveredDone(String group) {
    return '$group: handed out';
  }

  @override
  String get podiumDeliverRefused =>
      'Could not mark it: the group may have changed. Have another look.';

  @override
  String get podiumsAllDelivered => 'All handed out';

  @override
  String get podiumsAllDeliveredHint =>
      'Groups that finish will show up here on their own.';

  @override
  String podiumUndoLabel(String group) {
    return 'Undo: $group';
  }

  @override
  String get podiumAwaitsMatManager =>
      'The mat manager still has to break a tie: do not hand out yet.';

  @override
  String get errorWildcardsOff =>
      'This event does not use wildcards: the club can turn them on in Settings.';

  @override
  String get groupingTabFree => 'No group';

  @override
  String get groupingTabDone => 'Groups made';

  @override
  String groupingFreeCount(int count) {
    return '$count without a group';
  }

  @override
  String groupingDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups made',
      one: '1 group made',
    );
    return '$_temp0';
  }

  @override
  String get groupingByAge => 'By age';

  @override
  String get columnStudent => 'Student';

  @override
  String get columnWeight => 'Weight';

  @override
  String get columnAge => 'Age';

  @override
  String sortedAscending(String column) {
    return '$column, lowest first. Tap to reverse';
  }

  @override
  String sortedDescending(String column) {
    return '$column, highest first. Tap to reverse';
  }

  @override
  String sortedAz(String column) {
    return '$column, A to Z. Tap to reverse';
  }

  @override
  String sortedZa(String column) {
    return '$column, Z to A. Tap to reverse';
  }

  @override
  String sortBy(String column) {
    return 'Sort by $column';
  }

  @override
  String get measureMissingShort => 'Missing';

  @override
  String participantInSlot(String name, int slot) {
    return '$name, in slot $slot';
  }

  @override
  String get draftOptions => 'Options';

  @override
  String get draftOptionsOpen => 'New group options';

  @override
  String get draftFold => 'Fold the new group';

  @override
  String draftOfSize(int size) {
    return 'of $size';
  }

  @override
  String get draftHowMany => 'How many per group';

  @override
  String get matLoad => 'to fight';

  @override
  String get matNoGroups => 'Out of use: takes no groups';

  @override
  String matManagerGroups(String matManager, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups',
      one: '1 group',
    );
    return '$matManager · $_temp0';
  }

  @override
  String createGroupMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more to create',
      one: '1 more to create',
    );
    return '$_temp0';
  }

  @override
  String get doneGroupNotStarted => 'Not started';

  @override
  String get doneGroupStarted => 'Matches started';

  @override
  String get doneGroupsNote =>
      'A group with matches started can no longer be undone here.';

  @override
  String get doneGroupsEmpty => 'This category has no groups yet.';

  @override
  String get chooseActionHint =>
      'Saved with the point: you will see it in «Last», in Recent actions and in the timeline.';

  @override
  String bandMatchShort(int match, int matches) {
    return 'Match $match/$matches';
  }

  @override
  String whatPointWhy(int points, String reason, String corner) {
    return '+$points $reason, $corner';
  }

  @override
  String get settingsSectionPodiums => 'Podiums and ties';

  @override
  String get settingsAboutPodiums =>
      'Who gets each medal and what happens when wins are level.';

  @override
  String podiumFirsts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count firsts',
      one: '1 first',
    );
    return '$_temp0';
  }

  @override
  String podiumSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
      zero: 'no second',
    );
    return '$_temp0';
  }

  @override
  String podiumThirds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count thirds',
      one: '1 third',
      zero: 'no third',
    );
    return '$_temp0';
  }

  @override
  String listTwo(String first, String last) {
    return '$first and $last';
  }

  @override
  String get podiumMedalsTitle => 'Medals in each group';

  @override
  String get podiumMedalsHint =>
      'Given in the order of the group\'s standings.';

  @override
  String get podiumFirstsLabel => 'Firsts';

  @override
  String get podiumSecondsLabel => 'Seconds';

  @override
  String get podiumThirdsLabel => 'Thirds';

  @override
  String podiumNobody(String metal) {
    return '$metal: nobody';
  }

  @override
  String podiumPlaces(String metal, String places) {
    return '$metal: $places in the standings';
  }

  @override
  String podiumPlaceRange(int from, int to) {
    return '$from to $to';
  }

  @override
  String podiumPlaceThe(int place) {
    return '$place';
  }

  @override
  String get podiumNoMedal => 'no medal';

  @override
  String podiumExample(String four, String three) {
    return 'A group of 4 ends as: $four. A group of 3: $three.';
  }

  @override
  String get podiumTieTitle => 'Ties in the standings';

  @override
  String get tieShare => 'They share the place';

  @override
  String get tieShareHint => 'Both end 2nd and the next one is 3rd.';

  @override
  String get tieCriteria => 'Break it with criteria';

  @override
  String get tieCriteriaHint => 'Applied in order until one is ahead.';

  @override
  String get tieMatch => 'Tiebreak match';

  @override
  String get tieMatchHint =>
      'A match between the tied is added on the same mat.';

  @override
  String get tieClub => 'The club decides';

  @override
  String get tieClubHint =>
      'Results flags the tie and the club picks the order.';

  @override
  String get criterionHeadToHead => 'Who won the match between them';

  @override
  String get criterionPoints => 'More points scored';

  @override
  String get criterionPointDiff => 'Better point difference';

  @override
  String get criterionFewerWarnings => 'Fewer warnings';

  @override
  String criterionUp(String name) {
    return 'Move up: $name';
  }

  @override
  String criterionRemove(String name) {
    return 'Remove: $name';
  }

  @override
  String get criterionAdd => 'Add criterion';

  @override
  String get tieStillTied => 'If still tied';

  @override
  String get podiumPerCategoryTitle => 'Per category';

  @override
  String get podiumPerCategoryBody =>
      'These apply to every category. A category can have its own: change it when editing it, in Categories.';

  @override
  String get podiumInvalid =>
      'Check the podium: it needs at least one first and at most 16 medals.';

  @override
  String get categoryMats => 'Mats';

  @override
  String get categoryMatsOwn => 'Each group on its mat';

  @override
  String get categoryMatsShared => 'Spread out';

  @override
  String get categoryMatsOwnHint =>
      'Each group fights all its matches on the mat it gets.';

  @override
  String get categoryMatsSharedHint =>
      'Spread out: its matches have no fixed mat and the first free mat takes them.';

  @override
  String get categoryMatsLater =>
      'A change only affects the groups made after it.';

  @override
  String get categoryPodium => 'Podium and ties';

  @override
  String get categoryPodiumEvent => 'The event\'s';

  @override
  String get categoryPodiumOwn => 'Its own';

  @override
  String get categoryRowMatsShared => 'Spread over the mats';

  @override
  String get categoryRowPodiumEvent => 'Event\'s podium';

  @override
  String categoryRowPodiumOwn(String summary) {
    return 'Own podium: $summary';
  }

  @override
  String get tiebreakMatchAdd => 'Add tiebreak match';

  @override
  String get tiebreakMatchAdded => 'Tiebreak match added to the mat';

  @override
  String get tiebreakMatchDue =>
      'There is a tie for a medal. It is broken by a match between them on the same mat.';

  @override
  String get tiebreakMatchRunning =>
      'The tiebreak match is on the mat: the place is settled when it ends.';

  @override
  String resultsGroup(int number) {
    return 'Group $number';
  }

  @override
  String resultsGroupOf(int number, String category) {
    return '$category, group $number';
  }

  @override
  String resultsGroupsDone(int done, int total) {
    return '$done of $total groups over';
  }

  @override
  String resultsGroupsDonePodium(int done, int total, String podium) {
    return '$done of $total groups over. Podium: $podium';
  }

  @override
  String get resultsStateDone => 'Over';

  @override
  String get resultsStateTie => 'Tie to settle';

  @override
  String resultsStateLive(int played, int matches) {
    return 'Under way: $played of $matches matches';
  }

  @override
  String get resultsStateTodo => 'Not started';

  @override
  String get resultsProvisional => 'Provisional: it may change';

  @override
  String get resultsNotStarted => 'No match fought yet.';

  @override
  String resultsTieDecide(String names, int place) {
    return '$names are still level after the tiebreaks. Choose who ends $place.';
  }

  @override
  String resultsTieMatch(String names, int place) {
    return '$names are level for place $place. A match between them on the same mat breaks it.';
  }

  @override
  String get tieAlertMatchTitle => 'Tiebreak match missing';

  @override
  String tieAlertPlace(String group, int place) {
    return '$group: place $place is not settled.';
  }

  @override
  String tieAlertWaits(String names) {
    return '$names. The group\'s medals are waiting.';
  }

  @override
  String get tieAlertDecide => 'Decide now';

  @override
  String tieDialogTitle(int number) {
    return 'Tie in group $number';
  }

  @override
  String get tieDialogLater => 'Decide later';

  @override
  String tiesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ties to settle',
      one: '1 tie to settle',
    );
    return '$_temp0';
  }

  @override
  String resultsTieDecideAction(int place) {
    return 'Settle place $place';
  }

  @override
  String get resultsNoGroupsTitle => 'No groups yet';

  @override
  String get resultsNoGroupsBody =>
      'Results show here once the groups are made and the first match is fought.';

  @override
  String get resultsNoGroupsAction => 'Make groups';

  @override
  String matManagerTitle(int mat) {
    return 'Mat manager of mat $mat';
  }

  @override
  String get matManagerHint =>
      'The mat manager opens the mat\'s screen and scores its matches.';

  @override
  String get matManagerHere => 'Manages this mat now';

  @override
  String matManagerFree(String user) {
    return '$user. No mat';
  }

  @override
  String matManagerUser(String user) {
    return 'Sign-in: $user';
  }

  @override
  String get matManagerNoName => 'No name given';

  @override
  String matManagerElsewhere(int mat) {
    return 'Manages mat $mat: it would be left without a mat manager';
  }

  @override
  String get matManagerNoneHint =>
      'Nobody can score on this mat until you choose someone';

  @override
  String addMatTitle(int mat) {
    return 'Add mat $mat';
  }

  @override
  String get addMatHint => 'It is added at the end. Who will lead it?';

  @override
  String get addMatLater => 'I\'ll decide later';

  @override
  String get addMatLaterHint => 'The mat is added without a lead';

  @override
  String get matQrTitle => 'No Brackety account?';

  @override
  String get matQrHint =>
      'Type their name and have them scan the QR with their phone. It only opens this event.';

  @override
  String get matQrNameExample => 'For example, Marta Gil';

  @override
  String get matQrCreate => 'Create QR access';

  @override
  String get matQrShort => 'QR';

  @override
  String get matManagerNone => 'No mat manager';

  @override
  String get importStepTemplate => 'Template';

  @override
  String get importStepUpload => 'Upload';

  @override
  String get importStepReview => 'Review';

  @override
  String importStepOf(int step, int total, String name) {
    return 'Step $step of $total: $name';
  }

  @override
  String get importTemplateTitle => 'Fill in the template';

  @override
  String get importTemplateBody =>
      'One row per student. Fill it in with your spreadsheet and save it as CSV, separated by semicolons.';

  @override
  String get importColColumn => 'Column';

  @override
  String get importColWhat => 'What goes in';

  @override
  String get importColExample => 'Example';

  @override
  String get importColRequired => 'Required';

  @override
  String get importColBirth => 'Day/month/year. Required';

  @override
  String get importColSex => 'Mujer or Hombre (M, H or F also work)';

  @override
  String get importColIfAsked => 'If the event asks for it';

  @override
  String get importColWeight =>
      'If the event asks for it. With a comma or a point';

  @override
  String get importColCategory => 'Optional: without it, the one for their age';

  @override
  String get importColFirstNameExample => 'Lucía';

  @override
  String get importColLastNameExample => 'García López';

  @override
  String get importColSexExample => 'Mujer';

  @override
  String get importColCategoryExample => '8-10 años';

  @override
  String get importAiTitle =>
      'Is the list in a PDF, a photo or another format?';

  @override
  String get importAiBody =>
      'You can ask the AI you use. Copy this text and paste it with your list: it will give the template back filled in. Check the result before uploading it.';

  @override
  String importAiPrompt(String header) {
    return 'Turn the list of students I attach (PDF, photo, Excel or text) into a CSV for Brackety.\nUse this exact header, separated by semicolons:\n$header\nRules:\n- One row per student, in the same order as the list.\n- fecha_nacimiento as dd/mm/yyyy.\n- sexo: Mujer or Hombre. If the list does not say, leave it empty: do not guess it from the name.\n- estatura_cm in centimetres and peso_kg in kilos with a decimal comma (27,5), only if they appear.\n- categoria empty, unless the list gives it.\n- Invent nothing: if a value is missing, leave the cell empty and tell me at the end which students lack data.\nGive me the CSV in a text block to copy, with nothing else inside.';
  }

  @override
  String get importAiCopy => 'Copy the text';

  @override
  String get importAiCopied => 'Text copied';

  @override
  String get importAiPrivacy =>
      'The list holds personal data, often of minors. Pasting it into an AI sends that data to that service: only use one your club may use with this data.';

  @override
  String get importTemplateDone => 'I have it filled in';

  @override
  String get liveSharedTitle => 'Spread matches';

  @override
  String liveSharedLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches left: the first free mat takes them',
      one: '1 match left: the first free mat takes it',
      zero: 'All fought',
    );
    return '$_temp0';
  }

  @override
  String get errorMatsShared =>
      'This category spreads its matches over the free mats: its groups do not choose a mat.';

  @override
  String get errorNoTiebreakDue =>
      'No tie in this group waits for a tiebreak match.';

  @override
  String get importPickCsv => 'Choose the CSV';

  @override
  String get importCsvBody =>
      'Fill in the template and save it as CSV (in Excel: File > Save as > CSV). It is read on this device and nothing is sent until you review it.';

  @override
  String importCsvRead(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students read from $file',
      one: '1 student read from $file',
    );
    return '$_temp0';
  }

  @override
  String importCsvErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fix these $count lines of the file and choose it again:',
      one: 'Fix this line of the file and choose it again:',
    );
    return '$_temp0';
  }

  @override
  String importCsvLine(int line, String problem) {
    return 'Line $line: $problem';
  }

  @override
  String get importCsvEmpty => 'the file is empty';

  @override
  String importCsvHeader(String header) {
    return 'the first row is not the template\'s ($header)';
  }

  @override
  String get importCsvExtra => 'it has more columns than the template';

  @override
  String importCsvSex(String value) {
    return 'sex «$value»: write Mujer or Hombre';
  }

  @override
  String importCsvHeight(String value) {
    return 'height «$value»: centimetres without decimals, like 128';
  }

  @override
  String importCsvWeight(String value) {
    return 'weight «$value»: kilos with a decimal comma, like 27,5';
  }

  @override
  String importReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review $count students',
      one: 'Review 1 student',
    );
    return '$_temp0';
  }

  @override
  String get importCheckError => 'The list could not be checked. Try again.';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get entriesSearch => 'Search by name';

  @override
  String get entriesRegister => 'Register';

  @override
  String get entriesMore => 'More actions';

  @override
  String get entriesImportCsv => 'Import from CSV';

  @override
  String get entriesExport => 'Export entries';

  @override
  String get entriesAll => 'All';

  @override
  String get entriesUngrouped => 'Not in a group';

  @override
  String get entriesMissing => 'Missing details';

  @override
  String get entriesAnyCategory => 'All categories';

  @override
  String get entriesAnyClub => 'All clubs';

  @override
  String get entriesNoMatch => 'Nobody matches the search or the filters.';

  @override
  String get entriesPick => 'Pick someone from the list to see their details.';

  @override
  String get entriesNoHeight => 'Height missing';

  @override
  String get entriesNoWeight => 'Weight missing';

  @override
  String entriesAge(int age) {
    return '$age years old';
  }

  @override
  String get entriesBirth => 'Birth date';

  @override
  String get entriesHeight => 'Height';

  @override
  String get entriesGroup => 'Group';

  @override
  String get entriesEdit => 'Edit details';

  @override
  String get entriesDelete => 'Remove entry';

  @override
  String get entriesDeleteBody =>
      'Their entry in this event is deleted. It cannot be undone.';

  @override
  String get entryStepPerson => 'Person';

  @override
  String get entryStepCompetition => 'Competition';

  @override
  String get entryStepConfirm => 'Confirm';

  @override
  String get entryNext => 'Next';

  @override
  String get entryBack => 'Back';

  @override
  String entryByAge(String category) {
    return 'By age it is $category.';
  }

  @override
  String get entryNoAgeCategory =>
      'No category covers their age: choose one by hand.';

  @override
  String entryConsent(String privacy) {
    return 'The registered person (or their mother, father or guardian if a minor) knows Brackety\'s $privacy and agrees that their data is kept to run the event.';
  }

  @override
  String get entryConsentRequired => 'Tick the box to register.';

  @override
  String get testRulebookHint =>
      'For this test only. Without one, the mat manager sees the general rulebook.';

  @override
  String get testRestTitle => 'Rest';

  @override
  String get testRest => 'Least rest (seconds)';

  @override
  String testRestHint(int seconds) {
    return 'The event\'s is $seconds s. It can change even with matches already played.';
  }

  @override
  String get testRestInvalid => 'Between 0 and 600 seconds';

  @override
  String get testWarningsTitle => 'Warnings';

  @override
  String get testOwnReasons => 'This test\'s own';

  @override
  String get testOwnReasonsOn => 'A list only for this test.';

  @override
  String get testOwnReasonsOff => 'The event\'s, at the top of Tests.';

  @override
  String get testReasons => 'Reasons';

  @override
  String get testRulebookTitle => 'Rulebook of the test';

  @override
  String get testRulebookAfterSave => 'Save the test to upload its rulebook.';

  @override
  String get rulebookNow => 'Now on your mat';

  @override
  String get rulebookGeneral => 'General rulebook';

  @override
  String get rulebookGeneralHint => 'For the tests without their own';

  @override
  String get rulebookLoading => 'Loading the rulebook…';

  @override
  String get rulebookRetry => 'Try again';

  @override
  String get rulebookUnreadable => 'This PDF cannot be shown';

  @override
  String get rulebookUnreadableHint =>
      'The file is damaged or protected. You can download it and open it with another app.';

  @override
  String get rulebookDownload => 'Download PDF';

  @override
  String get rulebookFullScreen => 'Open full screen';

  @override
  String get rulebookClose => 'Close the rulebook';

  @override
  String get rulebookSearch => 'Search the rulebook';

  @override
  String get rulebookSearchClose => 'Close search';

  @override
  String get rulebookPrevMatch => 'Previous result';

  @override
  String get rulebookNextMatch => 'Next result';

  @override
  String get rulebookNoMatches => 'No results';

  @override
  String rulebookPage(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get rulebookZoomIn => 'Zoom in';

  @override
  String get rulebookZoomOut => 'Zoom out';

  @override
  String get rulebookFitWidth => 'Fit to width';

  @override
  String get rulebookOutline => 'Contents';

  @override
  String get rulebookMore => 'More rulebook options';

  @override
  String rulebookMatches(int current, int total) {
    return '$current of $total';
  }

  @override
  String groupCreatedTitle(int number) {
    return 'Group $number created';
  }

  @override
  String groupCreatedPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get groupWaiting => 'To send';

  @override
  String get waitingGroupsTitle => 'To send';

  @override
  String waitingGroupsCount(int count) {
    return 'To send: $count';
  }

  @override
  String get waitingGroupsEmpty => 'No groups to send';

  @override
  String get waitingGroupsEmptyBody =>
      'The groups you make wait here until you send them to a mat.';

  @override
  String get waitingSharesMats => 'Its matches will go to the free mats.';

  @override
  String get sendGroup => 'Send';

  @override
  String sendGroupToMat(int number) {
    return 'Send to mat $number';
  }

  @override
  String get sendGroupsTo => 'Send to:';

  @override
  String sendAllGroups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send the $count groups',
      one: 'Send the group',
    );
    return '$_temp0';
  }

  @override
  String groupSentTo(int number, String mat) {
    return 'Group $number · $mat';
  }

  @override
  String get sendGroupsOffline => 'No connection: no group was sent.';

  @override
  String get sendGroupsError => 'The groups could not be sent.';

  @override
  String get errorGroupAlreadySent =>
      'One of those groups is already on a mat. The list has been refreshed.';

  @override
  String get groupCreatedWaits =>
      'It waits in \"To send\" until you send it to a mat';

  @override
  String phaseFinishWaitingGroups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups were never sent to a mat.',
      one: '1 group was never sent to a mat.',
    );
    return '$_temp0';
  }

  @override
  String groupCreatedLeft(int count, String category) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left without a group in $category.',
      one: '1 left without a group in $category.',
    );
    return '$_temp0';
  }

  @override
  String groupCreatedAllDone(String category) {
    return 'Everyone in $category has a group.';
  }

  @override
  String get groupCreatedNext => 'Create the next group';

  @override
  String get groupCreatedOtherCategory => 'Go to another category';

  @override
  String get clubMatLive => 'Live';

  @override
  String get clubMatWatchFull => 'Watch full screen';

  @override
  String get clubMatWaiting => 'Waiting for a match';

  @override
  String get clubMatWaitingBody =>
      'When the mat manager starts the next one, you will see it here live.';

  @override
  String clubMatLastFinished(String time) {
    return 'Last one finished at $time';
  }

  @override
  String clubMatDone(int number) {
    return 'Mat $number finished';
  }

  @override
  String clubMatDoneBody(String time) {
    return 'The last one finished at $time.';
  }

  @override
  String standingsTiesTitle(int count) {
    return 'Tie to decide ($count)';
  }

  @override
  String standingsInPlayTitle(int count) {
    return 'In play ($count)';
  }

  @override
  String standingsDoneTitle(int count) {
    return 'Finished ($count)';
  }

  @override
  String standingsAllDone(int mat) {
    return 'Every group on Mat $mat has finished';
  }

  @override
  String get standingsAllDoneBody =>
      'They are under «Finished», folded. Open it to see each podium.';

  @override
  String get watchLatest => 'Latest';

  @override
  String watchWaitingNext(String mat) {
    return 'Waiting for the next match on $mat. You will be told here when it starts.';
  }

  @override
  String watchNewMatch(String mat) {
    return 'Another match started on $mat';
  }

  @override
  String watchNewMatchWho(int group, String red, String blue) {
    return 'Group $group: $red against $blue';
  }

  @override
  String get watchNewMatchOpen => 'Watch the new match';

  @override
  String get watchStayHere => 'Stay here';

  @override
  String get notFoundTitle => 'This page does not exist';

  @override
  String notFoundBody(String path) {
    return 'The address $path leads to no screen. The link may be mistyped or the screen may have moved.';
  }

  @override
  String get notFoundToEvents => 'Go to My events';

  @override
  String get notFoundToStart => 'Go to the start';

  @override
  String setupLess(String label) {
    return 'Less: $label';
  }

  @override
  String setupMore(String label) {
    return 'More: $label';
  }

  @override
  String get setupNoDate => 'no date';

  @override
  String get setupClearDate => 'Clear the date';

  @override
  String get sportPickerTitle => 'Choose the sport';

  @override
  String get sportPickerChoose => 'Choose a sport';

  @override
  String get sportPickerSearch => 'Search sport by name';

  @override
  String get sportPickerFilters => 'Filters · coming soon';

  @override
  String sportPickerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sports',
      one: '1 sport',
    );
    return '$_temp0';
  }

  @override
  String get sportPickerSorted => 'A-Z';

  @override
  String get sportPickerRules => 'With its match rules';

  @override
  String get sportPickerEmpty => 'No sport with that name.';

  @override
  String get sportPickerMissingTitle => 'Your sport isn\'t listed?';

  @override
  String get sportPickerMissingBody =>
      'Create it with its rules and use it in your events.';

  @override
  String get sportPickerCreate => 'Create sport';

  @override
  String get sportPickerName => 'Sport name';

  @override
  String get errorSportNameTaken => 'There is already a sport with that name.';

  @override
  String get errorSportLimit => 'You reached the limit of sports of your own.';

  @override
  String get eventSeveralSports => 'Several sports in the same event';

  @override
  String get eventSeveralSportsHint =>
      'It can be changed while there are no groups.';

  @override
  String get errorSportsModeLocked =>
      'With groups made you can no longer change whether the event has one sport or several.';

  @override
  String get errorSportsModeOff =>
      'Turn on «Several sports in the same event» to pick a sport in each test.';

  @override
  String testLadderRow(int n) {
    return 'Warning $n';
  }

  @override
  String testLadderRowDisqualifies(int n) {
    return 'Warning $n: disqualifies';
  }

  @override
  String get testLadderGives => 'The opponent gets';

  @override
  String get testLadderAdd => 'Add warning';

  @override
  String get testLadderRemove => 'Remove the last one';

  @override
  String get testLadderLastDisqualifies => 'The last one disqualifies';

  @override
  String get testLadderRepeats =>
      'After the last one it starts over from the 1st.';

  @override
  String testLadderStepNone(int n) {
    return 'warning $n gives no points';
  }

  @override
  String testLadderStep(int n, int p) {
    return 'warning $n gives $p to the rival';
  }

  @override
  String testLadderDisqualifies(int n) {
    return 'warning $n disqualifies';
  }

  @override
  String testLadderSummary(String text) {
    return 'Summary: $text.';
  }

  @override
  String get testTiesTitle => 'Ties';

  @override
  String get testOwnTies => 'This test breaks ties its own way';

  @override
  String get testOwnTiesOff =>
      'As the event does. A category may have its own.';

  @override
  String get testOwnTiesOn =>
      'Only for the groups of this test; if the category has its own, the category rules.';

  @override
  String get errorTestSportLocked =>
      'With matches already played, the test cannot change sport. You can still edit it.';

  @override
  String get testsGeneralWarnings => 'General warnings';

  @override
  String get setupSport => 'Sport';

  @override
  String setupSportNoRules(String name) {
    return '$name (no rules yet)';
  }

  @override
  String get setupKindTitle => 'What are you organising?';

  @override
  String get setupKindHint =>
      'The rest comes in the next steps; everything can be changed later in Settings.';

  @override
  String get setupKindLeagueHint =>
      'Several phases adding up in one standings table.';

  @override
  String get setupLeagueTitle => 'The league';

  @override
  String get setupLeagueHint =>
      'Phases, their dates and sports come in the next step.';

  @override
  String get setupTournamentTitle => 'The tournament';

  @override
  String get setupDateTitle => 'Date and place';

  @override
  String get setupPhaseName => 'Phase name';

  @override
  String get setupDate => 'Date';

  @override
  String get setupPlace => 'Place';

  @override
  String get setupOptional => 'Optional';

  @override
  String get setupGlobalStandings => 'Overall standings';

  @override
  String get setupGlobalStandingsHint =>
      'Besides each category\'s, one with all together.';

  @override
  String get setupMedals => 'Medals and ties';

  @override
  String get setupChange => 'Change';

  @override
  String setupMedalsOwn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories with their own medals',
      one: '1 category with its own medals',
    );
    return '$_temp0';
  }

  @override
  String get setupDone => 'Done';

  @override
  String get setupMedalsByCategory => 'Categories with other medals';

  @override
  String get setupMedalsByCategoryHint =>
      'By default every category gives the same medals.';

  @override
  String get setupMedalsAsEvent => 'As the event';

  @override
  String get setupMatsKnown => 'I know now';

  @override
  String get setupMatsOnTheDay => 'On the day';

  @override
  String get setupPhasesTitle => 'Phases';

  @override
  String get setupPhasesHint =>
      'The first is created now; each of the others is prepared when its turn comes, with what you already know of it.';

  @override
  String get setupSameSport => 'Every phase in the same sport?';

  @override
  String get setupFirstPhaseSport => 'Phase 1 sport';

  @override
  String get setupPhaseCount => 'Number of phases';

  @override
  String setupPhaseN(int number) {
    return 'Phase $number';
  }

  @override
  String get setupMatsLabel => 'Mats (optional)';

  @override
  String setupAges(int min, int max) {
    return 'Ages $min to $max';
  }

  @override
  String setupAgesFrom(int min) {
    return 'Ages $min and over';
  }

  @override
  String get setupCategoriesTitle => 'Categories';

  @override
  String get setupCategoriesHint =>
      'Only names and ages. How each one competes (alone or in teams, groups, times) is each test\'s.';

  @override
  String get setupCategoriesEmpty =>
      'No categories yet: add at least one. If everyone goes together, one from 0 years up.';

  @override
  String get setupAgesInvalid => 'Ages between 0 and 120.';

  @override
  String get setupCategoryNameTaken =>
      'There is already a category with that name.';

  @override
  String get setupAgesNoTop => 'Empty: no top';

  @override
  String get testFormatTitle => 'How it is played';

  @override
  String get testFormatTeams => 'In teams';

  @override
  String get testTeamSize => 'People per team';

  @override
  String get testGroupsFrom => 'Groups of at least';

  @override
  String get testGroupsTo => 'Groups of at most';

  @override
  String get testReturnLegHint => 'Everyone against everyone twice.';

  @override
  String get testMatsTitle => 'Mats';

  @override
  String get testMatsOwn => 'A mat per group';

  @override
  String get testMatsShared => 'First free mat';

  @override
  String get testWildcards => 'Wildcards';

  @override
  String get testWildcardsHint =>
      'The helper may fill a group or a team with someone who already has one; their matches do not score for them. For the whole event.';

  @override
  String testTeamsOf(int count) {
    return 'Teams of $count';
  }

  @override
  String get testNoLimit => 'no limit';

  @override
  String get testPlaysTitle => 'Categories that play it';

  @override
  String get testPlaysNoCategories =>
      'No categories yet: add them in their step.';

  @override
  String testVariantOf(String summary) {
    return 'Variant: $summary';
  }

  @override
  String get testVariant => 'Variant';

  @override
  String testVariantTitle(String category) {
    return '$category variant';
  }

  @override
  String get testAsTheTest => 'As the test';

  @override
  String get testVariantEmptyHint => 'Empty: as the test';

  @override
  String get testVariantOwnActions => 'Its own actions';

  @override
  String get setupTemplateTitle => 'Add a test';

  @override
  String get setupTemplateHint =>
      'Start from a sport\'s rules and change them as you like.';

  @override
  String get setupTemplateNoRules => 'Rules pending: not usable yet';

  @override
  String setupTemplateRules(String length, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions',
      one: '1 action',
    );
    return '$length per match, $_temp0';
  }

  @override
  String get setupCopyFrom => 'Copy from another event or phase';

  @override
  String get setupCopyFromHint => 'For example, the Christmas Trophy tests.';

  @override
  String get setupBlankTest => 'Blank test';

  @override
  String get setupPointAction => 'Point';

  @override
  String setupCopyAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count',
      one: 'Add 1',
      zero: 'Add',
    );
    return '$_temp0';
  }

  @override
  String get setupCopyNoEvents => 'You run no other events yet.';

  @override
  String get setupCopyNoTests => 'This event has no tests.';

  @override
  String get setupTestsTitle => 'Tests';

  @override
  String get setupTestsHint =>
      'Each test says its rules, how its categories compete and each one\'s variant.';

  @override
  String get setupTestsEmpty => 'No tests yet: add at least one.';

  @override
  String get setupTestsEmptyPhase =>
      'No tests of its own: bring the previous phase\'s in «What comes along» or set them later in Settings.';

  @override
  String setupTestPlayedBy(String categories) {
    return 'Played by: $categories';
  }

  @override
  String get setupOrderTitle => 'Order in each category';

  @override
  String get setupOrder => 'Order';

  @override
  String get presetGroups => 'Group maker';

  @override
  String get presetMat => 'Mat manager';

  @override
  String get presetPodiums => 'Medal presenter';

  @override
  String get presetControl => 'Control desk';

  @override
  String get presetEntries => 'Entries and weigh-in';

  @override
  String get presetView => 'Only watch';

  @override
  String get personQrTitle => 'QR access';

  @override
  String get personInviteTitle => 'Invite to the team';

  @override
  String get personCreateQr => 'Create QR';

  @override
  String get personSendInvite => 'Send invitation';

  @override
  String get personByEmail => 'By email';

  @override
  String get personByQr => 'By QR';

  @override
  String get personQrHint =>
      'For someone without an account: they get in by scanning the QR, for this phase only.';

  @override
  String get personEmailHint =>
      'They get a link and sign in with their account or create one.';

  @override
  String get personEmail => 'Email';

  @override
  String get personEmailInvalid => 'Write a valid email.';

  @override
  String get personName => 'Name';

  @override
  String get personScope => 'For';

  @override
  String get personAllPhases => 'Every phase';

  @override
  String get personThisPhase => 'This phase only';

  @override
  String get personWhatTheyDo => 'What they may do';

  @override
  String get setupTeamTitle => 'Team';

  @override
  String get setupTeamHint =>
      'Helpers and mat managers, each with what they may do. You can add them later in Settings.';

  @override
  String get setupTeamEmpty => 'Nobody yet. Without a team, you do it all.';

  @override
  String get setupTeamQrLater => 'QR when created';

  @override
  String get setupTeamInviteLater => 'Invited when created';

  @override
  String setupRemovePerson(String name) {
    return 'Remove $name';
  }

  @override
  String get setupCreateQr => 'Create a QR access';

  @override
  String setupMatsAsBefore(int count) {
    return 'As before ($count)';
  }

  @override
  String get setupMatsOther => 'Another number';

  @override
  String get setupCarryTitle => 'What comes along';

  @override
  String get setupCarryHint =>
      'From the previous phase. What you leave behind can be set later in Settings.';

  @override
  String get setupCarryStaff => 'Team and permissions';

  @override
  String get setupCarryStaffHint =>
      'Except QR accesses and whoever was for that phase only.';

  @override
  String get setupMatsManagersTitle => 'Mats and managers';

  @override
  String get setupMatsManagersHint =>
      'Each phase can have more or fewer mats. You can change the manager later in Settings › Mats.';

  @override
  String get setupMatAsBefore => 'As in the phase before';

  @override
  String get setupMatChanged => 'Changed';

  @override
  String get setupMatNew => 'New in this phase';

  @override
  String setupMatTaken(String name, int number) {
    return '$name · Mat $number';
  }

  @override
  String get setupMatsNoStaff =>
      'You are not bringing the team of the phase before, so there is nobody to pick yet. Invite them in Settings › Team and pick the managers in Settings › Mats.';

  @override
  String get setupMatsNobodyCan =>
      'Nobody in the team you bring can run a mat. Give them «Run their mat» in Settings › Team and pick the managers in Settings › Mats.';

  @override
  String setupMatsSummary(int mats, int managed) {
    String _temp0 = intl.Intl.pluralLogic(
      mats,
      locale: localeName,
      other: '$mats mats',
      one: '1 mat',
    );
    return '$_temp0 · $managed with a manager';
  }

  @override
  String get setupCarryCategories => 'Categories';

  @override
  String get setupCarryCategoriesHint =>
      'The same in every phase. Without them, everyone in one.';

  @override
  String get setupCarryClubs => 'Clubs';

  @override
  String get setupCarryClubsHint => 'The clubs taking part.';

  @override
  String get setupCarryMeasures => 'Weight and height';

  @override
  String get setupCarryMeasuresHint => 'What is asked of each entrant.';

  @override
  String get setupCarryTests => 'Tests';

  @override
  String get setupCarryTestsHint => 'Off by default: each phase sets its own.';

  @override
  String get setupCarryTestsOwn => 'This phase already has its own.';

  @override
  String get setupEntriesTitle => 'Entries';

  @override
  String setupEntriesAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter all $count again',
      one: 'Enter 1 person again',
    );
    return '$_temp0';
  }

  @override
  String get setupEntriesAllHint =>
      'Everyone in the league, with their latest data.';

  @override
  String get setupEntriesSome => 'Choose who';

  @override
  String setupEntriesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chosen',
      one: '1 chosen',
      zero: 'Nobody chosen yet',
    );
    return '$_temp0';
  }

  @override
  String get setupEntriesChoose => 'Choose who';

  @override
  String get setupEntriesNone => 'Nobody yet';

  @override
  String get setupEntriesNoneHint => 'They are entered later from Entries.';

  @override
  String setupEntriesMinors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'There are $count minors',
      one: 'There is 1 minor',
    );
    return '$_temp0: their guardians must agree.';
  }

  @override
  String get setupEntriesEveryCategory => 'All';

  @override
  String setupEntriesMarkVisible(int count) {
    return 'Tick the $count in view';
  }

  @override
  String setupEntriesUnmarkVisible(int count) {
    return 'Untick the $count in view';
  }

  @override
  String get setupProblemName => 'The name is missing.';

  @override
  String get setupProblemDate => 'The date is missing.';

  @override
  String get setupProblemSport => 'The sport is missing.';

  @override
  String get setupProblemCategories => 'At least one category is missing.';

  @override
  String get setupProblemTests => 'At least one test is missing.';

  @override
  String setupWarnCategoryWithoutTests(String category) {
    return '$category plays no test.';
  }

  @override
  String setupWarnTestWithoutCategories(String test) {
    return 'Nobody plays $test.';
  }

  @override
  String get setupWarnNoMats =>
      'No mats yet: add them in Settings before the day.';

  @override
  String get setupReviewTitle => 'Review';

  @override
  String get setupReviewHint => 'Everything can be changed later in Settings.';

  @override
  String get setupNoName => 'No name';

  @override
  String setupReviewPhases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phases',
      one: '1 phase',
    );
    return '$_temp0; the first is created now';
  }

  @override
  String get setupEntriesAllShort => 'Everyone in the league';

  @override
  String get setupStepKind => 'Kind';

  @override
  String get setupStepEvent => 'Details';

  @override
  String get setupNewLeague => 'New league';

  @override
  String get setupNewTournament => 'New tournament';

  @override
  String setupPreparePhase(int number) {
    return 'Prepare phase $number';
  }

  @override
  String get setupDraftSaved => 'Draft saved: go on from My events.';

  @override
  String get setupOffline =>
      'No connection: nothing was created. Try again when the network is back.';

  @override
  String get setupFailed => 'It could not be created: nothing was saved.';

  @override
  String get setupSaveDraft => 'Save draft and leave';

  @override
  String get setupCreateTournament => 'Create tournament';

  @override
  String get setupPrepare => 'Prepare the phase';

  @override
  String get setupNext => 'Next';

  @override
  String get setupBack => 'Back';

  @override
  String setupStepOf(int number, int count, String name) {
    return 'Step $number of $count: $name';
  }

  @override
  String get draftsTitle => 'Drafts';

  @override
  String draftsSaved(String when) {
    return 'Saved on $when';
  }

  @override
  String get draftsDelete => 'Delete draft';

  @override
  String draftsDeleteConfirm(String title) {
    return 'Delete the draft «$title»? It cannot be undone.';
  }

  @override
  String get leagueClose => 'Close the league';

  @override
  String get leagueCloseConfirm =>
      'The league moves to Finished. Results can still be corrected, and it can be opened again from the league.';

  @override
  String get leagueClosed => 'League closed: it is in Finished.';

  @override
  String get homeBetweenPhases => 'Between phases';

  @override
  String get homeGoesOnQuestion => 'Does the league go on?';

  @override
  String get homeGoesOnHint =>
      'This league never said how many phases it has. If it goes on, prepare the next; if not, close it and it moves to Finished.';

  @override
  String homeGoesOnYes(int number) {
    return 'Yes, prepare phase $number';
  }

  @override
  String get homeGoesOnNo => 'No, close the league';

  @override
  String homePhaseOverOn(String date) {
    return 'Over on $date';
  }

  @override
  String homePhaseToPrepare(String date) {
    return '$date · to prepare';
  }

  @override
  String get leaguePlanCount => 'Number of phases';

  @override
  String get leaguePlanOpenHint =>
      'No fixed number: when each phase ends, the app asks whether the league goes on.';

  @override
  String get leaguePlanToPrepare => 'to prepare';

  @override
  String get leagueReopen => 'Open the league again';

  @override
  String get errorDraftTooBig => 'The draft is too big to save.';

  @override
  String get errorFormatDiffers =>
      'A category plays two tests with different formats: give both the same format.';

  @override
  String get errorOrderInvalid =>
      'The order of the tests does not match the category\'s tests. Open the event again and try again.';

  @override
  String get errorPhasesBelowPlayed =>
      'The league already has more phases than that.';

  @override
  String get errorPlanInvalid =>
      'A planned phase is repeated or beyond the number of phases.';

  @override
  String get errorStaffEmailRequired => 'A team member\'s email is missing.';

  @override
  String get errorStaffNameRequired => 'A QR team member\'s name is missing.';

  @override
  String get errorTooManyDrafts =>
      'You already have 20 drafts: delete one to save another.';

  @override
  String get errorUnknownCategory =>
      'One of the categories no longer exists or is repeated. Open the event again and try again.';

  @override
  String get settingsRulesInTests =>
      'Each test has its own length, points and gap: change them in Settings › Tests.';

  @override
  String get divisionTitle => 'Split by weight or height';

  @override
  String get divisionHint =>
      'As in any martial art: one category per class within these ages.';

  @override
  String get divisionNone => 'Don\'t split';

  @override
  String get divisionWeight => 'By weight';

  @override
  String get divisionHeight => 'By height';

  @override
  String divisionLimits(String unit) {
    return 'Limits in $unit';
  }

  @override
  String get divisionLimitsHint => 'Comma separated. E.g.: 30, 40, 50';

  @override
  String get divisionLimitsInvalid =>
      'Write numbers from 1 to 300, comma separated.';

  @override
  String get divisionOver => 'Over';

  @override
  String get divisionUpTo => 'Up to';

  @override
  String get divisionOpen => 'No limit';

  @override
  String get divisionEmptyClass => '«Over» must be below «Up to».';

  @override
  String get divisionNoLimits =>
      'Add at least one limit or choose «Don\'t split».';

  @override
  String get categoryNoTop => 'No top';

  @override
  String categoryAgesTaken(String ages) {
    return 'Already used: $ages';
  }

  @override
  String categoryClash(String name) {
    return 'Matches «$name». Change the ages or split by weight or height.';
  }

  @override
  String categoryAddSeveral(int count) {
    return 'Add $count categories';
  }

  @override
  String get setupSeveralTests => 'Several tests in the event';

  @override
  String setupSeveralTestsHint(String sport) {
    return 'For example, Tambo and Grappling on the same day. If not, every category plays $sport\'s rules and you skip the Tests step.';
  }

  @override
  String setupSportRules(String sport) {
    return 'Every category, with $sport\'s rules. Change them later in Settings › Tests.';
  }

  @override
  String get testMoreOptions => 'More options';

  @override
  String get testMoreOptionsHint =>
      'Groups, mats, tiebreaks, rest, warnings and rulebook';

  @override
  String get setupCopyPickEvent => 'From which event or phase?';

  @override
  String get setupCopyPickTests => 'Tick the tests to copy';

  @override
  String get setupTemplateBlankHint =>
      'You set the length and the actions that score.';

  @override
  String get categoryMoreFormat => 'Own length, teams, groups, mats and medals';

  @override
  String get categoryMorePodium => 'Own medals and ties';

  @override
  String get settingsMoreHint =>
      'Teams, superiority, least rest and attendance points';

  @override
  String get setupMoreHint => 'Medals, ties, weight and height';

  @override
  String get setupSaveDraftShort => 'Save draft';

  @override
  String get presetAdmin => 'Event administrator';

  @override
  String get presetAdminHint =>
      'Everything on the day but the staff and reopening';

  @override
  String get presetMatHint => 'Runs what is played on their mat';

  @override
  String get presetGroupsHint => 'Makes groups and teams; records weights';

  @override
  String get presetPodiumsHint => 'Sees and hands out the podiums';

  @override
  String get presetControlHint => 'Moves groups and resolves reviews';

  @override
  String get presetEntriesHint => 'Adds people and records weights and heights';

  @override
  String get presetViewHint => 'Sees groups, mats and results';

  @override
  String get presetCustom => 'Custom';

  @override
  String get presetCustomHint => 'Tick each permission yourself';

  @override
  String get presetLabel => 'Kind of helper';

  @override
  String get presetChoose => 'Choose what they will do';

  @override
  String get presetNoneYet =>
      'Choose what they will do to go on. Nothing is ticked by default.';

  @override
  String get presetCan => 'They will be able to';

  @override
  String get presetSomethingElse => 'Something else? Choose «Custom».';

  @override
  String get permissionsBefore => 'Before competing';

  @override
  String get permissionsOnMat => 'On the mat';

  @override
  String get permissionsDesk => 'Event desk';

  @override
  String get permissionsEnd => 'At the end';

  @override
  String get permissionsSensitive => 'Sensitive data';

  @override
  String get permissionMoveGroupsNeedsMat => 'First «Run their mat»';

  @override
  String get permissionViewIncluded =>
      'Comes with the panel, the reviews or the podiums';

  @override
  String get permissionPersonalDataNote => 'Birth dates and minors\' data';

  @override
  String get testChangeTitle => 'The test changes';

  @override
  String testChangeWhere(int test, int tests, int group) {
    return 'Test $test of $tests · Group $group';
  }

  @override
  String get testChangeSamePairs =>
      'The pairs repeat: it is another test, with other rules.';

  @override
  String get testChangeTime => 'Time';

  @override
  String get testChangeNoClock => 'No clock';

  @override
  String get testChangeWins => 'Wins';

  @override
  String testChangeWinsAt(int points) {
    return 'First to reach $points';
  }

  @override
  String get testChangeScores => 'Scores';

  @override
  String testChangeStart(String test) {
    return 'Start $test';
  }

  @override
  String get matTestsNow => 'Played now';

  @override
  String get matTestsAllDone => 'Every test played';

  @override
  String matTestStepDone(String test) {
    return 'Done: $test';
  }

  @override
  String matTestStepNow(String test) {
    return 'Now: $test';
  }

  @override
  String matTestStepLater(String test) {
    return 'Later: $test';
  }

  @override
  String get matTestChanged => 'The test has changed.';

  @override
  String matTestChangedText(String category, String test) {
    return '$category: $test is played now. The pairs repeat, with other rules.';
  }

  @override
  String get matTestChangedOk => 'Got it';

  @override
  String matNewTestTag(int group) {
    return 'New test for group $group';
  }

  @override
  String get standingsTapHint =>
      'Tap a student to see or add warnings and notes away from matches.';

  @override
  String get standingsOffMatchLegend => 'includes warnings away from matches';

  @override
  String get standingsNoteLegend => 'has a note';

  @override
  String remarksSplit(int inMatch, int offMatch) {
    return '$inMatch in matches · $offMatch away';
  }

  @override
  String remarksSplitMatch(int inMatch) {
    return '$inMatch in matches';
  }

  @override
  String get remarksNone => 'none';

  @override
  String get remarksAddWarning => 'Give a warning';

  @override
  String get remarksAddNote => 'Add a note';

  @override
  String get remarksHistory => 'Warnings and notes';

  @override
  String get remarksEmpty =>
      'No warnings or notes. Those of their matches will show here too.';

  @override
  String get remarksKindWarning => 'Warning · away from matches';

  @override
  String get remarksKindNote => 'Note';

  @override
  String remarksKindMatch(int match, String test) {
    return 'Warning · match $match · $test';
  }

  @override
  String remarksKindMatchNoTest(int match) {
    return 'Warning · match $match';
  }

  @override
  String get remarksOneHand => 'Warning for hitting with one hand';

  @override
  String get remarksFromMatch => 'removed from the match';

  @override
  String get remarksPending => 'Waiting to be sent';

  @override
  String get remarksRemove => 'Remove';

  @override
  String get remarksRemoveWarning =>
      'Remove this warning? It stops counting for the tiebreak; who removed it and when are kept.';

  @override
  String get remarksRemoveNote =>
      'Remove this note? Who removed it and when are kept.';

  @override
  String get remarksRemoved => 'Removed';

  @override
  String get remarksWarnTitle => 'Warning away from matches';

  @override
  String get remarksWarnHint =>
      'For the whole group, not one test. It counts for the «fewer warnings» tiebreak.';

  @override
  String get remarksReason => 'Reason';

  @override
  String get remarksOtherReason => 'Other reason (optional)';

  @override
  String get remarksOtherHint => 'Write the reason';

  @override
  String get remarksPickReason => 'Pick a reason or write another.';

  @override
  String remarksEffect(String name, int from, int to) {
    return '$name\'s warnings in the group: $from → $to.';
  }

  @override
  String get remarksNoteHint =>
      'It does not change the standings. The club and whoever can see this mat see it.';

  @override
  String get remarksNoteLabel => 'Note';

  @override
  String get remarksNoteEmpty => 'Write the note.';

  @override
  String get remarksSaveNote => 'Save note';

  @override
  String remarksWarned(String name) {
    return 'Warning given to $name';
  }

  @override
  String get remarksNoted => 'Note saved';

  @override
  String get remarksTieTitle => 'A tie changes.';

  @override
  String get remarksTieBody => 'The order has to be decided again.';

  @override
  String get remarksDecide => 'Decide the order';

  @override
  String get remarksReadOnlyTitle => 'Read only.';

  @override
  String get remarksReadOnly =>
      'The mat manager of this mat and the club give warnings and notes.';

  @override
  String get remarksOfflineTitle => 'No network.';

  @override
  String get remarksOffline =>
      'It is kept on this device and goes when the connection is back.';

  @override
  String get remarksErrorTitle => 'Could not save.';

  @override
  String get remarksError => 'Try again; what you picked is still here.';

  @override
  String remarksMeta(String time, String by) {
    return '$time · $by';
  }

  @override
  String get leagueSettingsTitle => 'League settings';

  @override
  String get leagueBackToLeague => 'Back to the league';

  @override
  String leagueKindSport(String sport) {
    return 'League by phases · $sport';
  }

  @override
  String leagueMeta(int phases, int played, int categories, int people) {
    String _temp0 = intl.Intl.pluralLogic(
      phases,
      locale: localeName,
      other: '$phases phases',
      one: '1 phase',
    );
    String _temp1 = intl.Intl.pluralLogic(
      categories,
      locale: localeName,
      other: '$categories categories',
      one: '1 category',
    );
    String _temp2 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people people',
      one: '1 person',
    );
    return '$_temp0 · $played played · $_temp1 · $_temp2';
  }

  @override
  String get leagueClosedChip => 'Closed · in Finished';

  @override
  String leaguePhaseTileDone(int count) {
    return 'Finished · $count';
  }

  @override
  String leaguePhaseTileLive(int count) {
    return 'On now · $count entered';
  }

  @override
  String leaguePhaseTileNext(int count) {
    return 'Next · $count entered';
  }

  @override
  String get leaguePhaseTilePlanned => 'Planned';

  @override
  String get leaguePhaseNoDate => 'No date';

  @override
  String leagueStepLiveTitle(int number) {
    return 'Phase $number is on today';
  }

  @override
  String get leagueStepLiveBody =>
      'The standings add each match when it ends. Follow the day from the phase panel.';

  @override
  String leagueStepOpenPanel(int number) {
    return 'Open the panel of phase $number';
  }

  @override
  String leagueStepOpenPhase(int number) {
    return 'Open phase $number';
  }

  @override
  String leagueStepComingTitle(int number, String date) {
    return 'Phase $number is on $date';
  }

  @override
  String leagueStepComingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entered.',
      one: '1 entered.',
      zero: 'Nobody entered yet.',
    );
    return '$_temp0 Finish setting up the phase (mats, staff, entries) from its panel.';
  }

  @override
  String leagueStepBetweenTitle(int number, String date) {
    return 'Phase $number ended on $date';
  }

  @override
  String leagueStepBetweenBody(int next) {
    return 'Prepare phase $next with what the league already knows: categories, staff, clubs and who enters again.';
  }

  @override
  String leagueStepOverTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count phases are over',
      one: 'The phase is over',
    );
    return '$_temp0';
  }

  @override
  String leagueStepOverBody(int done, int total) {
    return 'Hand out the league prizes by category, then close it. $done of $total categories handed out.';
  }

  @override
  String get leagueStepClosedTitle => 'League closed';

  @override
  String get leagueStepClosedBody =>
      'It stays in Finished. Results of any phase can still be corrected and the standings follow.';

  @override
  String get leagueDeliverPrizes => 'Hand out the prizes';

  @override
  String get leagueSeePrizes => 'See the prize handout';

  @override
  String get leagueStandingsTitle => 'Standings';

  @override
  String leagueStandingsAbout(int points) {
    return 'Sum of the phases: $points for attending plus the points of the matches.';
  }

  @override
  String get leagueDownload => 'Download';

  @override
  String leagueMedalsLine(String podium) {
    return 'Medals: $podium';
  }

  @override
  String get leaguePlace => 'Place';

  @override
  String get leaguePerson => 'Person';

  @override
  String get leagueWarningsColumn => 'Warnings';

  @override
  String get leagueTotal => 'Total';

  @override
  String leaguePhaseShort(int number) {
    return 'P$number';
  }

  @override
  String get leagueAbsent => 'Absent';

  @override
  String get leagueNoPointsYet => 'No points yet';

  @override
  String get leagueNoPointsYetBody =>
      'The standings show once the first match ends.';

  @override
  String get leagueStandingsLegend =>
      'Thick line: the podium cut. «–»: absent; «·»: not played yet. Tap a person for their record.';

  @override
  String leagueWarningsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String leagueDisqualifiedShort(int count) {
    return '$count disq.';
  }

  @override
  String get leagueSectionName => 'Name';

  @override
  String get leagueSectionPhases => 'Phases';

  @override
  String get leagueSectionAttendance => 'Points for attending';

  @override
  String get leagueSectionPodiums => 'Podiums and standings';

  @override
  String get leagueSectionDelivery => 'Prize handout';

  @override
  String get leagueSectionClose => 'Close the league';

  @override
  String get leagueGroupLeague => 'The league';

  @override
  String get leagueGroupStandings => 'Standings';

  @override
  String get leagueGroupPrizes => 'Prizes';

  @override
  String get leagueGroupEnd => 'End of the league';

  @override
  String get leagueAboutName =>
      'Shown in My events, on the league screen, in the standings and in downloads. Each phase has its own name in its settings.';

  @override
  String get leagueAboutPhases =>
      'How many phases the league has and what you know of those to come. Each phase is set up in full when prepared.';

  @override
  String get leagueAboutAttendance =>
      'What each person adds for coming to a phase, besides their matches. Changing them recalculates the standings.';

  @override
  String get leagueAboutPodiums =>
      'The medals the league gives at the end, on the sum of every phase.';

  @override
  String get leagueAboutDelivery =>
      'The final podium of each category, to mark them handed out.';

  @override
  String get leagueAboutClose =>
      'Moves it to Finished in My events. Results can still be corrected and it can be opened again.';

  @override
  String leagueHintPhases(int count, int played) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phases',
      one: '1 phase',
    );
    return '$_temp0: $played played';
  }

  @override
  String leagueHintAttendance(int points) {
    return '$points in each phase';
  }

  @override
  String leagueHintAttendanceOwn(int points, int count) {
    return '$points in each phase; $count with other points';
  }

  @override
  String leagueHintDelivery(int done, int total) {
    return '$done of $total categories handed out';
  }

  @override
  String get leagueHintDeliveryWaits => 'Opens when the last phase ends';

  @override
  String get leagueHintClose => 'Moves it to Finished; it can be reopened';

  @override
  String get leagueHintClosed => 'Closed; it can be reopened';

  @override
  String leaguePlayedPhase(int number) {
    return 'Phase $number · played';
  }

  @override
  String get leagueOpenItsPanel => 'Open its panel';

  @override
  String get leagueAttendanceAll => 'In every phase';

  @override
  String get leagueAttendanceRange => 'From 0 to 100.';

  @override
  String get leagueAttendanceOwnTitle => 'Phases with other points';

  @override
  String leagueAttendanceOwnHint(int points) {
    return 'In case a phase counts differently. The rest, $points.';
  }

  @override
  String get leagueAttendanceAsLeague => 'As the league';

  @override
  String leagueAttendanceOwn(int points) {
    return 'Own: $points';
  }

  @override
  String get leagueChange => 'Change';

  @override
  String get leagueDeliveryWhoTitle => 'Who can hand them out';

  @override
  String get leagueDeliveryWhoClub =>
      'The club, always. And helpers with the Podiums permission in the last phase (given in the phase settings › Staff).';

  @override
  String get leagueDeliveryOpens => 'Opens when the last phase ends';

  @override
  String get leagueDeliveryOpensHint =>
      'Each category can be handed out as soon as it ends in that phase, without waiting for the rest.';

  @override
  String get leagueOpenDelivery => 'Open the handout';

  @override
  String get leagueClosePlayed => 'Phases played';

  @override
  String get leagueCloseDelivered => 'Prizes handed out';

  @override
  String leagueOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String get leagueCloseNow => 'Close the league now';

  @override
  String leagueCloseUndelivered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories still to hand out.',
      one: '1 category still to hand out.',
    );
    return '$_temp0 You can close it anyway and hand them out later.';
  }

  @override
  String get leaguePrizesTitle => 'Prize handout';

  @override
  String leaguePrizesProgress(int done, int total) {
    return '$done of $total categories handed out';
  }

  @override
  String get leaguePrizesSub =>
      'Final league standings. Once handed out, a change in the podium is flagged.';

  @override
  String get leaguePrizesAllDone => 'All handed out';

  @override
  String get leaguePrizesAllDoneSub =>
      'You can close the league now; it can be reopened.';

  @override
  String leaguePrizesAll(int count) {
    return 'All ($count)';
  }

  @override
  String leaguePrizesTodo(int count) {
    return 'To hand out ($count)';
  }

  @override
  String leaguePrizesDone(int count) {
    return 'Handed out ($count)';
  }

  @override
  String get leaguePrizeDelivered => 'Handed out';

  @override
  String get leaguePrizeTodo => 'To hand out';

  @override
  String get leaguePrizeWaits => 'Still fighting';

  @override
  String get leaguePrizePending => 'Waiting to send';

  @override
  String get leaguePrizeMark => 'Mark handed out';

  @override
  String get leaguePrizeOpensLater => 'Opens when the category ends';

  @override
  String get leaguePrizeNoMedals => 'No medals: nobody has points.';

  @override
  String get leaguePrizeOffline =>
      'No network: it will go when the connection is back.';

  @override
  String leaguePrizeChanged(String before) {
    return 'The podium changed after handing out. Then it was: $before';
  }

  @override
  String get leaguePrizeEmpty => 'No categories with people in the league yet.';

  @override
  String leagueAttendanceInLeague(int points) {
    return 'Points for attending: $points. Changed in the league settings.';
  }

  @override
  String get leagueCannotOpen => 'You cannot see this league';

  @override
  String get leagueSeeRecord => 'See their record';

  @override
  String remarksKindOut(int match, String test) {
    return 'Disqualification · match $match · $test';
  }

  @override
  String remarksKindOutNoTest(int match) {
    return 'Disqualification · match $match';
  }

  @override
  String remarksAgainst(String rival) {
    return 'against $rival';
  }

  @override
  String remarksClock(String clock) {
    return 'clock $clock';
  }

  @override
  String get remarksOpenMatch => 'Opens the match';

  @override
  String groupRemarksTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Group warnings and notes · $count warnings',
      one: 'Group warnings and notes · 1 warning',
      zero: 'Group warnings and notes',
    );
    return '$_temp0';
  }

  @override
  String get groupRemarksEmpty =>
      'Nobody in this group has warnings, disqualifications or notes.';

  @override
  String resultsGroupWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
      zero: 'No warnings',
    );
    return '$_temp0';
  }

  @override
  String get resultsOpenGroup => 'See standings';

  @override
  String resultsPoints(int points) {
    return '$points pts';
  }

  @override
  String get resultsCloseGroup => 'Close the standings';

  @override
  String get standingsColLosses => 'L';

  @override
  String get standingsColLossesFull => 'Losses';

  @override
  String standingsLineCompetition(int wins, int losses, int warnings) {
    String _temp0 = intl.Intl.pluralLogic(
      wins,
      locale: localeName,
      other: '$wins wins',
      one: '1 win',
    );
    String _temp1 = intl.Intl.pluralLogic(
      losses,
      locale: localeName,
      other: '$losses losses',
      one: '1 loss',
    );
    String _temp2 = intl.Intl.pluralLogic(
      warnings,
      locale: localeName,
      other: '$warnings warnings',
      one: '1 warning',
    );
    return '$_temp0, $_temp1, $_temp2';
  }

  @override
  String get sheetNowNotStarted => 'Entered';

  @override
  String get sheetNowNotStartedHint => 'The event has not started yet.';

  @override
  String get sheetNowWaitingGroup => 'Waiting for a group';

  @override
  String get sheetNowWaitingGroupHint => 'Not in any group yet.';

  @override
  String get sheetNowLive => 'Playing now';

  @override
  String sheetNowLiveHint(String rival, String mat) {
    return 'Against $rival · $mat';
  }

  @override
  String get sheetNowQueued => 'In the queue';

  @override
  String sheetNowQueuedHint(String rival, String mat) {
    return 'Next: against $rival · $mat';
  }

  @override
  String sheetNowFinished(int place) {
    return 'Finished: $place in the group';
  }

  @override
  String get sheetNowFinishedHint => 'All their matches are played.';

  @override
  String sheetGroupTitle(int group, int place, int count) {
    return 'Group $group · $place of $count so far';
  }

  @override
  String sheetGroupTitleDone(int group, int place, int count) {
    return 'Group $group · finished $place of $count';
  }

  @override
  String sheetWinsLosses(int wins, int losses) {
    return '$wins won · $losses lost';
  }

  @override
  String get sheetOpenGroup => 'Open the group\'s sheet';

  @override
  String get sheetNoGroupTitle => 'No group yet';

  @override
  String get sheetNoGroupBody =>
      'Once in a group, their group, matches, warnings and place will show here.';

  @override
  String get sheetRemarksTitle => 'Warnings and notes';

  @override
  String get sheetRemarksNone => 'None.';

  @override
  String sheetRemarkWarning(String reason) {
    return 'Warning outside a match · $reason';
  }

  @override
  String sheetRemarkNote(String text) {
    return 'Note · $text';
  }

  @override
  String sheetPrize(String medal, int group) {
    return '$medal of group $group';
  }

  @override
  String sheetPrizeDelivered(String time, String who) {
    return 'Handed out at $time by $who';
  }

  @override
  String sheetPrizeDeliveredAt(String time) {
    return 'Handed out at $time';
  }

  @override
  String get sheetPrizeWaiting => 'Not handed out yet';

  @override
  String sheetMatchesTitle(int count) {
    return 'Matches ($count)';
  }

  @override
  String sheetMatchPending(String mat) {
    return 'Pending · $mat';
  }

  @override
  String sheetMatchLive(String mat) {
    return 'Playing · $mat';
  }

  @override
  String get sheetPaid => 'Paid';

  @override
  String get sheetPaidHint => 'Only the mark: the app takes no payment.';

  @override
  String sheetPaidBy(String who, String when) {
    return 'Changed by $who on $when';
  }

  @override
  String get sheetConsent => 'Guardian\'s consent';

  @override
  String get sheetConsentYes => 'Yes';

  @override
  String get sheetConsentMissing => 'Missing';

  @override
  String get sheetConsentAdult => 'Not needed (adult)';

  @override
  String get sheetLeagueTitle => 'In the league';

  @override
  String sheetLeaguePlace(int place, int total) {
    return '$place in the overall standings · $total points';
  }

  @override
  String sheetLeaguePhases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phases played',
      one: '1 phase played',
    );
    return '$_temp0';
  }

  @override
  String clubsEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entered',
      one: '1 entered',
      zero: 'No one entered',
    );
    return '$_temp0';
  }

  @override
  String get clubsStatEntered => 'entered';

  @override
  String get clubsStatCategories => 'categories';

  @override
  String get clubsStatWarned => 'with a warning';

  @override
  String get clubsDownload => 'Download list';

  @override
  String get clubsDownloadAll => 'Download every list';

  @override
  String get clubsDownloadPdf => 'PDF';

  @override
  String get clubsDownloadSheet => 'Spreadsheet';

  @override
  String clubsDownloadTitle(String club) {
    return 'List of $club';
  }

  @override
  String get clubsDownloadAllTitle => 'Lists by club';

  @override
  String get clubsAthletes => 'Entered';

  @override
  String get clubsAthletesHint =>
      'Each name opens their sheet, the same as in Entries.';

  @override
  String get clubsNoAthletes => 'This club has no one entered yet.';

  @override
  String get clubsGone => 'This club is no longer in the event.';

  @override
  String get clubsSaveNew => 'Add club';

  @override
  String get staffPageEmpty => 'Nobody on the staff yet. Add who helps you.';

  @override
  String get staffPageMatManagers => 'Mat managers';

  @override
  String get staffPageMatManagersHint => 'They run what is played on their mat';

  @override
  String get staffPageHelpers => 'Helpers';

  @override
  String get staffPageHelpersHint =>
      'They make groups, hand out prizes, keep control…';

  @override
  String get staffPagePending => 'Not in yet';

  @override
  String get staffPagePendingHint => 'They have not come in yet';

  @override
  String staffPageMat(int mat) {
    return 'Mat $mat';
  }

  @override
  String get staffPageNothingYet => 'Cannot do anything yet';

  @override
  String staffPageByEmail(String state) {
    return 'Email invitation · $state';
  }

  @override
  String get staffPageQrNotYet => 'QR access · not in yet';

  @override
  String get staffPageAdd => 'Add person';

  @override
  String staffPageEntersAccount(String username) {
    return 'Signs in with their account · $username';
  }

  @override
  String staffPageEntersQr(String signIn) {
    return 'Signs in with the club\'s QR · $signIn';
  }

  @override
  String get staffPageNameHelp => 'To recognise them in Staff and on the mats.';

  @override
  String staffPageSignedInAt(String time) {
    return 'Came in at $time.';
  }

  @override
  String get staffPageNotYet => 'Not in yet.';

  @override
  String get staffPageQrEnded => 'Can no longer sign in.';

  @override
  String get staffPageRenewTitle => 'New QR and password';

  @override
  String get staffPageRenewHint =>
      'If they lost their phone or password. It signs them out and shows a new QR, user and password.';

  @override
  String get staffPageRenew => 'Create new QR';

  @override
  String get staffPageEndHint =>
      'They will no longer be able to sign in and their session closes.';

  @override
  String get staffPageWhatTheyDo => 'What they do';

  @override
  String get staffPageWhatTheyDoHint =>
      'Choose their role: each one brings its permissions.';

  @override
  String get staffPageNewKindHint =>
      'Choose it now or change it later in Staff.';

  @override
  String get staffPageCan => 'What they may do';

  @override
  String staffPageCanHint(String kind) {
    return 'What “$kind” brings. You can adjust it by hand.';
  }

  @override
  String get staffPageCanCustom => 'Adjusted by hand: it matches no role.';

  @override
  String get staffPageCanNone =>
      'Choose what they do or tick what they may do.';

  @override
  String get staffPageRemove => 'Remove from staff';

  @override
  String staffPageRemoveConfirm(String name) {
    return '$name leaves this event\'s staff. You can add them again.';
  }

  @override
  String get staffPageHow => 'How they sign in';

  @override
  String get staffPageQrHint =>
      'For someone without an account: they scan the QR and get into this event only.';

  @override
  String get staffPageCredentialsTitle => 'If their session closes';

  @override
  String get staffPageCredentialsEnd =>
      'They get into this event only, while it lasts. Afterwards the access stops working.';

  @override
  String get staffPageDone => 'Done';

  @override
  String get sheetBackToEntries => 'Back to Entries';

  @override
  String get documentsTitle => 'Documents of interest';

  @override
  String get documentsHint =>
      'Other files useful for the event. Each with its name, what it is for and who can see it.';

  @override
  String get documentsRulebooks => 'Rulebooks';

  @override
  String get documentsNone => 'No documents yet.';

  @override
  String get documentAdd => 'Add document';

  @override
  String get documentEdit => 'Edit document';

  @override
  String get documentName => 'Name';

  @override
  String get documentNameRequired => 'Give the document a name';

  @override
  String get documentDescription => 'Description (optional)';

  @override
  String get documentWho => 'Who can see it';

  @override
  String get documentAll => 'All the staff';

  @override
  String get documentChooseFile => 'Choose PDF';

  @override
  String get documentFileRequired => 'Choose the document\'s PDF';

  @override
  String get documentSave => 'Save document';

  @override
  String get documentSaved => 'Document saved';

  @override
  String get documentFailed =>
      'The document could not be saved. Check the connection and try again.';

  @override
  String get documentUploadError =>
      'Could not upload: it must be a PDF of up to 10 MB.';

  @override
  String get eventTabDocuments => 'Documents';

  @override
  String get menuToggle => 'Show or hide the menu';

  @override
  String get settingsAboutMats =>
      'How many mats there are, who runs each and which are in use.';

  @override
  String settingsSectionMatsHint(int count, Object managed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mats',
      one: '1 mat',
    );
    return '$_temp0 · $managed with a manager';
  }

  @override
  String get eventFormat => 'Format';

  @override
  String get eventFormatGroups => 'Groups';

  @override
  String get eventFormatGroupsHint =>
      'Everyone against everyone inside each group.';

  @override
  String get eventFormatKnockout => 'Knockout';

  @override
  String get eventFormatKnockoutHint =>
      'Coming soon: a bracket with direct elimination.';

  @override
  String get settingsSectionPrizes => 'Prizes';

  @override
  String get settingsAboutPrizes =>
      'What is handed out, when, and in what order the person handing it sees it.';

  @override
  String get prizesHow => 'How they are handed out';

  @override
  String get prizesNone => 'No prizes';

  @override
  String get prizesNoneHint => 'No medals: they are hidden in the standings.';

  @override
  String get prizesByGroup => 'By group';

  @override
  String get prizesByGroupHint =>
      'Each group gives its medals by its standings.';

  @override
  String get prizesByStanding => 'By standings';

  @override
  String get prizesByStandingHint =>
      'Coming soon: medals by the category\'s standings.';

  @override
  String rulebookOfSport(String sport) {
    return 'Rulebook of $sport';
  }

  @override
  String get documentDescriptionTooLong =>
      'The description can be up to 300 characters.';

  @override
  String get measuresTitle => 'Weight and height';

  @override
  String get entriesNoSex => 'Sex missing';

  @override
  String levelBy(String measure) {
    return 'By $measure';
  }

  @override
  String get levelMeasureSex => 'sex';

  @override
  String get levelMeasureWeight => 'weight';

  @override
  String get levelMeasureHeight => 'height';

  @override
  String get levelAdd => 'Add level';

  @override
  String get levelsHint =>
      'Split the category in levels. Each level divides what comes out of the previous one.';

  @override
  String get levelsTree => 'Result';

  @override
  String get levelSplitBy => 'Split by';

  @override
  String get levelSexChip => 'Sex';

  @override
  String get levelWeightChip => 'Weight';

  @override
  String get levelHeightChip => 'Height';

  @override
  String get levelWeightNote =>
      'Weight is noted by whoever does check-in and weigh-in.';

  @override
  String get levelHeightNote =>
      'Height is noted by whoever does check-in and weigh-in.';

  @override
  String get levelBracketsWeight => 'Weight brackets';

  @override
  String get levelBracketsHeight => 'Height brackets';

  @override
  String get levelSameBrackets => 'The same brackets for male and female';

  @override
  String get levelBracketAdd => 'Add bracket';

  @override
  String get levelBracketsNote =>
      'The last bracket is always «Over…». Without the figure noted, the participant stays pending and joins no group.';

  @override
  String get levelRemove => 'Remove this level';

  @override
  String get levelInvalid => 'Type whole numbers from 1 to 300 only.';

  @override
  String get levelSexBoth => 'Male · Female';

  @override
  String levelClassUpTo(int limit, String unit) {
    return 'Up to $limit $unit';
  }

  @override
  String levelClassBetween(int over, int upTo, String unit) {
    return 'From $over to $upTo $unit';
  }

  @override
  String levelClassOver(int over, String unit) {
    return 'Over $over $unit';
  }

  @override
  String levelTreeTop(String name, String count) {
    return '$name · $count';
  }

  @override
  String get categoryAgesTitle => 'Ages';

  @override
  String get categoryWho => 'Who competes';

  @override
  String get categoryHow => 'How it competes';

  @override
  String get categoryDivisionsTitle => 'Divisions';

  @override
  String get categoryDivisionsHint =>
      'Inside these ages, outer first: sex, weight and height.';

  @override
  String get categorySexLevel => 'Sex';

  @override
  String get categorySexAll => 'Everyone';

  @override
  String get categorySplit => 'Split into several categories';

  @override
  String get categorySplitHint =>
      'Makes one category per combination: sex › weight › height.';

  @override
  String get categorySplitSex => 'Separate women and men';

  @override
  String get categorySplitWeight => 'Weight limits (kg)';

  @override
  String get categorySplitHeight => 'Height limits (cm)';

  @override
  String get categorySplitLimitsHint =>
      'Separated by commas: 30, 40 makes -30, -40 and +40.';

  @override
  String categorySplitCount(int count) {
    return '$count categories will be created';
  }

  @override
  String categorySplitNames(String first) {
    return 'They will be named «$first»…';
  }

  @override
  String get categoryDivisionWeightClass => 'Weight';

  @override
  String get categoryDivisionHeightClass => 'Height';

  @override
  String get categoryFormatTitle => 'Format';

  @override
  String get categoryFormatGroupsTitle => 'Groups';

  @override
  String get categoryFormatElimination => 'Knockout';

  @override
  String get categoryFormatEliminationSoon => 'Coming soon';

  @override
  String get categoryTestsTitle => 'Tests';

  @override
  String get categoryTestsNone =>
      'Competes on the event\'s own rules. Tests are chosen in Settings › Tests.';

  @override
  String categoryTestsPlays(String names) {
    return 'Plays: $names. Changed in Settings › Tests.';
  }

  @override
  String get categoryMatsTitle => 'Mats';

  @override
  String categoryEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enrolled',
      one: '1 enrolled',
      zero: 'No one enrolled',
    );
    return '$_temp0';
  }

  @override
  String get categoryFewEnrolled =>
      'Too few for a group: join this division with another or make the groups by hand.';

  @override
  String categoryBandTitle(int min, int max) {
    return '$min-$max years old';
  }

  @override
  String get entriesUnpaid => 'Not paid';

  @override
  String get prizesOrder => 'Order in Podiums';

  @override
  String get prizesOrderHint =>
      'How whoever hands out the medals sees the list. Helpers cannot change it.';

  @override
  String get prizesOrderLatest => 'Latest first';

  @override
  String get prizesOrderCategory => 'By category';

  @override
  String get testsTitleOne => 'Sport settings';

  @override
  String get settingsAboutTestsOne =>
      'The event\'s sport and everything about it. Changes apply to the matches that start from now on.';

  @override
  String settingsSectionTestsHintOne(String name) {
    return '$name and ties';
  }

  @override
  String get categoryPageAbout => 'Ages, divisions and how it competes.';

  @override
  String categoryAge(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String categoryAges(int min, int max) {
    return 'Ages $min-$max';
  }

  @override
  String categoryAgeLess(String end) {
    return 'One year less: $end';
  }

  @override
  String categoryAgeMore(String end) {
    return 'One year more: $end';
  }

  @override
  String categoryBornBetween(int min, int max, String from, String to) {
    return 'Those aged $min to $max on the day of the event: born from $from to $to.';
  }

  @override
  String get categoryTiesTitle => 'Ties';

  @override
  String get categoryTiesEvent => 'The event\'s';

  @override
  String get categoryTiesOwn => 'Its own';

  @override
  String get categoryTiesOwnHint => 'Only for this category.';

  @override
  String get categoryPrizesOwnHint => 'Only for this category.';

  @override
  String get categoryOneLeg => 'one leg';

  @override
  String categoryOwnSummary(String value) {
    return 'Its own: $value';
  }

  @override
  String categoryEventSummary(String value) {
    return 'As the event: $value';
  }

  @override
  String categoryTestsAbout(String name) {
    return 'Which tests $name plays.';
  }

  @override
  String categoryFormatAbout(String name) {
    return 'How those of $name face each other.';
  }

  @override
  String categoryMatsAbout(String name) {
    return 'Where $name is played.';
  }

  @override
  String categoryPrizesAbout(String name) {
    return 'Which medals $name gets.';
  }

  @override
  String categoryTiesAbout(String name) {
    return 'How a tie in $name\'s standings is broken.';
  }

  @override
  String get categoryTestsOrder => 'In the order they are played';

  @override
  String categoryTestUp(String test) {
    return 'Move $test up';
  }

  @override
  String categoryTestDown(String test) {
    return 'Move $test down';
  }

  @override
  String get categoryFormatOwn => 'This category\'s own';

  @override
  String get categoryFormatOwnHint => 'Groups or knockout, and of how many.';

  @override
  String get categoryFormatOwnTitle => 'Its own format';

  @override
  String get categoryFormatGroupsHint =>
      'Everyone plays everyone in each group.';

  @override
  String categoryMatchesBySize(int three, int four, int five) {
    return 'Group of 3: $three matches · of 4: $four · of 5: $five.';
  }

  @override
  String get categoryAsEvent => 'As the event';

  @override
  String categoryRowAges(int min, int max) {
    return 'Ages $min to $max';
  }

  @override
  String categoryRowTests(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tests',
      one: '1 test',
      zero: 'no tests',
    );
    return '$_temp0';
  }

  @override
  String get categoryRowGroups => 'groups';

  @override
  String get categoryTestAsIs => 'As the test';

  @override
  String get categoryTestOwn => 'With a variant';

  @override
  String get eventModeTitle => 'What the event is like';

  @override
  String get eventFormatAbout =>
      'How participants face each other. Each category can have its own.';

  @override
  String get rulebookPerTestLater =>
      'When you add a test, it shows here to upload its rulebook.';

  @override
  String documentSeenBy(String who) {
    return 'Seen by: $who';
  }

  @override
  String get documentEditShort => 'Edit';

  @override
  String get testLadderDisqualification => 'Disqualification';

  @override
  String testLadderLess(int n) {
    return 'Warning $n: one point less';
  }

  @override
  String testLadderMore(int n) {
    return 'Warning $n: one point more';
  }

  @override
  String get testReasonsEvent => 'The sport\'s';

  @override
  String get testIndividualHint => 'Each participant on their own.';

  @override
  String get testTeamsHint => 'Teams of a fixed number of people.';

  @override
  String get testTeamsOnly => 'Only with “Teams”.';

  @override
  String get testPageAbout =>
      'Everything about this test on one page. Changes apply to the matches that start from now on: those already started keep their rules.';

  @override
  String get testPlaysElsewhere =>
      'Which categories play it is chosen in each category (Categories › How it competes › Tests).';

  @override
  String get testWarningsAbout =>
      'What each warning a participant gets means in this test.';

  @override
  String get testTiebreakAdd => 'Add tiebreaker';

  @override
  String get matsRowEmpty => 'No groups';

  @override
  String get matsRowDisabled => 'No new groups while out of use';

  @override
  String matsRowGroups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups',
      one: '1 group',
    );
    return '$_temp0';
  }

  @override
  String get matsRowLive => 'playing';

  @override
  String get matsRowOff => 'Out of use';

  @override
  String get matsRowByQr => 'New person by QR…';

  @override
  String get matsRowsNote =>
      'A mat out of use gets no new groups or shared matches. “Move groups between mats” stays in Live.';

  @override
  String get documentNew => 'New document';

  @override
  String get documentsTrail => 'Rulebook and documents';

  @override
  String get documentPageAbout =>
      'A file with its name, what it is for and who can see it.';

  @override
  String get documentFileCard => 'File';

  @override
  String get documentFileHint => 'PDF up to 10 MB';

  @override
  String get documentChangeFile => 'Change file';

  @override
  String get documentNameCard => 'Name and purpose';

  @override
  String get documentNameHint =>
      'The one the staff sees in their list of documents.';

  @override
  String get documentDescriptionHint => 'Optional. One sentence is enough.';

  @override
  String get documentWhoHint =>
      'The club always sees it. Tick the rest of the staff who need it.';

  @override
  String get prizesOrderLatestHint =>
      'The group that finishes goes to the top.';

  @override
  String get prizesOrderCategoryHint => 'In the categories\' order.';

  @override
  String get prizesPerCategory => 'By category';

  @override
  String get prizesPerCategoryHint =>
      'All follow the event unless you change them.';

  @override
  String get prizesCategoryOwn => 'Its own';

  @override
  String get prizesCategoryAsEvent => 'As the event';

  @override
  String get staffNewAbout =>
      'By email if they have an account; by QR if they help without one.';

  @override
  String get staffQrAbout =>
      'Show them this code: they get in without signing up.';

  @override
  String get staffPersonAbout => 'Their role and what they may do.';

  @override
  String get clubAbout => 'Their entrants and their list.';

  @override
  String get tieCriteriaTitle => 'Criteria, in order';

  @override
  String criterionDown(String name) {
    return 'Move “$name” down';
  }

  @override
  String get rulebookGeneralAbout => 'The rules common to the whole event.';

  @override
  String get clubsEntrantWaiting => 'waiting';

  @override
  String clubsEntrantPlaying(int position) {
    return 'in place $position';
  }

  @override
  String clubsEntrantFinished(int position) {
    return 'finished in place $position';
  }

  @override
  String get clubsEntrantDisqualified => 'Disqualified in a match';

  @override
  String categoryRowMats(int count, String mats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mats $mats',
      one: 'Mat $mats',
    );
    return '$_temp0';
  }

  @override
  String get testReasonsAlsoGeneral => 'Also show the general ones';

  @override
  String get reportTitle => 'Report a problem';

  @override
  String get reportWhat => 'What happened?';

  @override
  String get reportEvent => 'Which event?';

  @override
  String get reportEventRequired => 'Choose the event.';

  @override
  String get reportNoEvents =>
      'You have no events. Choose “Something doesn\'t work”.';

  @override
  String get reportReason => 'In a few words';

  @override
  String get reportReasonRequired => 'Write in a few words what happened.';

  @override
  String get reportDescription => 'Tell us the details';

  @override
  String get reportDescriptionHint =>
      'What you were doing, on which screen and what you expected. Leave out other people\'s data unless it is needed.';

  @override
  String get reportDescriptionRequired =>
      'Tell us what you were doing and what happened.';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportSent => 'Report sent.';

  @override
  String get reportSentHint => 'See how it is going in “Your reports”.';

  @override
  String get reportNotSent => 'Not sent.';

  @override
  String get reportOffline =>
      'No connection. What you wrote is still here: try again.';

  @override
  String get reportsMine => 'Your reports';

  @override
  String get reportsMineEmpty =>
      'Here you will see how each report you send is going.';

  @override
  String get reportToday => 'Today';

  @override
  String get eventBlockedTag => 'Blocked';

  @override
  String get eventBlockedTitle => 'Event blocked.';

  @override
  String get eventBlockedBand =>
      'Brackety is reviewing it: you can look at it but change nothing.';

  @override
  String get homeBlockedNote =>
      'Brackety is reviewing it. You can look at it but change nothing.';

  @override
  String get homeSeeEvent => 'See the event';

  @override
  String eventBlockedPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions wait',
      one: '1 action waits',
    );
    return '$_temp0 on this device.';
  }

  @override
  String get eventBlockedPendingHint =>
      'What was entered without network is sent once it is unblocked. Do not sign out.';
}
