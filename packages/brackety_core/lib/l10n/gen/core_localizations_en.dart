// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class CoreLocalizationsEn extends CoreLocalizations {
  CoreLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String appVersionBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get connectionTitle => 'Connection';

  @override
  String get connectionServer => 'Server';

  @override
  String get connectionStatusOk => 'Connected';

  @override
  String get connectionStatusError => 'Cannot reach the server';

  @override
  String connectionServerToday(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Server date: $dateString';
  }

  @override
  String get debugNoScenario => 'no scenario';

  @override
  String debugSimulatedDate(String date) {
    return '$date (simulated)';
  }

  @override
  String get retry => 'Retry';

  @override
  String get licenses => 'Software licenses';

  @override
  String get closeNotice => 'Close notice';

  @override
  String get cancel => 'Cancel';

  @override
  String get saved => 'Saved';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get loadError => 'Could not load. Check the connection.';

  @override
  String get updateTitle => 'A new version of Brackety is out';

  @override
  String get updateBody => 'Update to keep going. It takes a few seconds.';

  @override
  String get updateButton => 'Update';

  @override
  String get updateWaiting =>
      'A new version is out: you can update as soon as the pending actions are sent.';

  @override
  String get changelogTitle => 'Changes';

  @override
  String get changelogMenu => 'Changes (debug)';

  @override
  String get changelogSearch => 'Search the changes';

  @override
  String get changelogClear => 'Clear the search';

  @override
  String changelogCount(int shown, int total) {
    return '$shown of $total changes';
  }

  @override
  String get changelogNoMatch => 'No change has all those words.';

  @override
  String get changelogMissing =>
      'The list of changes only comes in the debug builds.';

  @override
  String get reportTypeError => 'Something doesn\'t work';

  @override
  String get reportTypeEvent => 'Problem with an event';

  @override
  String get reportOpen => 'Open';

  @override
  String get reportInReview => 'In review';

  @override
  String get reportClosed => 'Closed';
}
