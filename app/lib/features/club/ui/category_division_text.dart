import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';
import '../../events/data/sex.dart';

/// A level as the club reads it: «Mujer», «-40 kg», «+150 cm».
String divisionText(AppLocalizations l10n, CategoryDivision d) =>
    d.measure == DivisionMeasure.sex
    ? (d.sex == Sex.female ? l10n.sexFemale : l10n.sexMale)
    : d.label;

/// All its levels, outer first: «Mujer · -40 kg».
String divisionsText(AppLocalizations l10n, List<CategoryDivision> divisions) =>
    divisions.map((d) => divisionText(l10n, d)).join(' · ');

/// The weight or height limits typed as «30, 40, 50»: sorted, without repeats; null if one is not a
/// whole number from 1 to 300. Empty text: no limits.
List<int>? parseLimits(String text) {
  final limits = <int>{};
  for (final part in text.split(RegExp(r'[,;\s]+'))) {
    if (part.isEmpty) continue;
    final n = int.tryParse(part);
    if (n == null || n < 1 || n > 300) return null;
    limits.add(n);
  }
  return limits.toList()..sort();
}
