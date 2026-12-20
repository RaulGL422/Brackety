import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';
import '../../events/data/event_category.dart';
import '../../events/data/sex.dart';

/// A level as the club reads it: «Mujer», «-40 kg», «+150 cm».
String divisionText(AppLocalizations l10n, CategoryDivision d) =>
    d.measure == DivisionMeasure.sex
    ? (d.sex == Sex.female ? l10n.sexFemale : l10n.sexMale)
    : d.label;

/// All its levels, outer first: «Mujer · -40 kg».
String divisionsText(AppLocalizations l10n, List<CategoryDivision> divisions) =>
    divisions.map((d) => divisionText(l10n, d)).join(' · ');

/// How a category's levels are written on the end of its saved name: «Mujer -40 kg».
String nameSuffix(AppLocalizations l10n, List<CategoryDivision> divisions) =>
    divisions.map((d) => divisionText(l10n, d)).join(' ');

/// A saved category's own name without the levels saved on its end: «8-10 años» of «8-10 años Mujer».
String baseNameOf(AppLocalizations l10n, EventCategory c) {
  final suffix = ' ${nameSuffix(l10n, c.divisions)}';
  return c.divisions.isNotEmpty && c.name.endsWith(suffix)
      ? c.name.substring(0, c.name.length - suffix.length)
      : c.name;
}
