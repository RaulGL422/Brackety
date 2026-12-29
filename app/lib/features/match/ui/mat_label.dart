import '../../../l10n/gen/app_localizations.dart';

/// "Tapiz 2", or "Tapices libres" for a team match or group in the pool (no mat yet).
String matLabel(AppLocalizations l10n, int? matNumber) =>
    matNumber == null ? l10n.matPool : l10n.matTitle(matNumber);

/// Where a group is: its mat, or that it is still to be sent to one.
String groupPlace(
  AppLocalizations l10n,
  int? matNumber, {
  required bool waiting,
}) => waiting ? l10n.groupWaiting : matLabel(l10n, matNumber);
