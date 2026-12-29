// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get eventReset => 'Start the event again from the package';

  @override
  String get eventResetTitle => 'Start the event again?';

  @override
  String eventResetBody(String package, String word) {
    return 'Everything done is deleted (groups, teams, matches, scores, setting changes and added entries) and $package is loaded again. Accounts and passwords stay. Everyone will have to reload the page. It cannot be undone: type $word to confirm.';
  }

  @override
  String get eventResetDone => 'Event started again from the package.';

  @override
  String get controlMenu => 'Change';

  @override
  String get controlDone => 'Done';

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
  String get controlEnableMat => 'Enable mat';

  @override
  String eventMatDisabled(int number) {
    return 'Mat $number: out of use';
  }

  @override
  String get controlDisableMat => 'Disable mat';

  @override
  String controlDisableMatTitle(int number) {
    return 'Disable mat $number?';
  }

  @override
  String get controlDisableMatBody =>
      'Choose the mat for each group with pending matches (Automatic: the one that finishes first). Team matches are shared among the other mats. To use it again, \"Enable mat\" gives it back its mat manager.';

  @override
  String get controlMatAutomatic => 'Automatic';

  @override
  String get controlPickMat => 'To which mat?';

  @override
  String get controlNoOtherMat => 'No other mat is in use.';

  @override
  String get controlNoMatManager => 'no mat manager';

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
    return '$red against $blue may start although someone has not rested. It is recorded.';
  }

  @override
  String get controlConfirm => 'Yes, allow';

  @override
  String get controlMoveGroup => 'Move the group to another mat';

  @override
  String get controlReorder => 'Change the order';

  @override
  String get controlReorderHint =>
      'Drag to order the pending matches. The played ones do not change.';

  @override
  String get controlTeams => 'Teams';

  @override
  String controlTeamTitle(int number, String category) {
    return 'Team $number · $category';
  }

  @override
  String controlTeamInGroup(int number) {
    return 'in group $number, not started';
  }

  @override
  String controlTeamGroupStarted(int number) {
    return 'group $number started: it no longer changes';
  }

  @override
  String get controlMoveMember => 'Move a participant to another team';

  @override
  String get controlMoveMemberWho => 'Who changes?';

  @override
  String get controlMoveMemberTo => 'To which team?';

  @override
  String get appTitle => 'Brackety Admin';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navConnection => 'Connection';

  @override
  String get dashboardTitle => 'Superadmin dashboard';

  @override
  String get navDesignSystem => 'Design';

  @override
  String get dsTitle => 'Design system';

  @override
  String get dsIntro =>
      'Debug builds only. Everything below uses the real theme in the chosen mode.';

  @override
  String get dsModeLight => 'Light';

  @override
  String get dsModeDark => 'Dark';

  @override
  String dsTextScale(int percent) {
    return 'Text at $percent %';
  }

  @override
  String get dsColors => 'Colors';

  @override
  String get dsStatusColors => 'Status';

  @override
  String get dsCompetitorColors => 'Competitor colors';

  @override
  String get dsContrastHint =>
      'AA: normal text (≥ 4.5). AA large: large text only (≥ 3). ✗: not for text.';

  @override
  String get dsContrastLarge => 'AA large';

  @override
  String get dsTypography => 'Typography';

  @override
  String get dsTypeSample => 'Sample league 2027 · 0123456789';

  @override
  String get dsSpacing => 'Spacing';

  @override
  String get dsRadius => 'Radius';

  @override
  String get dsComponents => 'Components';

  @override
  String get dsTonal => 'Sign up';

  @override
  String get dsMore => 'See more';

  @override
  String get dsDisabled => 'Disabled';

  @override
  String get dsFieldLabel => 'Club name';

  @override
  String get dsFieldHint => 'Sample Sports Club';

  @override
  String get dsFieldError => 'Required field';

  @override
  String get dsNotifications => 'Notifications';

  @override
  String get dsCategoryKids => 'Kids';

  @override
  String get dsCategoryCadet => 'Cadet';

  @override
  String get dsCategorySenior => 'Senior';

  @override
  String get dsCardTitle => 'Sample league 2027';

  @override
  String get dsCardSubtitle => '3 phases · 120 entries';

  @override
  String get dsPaid => 'Paid';

  @override
  String get dsPending => 'Pending';

  @override
  String get dsRejected => 'Rejected';

  @override
  String get dsSamples => 'Samples';

  @override
  String get dsScoreboard => 'Scoreboard';

  @override
  String get dsColorA => 'Color A';

  @override
  String get dsColorB => 'Color B';

  @override
  String dsPenalties(int count) {
    return 'Penalties: $count';
  }

  @override
  String get dsStandings => 'Standings';

  @override
  String get dsPosition => 'Pos.';

  @override
  String get dsCompetitor => 'Competitor';

  @override
  String get dsWins => 'W';

  @override
  String get dsLosses => 'L';

  @override
  String get dsPoints => 'Pts';

  @override
  String get navLocks => 'Locks';

  @override
  String get navDebug => 'Scenarios';

  @override
  String get debugTitle => 'Debug scenarios';

  @override
  String get debugScenarios => 'Scenarios';

  @override
  String get debugScenariosHint =>
      'Loading one wipes every piece of data and leaves the scenario\'s, today or on a simulated day.';

  @override
  String get debugGroupCompetition => 'Competition';

  @override
  String get debugGroupAccounts => 'Accounts and access';

  @override
  String get debugGroupOther => 'Other';

  @override
  String get debugLoad => 'Load';

  @override
  String debugLoadTitle(String name) {
    return 'Load “$name”?';
  }

  @override
  String get debugWipeWarning =>
      'Every piece of debug data goes: accounts, events and sessions. Saved copies stay.';

  @override
  String debugTypeName(String name) {
    return 'Type “$name” to confirm';
  }

  @override
  String get debugOnToday => 'Today';

  @override
  String debugOnDay(String date) {
    return 'On $date';
  }

  @override
  String debugLoaded(String name) {
    return 'Scenario “$name” loaded';
  }

  @override
  String get debugGone => 'It no longer exists: reload the page';

  @override
  String debugScenarioNow(String name) {
    return 'Scenario: $name';
  }

  @override
  String debugRealDay(String date) {
    return 'today, $date';
  }

  @override
  String debugSimulatedDay(String date) {
    return 'simulated day: $date';
  }

  @override
  String get debugMoveDay => 'Change the day';

  @override
  String get debugBackToToday => 'Back to today';

  @override
  String get debugCopies => 'Copies';

  @override
  String get debugCopiesHint =>
      'Save the current state to repeat a test without setting it up again.';

  @override
  String get debugCopyName => 'Copy name';

  @override
  String get debugCopyNameInvalid =>
      'Lowercase letters, digits and _ (up to 40)';

  @override
  String debugCopySaved(String name) {
    return 'Copy “$name” saved';
  }

  @override
  String get debugRestore => 'Restore';

  @override
  String debugRestoreTitle(String name) {
    return 'Restore “$name”?';
  }

  @override
  String debugRestored(String name) {
    return 'Copy “$name” restored';
  }

  @override
  String get debugDeleteCopy => 'Delete copy';

  @override
  String debugDeleteTitle(String name) {
    return 'Delete the copy “$name”?';
  }

  @override
  String get debugDeleteBody =>
      'The current data does not change; only the copy goes.';

  @override
  String debugCopyDeleted(String name) {
    return 'Copy “$name” deleted';
  }

  @override
  String get navOrganizers => 'Organizers';

  @override
  String get logout => 'Sign out';

  @override
  String get refresh => 'Refresh';

  @override
  String get noServer => 'Cannot reach the server.';

  @override
  String get unexpectedError => 'Something went wrong. Try again.';

  @override
  String get adminNotConfigured =>
      'Superadmin access is not configured on this server.';

  @override
  String get adminAccessDenied =>
      'Access denied: the admin only works through its protected host (Cloudflare Access).';

  @override
  String tooManyRequests(int seconds) {
    return 'Too many requests. Wait $seconds s and try again.';
  }

  @override
  String get tooManyRequestsWait =>
      'Too many requests. Wait a moment and try again.';

  @override
  String get loginTitle => 'Superadmin sign-in';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get fieldRequired => 'Required field';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginInvalid => 'Wrong email or password.';

  @override
  String loginLocked(String lockId) {
    return 'Too many failed attempts: access locked for 15 minutes (lock $lockId).';
  }

  @override
  String get sessionExpired => 'Your session has expired. Sign in again.';

  @override
  String get locksTitle => 'Active locks';

  @override
  String get locksEmpty => 'No active locks.';

  @override
  String get lockColumnId => 'Lock';

  @override
  String get lockColumnType => 'Type';

  @override
  String get lockColumnWho => 'Who';

  @override
  String get lockColumnTimeLeft => 'Time left';

  @override
  String get lockTypeEmail => 'Email';

  @override
  String get lockTypeIp => 'IP';

  @override
  String get lockTypeAdmin => 'Superadmin';

  @override
  String get lockUnknownEmail => 'Email without account';

  @override
  String lockMinutesLeft(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min left',
      one: '1 min left',
    );
    return '$_temp0';
  }

  @override
  String lockUntil(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'until $timeString';
  }

  @override
  String get lockExpired => 'Expired';

  @override
  String get lockRevoke => 'Revoke';

  @override
  String lockRevokeTitle(String lockId) {
    return 'Revoke lock $lockId?';
  }

  @override
  String get lockRevokeBody =>
      'Its failed attempts are cleared and signing in works again right away.';

  @override
  String lockRevoked(String lockId) {
    return 'Lock $lockId revoked.';
  }

  @override
  String get lockAlreadyExpired =>
      'That lock had already expired. List refreshed.';

  @override
  String get organizersTitle => 'Organizers';

  @override
  String get organizerFilterPending => 'Pending';

  @override
  String get organizerFilterValidated => 'Validated';

  @override
  String get organizerFilterAll => 'All';

  @override
  String get organizersEmptyPending => 'No organizers waiting for validation.';

  @override
  String get organizersEmpty => 'No organizers.';

  @override
  String get organizerColumnName => 'Organization';

  @override
  String get organizerColumnTaxId => 'CIF';

  @override
  String get organizerColumnType => 'Type';

  @override
  String get organizerColumnEmail => 'Email';

  @override
  String get organizerColumnCreated => 'Joined';

  @override
  String get organizerColumnState => 'State';

  @override
  String get organizerNoData => 'No data';

  @override
  String get organizerNoTaxId => '—';

  @override
  String organizerTaxId(String taxId) {
    return 'CIF: $taxId';
  }

  @override
  String organizerDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String organizerCreated(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Joined: $dateString';
  }

  @override
  String get organizerClub => 'Club';

  @override
  String get organizerExternalEntity => 'External entity';

  @override
  String get organizerPending => 'Pending';

  @override
  String get organizerValidated => 'Validated';

  @override
  String get organizerValidate => 'Validate';

  @override
  String organizerValidateTitle(String name) {
    return 'Validate $name?';
  }

  @override
  String get organizerValidateBody =>
      'They will be able to publish events. The first time they are validated, they get an email telling them.';

  @override
  String organizerValidatedDone(String name) {
    return '$name validated.';
  }

  @override
  String get organizerNotFound =>
      'That organizer no longer exists or is no longer an organizer. List refreshed.';

  @override
  String get navEvents => 'Events';

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventsEmpty => 'No events yet.';

  @override
  String get eventColumnName => 'Event';

  @override
  String get eventColumnDate => 'Date';

  @override
  String get eventColumnOwner => 'Owner';

  @override
  String get eventColumnMats => 'Mats';

  @override
  String get eventColumnEntries => 'Entries';

  @override
  String get eventColumnGroups => 'Groups';

  @override
  String get eventColumnMatches => 'Matches fought';

  @override
  String eventDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String eventMatchesProgress(int finished, int total) {
    return '$finished of $total';
  }

  @override
  String eventCounts(int entries, int groups, int finished, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries entries',
      one: '1 entry',
    );
    String _temp1 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups',
      one: '1 group',
    );
    return '$_temp0, $_temp1, $finished of $total matches fought';
  }

  @override
  String eventsPageOf(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get eventsPrevious => 'Previous';

  @override
  String get eventsNext => 'Next';

  @override
  String get eventBack => 'Back to the events';

  @override
  String get eventMats => 'Mats';

  @override
  String eventMatNoMatManager(int number) {
    return 'Mat $number: no mat manager';
  }

  @override
  String eventMatManager(int number, String matManager) {
    return 'Mat $number: $matManager';
  }

  @override
  String get eventGroups => 'Groups';

  @override
  String get eventNoGroups => 'No groups yet.';

  @override
  String groupTitle(int number, String category) {
    return 'Group $number, $category';
  }

  @override
  String groupMat(int number) {
    return 'Mat $number';
  }

  @override
  String get groupPool => 'Teams: free mats';

  @override
  String matchTeam(int number) {
    return 'Team $number';
  }

  @override
  String get matchPending => 'Pending';

  @override
  String get matchInProgress => 'In progress';

  @override
  String get matchFinished => 'Finished';

  @override
  String get matchInReview => 'In review';

  @override
  String get matchReset => 'Restart';

  @override
  String matchResetTitle(int order) {
    return 'Restart match $order?';
  }

  @override
  String get matchResetBody =>
      'All its actions are deleted and it is pending again, as if it had never started. The mat manager sees it when their board refreshes.';

  @override
  String get matchResetDone => 'Match restarted.';

  @override
  String get groupDissolve => 'Undo group';

  @override
  String groupDissolveTitle(int number) {
    return 'Undo group $number?';
  }

  @override
  String get groupDissolveBody =>
      'The group and its matches are deleted, the fought ones too. Its members are without a group again and the helper can group them anew.';

  @override
  String groupDissolved(int number) {
    return 'Group $number undone.';
  }

  @override
  String get competitionClear => 'Clear the competition';

  @override
  String competitionClearTitle(String name) {
    return 'Clear the competition of $name?';
  }

  @override
  String get competitionClearBody =>
      'Every group, match, score and team is deleted. The settings, mats, mat managers and entries stay. It cannot be undone.';

  @override
  String competitionCleared(int groups, int teams) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups',
      one: '1 group',
    );
    String _temp1 = intl.Intl.pluralLogic(
      teams,
      locale: localeName,
      other: '$teams teams',
      one: '1 team',
    );
    return 'Competition cleared: $_temp0 and $_temp1 deleted.';
  }

  @override
  String get eventForceFinish => 'Force finish';

  @override
  String eventForceFinishTitle(String name) {
    return 'Force $name to finish?';
  }

  @override
  String get eventForceFinishBody =>
      'It finishes even with matches in progress or in review: they stay as they are, unplayed. Nobody can score or change anything until the club reopens it.';

  @override
  String get eventForceFinished => 'Force finished; it stays in the audit log.';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get reasonHelper => 'Only you see it: it stays in the audit.';

  @override
  String typeToConfirm(String name) {
    return 'Type \"$name\" to confirm';
  }

  @override
  String get eventChanged =>
      'The event changed meanwhile; it has been reloaded.';

  @override
  String metricsAt(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Data as of $timeString';
  }

  @override
  String get metricsUsers => 'Users';

  @override
  String get metricsActiveAccounts => 'Active accounts';

  @override
  String get metricsNewLast7Days => 'New in 7 days';

  @override
  String get metricsUnverified => 'Email not verified';

  @override
  String get metricsPendingDeletion => 'Awaiting deletion';

  @override
  String get metricsOrganizersPending => 'Organizers to validate';

  @override
  String get metricsActiveSessions => 'Open sessions';

  @override
  String get metricsActiveLocks => 'Active locks';

  @override
  String get metricsProfiles => 'Profiles';

  @override
  String get metricsClubs => 'Clubs';

  @override
  String get metricsEntities => 'External entities';

  @override
  String get metricsHelpers => 'Helpers';

  @override
  String get metricsStudents => 'Students';

  @override
  String get metricsExternals => 'Externals';

  @override
  String get metricsEvents => 'Events';

  @override
  String get metricsEventsTotal => 'Events';

  @override
  String get metricsUpcoming => 'Today or later';

  @override
  String get metricsEntries => 'Entries';

  @override
  String get metricsImports => 'Imports in 7 days';

  @override
  String get metricsImported => 'Imported in 7 days';

  @override
  String get metricsActivity => 'Activity';

  @override
  String get metricsMatchesFinished => 'Matches finished in 24 h';

  @override
  String get metricsScoreboardActions => 'Scoreboard actions in 24 h';

  @override
  String get metricsGroupsCreated => 'Groups created in 24 h';

  @override
  String get metricsInProgress => 'Matches in progress now';

  @override
  String get metricsInReview => 'Matches in review';

  @override
  String get metricsInReviewNote => 'The club has to review them';

  @override
  String get metricsServer => 'Server';

  @override
  String get metricsServerErrors => 'API 5xx errors';

  @override
  String metricsSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Since the start: $dateString';
  }

  @override
  String get metricsServerErrorsNote => 'Check the API logs';

  @override
  String get navUsers => 'Users';

  @override
  String get usersTitle => 'Users';

  @override
  String get usersSearch => 'Search by email or organization';

  @override
  String get usersEmpty => 'No account matches.';

  @override
  String get userColumnEmail => 'Email';

  @override
  String get userColumnOrganization => 'Organization';

  @override
  String get userColumnProfiles => 'Profiles';

  @override
  String get userColumnCreated => 'Signed up';

  @override
  String get userColumnState => 'State';

  @override
  String get userProfileClub => 'Club';

  @override
  String get userProfileEntity => 'External entity';

  @override
  String get userProfileHelper => 'Helper';

  @override
  String get userProfileStudent => 'Student';

  @override
  String get userProfileExternal => 'External';

  @override
  String get userStateActive => 'Active';

  @override
  String get userStateUnverified => 'Email not verified';

  @override
  String get userStateSuspended => 'Suspended';

  @override
  String get userStateDeleted => 'Deleted, awaiting purge';

  @override
  String userDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get userBack => 'Back to the users';

  @override
  String get userSignInMethods => 'Sign-in';

  @override
  String get userPassword => 'Password';

  @override
  String get userLastSignIn => 'Last session';

  @override
  String get userNever => 'Never';

  @override
  String get userOwnedEvents => 'Own events';

  @override
  String get userStaffEvents => 'Events helping at';

  @override
  String get userSuspendedSince => 'Suspended since';

  @override
  String get userDeletesOn => 'Deleted for good on';

  @override
  String get userSuspend => 'Suspend';

  @override
  String userSuspendTitle(String email) {
    return 'Suspend $email?';
  }

  @override
  String get userSuspendBody =>
      'All its sessions close at once and it cannot sign in until you lift the suspension. Its data and events stay.';

  @override
  String get userSuspended => 'Account suspended.';

  @override
  String get userUnsuspend => 'Lift the suspension';

  @override
  String userUnsuspendTitle(String email) {
    return 'Lift the suspension of $email?';
  }

  @override
  String get userUnsuspendBody => 'It can sign in again as before.';

  @override
  String get userUnsuspended => 'Suspension lifted.';

  @override
  String get userDelete => 'Delete the account';

  @override
  String userDeleteTitle(String email) {
    return 'Delete the account $email?';
  }

  @override
  String get userDeleteBody =>
      'The same deletion the user can ask for: it is signed out, emailed, and deleted for good after 30 days. Until then it can restore it by signing in. An owner of events cannot be deleted.';

  @override
  String userDeleted(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Account deleted. It goes for good on $dateString.';
  }

  @override
  String get userOwnsEvents =>
      'This account owns events: hand them over or delete them first.';

  @override
  String get userChanged =>
      'The account changed meanwhile; it has been reloaded.';

  @override
  String teamWithMembers(int number, String members) {
    return 'Team $number ($members)';
  }

  @override
  String ghostName(String name) {
    return '$name · wildcard';
  }

  @override
  String get planEmpty => 'Nothing pending';

  @override
  String planSummary(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending matches, the first at $time',
      one: '1 pending match, starting at $time',
    );
    return '$_temp0';
  }

  @override
  String get planHint =>
      'Expected order of the recommended matches if everything goes to plan (each match at its full time plus the changeover). Times are estimates.';

  @override
  String groupCreatedBy(String name) {
    return 'Made by $name';
  }

  @override
  String get userSupportLabel => 'Support';

  @override
  String get userSupportYes => 'Yes: sees the Connection screen in the app';

  @override
  String get userSupportEnable => 'Enable support';

  @override
  String get userSupportDisable => 'Disable support';

  @override
  String userSupportEnableTitle(String email) {
    return 'Enable support for $email';
  }

  @override
  String get userSupportEnableBody =>
      'They will see the Connection screen in the app\'s settings (server, version and day). Only for whoever gives support: customers never see it.';

  @override
  String userSupportDisableTitle(String email) {
    return 'Disable support for $email';
  }

  @override
  String get userSupportDisableBody =>
      'They will no longer see the Connection screen in the app.';

  @override
  String get userSupportEnabled => 'Support enabled';

  @override
  String get userSupportDisabled => 'Support disabled';

  @override
  String get importTitle => 'Import event';

  @override
  String get importGiveTitle => 'Give an event';

  @override
  String get importClose => 'Close';

  @override
  String get importIntro =>
      'Creates a new event in a club\'s account with the setup of an exported package. Nobody comes with it.';

  @override
  String get importFile => 'Event file';

  @override
  String get importChooseFile => 'Choose file (.brackety or .zip)';

  @override
  String get importChangeFile => 'Change file';

  @override
  String get importFileInvalid =>
      'This file is not a Brackety package. Export the event again with «Export package».';

  @override
  String get importComes => 'What comes';

  @override
  String get importStays => 'What stays out';

  @override
  String importCategories(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories: $names',
      one: '1 category: $names',
      zero: 'No categories',
    );
    return '$_temp0';
  }

  @override
  String importTests(int count, int rulebooks) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tests, $rulebooks with rulebook',
      one: '1 test, $rulebooks with rulebook',
      zero: 'No tests',
    );
    return '$_temp0';
  }

  @override
  String importMats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mats, no manager',
      one: '1 mat, no manager',
    );
    return '$_temp0';
  }

  @override
  String get importRules => 'Scoring, warnings and podiums';

  @override
  String get importRulebook => 'Event rulebook';

  @override
  String importParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String importStaff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff members',
      one: '1 staff member',
    );
    return '$_temp0';
  }

  @override
  String importClubs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clubs',
      one: '1 club',
    );
    return '$_temp0';
  }

  @override
  String get importResults => 'Groups and results';

  @override
  String get importRulebookMissing => 'Event rulebook: not included';

  @override
  String get importAccount => 'Club account';

  @override
  String get importSearchHint => 'Search by email or club name';

  @override
  String get importOnlyClubs => 'Only club accounts are shown';

  @override
  String get importNoClubs => 'No club account matches.';

  @override
  String get importChangeAccount => 'Change account';

  @override
  String get importName => 'Name';

  @override
  String get importChooseDate => 'Choose date';

  @override
  String importDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get importMissing =>
      'Choose the file, the account, the name and the date to go on.';

  @override
  String get importCancel => 'Cancel';

  @override
  String get importCreate => 'Create event';

  @override
  String importCreateFor(String email) {
    return 'Create event in $email';
  }

  @override
  String get importCreating => 'Creating…';

  @override
  String importDone(String email) {
    return 'Event created in $email\'s account';
  }

  @override
  String importDoneDetail(String name, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '«$name», $dateString. It has no participants or staff: the club adds them in the app.';
  }

  @override
  String get importDoneRulebook =>
      'The event rulebook was not in the file: the club can upload it in the app.';

  @override
  String get importSeeEvent => 'See the event';

  @override
  String get importAnother => 'Import another';

  @override
  String get userGiveEvent => 'Give an event';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsEmpty => 'No reports here.';

  @override
  String get reportFilterOpen => 'Open';

  @override
  String get reportFilterInReview => 'In review';

  @override
  String get reportFilterClosed => 'Closed';

  @override
  String get reportFilterAll => 'All';

  @override
  String get reportType => 'Type';

  @override
  String get reportAuthor => 'Author';

  @override
  String get reportNoAuthor => 'Deleted account';

  @override
  String get reportEvent => 'Event';

  @override
  String get reportNoEvent => 'Deleted event';

  @override
  String get reportSent => 'Sent';

  @override
  String get reportStatus => 'State';

  @override
  String get reportNotes => 'Notes';

  @override
  String get reportNotesHint => 'Only you see them. The author sees the state.';

  @override
  String get reportSave => 'Save changes';

  @override
  String get reportSaved => 'Changes saved.';

  @override
  String get reportGone => 'This report no longer exists.';

  @override
  String reportDate(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString, $timeString';
  }

  @override
  String get eventColumnState => 'State';

  @override
  String get eventStateNotStarted => 'Not started';

  @override
  String get eventStateInProgress => 'In progress';

  @override
  String get eventStateFinished => 'Finished';

  @override
  String get eventStateBlocked => 'Blocked';

  @override
  String eventStateDeleted(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Deleted for good on $dateString';
  }

  @override
  String eventEntriesInMats(int entries, int mats) {
    String _temp0 = intl.Intl.pluralLogic(
      mats,
      locale: localeName,
      other: '$mats mats',
      one: '1 mat',
    );
    return '$entries, on $_temp0';
  }

  @override
  String get eventCuts => 'Changes that cut the event short';

  @override
  String eventBlockedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Blocked since $dateString.';
  }

  @override
  String get eventBlockedBody => 'The club and its team can only look at it.';

  @override
  String eventDeletedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Deleted. It goes for good on $dateString.';
  }

  @override
  String get eventDeletedBody =>
      'Nobody else sees it. Until that day you can restore it with all its data.';

  @override
  String get eventBlock => 'Block';

  @override
  String eventBlockTitle(Object name) {
    return 'Block $name?';
  }

  @override
  String get eventBlockBody =>
      'The club and its team can see it but change nothing, not even the scoreboard. Its owner gets an email, without the reason.';

  @override
  String get eventBlockDone => 'Event blocked.';

  @override
  String get eventBlockFailed => 'It was not blocked.';

  @override
  String get eventUnblock => 'Unblock';

  @override
  String eventUnblockTitle(Object name) {
    return 'Unblock $name?';
  }

  @override
  String get eventUnblockBody =>
      'The club and its team can change it again. Its owner gets an email, without the reason.';

  @override
  String get eventUnblockDone => 'Event unblocked.';

  @override
  String get eventUnblockFailed => 'It was not unblocked.';

  @override
  String get eventDelete => 'Delete the event';

  @override
  String eventDeleteTitle(Object name) {
    return 'Delete $name?';
  }

  @override
  String get eventDeleteBody =>
      'It disappears for the club and its team at once. After 30 days it goes for good, with its entries and results. Until then you can restore it. Its owner gets an email, without the reason.';

  @override
  String get eventDeleteDone => 'Event deleted.';

  @override
  String get eventDeleteFailed => 'It was not deleted.';

  @override
  String get eventRestore => 'Restore the event';

  @override
  String eventRestoreTitle(Object name) {
    return 'Restore $name?';
  }

  @override
  String get eventRestoreBody =>
      'The club and its team see it again with all its data. Its owner gets an email, without the reason.';

  @override
  String get eventRestoreDone => 'Event restored.';

  @override
  String get eventRestoreFailed => 'It was not restored.';

  @override
  String get eventPhaseTaken =>
      'The league already has another phase with that number. Delete that one first to restore this one.';

  @override
  String get eventOwnerDeleted => 'Its owner\'s account is deleted.';

  @override
  String get eventChange => 'Correct its data';

  @override
  String get eventChangeSave => 'Save changes';

  @override
  String get eventChangeDone => 'Changes saved.';

  @override
  String get eventChangeFailed => 'The changes were not saved.';

  @override
  String get eventChangeInvalid =>
      'That account cannot have events: choose another active club account.';

  @override
  String get eventDateLocked =>
      'It cannot change: there are groups already, and everyone\'s age depends on it.';

  @override
  String get eventOwnerChange => 'It changes owner.';

  @override
  String eventOwnerChangeBody(Object old) {
    return '$old no longer sees the event.';
  }

  @override
  String get eventOwnerChangeLeague => 'The whole league changes owner.';

  @override
  String eventOwnerChangeLeagueBody(Object league, Object next, Object old) {
    return 'Every phase of $league goes to $next, and $old no longer sees them.';
  }
}
