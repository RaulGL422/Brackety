import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'core_localizations_en.dart';
import 'core_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of CoreLocalizations
/// returned by `CoreLocalizations.of(context)`.
///
/// Applications need to include `CoreLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/core_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: CoreLocalizations.localizationsDelegates,
///   supportedLocales: CoreLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the CoreLocalizations.supportedLocales
/// property.
abstract class CoreLocalizations {
  CoreLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static CoreLocalizations of(BuildContext context) {
    return Localizations.of<CoreLocalizations>(context, CoreLocalizations)!;
  }

  static const LocalizationsDelegate<CoreLocalizations> delegate =
      _CoreLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión {version}'**
  String appVersion(String version);

  /// No description provided for @appVersionBuild.
  ///
  /// In es, this message translates to:
  /// **'Versión {version} ({build})'**
  String appVersionBuild(String version, String build);

  /// No description provided for @connectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Conexión'**
  String get connectionTitle;

  /// No description provided for @connectionServer.
  ///
  /// In es, this message translates to:
  /// **'Servidor'**
  String get connectionServer;

  /// No description provided for @connectionStatusOk.
  ///
  /// In es, this message translates to:
  /// **'Conectado'**
  String get connectionStatusOk;

  /// No description provided for @connectionStatusError.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión con el servidor'**
  String get connectionStatusError;

  /// No description provided for @connectionServerToday.
  ///
  /// In es, this message translates to:
  /// **'Fecha del servidor: {date}'**
  String connectionServerToday(DateTime date);

  /// No description provided for @debugNoScenario.
  ///
  /// In es, this message translates to:
  /// **'sin escenario'**
  String get debugNoScenario;

  /// No description provided for @debugSimulatedDate.
  ///
  /// In es, this message translates to:
  /// **'{date} (simulada)'**
  String debugSimulatedDate(String date);

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @licenses.
  ///
  /// In es, this message translates to:
  /// **'Licencias de software'**
  String get licenses;

  /// No description provided for @closeNotice.
  ///
  /// In es, this message translates to:
  /// **'Cerrar aviso'**
  String get closeNotice;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @saved.
  ///
  /// In es, this message translates to:
  /// **'Guardado'**
  String get saved;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @loadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cargar. Comprueba la conexión.'**
  String get loadError;

  /// No description provided for @updateTitle.
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva de Brackety'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In es, this message translates to:
  /// **'Actualiza para seguir. Tarda unos segundos.'**
  String get updateBody;

  /// No description provided for @updateButton.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get updateButton;

  /// No description provided for @updateWaiting.
  ///
  /// In es, this message translates to:
  /// **'Hay una versión nueva: podrás actualizar en cuanto se envíen las acciones pendientes.'**
  String get updateWaiting;

  /// No description provided for @changelogTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambios'**
  String get changelogTitle;

  /// No description provided for @changelogMenu.
  ///
  /// In es, this message translates to:
  /// **'Cambios (debug)'**
  String get changelogMenu;

  /// No description provided for @changelogSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar en los cambios'**
  String get changelogSearch;

  /// No description provided for @changelogClear.
  ///
  /// In es, this message translates to:
  /// **'Borrar la búsqueda'**
  String get changelogClear;

  /// No description provided for @changelogCount.
  ///
  /// In es, this message translates to:
  /// **'{shown} de {total} cambios'**
  String changelogCount(int shown, int total);

  /// No description provided for @changelogNoMatch.
  ///
  /// In es, this message translates to:
  /// **'Ningún cambio tiene todas esas palabras.'**
  String get changelogNoMatch;

  /// No description provided for @changelogMissing.
  ///
  /// In es, this message translates to:
  /// **'La lista de cambios solo viene en las compilaciones de debug.'**
  String get changelogMissing;

  /// No description provided for @reportTypeError.
  ///
  /// In es, this message translates to:
  /// **'Algo no funciona'**
  String get reportTypeError;

  /// No description provided for @reportTypeEvent.
  ///
  /// In es, this message translates to:
  /// **'Problema con un evento'**
  String get reportTypeEvent;

  /// No description provided for @reportOpen.
  ///
  /// In es, this message translates to:
  /// **'Abierto'**
  String get reportOpen;

  /// No description provided for @reportInReview.
  ///
  /// In es, this message translates to:
  /// **'En revisión'**
  String get reportInReview;

  /// No description provided for @reportClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrado'**
  String get reportClosed;
}

class _CoreLocalizationsDelegate
    extends LocalizationsDelegate<CoreLocalizations> {
  const _CoreLocalizationsDelegate();

  @override
  Future<CoreLocalizations> load(Locale locale) {
    return SynchronousFuture<CoreLocalizations>(
      lookupCoreLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_CoreLocalizationsDelegate old) => false;
}

CoreLocalizations lookupCoreLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return CoreLocalizationsEn();
    case 'es':
      return CoreLocalizationsEs();
  }

  throw FlutterError(
    'CoreLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
