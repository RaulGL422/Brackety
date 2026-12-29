import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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

  /// No description provided for @eventReset.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar el evento desde el paquete'**
  String get eventReset;

  /// No description provided for @eventResetTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Reiniciar el evento?'**
  String get eventResetTitle;

  /// No description provided for @eventResetBody.
  ///
  /// In es, this message translates to:
  /// **'Se borra todo lo hecho (grupos, equipos, combates, puntuaciones, cambios de configuración e inscritos añadidos) y se vuelve a cargar {package}. Las cuentas y contraseñas se mantienen. Todos tendrán que recargar la página. No se puede deshacer: escribe {word} para confirmar.'**
  String eventResetBody(String package, String word);

  /// No description provided for @eventResetDone.
  ///
  /// In es, this message translates to:
  /// **'Evento reiniciado desde el paquete.'**
  String get eventResetDone;

  /// No description provided for @controlMenu.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get controlMenu;

  /// No description provided for @controlDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho'**
  String get controlDone;

  /// No description provided for @controlMatchInProgress.
  ///
  /// In es, this message translates to:
  /// **'Hay un combate de este grupo en curso: espera a que acabe.'**
  String get controlMatchInProgress;

  /// No description provided for @controlMatchNotPending.
  ///
  /// In es, this message translates to:
  /// **'Ese combate ya ha empezado: no se puede cambiar.'**
  String get controlMatchNotPending;

  /// No description provided for @controlMatIsDisabled.
  ///
  /// In es, this message translates to:
  /// **'Ese tapiz está inhabilitado: reactívalo o elige otro.'**
  String get controlMatIsDisabled;

  /// No description provided for @controlOrderChanged.
  ///
  /// In es, this message translates to:
  /// **'Los combates han cambiado mientras tanto: recarga y vuelve a ordenarlos.'**
  String get controlOrderChanged;

  /// No description provided for @controlTeamSize.
  ///
  /// In es, this message translates to:
  /// **'Los equipos tienen que quedar de 2 o 3.'**
  String get controlTeamSize;

  /// No description provided for @controlGroupStarted.
  ///
  /// In es, this message translates to:
  /// **'El grupo de esos equipos ya ha empezado: sus equipos ya no cambian.'**
  String get controlGroupStarted;

  /// No description provided for @controlSameFighter.
  ///
  /// In es, this message translates to:
  /// **'Esa persona ya lucha en el grupo del otro equipo (como comodín).'**
  String get controlSameFighter;

  /// No description provided for @controlMatInReview.
  ///
  /// In es, this message translates to:
  /// **'Un combate de este tapiz espera revisión: resuélvela antes.'**
  String get controlMatInReview;

  /// No description provided for @controlEnableMat.
  ///
  /// In es, this message translates to:
  /// **'Reactivar tapiz'**
  String get controlEnableMat;

  /// No description provided for @eventMatDisabled.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number}: inhabilitado'**
  String eventMatDisabled(int number);

  /// No description provided for @controlDisableMat.
  ///
  /// In es, this message translates to:
  /// **'Inhabilitar tapiz'**
  String get controlDisableMat;

  /// No description provided for @controlDisableMatTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Inhabilitar el tapiz {number}?'**
  String controlDisableMatTitle(int number);

  /// No description provided for @controlDisableMatBody.
  ///
  /// In es, this message translates to:
  /// **'Elige a qué tapiz va cada grupo con combates pendientes (Automático: el que acabe antes). Los combates de equipos se reparten entre los demás tapices. Para volver a usarlo, «Reactivar tapiz» le devuelve su encargado.'**
  String get controlDisableMatBody;

  /// No description provided for @controlMatAutomatic.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get controlMatAutomatic;

  /// No description provided for @controlPickMat.
  ///
  /// In es, this message translates to:
  /// **'¿A qué tapiz?'**
  String get controlPickMat;

  /// No description provided for @controlNoOtherMat.
  ///
  /// In es, this message translates to:
  /// **'No hay otro tapiz en uso.'**
  String get controlNoOtherMat;

  /// No description provided for @controlNoMatManager.
  ///
  /// In es, this message translates to:
  /// **'sin encargado'**
  String get controlNoMatManager;

  /// No description provided for @controlMatOption.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number} · {matManager} · {pending, plural, =0{sin combates pendientes} =1{1 pendiente} other{{pending} pendientes}}'**
  String controlMatOption(int number, String matManager, int pending);

  /// No description provided for @controlMoveMatch.
  ///
  /// In es, this message translates to:
  /// **'Mover este combate a otro tapiz'**
  String get controlMoveMatch;

  /// No description provided for @controlWaiveRest.
  ///
  /// In es, this message translates to:
  /// **'Dejar empezar sin esperar el descanso'**
  String get controlWaiveRest;

  /// No description provided for @controlWaiveRestTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Empezar sin el descanso mínimo?'**
  String get controlWaiveRestTitle;

  /// No description provided for @controlWaiveRestBody.
  ///
  /// In es, this message translates to:
  /// **'{red} contra {blue} podrá empezar aunque alguien no haya descansado. Queda registrado.'**
  String controlWaiveRestBody(String red, String blue);

  /// No description provided for @controlConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, permitir'**
  String get controlConfirm;

  /// No description provided for @controlMoveGroup.
  ///
  /// In es, this message translates to:
  /// **'Mover el grupo a otro tapiz'**
  String get controlMoveGroup;

  /// No description provided for @controlReorder.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el orden'**
  String get controlReorder;

  /// No description provided for @controlReorderHint.
  ///
  /// In es, this message translates to:
  /// **'Arrastra para ordenar los combates pendientes. Los jugados no cambian.'**
  String get controlReorderHint;

  /// No description provided for @controlTeams.
  ///
  /// In es, this message translates to:
  /// **'Equipos'**
  String get controlTeams;

  /// No description provided for @controlTeamTitle.
  ///
  /// In es, this message translates to:
  /// **'Equipo {number} · {category}'**
  String controlTeamTitle(int number, String category);

  /// No description provided for @controlTeamInGroup.
  ///
  /// In es, this message translates to:
  /// **'en el grupo {number}, sin empezar'**
  String controlTeamInGroup(int number);

  /// No description provided for @controlTeamGroupStarted.
  ///
  /// In es, this message translates to:
  /// **'grupo {number} empezado: ya no cambia'**
  String controlTeamGroupStarted(int number);

  /// No description provided for @controlMoveMember.
  ///
  /// In es, this message translates to:
  /// **'Mover un alumno a otro equipo'**
  String get controlMoveMember;

  /// No description provided for @controlMoveMemberWho.
  ///
  /// In es, this message translates to:
  /// **'¿Quién se cambia?'**
  String get controlMoveMemberWho;

  /// No description provided for @controlMoveMemberTo.
  ///
  /// In es, this message translates to:
  /// **'¿A qué equipo?'**
  String get controlMoveMemberTo;

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Brackety Admin'**
  String get appTitle;

  /// No description provided for @navDashboard.
  ///
  /// In es, this message translates to:
  /// **'Panel'**
  String get navDashboard;

  /// No description provided for @navConnection.
  ///
  /// In es, this message translates to:
  /// **'Conexión'**
  String get navConnection;

  /// No description provided for @dashboardTitle.
  ///
  /// In es, this message translates to:
  /// **'Panel de superadmin'**
  String get dashboardTitle;

  /// No description provided for @navDesignSystem.
  ///
  /// In es, this message translates to:
  /// **'Diseño'**
  String get navDesignSystem;

  /// No description provided for @dsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sistema de diseño'**
  String get dsTitle;

  /// No description provided for @dsIntro.
  ///
  /// In es, this message translates to:
  /// **'Solo en builds debug. Todo lo de abajo usa el tema real en el modo elegido.'**
  String get dsIntro;

  /// No description provided for @dsModeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get dsModeLight;

  /// No description provided for @dsModeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get dsModeDark;

  /// No description provided for @dsTextScale.
  ///
  /// In es, this message translates to:
  /// **'Texto al {percent} %'**
  String dsTextScale(int percent);

  /// No description provided for @dsColors.
  ///
  /// In es, this message translates to:
  /// **'Colores'**
  String get dsColors;

  /// No description provided for @dsStatusColors.
  ///
  /// In es, this message translates to:
  /// **'Estados'**
  String get dsStatusColors;

  /// No description provided for @dsCompetitorColors.
  ///
  /// In es, this message translates to:
  /// **'Colores de competidor'**
  String get dsCompetitorColors;

  /// No description provided for @dsContrastHint.
  ///
  /// In es, this message translates to:
  /// **'AA: texto normal (≥ 4,5). AA grande: solo texto grande (≥ 3). ✗: no usar para texto.'**
  String get dsContrastHint;

  /// No description provided for @dsContrastLarge.
  ///
  /// In es, this message translates to:
  /// **'AA grande'**
  String get dsContrastLarge;

  /// No description provided for @dsTypography.
  ///
  /// In es, this message translates to:
  /// **'Tipografía'**
  String get dsTypography;

  /// No description provided for @dsTypeSample.
  ///
  /// In es, this message translates to:
  /// **'Liga de ejemplo 2027 · 0123456789'**
  String get dsTypeSample;

  /// No description provided for @dsSpacing.
  ///
  /// In es, this message translates to:
  /// **'Espaciado'**
  String get dsSpacing;

  /// No description provided for @dsRadius.
  ///
  /// In es, this message translates to:
  /// **'Radios'**
  String get dsRadius;

  /// No description provided for @dsComponents.
  ///
  /// In es, this message translates to:
  /// **'Componentes'**
  String get dsComponents;

  /// No description provided for @dsTonal.
  ///
  /// In es, this message translates to:
  /// **'Inscribirse'**
  String get dsTonal;

  /// No description provided for @dsMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más'**
  String get dsMore;

  /// No description provided for @dsDisabled.
  ///
  /// In es, this message translates to:
  /// **'Desactivado'**
  String get dsDisabled;

  /// No description provided for @dsFieldLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del club'**
  String get dsFieldLabel;

  /// No description provided for @dsFieldHint.
  ///
  /// In es, this message translates to:
  /// **'Club Deportivo Ejemplo'**
  String get dsFieldHint;

  /// No description provided for @dsFieldError.
  ///
  /// In es, this message translates to:
  /// **'Campo obligatorio'**
  String get dsFieldError;

  /// No description provided for @dsNotifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get dsNotifications;

  /// No description provided for @dsCategoryKids.
  ///
  /// In es, this message translates to:
  /// **'Infantil'**
  String get dsCategoryKids;

  /// No description provided for @dsCategoryCadet.
  ///
  /// In es, this message translates to:
  /// **'Cadete'**
  String get dsCategoryCadet;

  /// No description provided for @dsCategorySenior.
  ///
  /// In es, this message translates to:
  /// **'Sénior'**
  String get dsCategorySenior;

  /// No description provided for @dsCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Liga de ejemplo 2027'**
  String get dsCardTitle;

  /// No description provided for @dsCardSubtitle.
  ///
  /// In es, this message translates to:
  /// **'3 fases · 120 inscritos'**
  String get dsCardSubtitle;

  /// No description provided for @dsPaid.
  ///
  /// In es, this message translates to:
  /// **'Pagado'**
  String get dsPaid;

  /// No description provided for @dsPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get dsPending;

  /// No description provided for @dsRejected.
  ///
  /// In es, this message translates to:
  /// **'Rechazado'**
  String get dsRejected;

  /// No description provided for @dsSamples.
  ///
  /// In es, this message translates to:
  /// **'Ejemplos'**
  String get dsSamples;

  /// No description provided for @dsScoreboard.
  ///
  /// In es, this message translates to:
  /// **'Marcador'**
  String get dsScoreboard;

  /// No description provided for @dsColorA.
  ///
  /// In es, this message translates to:
  /// **'Color A'**
  String get dsColorA;

  /// No description provided for @dsColorB.
  ///
  /// In es, this message translates to:
  /// **'Color B'**
  String get dsColorB;

  /// No description provided for @dsPenalties.
  ///
  /// In es, this message translates to:
  /// **'Amonestaciones: {count}'**
  String dsPenalties(int count);

  /// No description provided for @dsStandings.
  ///
  /// In es, this message translates to:
  /// **'Clasificación'**
  String get dsStandings;

  /// No description provided for @dsPosition.
  ///
  /// In es, this message translates to:
  /// **'Pos.'**
  String get dsPosition;

  /// No description provided for @dsCompetitor.
  ///
  /// In es, this message translates to:
  /// **'Competidor'**
  String get dsCompetitor;

  /// No description provided for @dsWins.
  ///
  /// In es, this message translates to:
  /// **'V'**
  String get dsWins;

  /// No description provided for @dsLosses.
  ///
  /// In es, this message translates to:
  /// **'D'**
  String get dsLosses;

  /// No description provided for @dsPoints.
  ///
  /// In es, this message translates to:
  /// **'Pts'**
  String get dsPoints;

  /// No description provided for @navLocks.
  ///
  /// In es, this message translates to:
  /// **'Bloqueos'**
  String get navLocks;

  /// No description provided for @navDebug.
  ///
  /// In es, this message translates to:
  /// **'Escenarios'**
  String get navDebug;

  /// No description provided for @debugTitle.
  ///
  /// In es, this message translates to:
  /// **'Escenarios de debug'**
  String get debugTitle;

  /// No description provided for @debugScenarios.
  ///
  /// In es, this message translates to:
  /// **'Escenarios'**
  String get debugScenarios;

  /// No description provided for @debugScenariosHint.
  ///
  /// In es, this message translates to:
  /// **'Cargar uno borra todos los datos y deja los del escenario, en el día de hoy o en uno simulado.'**
  String get debugScenariosHint;

  /// No description provided for @debugGroupCompetition.
  ///
  /// In es, this message translates to:
  /// **'Competición'**
  String get debugGroupCompetition;

  /// No description provided for @debugGroupAccounts.
  ///
  /// In es, this message translates to:
  /// **'Cuentas y acceso'**
  String get debugGroupAccounts;

  /// No description provided for @debugGroupOther.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get debugGroupOther;

  /// No description provided for @debugLoad.
  ///
  /// In es, this message translates to:
  /// **'Cargar'**
  String get debugLoad;

  /// No description provided for @debugLoadTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cargar «{name}»?'**
  String debugLoadTitle(String name);

  /// No description provided for @debugWipeWarning.
  ///
  /// In es, this message translates to:
  /// **'Se borran todos los datos de debug: cuentas, eventos y sesiones. Las copias guardadas se mantienen.'**
  String get debugWipeWarning;

  /// No description provided for @debugTypeName.
  ///
  /// In es, this message translates to:
  /// **'Escribe «{name}» para confirmar'**
  String debugTypeName(String name);

  /// No description provided for @debugOnToday.
  ///
  /// In es, this message translates to:
  /// **'En el día de hoy'**
  String get debugOnToday;

  /// No description provided for @debugOnDay.
  ///
  /// In es, this message translates to:
  /// **'El {date}'**
  String debugOnDay(String date);

  /// No description provided for @debugLoaded.
  ///
  /// In es, this message translates to:
  /// **'Escenario «{name}» cargado'**
  String debugLoaded(String name);

  /// No description provided for @debugGone.
  ///
  /// In es, this message translates to:
  /// **'Ya no existe: recarga la página'**
  String get debugGone;

  /// No description provided for @debugScenarioNow.
  ///
  /// In es, this message translates to:
  /// **'Escenario: {name}'**
  String debugScenarioNow(String name);

  /// No description provided for @debugRealDay.
  ///
  /// In es, this message translates to:
  /// **'hoy, {date}'**
  String debugRealDay(String date);

  /// No description provided for @debugSimulatedDay.
  ///
  /// In es, this message translates to:
  /// **'día simulado: {date}'**
  String debugSimulatedDay(String date);

  /// No description provided for @debugMoveDay.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el día'**
  String get debugMoveDay;

  /// No description provided for @debugBackToToday.
  ///
  /// In es, this message translates to:
  /// **'Volver a hoy'**
  String get debugBackToToday;

  /// No description provided for @debugCopies.
  ///
  /// In es, this message translates to:
  /// **'Copias'**
  String get debugCopies;

  /// No description provided for @debugCopiesHint.
  ///
  /// In es, this message translates to:
  /// **'Guarda el estado de ahora para repetir una prueba sin prepararla otra vez.'**
  String get debugCopiesHint;

  /// No description provided for @debugCopyName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la copia'**
  String get debugCopyName;

  /// No description provided for @debugCopyNameInvalid.
  ///
  /// In es, this message translates to:
  /// **'Minúsculas, números y _ (hasta 40)'**
  String get debugCopyNameInvalid;

  /// No description provided for @debugCopySaved.
  ///
  /// In es, this message translates to:
  /// **'Copia «{name}» guardada'**
  String debugCopySaved(String name);

  /// No description provided for @debugRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get debugRestore;

  /// No description provided for @debugRestoreTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Restaurar «{name}»?'**
  String debugRestoreTitle(String name);

  /// No description provided for @debugRestored.
  ///
  /// In es, this message translates to:
  /// **'Copia «{name}» restaurada'**
  String debugRestored(String name);

  /// No description provided for @debugDeleteCopy.
  ///
  /// In es, this message translates to:
  /// **'Borrar copia'**
  String get debugDeleteCopy;

  /// No description provided for @debugDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar la copia «{name}»?'**
  String debugDeleteTitle(String name);

  /// No description provided for @debugDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Los datos de ahora no cambian; solo desaparece la copia.'**
  String get debugDeleteBody;

  /// No description provided for @debugCopyDeleted.
  ///
  /// In es, this message translates to:
  /// **'Copia «{name}» borrada'**
  String debugCopyDeleted(String name);

  /// No description provided for @navOrganizers.
  ///
  /// In es, this message translates to:
  /// **'Organizadores'**
  String get navOrganizers;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @refresh.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get refresh;

  /// No description provided for @noServer.
  ///
  /// In es, this message translates to:
  /// **'No se puede conectar con el servidor.'**
  String get noServer;

  /// No description provided for @unexpectedError.
  ///
  /// In es, this message translates to:
  /// **'Algo ha fallado. Inténtalo de nuevo.'**
  String get unexpectedError;

  /// No description provided for @adminNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'El acceso de superadmin no está configurado en este servidor.'**
  String get adminNotConfigured;

  /// No description provided for @adminAccessDenied.
  ///
  /// In es, this message translates to:
  /// **'Acceso denegado: la administración solo funciona desde su dominio protegido (Cloudflare Access).'**
  String get adminAccessDenied;

  /// No description provided for @tooManyRequests.
  ///
  /// In es, this message translates to:
  /// **'Demasiadas peticiones. Espera {seconds} s y vuelve a intentarlo.'**
  String tooManyRequests(int seconds);

  /// No description provided for @tooManyRequestsWait.
  ///
  /// In es, this message translates to:
  /// **'Demasiadas peticiones. Espera un momento y vuelve a intentarlo.'**
  String get tooManyRequestsWait;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Acceso de superadmin'**
  String get loginTitle;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// No description provided for @fieldRequired.
  ///
  /// In es, this message translates to:
  /// **'Campo obligatorio'**
  String get fieldRequired;

  /// No description provided for @loginSubmit.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get loginSubmit;

  /// No description provided for @loginInvalid.
  ///
  /// In es, this message translates to:
  /// **'Email o contraseña incorrectos.'**
  String get loginInvalid;

  /// No description provided for @loginLocked.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos fallidos: acceso bloqueado 15 minutos (bloqueo {lockId}).'**
  String loginLocked(String lockId);

  /// No description provided for @sessionExpired.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión ha caducado. Vuelve a entrar.'**
  String get sessionExpired;

  /// No description provided for @locksTitle.
  ///
  /// In es, this message translates to:
  /// **'Bloqueos activos'**
  String get locksTitle;

  /// No description provided for @locksEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay bloqueos activos.'**
  String get locksEmpty;

  /// No description provided for @lockColumnId.
  ///
  /// In es, this message translates to:
  /// **'Bloqueo'**
  String get lockColumnId;

  /// No description provided for @lockColumnType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get lockColumnType;

  /// No description provided for @lockColumnWho.
  ///
  /// In es, this message translates to:
  /// **'Quién'**
  String get lockColumnWho;

  /// No description provided for @lockColumnTimeLeft.
  ///
  /// In es, this message translates to:
  /// **'Tiempo restante'**
  String get lockColumnTimeLeft;

  /// No description provided for @lockTypeEmail.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get lockTypeEmail;

  /// No description provided for @lockTypeIp.
  ///
  /// In es, this message translates to:
  /// **'IP'**
  String get lockTypeIp;

  /// No description provided for @lockTypeAdmin.
  ///
  /// In es, this message translates to:
  /// **'Superadmin'**
  String get lockTypeAdmin;

  /// No description provided for @lockUnknownEmail.
  ///
  /// In es, this message translates to:
  /// **'Email sin cuenta'**
  String get lockUnknownEmail;

  /// No description provided for @lockMinutesLeft.
  ///
  /// In es, this message translates to:
  /// **'{minutes, plural, =1{Queda 1 min} other{Quedan {minutes} min}}'**
  String lockMinutesLeft(int minutes);

  /// No description provided for @lockUntil.
  ///
  /// In es, this message translates to:
  /// **'hasta las {time}'**
  String lockUntil(DateTime time);

  /// No description provided for @lockExpired.
  ///
  /// In es, this message translates to:
  /// **'Caducado'**
  String get lockExpired;

  /// No description provided for @lockRevoke.
  ///
  /// In es, this message translates to:
  /// **'Revocar'**
  String get lockRevoke;

  /// No description provided for @lockRevokeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Revocar el bloqueo {lockId}?'**
  String lockRevokeTitle(String lockId);

  /// No description provided for @lockRevokeBody.
  ///
  /// In es, this message translates to:
  /// **'Se borran sus intentos fallidos y se podrá volver a entrar al momento.'**
  String get lockRevokeBody;

  /// No description provided for @lockRevoked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueo {lockId} revocado.'**
  String lockRevoked(String lockId);

  /// No description provided for @lockAlreadyExpired.
  ///
  /// In es, this message translates to:
  /// **'Ese bloqueo ya había caducado. Lista actualizada.'**
  String get lockAlreadyExpired;

  /// No description provided for @organizersTitle.
  ///
  /// In es, this message translates to:
  /// **'Organizadores'**
  String get organizersTitle;

  /// No description provided for @organizerFilterPending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes'**
  String get organizerFilterPending;

  /// No description provided for @organizerFilterValidated.
  ///
  /// In es, this message translates to:
  /// **'Validados'**
  String get organizerFilterValidated;

  /// No description provided for @organizerFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get organizerFilterAll;

  /// No description provided for @organizersEmptyPending.
  ///
  /// In es, this message translates to:
  /// **'No hay organizadores pendientes de validar.'**
  String get organizersEmptyPending;

  /// No description provided for @organizersEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay organizadores.'**
  String get organizersEmpty;

  /// No description provided for @organizerColumnName.
  ///
  /// In es, this message translates to:
  /// **'Organización'**
  String get organizerColumnName;

  /// No description provided for @organizerColumnTaxId.
  ///
  /// In es, this message translates to:
  /// **'CIF'**
  String get organizerColumnTaxId;

  /// No description provided for @organizerColumnType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get organizerColumnType;

  /// No description provided for @organizerColumnEmail.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get organizerColumnEmail;

  /// No description provided for @organizerColumnCreated.
  ///
  /// In es, this message translates to:
  /// **'Alta'**
  String get organizerColumnCreated;

  /// No description provided for @organizerColumnState.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get organizerColumnState;

  /// No description provided for @organizerNoData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos'**
  String get organizerNoData;

  /// No description provided for @organizerNoTaxId.
  ///
  /// In es, this message translates to:
  /// **'—'**
  String get organizerNoTaxId;

  /// No description provided for @organizerTaxId.
  ///
  /// In es, this message translates to:
  /// **'CIF: {taxId}'**
  String organizerTaxId(String taxId);

  /// No description provided for @organizerDate.
  ///
  /// In es, this message translates to:
  /// **'{date}'**
  String organizerDate(DateTime date);

  /// No description provided for @organizerCreated.
  ///
  /// In es, this message translates to:
  /// **'Alta: {date}'**
  String organizerCreated(DateTime date);

  /// No description provided for @organizerClub.
  ///
  /// In es, this message translates to:
  /// **'Club'**
  String get organizerClub;

  /// No description provided for @organizerExternalEntity.
  ///
  /// In es, this message translates to:
  /// **'Entidad externa'**
  String get organizerExternalEntity;

  /// No description provided for @organizerPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get organizerPending;

  /// No description provided for @organizerValidated.
  ///
  /// In es, this message translates to:
  /// **'Validado'**
  String get organizerValidated;

  /// No description provided for @organizerValidate.
  ///
  /// In es, this message translates to:
  /// **'Validar'**
  String get organizerValidate;

  /// No description provided for @organizerValidateTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Validar {name}?'**
  String organizerValidateTitle(String name);

  /// No description provided for @organizerValidateBody.
  ///
  /// In es, this message translates to:
  /// **'Podrá publicar eventos. Si es la primera vez que se valida, recibirá un email avisándole.'**
  String get organizerValidateBody;

  /// No description provided for @organizerValidatedDone.
  ///
  /// In es, this message translates to:
  /// **'{name} validado.'**
  String organizerValidatedDone(String name);

  /// No description provided for @organizerNotFound.
  ///
  /// In es, this message translates to:
  /// **'Ese organizador ya no existe o ya no es organizador. Lista actualizada.'**
  String get organizerNotFound;

  /// No description provided for @navEvents.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get navEvents;

  /// No description provided for @eventsTitle.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get eventsTitle;

  /// No description provided for @eventsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay eventos.'**
  String get eventsEmpty;

  /// No description provided for @eventColumnName.
  ///
  /// In es, this message translates to:
  /// **'Evento'**
  String get eventColumnName;

  /// No description provided for @eventColumnDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get eventColumnDate;

  /// No description provided for @eventColumnOwner.
  ///
  /// In es, this message translates to:
  /// **'Dueño'**
  String get eventColumnOwner;

  /// No description provided for @eventColumnMats.
  ///
  /// In es, this message translates to:
  /// **'Tapices'**
  String get eventColumnMats;

  /// No description provided for @eventColumnEntries.
  ///
  /// In es, this message translates to:
  /// **'Inscritos'**
  String get eventColumnEntries;

  /// No description provided for @eventColumnGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos'**
  String get eventColumnGroups;

  /// No description provided for @eventColumnMatches.
  ///
  /// In es, this message translates to:
  /// **'Combates disputados'**
  String get eventColumnMatches;

  /// No description provided for @eventDate.
  ///
  /// In es, this message translates to:
  /// **'{date}'**
  String eventDate(DateTime date);

  /// No description provided for @eventMatchesProgress.
  ///
  /// In es, this message translates to:
  /// **'{finished} de {total}'**
  String eventMatchesProgress(int finished, int total);

  /// No description provided for @eventCounts.
  ///
  /// In es, this message translates to:
  /// **'{entries, plural, =1{1 inscrito} other{{entries} inscritos}}, {groups, plural, =1{1 grupo} other{{groups} grupos}}, {finished} de {total} combates disputados'**
  String eventCounts(int entries, int groups, int finished, int total);

  /// No description provided for @eventsPageOf.
  ///
  /// In es, this message translates to:
  /// **'Página {page} de {pages}'**
  String eventsPageOf(int page, int pages);

  /// No description provided for @eventsPrevious.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get eventsPrevious;

  /// No description provided for @eventsNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get eventsNext;

  /// No description provided for @eventBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a los eventos'**
  String get eventBack;

  /// No description provided for @eventMats.
  ///
  /// In es, this message translates to:
  /// **'Tapices'**
  String get eventMats;

  /// No description provided for @eventMatNoMatManager.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number}: sin encargado'**
  String eventMatNoMatManager(int number);

  /// No description provided for @eventMatManager.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number}: {matManager}'**
  String eventMatManager(int number, String matManager);

  /// No description provided for @eventGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos'**
  String get eventGroups;

  /// No description provided for @eventNoGroups.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay grupos.'**
  String get eventNoGroups;

  /// No description provided for @groupTitle.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number}, {category}'**
  String groupTitle(int number, String category);

  /// No description provided for @groupMat.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number}'**
  String groupMat(int number);

  /// No description provided for @groupPool.
  ///
  /// In es, this message translates to:
  /// **'Equipos: tapices libres'**
  String get groupPool;

  /// No description provided for @matchTeam.
  ///
  /// In es, this message translates to:
  /// **'Equipo {number}'**
  String matchTeam(int number);

  /// No description provided for @matchPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get matchPending;

  /// No description provided for @matchInProgress.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get matchInProgress;

  /// No description provided for @matchFinished.
  ///
  /// In es, this message translates to:
  /// **'Terminado'**
  String get matchFinished;

  /// No description provided for @matchInReview.
  ///
  /// In es, this message translates to:
  /// **'En revisión'**
  String get matchInReview;

  /// No description provided for @matchReset.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar'**
  String get matchReset;

  /// No description provided for @matchResetTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Reiniciar el combate {order}?'**
  String matchResetTitle(int order);

  /// No description provided for @matchResetBody.
  ///
  /// In es, this message translates to:
  /// **'Se borran todas sus acciones y vuelve a estar pendiente, como si no hubiera empezado. El encargado lo verá al actualizarse su tablero.'**
  String get matchResetBody;

  /// No description provided for @matchResetDone.
  ///
  /// In es, this message translates to:
  /// **'Combate reiniciado.'**
  String get matchResetDone;

  /// No description provided for @groupDissolve.
  ///
  /// In es, this message translates to:
  /// **'Deshacer grupo'**
  String get groupDissolve;

  /// No description provided for @groupDissolveTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Deshacer el grupo {number}?'**
  String groupDissolveTitle(int number);

  /// No description provided for @groupDissolveBody.
  ///
  /// In es, this message translates to:
  /// **'Se borran el grupo y sus combates, también los ya disputados. Sus alumnos vuelven a estar sin grupo y el ayudante puede agruparlos otra vez.'**
  String get groupDissolveBody;

  /// No description provided for @groupDissolved.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number} deshecho.'**
  String groupDissolved(int number);

  /// No description provided for @competitionClear.
  ///
  /// In es, this message translates to:
  /// **'Vaciar la competición'**
  String get competitionClear;

  /// No description provided for @competitionClearTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Vaciar la competición de {name}?'**
  String competitionClearTitle(String name);

  /// No description provided for @competitionClearBody.
  ///
  /// In es, this message translates to:
  /// **'Se borran todos los grupos, combates, puntuaciones y equipos. Se conservan la configuración, los tapices, los encargados y los inscritos. No se puede deshacer.'**
  String get competitionClearBody;

  /// No description provided for @competitionCleared.
  ///
  /// In es, this message translates to:
  /// **'Competición vaciada: {groups, plural, =1{1 grupo} other{{groups} grupos}} y {teams, plural, =1{1 equipo} other{{teams} equipos}} borrados.'**
  String competitionCleared(int groups, int teams);

  /// No description provided for @eventForceFinish.
  ///
  /// In es, this message translates to:
  /// **'Finalizar a la fuerza'**
  String get eventForceFinish;

  /// No description provided for @eventForceFinishTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Finalizar {name} a la fuerza?'**
  String eventForceFinishTitle(String name);

  /// No description provided for @eventForceFinishBody.
  ///
  /// In es, this message translates to:
  /// **'Se finaliza aunque haya combates en curso o en revisión: quedan como están, sin jugar. Nadie puede puntuar ni cambiar nada hasta que el club lo reabra.'**
  String get eventForceFinishBody;

  /// No description provided for @eventForceFinished.
  ///
  /// In es, this message translates to:
  /// **'Finalizado a la fuerza; queda en la auditoría.'**
  String get eventForceFinished;

  /// No description provided for @reasonLabel.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get reasonLabel;

  /// No description provided for @reasonHelper.
  ///
  /// In es, this message translates to:
  /// **'Solo lo ves tú: queda en la auditoría.'**
  String get reasonHelper;

  /// No description provided for @typeToConfirm.
  ///
  /// In es, this message translates to:
  /// **'Escribe «{name}» para confirmar'**
  String typeToConfirm(String name);

  /// No description provided for @eventChanged.
  ///
  /// In es, this message translates to:
  /// **'El evento ha cambiado mientras tanto; se ha recargado.'**
  String get eventChanged;

  /// No description provided for @metricsAt.
  ///
  /// In es, this message translates to:
  /// **'Datos de las {time}'**
  String metricsAt(DateTime time);

  /// No description provided for @metricsUsers.
  ///
  /// In es, this message translates to:
  /// **'Usuarios'**
  String get metricsUsers;

  /// No description provided for @metricsActiveAccounts.
  ///
  /// In es, this message translates to:
  /// **'Cuentas activas'**
  String get metricsActiveAccounts;

  /// No description provided for @metricsNewLast7Days.
  ///
  /// In es, this message translates to:
  /// **'Altas en 7 días'**
  String get metricsNewLast7Days;

  /// No description provided for @metricsUnverified.
  ///
  /// In es, this message translates to:
  /// **'Sin verificar el email'**
  String get metricsUnverified;

  /// No description provided for @metricsPendingDeletion.
  ///
  /// In es, this message translates to:
  /// **'Pendientes de borrado'**
  String get metricsPendingDeletion;

  /// No description provided for @metricsOrganizersPending.
  ///
  /// In es, this message translates to:
  /// **'Organizadores por validar'**
  String get metricsOrganizersPending;

  /// No description provided for @metricsActiveSessions.
  ///
  /// In es, this message translates to:
  /// **'Sesiones abiertas'**
  String get metricsActiveSessions;

  /// No description provided for @metricsActiveLocks.
  ///
  /// In es, this message translates to:
  /// **'Bloqueos activos'**
  String get metricsActiveLocks;

  /// No description provided for @metricsProfiles.
  ///
  /// In es, this message translates to:
  /// **'Perfiles'**
  String get metricsProfiles;

  /// No description provided for @metricsClubs.
  ///
  /// In es, this message translates to:
  /// **'Clubes'**
  String get metricsClubs;

  /// No description provided for @metricsEntities.
  ///
  /// In es, this message translates to:
  /// **'Entidades externas'**
  String get metricsEntities;

  /// No description provided for @metricsHelpers.
  ///
  /// In es, this message translates to:
  /// **'Ayudantes'**
  String get metricsHelpers;

  /// No description provided for @metricsStudents.
  ///
  /// In es, this message translates to:
  /// **'Alumnos'**
  String get metricsStudents;

  /// No description provided for @metricsExternals.
  ///
  /// In es, this message translates to:
  /// **'Externos'**
  String get metricsExternals;

  /// No description provided for @metricsEvents.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get metricsEvents;

  /// No description provided for @metricsEventsTotal.
  ///
  /// In es, this message translates to:
  /// **'Eventos'**
  String get metricsEventsTotal;

  /// No description provided for @metricsUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Hoy o más adelante'**
  String get metricsUpcoming;

  /// No description provided for @metricsEntries.
  ///
  /// In es, this message translates to:
  /// **'Inscritos'**
  String get metricsEntries;

  /// No description provided for @metricsImports.
  ///
  /// In es, this message translates to:
  /// **'Importaciones en 7 días'**
  String get metricsImports;

  /// No description provided for @metricsImported.
  ///
  /// In es, this message translates to:
  /// **'Importados en 7 días'**
  String get metricsImported;

  /// No description provided for @metricsActivity.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get metricsActivity;

  /// No description provided for @metricsMatchesFinished.
  ///
  /// In es, this message translates to:
  /// **'Combates terminados en 24 h'**
  String get metricsMatchesFinished;

  /// No description provided for @metricsScoreboardActions.
  ///
  /// In es, this message translates to:
  /// **'Acciones del marcador en 24 h'**
  String get metricsScoreboardActions;

  /// No description provided for @metricsGroupsCreated.
  ///
  /// In es, this message translates to:
  /// **'Grupos creados en 24 h'**
  String get metricsGroupsCreated;

  /// No description provided for @metricsInProgress.
  ///
  /// In es, this message translates to:
  /// **'Combates en curso ahora'**
  String get metricsInProgress;

  /// No description provided for @metricsInReview.
  ///
  /// In es, this message translates to:
  /// **'Combates en revisión'**
  String get metricsInReview;

  /// No description provided for @metricsInReviewNote.
  ///
  /// In es, this message translates to:
  /// **'El club tiene que revisarlos'**
  String get metricsInReviewNote;

  /// No description provided for @metricsServer.
  ///
  /// In es, this message translates to:
  /// **'Servidor'**
  String get metricsServer;

  /// No description provided for @metricsServerErrors.
  ///
  /// In es, this message translates to:
  /// **'Errores 5xx de la API'**
  String get metricsServerErrors;

  /// No description provided for @metricsSince.
  ///
  /// In es, this message translates to:
  /// **'Desde el arranque: {date}'**
  String metricsSince(DateTime date);

  /// No description provided for @metricsServerErrorsNote.
  ///
  /// In es, this message translates to:
  /// **'Mira los logs de la API'**
  String get metricsServerErrorsNote;

  /// No description provided for @navUsers.
  ///
  /// In es, this message translates to:
  /// **'Usuarios'**
  String get navUsers;

  /// No description provided for @usersTitle.
  ///
  /// In es, this message translates to:
  /// **'Usuarios'**
  String get usersTitle;

  /// No description provided for @usersSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar por email u organización'**
  String get usersSearch;

  /// No description provided for @usersEmpty.
  ///
  /// In es, this message translates to:
  /// **'Ninguna cuenta coincide.'**
  String get usersEmpty;

  /// No description provided for @userColumnEmail.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get userColumnEmail;

  /// No description provided for @userColumnOrganization.
  ///
  /// In es, this message translates to:
  /// **'Organización'**
  String get userColumnOrganization;

  /// No description provided for @userColumnProfiles.
  ///
  /// In es, this message translates to:
  /// **'Perfiles'**
  String get userColumnProfiles;

  /// No description provided for @userColumnCreated.
  ///
  /// In es, this message translates to:
  /// **'Alta'**
  String get userColumnCreated;

  /// No description provided for @userColumnState.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get userColumnState;

  /// No description provided for @userProfileClub.
  ///
  /// In es, this message translates to:
  /// **'Club'**
  String get userProfileClub;

  /// No description provided for @userProfileEntity.
  ///
  /// In es, this message translates to:
  /// **'Entidad externa'**
  String get userProfileEntity;

  /// No description provided for @userProfileHelper.
  ///
  /// In es, this message translates to:
  /// **'Ayudante'**
  String get userProfileHelper;

  /// No description provided for @userProfileStudent.
  ///
  /// In es, this message translates to:
  /// **'Alumno'**
  String get userProfileStudent;

  /// No description provided for @userProfileExternal.
  ///
  /// In es, this message translates to:
  /// **'Externo'**
  String get userProfileExternal;

  /// No description provided for @userStateActive.
  ///
  /// In es, this message translates to:
  /// **'Activa'**
  String get userStateActive;

  /// No description provided for @userStateUnverified.
  ///
  /// In es, this message translates to:
  /// **'Sin verificar el email'**
  String get userStateUnverified;

  /// No description provided for @userStateSuspended.
  ///
  /// In es, this message translates to:
  /// **'Suspendida'**
  String get userStateSuspended;

  /// No description provided for @userStateDeleted.
  ///
  /// In es, this message translates to:
  /// **'Borrada, pendiente de purga'**
  String get userStateDeleted;

  /// No description provided for @userDate.
  ///
  /// In es, this message translates to:
  /// **'{date}'**
  String userDate(DateTime date);

  /// No description provided for @userBack.
  ///
  /// In es, this message translates to:
  /// **'Volver a los usuarios'**
  String get userBack;

  /// No description provided for @userSignInMethods.
  ///
  /// In es, this message translates to:
  /// **'Acceso'**
  String get userSignInMethods;

  /// No description provided for @userPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get userPassword;

  /// No description provided for @userLastSignIn.
  ///
  /// In es, this message translates to:
  /// **'Última sesión'**
  String get userLastSignIn;

  /// No description provided for @userNever.
  ///
  /// In es, this message translates to:
  /// **'Nunca'**
  String get userNever;

  /// No description provided for @userOwnedEvents.
  ///
  /// In es, this message translates to:
  /// **'Eventos propios'**
  String get userOwnedEvents;

  /// No description provided for @userStaffEvents.
  ///
  /// In es, this message translates to:
  /// **'Eventos donde ayuda'**
  String get userStaffEvents;

  /// No description provided for @userSuspendedSince.
  ///
  /// In es, this message translates to:
  /// **'Suspendida desde'**
  String get userSuspendedSince;

  /// No description provided for @userDeletesOn.
  ///
  /// In es, this message translates to:
  /// **'Se borra del todo el'**
  String get userDeletesOn;

  /// No description provided for @userSuspend.
  ///
  /// In es, this message translates to:
  /// **'Suspender'**
  String get userSuspend;

  /// No description provided for @userSuspendTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Suspender {email}?'**
  String userSuspendTitle(String email);

  /// No description provided for @userSuspendBody.
  ///
  /// In es, this message translates to:
  /// **'Se cierran todas sus sesiones al momento y no podrá entrar hasta que levantes la suspensión. Sus datos y sus eventos se conservan.'**
  String get userSuspendBody;

  /// No description provided for @userSuspended.
  ///
  /// In es, this message translates to:
  /// **'Cuenta suspendida.'**
  String get userSuspended;

  /// No description provided for @userUnsuspend.
  ///
  /// In es, this message translates to:
  /// **'Levantar la suspensión'**
  String get userUnsuspend;

  /// No description provided for @userUnsuspendTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Levantar la suspensión de {email}?'**
  String userUnsuspendTitle(String email);

  /// No description provided for @userUnsuspendBody.
  ///
  /// In es, this message translates to:
  /// **'Podrá volver a entrar con sus datos de siempre.'**
  String get userUnsuspendBody;

  /// No description provided for @userUnsuspended.
  ///
  /// In es, this message translates to:
  /// **'Suspensión levantada.'**
  String get userUnsuspended;

  /// No description provided for @userDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar la cuenta'**
  String get userDelete;

  /// No description provided for @userDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar la cuenta {email}?'**
  String userDeleteTitle(String email);

  /// No description provided for @userDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Es el mismo borrado que pide el usuario: se cierra su sesión, le llega un email y se borra del todo a los 30 días. Hasta entonces puede recuperarla entrando. Una cuenta dueña de eventos no se puede borrar.'**
  String get userDeleteBody;

  /// No description provided for @userDeleted.
  ///
  /// In es, this message translates to:
  /// **'Cuenta borrada. Se borra del todo el {date}.'**
  String userDeleted(DateTime date);

  /// No description provided for @userOwnsEvents.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta es dueña de eventos: hay que traspasarlos o borrarlos antes.'**
  String get userOwnsEvents;

  /// No description provided for @userChanged.
  ///
  /// In es, this message translates to:
  /// **'La cuenta ha cambiado mientras tanto; se ha recargado.'**
  String get userChanged;

  /// No description provided for @teamWithMembers.
  ///
  /// In es, this message translates to:
  /// **'Equipo {number} ({members})'**
  String teamWithMembers(int number, String members);

  /// No description provided for @ghostName.
  ///
  /// In es, this message translates to:
  /// **'{name} · comodín'**
  String ghostName(String name);

  /// No description provided for @planEmpty.
  ///
  /// In es, this message translates to:
  /// **'Nada pendiente'**
  String get planEmpty;

  /// No description provided for @planSummary.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 combate pendiente, empieza a las {time}} other{{count} combates pendientes, el primero a las {time}}}'**
  String planSummary(int count, String time);

  /// No description provided for @planHint.
  ///
  /// In es, this message translates to:
  /// **'Orden previsto de los combates recomendados si todo va según lo previsto (cada combate con su tiempo entero y el cambio). Las horas son estimadas.'**
  String get planHint;

  /// No description provided for @groupCreatedBy.
  ///
  /// In es, this message translates to:
  /// **'Hecho por {name}'**
  String groupCreatedBy(String name);

  /// No description provided for @userSupportLabel.
  ///
  /// In es, this message translates to:
  /// **'Soporte'**
  String get userSupportLabel;

  /// No description provided for @userSupportYes.
  ///
  /// In es, this message translates to:
  /// **'Sí: ve la pantalla Conexión en la app'**
  String get userSupportYes;

  /// No description provided for @userSupportEnable.
  ///
  /// In es, this message translates to:
  /// **'Activar soporte'**
  String get userSupportEnable;

  /// No description provided for @userSupportDisable.
  ///
  /// In es, this message translates to:
  /// **'Quitar soporte'**
  String get userSupportDisable;

  /// No description provided for @userSupportEnableTitle.
  ///
  /// In es, this message translates to:
  /// **'Activar soporte para {email}'**
  String userSupportEnableTitle(String email);

  /// No description provided for @userSupportEnableBody.
  ///
  /// In es, this message translates to:
  /// **'Verá la pantalla Conexión en los ajustes de la app (servidor, versión y día). Solo para quien da soporte: los clientes nunca la ven.'**
  String get userSupportEnableBody;

  /// No description provided for @userSupportDisableTitle.
  ///
  /// In es, this message translates to:
  /// **'Quitar soporte a {email}'**
  String userSupportDisableTitle(String email);

  /// No description provided for @userSupportDisableBody.
  ///
  /// In es, this message translates to:
  /// **'Dejará de ver la pantalla Conexión en la app.'**
  String get userSupportDisableBody;

  /// No description provided for @userSupportEnabled.
  ///
  /// In es, this message translates to:
  /// **'Soporte activado'**
  String get userSupportEnabled;

  /// No description provided for @userSupportDisabled.
  ///
  /// In es, this message translates to:
  /// **'Soporte quitado'**
  String get userSupportDisabled;

  /// No description provided for @importTitle.
  ///
  /// In es, this message translates to:
  /// **'Importar evento'**
  String get importTitle;

  /// No description provided for @importGiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Darle un evento'**
  String get importGiveTitle;

  /// No description provided for @importClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get importClose;

  /// No description provided for @importIntro.
  ///
  /// In es, this message translates to:
  /// **'Crea un evento nuevo en la cuenta de un club con la configuración de un paquete exportado. Entra sin personas.'**
  String get importIntro;

  /// No description provided for @importFile.
  ///
  /// In es, this message translates to:
  /// **'Fichero del evento'**
  String get importFile;

  /// No description provided for @importChooseFile.
  ///
  /// In es, this message translates to:
  /// **'Elegir fichero (.brackety o .zip)'**
  String get importChooseFile;

  /// No description provided for @importChangeFile.
  ///
  /// In es, this message translates to:
  /// **'Cambiar fichero'**
  String get importChangeFile;

  /// No description provided for @importFileInvalid.
  ///
  /// In es, this message translates to:
  /// **'Este fichero no es un paquete de Brackety. Exporta el evento otra vez con «Exportar paquete».'**
  String get importFileInvalid;

  /// No description provided for @importComes.
  ///
  /// In es, this message translates to:
  /// **'Lo que entra'**
  String get importComes;

  /// No description provided for @importStays.
  ///
  /// In es, this message translates to:
  /// **'Lo que se queda fuera'**
  String get importStays;

  /// No description provided for @importCategories.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin categorías} =1{1 categoría: {names}} other{{count} categorías: {names}}}'**
  String importCategories(int count, String names);

  /// No description provided for @importTests.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin pruebas} =1{1 prueba, {rulebooks} con reglamento} other{{count} pruebas, {rulebooks} con reglamento}}'**
  String importTests(int count, int rulebooks);

  /// No description provided for @importMats.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 tapiz, sin encargado} other{{count} tapices, sin encargado}}'**
  String importMats(int count);

  /// No description provided for @importRules.
  ///
  /// In es, this message translates to:
  /// **'Puntuación, avisos y podios'**
  String get importRules;

  /// No description provided for @importRulebook.
  ///
  /// In es, this message translates to:
  /// **'Reglamento general'**
  String get importRulebook;

  /// No description provided for @importParticipants.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 inscrito} other{{count} inscritos}}'**
  String importParticipants(int count);

  /// No description provided for @importStaff.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 persona del personal} other{{count} personas del personal}}'**
  String importStaff(int count);

  /// No description provided for @importClubs.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 club} other{{count} clubes}}'**
  String importClubs(int count);

  /// No description provided for @importResults.
  ///
  /// In es, this message translates to:
  /// **'Los grupos y resultados'**
  String get importResults;

  /// No description provided for @importRulebookMissing.
  ///
  /// In es, this message translates to:
  /// **'Reglamento general: no viene'**
  String get importRulebookMissing;

  /// No description provided for @importAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta del club'**
  String get importAccount;

  /// No description provided for @importSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Busca por email o nombre del club'**
  String get importSearchHint;

  /// No description provided for @importOnlyClubs.
  ///
  /// In es, this message translates to:
  /// **'Solo salen cuentas de club'**
  String get importOnlyClubs;

  /// No description provided for @importNoClubs.
  ///
  /// In es, this message translates to:
  /// **'Ninguna cuenta de club coincide.'**
  String get importNoClubs;

  /// No description provided for @importChangeAccount.
  ///
  /// In es, this message translates to:
  /// **'Cambiar cuenta'**
  String get importChangeAccount;

  /// No description provided for @importName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get importName;

  /// No description provided for @importChooseDate.
  ///
  /// In es, this message translates to:
  /// **'Elegir fecha'**
  String get importChooseDate;

  /// No description provided for @importDate.
  ///
  /// In es, this message translates to:
  /// **'{date}'**
  String importDate(DateTime date);

  /// No description provided for @importMissing.
  ///
  /// In es, this message translates to:
  /// **'Elige el fichero, la cuenta, el nombre y la fecha para seguir.'**
  String get importMissing;

  /// No description provided for @importCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get importCancel;

  /// No description provided for @importCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear evento'**
  String get importCreate;

  /// No description provided for @importCreateFor.
  ///
  /// In es, this message translates to:
  /// **'Crear evento en {email}'**
  String importCreateFor(String email);

  /// No description provided for @importCreating.
  ///
  /// In es, this message translates to:
  /// **'Creando…'**
  String get importCreating;

  /// No description provided for @importDone.
  ///
  /// In es, this message translates to:
  /// **'Evento creado en la cuenta de {email}'**
  String importDone(String email);

  /// No description provided for @importDoneDetail.
  ///
  /// In es, this message translates to:
  /// **'«{name}», {date}. Está sin inscritos ni personal: el club los añade desde la app.'**
  String importDoneDetail(String name, DateTime date);

  /// No description provided for @importDoneRulebook.
  ///
  /// In es, this message translates to:
  /// **'El reglamento general no venía en el fichero: el club puede subirlo desde la app.'**
  String get importDoneRulebook;

  /// No description provided for @importSeeEvent.
  ///
  /// In es, this message translates to:
  /// **'Ver el evento'**
  String get importSeeEvent;

  /// No description provided for @importAnother.
  ///
  /// In es, this message translates to:
  /// **'Importar otro'**
  String get importAnother;

  /// No description provided for @userGiveEvent.
  ///
  /// In es, this message translates to:
  /// **'Darle un evento'**
  String get userGiveEvent;

  /// No description provided for @reportsTitle.
  ///
  /// In es, this message translates to:
  /// **'Reportes'**
  String get reportsTitle;

  /// No description provided for @reportsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay ningún reporte aquí.'**
  String get reportsEmpty;

  /// No description provided for @reportFilterOpen.
  ///
  /// In es, this message translates to:
  /// **'Abiertos'**
  String get reportFilterOpen;

  /// No description provided for @reportFilterInReview.
  ///
  /// In es, this message translates to:
  /// **'En revisión'**
  String get reportFilterInReview;

  /// No description provided for @reportFilterClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrados'**
  String get reportFilterClosed;

  /// No description provided for @reportFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get reportFilterAll;

  /// No description provided for @reportType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get reportType;

  /// No description provided for @reportAuthor.
  ///
  /// In es, this message translates to:
  /// **'Autor'**
  String get reportAuthor;

  /// No description provided for @reportNoAuthor.
  ///
  /// In es, this message translates to:
  /// **'Cuenta borrada'**
  String get reportNoAuthor;

  /// No description provided for @reportEvent.
  ///
  /// In es, this message translates to:
  /// **'Evento'**
  String get reportEvent;

  /// No description provided for @reportNoEvent.
  ///
  /// In es, this message translates to:
  /// **'Evento borrado'**
  String get reportNoEvent;

  /// No description provided for @reportSent.
  ///
  /// In es, this message translates to:
  /// **'Enviado'**
  String get reportSent;

  /// No description provided for @reportStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get reportStatus;

  /// No description provided for @reportNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get reportNotes;

  /// No description provided for @reportNotesHint.
  ///
  /// In es, this message translates to:
  /// **'Solo las ves tú. El autor ve el estado.'**
  String get reportNotesHint;

  /// No description provided for @reportSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get reportSave;

  /// No description provided for @reportSaved.
  ///
  /// In es, this message translates to:
  /// **'Cambios guardados.'**
  String get reportSaved;

  /// No description provided for @reportGone.
  ///
  /// In es, this message translates to:
  /// **'Este reporte ya no existe.'**
  String get reportGone;

  /// No description provided for @reportDate.
  ///
  /// In es, this message translates to:
  /// **'{date}, {time}'**
  String reportDate(DateTime date, DateTime time);

  /// No description provided for @eventColumnState.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get eventColumnState;

  /// No description provided for @eventStateNotStarted.
  ///
  /// In es, this message translates to:
  /// **'Sin empezar'**
  String get eventStateNotStarted;

  /// No description provided for @eventStateInProgress.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get eventStateInProgress;

  /// No description provided for @eventStateFinished.
  ///
  /// In es, this message translates to:
  /// **'Finalizado'**
  String get eventStateFinished;

  /// No description provided for @eventStateBlocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado'**
  String get eventStateBlocked;

  /// No description provided for @eventStateDeleted.
  ///
  /// In es, this message translates to:
  /// **'Se borra el {date}'**
  String eventStateDeleted(DateTime date);

  /// No description provided for @eventEntriesInMats.
  ///
  /// In es, this message translates to:
  /// **'{entries}, en {mats, plural, =1{1 tapiz} other{{mats} tapices}}'**
  String eventEntriesInMats(int entries, int mats);

  /// No description provided for @eventCuts.
  ///
  /// In es, this message translates to:
  /// **'Cambios que cortan el evento'**
  String get eventCuts;

  /// No description provided for @eventBlockedTitle.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado desde el {date}.'**
  String eventBlockedTitle(DateTime date);

  /// No description provided for @eventBlockedBody.
  ///
  /// In es, this message translates to:
  /// **'El club y su equipo solo pueden consultarlo.'**
  String get eventBlockedBody;

  /// No description provided for @eventDeletedTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrado. Se borra del todo el {date}.'**
  String eventDeletedTitle(DateTime date);

  /// No description provided for @eventDeletedBody.
  ///
  /// In es, this message translates to:
  /// **'Nadie más lo ve. Hasta ese día puedes recuperarlo con todos sus datos.'**
  String get eventDeletedBody;

  /// No description provided for @eventBlock.
  ///
  /// In es, this message translates to:
  /// **'Bloquear'**
  String get eventBlock;

  /// No description provided for @eventBlockTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Bloquear {name}?'**
  String eventBlockTitle(Object name);

  /// No description provided for @eventBlockBody.
  ///
  /// In es, this message translates to:
  /// **'El club y su equipo podrán verlo, pero no cambiar nada, tampoco el marcador. Le llega un correo al dueño, sin el motivo.'**
  String get eventBlockBody;

  /// No description provided for @eventBlockDone.
  ///
  /// In es, this message translates to:
  /// **'Evento bloqueado.'**
  String get eventBlockDone;

  /// No description provided for @eventBlockFailed.
  ///
  /// In es, this message translates to:
  /// **'No se ha bloqueado.'**
  String get eventBlockFailed;

  /// No description provided for @eventUnblock.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear'**
  String get eventUnblock;

  /// No description provided for @eventUnblockTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Desbloquear {name}?'**
  String eventUnblockTitle(Object name);

  /// No description provided for @eventUnblockBody.
  ///
  /// In es, this message translates to:
  /// **'El club y su equipo podrán volver a cambiarlo. Le llega un correo al dueño, sin el motivo.'**
  String get eventUnblockBody;

  /// No description provided for @eventUnblockDone.
  ///
  /// In es, this message translates to:
  /// **'Evento desbloqueado.'**
  String get eventUnblockDone;

  /// No description provided for @eventUnblockFailed.
  ///
  /// In es, this message translates to:
  /// **'No se ha desbloqueado.'**
  String get eventUnblockFailed;

  /// No description provided for @eventDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar el evento'**
  String get eventDelete;

  /// No description provided for @eventDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar {name}?'**
  String eventDeleteTitle(Object name);

  /// No description provided for @eventDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Desaparece para el club y su equipo al momento. Se borra del todo a los 30 días, con sus inscritos y resultados. Hasta entonces puedes recuperarlo. Le llega un correo al dueño, sin el motivo.'**
  String get eventDeleteBody;

  /// No description provided for @eventDeleteDone.
  ///
  /// In es, this message translates to:
  /// **'Evento borrado.'**
  String get eventDeleteDone;

  /// No description provided for @eventDeleteFailed.
  ///
  /// In es, this message translates to:
  /// **'No se ha borrado.'**
  String get eventDeleteFailed;

  /// No description provided for @eventRestore.
  ///
  /// In es, this message translates to:
  /// **'Recuperar el evento'**
  String get eventRestore;

  /// No description provided for @eventRestoreTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Recuperar {name}?'**
  String eventRestoreTitle(Object name);

  /// No description provided for @eventRestoreBody.
  ///
  /// In es, this message translates to:
  /// **'El club y su equipo vuelven a verlo con todos sus datos. Le llega un correo al dueño, sin el motivo.'**
  String get eventRestoreBody;

  /// No description provided for @eventRestoreDone.
  ///
  /// In es, this message translates to:
  /// **'Evento recuperado.'**
  String get eventRestoreDone;

  /// No description provided for @eventRestoreFailed.
  ///
  /// In es, this message translates to:
  /// **'No se ha recuperado.'**
  String get eventRestoreFailed;

  /// No description provided for @eventPhaseTaken.
  ///
  /// In es, this message translates to:
  /// **'La liga ya tiene otra fase con ese número. Borra esa antes si quieres recuperar esta.'**
  String get eventPhaseTaken;

  /// No description provided for @eventOwnerDeleted.
  ///
  /// In es, this message translates to:
  /// **'La cuenta de su dueño está borrada.'**
  String get eventOwnerDeleted;

  /// No description provided for @eventChange.
  ///
  /// In es, this message translates to:
  /// **'Corregir datos'**
  String get eventChange;

  /// No description provided for @eventChangeSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get eventChangeSave;

  /// No description provided for @eventChangeDone.
  ///
  /// In es, this message translates to:
  /// **'Cambios guardados.'**
  String get eventChangeDone;

  /// No description provided for @eventChangeFailed.
  ///
  /// In es, this message translates to:
  /// **'No se han guardado los cambios.'**
  String get eventChangeFailed;

  /// No description provided for @eventChangeInvalid.
  ///
  /// In es, this message translates to:
  /// **'Esa cuenta no puede tener eventos: elige otra cuenta de club activa.'**
  String get eventChangeInvalid;

  /// No description provided for @eventDateLocked.
  ///
  /// In es, this message translates to:
  /// **'No se puede cambiar: ya hay grupos, y la edad de cada uno depende de ella.'**
  String get eventDateLocked;

  /// No description provided for @eventOwnerChange.
  ///
  /// In es, this message translates to:
  /// **'Cambia de dueño.'**
  String get eventOwnerChange;

  /// No description provided for @eventOwnerChangeBody.
  ///
  /// In es, this message translates to:
  /// **'{old} deja de ver el evento.'**
  String eventOwnerChangeBody(Object old);

  /// No description provided for @eventOwnerChangeLeague.
  ///
  /// In es, this message translates to:
  /// **'Cambia de dueño la liga entera.'**
  String get eventOwnerChangeLeague;

  /// No description provided for @eventOwnerChangeLeagueBody.
  ///
  /// In es, this message translates to:
  /// **'Todas las fases de {league} pasan a {next} y {old} deja de verlas.'**
  String eventOwnerChangeLeagueBody(Object league, Object next, Object old);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
