import 'package:dio/dio.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/staff_repository.dart';

String staffRoleName(AppLocalizations l10n, StaffRole role) => switch (role) {
  StaffRole.grouper => l10n.staffHelper,
  StaffRole.matManager => l10n.staffMatManager,
};

String staffErrorMessage(AppLocalizations l10n, DioException error) =>
    switch (error.response?.data) {
      {'code': 'ALREADY_STAFF'} => l10n.staffErrorAlready,
      {'code': 'INVITATION_TOO_SOON'} => l10n.staffErrorTooSoon,
      {'code': 'TOO_MANY_INVITATIONS'} => l10n.staffErrorTooMany,
      {'code': 'MAT_MANAGER_ON_MAT'} => l10n.staffErrorOnMat,
      _ => errorMessage(l10n, error, l10n.saveError),
    };
