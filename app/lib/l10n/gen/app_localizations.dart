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

  /// No description provided for @liveNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get liveNow;

  /// No description provided for @liveLegendDone.
  ///
  /// In es, this message translates to:
  /// **'Disputado'**
  String get liveLegendDone;

  /// No description provided for @liveLegendLive.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get liveLegendLive;

  /// No description provided for @liveLegendTodo.
  ///
  /// In es, this message translates to:
  /// **'Por disputar'**
  String get liveLegendTodo;

  /// No description provided for @liveAgendaEnds.
  ///
  /// In es, this message translates to:
  /// **'Acaba hacia las {time}'**
  String liveAgendaEnds(String time);

  /// No description provided for @liveAgendaDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 grupo disputado} other{{count} grupos disputados}}'**
  String liveAgendaDone(int count);

  /// No description provided for @liveAgendaTimes.
  ///
  /// In es, this message translates to:
  /// **'de {from} a {to}'**
  String liveAgendaTimes(String from, String to);

  /// No description provided for @liveNotStarted.
  ///
  /// In es, this message translates to:
  /// **'El evento aún no ha comenzado. El día del evento verás aquí lo que falta para comenzarlo.'**
  String get liveNotStarted;

  /// No description provided for @liveFinishedAt.
  ///
  /// In es, this message translates to:
  /// **'Finalizado a las {time}'**
  String liveFinishedAt(String time);

  /// No description provided for @liveStartedAt.
  ///
  /// In es, this message translates to:
  /// **'En curso desde las {time}'**
  String liveStartedAt(String time);

  /// No description provided for @liveRecentTitle.
  ///
  /// In es, this message translates to:
  /// **'Últimos resultados'**
  String get liveRecentTitle;

  /// No description provided for @liveRecentEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no ha acabado ningún combate.'**
  String get liveRecentEmpty;

  /// No description provided for @liveRecentMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más (quedan {count})'**
  String liveRecentMore(int count);

  /// No description provided for @matShort.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {mat}'**
  String matShort(int mat);

  /// No description provided for @liveRecentAllMats.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get liveRecentAllMats;

  /// No description provided for @liveResultDraw.
  ///
  /// In es, this message translates to:
  /// **'Empate'**
  String get liveResultDraw;

  /// No description provided for @liveResultDisqualified.
  ///
  /// In es, this message translates to:
  /// **'Descalificación de {name}'**
  String liveResultDisqualified(String name);

  /// No description provided for @liveTagDisqualified.
  ///
  /// In es, this message translates to:
  /// **'Descalificación'**
  String get liveTagDisqualified;

  /// No description provided for @liveTagMatManager.
  ///
  /// In es, this message translates to:
  /// **'Decidió el encargado'**
  String get liveTagMatManager;

  /// No description provided for @liveResultLength.
  ///
  /// In es, this message translates to:
  /// **'Duró {length}'**
  String liveResultLength(String length);

  /// No description provided for @matsMoveGroups.
  ///
  /// In es, this message translates to:
  /// **'Mover grupos entre tapices'**
  String get matsMoveGroups;

  /// No description provided for @matsInUse.
  ///
  /// In es, this message translates to:
  /// **'En uso'**
  String get matsInUse;

  /// No description provided for @matsChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get matsChange;

  /// No description provided for @matsChooseMatManager.
  ///
  /// In es, this message translates to:
  /// **'Encargado del tapiz {mat}'**
  String matsChooseMatManager(int mat);

  /// No description provided for @matsGroupsProgress.
  ///
  /// In es, this message translates to:
  /// **'{groups, plural, =1{1 grupo} other{{groups} grupos}}, {progress} combates'**
  String matsGroupsProgress(int groups, String progress);

  /// No description provided for @importOpsHint.
  ///
  /// In es, this message translates to:
  /// **'Si el móvil o la tableta de un encargado perdió la conexión, guarda sus acciones en un archivo desde el icono de la nube. Súbelo aquí tal cual, sin abrirlo ni editarlo: va firmado por ese dispositivo.'**
  String get importOpsHint;

  /// No description provided for @importOpsPick.
  ///
  /// In es, this message translates to:
  /// **'Subir archivo del dispositivo'**
  String get importOpsPick;

  /// No description provided for @importOpsUnsigned.
  ///
  /// In es, this message translates to:
  /// **'El archivo no lleva firma: es de una versión anterior. Actualiza la app del dispositivo y guárdalo otra vez.'**
  String get importOpsUnsigned;

  /// No description provided for @importOpsBadSignature.
  ///
  /// In es, this message translates to:
  /// **'El archivo se ha cambiado después de guardarlo, o no es de un dispositivo. No se ha importado nada.'**
  String get importOpsBadSignature;

  /// No description provided for @importOpsOtherMat.
  ///
  /// In es, this message translates to:
  /// **'El archivo tiene combates de un tapiz que no es de ese encargado. No se ha importado nada.'**
  String get importOpsOtherMat;

  /// No description provided for @importOpsNotStaff.
  ///
  /// In es, this message translates to:
  /// **'Quien firmó el archivo no puede puntuar en este evento. No se ha importado nada.'**
  String get importOpsNotStaff;

  /// No description provided for @importOpsOutOfTime.
  ///
  /// In es, this message translates to:
  /// **'El archivo tiene acciones de antes de comenzar el evento o de más tarde que ahora. No se ha importado nada.'**
  String get importOpsOutOfTime;

  /// No description provided for @resultsByGroup.
  ///
  /// In es, this message translates to:
  /// **'Por grupos'**
  String get resultsByGroup;

  /// No description provided for @resultsByCategory.
  ///
  /// In es, this message translates to:
  /// **'Por categoría'**
  String get resultsByCategory;

  /// No description provided for @resultsGlobal.
  ///
  /// In es, this message translates to:
  /// **'Global'**
  String get resultsGlobal;

  /// No description provided for @resultsSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre'**
  String get resultsSearch;

  /// No description provided for @resultsExport.
  ///
  /// In es, this message translates to:
  /// **'Exportar clasificaciones'**
  String get resultsExport;

  /// No description provided for @resultsNoMatch.
  ///
  /// In es, this message translates to:
  /// **'Nadie con ese nombre.'**
  String get resultsNoMatch;

  /// No description provided for @resultsPeople.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 persona} other{{count} personas}}'**
  String resultsPeople(int count);

  /// No description provided for @resultsShowLess.
  ///
  /// In es, this message translates to:
  /// **'Ver menos'**
  String get resultsShowLess;

  /// No description provided for @resultsShowAll.
  ///
  /// In es, this message translates to:
  /// **'Ver los {count}'**
  String resultsShowAll(int count);

  /// No description provided for @settingsSectionDownloads.
  ///
  /// In es, this message translates to:
  /// **'Descargas y copias'**
  String get settingsSectionDownloads;

  /// No description provided for @settingsSectionDownloadsHint.
  ///
  /// In es, this message translates to:
  /// **'Archivos del evento y copia completa'**
  String get settingsSectionDownloadsHint;

  /// No description provided for @settingsGroupEvent.
  ///
  /// In es, this message translates to:
  /// **'El evento'**
  String get settingsGroupEvent;

  /// No description provided for @settingsGroupCompetition.
  ///
  /// In es, this message translates to:
  /// **'Deporte'**
  String get settingsGroupCompetition;

  /// No description provided for @settingsGroupPeople.
  ///
  /// In es, this message translates to:
  /// **'Personas'**
  String get settingsGroupPeople;

  /// No description provided for @settingsGroupData.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get settingsGroupData;

  /// No description provided for @settingsAboutEvent.
  ///
  /// In es, this message translates to:
  /// **'Cómo se llama, cuándo y dónde es, y cómo se compite.'**
  String get settingsAboutEvent;

  /// No description provided for @settingsAboutRulebook.
  ///
  /// In es, this message translates to:
  /// **'Los reglamentos y demás documentos del evento.'**
  String get settingsAboutRulebook;

  /// No description provided for @settingsAboutCategories.
  ///
  /// In es, this message translates to:
  /// **'Quién compite en cada categoría y cómo.'**
  String get settingsAboutCategories;

  /// No description provided for @settingsAboutTests.
  ///
  /// In es, this message translates to:
  /// **'Las pruebas del evento. Toca una para ver y cambiar todo lo suyo.'**
  String get settingsAboutTests;

  /// No description provided for @settingsAboutStaff.
  ///
  /// In es, this message translates to:
  /// **'Quién ayuda en el evento y qué puede hacer cada uno.'**
  String get settingsAboutStaff;

  /// No description provided for @settingsAboutOrganizations.
  ///
  /// In es, this message translates to:
  /// **'Los clubes que inscriben participantes.'**
  String get settingsAboutOrganizations;

  /// No description provided for @settingsAboutDownloads.
  ///
  /// In es, this message translates to:
  /// **'Los archivos del evento, su copia completa y quién descargó datos personales.'**
  String get settingsAboutDownloads;

  /// No description provided for @downloadsWebOnly.
  ///
  /// In es, this message translates to:
  /// **'Las descargas se hacen desde la web, en un ordenador.'**
  String get downloadsWebOnly;

  /// No description provided for @downloadsFiles.
  ///
  /// In es, this message translates to:
  /// **'Archivos'**
  String get downloadsFiles;

  /// No description provided for @downloadsCustomHint.
  ///
  /// In es, this message translates to:
  /// **'Elige columnas, filtros y orden'**
  String get downloadsCustomHint;

  /// No description provided for @downloadsCopies.
  ///
  /// In es, this message translates to:
  /// **'Copias'**
  String get downloadsCopies;

  /// No description provided for @downloadsFullHint.
  ///
  /// In es, this message translates to:
  /// **'Todo el evento en un archivo .zip'**
  String get downloadsFullHint;

  /// No description provided for @downloadsImportResultsHint.
  ///
  /// In es, this message translates to:
  /// **'Los resultados del servidor del pabellón'**
  String get downloadsImportResultsHint;

  /// No description provided for @syncExportUnsigned.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 acción no se ha guardado: este dispositivo nunca abrió su tapiz con conexión} other{{count} acciones no se han guardado: este dispositivo nunca abrió su tapiz con conexión}}'**
  String syncExportUnsigned(int count);

  /// No description provided for @draftGhostTeamPanelHint.
  ///
  /// In es, this message translates to:
  /// **'Hasta 3 equipos comodín: combaten pero no puntúan. Uno de otro grupo lo es siempre.'**
  String get draftGhostTeamPanelHint;

  /// No description provided for @teamJoinsAsWildcard.
  ///
  /// In es, this message translates to:
  /// **'Toca para que entre como equipo comodín'**
  String get teamJoinsAsWildcard;

  /// No description provided for @ghostTeamPageTitle.
  ///
  /// In es, this message translates to:
  /// **'Formar equipo comodín'**
  String get ghostTeamPageTitle;

  /// No description provided for @ghostTeamSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar alumno'**
  String get ghostTeamSearch;

  /// No description provided for @formGhostTeam.
  ///
  /// In es, this message translates to:
  /// **'Formar equipo comodín con alumnos sueltos'**
  String get formGhostTeam;

  /// No description provided for @teamPickWildcards.
  ///
  /// In es, this message translates to:
  /// **'Elegir comodines'**
  String get teamPickWildcards;

  /// No description provided for @matLaterTest.
  ///
  /// In es, this message translates to:
  /// **'Después: primero se acaba la prueba anterior en este tapiz'**
  String get matLaterTest;

  /// No description provided for @matReservedElsewhere.
  ///
  /// In es, this message translates to:
  /// **'Alguien de este combate lo espera ahora el tapiz {mat}'**
  String matReservedElsewhere(int mat);

  /// No description provided for @matAfterIndividual.
  ///
  /// In es, this message translates to:
  /// **'Después de tu grupo individual'**
  String get matAfterIndividual;

  /// No description provided for @matPlannedAt.
  ///
  /// In es, this message translates to:
  /// **'Previsto hacia las {time}'**
  String matPlannedAt(String time);

  /// No description provided for @controlMenu.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get controlMenu;

  /// No description provided for @permissionMoveGroups.
  ///
  /// In es, this message translates to:
  /// **'Mover grupos entre tapices'**
  String get permissionMoveGroups;

  /// No description provided for @permissionPersonalData.
  ///
  /// In es, this message translates to:
  /// **'Descargar datos personales'**
  String get permissionPersonalData;

  /// No description provided for @matGroupsTitle.
  ///
  /// In es, this message translates to:
  /// **'Grupos por tapiz'**
  String get matGroupsTitle;

  /// No description provided for @matGroupsFinished.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 terminado} other{{count} terminados}}'**
  String matGroupsFinished(int count);

  /// No description provided for @matGroupsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin grupos por acabar'**
  String get matGroupsEmpty;

  /// No description provided for @matGroupsMoveGroup.
  ///
  /// In es, this message translates to:
  /// **'Mover el grupo {number}'**
  String matGroupsMoveGroup(int number);

  /// No description provided for @matGroupsInProgress.
  ///
  /// In es, this message translates to:
  /// **'En combate: no se puede mover'**
  String get matGroupsInProgress;

  /// No description provided for @matGroupsProgress.
  ///
  /// In es, this message translates to:
  /// **'{played} de {matches} disputados'**
  String matGroupsProgress(int played, int matches);

  /// No description provided for @matGroupsDisabled.
  ///
  /// In es, this message translates to:
  /// **'Inhabilitado'**
  String get matGroupsDisabled;

  /// No description provided for @matGroupsDropHere.
  ///
  /// In es, this message translates to:
  /// **'Suelta aquí para moverlo al tapiz {number}'**
  String matGroupsDropHere(int number);

  /// No description provided for @matGroupsGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number} · {category}'**
  String matGroupsGroup(int number, String category);

  /// No description provided for @matGroupsDragHint.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsado un grupo y arrástralo a otro tapiz, o usa «Mover a…».'**
  String get matGroupsDragHint;

  /// No description provided for @controlDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho'**
  String get controlDone;

  /// No description provided for @controlError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo hacer el cambio. Recarga y vuelve a intentarlo.'**
  String get controlError;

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

  /// No description provided for @controlMatBusy.
  ///
  /// In es, this message translates to:
  /// **'Hay un combate en curso en este tapiz: espera a que acabe.'**
  String get controlMatBusy;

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
  /// **'Elige a qué tapiz va cada grupo con combates pendientes (Automático: el que acabe antes). Los combates de equipos se reparten entre los demás tapices. Para volver a usarlo, «Reactivar tapiz» en Tapices le devuelve su encargado.'**
  String get controlDisableMatBody;

  /// No description provided for @controlMatDisabled.
  ///
  /// In es, this message translates to:
  /// **'Tapiz inhabilitado: {groups, plural, =0{ningún grupo movido} =1{1 grupo movido} other{{groups} grupos movidos}}{pool, plural, =0{} =1{, 1 combate de equipos vuelve al bote} other{, {pool} combates de equipos vuelven al bote}}.'**
  String controlMatDisabled(int groups, int pool);

  /// No description provided for @controlPickMat.
  ///
  /// In es, this message translates to:
  /// **'¿A qué tapiz?'**
  String get controlPickMat;

  /// No description provided for @controlEnableMat.
  ///
  /// In es, this message translates to:
  /// **'Reactivar tapiz'**
  String get controlEnableMat;

  /// No description provided for @controlMatEnabled.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number} reactivado con su encargado.'**
  String controlMatEnabled(int number);

  /// No description provided for @controlMatNotDisabled.
  ///
  /// In es, this message translates to:
  /// **'Este tapiz ya está en uso.'**
  String get controlMatNotDisabled;

  /// No description provided for @controlMatManagerTaken.
  ///
  /// In es, this message translates to:
  /// **'Su encargado ya no está libre: asígnale uno en Configuración.'**
  String get controlMatManagerTaken;

  /// No description provided for @matDisabled.
  ///
  /// In es, this message translates to:
  /// **'Inhabilitado'**
  String get matDisabled;

  /// No description provided for @matDisabledSince.
  ///
  /// In es, this message translates to:
  /// **'Inhabilitado desde las {time}'**
  String matDisabledSince(String time);

  /// No description provided for @matDisabledMatManager.
  ///
  /// In es, this message translates to:
  /// **'Encargado: {name}'**
  String matDisabledMatManager(String name);

  /// No description provided for @controlNoOtherMat.
  ///
  /// In es, this message translates to:
  /// **'No hay otro tapiz en uso.'**
  String get controlNoOtherMat;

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
  /// **'{red} contra {blue} podrá empezar aunque alguien no haya descansado. Queda registrado quién lo permitió.'**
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
  /// **'Cambiar el orden de los combates'**
  String get controlReorder;

  /// No description provided for @controlReorderHint.
  ///
  /// In es, this message translates to:
  /// **'Arrastra para ordenar los combates pendientes. Los jugados no cambian.'**
  String get controlReorderHint;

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

  /// No description provided for @settingsMatNeedsMatManager.
  ///
  /// In es, this message translates to:
  /// **'Ese tapiz tiene combates por jugar: no puede quedarse sin encargado. Pon otro encargado o espera a que acaben.'**
  String get settingsMatNeedsMatManager;

  /// No description provided for @refusalResting.
  ///
  /// In es, this message translates to:
  /// **'Todavía no: alguien de este combate no ha cumplido el descanso mínimo desde su último combate. Espera a que se desbloquee en el tablero.'**
  String get refusalResting;

  /// No description provided for @cornerFightingNow.
  ///
  /// In es, this message translates to:
  /// **'Luchando en el tapiz {mat}'**
  String cornerFightingNow(int mat);

  /// No description provided for @cornerFighting.
  ///
  /// In es, this message translates to:
  /// **'Luchando en el tapiz {mat} · libre hacia las {time}'**
  String cornerFighting(int mat, String time);

  /// No description provided for @cornerResting.
  ///
  /// In es, this message translates to:
  /// **'Descansando hasta las {time}'**
  String cornerResting(String time);

  /// No description provided for @cornerPending.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Le queda otro combate} other{Le quedan {count} combates}} en tapiz {mats}'**
  String cornerPending(int count, String mats);

  /// No description provided for @cornerPendingHere.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Le queda otro combate} other{Le quedan {count} combates}}'**
  String cornerPendingHere(int count);

  /// No description provided for @rulebookTitle.
  ///
  /// In es, this message translates to:
  /// **'Reglamento y documentos'**
  String get rulebookTitle;

  /// No description provided for @rulebookTitleEvent.
  ///
  /// In es, this message translates to:
  /// **'Reglamento y documentos'**
  String get rulebookTitleEvent;

  /// No description provided for @rulebookHint.
  ///
  /// In es, this message translates to:
  /// **'El PDF con el reglamento general. Los encargados lo abren desde «Documentos» en su tapiz, también en el portátil del pabellón (va dentro del paquete del evento).'**
  String get rulebookHint;

  /// No description provided for @rulebookGeneralNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay reglamento general.'**
  String get rulebookGeneralNone;

  /// No description provided for @rulebookPerTest.
  ///
  /// In es, this message translates to:
  /// **'Reglamento de cada prueba'**
  String get rulebookPerTest;

  /// No description provided for @rulebookPerTestHint.
  ///
  /// In es, this message translates to:
  /// **'Las normas propias de cada prueba. Quien la lleva lo abre desde ella durante el evento.'**
  String get rulebookPerTestHint;

  /// No description provided for @rulebookNone.
  ///
  /// In es, this message translates to:
  /// **'Sin reglamento'**
  String get rulebookNone;

  /// No description provided for @rulebookUpload.
  ///
  /// In es, this message translates to:
  /// **'Subir PDF'**
  String get rulebookUpload;

  /// No description provided for @rulebookReplace.
  ///
  /// In es, this message translates to:
  /// **'Cambiar PDF'**
  String get rulebookReplace;

  /// No description provided for @rulebookOpen.
  ///
  /// In es, this message translates to:
  /// **'Ver reglamento'**
  String get rulebookOpen;

  /// No description provided for @rulebookRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get rulebookRemove;

  /// No description provided for @rulebookChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get rulebookChange;

  /// No description provided for @rulebookUploaded.
  ///
  /// In es, this message translates to:
  /// **'Reglamento subido'**
  String get rulebookUploaded;

  /// No description provided for @rulebookUploadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo subir: tiene que ser un PDF de hasta 10 MB.'**
  String get rulebookUploadError;

  /// No description provided for @rulebookUploadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo subir el reglamento. Comprueba la conexión e inténtalo otra vez.'**
  String get rulebookUploadFailed;

  /// No description provided for @fileUploadWebOnly.
  ///
  /// In es, this message translates to:
  /// **'Subir archivos solo se puede desde la web por ahora.'**
  String get fileUploadWebOnly;

  /// No description provided for @rulebookRemoveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo quitar el reglamento.'**
  String get rulebookRemoveError;

  /// No description provided for @rulebookOpenError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el reglamento. Comprueba la conexión.'**
  String get rulebookOpenError;

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Brackety'**
  String get appTitle;

  /// No description provided for @navConnection.
  ///
  /// In es, this message translates to:
  /// **'Conexión'**
  String get navConnection;

  /// No description provided for @connectionSupportHint.
  ///
  /// In es, this message translates to:
  /// **'Servidor, versión y día del servidor. Solo soporte.'**
  String get connectionSupportHint;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get loading;

  /// No description provided for @noServer.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión con el servidor.'**
  String get noServer;

  /// No description provided for @unexpectedError.
  ///
  /// In es, this message translates to:
  /// **'Algo ha ido mal. Inténtalo de nuevo.'**
  String get unexpectedError;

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

  /// No description provided for @continueAction.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueAction;

  /// No description provided for @fieldRequired.
  ///
  /// In es, this message translates to:
  /// **'Campo obligatorio.'**
  String get fieldRequired;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un email válido.'**
  String get emailInvalid;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 10 caracteres.'**
  String get passwordHint;

  /// No description provided for @passwordTooShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña necesita al menos 10 caracteres.'**
  String get passwordTooShort;

  /// No description provided for @passwordTooLong.
  ///
  /// In es, this message translates to:
  /// **'La contraseña admite como máximo 128 caracteres.'**
  String get passwordTooLong;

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

  /// No description provided for @goToLogin.
  ///
  /// In es, this message translates to:
  /// **'Ir a iniciar sesión'**
  String get goToLogin;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get loginTitle;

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
  /// **'Cuenta bloqueada 15 minutos por demasiados intentos fallidos. Si necesitas ayuda, indica el código {lockId}.'**
  String loginLocked(String lockId);

  /// No description provided for @loginForgot.
  ///
  /// In es, this message translates to:
  /// **'¿Has olvidado la contraseña?'**
  String get loginForgot;

  /// No description provided for @loginNoAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Aún no tienes cuenta?'**
  String get loginNoAccount;

  /// No description provided for @loginPasswordChanged.
  ///
  /// In es, this message translates to:
  /// **'Contraseña cambiada. Ya puedes entrar con la nueva.'**
  String get loginPasswordChanged;

  /// No description provided for @loginDemoAccounts.
  ///
  /// In es, this message translates to:
  /// **'Cuentas de prueba (solo en desarrollo)'**
  String get loginDemoAccounts;

  /// No description provided for @restoreTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuenta pendiente de borrado'**
  String get restoreTitle;

  /// No description provided for @restoreBody.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta se borrará el {date}. ¿Quieres recuperarla?'**
  String restoreBody(String date);

  /// No description provided for @restoreConfirm.
  ///
  /// In es, this message translates to:
  /// **'Recuperar cuenta'**
  String get restoreConfirm;

  /// No description provided for @restoreExpired.
  ///
  /// In es, this message translates to:
  /// **'Ha pasado demasiado tiempo. Vuelve a entrar para recuperar la cuenta.'**
  String get restoreExpired;

  /// No description provided for @registerTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear una cuenta'**
  String get registerTitle;

  /// No description provided for @registerSubmit.
  ///
  /// In es, this message translates to:
  /// **'Crear la cuenta'**
  String get registerSubmit;

  /// No description provided for @registerBirthDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get registerBirthDate;

  /// No description provided for @registerUnderage.
  ///
  /// In es, this message translates to:
  /// **'Los menores de 14 años no pueden crear su propia cuenta. Su padre, madre o tutor lo da de alta desde su cuenta añadiendo un perfil de menor (disponible próximamente).'**
  String get registerUnderage;

  /// No description provided for @registerProfile.
  ///
  /// In es, this message translates to:
  /// **'Tipo de cuenta'**
  String get registerProfile;

  /// No description provided for @registerProfileRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige el tipo de cuenta.'**
  String get registerProfileRequired;

  /// No description provided for @profileClub.
  ///
  /// In es, this message translates to:
  /// **'Club'**
  String get profileClub;

  /// No description provided for @profileClubHint.
  ///
  /// In es, this message translates to:
  /// **'Organiza eventos e inscribe a sus deportistas.'**
  String get profileClubHint;

  /// No description provided for @profileExternalEntity.
  ///
  /// In es, this message translates to:
  /// **'Entidad externa'**
  String get profileExternalEntity;

  /// No description provided for @profileExternalEntityHint.
  ///
  /// In es, this message translates to:
  /// **'Federación, ayuntamiento u otra entidad que organiza eventos.'**
  String get profileExternalEntityHint;

  /// No description provided for @profileHelper.
  ///
  /// In es, this message translates to:
  /// **'Ayudante'**
  String get profileHelper;

  /// No description provided for @profileHelperHint.
  ///
  /// In es, this message translates to:
  /// **'Colabora en los eventos: grupos, mesa o llevar un tapiz.'**
  String get profileHelperHint;

  /// No description provided for @profileExternal.
  ///
  /// In es, this message translates to:
  /// **'Externo'**
  String get profileExternal;

  /// No description provided for @profileExternalHint.
  ///
  /// In es, this message translates to:
  /// **'Sigue eventos y resultados sin pertenecer a un club.'**
  String get profileExternalHint;

  /// No description provided for @profileStudent.
  ///
  /// In es, this message translates to:
  /// **'Alumno'**
  String get profileStudent;

  /// No description provided for @profileStudentHint.
  ///
  /// In es, this message translates to:
  /// **'Deportista que compite con su club.'**
  String get profileStudentHint;

  /// No description provided for @registerAccept.
  ///
  /// In es, this message translates to:
  /// **'Acepto los {terms} y la {privacy}.'**
  String registerAccept(String terms, String privacy);

  /// No description provided for @registerAcceptRequired.
  ///
  /// In es, this message translates to:
  /// **'Debes aceptarlos para crear la cuenta.'**
  String get registerAcceptRequired;

  /// No description provided for @registerOrganizationName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la organización'**
  String get registerOrganizationName;

  /// No description provided for @registerOrganizationNameLength.
  ///
  /// In es, this message translates to:
  /// **'Entre 2 y 200 caracteres.'**
  String get registerOrganizationNameLength;

  /// No description provided for @registerTaxId.
  ///
  /// In es, this message translates to:
  /// **'CIF'**
  String get registerTaxId;

  /// No description provided for @registerTaxIdHelper.
  ///
  /// In es, this message translates to:
  /// **'Lo revisamos antes de que pueda publicar eventos.'**
  String get registerTaxIdHelper;

  /// No description provided for @registerTaxIdInvalid.
  ///
  /// In es, this message translates to:
  /// **'CIF no válido.'**
  String get registerTaxIdInvalid;

  /// No description provided for @registerRepresentative.
  ///
  /// In es, this message translates to:
  /// **'Soy mayor de edad y represento a esta organización.'**
  String get registerRepresentative;

  /// No description provided for @registerRepresentativeRequired.
  ///
  /// In es, this message translates to:
  /// **'Debes confirmarlo para registrar la organización.'**
  String get registerRepresentativeRequired;

  /// No description provided for @checkEmailTitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu email'**
  String get checkEmailTitle;

  /// No description provided for @checkEmailBody.
  ///
  /// In es, this message translates to:
  /// **'Te hemos enviado un email. Abre su enlace para verificar la cuenta; caduca en 24 horas.'**
  String get checkEmailBody;

  /// No description provided for @resendEmail.
  ///
  /// In es, this message translates to:
  /// **'Reenviar el email'**
  String get resendEmail;

  /// No description provided for @resendSent.
  ///
  /// In es, this message translates to:
  /// **'Email enviado.'**
  String get resendSent;

  /// No description provided for @verifyBanner.
  ///
  /// In es, this message translates to:
  /// **'Verifica tu email: algunas acciones lo necesitan.'**
  String get verifyBanner;

  /// No description provided for @verifyTitle.
  ///
  /// In es, this message translates to:
  /// **'Verificar email'**
  String get verifyTitle;

  /// No description provided for @verifySuccess.
  ///
  /// In es, this message translates to:
  /// **'Email verificado. ¡Gracias!'**
  String get verifySuccess;

  /// No description provided for @linkInvalid.
  ///
  /// In es, this message translates to:
  /// **'El enlace no es válido o ha caducado.'**
  String get linkInvalid;

  /// No description provided for @forgotTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Has olvidado la contraseña?'**
  String get forgotTitle;

  /// No description provided for @forgotIntro.
  ///
  /// In es, this message translates to:
  /// **'Escribe el email de tu cuenta y te enviaremos un enlace para elegir otra.'**
  String get forgotIntro;

  /// No description provided for @forgotSubmit.
  ///
  /// In es, this message translates to:
  /// **'Enviar el enlace'**
  String get forgotSubmit;

  /// No description provided for @resetTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige otra contraseña'**
  String get resetTitle;

  /// No description provided for @resetNewPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña nueva'**
  String get resetNewPassword;

  /// No description provided for @resetConfirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Repítela'**
  String get resetConfirmPassword;

  /// No description provided for @resetMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get resetMismatch;

  /// No description provided for @resetSubmit.
  ///
  /// In es, this message translates to:
  /// **'Guardar la contraseña'**
  String get resetSubmit;

  /// No description provided for @resetRequestNew.
  ///
  /// In es, this message translates to:
  /// **'Pedir otro enlace'**
  String get resetRequestNew;

  /// No description provided for @registerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Brackety es gratuito. Lo que pidamos depende de cómo lo vayas a usar.'**
  String get registerSubtitle;

  /// No description provided for @registerHaveAccountQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta?'**
  String get registerHaveAccountQuestion;

  /// No description provided for @registerProfileHint.
  ///
  /// In es, this message translates to:
  /// **'Elige uno'**
  String get registerProfileHint;

  /// No description provided for @registerSectionClub.
  ///
  /// In es, this message translates to:
  /// **'Tu club'**
  String get registerSectionClub;

  /// No description provided for @registerSectionOrganization.
  ///
  /// In es, this message translates to:
  /// **'Tu entidad'**
  String get registerSectionOrganization;

  /// No description provided for @registerSectionYou.
  ///
  /// In es, this message translates to:
  /// **'Tus datos'**
  String get registerSectionYou;

  /// No description provided for @registerSectionAccount.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta'**
  String get registerSectionAccount;

  /// No description provided for @registerClubName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del club'**
  String get registerClubName;

  /// No description provided for @registerRepresentativeClub.
  ///
  /// In es, this message translates to:
  /// **'Soy mayor de edad y represento a este club.'**
  String get registerRepresentativeClub;

  /// No description provided for @registerFormErrors.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Falta una cosa por revisar. Te llevamos a ella.} other{Faltan {count} cosas por revisar. Te llevamos a la primera.}}'**
  String registerFormErrors(int count);

  /// No description provided for @registerAcceptTick.
  ///
  /// In es, this message translates to:
  /// **'Marca la casilla para crear la cuenta.'**
  String get registerAcceptTick;

  /// No description provided for @emailMissingDomain.
  ///
  /// In es, this message translates to:
  /// **'Falta el final del email, como «.es» o «.com».'**
  String get emailMissingDomain;

  /// No description provided for @passwordRuleLength.
  ///
  /// In es, this message translates to:
  /// **'Al menos {min} caracteres'**
  String passwordRuleLength(int min);

  /// No description provided for @passwordRuleProgress.
  ///
  /// In es, this message translates to:
  /// **'Al menos {min} caracteres (llevas {count})'**
  String passwordRuleProgress(int min, int count);

  /// No description provided for @passwordRuleMatch.
  ///
  /// In es, this message translates to:
  /// **'Coinciden'**
  String get passwordRuleMatch;

  /// No description provided for @checkEmailSentTo.
  ///
  /// In es, this message translates to:
  /// **'Te hemos enviado un enlace a {email}. Ábrelo para activar la cuenta: caduca en 24 horas.'**
  String checkEmailSentTo(String email);

  /// No description provided for @checkEmailSpam.
  ///
  /// In es, this message translates to:
  /// **'Si no lo ves, mira en spam o en promociones.'**
  String get checkEmailSpam;

  /// No description provided for @checkEmailThenSignIn.
  ///
  /// In es, this message translates to:
  /// **'Después entra con tu email y tu contraseña.'**
  String get checkEmailThenSignIn;

  /// No description provided for @forgotQrHint.
  ///
  /// In es, this message translates to:
  /// **'¿Entras con el usuario que te dio el club? Pide al club un QR nuevo.'**
  String get forgotQrHint;

  /// No description provided for @forgotRemembered.
  ///
  /// In es, this message translates to:
  /// **'¿Ya la recuerdas?'**
  String get forgotRemembered;

  /// No description provided for @forgotSentTo.
  ///
  /// In es, this message translates to:
  /// **'Si hay una cuenta con {email}, ya tiene un email con el enlace. Caduca en 1 hora.'**
  String forgotSentTo(String email);

  /// No description provided for @forgotCloseHint.
  ///
  /// In es, this message translates to:
  /// **'Puedes cerrar esta pantalla: el enlace te trae de vuelta.'**
  String get forgotCloseHint;

  /// No description provided for @forgotBackToLogin.
  ///
  /// In es, this message translates to:
  /// **'Volver a entrar'**
  String get forgotBackToLogin;

  /// No description provided for @forgotOtherEmail.
  ///
  /// In es, this message translates to:
  /// **'Probar con otro email'**
  String get forgotOtherEmail;

  /// No description provided for @resetSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Al guardarla se cierran todas las sesiones abiertas con la contraseña anterior; después entras con la nueva.'**
  String get resetSubtitle;

  /// No description provided for @resetLinkExpiredTitle.
  ///
  /// In es, this message translates to:
  /// **'Este enlace ya no sirve'**
  String get resetLinkExpiredTitle;

  /// No description provided for @resetLinkExpired.
  ///
  /// In es, this message translates to:
  /// **'Los enlaces para cambiar la contraseña caducan en 1 hora y sirven una sola vez.'**
  String get resetLinkExpired;

  /// No description provided for @resetLinkExpiredNext.
  ///
  /// In es, this message translates to:
  /// **'Pide otro y ábrelo desde el último email que te llegue.'**
  String get resetLinkExpiredNext;

  /// No description provided for @qrAccessOpenSession.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo ya tiene una sesión abierta con {email}.'**
  String qrAccessOpenSession(String email);

  /// No description provided for @qrAccessOpenSessionUnnamed.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo ya tiene una sesión abierta.'**
  String get qrAccessOpenSessionUnnamed;

  /// No description provided for @qrAccessIfYouEnter.
  ///
  /// In es, this message translates to:
  /// **'Si entras con el QR:'**
  String get qrAccessIfYouEnter;

  /// No description provided for @qrAccessEndsSession.
  ///
  /// In es, this message translates to:
  /// **'Se cierra esa sesión en este dispositivo.'**
  String get qrAccessEndsSession;

  /// No description provided for @qrAccessOnlyEvent.
  ///
  /// In es, this message translates to:
  /// **'Entras solo en el evento del club y mientras dure la fase.'**
  String get qrAccessOnlyEvent;

  /// No description provided for @qrAccessKeepSession.
  ///
  /// In es, this message translates to:
  /// **'Seguir con mi cuenta'**
  String get qrAccessKeepSession;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get logout;

  /// No description provided for @eventsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis eventos'**
  String get eventsTitle;

  /// No description provided for @homeLive.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get homeLive;

  /// No description provided for @homeUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Próximos'**
  String get homeUpcoming;

  /// No description provided for @homeFinished.
  ///
  /// In es, this message translates to:
  /// **'Finalizados'**
  String get homeFinished;

  /// No description provided for @homeCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 evento} other{{count} eventos}}'**
  String homeCount(int count);

  /// No description provided for @homeLiveToday.
  ///
  /// In es, this message translates to:
  /// **'En curso hoy'**
  String get homeLiveToday;

  /// No description provided for @homePhase.
  ///
  /// In es, this message translates to:
  /// **'Fase {number}'**
  String homePhase(int number);

  /// No description provided for @homePhaseOf.
  ///
  /// In es, this message translates to:
  /// **'Fase {number} de {total}'**
  String homePhaseOf(int number, int total);

  /// No description provided for @homePhaseDone.
  ///
  /// In es, this message translates to:
  /// **'Terminada'**
  String get homePhaseDone;

  /// No description provided for @homePhaseLive.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get homePhaseLive;

  /// No description provided for @homePhaseRail.
  ///
  /// In es, this message translates to:
  /// **'Fases de la liga: desliza para ver más y toca una para abrirla'**
  String get homePhaseRail;

  /// No description provided for @homeOpenPhase.
  ///
  /// In es, this message translates to:
  /// **'Abrir la fase {number}'**
  String homeOpenPhase(int number);

  /// No description provided for @homeOpenEvent.
  ///
  /// In es, this message translates to:
  /// **'Abrir el evento'**
  String get homeOpenEvent;

  /// No description provided for @homePreparePhase.
  ///
  /// In es, this message translates to:
  /// **'Preparar la fase {number}'**
  String homePreparePhase(int number);

  /// No description provided for @homePrepareEvent.
  ///
  /// In es, this message translates to:
  /// **'Preparar el evento'**
  String get homePrepareEvent;

  /// No description provided for @homeSeeLeague.
  ///
  /// In es, this message translates to:
  /// **'Ver la liga y sus fases'**
  String get homeSeeLeague;

  /// No description provided for @homeEnterEvent.
  ///
  /// In es, this message translates to:
  /// **'Entrar al evento'**
  String get homeEnterEvent;

  /// No description provided for @homeOpenMyMat.
  ///
  /// In es, this message translates to:
  /// **'Abrir mi tapiz {number}'**
  String homeOpenMyMat(int number);

  /// No description provided for @eventSections.
  ///
  /// In es, this message translates to:
  /// **'Secciones del evento'**
  String get eventSections;

  /// No description provided for @eventTabMatches.
  ///
  /// In es, this message translates to:
  /// **'Combates'**
  String get eventTabMatches;

  /// No description provided for @eventTabStandings.
  ///
  /// In es, this message translates to:
  /// **'Clasificación'**
  String get eventTabStandings;

  /// No description provided for @eventTabRulebook.
  ///
  /// In es, this message translates to:
  /// **'Reglamento'**
  String get eventTabRulebook;

  /// No description provided for @eventTabMore.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get eventTabMore;

  /// No description provided for @standingsOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: la clasificación necesita red.'**
  String get standingsOffline;

  /// No description provided for @standingsDraft.
  ///
  /// In es, this message translates to:
  /// **'Provisional'**
  String get standingsDraft;

  /// No description provided for @standingsDone.
  ///
  /// In es, this message translates to:
  /// **'Acabado'**
  String get standingsDone;

  /// No description provided for @homeMat.
  ///
  /// In es, this message translates to:
  /// **'Tapiz'**
  String get homeMat;

  /// No description provided for @homeRoleClub.
  ///
  /// In es, this message translates to:
  /// **'Lo organizas tú'**
  String get homeRoleClub;

  /// No description provided for @homeRoleMatManager.
  ///
  /// In es, this message translates to:
  /// **'Encargado'**
  String get homeRoleMatManager;

  /// No description provided for @homeRoleMatManagerMat.
  ///
  /// In es, this message translates to:
  /// **'Encargado del tapiz {number}'**
  String homeRoleMatManagerMat(int number);

  /// No description provided for @homeRoleHelper.
  ///
  /// In es, this message translates to:
  /// **'Ayudante'**
  String get homeRoleHelper;

  /// No description provided for @homeTasks.
  ///
  /// In es, this message translates to:
  /// **'Tus tareas'**
  String get homeTasks;

  /// No description provided for @homeTasksMore.
  ///
  /// In es, this message translates to:
  /// **'y {count} más'**
  String homeTasksMore(int count);

  /// No description provided for @homeTask.
  ///
  /// In es, this message translates to:
  /// **'Tarea'**
  String get homeTask;

  /// No description provided for @homeTaskPending.
  ///
  /// In es, this message translates to:
  /// **'Por decidir'**
  String get homeTaskPending;

  /// No description provided for @homeClubNote.
  ///
  /// In es, this message translates to:
  /// **'Empieza el {date}. Hasta entonces puedes preparar inscripciones, grupos y tapices.'**
  String homeClubNote(String date);

  /// No description provided for @homeClubNoteToday.
  ///
  /// In es, this message translates to:
  /// **'Es hoy. Empiézalo desde su panel cuando estéis listos; hasta entonces puedes preparar inscripciones, grupos y tapices.'**
  String get homeClubNoteToday;

  /// No description provided for @homeMatNote.
  ///
  /// In es, this message translates to:
  /// **'Tu tapiz se abre el {date}, cuando el club empiece.'**
  String homeMatNote(String date);

  /// No description provided for @homeSeeAllFinished.
  ///
  /// In es, this message translates to:
  /// **'Ver los {count} finalizados'**
  String homeSeeAllFinished(int count);

  /// No description provided for @homeSeeFewerFinished.
  ///
  /// In es, this message translates to:
  /// **'Ver menos'**
  String get homeSeeFewerFinished;

  /// No description provided for @homeLeaguePhases.
  ///
  /// In es, this message translates to:
  /// **'Liga de {count} fases'**
  String homeLeaguePhases(int count);

  /// No description provided for @homeEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes eventos'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyOrganizer.
  ///
  /// In es, this message translates to:
  /// **'Aquí aparecerán las ligas y competiciones que organices y aquellas en las que ayudes o arbitres.'**
  String get homeEmptyOrganizer;

  /// No description provided for @homeEmptyHelper.
  ///
  /// In es, this message translates to:
  /// **'Cuando un club te añada a una liga o una competición, aparecerá aquí con lo que puedes hacer en ella.'**
  String get homeEmptyHelper;

  /// No description provided for @homeCreateFirst.
  ///
  /// In es, this message translates to:
  /// **'Crear el primer evento'**
  String get homeCreateFirst;

  /// No description provided for @homeChooseTask.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres abrir?'**
  String get homeChooseTask;

  /// No description provided for @newEventButton.
  ///
  /// In es, this message translates to:
  /// **'Nuevo evento'**
  String get newEventButton;

  /// No description provided for @newEventTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo evento'**
  String get newEventTitle;

  /// No description provided for @newEventHint.
  ///
  /// In es, this message translates to:
  /// **'Las categorías, los inscritos y los encargados se añaden después desde su panel.'**
  String get newEventHint;

  /// No description provided for @newEventName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del evento'**
  String get newEventName;

  /// No description provided for @newEventMats.
  ///
  /// In es, this message translates to:
  /// **'Tapices'**
  String get newEventMats;

  /// No description provided for @newEventMatsInvalid.
  ///
  /// In es, this message translates to:
  /// **'Entre 1 y {max}'**
  String newEventMatsInvalid(int max);

  /// No description provided for @newEventCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear torneo'**
  String get newEventCreate;

  /// No description provided for @newEventDone.
  ///
  /// In es, this message translates to:
  /// **'Evento creado'**
  String get newEventDone;

  /// No description provided for @newEventCreateLeague.
  ///
  /// In es, this message translates to:
  /// **'Crear liga'**
  String get newEventCreateLeague;

  /// No description provided for @newEventTournament.
  ///
  /// In es, this message translates to:
  /// **'Torneo'**
  String get newEventTournament;

  /// No description provided for @newEventLeague.
  ///
  /// In es, this message translates to:
  /// **'Liga'**
  String get newEventLeague;

  /// No description provided for @newEventTournamentHint.
  ///
  /// In es, this message translates to:
  /// **'Un solo día.'**
  String get newEventTournamentHint;

  /// No description provided for @newEventLeagueHint.
  ///
  /// In es, this message translates to:
  /// **'Varias jornadas que suman; esta es la primera.'**
  String get newEventLeagueHint;

  /// No description provided for @optionTeamCategoriesInUse.
  ///
  /// In es, this message translates to:
  /// **'No se puede apagar: hay categorías por equipos. Pásalas a individuales o bórralas antes.'**
  String get optionTeamCategoriesInUse;

  /// No description provided for @startReady.
  ///
  /// In es, this message translates to:
  /// **'Todo listo para comenzar'**
  String get startReady;

  /// No description provided for @startReview.
  ///
  /// In es, this message translates to:
  /// **'Antes de comenzar, revisa'**
  String get startReview;

  /// No description provided for @startBlocked.
  ///
  /// In es, this message translates to:
  /// **'No se puede comenzar'**
  String get startBlocked;

  /// No description provided for @startFootReady.
  ///
  /// In es, this message translates to:
  /// **'Hasta comenzarlo no se crean grupos ni se lleva ningún tapiz.'**
  String get startFootReady;

  /// No description provided for @startFootWarnings.
  ///
  /// In es, this message translates to:
  /// **'Puedes comenzar igualmente.'**
  String get startFootWarnings;

  /// No description provided for @startFootBlocked.
  ///
  /// In es, this message translates to:
  /// **'Avisa a quien administra el servidor.'**
  String get startFootBlocked;

  /// No description provided for @checkDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho.'**
  String get checkDone;

  /// No description provided for @checkWarning.
  ///
  /// In es, this message translates to:
  /// **'Aviso.'**
  String get checkWarning;

  /// No description provided for @checkNote.
  ///
  /// In es, this message translates to:
  /// **'Nota.'**
  String get checkNote;

  /// No description provided for @checkBlocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado.'**
  String get checkBlocked;

  /// No description provided for @checkNoPrivacy.
  ///
  /// In es, this message translates to:
  /// **'El servidor no tiene contacto de privacidad.'**
  String get checkNoPrivacy;

  /// No description provided for @checkNoEntries.
  ///
  /// In es, this message translates to:
  /// **'Nadie inscrito todavía: se puede inscribir el mismo día.'**
  String get checkNoEntries;

  /// No description provided for @checkEntries.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 inscrito} other{{count} inscritos}}'**
  String checkEntries(int count);

  /// No description provided for @checkEntriesInCategories.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 inscrito} other{{count} inscritos}} en {categories} categorías'**
  String checkEntriesInCategories(int count, int categories);

  /// No description provided for @checkOutside.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 inscrito fuera de las categorías: no entrará en ningún grupo} other{{count} inscritos fuera de las categorías: no entrarán en ningún grupo}}'**
  String checkOutside(int count);

  /// No description provided for @checkNoHeight.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 sin estatura: no podrá entrar en un grupo} other{{count} sin estatura: no podrán entrar en un grupo}}'**
  String checkNoHeight(int count);

  /// No description provided for @checkNoWeight.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 sin peso: no podrá entrar en un grupo} other{{count} sin peso: no podrán entrar en un grupo}}'**
  String checkNoWeight(int count);

  /// No description provided for @checkRules.
  ///
  /// In es, this message translates to:
  /// **'Combates de {length}, a {points} puntos'**
  String checkRules(String length, int points);

  /// No description provided for @checkRulesNoLimit.
  ///
  /// In es, this message translates to:
  /// **'Combates de {length}, sin límite de puntos'**
  String checkRulesNoLimit(String length);

  /// No description provided for @checkRulesWithTeams.
  ///
  /// In es, this message translates to:
  /// **'{rules}; equipos de {length}'**
  String checkRulesWithTeams(String rules, String length);

  /// No description provided for @checkTests.
  ///
  /// In es, this message translates to:
  /// **'Cada categoría con sus pruebas'**
  String get checkTests;

  /// No description provided for @checkWithoutTests.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 categoría sin pruebas: jugará con las reglas del evento} other{{count} categorías sin pruebas: jugarán con las reglas del evento}}'**
  String checkWithoutTests(int count);

  /// No description provided for @checkMats.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 tapiz con encargado} other{{count} tapices con encargado}}'**
  String checkMats(int count);

  /// No description provided for @checkNoMatManagers.
  ///
  /// In es, this message translates to:
  /// **'Ningún tapiz tiene encargado: no se pueden repartir grupos'**
  String get checkNoMatManagers;

  /// No description provided for @checkMatsWithoutMatManager.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Tapiz {mats} sin encargado: no recibirá grupos} other{Tapices {mats} sin encargado: no recibirán grupos}}'**
  String checkMatsWithoutMatManager(int count, String mats);

  /// No description provided for @checkGroupsYou.
  ///
  /// In es, this message translates to:
  /// **'Nadie más puede hacer grupos: los haces tú.'**
  String get checkGroupsYou;

  /// No description provided for @homeWaitsForStart.
  ///
  /// In es, this message translates to:
  /// **'Se abre cuando el club lo comience'**
  String get homeWaitsForStart;

  /// No description provided for @roleClub.
  ///
  /// In es, this message translates to:
  /// **'Club'**
  String get roleClub;

  /// No description provided for @roleGrouper.
  ///
  /// In es, this message translates to:
  /// **'Ayudante'**
  String get roleGrouper;

  /// No description provided for @roleMatManager.
  ///
  /// In es, this message translates to:
  /// **'Encargado'**
  String get roleMatManager;

  /// No description provided for @eventMakeGroups.
  ///
  /// In es, this message translates to:
  /// **'Crear grupos'**
  String get eventMakeGroups;

  /// No description provided for @eventMyMat.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number}'**
  String eventMyMat(int number);

  /// No description provided for @eventClubPanel.
  ///
  /// In es, this message translates to:
  /// **'Panel del club'**
  String get eventClubPanel;

  /// No description provided for @categoriesTitle.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get categoriesTitle;

  /// No description provided for @categoriesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay inscritos.'**
  String get categoriesEmpty;

  /// No description provided for @categoryCounts.
  ///
  /// In es, this message translates to:
  /// **'{participants} inscritos · {grouped} en grupos'**
  String categoryCounts(int participants, int grouped);

  /// No description provided for @sortByName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get sortByName;

  /// No description provided for @sortByHeight.
  ///
  /// In es, this message translates to:
  /// **'Estatura'**
  String get sortByHeight;

  /// No description provided for @participantDetails.
  ///
  /// In es, this message translates to:
  /// **'{age} años · {height}'**
  String participantDetails(int age, String height);

  /// No description provided for @heightCm.
  ///
  /// In es, this message translates to:
  /// **'{cm} cm'**
  String heightCm(int cm);

  /// No description provided for @heightUnknown.
  ///
  /// In es, this message translates to:
  /// **'sin estatura'**
  String get heightUnknown;

  /// No description provided for @participantGrouped.
  ///
  /// In es, this message translates to:
  /// **'Grupo {group} · {mat}'**
  String participantGrouped(int group, String mat);

  /// No description provided for @draftGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number}'**
  String draftGroup(int number);

  /// No description provided for @draftGhost.
  ///
  /// In es, this message translates to:
  /// **'Comodín'**
  String get draftGhost;

  /// No description provided for @draftGhostHint.
  ///
  /// In es, this message translates to:
  /// **'Hasta 3 comodines: combaten pero no puntúan. Quien ya tiene grupo y el 4.º lo son siempre.'**
  String get draftGhostHint;

  /// No description provided for @draftAddAs.
  ///
  /// In es, this message translates to:
  /// **'Añadir como'**
  String get draftAddAs;

  /// No description provided for @draftAddAsReal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get draftAddAsReal;

  /// No description provided for @draftAddAsGhost.
  ///
  /// In es, this message translates to:
  /// **'Comodín'**
  String get draftAddAsGhost;

  /// No description provided for @createGroup.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Crear grupo} other{Crear grupos}}'**
  String createGroup(int count);

  /// No description provided for @groupsConflict.
  ///
  /// In es, this message translates to:
  /// **'Algún alumno ya está en otro grupo. La lista se ha actualizado.'**
  String get groupsConflict;

  /// No description provided for @groupsError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido crear el grupo.'**
  String get groupsError;

  /// No description provided for @ok.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get ok;

  /// No description provided for @ghostBadge.
  ///
  /// In es, this message translates to:
  /// **'Comodín'**
  String get ghostBadge;

  /// No description provided for @matTitle.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number}'**
  String matTitle(int number);

  /// No description provided for @matPool.
  ///
  /// In es, this message translates to:
  /// **'Tapices libres'**
  String get matPool;

  /// No description provided for @queuedOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: {what} se enviará al volver la red. Mientras, sus alumnos salen como pendientes.'**
  String queuedOffline(String what);

  /// No description provided for @queuedSent.
  ///
  /// In es, this message translates to:
  /// **'Enviado: {what}'**
  String queuedSent(String what);

  /// No description provided for @queuedRefused.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear {what}: alguien ya estaba en otro grupo o equipo. Revisa la lista.'**
  String queuedRefused(String what);

  /// No description provided for @queuedPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de enviar (sin conexión)'**
  String get queuedPending;

  /// No description provided for @queuedGroupLabel.
  ///
  /// In es, this message translates to:
  /// **'el grupo de {names}'**
  String queuedGroupLabel(String names);

  /// No description provided for @queuedTeamLabel.
  ///
  /// In es, this message translates to:
  /// **'el equipo de {names}'**
  String queuedTeamLabel(String names);

  /// No description provided for @matEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay grupos en este tapiz.'**
  String get matEmpty;

  /// No description provided for @matGroupHeader.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number} · {category}'**
  String matGroupHeader(int number, String category);

  /// No description provided for @matRecommended.
  ///
  /// In es, this message translates to:
  /// **'Combate recomendado'**
  String get matRecommended;

  /// No description provided for @matInProgress.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get matInProgress;

  /// No description provided for @matAfterTest.
  ///
  /// In es, this message translates to:
  /// **'Cuando acabe {test}'**
  String matAfterTest(String test);

  /// No description provided for @matAroundTime.
  ///
  /// In es, this message translates to:
  /// **'Hacia las {time}'**
  String matAroundTime(String time);

  /// No description provided for @matNothingToPlay.
  ///
  /// In es, this message translates to:
  /// **'Nada por jugar'**
  String get matNothingToPlay;

  /// No description provided for @matNothingToPlayBody.
  ///
  /// In es, this message translates to:
  /// **'Todos los combates de este tapiz están disputados. Si llega otro grupo, saldrá aquí.'**
  String get matNothingToPlayBody;

  /// No description provided for @matTestNumber.
  ///
  /// In es, this message translates to:
  /// **'Prueba {number} de {tests}'**
  String matTestNumber(int number, int tests);

  /// No description provided for @matToPlayTitle.
  ///
  /// In es, this message translates to:
  /// **'Por disputar'**
  String get matToPlayTitle;

  /// No description provided for @matInReviewShort.
  ///
  /// In es, this message translates to:
  /// **'En revisión'**
  String get matInReviewShort;

  /// No description provided for @matNoticeShort.
  ///
  /// In es, this message translates to:
  /// **'Aviso'**
  String get matNoticeShort;

  /// No description provided for @standingsColPlace.
  ///
  /// In es, this message translates to:
  /// **'Puesto'**
  String get standingsColPlace;

  /// No description provided for @standingsColName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get standingsColName;

  /// No description provided for @standingsColWins.
  ///
  /// In es, this message translates to:
  /// **'V'**
  String get standingsColWins;

  /// No description provided for @standingsColWinsFull.
  ///
  /// In es, this message translates to:
  /// **'Victorias'**
  String get standingsColWinsFull;

  /// No description provided for @standingsColPoints.
  ///
  /// In es, this message translates to:
  /// **'Pts'**
  String get standingsColPoints;

  /// No description provided for @standingsColPointsFull.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get standingsColPointsFull;

  /// No description provided for @standingsColWarnings.
  ///
  /// In es, this message translates to:
  /// **'Adv'**
  String get standingsColWarnings;

  /// No description provided for @standingsColWarningsFull.
  ///
  /// In es, this message translates to:
  /// **'Advertencias'**
  String get standingsColWarningsFull;

  /// No description provided for @matToPlay.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 por disputar} other{{count} por disputar}}'**
  String matToPlay(int count);

  /// No description provided for @matOpenScoreboard.
  ///
  /// In es, this message translates to:
  /// **'Abrir el marcador'**
  String get matOpenScoreboard;

  /// No description provided for @matBackToScoreboard.
  ///
  /// In es, this message translates to:
  /// **'Volver al marcador'**
  String get matBackToScoreboard;

  /// No description provided for @matGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos en este tapiz'**
  String get matGroups;

  /// No description provided for @matFinished.
  ///
  /// In es, this message translates to:
  /// **'Disputados'**
  String get matFinished;

  /// No description provided for @matWaiting.
  ///
  /// In es, this message translates to:
  /// **'Un luchador está combatiendo ahora'**
  String get matWaiting;

  /// No description provided for @matResting.
  ///
  /// In es, this message translates to:
  /// **'Descansando hasta las {time}'**
  String matResting(String time);

  /// No description provided for @matProposedElsewhere.
  ///
  /// In es, this message translates to:
  /// **'Propuesto en el tapiz {number}'**
  String matProposedElsewhere(int number);

  /// No description provided for @matPoolOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: otro tapiz puede estar haciéndolo'**
  String get matPoolOffline;

  /// No description provided for @matTeamPoolNotice.
  ///
  /// In es, this message translates to:
  /// **'Sin grupos individuales pendientes: este tapiz coge los combates de equipos del bote común, repartidos entre los tapices libres. Primero los que más han descansado.'**
  String get matTeamPoolNotice;

  /// No description provided for @matNoneAvailable.
  ///
  /// In es, this message translates to:
  /// **'Ningún combate puede empezar ahora.'**
  String get matNoneAvailable;

  /// No description provided for @versus.
  ///
  /// In es, this message translates to:
  /// **'vs'**
  String get versus;

  /// No description provided for @scoreboardTitle.
  ///
  /// In es, this message translates to:
  /// **'{mat}, grupo {group}'**
  String scoreboardTitle(String mat, int group);

  /// No description provided for @cornerRed.
  ///
  /// In es, this message translates to:
  /// **'Rojo'**
  String get cornerRed;

  /// No description provided for @cornerBlue.
  ///
  /// In es, this message translates to:
  /// **'Azul'**
  String get cornerBlue;

  /// No description provided for @clockStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get clockStart;

  /// No description provided for @clockStop.
  ///
  /// In es, this message translates to:
  /// **'Parar'**
  String get clockStop;

  /// No description provided for @clockResume.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get clockResume;

  /// No description provided for @finishMatch.
  ///
  /// In es, this message translates to:
  /// **'Finalizar combate'**
  String get finishMatch;

  /// No description provided for @matchFinished.
  ///
  /// In es, this message translates to:
  /// **'Combate finalizado'**
  String get matchFinished;

  /// No description provided for @backToMat.
  ///
  /// In es, this message translates to:
  /// **'Volver al tapiz'**
  String get backToMat;

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @timeline.
  ///
  /// In es, this message translates to:
  /// **'Línea de tiempo'**
  String get timeline;

  /// No description provided for @addPoint.
  ///
  /// In es, this message translates to:
  /// **'+1'**
  String get addPoint;

  /// No description provided for @addPointsFor.
  ///
  /// In es, this message translates to:
  /// **'+{points} {corner}: {labels}'**
  String addPointsFor(int points, String corner, String labels);

  /// No description provided for @removePointsFor.
  ///
  /// In es, this message translates to:
  /// **'{points, plural, =1{Quitar 1 punto a {corner}} other{Quitar {points} puntos a {corner}}}'**
  String removePointsFor(int points, String corner);

  /// No description provided for @finishFor.
  ///
  /// In es, this message translates to:
  /// **'{finish}: {corner}'**
  String finishFor(String finish, String corner);

  /// No description provided for @extraTimeWon.
  ///
  /// In es, this message translates to:
  /// **'Gana la prórroga'**
  String get extraTimeWon;

  /// No description provided for @extraTimeWonBy.
  ///
  /// In es, this message translates to:
  /// **'{corner} gana la prórroga'**
  String extraTimeWonBy(String corner);

  /// No description provided for @winConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿{what}?'**
  String winConfirmTitle(String what);

  /// No description provided for @winConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Gana {corner} y el combate termina. Se puede deshacer.'**
  String winConfirmBody(String corner);

  /// No description provided for @winConfirm.
  ///
  /// In es, this message translates to:
  /// **'Dar la victoria'**
  String get winConfirm;

  /// No description provided for @addPointFor.
  ///
  /// In es, this message translates to:
  /// **'+1 {corner}'**
  String addPointFor(String corner);

  /// No description provided for @sanctionsFor.
  ///
  /// In es, this message translates to:
  /// **'Avisos: {corner}'**
  String sanctionsFor(String corner);

  /// No description provided for @warningsCount.
  ///
  /// In es, this message translates to:
  /// **'Advertencias: {count}'**
  String warningsCount(int count);

  /// No description provided for @oneHandCount.
  ///
  /// In es, this message translates to:
  /// **'Una mano: {count}'**
  String oneHandCount(int count);

  /// No description provided for @disqualified.
  ///
  /// In es, this message translates to:
  /// **'Descalificado'**
  String get disqualified;

  /// No description provided for @actionWarning.
  ///
  /// In es, this message translates to:
  /// **'Advertencia'**
  String get actionWarning;

  /// No description provided for @actionOneHand.
  ///
  /// In es, this message translates to:
  /// **'Advertencia por golpear con una mano'**
  String get actionOneHand;

  /// No description provided for @actionDisqualify.
  ///
  /// In es, this message translates to:
  /// **'Descalificación'**
  String get actionDisqualify;

  /// No description provided for @reasonTitle.
  ///
  /// In es, this message translates to:
  /// **'{action}: {fighter}'**
  String reasonTitle(String action, String fighter);

  /// No description provided for @reasonLabel.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get reasonLabel;

  /// No description provided for @reasonConfirm.
  ///
  /// In es, this message translates to:
  /// **'Escribe el motivo. Queda en el historial del combate.'**
  String get reasonConfirm;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @endPoints.
  ///
  /// In es, this message translates to:
  /// **'Fin por puntos'**
  String get endPoints;

  /// No description provided for @endTime.
  ///
  /// In es, this message translates to:
  /// **'Fin del tiempo'**
  String get endTime;

  /// No description provided for @endDisqualification.
  ///
  /// In es, this message translates to:
  /// **'Fin por descalificación'**
  String get endDisqualification;

  /// No description provided for @endSuperiority.
  ///
  /// In es, this message translates to:
  /// **'Fin por superioridad'**
  String get endSuperiority;

  /// No description provided for @endWarnings.
  ///
  /// In es, this message translates to:
  /// **'Fin por amonestaciones'**
  String get endWarnings;

  /// No description provided for @endSubmission.
  ///
  /// In es, this message translates to:
  /// **'Fin por sumisión'**
  String get endSubmission;

  /// No description provided for @endExtraTime.
  ///
  /// In es, this message translates to:
  /// **'Fin en la prórroga'**
  String get endExtraTime;

  /// No description provided for @endMatManager.
  ///
  /// In es, this message translates to:
  /// **'Decisión del encargado'**
  String get endMatManager;

  /// No description provided for @actionRefused.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido registrar. {detail}'**
  String actionRefused(String detail);

  /// No description provided for @tlStart.
  ///
  /// In es, this message translates to:
  /// **'Inicio del tiempo'**
  String get tlStart;

  /// No description provided for @tlStop.
  ///
  /// In es, this message translates to:
  /// **'Parada'**
  String get tlStop;

  /// No description provided for @tlPoints.
  ///
  /// In es, this message translates to:
  /// **'{points} puntos'**
  String tlPoints(int points);

  /// No description provided for @tlPointsRemoved.
  ///
  /// In es, this message translates to:
  /// **'{points} puntos quitados'**
  String tlPointsRemoved(int points);

  /// No description provided for @tlPoint.
  ///
  /// In es, this message translates to:
  /// **'Punto'**
  String get tlPoint;

  /// No description provided for @tlUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get tlUndo;

  /// No description provided for @tlFinish.
  ///
  /// In es, this message translates to:
  /// **'Fin del combate'**
  String get tlFinish;

  /// No description provided for @tlAutomatic.
  ///
  /// In es, this message translates to:
  /// **'automático'**
  String get tlAutomatic;

  /// No description provided for @tlOvertime.
  ///
  /// In es, this message translates to:
  /// **'fuera de tiempo'**
  String get tlOvertime;

  /// No description provided for @tlUndone.
  ///
  /// In es, this message translates to:
  /// **'deshecho'**
  String get tlUndone;

  /// No description provided for @tlRivalPoint.
  ///
  /// In es, this message translates to:
  /// **'punto al rival'**
  String get tlRivalPoint;

  /// No description provided for @whatPointRemoved.
  ///
  /// In es, this message translates to:
  /// **'−{points} {corner}'**
  String whatPointRemoved(int points, String corner);

  /// No description provided for @whatClockAdjust.
  ///
  /// In es, this message translates to:
  /// **'{delta} s al reloj'**
  String whatClockAdjust(String delta);

  /// No description provided for @clockAdjustBy.
  ///
  /// In es, this message translates to:
  /// **'{delta} s'**
  String clockAdjustBy(String delta);

  /// No description provided for @clockAdjustTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ajustar el reloj {delta} s'**
  String clockAdjustTooltip(String delta);

  /// No description provided for @clockAdjustHint.
  ///
  /// In es, this message translates to:
  /// **'Ajustar el reloj (parado)'**
  String get clockAdjustHint;

  /// No description provided for @tlPointRemoved.
  ///
  /// In es, this message translates to:
  /// **'Punto quitado'**
  String get tlPointRemoved;

  /// No description provided for @tlClockAdjust.
  ///
  /// In es, this message translates to:
  /// **'Ajuste del reloj'**
  String get tlClockAdjust;

  /// No description provided for @tlNextUndo.
  ///
  /// In es, this message translates to:
  /// **'lo siguiente que deshace Deshacer'**
  String get tlNextUndo;

  /// No description provided for @undoDetail.
  ///
  /// In es, this message translates to:
  /// **'Deshacer {what} · {clock}'**
  String undoDetail(String what, String clock);

  /// No description provided for @recentActions.
  ///
  /// In es, this message translates to:
  /// **'Últimas acciones'**
  String get recentActions;

  /// No description provided for @refusalNoPoints.
  ///
  /// In es, this message translates to:
  /// **'No tiene puntos que quitar.'**
  String get refusalNoPoints;

  /// No description provided for @refusalClockRunning.
  ///
  /// In es, this message translates to:
  /// **'Para el reloj antes de ajustarlo.'**
  String get refusalClockRunning;

  /// No description provided for @refusalClockLimit.
  ///
  /// In es, this message translates to:
  /// **'El reloj no puede ir más allá.'**
  String get refusalClockLimit;

  /// No description provided for @refusalNotInThisSport.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no existe en este deporte.'**
  String get refusalNotInThisSport;

  /// No description provided for @refusalInvalidValue.
  ///
  /// In es, this message translates to:
  /// **'Ninguna acción de este deporte vale eso.'**
  String get refusalInvalidValue;

  /// No description provided for @refusalNoExtraTime.
  ///
  /// In es, this message translates to:
  /// **'La prórroga es solo para un empate al final que no resuelve ningún desempate.'**
  String get refusalNoExtraTime;

  /// No description provided for @refusalExtraTimePending.
  ///
  /// In es, this message translates to:
  /// **'Empate tras todos los desempates: primero la prórroga.'**
  String get refusalExtraTimePending;

  /// No description provided for @refusalReasonNeeded.
  ///
  /// In es, this message translates to:
  /// **'Elige qué acción ha sido.'**
  String get refusalReasonNeeded;

  /// No description provided for @refusalLocked.
  ///
  /// In es, this message translates to:
  /// **'Esta acción aún no se puede repetir.'**
  String get refusalLocked;

  /// No description provided for @refusalMissingRequired.
  ///
  /// In es, this message translates to:
  /// **'Antes hay que puntuar las acciones que pide.'**
  String get refusalMissingRequired;

  /// No description provided for @refusalNoMatManagerDecision.
  ///
  /// In es, this message translates to:
  /// **'El encargado solo decide un empate al acabar el tiempo.'**
  String get refusalNoMatManagerDecision;

  /// No description provided for @refusalMatManagerPending.
  ///
  /// In es, this message translates to:
  /// **'Empate tras todos los desempates: primero decide el encargado.'**
  String get refusalMatManagerPending;

  /// No description provided for @settingsMatchRules.
  ///
  /// In es, this message translates to:
  /// **'Combates'**
  String get settingsMatchRules;

  /// No description provided for @settingsMatchLength.
  ///
  /// In es, this message translates to:
  /// **'Individual: duración del combate (min:s)'**
  String get settingsMatchLength;

  /// No description provided for @settingsTeamMatchLength.
  ///
  /// In es, this message translates to:
  /// **'Equipos: duración del combate (min:s)'**
  String get settingsTeamMatchLength;

  /// No description provided for @settingsTeamPointsLimit.
  ///
  /// In es, this message translates to:
  /// **'Equipos: puntos para acabar el combate'**
  String get settingsTeamPointsLimit;

  /// No description provided for @settingsTeamPointsLimitHint.
  ///
  /// In es, this message translates to:
  /// **'Vacío = sin límite: acaba por tiempo. Descalificar da al rival 15 puntos, o los suyos si lleva más.'**
  String get settingsTeamPointsLimitHint;

  /// No description provided for @settingsMinRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso mínimo entre combates (segundos)'**
  String get settingsMinRest;

  /// No description provided for @settingsMinRestHint.
  ///
  /// In es, this message translates to:
  /// **'Nadie empieza un combate sin este descanso desde el anterior, en cualquier tapiz. Hasta entonces el combate sale en espera.'**
  String get settingsMinRestHint;

  /// No description provided for @settingsMinRestInvalid.
  ///
  /// In es, this message translates to:
  /// **'Entre 0 y 600 segundos.'**
  String get settingsMinRestInvalid;

  /// No description provided for @settingsMatchLengthHint.
  ///
  /// In es, this message translates to:
  /// **'De 0:30 a 20:00. No cambia con un combate en curso.'**
  String get settingsMatchLengthHint;

  /// No description provided for @settingsMatchLengthInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe minutos y segundos entre 0:30 y 20:00, por ejemplo 3:00.'**
  String get settingsMatchLengthInvalid;

  /// No description provided for @settingsPointsLimit.
  ///
  /// In es, this message translates to:
  /// **'Individual: puntos para acabar el combate'**
  String get settingsPointsLimit;

  /// No description provided for @settingsPointsLimitHint.
  ///
  /// In es, this message translates to:
  /// **'Al llegar uno, acaba. Vacío = sin límite: acaba por tiempo. La descalificación da estos puntos al rival. No cambia una vez empezado un combate.'**
  String get settingsPointsLimitHint;

  /// No description provided for @settingsMatchRulesConflict.
  ///
  /// In es, this message translates to:
  /// **'No se puede cambiar ahora: hay un combate en curso o ya empezado.'**
  String get settingsMatchRulesConflict;

  /// No description provided for @settingsPointsLimitInvalid.
  ///
  /// In es, this message translates to:
  /// **'Entre 0 y 99 (vacío = sin límite).'**
  String get settingsPointsLimitInvalid;

  /// No description provided for @settingsSuperiorityGap.
  ///
  /// In es, this message translates to:
  /// **'Diferencia de puntos que acaba el combate'**
  String get settingsSuperiorityGap;

  /// No description provided for @settingsSuperiorityGapHint.
  ///
  /// In es, this message translates to:
  /// **'Gana quien saque esta ventaja (grappling: 15). Vacío = no acaba por diferencia. No cambia una vez empezado un combate.'**
  String get settingsSuperiorityGapHint;

  /// No description provided for @settingsSuperiorityGapInvalid.
  ///
  /// In es, this message translates to:
  /// **'Entre 0 y 100 (vacío = no acaba por diferencia).'**
  String get settingsSuperiorityGapInvalid;

  /// No description provided for @matWaitingTitle.
  ///
  /// In es, this message translates to:
  /// **'En espera'**
  String get matWaitingTitle;

  /// No description provided for @matStartRecommended.
  ///
  /// In es, this message translates to:
  /// **'Empezar este combate'**
  String get matStartRecommended;

  /// No description provided for @matRecommendedWhy.
  ///
  /// In es, this message translates to:
  /// **'Sus luchadores son los que más han descansado y ninguno acaba de combatir.'**
  String get matRecommendedWhy;

  /// No description provided for @matAfterCurrent.
  ///
  /// In es, this message translates to:
  /// **'Cuando acabe el combate en curso.'**
  String get matAfterCurrent;

  /// No description provided for @undoGroup.
  ///
  /// In es, this message translates to:
  /// **'Deshacer grupo'**
  String get undoGroup;

  /// No description provided for @undoGroupNumber.
  ///
  /// In es, this message translates to:
  /// **'Deshacer el Grupo {number}'**
  String undoGroupNumber(int number);

  /// No description provided for @undoGroupConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se deshace el Grupo {number} y sus combates. Sus alumnos vuelven a la lista para agruparlos de nuevo.'**
  String undoGroupConfirm(int number);

  /// No description provided for @undoGroupDone.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number} deshecho'**
  String undoGroupDone(int number);

  /// No description provided for @undoGroupStarted.
  ///
  /// In es, this message translates to:
  /// **'Ya ha empezado un combate de este grupo: solo el administrador puede deshacerlo.'**
  String get undoGroupStarted;

  /// No description provided for @undoGroupError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido deshacer el grupo.'**
  String get undoGroupError;

  /// No description provided for @clubStandings.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get clubStandings;

  /// No description provided for @clubMats.
  ///
  /// In es, this message translates to:
  /// **'Tapices'**
  String get clubMats;

  /// No description provided for @clubParticipants.
  ///
  /// In es, this message translates to:
  /// **'Inscritos'**
  String get clubParticipants;

  /// No description provided for @clubSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get clubSettings;

  /// No description provided for @allCategories.
  ///
  /// In es, this message translates to:
  /// **'Todas las categorías'**
  String get allCategories;

  /// No description provided for @noCategory.
  ///
  /// In es, this message translates to:
  /// **'Sin categoría'**
  String get noCategory;

  /// No description provided for @sortByPoints.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get sortByPoints;

  /// No description provided for @standingsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay puntuaciones.'**
  String get standingsEmpty;

  /// No description provided for @standingsClassification.
  ///
  /// In es, this message translates to:
  /// **'{points} pts clas.'**
  String standingsClassification(int points);

  /// No description provided for @standingsWinsDetail.
  ///
  /// In es, this message translates to:
  /// **'Victorias {wins} · Puntos técnicos {points} ({matches})'**
  String standingsWinsDetail(int wins, int points, int matches);

  /// No description provided for @standingsMatchesDetail.
  ///
  /// In es, this message translates to:
  /// **'Combates {points} ({matches})'**
  String standingsMatchesDetail(int points, int matches);

  /// No description provided for @standingsTotal.
  ///
  /// In es, this message translates to:
  /// **'{total} pts'**
  String standingsTotal(int total);

  /// No description provided for @standingsDetail.
  ///
  /// In es, this message translates to:
  /// **'Asistencia {attendance} · Combates {points} ({matches})'**
  String standingsDetail(int attendance, int points, int matches);

  /// No description provided for @matsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay tapices.'**
  String get matsEmpty;

  /// No description provided for @matSummary.
  ///
  /// In es, this message translates to:
  /// **'{groups, plural, =1{1 grupo} other{{groups} grupos}} · {pending, plural, =1{1 combate pendiente} other{{pending} combates pendientes}}'**
  String matSummary(int groups, int pending);

  /// No description provided for @matNoMatManager.
  ///
  /// In es, this message translates to:
  /// **'Sin encargado'**
  String get matNoMatManager;

  /// No description provided for @matEstimatedEnd.
  ///
  /// In es, this message translates to:
  /// **'Fin estimado {time}'**
  String matEstimatedEnd(String time);

  /// No description provided for @matFighting.
  ///
  /// In es, this message translates to:
  /// **'Combate en curso'**
  String get matFighting;

  /// No description provided for @matIdle.
  ///
  /// In es, this message translates to:
  /// **'Parado'**
  String get matIdle;

  /// No description provided for @participantAdd.
  ///
  /// In es, this message translates to:
  /// **'Inscribir alumno'**
  String get participantAdd;

  /// No description provided for @participantEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar alumno'**
  String get participantEdit;

  /// No description provided for @firstName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In es, this message translates to:
  /// **'Apellidos'**
  String get lastName;

  /// No description provided for @birthDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get birthDate;

  /// No description provided for @heightOptional.
  ///
  /// In es, this message translates to:
  /// **'Estatura en cm (opcional)'**
  String get heightOptional;

  /// No description provided for @heightInvalid.
  ///
  /// In es, this message translates to:
  /// **'Entre 50 y 250 cm'**
  String get heightInvalid;

  /// No description provided for @sexLabel.
  ///
  /// In es, this message translates to:
  /// **'Sexo'**
  String get sexLabel;

  /// No description provided for @sexFemale.
  ///
  /// In es, this message translates to:
  /// **'Mujer'**
  String get sexFemale;

  /// No description provided for @sexMale.
  ///
  /// In es, this message translates to:
  /// **'Hombre'**
  String get sexMale;

  /// No description provided for @sexUnknown.
  ///
  /// In es, this message translates to:
  /// **'sexo sin declarar'**
  String get sexUnknown;

  /// No description provided for @weightOptional.
  ///
  /// In es, this message translates to:
  /// **'Peso en kg (opcional)'**
  String get weightOptional;

  /// No description provided for @weightInvalid.
  ///
  /// In es, this message translates to:
  /// **'Entre 10 y 250 kg, con un decimal como mucho'**
  String get weightInvalid;

  /// No description provided for @weightUnknown.
  ///
  /// In es, this message translates to:
  /// **'sin peso'**
  String get weightUnknown;

  /// No description provided for @weightMissing.
  ///
  /// In es, this message translates to:
  /// **'falta el peso'**
  String get weightMissing;

  /// No description provided for @heightMissing.
  ///
  /// In es, this message translates to:
  /// **'falta la estatura'**
  String get heightMissing;

  /// No description provided for @measuresHint.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio: nadie entra en un grupo ni en un equipo sin el dato, y el ayudante puede apuntarlo ese día. Opcional: se avisa al crear los grupos de quién no lo tiene.'**
  String get measuresHint;

  /// No description provided for @measureWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get measureWeight;

  /// No description provided for @measureHeight.
  ///
  /// In es, this message translates to:
  /// **'Estatura'**
  String get measureHeight;

  /// No description provided for @requirementSport.
  ///
  /// In es, this message translates to:
  /// **'Como el deporte ({value})'**
  String requirementSport(String value);

  /// No description provided for @requirementOff.
  ///
  /// In es, this message translates to:
  /// **'No se pide'**
  String get requirementOff;

  /// No description provided for @requirementOptional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get requirementOptional;

  /// No description provided for @requirementRequired.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get requirementRequired;

  /// No description provided for @measuresOf.
  ///
  /// In es, this message translates to:
  /// **'Peso y estatura de {name}'**
  String measuresOf(String name);

  /// No description provided for @measuresWrite.
  ///
  /// In es, this message translates to:
  /// **'Apuntar peso y estatura'**
  String get measuresWrite;

  /// No description provided for @measuresMissingError.
  ///
  /// In es, this message translates to:
  /// **'Falta el peso o la estatura obligatorios de alguien: apúntalo antes de agrupar.'**
  String get measuresMissingError;

  /// No description provided for @weightKg.
  ///
  /// In es, this message translates to:
  /// **'{kg} kg'**
  String weightKg(String kg);

  /// No description provided for @guardianConsent.
  ///
  /// In es, this message translates to:
  /// **'El tutor legal está de acuerdo'**
  String get guardianConsent;

  /// No description provided for @guardianConsentRequired.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio para menores de 18 años.'**
  String get guardianConsentRequired;

  /// No description provided for @participantAgeCategory.
  ///
  /// In es, this message translates to:
  /// **'{age} años · {category}'**
  String participantAgeCategory(int age, String category);

  /// No description provided for @deleteParticipantTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar a {name}?'**
  String deleteParticipantTitle(String name);

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get delete;

  /// No description provided for @saveConflict.
  ///
  /// In es, this message translates to:
  /// **'No se puede: ya hay grupos que dependen de esto.'**
  String get saveConflict;

  /// No description provided for @saveInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos.'**
  String get saveInvalid;

  /// No description provided for @saveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar.'**
  String get saveError;

  /// No description provided for @settingsName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del evento'**
  String get settingsName;

  /// No description provided for @settingsDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get settingsDate;

  /// No description provided for @settingsAddMat.
  ///
  /// In es, this message translates to:
  /// **'Añadir tapiz'**
  String get settingsAddMat;

  /// No description provided for @settingsRemoveMat.
  ///
  /// In es, this message translates to:
  /// **'Quitar el último tapiz'**
  String get settingsRemoveMat;

  /// No description provided for @settingsMatManager.
  ///
  /// In es, this message translates to:
  /// **'Encargado'**
  String get settingsMatManager;

  /// No description provided for @settingsUnsaved.
  ///
  /// In es, this message translates to:
  /// **'Cambios sin guardar'**
  String get settingsUnsaved;

  /// No description provided for @settingsDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get settingsDiscard;

  /// No description provided for @settingsFixFields.
  ///
  /// In es, this message translates to:
  /// **'No se ha guardado. Revisa: {fields}.'**
  String settingsFixFields(String fields);

  /// No description provided for @settingsLeaveUnsaved.
  ///
  /// In es, this message translates to:
  /// **'Hay cambios en Ajustes sin guardar. Si sales, se pierden.'**
  String get settingsLeaveUnsaved;

  /// No description provided for @settingsLeaveWithoutSaving.
  ///
  /// In es, this message translates to:
  /// **'Salir sin guardar'**
  String get settingsLeaveWithoutSaving;

  /// No description provided for @categoryRange.
  ///
  /// In es, this message translates to:
  /// **'{name} · de {min} a {max} años'**
  String categoryRange(String name, int min, int max);

  /// No description provided for @exportMenu.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get exportMenu;

  /// No description provided for @exportStandings.
  ///
  /// In es, this message translates to:
  /// **'Clasificación (CSV)'**
  String get exportStandings;

  /// No description provided for @exportMatches.
  ///
  /// In es, this message translates to:
  /// **'Combates (CSV)'**
  String get exportMatches;

  /// No description provided for @exportTimeline.
  ///
  /// In es, this message translates to:
  /// **'Línea de tiempo (CSV)'**
  String get exportTimeline;

  /// No description provided for @organizationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Clubes'**
  String get organizationsTitle;

  /// No description provided for @organizationsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay clubes. Añádelos para indicar el de cada inscrito.'**
  String get organizationsEmpty;

  /// No description provided for @organizationAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir club'**
  String get organizationAdd;

  /// No description provided for @organizationEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar el club'**
  String get organizationEdit;

  /// No description provided for @organizationRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar club'**
  String get organizationRemove;

  /// No description provided for @organizationName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del club'**
  String get organizationName;

  /// No description provided for @organizationShortName.
  ///
  /// In es, this message translates to:
  /// **'Abreviatura (opcional)'**
  String get organizationShortName;

  /// No description provided for @organizationLabel.
  ///
  /// In es, this message translates to:
  /// **'Club'**
  String get organizationLabel;

  /// No description provided for @organizationNone.
  ///
  /// In es, this message translates to:
  /// **'Sin club'**
  String get organizationNone;

  /// No description provided for @organizationsConflict.
  ///
  /// In es, this message translates to:
  /// **'No se puede: ese club tiene inscritos o ya hay otro con el mismo nombre.'**
  String get organizationsConflict;

  /// No description provided for @exportParticipants.
  ///
  /// In es, this message translates to:
  /// **'Inscritos (CSV)'**
  String get exportParticipants;

  /// No description provided for @exportFull.
  ///
  /// In es, this message translates to:
  /// **'Todo el evento (.zip)'**
  String get exportFull;

  /// No description provided for @importResults.
  ///
  /// In es, this message translates to:
  /// **'Importar resultados del pabellón'**
  String get importResults;

  /// No description provided for @importResultsTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Importar estos resultados?'**
  String get importResultsTitle;

  /// No description provided for @importResultsBody.
  ///
  /// In es, this message translates to:
  /// **'Se añadirán {groups} grupos, {matches} combates y {actions} acciones del marcador, y {participants} inscritos que aquí no estaban. No se puede deshacer.'**
  String importResultsBody(
    int groups,
    int matches,
    int actions,
    int participants,
  );

  /// No description provided for @importResultsConfirm.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get importResultsConfirm;

  /// No description provided for @importResultsDone.
  ///
  /// In es, this message translates to:
  /// **'Resultados importados.'**
  String get importResultsDone;

  /// No description provided for @importResultsAlready.
  ///
  /// In es, this message translates to:
  /// **'Estos resultados ya estaban importados: no cambia nada.'**
  String get importResultsAlready;

  /// No description provided for @importResultsOtherEvent.
  ///
  /// In es, this message translates to:
  /// **'El fichero es de otro evento (otro nombre o fecha).'**
  String get importResultsOtherEvent;

  /// No description provided for @importResultsConflict.
  ///
  /// In es, this message translates to:
  /// **'Este evento ya tiene grupos propios: los resultados solo se importan en un evento sin competición.'**
  String get importResultsConflict;

  /// No description provided for @importResultsInvalid.
  ///
  /// In es, this message translates to:
  /// **'El fichero no es una exportación de Brackety (.zip o .brackety) con resultados.'**
  String get importResultsInvalid;

  /// No description provided for @importResultsError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido importar los resultados.'**
  String get importResultsError;

  /// No description provided for @exportError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido exportar.'**
  String get exportError;

  /// No description provided for @matchLive.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get matchLive;

  /// No description provided for @matchNotStarted.
  ///
  /// In es, this message translates to:
  /// **'Sin empezar'**
  String get matchNotStarted;

  /// No description provided for @teamName.
  ///
  /// In es, this message translates to:
  /// **'Equipo {number}'**
  String teamName(int number);

  /// No description provided for @teamGhostName.
  ///
  /// In es, this message translates to:
  /// **'Equipo {number} (comodín)'**
  String teamGhostName(int number);

  /// No description provided for @tabParticipants.
  ///
  /// In es, this message translates to:
  /// **'Alumnos'**
  String get tabParticipants;

  /// No description provided for @tabTeams.
  ///
  /// In es, this message translates to:
  /// **'Equipos'**
  String get tabTeams;

  /// No description provided for @individualGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo individual'**
  String get individualGroup;

  /// No description provided for @teamGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo por equipos'**
  String get teamGroup;

  /// No description provided for @matPickerLabel.
  ///
  /// In es, this message translates to:
  /// **'Tapiz'**
  String get matPickerLabel;

  /// No description provided for @matAuto.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get matAuto;

  /// No description provided for @matAutoOption.
  ///
  /// In es, this message translates to:
  /// **'El que antes quede libre'**
  String get matAutoOption;

  /// No description provided for @matAutoHint.
  ///
  /// In es, this message translates to:
  /// **'Se asignará automáticamente al tapiz que antes quede libre.'**
  String get matAutoHint;

  /// No description provided for @matManualHint.
  ///
  /// In es, this message translates to:
  /// **'Irá al {mat}, elegido a mano.'**
  String matManualHint(String mat);

  /// No description provided for @individualGroupHint.
  ///
  /// In es, this message translates to:
  /// **'Para quien se quede sin equipo: grupos de 4 alumnos.'**
  String get individualGroupHint;

  /// No description provided for @categoryTeamCounts.
  ///
  /// In es, this message translates to:
  /// **'{participants} inscritos · {teams} equipos · {grouped} en grupos'**
  String categoryTeamCounts(int participants, int teams, int grouped);

  /// No description provided for @newTeamCount.
  ///
  /// In es, this message translates to:
  /// **'Equipo nuevo · {count}/{size}'**
  String newTeamCount(int count, int size);

  /// No description provided for @createTeam.
  ///
  /// In es, this message translates to:
  /// **'Crear equipo'**
  String get createTeam;

  /// No description provided for @teamCreated.
  ///
  /// In es, this message translates to:
  /// **'Creado el {team}'**
  String teamCreated(String team);

  /// No description provided for @teamConflict.
  ///
  /// In es, this message translates to:
  /// **'Algún alumno ya está en un equipo o grupo. La lista se ha actualizado.'**
  String get teamConflict;

  /// No description provided for @teamError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido crear el equipo.'**
  String get teamError;

  /// No description provided for @teamsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay equipos: créalos en Alumnos.'**
  String get teamsEmpty;

  /// No description provided for @deleteTeam.
  ///
  /// In es, this message translates to:
  /// **'Deshacer equipo'**
  String get deleteTeam;

  /// No description provided for @deleteTeamConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Deshacer el {team}? Sus alumnos quedan libres.'**
  String deleteTeamConfirm(String team);

  /// No description provided for @deleteTeamError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido deshacer el equipo.'**
  String get deleteTeamError;

  /// No description provided for @draftGhostTeam.
  ///
  /// In es, this message translates to:
  /// **'Equipo comodín'**
  String get draftGhostTeam;

  /// No description provided for @draftGhostTeamHint.
  ///
  /// In es, this message translates to:
  /// **'Equipos comodín (hasta 3): de 2 o hasta {size} alumnos cualesquiera de la categoría que no estén ya en el grupo. Combaten pero no puntúan.'**
  String draftGhostTeamHint(int size);

  /// No description provided for @addGhostTeam.
  ///
  /// In es, this message translates to:
  /// **'Añadir equipo comodín'**
  String get addGhostTeam;

  /// No description provided for @teamGroupPoolHint.
  ///
  /// In es, this message translates to:
  /// **'Sin tapiz: sus combates se reparten entre los tapices sin grupos individuales.'**
  String get teamGroupPoolHint;

  /// No description provided for @pickGhostTeam.
  ///
  /// In es, this message translates to:
  /// **'Elegir alumnos · {count}/{size}'**
  String pickGhostTeam(int count, int size);

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi cuenta'**
  String get settingsTitle;

  /// No description provided for @appSettingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes de la app'**
  String get appSettingsTitle;

  /// No description provided for @menuAccountHint.
  ///
  /// In es, this message translates to:
  /// **'Email, perfiles, acceso y tus datos'**
  String get menuAccountHint;

  /// No description provided for @menuAppSettingsHint.
  ///
  /// In es, this message translates to:
  /// **'Idioma, apariencia y versión'**
  String get menuAppSettingsHint;

  /// No description provided for @accountGroupAccess.
  ///
  /// In es, this message translates to:
  /// **'Acceso'**
  String get accountGroupAccess;

  /// No description provided for @accountGroupWho.
  ///
  /// In es, this message translates to:
  /// **'Quién eres en Brackety'**
  String get accountGroupWho;

  /// No description provided for @accountGroupPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y datos'**
  String get accountGroupPrivacy;

  /// No description provided for @appGroupAbout.
  ///
  /// In es, this message translates to:
  /// **'Acerca de Brackety'**
  String get appGroupAbout;

  /// No description provided for @settingsEmailRowSummary.
  ///
  /// In es, this message translates to:
  /// **'{email} · {state}'**
  String settingsEmailRowSummary(String email, String state);

  /// No description provided for @listSeparator.
  ///
  /// In es, this message translates to:
  /// **', '**
  String get listSeparator;

  /// No description provided for @settingsEmailRow.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get settingsEmailRow;

  /// No description provided for @settingsAccessRow.
  ///
  /// In es, this message translates to:
  /// **'Contraseña y formas de entrar'**
  String get settingsAccessRow;

  /// No description provided for @settingsDataRow.
  ///
  /// In es, this message translates to:
  /// **'Descargar mis datos'**
  String get settingsDataRow;

  /// No description provided for @settingsDataRowHint.
  ///
  /// In es, this message translates to:
  /// **'Un archivo con todo lo que guardamos de ti'**
  String get settingsDataRowHint;

  /// No description provided for @settingsLegalRow.
  ///
  /// In es, this message translates to:
  /// **'Textos legales'**
  String get settingsLegalRow;

  /// No description provided for @settingsDeleteRow.
  ///
  /// In es, this message translates to:
  /// **'Borrar la cuenta'**
  String get settingsDeleteRow;

  /// No description provided for @appGroupPrefs.
  ///
  /// In es, this message translates to:
  /// **'Preferencias'**
  String get appGroupPrefs;

  /// No description provided for @appLanguageAppearance.
  ///
  /// In es, this message translates to:
  /// **'Idioma y apariencia'**
  String get appLanguageAppearance;

  /// No description provided for @appGoToAccount.
  ///
  /// In es, this message translates to:
  /// **'Ir a Mi cuenta'**
  String get appGoToAccount;

  /// No description provided for @appGoToAppSettings.
  ///
  /// In es, this message translates to:
  /// **'Ir a Ajustes de la app'**
  String get appGoToAppSettings;

  /// No description provided for @prefsTextDevice.
  ///
  /// In es, this message translates to:
  /// **'Como en el dispositivo'**
  String get prefsTextDevice;

  /// No description provided for @prefsTextDeviceHint.
  ///
  /// In es, this message translates to:
  /// **'Sigue al tamaño que elijas en el móvil o el navegador.'**
  String get prefsTextDeviceHint;

  /// No description provided for @prefsTextOwn.
  ///
  /// In es, this message translates to:
  /// **'Elegirlo aquí'**
  String get prefsTextOwn;

  /// No description provided for @prefsTextOwnHint.
  ///
  /// In es, this message translates to:
  /// **'Solo para Brackety.'**
  String get prefsTextOwnHint;

  /// No description provided for @prefsContrast.
  ///
  /// In es, this message translates to:
  /// **'Contraste'**
  String get prefsContrast;

  /// No description provided for @settingsAppearanceNote.
  ///
  /// In es, this message translates to:
  /// **'Se guarda solo en este dispositivo. El marcador también lo sigue.'**
  String get settingsAppearanceNote;

  /// No description provided for @prefsContrastNote.
  ///
  /// In es, this message translates to:
  /// **'Aun sin activarlo, todos los textos y botones de Brackety cumplen el contraste mínimo de accesibilidad, en claro y en oscuro.'**
  String get prefsContrastNote;

  /// No description provided for @prefsBellShort.
  ///
  /// In es, this message translates to:
  /// **'campana'**
  String get prefsBellShort;

  /// No description provided for @prefsVibrateShort.
  ///
  /// In es, this message translates to:
  /// **'vibración'**
  String get prefsVibrateShort;

  /// No description provided for @prefsScreenOnShort.
  ///
  /// In es, this message translates to:
  /// **'pantalla encendida'**
  String get prefsScreenOnShort;

  /// No description provided for @prefsAllOff.
  ///
  /// In es, this message translates to:
  /// **'Todo desactivado'**
  String get prefsAllOff;

  /// No description provided for @prefsText.
  ///
  /// In es, this message translates to:
  /// **'Texto y contraste'**
  String get prefsText;

  /// No description provided for @prefsTextSize.
  ///
  /// In es, this message translates to:
  /// **'Tamaño del texto'**
  String get prefsTextSize;

  /// No description provided for @prefsTextSizePercent.
  ///
  /// In es, this message translates to:
  /// **'{percent} %'**
  String prefsTextSizePercent(int percent);

  /// No description provided for @prefsTextPreview.
  ///
  /// In es, this message translates to:
  /// **'Así se verá el texto en Brackety.'**
  String get prefsTextPreview;

  /// No description provided for @prefsMoreContrast.
  ///
  /// In es, this message translates to:
  /// **'Más contraste'**
  String get prefsMoreContrast;

  /// No description provided for @prefsMoreContrastHint.
  ///
  /// In es, this message translates to:
  /// **'Los textos grises pasan a negro y los bordes se marcan más. Útil al sol o con poca vista.'**
  String get prefsMoreContrastHint;

  /// No description provided for @prefsFinished.
  ///
  /// In es, this message translates to:
  /// **'Finalizados que se muestran'**
  String get prefsFinished;

  /// No description provided for @prefsFinishedLatest.
  ///
  /// In es, this message translates to:
  /// **'Los 3 últimos'**
  String get prefsFinishedLatest;

  /// No description provided for @prefsFinishedAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get prefsFinishedAll;

  /// No description provided for @prefsFinishedNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno'**
  String get prefsFinishedNone;

  /// No description provided for @prefsScoreboard.
  ///
  /// In es, this message translates to:
  /// **'Marcador y tapiz'**
  String get prefsScoreboard;

  /// No description provided for @prefsScoreboardHint.
  ///
  /// In es, this message translates to:
  /// **'Para quien lleva un tapiz o la mesa. Cada dispositivo puede tenerlo distinto.'**
  String get prefsScoreboardHint;

  /// No description provided for @prefsBell.
  ///
  /// In es, this message translates to:
  /// **'Campana'**
  String get prefsBell;

  /// No description provided for @prefsBellHint.
  ///
  /// In es, this message translates to:
  /// **'Al empezar, a falta de 10 segundos y al acabar.'**
  String get prefsBellHint;

  /// No description provided for @prefsVibrate.
  ///
  /// In es, this message translates to:
  /// **'Vibrar a 10 s del final y al acabar'**
  String get prefsVibrate;

  /// No description provided for @prefsVibrateHint.
  ///
  /// In es, this message translates to:
  /// **'En los móviles que lo permiten.'**
  String get prefsVibrateHint;

  /// No description provided for @prefsScreenOn.
  ///
  /// In es, this message translates to:
  /// **'Mantener la pantalla encendida'**
  String get prefsScreenOn;

  /// No description provided for @prefsScreenOnHint.
  ///
  /// In es, this message translates to:
  /// **'Mientras están abiertos el marcador o el tapiz.'**
  String get prefsScreenOnHint;

  /// No description provided for @settingsEmailVerified.
  ///
  /// In es, this message translates to:
  /// **'Verificado'**
  String get settingsEmailVerified;

  /// No description provided for @settingsEmailUnverified.
  ///
  /// In es, this message translates to:
  /// **'Sin verificar'**
  String get settingsEmailUnverified;

  /// No description provided for @settingsChangeEmail.
  ///
  /// In es, this message translates to:
  /// **'Cambiar email'**
  String get settingsChangeEmail;

  /// No description provided for @changeEmailNew.
  ///
  /// In es, this message translates to:
  /// **'Email nuevo'**
  String get changeEmailNew;

  /// No description provided for @changeEmailSubmit.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get changeEmailSubmit;

  /// No description provided for @changeEmailSent.
  ///
  /// In es, this message translates to:
  /// **'Hemos enviado un email a {email}. Abre su enlace para terminar el cambio (caduca en 24 horas).'**
  String changeEmailSent(String email);

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageHint.
  ///
  /// In es, this message translates to:
  /// **'También es el de los emails que te enviamos.'**
  String get settingsLanguageHint;

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsLanguageError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido cambiar el idioma.'**
  String get settingsLanguageError;

  /// No description provided for @settingsProfiles.
  ///
  /// In es, this message translates to:
  /// **'Perfiles'**
  String get settingsProfiles;

  /// No description provided for @profileValidated.
  ///
  /// In es, this message translates to:
  /// **'Validado'**
  String get profileValidated;

  /// No description provided for @profilePendingValidation.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de validación'**
  String get profilePendingValidation;

  /// No description provided for @profileTaxId.
  ///
  /// In es, this message translates to:
  /// **'CIF: {taxId}'**
  String profileTaxId(String taxId);

  /// No description provided for @profileAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir perfil'**
  String get profileAdd;

  /// No description provided for @profileAdded.
  ///
  /// In es, this message translates to:
  /// **'Perfil añadido.'**
  String get profileAdded;

  /// No description provided for @profileRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar perfil'**
  String get profileRemove;

  /// No description provided for @profileRemoveConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar el perfil {profile}?'**
  String profileRemoveConfirm(String profile);

  /// No description provided for @profileRemoved.
  ///
  /// In es, this message translates to:
  /// **'Perfil quitado.'**
  String get profileRemoved;

  /// No description provided for @removeAction.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get removeAction;

  /// No description provided for @profileLast.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta necesita al menos un perfil.'**
  String get profileLast;

  /// No description provided for @profileCombination.
  ///
  /// In es, this message translates to:
  /// **'Ese perfil no se puede combinar con los que ya tienes.'**
  String get profileCombination;

  /// No description provided for @profileNeedsVerifiedEmail.
  ///
  /// In es, this message translates to:
  /// **'Verifica tu email antes de añadir perfiles.'**
  String get profileNeedsVerifiedEmail;

  /// No description provided for @signInPassword.
  ///
  /// In es, this message translates to:
  /// **'Email y contraseña'**
  String get signInPassword;

  /// No description provided for @signInGoogle.
  ///
  /// In es, this message translates to:
  /// **'Google'**
  String get signInGoogle;

  /// No description provided for @googleUnlink.
  ///
  /// In es, this message translates to:
  /// **'Desvincular'**
  String get googleUnlink;

  /// No description provided for @googleUnlinkConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Desvincular tu cuenta de Google? Solo podrás entrar con email y contraseña.'**
  String get googleUnlinkConfirm;

  /// No description provided for @googleUnlinked.
  ///
  /// In es, this message translates to:
  /// **'Google desvinculado.'**
  String get googleUnlinked;

  /// No description provided for @passwordRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar contraseña'**
  String get passwordRemove;

  /// No description provided for @passwordRemoveConfirm.
  ///
  /// In es, this message translates to:
  /// **'Solo podrás entrar con Google y se cerrarán todas tus sesiones, también esta. Para volver a tener contraseña, usa «¿Has olvidado la contraseña?».'**
  String get passwordRemoveConfirm;

  /// No description provided for @lastSignInMethod.
  ///
  /// In es, this message translates to:
  /// **'Es tu único método de acceso. Añade otro antes.'**
  String get lastSignInMethod;

  /// No description provided for @needsGoogle.
  ///
  /// In es, this message translates to:
  /// **'Esta acción pide confirmar con Google, que llegará pronto a la app.'**
  String get needsGoogle;

  /// No description provided for @settingsDataHint.
  ///
  /// In es, this message translates to:
  /// **'Descarga una copia de los datos de tu cuenta (JSON).'**
  String get settingsDataHint;

  /// No description provided for @settingsExport.
  ///
  /// In es, this message translates to:
  /// **'Exportar mis datos'**
  String get settingsExport;

  /// No description provided for @deleteAccount.
  ///
  /// In es, this message translates to:
  /// **'Borrar cuenta'**
  String get deleteAccount;

  /// No description provided for @deleteAccountHint.
  ///
  /// In es, this message translates to:
  /// **'Se borra definitivamente a los 30 días. Hasta entonces puedes recuperarla iniciando sesión.'**
  String get deleteAccountHint;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar tu cuenta?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In es, this message translates to:
  /// **'Se cerrarán todas tus sesiones. La cuenta, con sus perfiles y datos, se borrará definitivamente a los 30 días. Hasta entonces puedes recuperarla iniciando sesión.'**
  String get deleteAccountBody;

  /// No description provided for @deleteOwnsEvents.
  ///
  /// In es, this message translates to:
  /// **'Eres responsable de eventos. Cédelos a otra persona o bórralos antes de borrar tu cuenta.'**
  String get deleteOwnsEvents;

  /// No description provided for @loginAccountDeleted.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta se borrará el {date}. Inicia sesión antes para recuperarla.'**
  String loginAccountDeleted(String date);

  /// No description provided for @loginUserLabel.
  ///
  /// In es, this message translates to:
  /// **'Email o usuario'**
  String get loginUserLabel;

  /// No description provided for @loginQrLostTitle.
  ///
  /// In es, this message translates to:
  /// **'Se ha cerrado tu sesión'**
  String get loginQrLostTitle;

  /// No description provided for @loginQrLostBody.
  ///
  /// In es, this message translates to:
  /// **'Escribe la contraseña que te dio el club. No hace falta otro QR.'**
  String get loginQrLostBody;

  /// No description provided for @loginQrUser.
  ///
  /// In es, this message translates to:
  /// **'Tu usuario'**
  String get loginQrUser;

  /// No description provided for @loginOtherAccount.
  ///
  /// In es, this message translates to:
  /// **'Entrar con otra cuenta'**
  String get loginOtherAccount;

  /// No description provided for @loginPasswordRemoved.
  ///
  /// In es, this message translates to:
  /// **'Contraseña quitada y sesiones cerradas. Ya solo puedes entrar con Google.'**
  String get loginPasswordRemoved;

  /// No description provided for @reauthTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirma que eres tú'**
  String get reauthTitle;

  /// No description provided for @reauthBody.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu contraseña para continuar.'**
  String get reauthBody;

  /// No description provided for @reauthSubmit.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get reauthSubmit;

  /// No description provided for @reauthFailed.
  ///
  /// In es, this message translates to:
  /// **'Contraseña incorrecta.'**
  String get reauthFailed;

  /// No description provided for @settingsLogout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get settingsLogout;

  /// No description provided for @confirmEmailChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambio de email'**
  String get confirmEmailChangeTitle;

  /// No description provided for @confirmEmailChangeDone.
  ///
  /// In es, this message translates to:
  /// **'Email cambiado. Se han cerrado todas las sesiones: inicia sesión con el email nuevo.'**
  String get confirmEmailChangeDone;

  /// No description provided for @categoryIndividual.
  ///
  /// In es, this message translates to:
  /// **'Individual'**
  String get categoryIndividual;

  /// No description provided for @categoryTeams.
  ///
  /// In es, this message translates to:
  /// **'Equipos de 2 o 3'**
  String get categoryTeams;

  /// No description provided for @categoryAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir categoría'**
  String get categoryAdd;

  /// No description provided for @categoryEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar categoría'**
  String get categoryEdit;

  /// No description provided for @categoryRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar la categoría'**
  String get categoryRemove;

  /// No description provided for @categoryNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get categoryNameLabel;

  /// No description provided for @categoryMinAge.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get categoryMinAge;

  /// No description provided for @categoryMaxAge.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get categoryMaxAge;

  /// No description provided for @categoryOwnLength.
  ///
  /// In es, this message translates to:
  /// **'{length} por combate'**
  String categoryOwnLength(String length);

  /// No description provided for @categoryMatchLength.
  ///
  /// In es, this message translates to:
  /// **'Duración propia (min:s)'**
  String get categoryMatchLength;

  /// No description provided for @categoryMatchLengthHint.
  ///
  /// In es, this message translates to:
  /// **'Vacía: la del evento. En grappling, 4:00 para U13, U15 y veteranos.'**
  String get categoryMatchLengthHint;

  /// No description provided for @categoryByTeams.
  ///
  /// In es, this message translates to:
  /// **'Por equipos'**
  String get categoryByTeams;

  /// No description provided for @categoryGroupSizes.
  ///
  /// In es, this message translates to:
  /// **'Grupos de {min} a {max}'**
  String categoryGroupSizes(int min, int max);

  /// No description provided for @categoryReturnLeg.
  ///
  /// In es, this message translates to:
  /// **'Ida y vuelta'**
  String get categoryReturnLeg;

  /// No description provided for @categoryGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos'**
  String get categoryGroups;

  /// No description provided for @categoryGroupFrom.
  ///
  /// In es, this message translates to:
  /// **'De'**
  String get categoryGroupFrom;

  /// No description provided for @categoryGroupTo.
  ///
  /// In es, this message translates to:
  /// **'A'**
  String get categoryGroupTo;

  /// No description provided for @categoryGroupLess.
  ///
  /// In es, this message translates to:
  /// **'{label}: uno menos'**
  String categoryGroupLess(String label);

  /// No description provided for @categoryGroupMore.
  ///
  /// In es, this message translates to:
  /// **'{label}: uno más'**
  String categoryGroupMore(String label);

  /// No description provided for @categoryReturnLegInUse.
  ///
  /// In es, this message translates to:
  /// **'Esta categoría ya tiene grupos: no puede cambiar la ida y vuelta.'**
  String get categoryReturnLegInUse;

  /// No description provided for @categoryGroupSize.
  ///
  /// In es, this message translates to:
  /// **'Grupos de {size}'**
  String categoryGroupSize(int size);

  /// No description provided for @categoryAgesInvalid.
  ///
  /// In es, this message translates to:
  /// **'La edad mínima no puede ser mayor que la máxima.'**
  String get categoryAgesInvalid;

  /// No description provided for @categoriesInUse.
  ///
  /// In es, this message translates to:
  /// **'Una categoría con grupos o equipos solo puede cambiar de nombre.'**
  String get categoriesInUse;

  /// No description provided for @categoriesInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa las categorías: las edades no pueden solaparse.'**
  String get categoriesInvalid;

  /// No description provided for @standingTeam.
  ///
  /// In es, this message translates to:
  /// **'{team} · {detail}'**
  String standingTeam(String team, String detail);

  /// No description provided for @categoryAgeSuffix.
  ///
  /// In es, this message translates to:
  /// **'años'**
  String get categoryAgeSuffix;

  /// No description provided for @splitByAge.
  ///
  /// In es, this message translates to:
  /// **'Separar por edad'**
  String get splitByAge;

  /// No description provided for @ageHeading.
  ///
  /// In es, this message translates to:
  /// **'{age} años · {count}'**
  String ageHeading(int age, int count);

  /// No description provided for @categoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get categoryLabel;

  /// No description provided for @categoryByAge.
  ///
  /// In es, this message translates to:
  /// **'Automática por edad'**
  String get categoryByAge;

  /// No description provided for @importButton.
  ///
  /// In es, this message translates to:
  /// **'Importar alumnos'**
  String get importButton;

  /// No description provided for @importFormatTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo debe ser la lista'**
  String get importFormatTitle;

  /// No description provided for @importTemplate.
  ///
  /// In es, this message translates to:
  /// **'Descargar plantilla'**
  String get importTemplate;

  /// No description provided for @importConsent.
  ///
  /// In es, this message translates to:
  /// **'Confirmo que todos los alumnos de esta lista, y sus tutores si son menores, han aceptado inscribirse en este evento sin excepción.'**
  String get importConsent;

  /// No description provided for @importSummary.
  ///
  /// In es, this message translates to:
  /// **'{total} alumnos · {errors} con errores · {warnings} para revisar'**
  String importSummary(int total, int errors, int warnings);

  /// No description provided for @importRegister.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Inscribir 1 alumno} other{Inscribir {count} alumnos}}'**
  String importRegister(int count);

  /// No description provided for @importRegistered.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 alumno inscrito} other{{count} alumnos inscritos}}'**
  String importRegistered(int count);

  /// No description provided for @importRegisterRefused.
  ///
  /// In es, this message translates to:
  /// **'No se ha inscrito nadie: revisa las filas marcadas.'**
  String get importRegisterRefused;

  /// No description provided for @importAddRow.
  ///
  /// In es, this message translates to:
  /// **'Añadir alumno'**
  String get importAddRow;

  /// No description provided for @importEditRow.
  ///
  /// In es, this message translates to:
  /// **'Editar alumno'**
  String get importEditRow;

  /// No description provided for @importRemoveRow.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la lista'**
  String get importRemoveRow;

  /// No description provided for @importStartOver.
  ///
  /// In es, this message translates to:
  /// **'Volver a subir'**
  String get importStartOver;

  /// No description provided for @importEmpty.
  ///
  /// In es, this message translates to:
  /// **'La lista no tiene alumnos.'**
  String get importEmpty;

  /// No description provided for @importUseCategory.
  ///
  /// In es, this message translates to:
  /// **'Usar {name}'**
  String importUseCategory(String name);

  /// No description provided for @fieldFirstName.
  ///
  /// In es, this message translates to:
  /// **'el nombre'**
  String get fieldFirstName;

  /// No description provided for @fieldLastName.
  ///
  /// In es, this message translates to:
  /// **'los apellidos'**
  String get fieldLastName;

  /// No description provided for @fieldBirthDate.
  ///
  /// In es, this message translates to:
  /// **'la fecha de nacimiento'**
  String get fieldBirthDate;

  /// No description provided for @fieldHeight.
  ///
  /// In es, this message translates to:
  /// **'la estatura'**
  String get fieldHeight;

  /// No description provided for @fieldSex.
  ///
  /// In es, this message translates to:
  /// **'el sexo'**
  String get fieldSex;

  /// No description provided for @fieldWeight.
  ///
  /// In es, this message translates to:
  /// **'el peso'**
  String get fieldWeight;

  /// No description provided for @issueWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso {kg}: tiene que estar entre 10 y 250 kg, con un decimal como mucho'**
  String issueWeight(String kg);

  /// No description provided for @fieldCategory.
  ///
  /// In es, this message translates to:
  /// **'la categoría'**
  String get fieldCategory;

  /// No description provided for @issueMissing.
  ///
  /// In es, this message translates to:
  /// **'Falta {field}'**
  String issueMissing(String field);

  /// No description provided for @issueTooLong.
  ///
  /// In es, this message translates to:
  /// **'Demasiado largo: {field}'**
  String issueTooLong(String field);

  /// No description provided for @issueInvalidDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha no válida: {text}'**
  String issueInvalidDate(String text);

  /// No description provided for @issueFutureDate.
  ///
  /// In es, this message translates to:
  /// **'La fecha de nacimiento tiene que ser anterior a hoy'**
  String get issueFutureDate;

  /// No description provided for @issueHeight.
  ///
  /// In es, this message translates to:
  /// **'Estatura {cm}: tiene que estar entre 50 y 250 cm'**
  String issueHeight(String cm);

  /// No description provided for @issueNoCategory.
  ///
  /// In es, this message translates to:
  /// **'Ninguna categoría del evento es para {age} años'**
  String issueNoCategory(String age);

  /// No description provided for @issueUnknownCategory.
  ///
  /// In es, this message translates to:
  /// **'La categoría «{name}» no existe en el evento'**
  String issueUnknownCategory(String name);

  /// No description provided for @issueChosenCategoryGone.
  ///
  /// In es, this message translates to:
  /// **'La categoría elegida ya no existe'**
  String get issueChosenCategoryGone;

  /// No description provided for @issueCategoryMismatch.
  ///
  /// In es, this message translates to:
  /// **'Indica {written}, pero por su edad le corresponde {byAge}'**
  String issueCategoryMismatch(String written, String byAge);

  /// No description provided for @issueDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Repetido en la lista (fila {row})'**
  String issueDuplicate(String row);

  /// No description provided for @issueAlreadyRegistered.
  ///
  /// In es, this message translates to:
  /// **'Ya está inscrito en el evento'**
  String get issueAlreadyRegistered;

  /// No description provided for @issueUnsure.
  ///
  /// In es, this message translates to:
  /// **'Revisa {field}: no se leyó con seguridad'**
  String issueUnsure(String field);

  /// No description provided for @legalPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get legalPrivacy;

  /// No description provided for @legalTerms.
  ///
  /// In es, this message translates to:
  /// **'Términos de uso'**
  String get legalTerms;

  /// No description provided for @legalCookies.
  ///
  /// In es, this message translates to:
  /// **'Política de cookies'**
  String get legalCookies;

  /// No description provided for @legalNotice.
  ///
  /// In es, this message translates to:
  /// **'Aviso legal'**
  String get legalNotice;

  /// No description provided for @legalPrivacyShort.
  ///
  /// In es, this message translates to:
  /// **'Privacidad'**
  String get legalPrivacyShort;

  /// No description provided for @legalTermsShort.
  ///
  /// In es, this message translates to:
  /// **'Términos'**
  String get legalTermsShort;

  /// No description provided for @legalCookiesShort.
  ///
  /// In es, this message translates to:
  /// **'Cookies'**
  String get legalCookiesShort;

  /// No description provided for @legalLicenses.
  ///
  /// In es, this message translates to:
  /// **'Licencias'**
  String get legalLicenses;

  /// No description provided for @legalPrivacyLink.
  ///
  /// In es, this message translates to:
  /// **'política de privacidad'**
  String get legalPrivacyLink;

  /// No description provided for @legalTermsLink.
  ///
  /// In es, this message translates to:
  /// **'términos de uso'**
  String get legalTermsLink;

  /// No description provided for @legalNotFound.
  ///
  /// In es, this message translates to:
  /// **'Esta página legal no existe.'**
  String get legalNotFound;

  /// No description provided for @registerLegalOutdated.
  ///
  /// In es, this message translates to:
  /// **'Los términos de uso o la política de privacidad han cambiado. Revísalos y vuelve a aceptarlos.'**
  String get registerLegalOutdated;

  /// No description provided for @participantPrivacyNotice.
  ///
  /// In es, this message translates to:
  /// **'Los datos del alumno se tratan según la {privacy}.'**
  String participantPrivacyNotice(String privacy);

  /// No description provided for @importPrivacyNotice.
  ///
  /// In es, this message translates to:
  /// **'Los datos de los alumnos se tratan según la {privacy}.'**
  String importPrivacyNotice(String privacy);

  /// No description provided for @serverCurrent.
  ///
  /// In es, this message translates to:
  /// **'Servidor: {name}'**
  String serverCurrent(String name);

  /// No description provided for @serverChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get serverChange;

  /// No description provided for @serverDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Elegir servidor'**
  String get serverDialogTitle;

  /// No description provided for @serverHall.
  ///
  /// In es, this message translates to:
  /// **'Pabellón'**
  String get serverHall;

  /// No description provided for @serverInternet.
  ///
  /// In es, this message translates to:
  /// **'Internet'**
  String get serverInternet;

  /// No description provided for @serverOther.
  ///
  /// In es, this message translates to:
  /// **'Otra URL'**
  String get serverOther;

  /// No description provided for @serverUrlLabel.
  ///
  /// In es, this message translates to:
  /// **'URL del servidor'**
  String get serverUrlLabel;

  /// No description provided for @serverUrlHint.
  ///
  /// In es, this message translates to:
  /// **'https://servidor.ejemplo'**
  String get serverUrlHint;

  /// No description provided for @serverUrlInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe una URL que empiece por http:// o https:// y tenga servidor.'**
  String get serverUrlInvalid;

  /// No description provided for @serverUrlCleartext.
  ///
  /// In es, this message translates to:
  /// **'Sin https la app solo llega al pabellón (192.168.137.1): con esta URL no conectará.'**
  String get serverUrlCleartext;

  /// No description provided for @serverUse.
  ///
  /// In es, this message translates to:
  /// **'Usar'**
  String get serverUse;

  /// No description provided for @syncConnected.
  ///
  /// In es, this message translates to:
  /// **'Conectado'**
  String get syncConnected;

  /// No description provided for @syncOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get syncOffline;

  /// No description provided for @syncPending.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 acción pendiente} other{{count} acciones pendientes}}'**
  String syncPending(int count);

  /// No description provided for @syncRejected.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 acción rechazada} other{{count} acciones rechazadas}}'**
  String syncRejected(int count);

  /// No description provided for @syncRejectedShow.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get syncRejectedShow;

  /// No description provided for @syncRejectedTitle.
  ///
  /// In es, this message translates to:
  /// **'Acciones rechazadas'**
  String get syncRejectedTitle;

  /// No description provided for @syncRejectedBody.
  ///
  /// In es, this message translates to:
  /// **'El servidor no aceptó estas acciones y no cuentan en el combate. Avisa al club si hace falta.'**
  String get syncRejectedBody;

  /// No description provided for @syncRejectedDismiss.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la lista'**
  String get syncRejectedDismiss;

  /// No description provided for @syncExport.
  ///
  /// In es, this message translates to:
  /// **'Exportar acciones pendientes'**
  String get syncExport;

  /// No description provided for @syncExportBody.
  ///
  /// In es, this message translates to:
  /// **'Si este dispositivo no vuelve a conectar, entrega el fichero al club: lo importa desde su panel y no se pierde nada.'**
  String get syncExportBody;

  /// No description provided for @syncExportSave.
  ///
  /// In es, this message translates to:
  /// **'Descargar CSV'**
  String get syncExportSave;

  /// No description provided for @importOps.
  ///
  /// In es, this message translates to:
  /// **'Recuperar un dispositivo sin conexión'**
  String get importOps;

  /// No description provided for @importOpsResult.
  ///
  /// In es, this message translates to:
  /// **'Importadas: {applied} nuevas · {duplicates} ya estaban · {inReview} a revisión · {skipped} rechazadas'**
  String importOpsResult(
    int applied,
    int duplicates,
    int inReview,
    int skipped,
  );

  /// No description provided for @importOpsError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido importar: el fichero no es de acciones pendientes o es de otro evento.'**
  String get importOpsError;

  /// No description provided for @matOfflineBoard.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: tablero guardado en este dispositivo. Sin recomendado; puedes empezar un pendiente si no hay otro en curso.'**
  String get matOfflineBoard;

  /// No description provided for @matSyncingTitle.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando combates'**
  String get matSyncingTitle;

  /// No description provided for @matSyncingBody.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Han cambiado los tapices y al tapiz {mats} aún no le ha llegado. Hasta que le llegue, su combate propuesto puede cambiar.} other{Han cambiado los tapices y a los tapices {mats} aún no les ha llegado. Hasta que les llegue, sus combates propuestos pueden cambiar.}}'**
  String matSyncingBody(int count, String mats);

  /// No description provided for @matInReview.
  ///
  /// In es, this message translates to:
  /// **'En revisión del club'**
  String get matInReview;

  /// No description provided for @refusalFinished.
  ///
  /// In es, this message translates to:
  /// **'El combate ya está finalizado.'**
  String get refusalFinished;

  /// No description provided for @refusalOver.
  ///
  /// In es, this message translates to:
  /// **'El combate ya ha acabado.'**
  String get refusalOver;

  /// No description provided for @refusalRunning.
  ///
  /// In es, this message translates to:
  /// **'El reloj ya está en marcha.'**
  String get refusalRunning;

  /// No description provided for @refusalNotRunning.
  ///
  /// In es, this message translates to:
  /// **'El reloj no está en marcha.'**
  String get refusalNotRunning;

  /// No description provided for @refusalNothingToUndo.
  ///
  /// In es, this message translates to:
  /// **'No hay nada que deshacer.'**
  String get refusalNothingToUndo;

  /// No description provided for @refusalNotOver.
  ///
  /// In es, this message translates to:
  /// **'El combate todavía no ha acabado.'**
  String get refusalNotOver;

  /// No description provided for @refusalNotForAge.
  ///
  /// In es, this message translates to:
  /// **'El aviso de una mano solo es para alumnos de 4 a 8 años.'**
  String get refusalNotForAge;

  /// No description provided for @refusalInReview.
  ///
  /// In es, this message translates to:
  /// **'El combate está en revisión del club.'**
  String get refusalInReview;

  /// No description provided for @refusalMatBusy.
  ///
  /// In es, this message translates to:
  /// **'Hay otro combate en curso en este tapiz.'**
  String get refusalMatBusy;

  /// No description provided for @reviewBannerMatManager.
  ///
  /// In es, this message translates to:
  /// **'En revisión del club: este combate queda parado hasta que el club aplique o descarte las acciones de este móvil.'**
  String get reviewBannerMatManager;

  /// No description provided for @reviewTitle.
  ///
  /// In es, this message translates to:
  /// **'Acciones del móvil en revisión'**
  String get reviewTitle;

  /// No description provided for @reviewReasonKnownEvents.
  ///
  /// In es, this message translates to:
  /// **'Otro dispositivo escribió en el combate mientras el móvil estaba sin conexión.'**
  String get reviewReasonKnownEvents;

  /// No description provided for @reviewReasonRules.
  ///
  /// In es, this message translates to:
  /// **'Las reglas del marcador no permitían una acción del móvil.'**
  String get reviewReasonRules;

  /// No description provided for @reviewReasonAge.
  ///
  /// In es, this message translates to:
  /// **'Aviso de una mano a quien no tiene de 4 a 8 años.'**
  String get reviewReasonAge;

  /// No description provided for @reviewReasonMatBusy.
  ///
  /// In es, this message translates to:
  /// **'Había otro combate en curso en el tapiz.'**
  String get reviewReasonMatBusy;

  /// No description provided for @reviewReasonFighterBusy.
  ///
  /// In es, this message translates to:
  /// **'Un alumno estaba combatiendo en otro tapiz.'**
  String get reviewReasonFighterBusy;

  /// No description provided for @reviewReasonUnknown.
  ///
  /// In es, this message translates to:
  /// **'Choque con el servidor.'**
  String get reviewReasonUnknown;

  /// No description provided for @reviewApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get reviewApply;

  /// No description provided for @reviewDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get reviewDiscard;

  /// No description provided for @reviewApplyConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se añaden las acciones del móvil en orden y con su hora. Las que las reglas no permitan se saltan.'**
  String get reviewApplyConfirm;

  /// No description provided for @reviewDiscardConfirm.
  ///
  /// In es, this message translates to:
  /// **'Las acciones del móvil no cuentan en el combate. Quedan guardadas en el registro.'**
  String get reviewDiscardConfirm;

  /// No description provided for @reviewApplied.
  ///
  /// In es, this message translates to:
  /// **'Aplicadas: {applied} · Saltadas: {skipped}'**
  String reviewApplied(int applied, int skipped);

  /// No description provided for @reviewDiscarded.
  ///
  /// In es, this message translates to:
  /// **'Acciones descartadas.'**
  String get reviewDiscarded;

  /// No description provided for @matsInReview.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 combate en revisión} other{{count} combates en revisión}}'**
  String matsInReview(int count);

  /// No description provided for @logoutPending.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Tienes 1 acción sin enviar; si sales se perderá.} other{Tienes {count} acciones sin enviar; si sales se perderán.}}'**
  String logoutPending(int count);

  /// No description provided for @refusalNotStarted.
  ///
  /// In es, this message translates to:
  /// **'Inicia el tiempo antes de puntuar.'**
  String get refusalNotStarted;

  /// No description provided for @undoneWhat.
  ///
  /// In es, this message translates to:
  /// **'Deshecho: {what}'**
  String undoneWhat(String what);

  /// No description provided for @whatPoint.
  ///
  /// In es, this message translates to:
  /// **'+{points} {corner}'**
  String whatPoint(int points, String corner);

  /// No description provided for @whatFinish.
  ///
  /// In es, this message translates to:
  /// **'{what} {corner}'**
  String whatFinish(String what, String corner);

  /// No description provided for @whatWarning.
  ///
  /// In es, this message translates to:
  /// **'advertencia {corner}'**
  String whatWarning(String corner);

  /// No description provided for @whatOneHand.
  ///
  /// In es, this message translates to:
  /// **'una mano {corner}'**
  String whatOneHand(String corner);

  /// No description provided for @whatDisqualification.
  ///
  /// In es, this message translates to:
  /// **'descalificación {corner}'**
  String whatDisqualification(String corner);

  /// No description provided for @winner.
  ///
  /// In es, this message translates to:
  /// **'Ganador'**
  String get winner;

  /// No description provided for @draw.
  ///
  /// In es, this message translates to:
  /// **'Empate'**
  String get draw;

  /// No description provided for @matLocked.
  ///
  /// In es, this message translates to:
  /// **'No se puede abrir todavía'**
  String get matLocked;

  /// No description provided for @needsGuardian.
  ///
  /// In es, this message translates to:
  /// **'Falta tutor'**
  String get needsGuardian;

  /// No description provided for @settingsRemoveMatConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se quita el Tapiz {number}; su encargado deja de estar asignado.'**
  String settingsRemoveMatConfirm(int number);

  /// No description provided for @draftSize.
  ///
  /// In es, this message translates to:
  /// **'Tamaño'**
  String get draftSize;

  /// No description provided for @draftSizeOf.
  ///
  /// In es, this message translates to:
  /// **'Grupo de {size}'**
  String draftSizeOf(int size);

  /// No description provided for @draftTitle.
  ///
  /// In es, this message translates to:
  /// **'Grupo nuevo'**
  String get draftTitle;

  /// No description provided for @groupingCounts.
  ///
  /// In es, this message translates to:
  /// **'{free} sin grupo · {groups, plural, =1{1 grupo hecho} other{{groups} grupos hechos}}'**
  String groupingCounts(int free, int groups);

  /// No description provided for @allGroupedTitle.
  ///
  /// In es, this message translates to:
  /// **'Todos tienen grupo'**
  String get allGroupedTitle;

  /// No description provided for @allGroupedBody.
  ///
  /// In es, this message translates to:
  /// **'Si llega alguien nuevo de esta categoría, el club lo añade y saldrá aquí.'**
  String get allGroupedBody;

  /// No description provided for @measuresWriteShort.
  ///
  /// In es, this message translates to:
  /// **'Apuntar'**
  String get measuresWriteShort;

  /// No description provided for @doneGroupsPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de enviar'**
  String get doneGroupsPending;

  /// No description provided for @draftReady.
  ///
  /// In es, this message translates to:
  /// **'Completo'**
  String get draftReady;

  /// No description provided for @draftMissing.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Falta 1} other{Faltan {count}}}'**
  String draftMissing(int count);

  /// No description provided for @draftSlot.
  ///
  /// In es, this message translates to:
  /// **'Hueco {number}'**
  String draftSlot(int number);

  /// No description provided for @ghostOf.
  ///
  /// In es, this message translates to:
  /// **'{name} (comodín)'**
  String ghostOf(String name);

  /// No description provided for @settingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @accountSuspended.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta está suspendida. Si crees que es un error, escribe al contacto de privacidad que aparece en las páginas legales.'**
  String get accountSuspended;

  /// No description provided for @backTo.
  ///
  /// In es, this message translates to:
  /// **'Volver a {place}'**
  String backTo(String place);

  /// No description provided for @reasonApplyWarning.
  ///
  /// In es, this message translates to:
  /// **'Poner advertencia'**
  String get reasonApplyWarning;

  /// No description provided for @reasonApplyDisqualify.
  ///
  /// In es, this message translates to:
  /// **'Descalificar'**
  String get reasonApplyDisqualify;

  /// No description provided for @accountMenu.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get accountMenu;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @clubLeague.
  ///
  /// In es, this message translates to:
  /// **'Liga'**
  String get clubLeague;

  /// No description provided for @phaseNumber.
  ///
  /// In es, this message translates to:
  /// **'Fase {number}'**
  String phaseNumber(int number);

  /// No description provided for @leagueSwitchPhase.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de fase'**
  String get leagueSwitchPhase;

  /// No description provided for @leaguePodiumSummary.
  ///
  /// In es, this message translates to:
  /// **'Podio: {firsts} oros, {seconds} platas y {thirds} bronces por categoría'**
  String leaguePodiumSummary(int firsts, int seconds, int thirds);

  /// No description provided for @leagueEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar liga'**
  String get leagueEdit;

  /// No description provided for @leaguePhases.
  ///
  /// In es, this message translates to:
  /// **'Fases'**
  String get leaguePhases;

  /// No description provided for @leagueNewPhase.
  ///
  /// In es, this message translates to:
  /// **'Nueva fase'**
  String get leagueNewPhase;

  /// No description provided for @leaguePhaseEntries.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 inscrito} other{{count} inscritos}}'**
  String leaguePhaseEntries(int count);

  /// No description provided for @leagueCurrentPhase.
  ///
  /// In es, this message translates to:
  /// **'Esta fase'**
  String get leagueCurrentPhase;

  /// No description provided for @disciplineSoon.
  ///
  /// In es, this message translates to:
  /// **'{name} (próximamente)'**
  String disciplineSoon(String name);

  /// No description provided for @leagueStandings.
  ///
  /// In es, this message translates to:
  /// **'Clasificación de la liga'**
  String get leagueStandings;

  /// No description provided for @leagueStandingsCsv.
  ///
  /// In es, this message translates to:
  /// **'Descargar CSV'**
  String get leagueStandingsCsv;

  /// No description provided for @leagueStandingsByCategory.
  ///
  /// In es, this message translates to:
  /// **'Un CSV por categoría (.zip)'**
  String get leagueStandingsByCategory;

  /// No description provided for @leagueStandingsPdf.
  ///
  /// In es, this message translates to:
  /// **'Clasificación en PDF'**
  String get leagueStandingsPdf;

  /// No description provided for @leaguePhasePoints.
  ///
  /// In es, this message translates to:
  /// **'Fase {number}: {total} ({attendance} por asistir + {matches} en combates)'**
  String leaguePhasePoints(int number, int total, int attendance, int matches);

  /// No description provided for @leaguePhaseAbsent.
  ///
  /// In es, this message translates to:
  /// **'Fase {number}: no inscrito'**
  String leaguePhaseAbsent(int number);

  /// No description provided for @leagueNoPoints.
  ///
  /// In es, this message translates to:
  /// **'Sin puntos todavía: sin puesto'**
  String get leagueNoPoints;

  /// No description provided for @leagueCategoryHeader.
  ///
  /// In es, this message translates to:
  /// **'{category} · {count, plural, =1{1 persona} other{{count} personas}}'**
  String leagueCategoryHeader(String category, int count);

  /// No description provided for @medalGold.
  ///
  /// In es, this message translates to:
  /// **'Oro'**
  String get medalGold;

  /// No description provided for @medalSilver.
  ///
  /// In es, this message translates to:
  /// **'Plata'**
  String get medalSilver;

  /// No description provided for @medalBronze.
  ///
  /// In es, this message translates to:
  /// **'Bronce'**
  String get medalBronze;

  /// No description provided for @leaguePhaseDefaultName.
  ///
  /// In es, this message translates to:
  /// **'{league} · Fase {number}'**
  String leaguePhaseDefaultName(String league, int number);

  /// No description provided for @leagueNewPhaseTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva fase {number}'**
  String leagueNewPhaseTitle(int number);

  /// No description provided for @leagueNewPhaseHint.
  ///
  /// In es, this message translates to:
  /// **'Se copian de esta fase los tapices con sus encargados, los ayudantes, las categorías, los clubes y las reglas del marcador. Las inscripciones empiezan vacías: después puedes inscribir a los de otras fases.'**
  String get leagueNewPhaseHint;

  /// No description provided for @leaguePhaseName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la fase'**
  String get leaguePhaseName;

  /// No description provided for @leagueDiscipline.
  ///
  /// In es, this message translates to:
  /// **'Modalidad'**
  String get leagueDiscipline;

  /// No description provided for @leagueAttendancePoints.
  ///
  /// In es, this message translates to:
  /// **'Puntos por asistir'**
  String get leagueAttendancePoints;

  /// No description provided for @leagueAttendanceInvalid.
  ///
  /// In es, this message translates to:
  /// **'Entre 0 y 100'**
  String get leagueAttendanceInvalid;

  /// No description provided for @leagueNewPhaseCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear fase'**
  String get leagueNewPhaseCreate;

  /// No description provided for @leagueNewPhaseDone.
  ///
  /// In es, this message translates to:
  /// **'Fase {number} creada'**
  String leagueNewPhaseDone(int number);

  /// No description provided for @leagueName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la liga'**
  String get leagueName;

  /// No description provided for @leaguePodium.
  ///
  /// In es, this message translates to:
  /// **'Podio general'**
  String get leaguePodium;

  /// No description provided for @leaguePodiumHint.
  ///
  /// In es, this message translates to:
  /// **'Cuántos oros, platas y bronces da cada categoría en la clasificación final. Los empates comparten medalla.'**
  String get leaguePodiumHint;

  /// No description provided for @leagueCategoryPodiums.
  ///
  /// In es, this message translates to:
  /// **'Categorías con podio propio'**
  String get leagueCategoryPodiums;

  /// No description provided for @leagueOwnPodium.
  ///
  /// In es, this message translates to:
  /// **'Podio propio'**
  String get leagueOwnPodium;

  /// No description provided for @reenrolButton.
  ///
  /// In es, this message translates to:
  /// **'Inscribir de otras fases'**
  String get reenrolButton;

  /// No description provided for @reenrolTitle.
  ///
  /// In es, this message translates to:
  /// **'Inscribir de otras fases'**
  String get reenrolTitle;

  /// No description provided for @reenrolEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todos los de otras fases ya están inscritos en esta.'**
  String get reenrolEmpty;

  /// No description provided for @reenrolHint.
  ///
  /// In es, this message translates to:
  /// **'Se inscriben con sus datos de la última fase; la categoría sale de su edad en esta.'**
  String get reenrolHint;

  /// No description provided for @reenrolSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, categoría o club'**
  String get reenrolSearch;

  /// No description provided for @reenrolSelectAll.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar todos ({count})'**
  String reenrolSelectAll(int count);

  /// No description provided for @reenrolLastPhase.
  ///
  /// In es, this message translates to:
  /// **'Última: fase {number}'**
  String reenrolLastPhase(int number);

  /// No description provided for @reenrolGuardianConsent.
  ///
  /// In es, this message translates to:
  /// **'Tengo el consentimiento de los tutores de los menores seleccionados'**
  String get reenrolGuardianConsent;

  /// No description provided for @reenrolConfirm.
  ///
  /// In es, this message translates to:
  /// **'Inscribir ({count})'**
  String reenrolConfirm(int count);

  /// No description provided for @reenrolDone.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 inscrito} other{{count} inscritos}}'**
  String reenrolDone(int count);

  /// No description provided for @settingsAttendanceHint.
  ///
  /// In es, this message translates to:
  /// **'Los suma a la clasificación quien compite en un grupo de esta fase. Al cambiarlos se recalcula la clasificación.'**
  String get settingsAttendanceHint;

  /// No description provided for @draftTakenElsewhere.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{names} ya está en otro grupo: se ha quitado del grupo nuevo.} other{{names} ya están en otro grupo: se han quitado del grupo nuevo.}}'**
  String draftTakenElsewhere(int count, String names);

  /// No description provided for @teamGhostMember.
  ///
  /// In es, this message translates to:
  /// **'entra como comodín'**
  String get teamGhostMember;

  /// No description provided for @teamGhostHint.
  ///
  /// In es, this message translates to:
  /// **'Quien ya tiene equipo o grupo entra como comodín: combate, pero no puntúa por este equipo.'**
  String get teamGhostHint;

  /// No description provided for @ghostMemberName.
  ///
  /// In es, this message translates to:
  /// **'{name} (comodín)'**
  String ghostMemberName(String name);

  /// No description provided for @teamOverlapTitle.
  ///
  /// In es, this message translates to:
  /// **'No se puede: alumnos en dos equipos del grupo'**
  String get teamOverlapTitle;

  /// No description provided for @teamOverlapLine.
  ///
  /// In es, this message translates to:
  /// **'{name}: {teams}'**
  String teamOverlapLine(String name, String teams);

  /// No description provided for @groupCreatedBy.
  ///
  /// In es, this message translates to:
  /// **'por {name}'**
  String groupCreatedBy(String name);

  /// No description provided for @staffTitle.
  ///
  /// In es, this message translates to:
  /// **'Personal'**
  String get staffTitle;

  /// No description provided for @staffNameHint.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la persona'**
  String get staffNameHint;

  /// No description provided for @staffMatManager.
  ///
  /// In es, this message translates to:
  /// **'encargado'**
  String get staffMatManager;

  /// No description provided for @staffHelper.
  ///
  /// In es, this message translates to:
  /// **'ayudante'**
  String get staffHelper;

  /// No description provided for @cancelMatch.
  ///
  /// In es, this message translates to:
  /// **'Cancelar combate'**
  String get cancelMatch;

  /// No description provided for @cancelMatchTitle.
  ///
  /// In es, this message translates to:
  /// **'Cancelar el combate: vuelve a pendiente y todo a 0. ¿Por qué?'**
  String get cancelMatchTitle;

  /// No description provided for @cancelMatchDone.
  ///
  /// In es, this message translates to:
  /// **'Combate cancelado: vuelve a estar pendiente.'**
  String get cancelMatchDone;

  /// No description provided for @reopenMatch.
  ///
  /// In es, this message translates to:
  /// **'Reabrir combate'**
  String get reopenMatch;

  /// No description provided for @reopenMatchTitle.
  ///
  /// In es, this message translates to:
  /// **'Reabrir el combate para corregirlo. ¿Por qué?'**
  String get reopenMatchTitle;

  /// No description provided for @reopenMatchDone.
  ///
  /// In es, this message translates to:
  /// **'Combate reabierto: corrige y vuelve a finalizar.'**
  String get reopenMatchDone;

  /// No description provided for @refusalNotFinished.
  ///
  /// In es, this message translates to:
  /// **'El combate no está finalizado.'**
  String get refusalNotFinished;

  /// No description provided for @tlCancel.
  ///
  /// In es, this message translates to:
  /// **'Combate cancelado'**
  String get tlCancel;

  /// No description provided for @tlReopen.
  ///
  /// In es, this message translates to:
  /// **'Combate reabierto'**
  String get tlReopen;

  /// No description provided for @tlSubmission.
  ///
  /// In es, this message translates to:
  /// **'Sumisión'**
  String get tlSubmission;

  /// No description provided for @tlExtraTime.
  ///
  /// In es, this message translates to:
  /// **'Prórroga ganada'**
  String get tlExtraTime;

  /// No description provided for @tlMatManagerDecision.
  ///
  /// In es, this message translates to:
  /// **'Decisión del encargado'**
  String get tlMatManagerDecision;

  /// No description provided for @tlPositionReset.
  ///
  /// In es, this message translates to:
  /// **'Posición reiniciada'**
  String get tlPositionReset;

  /// No description provided for @matOneAtATime.
  ///
  /// In es, this message translates to:
  /// **'Hay un combate en curso: el siguiente se podrá empezar cuando acabe.'**
  String get matOneAtATime;

  /// No description provided for @keepMatch.
  ///
  /// In es, this message translates to:
  /// **'Seguir con el combate'**
  String get keepMatch;

  /// No description provided for @watchClockRunning.
  ///
  /// In es, this message translates to:
  /// **'Reloj en marcha'**
  String get watchClockRunning;

  /// No description provided for @watchClockStopped.
  ///
  /// In es, this message translates to:
  /// **'Reloj parado'**
  String get watchClockStopped;

  /// No description provided for @placeInCategory.
  ///
  /// In es, this message translates to:
  /// **'{place}.º en {category} · {age} años'**
  String placeInCategory(int place, String category, int age);

  /// No description provided for @recordTotals.
  ///
  /// In es, this message translates to:
  /// **'Asistencia {attendance} + combates {matches} = {total} puntos'**
  String recordTotals(int attendance, int matches, int total);

  /// No description provided for @recordTotalOnly.
  ///
  /// In es, this message translates to:
  /// **'{total} puntos'**
  String recordTotalOnly(int total);

  /// No description provided for @recordNoMatches.
  ///
  /// In es, this message translates to:
  /// **'Aún no está en ningún grupo.'**
  String get recordNoMatches;

  /// No description provided for @recordVs.
  ///
  /// In es, this message translates to:
  /// **'Contra {rival}'**
  String recordVs(String rival);

  /// No description provided for @recordWhere.
  ///
  /// In es, this message translates to:
  /// **'{mat} · Grupo {group}'**
  String recordWhere(String mat, int group);

  /// No description provided for @recordWon.
  ///
  /// In es, this message translates to:
  /// **'Ganado'**
  String get recordWon;

  /// No description provided for @recordLost.
  ///
  /// In es, this message translates to:
  /// **'Perdido'**
  String get recordLost;

  /// No description provided for @recordDraw.
  ///
  /// In es, this message translates to:
  /// **'Empate'**
  String get recordDraw;

  /// No description provided for @recordAsGhost.
  ///
  /// In es, this message translates to:
  /// **'como comodín (no puntúa)'**
  String get recordAsGhost;

  /// No description provided for @recordWarnings.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 advertencia} other{{count} advertencias}}'**
  String recordWarnings(num count);

  /// No description provided for @recordOneHand.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 de una mano} other{{count} de una mano}}'**
  String recordOneHand(num count);

  /// No description provided for @recordDisqualified.
  ///
  /// In es, this message translates to:
  /// **'Descalificado'**
  String get recordDisqualified;

  /// No description provided for @recordNoIncidents.
  ///
  /// In es, this message translates to:
  /// **'Sin advertencias en este evento.'**
  String get recordNoIncidents;

  /// No description provided for @recordNoIncidentsLeague.
  ///
  /// In es, this message translates to:
  /// **'Sin advertencias en la liga.'**
  String get recordNoIncidentsLeague;

  /// No description provided for @recordWarningsLeague.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin advertencias en la liga} =1{1 advertencia en la liga} other{{count} advertencias en la liga}}'**
  String recordWarningsLeague(int count);

  /// No description provided for @recordIncidentsHint.
  ///
  /// In es, this message translates to:
  /// **'Toca para ver en qué combate, el minuto y el motivo.'**
  String get recordIncidentsHint;

  /// No description provided for @recordPhase.
  ///
  /// In es, this message translates to:
  /// **'Fase {number} · {name}'**
  String recordPhase(int number, String name);

  /// No description provided for @incidentWarning.
  ///
  /// In es, this message translates to:
  /// **'Advertencia'**
  String get incidentWarning;

  /// No description provided for @incidentOneHand.
  ///
  /// In es, this message translates to:
  /// **'Advertencia de una mano'**
  String get incidentOneHand;

  /// No description provided for @incidentOvertimePoint.
  ///
  /// In es, this message translates to:
  /// **'Punto fuera de tiempo'**
  String get incidentOvertimePoint;

  /// No description provided for @incidentBy.
  ///
  /// In es, this message translates to:
  /// **'puesta por {who}'**
  String incidentBy(String who);

  /// No description provided for @incidentGavePoint.
  ///
  /// In es, this message translates to:
  /// **'+1 al rival'**
  String get incidentGavePoint;

  /// No description provided for @leagueDisqualifications.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 descalificación} other{{count} descalificaciones}}'**
  String leagueDisqualifications(int count);

  /// No description provided for @recordRivalDisqualified.
  ///
  /// In es, this message translates to:
  /// **'Rival descalificado'**
  String get recordRivalDisqualified;

  /// No description provided for @podiumPreset.
  ///
  /// In es, this message translates to:
  /// **'{gold, plural, =1{1 oro} other{{gold} oros}} · {silver, plural, =1{1 plata} other{{silver} platas}} · {bronze, plural, =1{1 bronce} other{{bronze} bronces}}'**
  String podiumPreset(int gold, int silver, int bronze);

  /// No description provided for @podiumOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get podiumOther;

  /// No description provided for @podiumAsGeneral.
  ///
  /// In es, this message translates to:
  /// **'Como el general ({podium})'**
  String podiumAsGeneral(String podium);

  /// No description provided for @podiumOwn.
  ///
  /// In es, this message translates to:
  /// **'Propio'**
  String get podiumOwn;

  /// No description provided for @podiumLess.
  ///
  /// In es, this message translates to:
  /// **'Uno menos: {metal}'**
  String podiumLess(String metal);

  /// No description provided for @podiumMore.
  ///
  /// In es, this message translates to:
  /// **'Uno más: {metal}'**
  String podiumMore(String metal);

  /// No description provided for @leagueCategoryPodiumsHint.
  ///
  /// In es, this message translates to:
  /// **'Casi todas usan el general; elige \"Propio\" solo en las que den otras medallas.'**
  String get leagueCategoryPodiumsHint;

  /// No description provided for @warningReasonsSportHint.
  ///
  /// In es, this message translates to:
  /// **'Los del deporte. El encargado los elige con un toque; para otro, escribe el suyo. Cambia la lista para este evento.'**
  String get warningReasonsSportHint;

  /// No description provided for @warningReasonsHint.
  ///
  /// In es, this message translates to:
  /// **'Los de este evento. El encargado los elige con un toque; para otro, escribe el suyo.'**
  String get warningReasonsHint;

  /// No description provided for @warningReasonsAdd.
  ///
  /// In es, this message translates to:
  /// **'Nuevo motivo'**
  String get warningReasonsAdd;

  /// No description provided for @warningReasonsAddButton.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get warningReasonsAddButton;

  /// No description provided for @warningReasonsFull.
  ///
  /// In es, this message translates to:
  /// **'Máximo {count} motivos'**
  String warningReasonsFull(int count);

  /// No description provided for @warningReasonsRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar «{reason}»'**
  String warningReasonsRemove(String reason);

  /// No description provided for @warningReasonsUseSport.
  ///
  /// In es, this message translates to:
  /// **'Volver a los del deporte'**
  String get warningReasonsUseSport;

  /// No description provided for @reasonPick.
  ///
  /// In es, this message translates to:
  /// **'Elige el motivo. Queda en el historial del combate.'**
  String get reasonPick;

  /// No description provided for @reasonOther.
  ///
  /// In es, this message translates to:
  /// **'Otro motivo'**
  String get reasonOther;

  /// No description provided for @invitationInvite.
  ///
  /// In es, this message translates to:
  /// **'Invitar'**
  String get invitationInvite;

  /// No description provided for @invitationHint.
  ///
  /// In es, this message translates to:
  /// **'Le llega un email con un enlace. Entra, o crea su cuenta, con ese mismo email y acepta. El enlace caduca en 14 días.'**
  String get invitationHint;

  /// No description provided for @invitationEmail.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get invitationEmail;

  /// No description provided for @invitationEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un email válido'**
  String get invitationEmailInvalid;

  /// No description provided for @invitationSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar invitación'**
  String get invitationSend;

  /// No description provided for @invitationSent.
  ///
  /// In es, this message translates to:
  /// **'Invitación enviada a {email}'**
  String invitationSent(String email);

  /// No description provided for @invitationPending.
  ///
  /// In es, this message translates to:
  /// **'pendiente'**
  String get invitationPending;

  /// No description provided for @invitationExpired.
  ///
  /// In es, this message translates to:
  /// **'caducada: invita de nuevo'**
  String get invitationExpired;

  /// No description provided for @invitationCancel.
  ///
  /// In es, this message translates to:
  /// **'Anular invitación'**
  String get invitationCancel;

  /// No description provided for @invitationCancelled.
  ///
  /// In es, this message translates to:
  /// **'Invitación anulada'**
  String get invitationCancelled;

  /// No description provided for @staffRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get staffRemove;

  /// No description provided for @staffRemoveAs.
  ///
  /// In es, this message translates to:
  /// **'Quitar como {role}'**
  String staffRemoveAs(String role);

  /// No description provided for @staffRemoveTooltip.
  ///
  /// In es, this message translates to:
  /// **'Quitar a {name}'**
  String staffRemoveTooltip(String name);

  /// No description provided for @staffRemoveConfirm.
  ///
  /// In es, this message translates to:
  /// **'{name} deja de ser {role} en este evento. Puedes invitarle de nuevo.'**
  String staffRemoveConfirm(String name, String role);

  /// No description provided for @staffRemoved.
  ///
  /// In es, this message translates to:
  /// **'Quitado del evento'**
  String get staffRemoved;

  /// No description provided for @staffErrorAlready.
  ///
  /// In es, this message translates to:
  /// **'Ya tiene ese papel en el evento.'**
  String get staffErrorAlready;

  /// No description provided for @staffErrorTooSoon.
  ///
  /// In es, this message translates to:
  /// **'Espera un minuto antes de reenviarla.'**
  String get staffErrorTooSoon;

  /// No description provided for @staffErrorTooMany.
  ///
  /// In es, this message translates to:
  /// **'Demasiadas invitaciones pendientes: anula alguna.'**
  String get staffErrorTooMany;

  /// No description provided for @reportErrorTooMany.
  ///
  /// In es, this message translates to:
  /// **'Has enviado demasiados avisos hoy. Vuelve a intentarlo mañana.'**
  String get reportErrorTooMany;

  /// No description provided for @staffErrorOnMat.
  ///
  /// In es, this message translates to:
  /// **'Quítale antes de su tapiz.'**
  String get staffErrorOnMat;

  /// No description provided for @invitationTitle.
  ///
  /// In es, this message translates to:
  /// **'Invitación'**
  String get invitationTitle;

  /// No description provided for @invitationFrom.
  ///
  /// In es, this message translates to:
  /// **'{organizer} te invita como {role} a:'**
  String invitationFrom(String organizer, String role);

  /// No description provided for @invitationAccept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get invitationAccept;

  /// No description provided for @invitationAccepted.
  ///
  /// In es, this message translates to:
  /// **'Ya estás en el evento'**
  String get invitationAccepted;

  /// No description provided for @invitationOtherEmail.
  ///
  /// In es, this message translates to:
  /// **'Esta invitación es para {email}. Entra con esa cuenta para aceptarla.'**
  String invitationOtherEmail(String email);

  /// No description provided for @invitationSwitchAccount.
  ///
  /// In es, this message translates to:
  /// **'Entrar con otra cuenta'**
  String get invitationSwitchAccount;

  /// No description provided for @invitationInvalid.
  ///
  /// In es, this message translates to:
  /// **'La invitación no existe, ya se usó o ha caducado. Pide al club que te invite de nuevo.'**
  String get invitationInvalid;

  /// No description provided for @invitationVerifyFirst.
  ///
  /// In es, this message translates to:
  /// **'Confirma antes tu email con el enlace que te enviamos al registrarte.'**
  String get invitationVerifyFirst;

  /// No description provided for @leagueGlobalStandings.
  ///
  /// In es, this message translates to:
  /// **'Clasificación global'**
  String get leagueGlobalStandings;

  /// No description provided for @leagueGlobalStandingsHint.
  ///
  /// In es, this message translates to:
  /// **'Todas las categorías juntas en Puntuaciones y en Liga. Apagada, solo se ve una categoría cada vez.'**
  String get leagueGlobalStandingsHint;

  /// No description provided for @settingsMatHasGroups.
  ///
  /// In es, this message translates to:
  /// **'Ese tapiz ya tiene grupos y guarda dónde se jugaron: no se puede quitar. Si ha terminado, usa «Inhabilitar tapiz» en la pestaña de tapices.'**
  String get settingsMatHasGroups;

  /// No description provided for @phaseInProgress.
  ///
  /// In es, this message translates to:
  /// **'Fase en curso'**
  String get phaseInProgress;

  /// No description provided for @phaseFinished.
  ///
  /// In es, this message translates to:
  /// **'Fase finalizada: solo lectura'**
  String get phaseFinished;

  /// No description provided for @phaseStart.
  ///
  /// In es, this message translates to:
  /// **'Comenzar fase'**
  String get phaseStart;

  /// No description provided for @phaseFinish.
  ///
  /// In es, this message translates to:
  /// **'Finalizar fase'**
  String get phaseFinish;

  /// No description provided for @phaseReopen.
  ///
  /// In es, this message translates to:
  /// **'Reabrir fase'**
  String get phaseReopen;

  /// No description provided for @phaseFinishTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Finalizar la fase?'**
  String get phaseFinishTitle;

  /// No description provided for @phaseFinishBody.
  ///
  /// In es, this message translates to:
  /// **'Nadie podrá crear grupos, puntuar ni mover combates. Podrás reabrirla con un motivo.'**
  String get phaseFinishBody;

  /// No description provided for @phaseFinishPending.
  ///
  /// In es, this message translates to:
  /// **'Quedan {count} combates sin jugar y así quedarán en el historial. Nadie podrá crear grupos, puntuar ni mover combates. Podrás reabrirla con un motivo.'**
  String phaseFinishPending(int count);

  /// No description provided for @phaseReopenTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué reabres la fase?'**
  String get phaseReopenTitle;

  /// No description provided for @phaseNotStartedError.
  ///
  /// In es, this message translates to:
  /// **'Aún no ha comenzado: el club tiene que pulsar «Comenzar».'**
  String get phaseNotStartedError;

  /// No description provided for @phaseFinishedError.
  ///
  /// In es, this message translates to:
  /// **'Ya está finalizado: el club tiene que pulsar «Reabrir» para cambiar algo.'**
  String get phaseFinishedError;

  /// No description provided for @eventDeletedError.
  ///
  /// In es, this message translates to:
  /// **'Brackety ha borrado este evento: ya no se puede cambiar nada en él.'**
  String get eventDeletedError;

  /// No description provided for @eventBlockedError.
  ///
  /// In es, this message translates to:
  /// **'Brackety ha bloqueado este evento mientras lo revisa: solo se puede consultar.'**
  String get eventBlockedError;

  /// No description provided for @competitionInProgress.
  ///
  /// In es, this message translates to:
  /// **'Evento en curso'**
  String get competitionInProgress;

  /// No description provided for @competitionFinished.
  ///
  /// In es, this message translates to:
  /// **'Evento finalizado: solo lectura'**
  String get competitionFinished;

  /// No description provided for @competitionStart.
  ///
  /// In es, this message translates to:
  /// **'Comenzar evento'**
  String get competitionStart;

  /// No description provided for @competitionFinish.
  ///
  /// In es, this message translates to:
  /// **'Finalizar evento'**
  String get competitionFinish;

  /// No description provided for @competitionReopen.
  ///
  /// In es, this message translates to:
  /// **'Reabrir evento'**
  String get competitionReopen;

  /// No description provided for @competitionFinishTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Finalizar el evento?'**
  String get competitionFinishTitle;

  /// No description provided for @competitionFinishBody.
  ///
  /// In es, this message translates to:
  /// **'Nadie podrá crear grupos, puntuar ni mover combates. Podrás reabrirlo con un motivo.'**
  String get competitionFinishBody;

  /// No description provided for @competitionFinishPending.
  ///
  /// In es, this message translates to:
  /// **'Quedan {count} combates sin jugar y así quedarán en el historial. Nadie podrá crear grupos, puntuar ni mover combates. Podrás reabrirlo con un motivo.'**
  String competitionFinishPending(int count);

  /// No description provided for @competitionReopenTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué reabres el evento?'**
  String get competitionReopenTitle;

  /// No description provided for @eventKindLeague.
  ///
  /// In es, this message translates to:
  /// **'Liga'**
  String get eventKindLeague;

  /// No description provided for @eventKindCompetition.
  ///
  /// In es, this message translates to:
  /// **'Competición'**
  String get eventKindCompetition;

  /// No description provided for @errorCompetitionHasNoPhases.
  ///
  /// In es, this message translates to:
  /// **'Una competición es un solo evento: no tiene fase siguiente.'**
  String get errorCompetitionHasNoPhases;

  /// No description provided for @phaseMatchInProgressError.
  ///
  /// In es, this message translates to:
  /// **'Hay un combate en curso o pendiente de revisión: termínalo antes.'**
  String get phaseMatchInProgressError;

  /// No description provided for @legalGateError.
  ///
  /// In es, this message translates to:
  /// **'El servidor no tiene contacto de privacidad, así que no se puede empezar ni crear una fase. Avisa a quien lo administra (PRIVACY_CONTACT_EMAIL).'**
  String get legalGateError;

  /// No description provided for @permissionsTooltip.
  ///
  /// In es, this message translates to:
  /// **'Permisos de {name}'**
  String permissionsTooltip(String name);

  /// No description provided for @permissionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Qué puede hacer {name}'**
  String permissionsTitle(String name);

  /// No description provided for @permissionsHint.
  ///
  /// In es, this message translates to:
  /// **'El club siempre puede hacerlo todo. Reabrir el evento y gestionar el personal son solo del club.'**
  String get permissionsHint;

  /// No description provided for @permissionsSaved.
  ///
  /// In es, this message translates to:
  /// **'Permisos guardados'**
  String get permissionsSaved;

  /// No description provided for @permissionGroups.
  ///
  /// In es, this message translates to:
  /// **'Crear y deshacer grupos'**
  String get permissionGroups;

  /// No description provided for @permissionTeams.
  ///
  /// In es, this message translates to:
  /// **'Formar equipos'**
  String get permissionTeams;

  /// No description provided for @permissionMeasures.
  ///
  /// In es, this message translates to:
  /// **'Registrar pesos y estaturas'**
  String get permissionMeasures;

  /// No description provided for @permissionOwnMat.
  ///
  /// In es, this message translates to:
  /// **'Llevar su tapiz'**
  String get permissionOwnMat;

  /// No description provided for @permissionPhase.
  ///
  /// In es, this message translates to:
  /// **'Comenzar y finalizar el evento'**
  String get permissionPhase;

  /// No description provided for @permissionControl.
  ///
  /// In es, this message translates to:
  /// **'Panel de control: mover grupos y enfrentamientos, reordenar, saltar el descanso, inhabilitar tapices'**
  String get permissionControl;

  /// No description provided for @permissionReviews.
  ///
  /// In es, this message translates to:
  /// **'Resolver enfrentamientos en revisión e importar las acciones de un dispositivo (CSV)'**
  String get permissionReviews;

  /// No description provided for @permissionParticipants.
  ///
  /// In es, this message translates to:
  /// **'Dar de alta y editar alumnos'**
  String get permissionParticipants;

  /// No description provided for @eventStaffPanel.
  ///
  /// In es, this message translates to:
  /// **'Panel del evento'**
  String get eventStaffPanel;

  /// No description provided for @staffPanelNothing.
  ///
  /// In es, this message translates to:
  /// **'Con tus permisos no hay nada que ver en este panel.'**
  String get staffPanelNothing;

  /// No description provided for @permissionView.
  ///
  /// In es, this message translates to:
  /// **'Ver grupos, tapices y enfrentamientos (solo lectura)'**
  String get permissionView;

  /// No description provided for @permissionsReadOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo puedes mirar: el club no te ha dado permiso para cambiar nada aquí.'**
  String get permissionsReadOnly;

  /// No description provided for @qrAccessCreateHelper.
  ///
  /// In es, this message translates to:
  /// **'Ayudante por QR'**
  String get qrAccessCreateHelper;

  /// No description provided for @qrAccessCreateMatManager.
  ///
  /// In es, this message translates to:
  /// **'Encargado del tapiz {mat} por QR'**
  String qrAccessCreateMatManager(int mat);

  /// No description provided for @qrAccessHint.
  ///
  /// In es, this message translates to:
  /// **'Para quien ayuda sin cuenta en Brackety: escribe su nombre y que escanee el QR con su móvil. Entra sin registrarse, solo en este evento y mientras dure.'**
  String get qrAccessHint;

  /// No description provided for @qrAccessPermissions.
  ///
  /// In es, this message translates to:
  /// **'Qué puede hacer: elígelo ahora o cámbialo luego en «Personal».'**
  String get qrAccessPermissions;

  /// No description provided for @qrAccessName.
  ///
  /// In es, this message translates to:
  /// **'Nombre y apellidos'**
  String get qrAccessName;

  /// No description provided for @qrAccessCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear QR'**
  String get qrAccessCreate;

  /// No description provided for @qrAccessPhaseFinished.
  ///
  /// In es, this message translates to:
  /// **'El evento ha terminado: ya no hay accesos por QR.'**
  String get qrAccessPhaseFinished;

  /// No description provided for @qrAccessTooMany.
  ///
  /// In es, this message translates to:
  /// **'Este evento ya tiene demasiados accesos por QR.'**
  String get qrAccessTooMany;

  /// No description provided for @qrAccessCodeLabel.
  ///
  /// In es, this message translates to:
  /// **'QR de acceso de {name}'**
  String qrAccessCodeLabel(String name);

  /// No description provided for @qrAccessScan.
  ///
  /// In es, this message translates to:
  /// **'Que lo escanee con la cámara de su móvil. Sirve una sola vez.'**
  String get qrAccessScan;

  /// No description provided for @qrAccessWaiting.
  ///
  /// In es, this message translates to:
  /// **'Esperando a que entre…'**
  String get qrAccessWaiting;

  /// No description provided for @qrAccessSignedIn.
  ///
  /// In es, this message translates to:
  /// **'{name} ha entrado.'**
  String qrAccessSignedIn(String name);

  /// No description provided for @qrAccessTitle.
  ///
  /// In es, this message translates to:
  /// **'Acceso por QR'**
  String get qrAccessTitle;

  /// No description provided for @qrAccessSectionHint.
  ///
  /// In es, this message translates to:
  /// **'Ayudantes y encargados sin cuenta. Cada QR sirve una vez; si se le cierra la sesión, vuelve a entrar con su usuario y contraseña. Al terminar la fase dejan de funcionar; la fase que crees antes de terminarla se los queda.'**
  String get qrAccessSectionHint;

  /// No description provided for @qrAccessSectionHintCompetition.
  ///
  /// In es, this message translates to:
  /// **'Ayudantes y encargados sin cuenta. Cada QR sirve una vez; si se le cierra la sesión, vuelve a entrar con su usuario y contraseña. Al terminar el evento dejan de funcionar.'**
  String get qrAccessSectionHintCompetition;

  /// No description provided for @qrAccessSignInLabel.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get qrAccessSignInLabel;

  /// No description provided for @qrAccessPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get qrAccessPasswordLabel;

  /// No description provided for @qrAccessCredentialsHint.
  ///
  /// In es, this message translates to:
  /// **'Si se le cierra la sesión, que entre con estos datos en «Iniciar sesión». Apúntalos: la contraseña solo se ve ahora.'**
  String get qrAccessCredentialsHint;

  /// No description provided for @qrAccessMatsWithoutMatManager.
  ///
  /// In es, this message translates to:
  /// **'Tapices sin encargado: {mats}. Usa el QR junto a cada tapiz.'**
  String qrAccessMatsWithoutMatManager(String mats);

  /// No description provided for @qrAccessNoGrouper.
  ///
  /// In es, this message translates to:
  /// **'Nadie más que el club puede crear grupos.'**
  String get qrAccessNoGrouper;

  /// No description provided for @qrAccessMatManagerOf.
  ///
  /// In es, this message translates to:
  /// **'Encargado del tapiz {mat}'**
  String qrAccessMatManagerOf(int mat);

  /// No description provided for @qrAccessMatManager.
  ///
  /// In es, this message translates to:
  /// **'Encargado'**
  String get qrAccessMatManager;

  /// No description provided for @qrAccessHelper.
  ///
  /// In es, this message translates to:
  /// **'Ayudante'**
  String get qrAccessHelper;

  /// No description provided for @qrAccessEnded.
  ///
  /// In es, this message translates to:
  /// **'sin acceso'**
  String get qrAccessEnded;

  /// No description provided for @qrAccessSignedInAt.
  ///
  /// In es, this message translates to:
  /// **'entró a las {time}'**
  String qrAccessSignedInAt(String time);

  /// No description provided for @qrAccessNotYet.
  ///
  /// In es, this message translates to:
  /// **'aún no ha entrado'**
  String get qrAccessNotYet;

  /// No description provided for @qrAccessRenew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo QR (cierra su sesión)'**
  String get qrAccessRenew;

  /// No description provided for @qrAccessEnd.
  ///
  /// In es, this message translates to:
  /// **'Quitar acceso'**
  String get qrAccessEnd;

  /// No description provided for @qrAccessEndConfirm.
  ///
  /// In es, this message translates to:
  /// **'{name} dejará de poder entrar y se cerrará su sesión.'**
  String qrAccessEndConfirm(String name);

  /// No description provided for @qrAccessSignInTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrar con el QR del club'**
  String get qrAccessSignInTitle;

  /// No description provided for @qrAccessInvalid.
  ///
  /// In es, this message translates to:
  /// **'Este QR ya no sirve: pide al club uno nuevo.'**
  String get qrAccessInvalid;

  /// No description provided for @qrAccessGoToLogin.
  ///
  /// In es, this message translates to:
  /// **'Ir a iniciar sesión'**
  String get qrAccessGoToLogin;

  /// No description provided for @qrAccessEnter.
  ///
  /// In es, this message translates to:
  /// **'Entrar con el QR'**
  String get qrAccessEnter;

  /// No description provided for @exportCustom.
  ///
  /// In es, this message translates to:
  /// **'Exportar a medida'**
  String get exportCustom;

  /// No description provided for @exportAuditTitle.
  ///
  /// In es, this message translates to:
  /// **'Descargas con datos personales'**
  String get exportAuditTitle;

  /// No description provided for @exportAuditHint.
  ///
  /// In es, this message translates to:
  /// **'Quién descargó datos personales, cuándo y cuáles. Los archivos no se guardan.'**
  String get exportAuditHint;

  /// No description provided for @exportAuditEmpty.
  ///
  /// In es, this message translates to:
  /// **'Nadie ha descargado datos personales.'**
  String get exportAuditEmpty;

  /// No description provided for @exportForPublishing.
  ///
  /// In es, this message translates to:
  /// **'Para publicar'**
  String get exportForPublishing;

  /// No description provided for @exportForPublishingHelp.
  ///
  /// In es, this message translates to:
  /// **'Nombre e inicial del apellido, sin datos personales. Para la web o las redes del club.'**
  String get exportForPublishingHelp;

  /// No description provided for @exportStepData.
  ///
  /// In es, this message translates to:
  /// **'Qué datos'**
  String get exportStepData;

  /// No description provided for @exportStepColumns.
  ///
  /// In es, this message translates to:
  /// **'Columnas'**
  String get exportStepColumns;

  /// No description provided for @exportStepRows.
  ///
  /// In es, this message translates to:
  /// **'Filas'**
  String get exportStepRows;

  /// No description provided for @exportStepFile.
  ///
  /// In es, this message translates to:
  /// **'Archivo'**
  String get exportStepFile;

  /// No description provided for @exportStepPreview.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get exportStepPreview;

  /// No description provided for @exportStepOf.
  ///
  /// In es, this message translates to:
  /// **'Paso {step} de {total}'**
  String exportStepOf(int step, int total);

  /// No description provided for @exportNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get exportNext;

  /// No description provided for @exportBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get exportBack;

  /// No description provided for @exportSheetHelp.
  ///
  /// In es, this message translates to:
  /// **'Cada uno trae sus columnas. Al cambiarlo se empieza de nuevo.'**
  String get exportSheetHelp;

  /// No description provided for @exportColumnsHelp.
  ///
  /// In es, this message translates to:
  /// **'Arrastra para cambiar el orden. Toca el título para cambiarlo.'**
  String get exportColumnsHelp;

  /// No description provided for @exportAddColumn.
  ///
  /// In es, this message translates to:
  /// **'Añadir columna'**
  String get exportAddColumn;

  /// No description provided for @exportNoColumns.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos una columna.'**
  String get exportNoColumns;

  /// No description provided for @exportPersonal.
  ///
  /// In es, this message translates to:
  /// **'Dato personal'**
  String get exportPersonal;

  /// No description provided for @exportMinors.
  ///
  /// In es, this message translates to:
  /// **'Dato de menores'**
  String get exportMinors;

  /// No description provided for @exportMoveUp.
  ///
  /// In es, this message translates to:
  /// **'Subir {column}'**
  String exportMoveUp(String column);

  /// No description provided for @exportMoveDown.
  ///
  /// In es, this message translates to:
  /// **'Bajar {column}'**
  String exportMoveDown(String column);

  /// No description provided for @exportRename.
  ///
  /// In es, this message translates to:
  /// **'Cambiar el título de {column}'**
  String exportRename(String column);

  /// No description provided for @exportRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar {column}'**
  String exportRemove(String column);

  /// No description provided for @exportRenameTitle.
  ///
  /// In es, this message translates to:
  /// **'Título de la columna'**
  String get exportRenameTitle;

  /// No description provided for @exportRenameHelp.
  ///
  /// In es, this message translates to:
  /// **'Vacío, vuelve a «{original}».'**
  String exportRenameHelp(String original);

  /// No description provided for @exportFilters.
  ///
  /// In es, this message translates to:
  /// **'Filtrar filas'**
  String get exportFilters;

  /// No description provided for @exportFiltersHelp.
  ///
  /// In es, this message translates to:
  /// **'Solo las filas que cumplan todos los filtros.'**
  String get exportFiltersHelp;

  /// No description provided for @exportAddFilter.
  ///
  /// In es, this message translates to:
  /// **'Añadir filtro'**
  String get exportAddFilter;

  /// No description provided for @exportFilterValues.
  ///
  /// In es, this message translates to:
  /// **'Es alguno de (separados por comas)'**
  String get exportFilterValues;

  /// No description provided for @exportFilterMin.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get exportFilterMin;

  /// No description provided for @exportFilterMax.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get exportFilterMax;

  /// No description provided for @exportRemoveFilter.
  ///
  /// In es, this message translates to:
  /// **'Quitar el filtro de {column}'**
  String exportRemoveFilter(String column);

  /// No description provided for @exportSort.
  ///
  /// In es, this message translates to:
  /// **'Ordenar filas'**
  String get exportSort;

  /// No description provided for @exportSortHelp.
  ///
  /// In es, this message translates to:
  /// **'Sin orden, salen como en la hoja. El primero manda; los demás deshacen empates.'**
  String get exportSortHelp;

  /// No description provided for @exportAddSort.
  ///
  /// In es, this message translates to:
  /// **'Añadir orden'**
  String get exportAddSort;

  /// No description provided for @exportAscending.
  ///
  /// In es, this message translates to:
  /// **'De menor a mayor'**
  String get exportAscending;

  /// No description provided for @exportDescending.
  ///
  /// In es, this message translates to:
  /// **'De mayor a menor'**
  String get exportDescending;

  /// No description provided for @exportRaiseSort.
  ///
  /// In es, this message translates to:
  /// **'Dar más prioridad a {column}'**
  String exportRaiseSort(String column);

  /// No description provided for @exportRemoveSort.
  ///
  /// In es, this message translates to:
  /// **'Quitar el orden por {column}'**
  String exportRemoveSort(String column);

  /// No description provided for @exportSplit.
  ///
  /// In es, this message translates to:
  /// **'Separar por'**
  String get exportSplit;

  /// No description provided for @exportNoSplit.
  ///
  /// In es, this message translates to:
  /// **'No separar'**
  String get exportNoSplit;

  /// No description provided for @exportSplitCsv.
  ///
  /// In es, this message translates to:
  /// **'Un CSV por valor, en un .zip.'**
  String get exportSplitCsv;

  /// No description provided for @exportSplitExcel.
  ///
  /// In es, this message translates to:
  /// **'Una hoja del libro por valor.'**
  String get exportSplitExcel;

  /// No description provided for @exportSplitPdf.
  ///
  /// In es, this message translates to:
  /// **'Una página por valor.'**
  String get exportSplitPdf;

  /// No description provided for @exportFormat.
  ///
  /// In es, this message translates to:
  /// **'Formato'**
  String get exportFormat;

  /// No description provided for @exportHeaders.
  ///
  /// In es, this message translates to:
  /// **'Idioma de las cabeceras'**
  String get exportHeaders;

  /// No description provided for @exportSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get exportSpanish;

  /// No description provided for @exportEnglish.
  ///
  /// In es, this message translates to:
  /// **'Inglés'**
  String get exportEnglish;

  /// No description provided for @exportPdfTitle.
  ///
  /// In es, this message translates to:
  /// **'Título del PDF'**
  String get exportPdfTitle;

  /// No description provided for @exportPdfTitleHelp.
  ///
  /// In es, this message translates to:
  /// **'Vacío, el nombre de los datos.'**
  String get exportPdfTitleHelp;

  /// No description provided for @exportOrientation.
  ///
  /// In es, this message translates to:
  /// **'Orientación'**
  String get exportOrientation;

  /// No description provided for @exportAutomatic.
  ///
  /// In es, this message translates to:
  /// **'Automática'**
  String get exportAutomatic;

  /// No description provided for @exportPortrait.
  ///
  /// In es, this message translates to:
  /// **'Vertical'**
  String get exportPortrait;

  /// No description provided for @exportLandscape.
  ///
  /// In es, this message translates to:
  /// **'Horizontal'**
  String get exportLandscape;

  /// No description provided for @exportPreviewEmpty.
  ///
  /// In es, this message translates to:
  /// **'Ninguna fila cumple los filtros.'**
  String get exportPreviewEmpty;

  /// No description provided for @exportPreviewError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido preparar la vista previa. Revisa los filtros.'**
  String get exportPreviewError;

  /// No description provided for @exportDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get exportDownload;

  /// No description provided for @exportReset.
  ///
  /// In es, this message translates to:
  /// **'Restablecer'**
  String get exportReset;

  /// No description provided for @exportRowsTotal.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 fila} other{{count} filas}}'**
  String exportRowsTotal(int count);

  /// No description provided for @exportMoreRows.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{y 1 fila más} other{y {count} filas más}}'**
  String exportMoreRows(int count);

  /// No description provided for @exportPersonalTitle.
  ///
  /// In es, this message translates to:
  /// **'Lleva datos personales'**
  String get exportPersonalTitle;

  /// No description provided for @exportPersonalBody.
  ///
  /// In es, this message translates to:
  /// **'Incluye {columns}. Guárdala solo donde haga falta y bórrala cuando ya no la necesites.'**
  String exportPersonalBody(String columns);

  /// No description provided for @exportChooseColumn.
  ///
  /// In es, this message translates to:
  /// **'Elige una columna'**
  String get exportChooseColumn;

  /// No description provided for @legalVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión {version}'**
  String legalVersion(String version);

  /// No description provided for @legalVersionOn.
  ///
  /// In es, this message translates to:
  /// **'Versión del {date}'**
  String legalVersionOn(String date);

  /// No description provided for @legalContents.
  ///
  /// In es, this message translates to:
  /// **'En esta página'**
  String get legalContents;

  /// No description provided for @legalBackToContents.
  ///
  /// In es, this message translates to:
  /// **'Volver al índice'**
  String get legalBackToContents;

  /// No description provided for @legalOtherTexts.
  ///
  /// In es, this message translates to:
  /// **'Otros textos'**
  String get legalOtherTexts;

  /// No description provided for @legalUpdateTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Ha cambiado un texto legal} other{Han cambiado {count} textos legales}}'**
  String legalUpdateTitle(int count);

  /// No description provided for @legalUpdateBody.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Para seguir usando Brackety, léelo y acéptalo.} other{Para seguir usando Brackety, léelos y acéptalos.}}'**
  String legalUpdateBody(int count);

  /// No description provided for @legalUpdateRead.
  ///
  /// In es, this message translates to:
  /// **'Leer'**
  String get legalUpdateRead;

  /// No description provided for @legalUpdateWasRead.
  ///
  /// In es, this message translates to:
  /// **'Leído'**
  String get legalUpdateWasRead;

  /// No description provided for @legalUpdateAcceptDocuments.
  ///
  /// In es, this message translates to:
  /// **'He leído y acepto {documents}.'**
  String legalUpdateAcceptDocuments(String documents);

  /// No description provided for @legalListAnd.
  ///
  /// In es, this message translates to:
  /// **'{first} y {last}'**
  String legalListAnd(String first, String last);

  /// No description provided for @legalAcceptPrivacy.
  ///
  /// In es, this message translates to:
  /// **'la política de privacidad'**
  String get legalAcceptPrivacy;

  /// No description provided for @legalAcceptTerms.
  ///
  /// In es, this message translates to:
  /// **'los términos de uso'**
  String get legalAcceptTerms;

  /// No description provided for @legalAcceptCookies.
  ///
  /// In es, this message translates to:
  /// **'la política de cookies'**
  String get legalAcceptCookies;

  /// No description provided for @legalAcceptNotice.
  ///
  /// In es, this message translates to:
  /// **'el aviso legal'**
  String get legalAcceptNotice;

  /// No description provided for @legalUpdateSubmit.
  ///
  /// In es, this message translates to:
  /// **'Aceptar y seguir'**
  String get legalUpdateSubmit;

  /// No description provided for @legalUpdateDisagree.
  ///
  /// In es, this message translates to:
  /// **'¿No estás de acuerdo?'**
  String get legalUpdateDisagree;

  /// No description provided for @legalUpdateSignOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get legalUpdateSignOut;

  /// No description provided for @legalUpdateChangedAgain.
  ///
  /// In es, this message translates to:
  /// **'Los textos han vuelto a cambiar mientras los leías. Revisa la versión nueva y acéptala.'**
  String get legalUpdateChangedAgain;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con tu email o con el usuario que te dio el club.'**
  String get loginSubtitle;

  /// No description provided for @loginCreateAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear una cuenta'**
  String get loginCreateAccount;

  /// No description provided for @legalFooterLabel.
  ///
  /// In es, this message translates to:
  /// **'Textos legales'**
  String get legalFooterLabel;

  /// No description provided for @errorAlreadyGrouped.
  ///
  /// In es, this message translates to:
  /// **'Alguien ya está en un grupo o equipo: quítalo de ahí antes.'**
  String get errorAlreadyGrouped;

  /// No description provided for @errorCategoryAgesInverted.
  ///
  /// In es, this message translates to:
  /// **'La edad mínima de una categoría es mayor que la máxima.'**
  String get errorCategoryAgesInverted;

  /// No description provided for @errorCategoryAgesOverlap.
  ///
  /// In es, this message translates to:
  /// **'Dos categorías comparten edades: cada edad va a una sola.'**
  String get errorCategoryAgesOverlap;

  /// No description provided for @errorGroupNotOver.
  ///
  /// In es, this message translates to:
  /// **'El encargado desempata cuando el grupo ha acabado todos sus combates.'**
  String get errorGroupNotOver;

  /// No description provided for @errorLeagueCategoryNotOver.
  ///
  /// In es, this message translates to:
  /// **'La categoría aún combate en la última fase: sus premios se entregan al acabar.'**
  String get errorLeagueCategoryNotOver;

  /// No description provided for @errorNotInGroup.
  ///
  /// In es, this message translates to:
  /// **'Ese alumno no está en este grupo.'**
  String get errorNotInGroup;

  /// No description provided for @errorNotTheTie.
  ///
  /// In es, this message translates to:
  /// **'Ordena exactamente a los empatados al primer o segundo puesto.'**
  String get errorNotTheTie;

  /// No description provided for @errorTestsInUse.
  ///
  /// In es, this message translates to:
  /// **'Una categoría con grupos mantiene sus pruebas.'**
  String get errorTestsInUse;

  /// No description provided for @errorTestInUse.
  ///
  /// In es, this message translates to:
  /// **'No se puede quitar una prueba que usa alguna categoría.'**
  String get errorTestInUse;

  /// No description provided for @errorTestNameRepeated.
  ///
  /// In es, this message translates to:
  /// **'Dos pruebas tienen el mismo nombre.'**
  String get errorTestNameRepeated;

  /// No description provided for @errorUnknownTest.
  ///
  /// In es, this message translates to:
  /// **'Las pruebas de una categoría deben ser del evento, cada una una vez.'**
  String get errorUnknownTest;

  /// No description provided for @errorCategoryInUse.
  ///
  /// In es, this message translates to:
  /// **'Esa categoría ya tiene grupos o equipos: no se puede quitar.'**
  String get errorCategoryInUse;

  /// No description provided for @errorCategoryOnlyName.
  ///
  /// In es, this message translates to:
  /// **'Esa categoría ya tiene grupos o equipos: solo se puede cambiar su nombre.'**
  String get errorCategoryOnlyName;

  /// No description provided for @errorConsentRequired.
  ///
  /// In es, this message translates to:
  /// **'Acepta las condiciones actuales de la importación para seguir.'**
  String get errorConsentRequired;

  /// No description provided for @errorDateLocked.
  ///
  /// In es, this message translates to:
  /// **'Ya hay grupos o equipos: la fecha no puede cambiar, porque fija la edad y la categoría de cada uno.'**
  String get errorDateLocked;

  /// No description provided for @errorExportFilterNotANumber.
  ///
  /// In es, this message translates to:
  /// **'Un filtro de números tiene algo que no es un número.'**
  String get errorExportFilterNotANumber;

  /// No description provided for @errorExportRepeatedColumn.
  ///
  /// In es, this message translates to:
  /// **'Hay una columna repetida.'**
  String get errorExportRepeatedColumn;

  /// No description provided for @errorExportUnknownColumn.
  ///
  /// In es, this message translates to:
  /// **'Una columna ya no existe: vuelve a elegir las columnas.'**
  String get errorExportUnknownColumn;

  /// No description provided for @errorExportUnknownSheet.
  ///
  /// In es, this message translates to:
  /// **'Esa hoja ya no existe: elige otra.'**
  String get errorExportUnknownSheet;

  /// No description provided for @errorExportUnknownPreset.
  ///
  /// In es, this message translates to:
  /// **'Esa descarga no existe en este evento.'**
  String get errorExportUnknownPreset;

  /// No description provided for @errorExportPresetSheet.
  ///
  /// In es, this message translates to:
  /// **'Esa descarga es de otra hoja: restablécela.'**
  String get errorExportPresetSheet;

  /// No description provided for @errorGroupSize.
  ///
  /// In es, this message translates to:
  /// **'El grupo no tiene el tamaño de su categoría (comodines incluidos) o no tiene a nadie que no sea comodín.'**
  String get errorGroupSize;

  /// No description provided for @errorGroupSizeInverted.
  ///
  /// In es, this message translates to:
  /// **'El grupo más pequeño de una categoría es mayor que el más grande.'**
  String get errorGroupSizeInverted;

  /// No description provided for @errorGuardianConsentRequired.
  ///
  /// In es, this message translates to:
  /// **'Falta el consentimiento del tutor legal de un menor.'**
  String get errorGuardianConsentRequired;

  /// No description provided for @errorImportTooManyRows.
  ///
  /// In es, this message translates to:
  /// **'Como mucho 200 personas por importación: divide la lista.'**
  String get errorImportTooManyRows;

  /// No description provided for @errorInvitationOtherEmail.
  ///
  /// In es, this message translates to:
  /// **'Esta invitación es para otro email: entra con la cuenta que la recibió.'**
  String get errorInvitationOtherEmail;

  /// No description provided for @errorMatchNotInReview.
  ///
  /// In es, this message translates to:
  /// **'Ese combate ya no espera revisión: alguien la ha resuelto.'**
  String get errorMatchNotInReview;

  /// No description provided for @errorMatchStale.
  ///
  /// In es, this message translates to:
  /// **'El combate ha cambiado en otro dispositivo: revisa el marcador y vuelve a intentarlo.'**
  String get errorMatchStale;

  /// No description provided for @errorMatHasIndividual.
  ///
  /// In es, this message translates to:
  /// **'Este tapiz tiene antes combates individuales por jugar.'**
  String get errorMatHasIndividual;

  /// No description provided for @errorNoMatManagerOnMats.
  ///
  /// In es, this message translates to:
  /// **'Ningún tapiz tiene encargado todavía: asigna uno en Configuración.'**
  String get errorNoMatManagerOnMats;

  /// No description provided for @errorOrganizationDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Dos clubes tienen el mismo nombre.'**
  String get errorOrganizationDuplicate;

  /// No description provided for @errorOrganizationInUse.
  ///
  /// In es, this message translates to:
  /// **'Ese club tiene inscritos: no se puede quitar.'**
  String get errorOrganizationInUse;

  /// No description provided for @errorParticipantInGroup.
  ///
  /// In es, this message translates to:
  /// **'Está en un grupo o equipo: no se puede quitar.'**
  String get errorParticipantInGroup;

  /// No description provided for @errorParticipantLocked.
  ///
  /// In es, this message translates to:
  /// **'Ya está en un grupo o equipo: su fecha de nacimiento y su categoría no pueden cambiar.'**
  String get errorParticipantLocked;

  /// No description provided for @errorPhaseAlreadyStarted.
  ///
  /// In es, this message translates to:
  /// **'La fase ya ha comenzado.'**
  String get errorPhaseAlreadyStarted;

  /// No description provided for @errorPhaseNotFinished.
  ///
  /// In es, this message translates to:
  /// **'La fase aún no está finalizada.'**
  String get errorPhaseNotFinished;

  /// No description provided for @errorPodiumTwice.
  ///
  /// In es, this message translates to:
  /// **'Una categoría tiene dos podios.'**
  String get errorPodiumTwice;

  /// No description provided for @errorReenrolInvalid.
  ///
  /// In es, this message translates to:
  /// **'Alguien no está en otra fase de la liga o ya está inscrito.'**
  String get errorReenrolInvalid;

  /// No description provided for @errorMatManagerGone.
  ///
  /// In es, this message translates to:
  /// **'Ese encargado ya no está en el evento.'**
  String get errorMatManagerGone;

  /// No description provided for @errorMatManagerWithoutMat.
  ///
  /// In es, this message translates to:
  /// **'Ese encargado ya no tiene tapiz.'**
  String get errorMatManagerWithoutMat;

  /// No description provided for @errorRulebookNotPdf.
  ///
  /// In es, this message translates to:
  /// **'El reglamento tiene que ser un PDF.'**
  String get errorRulebookNotPdf;

  /// No description provided for @errorRulebookTooLarge.
  ///
  /// In es, this message translates to:
  /// **'El reglamento puede tener hasta 10 MB.'**
  String get errorRulebookTooLarge;

  /// No description provided for @errorTeamAlreadyGrouped.
  ///
  /// In es, this message translates to:
  /// **'Ese equipo ya está en un grupo.'**
  String get errorTeamAlreadyGrouped;

  /// No description provided for @errorTeamInGroup.
  ///
  /// In es, this message translates to:
  /// **'Ese equipo está en un grupo: no se puede deshacer.'**
  String get errorTeamInGroup;

  /// No description provided for @errorFighterResting.
  ///
  /// In es, this message translates to:
  /// **'Alguien de este combate aún está descansando.'**
  String get errorFighterResting;

  /// No description provided for @clockUntimed.
  ///
  /// In es, this message translates to:
  /// **'Sin tiempo'**
  String get clockUntimed;

  /// No description provided for @positionReset.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar posición'**
  String get positionReset;

  /// No description provided for @positionResetShort.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar'**
  String get positionResetShort;

  /// No description provided for @matManagerWins.
  ///
  /// In es, this message translates to:
  /// **'Gana por decisión'**
  String get matManagerWins;

  /// No description provided for @matManagerWinsFor.
  ///
  /// In es, this message translates to:
  /// **'{corner} gana por decisión del encargado'**
  String matManagerWinsFor(String corner);

  /// No description provided for @chooseActionTitle.
  ///
  /// In es, this message translates to:
  /// **'+{points} para {corner}: ¿qué ha hecho?'**
  String chooseActionTitle(int points, String corner);

  /// No description provided for @lockOnce.
  ///
  /// In es, this message translates to:
  /// **'Solo una vez por combate'**
  String get lockOnce;

  /// No description provided for @lockUntil.
  ///
  /// In es, this message translates to:
  /// **'Hasta {actions} o reiniciar'**
  String lockUntil(String actions);

  /// No description provided for @lockRequires.
  ///
  /// In es, this message translates to:
  /// **'Antes: {actions}'**
  String lockRequires(String actions);

  /// No description provided for @lockedAction.
  ///
  /// In es, this message translates to:
  /// **'{action} bloqueado: {why}'**
  String lockedAction(String action, String why);

  /// No description provided for @testsTitle.
  ///
  /// In es, this message translates to:
  /// **'Pruebas'**
  String get testsTitle;

  /// No description provided for @testsHint.
  ///
  /// In es, this message translates to:
  /// **'Cada prueba tiene su tiempo, su límite y sus acciones. Cada categoría elige cuáles juega y en qué orden; sin pruebas, juega con las reglas del evento.'**
  String get testsHint;

  /// No description provided for @eventModeOne.
  ///
  /// In es, this message translates to:
  /// **'Un solo deporte'**
  String get eventModeOne;

  /// No description provided for @eventModeOneHint.
  ///
  /// In es, this message translates to:
  /// **'El mismo deporte para todo el evento.'**
  String get eventModeOneHint;

  /// No description provided for @eventModeSeveral.
  ///
  /// In es, this message translates to:
  /// **'Varias pruebas'**
  String get eventModeSeveral;

  /// No description provided for @eventModeSeveralHint.
  ///
  /// In es, this message translates to:
  /// **'Varios deportes dentro del mismo evento.'**
  String get eventModeSeveralHint;

  /// No description provided for @testsCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Pruebas del evento'**
  String get testsCardTitle;

  /// No description provided for @testsAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir prueba'**
  String get testsAdd;

  /// No description provided for @testNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva prueba'**
  String get testNewTitle;

  /// No description provided for @testEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar prueba'**
  String get testEditTitle;

  /// No description provided for @testName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la prueba'**
  String get testName;

  /// No description provided for @testNameRepeated.
  ///
  /// In es, this message translates to:
  /// **'Ya hay una prueba con ese nombre.'**
  String get testNameRepeated;

  /// No description provided for @testLength.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get testLength;

  /// No description provided for @testLengthHint.
  ///
  /// In es, this message translates to:
  /// **'m:ss, por ejemplo 1:30. 0: sin tiempo, acaba por puntos.'**
  String get testLengthHint;

  /// No description provided for @testLengthInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe 0 o una duración entre 0:30 y 20:00.'**
  String get testLengthInvalid;

  /// No description provided for @testLimit.
  ///
  /// In es, this message translates to:
  /// **'Gana quien llega a'**
  String get testLimit;

  /// No description provided for @testLimitHint.
  ///
  /// In es, this message translates to:
  /// **'Puntos. Vacío o 0: sin límite.'**
  String get testLimitHint;

  /// No description provided for @testPointsAfterTime.
  ///
  /// In es, this message translates to:
  /// **'Vale el punto de la última acción al llegar a 0:00'**
  String get testPointsAfterTime;

  /// No description provided for @testTimeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tiempo y puntos'**
  String get testTimeTitle;

  /// No description provided for @testActions.
  ///
  /// In es, this message translates to:
  /// **'Acciones que puntúan'**
  String get testActions;

  /// No description provided for @testActionsHint.
  ///
  /// In es, this message translates to:
  /// **'Cada una con su valor. Si varias valen lo mismo, el encargado elige cuál fue.'**
  String get testActionsHint;

  /// No description provided for @testAddAction.
  ///
  /// In es, this message translates to:
  /// **'Añadir acción'**
  String get testAddAction;

  /// No description provided for @testTiebreaks.
  ///
  /// In es, this message translates to:
  /// **'Desempates, en orden'**
  String get testTiebreaks;

  /// No description provided for @testTiebreaksNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno: el empate se queda'**
  String get testTiebreaksNone;

  /// No description provided for @testSummaryLimit.
  ///
  /// In es, this message translates to:
  /// **'gana con {points}'**
  String testSummaryLimit(int points);

  /// No description provided for @testSummaryActions.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 acción} other{{count} acciones}}'**
  String testSummaryActions(int count);

  /// No description provided for @testRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar prueba'**
  String get testRemove;

  /// No description provided for @testRemoveConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se quita «{name}». Si alguna categoría la juega, quítasela antes.'**
  String testRemoveConfirm(String name);

  /// No description provided for @testsByCategory.
  ///
  /// In es, this message translates to:
  /// **'Pruebas de cada categoría'**
  String get testsByCategory;

  /// No description provided for @testsByCategoryHint.
  ///
  /// In es, this message translates to:
  /// **'Toca una categoría con varias pruebas para cambiar su orden. Quién juega cada prueba se elige dentro de la prueba.'**
  String get testsByCategoryHint;

  /// No description provided for @testsNone.
  ///
  /// In es, this message translates to:
  /// **'Reglas del evento'**
  String get testsNone;

  /// No description provided for @testsPickTitle.
  ///
  /// In es, this message translates to:
  /// **'Pruebas de {category}'**
  String testsPickTitle(String category);

  /// No description provided for @moveUp.
  ///
  /// In es, this message translates to:
  /// **'Subir'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In es, this message translates to:
  /// **'Bajar'**
  String get moveDown;

  /// No description provided for @actionNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva acción'**
  String get actionNew;

  /// No description provided for @actionEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar acción'**
  String get actionEdit;

  /// No description provided for @actionValue.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get actionValue;

  /// No description provided for @actionValueInvalid.
  ///
  /// In es, this message translates to:
  /// **'Entre 1 y 20.'**
  String get actionValueInvalid;

  /// No description provided for @actionLabel.
  ///
  /// In es, this message translates to:
  /// **'Qué es, por ejemplo Derribar'**
  String get actionLabel;

  /// No description provided for @actionLabelRepeated.
  ///
  /// In es, this message translates to:
  /// **'Ya hay una acción con ese nombre.'**
  String get actionLabelRepeated;

  /// No description provided for @actionRepeat.
  ///
  /// In es, this message translates to:
  /// **'Cuántas veces'**
  String get actionRepeat;

  /// No description provided for @repeatFree.
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get repeatFree;

  /// No description provided for @repeatOnce.
  ///
  /// In es, this message translates to:
  /// **'Una vez por combate'**
  String get repeatOnce;

  /// No description provided for @repeatUntil.
  ///
  /// In es, this message translates to:
  /// **'No se repite hasta otra acción o reiniciar'**
  String get repeatUntil;

  /// No description provided for @actionUnlockedBy.
  ///
  /// In es, this message translates to:
  /// **'La vuelven a permitir (además de «Reiniciar posición»)'**
  String get actionUnlockedBy;

  /// No description provided for @actionRequires.
  ///
  /// In es, this message translates to:
  /// **'Antes hace falta'**
  String get actionRequires;

  /// No description provided for @actionRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar acción'**
  String get actionRemove;

  /// No description provided for @tiebreakBestAction.
  ///
  /// In es, this message translates to:
  /// **'Acción de más valor'**
  String get tiebreakBestAction;

  /// No description provided for @tiebreakFewerWarnings.
  ///
  /// In es, this message translates to:
  /// **'Menos advertencias'**
  String get tiebreakFewerWarnings;

  /// No description provided for @tiebreakLastToScore.
  ///
  /// In es, this message translates to:
  /// **'Último en puntuar'**
  String get tiebreakLastToScore;

  /// No description provided for @tiebreakExtraTime.
  ///
  /// In es, this message translates to:
  /// **'Prórroga'**
  String get tiebreakExtraTime;

  /// No description provided for @tiebreakMatManager.
  ///
  /// In es, this message translates to:
  /// **'Decide el encargado'**
  String get tiebreakMatManager;

  /// No description provided for @groupStandingsAction.
  ///
  /// In es, this message translates to:
  /// **'Clasificación'**
  String get groupStandingsAction;

  /// No description provided for @groupStandingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Clasificación del grupo {number}'**
  String groupStandingsTitle(int number);

  /// No description provided for @standingsProvisional.
  ///
  /// In es, this message translates to:
  /// **'Provisional: quedan combates por jugar.'**
  String get standingsProvisional;

  /// No description provided for @standingsTieLater.
  ///
  /// In es, this message translates to:
  /// **'Provisional, con un empate: lo decidirá el encargado cuando acabe el grupo.'**
  String get standingsTieLater;

  /// No description provided for @standingsPlace.
  ///
  /// In es, this message translates to:
  /// **'{place}.º'**
  String standingsPlace(int place);

  /// No description provided for @standingsLine.
  ///
  /// In es, this message translates to:
  /// **'{wins, plural, =1{1 victoria} other{{wins} victorias}}, {points, plural, =1{1 punto} other{{points} puntos}}, {warnings, plural, =1{1 advertencia} other{{warnings} advertencias}}'**
  String standingsLine(int wins, int points, int warnings);

  /// No description provided for @standingsTied.
  ///
  /// In es, this message translates to:
  /// **'Empatado'**
  String get standingsTied;

  /// No description provided for @standingsDecided.
  ///
  /// In es, this message translates to:
  /// **'desempatado'**
  String get standingsDecided;

  /// No description provided for @standingsTieTitle.
  ///
  /// In es, this message translates to:
  /// **'Empate: el encargado decide el orden'**
  String get standingsTieTitle;

  /// No description provided for @standingsTieHint.
  ///
  /// In es, this message translates to:
  /// **'Ordena a los empatados del mejor al peor y guarda.'**
  String get standingsTieHint;

  /// No description provided for @standingsTieSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar el orden'**
  String get standingsTieSave;

  /// No description provided for @standingsTieSaved.
  ///
  /// In es, this message translates to:
  /// **'Orden guardado'**
  String get standingsTieSaved;

  /// No description provided for @bandMatchOf.
  ///
  /// In es, this message translates to:
  /// **'Combate {match} de {matches}'**
  String bandMatchOf(int match, int matches);

  /// No description provided for @bandTestOf.
  ///
  /// In es, this message translates to:
  /// **'prueba {test} de {tests}'**
  String bandTestOf(int test, int tests);

  /// No description provided for @bandMat.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number}'**
  String bandMat(int number);

  /// No description provided for @bandGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number}'**
  String bandGroup(int number);

  /// No description provided for @cornerOfClub.
  ///
  /// In es, this message translates to:
  /// **'{corner} · {club}'**
  String cornerOfClub(String corner, String club);

  /// No description provided for @winnerBadge.
  ///
  /// In es, this message translates to:
  /// **'Gana'**
  String get winnerBadge;

  /// No description provided for @orList.
  ///
  /// In es, this message translates to:
  /// **'{rest} o {last}'**
  String orList(String rest, String last);

  /// No description provided for @lockMissing.
  ///
  /// In es, this message translates to:
  /// **'Falta: {actions}'**
  String lockMissing(String actions);

  /// No description provided for @lockedCaption.
  ///
  /// In es, this message translates to:
  /// **'+{points} {label}: {why}'**
  String lockedCaption(int points, String label, String why);

  /// No description provided for @decideWins.
  ///
  /// In es, this message translates to:
  /// **'Gana {name}'**
  String decideWins(String name);

  /// No description provided for @decideByMatManager.
  ///
  /// In es, this message translates to:
  /// **'por decisión del encargado'**
  String get decideByMatManager;

  /// No description provided for @decideByExtraTime.
  ///
  /// In es, this message translates to:
  /// **'con la prórroga'**
  String get decideByExtraTime;

  /// No description provided for @noteLimit.
  ///
  /// In es, this message translates to:
  /// **'Gana quien llega a {points}'**
  String noteLimit(int points);

  /// No description provided for @noteStopped.
  ///
  /// In es, this message translates to:
  /// **'Reloj parado'**
  String get noteStopped;

  /// No description provided for @noteTimeUpLastPoint.
  ///
  /// In es, this message translates to:
  /// **'Tiempo acabado: aún puedes dar el último punto'**
  String get noteTimeUpLastPoint;

  /// No description provided for @noteTimeUp.
  ///
  /// In es, this message translates to:
  /// **'Tiempo acabado'**
  String get noteTimeUp;

  /// No description provided for @noteMatManagerTie.
  ///
  /// In es, this message translates to:
  /// **'Empate: decide el encargado'**
  String get noteMatManagerTie;

  /// No description provided for @noteExtraTimeTie.
  ///
  /// In es, this message translates to:
  /// **'Empate: decide la prórroga'**
  String get noteExtraTimeTie;

  /// No description provided for @noteWins.
  ///
  /// In es, this message translates to:
  /// **'Gana {name} {how}, {red} a {blue}'**
  String noteWins(String name, String how, int red, int blue);

  /// No description provided for @noteDraw.
  ///
  /// In es, this message translates to:
  /// **'Empate, {red} a {blue}'**
  String noteDraw(int red, int blue);

  /// No description provided for @howPoints.
  ///
  /// In es, this message translates to:
  /// **'por puntos'**
  String get howPoints;

  /// No description provided for @howSuperiority.
  ///
  /// In es, this message translates to:
  /// **'por superioridad'**
  String get howSuperiority;

  /// No description provided for @howDisqualification.
  ///
  /// In es, this message translates to:
  /// **'por descalificación'**
  String get howDisqualification;

  /// No description provided for @howWarnings.
  ///
  /// In es, this message translates to:
  /// **'por advertencias'**
  String get howWarnings;

  /// No description provided for @howFinish.
  ///
  /// In es, this message translates to:
  /// **'por {finish}'**
  String howFinish(String finish);

  /// No description provided for @howExtraTime.
  ///
  /// In es, this message translates to:
  /// **'en la prórroga'**
  String get howExtraTime;

  /// No description provided for @howMatManager.
  ///
  /// In es, this message translates to:
  /// **'por decisión del encargado'**
  String get howMatManager;

  /// No description provided for @clockFinished.
  ///
  /// In es, this message translates to:
  /// **'Fin'**
  String get clockFinished;

  /// No description provided for @stripFinish.
  ///
  /// In es, this message translates to:
  /// **'Finalizar'**
  String get stripFinish;

  /// No description provided for @nextMatch.
  ///
  /// In es, this message translates to:
  /// **'Siguiente combate'**
  String get nextMatch;

  /// No description provided for @adjustClock.
  ///
  /// In es, this message translates to:
  /// **'Ajustar el reloj'**
  String get adjustClock;

  /// No description provided for @clockTapToAdjust.
  ///
  /// In es, this message translates to:
  /// **'Reloj parado · toca para ajustar'**
  String get clockTapToAdjust;

  /// No description provided for @clockAdjustNow.
  ///
  /// In es, this message translates to:
  /// **'Ajustar el reloj, ahora {clock}'**
  String clockAdjustNow(String clock);

  /// No description provided for @clockAdjustRules.
  ///
  /// In es, this message translates to:
  /// **'Solo con el reloj parado. Queda en el historial.'**
  String get clockAdjustRules;

  /// No description provided for @clockAdjustDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho · {from} → {to}'**
  String clockAdjustDone(String from, String to);

  /// No description provided for @bandMore.
  ///
  /// In es, this message translates to:
  /// **'Más: cancelar el combate'**
  String get bandMore;

  /// No description provided for @finishConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Finalizar el combate?'**
  String get finishConfirmTitle;

  /// No description provided for @finishConfirmNote.
  ///
  /// In es, this message translates to:
  /// **'Después solo se cambia con Corregir.'**
  String get finishConfirmNote;

  /// No description provided for @finishConfirmWins.
  ///
  /// In es, this message translates to:
  /// **'Finalizar: gana {name}'**
  String finishConfirmWins(String name);

  /// No description provided for @finishConfirmBack.
  ///
  /// In es, this message translates to:
  /// **'Volver al marcador'**
  String get finishConfirmBack;

  /// No description provided for @footerCallFighters.
  ///
  /// In es, this message translates to:
  /// **'Llama a los dos al tapiz'**
  String get footerCallFighters;

  /// No description provided for @footerLast.
  ///
  /// In es, this message translates to:
  /// **'Último: {what}'**
  String footerLast(String what);

  /// No description provided for @footerLastPoint.
  ///
  /// In es, this message translates to:
  /// **'+{points} {reason}, {name}'**
  String footerLastPoint(int points, String reason, String name);

  /// No description provided for @footerWinsIfFinish.
  ///
  /// In es, this message translates to:
  /// **'Gana {name} {how} si finalizas'**
  String footerWinsIfFinish(String name, String how);

  /// No description provided for @footerMissingPoint.
  ///
  /// In es, this message translates to:
  /// **'¿Falta un punto del final?'**
  String get footerMissingPoint;

  /// No description provided for @footerSaved.
  ///
  /// In es, this message translates to:
  /// **'Combate guardado'**
  String get footerSaved;

  /// No description provided for @footerQueued.
  ///
  /// In es, this message translates to:
  /// **'Se enviará al volver la conexión'**
  String get footerQueued;

  /// No description provided for @correct.
  ///
  /// In es, this message translates to:
  /// **'Corregir'**
  String get correct;

  /// No description provided for @warnSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos para {name}'**
  String warnSheetTitle(String name);

  /// No description provided for @warnHintNone.
  ///
  /// In es, this message translates to:
  /// **'Advertencia: elige el motivo. No da puntos al rival.'**
  String get warnHintNone;

  /// No description provided for @warnHintPoints.
  ///
  /// In es, this message translates to:
  /// **'Advertencia: elige el motivo. {points, plural, =1{Da 1 punto al rival.} other{Da {points} puntos al rival.}}'**
  String warnHintPoints(int points);

  /// No description provided for @warnHintDisqualifies.
  ///
  /// In es, this message translates to:
  /// **'Advertencia: elige el motivo. Esta descalifica.'**
  String get warnHintDisqualifies;

  /// No description provided for @warnOtherReason.
  ///
  /// In es, this message translates to:
  /// **'Otro motivo…'**
  String get warnOtherReason;

  /// No description provided for @warnOneHand.
  ///
  /// In es, this message translates to:
  /// **'Aviso de una mano'**
  String get warnOneHand;

  /// No description provided for @warnDisqualify.
  ///
  /// In es, this message translates to:
  /// **'Descalificar a {name}…'**
  String warnDisqualify(String name);

  /// Palabra junto a la bandera del marcador: abre las advertencias de una esquina.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get flagShort;

  /// No description provided for @flagWarnings.
  ///
  /// In es, this message translates to:
  /// **'Avisos de {corner}: {count, plural, =1{1 advertencia} other{{count} advertencias}}'**
  String flagWarnings(String corner, int count);

  /// No description provided for @clubLive.
  ///
  /// In es, this message translates to:
  /// **'Directo'**
  String get clubLive;

  /// No description provided for @clubEntries.
  ///
  /// In es, this message translates to:
  /// **'Inscripciones'**
  String get clubEntries;

  /// No description provided for @clubResults.
  ///
  /// In es, this message translates to:
  /// **'Resultados'**
  String get clubResults;

  /// No description provided for @liveTitle.
  ///
  /// In es, this message translates to:
  /// **'Directo'**
  String get liveTitle;

  /// No description provided for @livePlayed.
  ///
  /// In es, this message translates to:
  /// **'Disputados'**
  String get livePlayed;

  /// No description provided for @liveOf.
  ///
  /// In es, this message translates to:
  /// **'{done} de {all}'**
  String liveOf(int done, int all);

  /// No description provided for @liveEnd.
  ///
  /// In es, this message translates to:
  /// **'Fin previsto'**
  String get liveEnd;

  /// No description provided for @liveMatsInUse.
  ///
  /// In es, this message translates to:
  /// **'Tapices en uso'**
  String get liveMatsInUse;

  /// No description provided for @liveUngrouped.
  ///
  /// In es, this message translates to:
  /// **'Sin grupo'**
  String get liveUngrouped;

  /// No description provided for @liveAssignMatManager.
  ///
  /// In es, this message translates to:
  /// **'Asignar encargado'**
  String get liveAssignMatManager;

  /// No description provided for @liveReview.
  ///
  /// In es, this message translates to:
  /// **'Revisar resultado'**
  String get liveReview;

  /// No description provided for @liveAssign.
  ///
  /// In es, this message translates to:
  /// **'Asignar'**
  String get liveAssign;

  /// No description provided for @liveTimelineTitle.
  ///
  /// In es, this message translates to:
  /// **'Previsión del día'**
  String get liveTimelineTitle;

  /// No description provided for @liveTimelineEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin grupos en ningún tapiz todavía.'**
  String get liveTimelineEmpty;

  /// No description provided for @liveTimelineMat.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {mat}: {stretches}'**
  String liveTimelineMat(int mat, String stretches);

  /// No description provided for @liveTimelineStretch.
  ///
  /// In es, this message translates to:
  /// **'grupo {group}, de {from} a {to}, {state}'**
  String liveTimelineStretch(int group, String from, String to, String state);

  /// No description provided for @liveStretchDone.
  ///
  /// In es, this message translates to:
  /// **'disputado'**
  String get liveStretchDone;

  /// No description provided for @liveStretchLive.
  ///
  /// In es, this message translates to:
  /// **'en curso'**
  String get liveStretchLive;

  /// No description provided for @liveStretchTodo.
  ///
  /// In es, this message translates to:
  /// **'por disputar'**
  String get liveStretchTodo;

  /// No description provided for @liveStateLive.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get liveStateLive;

  /// No description provided for @liveStateReview.
  ///
  /// In es, this message translates to:
  /// **'Parado: revisar'**
  String get liveStateReview;

  /// No description provided for @liveStateNoMatManager.
  ///
  /// In es, this message translates to:
  /// **'Sin encargado'**
  String get liveStateNoMatManager;

  /// No description provided for @liveStateIdle.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get liveStateIdle;

  /// No description provided for @liveStateDone.
  ///
  /// In es, this message translates to:
  /// **'Acabado'**
  String get liveStateDone;

  /// No description provided for @liveGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo'**
  String get liveGroup;

  /// No description provided for @liveGroupValue.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number}, {category}'**
  String liveGroupValue(int number, String category);

  /// No description provided for @liveGroupNumber.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number}'**
  String liveGroupNumber(int number);

  /// No description provided for @liveTest.
  ///
  /// In es, this message translates to:
  /// **'Prueba'**
  String get liveTest;

  /// No description provided for @liveTestValue.
  ///
  /// In es, this message translates to:
  /// **'{test}, prueba {number} de {of}'**
  String liveTestValue(String test, int number, int of);

  /// No description provided for @liveProgress.
  ///
  /// In es, this message translates to:
  /// **'Avance'**
  String get liveProgress;

  /// No description provided for @liveMatManager.
  ///
  /// In es, this message translates to:
  /// **'Encargado'**
  String get liveMatManager;

  /// No description provided for @liveVs.
  ///
  /// In es, this message translates to:
  /// **'{red} contra {blue}'**
  String liveVs(String red, String blue);

  /// No description provided for @liveNothingQueued.
  ///
  /// In es, this message translates to:
  /// **'Nada en cola'**
  String get liveNothingQueued;

  /// No description provided for @liveNoGroupsHint.
  ///
  /// In es, this message translates to:
  /// **'Sin grupos. El próximo grupo puede venir aquí.'**
  String get liveNoGroupsHint;

  /// No description provided for @liveNoMatManagerHint.
  ///
  /// In es, this message translates to:
  /// **'Nadie puede arbitrar aquí hasta que le asignes un encargado.'**
  String get liveNoMatManagerHint;

  /// No description provided for @liveSectionNext.
  ///
  /// In es, this message translates to:
  /// **'Después'**
  String get liveSectionNext;

  /// No description provided for @liveSectionMat.
  ///
  /// In es, this message translates to:
  /// **'Todo el tapiz'**
  String get liveSectionMat;

  /// No description provided for @liveStartedAtTime.
  ///
  /// In es, this message translates to:
  /// **'Empezó a las {time}'**
  String liveStartedAtTime(String time);

  /// No description provided for @liveMatchesOf.
  ///
  /// In es, this message translates to:
  /// **'{done} de {all} combates'**
  String liveMatchesOf(int done, int all);

  /// No description provided for @liveMatEnds.
  ///
  /// In es, this message translates to:
  /// **'Termina hacia las {time}'**
  String liveMatEnds(String time);

  /// No description provided for @liveDoneNote.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Ha terminado su único combate.} other{Ha terminado sus {count} combates.}}'**
  String liveDoneNote(int count);

  /// No description provided for @liveLastAt.
  ///
  /// In es, this message translates to:
  /// **'Último a las {time}'**
  String liveLastAt(String time);

  /// No description provided for @liveIdleNote.
  ///
  /// In es, this message translates to:
  /// **'Sin combate. Esperando a que el encargado empiece el siguiente.'**
  String get liveIdleNote;

  /// No description provided for @liveMatManagerIs.
  ///
  /// In es, this message translates to:
  /// **'Encargado: {name}'**
  String liveMatManagerIs(String name);

  /// No description provided for @liveInReviewHint.
  ///
  /// In es, this message translates to:
  /// **'Un móvil mandó un resultado distinto al del servidor. El tapiz no sigue hasta que decidas cuál vale.'**
  String get liveInReviewHint;

  /// No description provided for @liveOpenBoard.
  ///
  /// In es, this message translates to:
  /// **'Ver el tablero del tapiz {mat}'**
  String liveOpenBoard(int mat);

  /// No description provided for @settingsMissingTitle.
  ///
  /// In es, this message translates to:
  /// **'Te falta para el día'**
  String get settingsMissingTitle;

  /// No description provided for @settingsMissingCategories.
  ///
  /// In es, this message translates to:
  /// **'Crear las categorías'**
  String get settingsMissingCategories;

  /// No description provided for @settingsMissingCategoriesHint.
  ///
  /// In es, this message translates to:
  /// **'Sin categorías no se pueden hacer grupos'**
  String get settingsMissingCategoriesHint;

  /// No description provided for @settingsMissingTests.
  ///
  /// In es, this message translates to:
  /// **'Pruebas de cada categoría'**
  String get settingsMissingTests;

  /// No description provided for @settingsMissingTestsHint.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 categoría sin pruebas} other{{count} categorías sin pruebas}}'**
  String settingsMissingTestsHint(int count);

  /// No description provided for @settingsMissingMatManagers.
  ///
  /// In es, this message translates to:
  /// **'Tapices con encargado'**
  String get settingsMissingMatManagers;

  /// No description provided for @settingsMissingParticipants.
  ///
  /// In es, this message translates to:
  /// **'Inscribir alumnos'**
  String get settingsMissingParticipants;

  /// No description provided for @settingsMissingParticipantsHint.
  ///
  /// In es, this message translates to:
  /// **'Nadie inscrito todavía'**
  String get settingsMissingParticipantsHint;

  /// No description provided for @settingsSectionEvent.
  ///
  /// In es, this message translates to:
  /// **'Evento'**
  String get settingsSectionEvent;

  /// No description provided for @settingsSectionEventHint.
  ///
  /// In es, this message translates to:
  /// **'Nombre, fecha, lugar y formato'**
  String get settingsSectionEventHint;

  /// No description provided for @settingsSectionStaffHint.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Nadie todavía} =1{1 persona y el club} other{{count} personas y el club}}'**
  String settingsSectionStaffHint(int count);

  /// No description provided for @settingsSectionCategoriesHint.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ninguna todavía} =1{1 categoría} other{{count} categorías}}'**
  String settingsSectionCategoriesHint(int count);

  /// No description provided for @settingsSectionTestsHint.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin pruebas: un combate por pareja} =1{1 prueba y empates} other{{count} pruebas y empates}}'**
  String settingsSectionTestsHint(int count);

  /// No description provided for @settingsSectionOrganizationsHint.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ninguno todavía} =1{1 club} other{{count} clubes}}'**
  String settingsSectionOrganizationsHint(int count);

  /// No description provided for @settingsSectionRulebookHint.
  ///
  /// In es, this message translates to:
  /// **'El reglamento y los documentos de interés'**
  String get settingsSectionRulebookHint;

  /// No description provided for @settingsBackToIndex.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsBackToIndex;

  /// No description provided for @settingsMissingOpen.
  ///
  /// In es, this message translates to:
  /// **'Abrir'**
  String get settingsMissingOpen;

  /// No description provided for @permissionPodiums.
  ///
  /// In es, this message translates to:
  /// **'Ver los podios de los grupos acabados'**
  String get permissionPodiums;

  /// No description provided for @podiumsTitle.
  ///
  /// In es, this message translates to:
  /// **'Podios'**
  String get podiumsTitle;

  /// No description provided for @podiumsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no ha acabado ningún grupo. Aparecerán aquí solos, el último arriba.'**
  String get podiumsEmpty;

  /// No description provided for @podiumGroup.
  ///
  /// In es, this message translates to:
  /// **'{category}, grupo {number}'**
  String podiumGroup(String category, int number);

  /// No description provided for @podiumMatAt.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {mat}, acabó a las {time}'**
  String podiumMatAt(int mat, String time);

  /// No description provided for @podiumAt.
  ///
  /// In es, this message translates to:
  /// **'Acabó a las {time}'**
  String podiumAt(String time);

  /// No description provided for @errorMedalsDelivered.
  ///
  /// In es, this message translates to:
  /// **'Las medallas de este grupo ya se entregaron y su resultado no se puede cambiar. Si hace falta, deshaz «Entregado» en Podios.'**
  String get errorMedalsDelivered;

  /// No description provided for @liveMedalsTitle.
  ///
  /// In es, this message translates to:
  /// **'Medallas por entregar'**
  String get liveMedalsTitle;

  /// No description provided for @liveMedalsDeliver.
  ///
  /// In es, this message translates to:
  /// **'Entregados'**
  String get liveMedalsDeliver;

  /// No description provided for @liveMedalsNotYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no'**
  String get liveMedalsNotYet;

  /// No description provided for @liveMedalsTieWaits.
  ///
  /// In es, this message translates to:
  /// **'Falta el desempate del encargado'**
  String get liveMedalsTieWaits;

  /// No description provided for @liveMedalsOpen.
  ///
  /// In es, this message translates to:
  /// **'Ver podios y entregados ({count})'**
  String liveMedalsOpen(int count);

  /// No description provided for @liveMedalsAllDone.
  ///
  /// In es, this message translates to:
  /// **'Medallas: todo entregado ({count})'**
  String liveMedalsAllDone(int count);

  /// No description provided for @liveMedalsSeePodiums.
  ///
  /// In es, this message translates to:
  /// **'Ver podios'**
  String get liveMedalsSeePodiums;

  /// No description provided for @podiumsCount.
  ///
  /// In es, this message translates to:
  /// **'{pending, plural, =1{1 por entregar} other{{pending} por entregar}} · {done, plural, =1{1 entregado} other{{done} entregados}}'**
  String podiumsCount(int pending, int done);

  /// No description provided for @podiumDeliver.
  ///
  /// In es, this message translates to:
  /// **'Premios entregados'**
  String get podiumDeliver;

  /// No description provided for @podiumDeliverAfterTie.
  ///
  /// In es, this message translates to:
  /// **'Se podrá marcar al decidir el empate'**
  String get podiumDeliverAfterTie;

  /// No description provided for @podiumsDelivered.
  ///
  /// In es, this message translates to:
  /// **'Entregados ({count})'**
  String podiumsDelivered(int count);

  /// No description provided for @podiumDeliveredBy.
  ///
  /// In es, this message translates to:
  /// **'Entregado a las {time} por {who}'**
  String podiumDeliveredBy(String time, String who);

  /// No description provided for @podiumDeliveredAt.
  ///
  /// In es, this message translates to:
  /// **'Entregado a las {time}'**
  String podiumDeliveredAt(String time);

  /// No description provided for @podiumDeliveryPending.
  ///
  /// In es, this message translates to:
  /// **'Entregado. Pendiente de enviar: se enviará al volver la conexión.'**
  String get podiumDeliveryPending;

  /// No description provided for @podiumDeliveredDone.
  ///
  /// In es, this message translates to:
  /// **'{group}: entregado'**
  String podiumDeliveredDone(String group);

  /// No description provided for @podiumDeliverRefused.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido marcar: puede que el grupo haya cambiado. Vuelve a mirarlo.'**
  String get podiumDeliverRefused;

  /// No description provided for @podiumsAllDelivered.
  ///
  /// In es, this message translates to:
  /// **'Todo entregado'**
  String get podiumsAllDelivered;

  /// No description provided for @podiumsAllDeliveredHint.
  ///
  /// In es, this message translates to:
  /// **'Los grupos que acaben aparecerán aquí solos.'**
  String get podiumsAllDeliveredHint;

  /// No description provided for @podiumUndoLabel.
  ///
  /// In es, this message translates to:
  /// **'Deshacer: {group}'**
  String podiumUndoLabel(String group);

  /// No description provided for @podiumAwaitsMatManager.
  ///
  /// In es, this message translates to:
  /// **'Falta el desempate del encargado: no entregues aún.'**
  String get podiumAwaitsMatManager;

  /// No description provided for @errorWildcardsOff.
  ///
  /// In es, this message translates to:
  /// **'Este evento no usa comodines: el club puede activarlos en Ajustes.'**
  String get errorWildcardsOff;

  /// No description provided for @groupingTabFree.
  ///
  /// In es, this message translates to:
  /// **'Sin grupo'**
  String get groupingTabFree;

  /// No description provided for @groupingTabDone.
  ///
  /// In es, this message translates to:
  /// **'Grupos hechos'**
  String get groupingTabDone;

  /// No description provided for @groupingFreeCount.
  ///
  /// In es, this message translates to:
  /// **'{count} sin grupo'**
  String groupingFreeCount(int count);

  /// No description provided for @groupingDoneCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 grupo hecho} other{{count} grupos hechos}}'**
  String groupingDoneCount(int count);

  /// No description provided for @groupingByAge.
  ///
  /// In es, this message translates to:
  /// **'Por edad'**
  String get groupingByAge;

  /// No description provided for @columnStudent.
  ///
  /// In es, this message translates to:
  /// **'Alumno'**
  String get columnStudent;

  /// No description provided for @columnWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get columnWeight;

  /// No description provided for @columnAge.
  ///
  /// In es, this message translates to:
  /// **'Edad'**
  String get columnAge;

  /// No description provided for @sortedAscending.
  ///
  /// In es, this message translates to:
  /// **'{column}, de menor a mayor. Toca para invertir'**
  String sortedAscending(String column);

  /// No description provided for @sortedDescending.
  ///
  /// In es, this message translates to:
  /// **'{column}, de mayor a menor. Toca para invertir'**
  String sortedDescending(String column);

  /// No description provided for @sortedAz.
  ///
  /// In es, this message translates to:
  /// **'{column}, de la A a la Z. Toca para invertir'**
  String sortedAz(String column);

  /// No description provided for @sortedZa.
  ///
  /// In es, this message translates to:
  /// **'{column}, de la Z a la A. Toca para invertir'**
  String sortedZa(String column);

  /// No description provided for @sortBy.
  ///
  /// In es, this message translates to:
  /// **'Ordenar por {column}'**
  String sortBy(String column);

  /// No description provided for @measureMissingShort.
  ///
  /// In es, this message translates to:
  /// **'Falta'**
  String get measureMissingShort;

  /// No description provided for @participantInSlot.
  ///
  /// In es, this message translates to:
  /// **'{name}, en el hueco {slot}'**
  String participantInSlot(String name, int slot);

  /// No description provided for @draftOptions.
  ///
  /// In es, this message translates to:
  /// **'Opciones'**
  String get draftOptions;

  /// No description provided for @draftOptionsOpen.
  ///
  /// In es, this message translates to:
  /// **'Opciones del grupo nuevo'**
  String get draftOptionsOpen;

  /// No description provided for @draftFold.
  ///
  /// In es, this message translates to:
  /// **'Plegar el grupo nuevo'**
  String get draftFold;

  /// No description provided for @draftOfSize.
  ///
  /// In es, this message translates to:
  /// **'de {size}'**
  String draftOfSize(int size);

  /// No description provided for @draftHowMany.
  ///
  /// In es, this message translates to:
  /// **'Cuántos por grupo'**
  String get draftHowMany;

  /// No description provided for @matLoad.
  ///
  /// In es, this message translates to:
  /// **'por disputar'**
  String get matLoad;

  /// No description provided for @matNoGroups.
  ///
  /// In es, this message translates to:
  /// **'Inhabilitado: no admite grupos'**
  String get matNoGroups;

  /// No description provided for @matManagerGroups.
  ///
  /// In es, this message translates to:
  /// **'{matManager} · {groups, plural, =1{1 grupo} other{{groups} grupos}}'**
  String matManagerGroups(String matManager, int groups);

  /// No description provided for @createGroupMissing.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Falta 1 para crear} other{Faltan {count} para crear}}'**
  String createGroupMissing(int count);

  /// No description provided for @doneGroupNotStarted.
  ///
  /// In es, this message translates to:
  /// **'Sin empezar'**
  String get doneGroupNotStarted;

  /// No description provided for @doneGroupStarted.
  ///
  /// In es, this message translates to:
  /// **'Combates empezados'**
  String get doneGroupStarted;

  /// No description provided for @doneGroupsNote.
  ///
  /// In es, this message translates to:
  /// **'Un grupo con combates empezados ya no se deshace aquí.'**
  String get doneGroupsNote;

  /// No description provided for @doneGroupsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay grupos en esta categoría.'**
  String get doneGroupsEmpty;

  /// Bajo la pregunta de qué acción ha puntuado: dónde se verá luego.
  ///
  /// In es, this message translates to:
  /// **'Queda guardado con el punto: se ve en «Último», en Últimas acciones y en la línea de tiempo.'**
  String get chooseActionHint;

  /// Cabecera del marcador en el móvil: el combate y cuántos hay, corto.
  ///
  /// In es, this message translates to:
  /// **'Combate {match}/{matches}'**
  String bandMatchShort(int match, int matches);

  /// Un punto con su motivo, en Deshacer, Últimas acciones y la línea de tiempo: «+4 Espalda, Rojo».
  ///
  /// In es, this message translates to:
  /// **'+{points} {reason}, {corner}'**
  String whatPointWhy(int points, String reason, String corner);

  /// No description provided for @settingsSectionPodiums.
  ///
  /// In es, this message translates to:
  /// **'Podios y empates'**
  String get settingsSectionPodiums;

  /// No description provided for @settingsAboutPodiums.
  ///
  /// In es, this message translates to:
  /// **'Quién recibe cada medalla y qué pasa si empatan a combates ganados.'**
  String get settingsAboutPodiums;

  /// No description provided for @podiumFirsts.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 primero} other{{count} primeros}}'**
  String podiumFirsts(int count);

  /// No description provided for @podiumSeconds.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{ningún segundo} =1{1 segundo} other{{count} segundos}}'**
  String podiumSeconds(int count);

  /// No description provided for @podiumThirds.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{ningún tercero} =1{1 tercero} other{{count} terceros}}'**
  String podiumThirds(int count);

  /// No description provided for @listTwo.
  ///
  /// In es, this message translates to:
  /// **'{first} y {last}'**
  String listTwo(String first, String last);

  /// No description provided for @podiumMedalsTitle.
  ///
  /// In es, this message translates to:
  /// **'Medallas de cada grupo'**
  String get podiumMedalsTitle;

  /// No description provided for @podiumMedalsHint.
  ///
  /// In es, this message translates to:
  /// **'Se reparten en el orden de la clasificación del grupo.'**
  String get podiumMedalsHint;

  /// No description provided for @podiumFirstsLabel.
  ///
  /// In es, this message translates to:
  /// **'Primeros'**
  String get podiumFirstsLabel;

  /// No description provided for @podiumSecondsLabel.
  ///
  /// In es, this message translates to:
  /// **'Segundos'**
  String get podiumSecondsLabel;

  /// No description provided for @podiumThirdsLabel.
  ///
  /// In es, this message translates to:
  /// **'Terceros'**
  String get podiumThirdsLabel;

  /// No description provided for @podiumNobody.
  ///
  /// In es, this message translates to:
  /// **'{metal}: nadie'**
  String podiumNobody(String metal);

  /// No description provided for @podiumPlaces.
  ///
  /// In es, this message translates to:
  /// **'{metal}: {places} de la clasificación'**
  String podiumPlaces(String metal, String places);

  /// No description provided for @podiumPlaceRange.
  ///
  /// In es, this message translates to:
  /// **'del {from}.º al {to}.º'**
  String podiumPlaceRange(int from, int to);

  /// No description provided for @podiumPlaceThe.
  ///
  /// In es, this message translates to:
  /// **'el {place}.º'**
  String podiumPlaceThe(int place);

  /// No description provided for @podiumNoMedal.
  ///
  /// In es, this message translates to:
  /// **'sin medalla'**
  String get podiumNoMedal;

  /// No description provided for @podiumExample.
  ///
  /// In es, this message translates to:
  /// **'Así queda un grupo de 4: {four}. Un grupo de 3: {three}.'**
  String podiumExample(String four, String three);

  /// No description provided for @podiumTieTitle.
  ///
  /// In es, this message translates to:
  /// **'Empates en la clasificación'**
  String get podiumTieTitle;

  /// No description provided for @tieShare.
  ///
  /// In es, this message translates to:
  /// **'Comparten el puesto'**
  String get tieShare;

  /// No description provided for @tieShareHint.
  ///
  /// In es, this message translates to:
  /// **'Los dos quedan 2.º y el siguiente pasa a 3.º.'**
  String get tieShareHint;

  /// No description provided for @tieCriteria.
  ///
  /// In es, this message translates to:
  /// **'Desempatar con criterios'**
  String get tieCriteria;

  /// No description provided for @tieCriteriaHint.
  ///
  /// In es, this message translates to:
  /// **'Se aplican en orden hasta que uno quede por delante.'**
  String get tieCriteriaHint;

  /// No description provided for @tieMatch.
  ///
  /// In es, this message translates to:
  /// **'Combate de desempate'**
  String get tieMatch;

  /// No description provided for @tieMatchHint.
  ///
  /// In es, this message translates to:
  /// **'Se añade un combate entre los empatados en el mismo tapiz.'**
  String get tieMatchHint;

  /// No description provided for @tieClub.
  ///
  /// In es, this message translates to:
  /// **'Lo decide el club'**
  String get tieClub;

  /// No description provided for @tieClubHint.
  ///
  /// In es, this message translates to:
  /// **'Resultados avisa del empate y el club elige el orden.'**
  String get tieClubHint;

  /// No description provided for @criterionHeadToHead.
  ///
  /// In es, this message translates to:
  /// **'Quién ganó el combate entre ellos'**
  String get criterionHeadToHead;

  /// No description provided for @criterionPoints.
  ///
  /// In es, this message translates to:
  /// **'Más puntos a favor'**
  String get criterionPoints;

  /// No description provided for @criterionPointDiff.
  ///
  /// In es, this message translates to:
  /// **'Más diferencia de puntos a favor'**
  String get criterionPointDiff;

  /// No description provided for @criterionFewerWarnings.
  ///
  /// In es, this message translates to:
  /// **'Menos advertencias'**
  String get criterionFewerWarnings;

  /// No description provided for @criterionUp.
  ///
  /// In es, this message translates to:
  /// **'Subir: {name}'**
  String criterionUp(String name);

  /// No description provided for @criterionRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar: {name}'**
  String criterionRemove(String name);

  /// No description provided for @criterionAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir criterio'**
  String get criterionAdd;

  /// No description provided for @tieStillTied.
  ///
  /// In es, this message translates to:
  /// **'Si siguen empatados'**
  String get tieStillTied;

  /// No description provided for @podiumPerCategoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Por categoría'**
  String get podiumPerCategoryTitle;

  /// No description provided for @podiumPerCategoryBody.
  ///
  /// In es, this message translates to:
  /// **'Estos valen para todas las categorías. Una categoría puede tener los suyos: se cambia al editarla, en Categorías.'**
  String get podiumPerCategoryBody;

  /// No description provided for @podiumInvalid.
  ///
  /// In es, this message translates to:
  /// **'Revisa el podio: hace falta al menos un primero y como mucho 16 medallas.'**
  String get podiumInvalid;

  /// No description provided for @categoryMats.
  ///
  /// In es, this message translates to:
  /// **'Tapices'**
  String get categoryMats;

  /// No description provided for @categoryMatsOwn.
  ///
  /// In es, this message translates to:
  /// **'Cada grupo en su tapiz'**
  String get categoryMatsOwn;

  /// No description provided for @categoryMatsShared.
  ///
  /// In es, this message translates to:
  /// **'Repartidos'**
  String get categoryMatsShared;

  /// No description provided for @categoryMatsOwnHint.
  ///
  /// In es, this message translates to:
  /// **'Cada grupo combate entero en el tapiz que se le da.'**
  String get categoryMatsOwnHint;

  /// No description provided for @categoryMatsSharedHint.
  ///
  /// In es, this message translates to:
  /// **'Repartidos: sus combates no tienen tapiz fijo y los coge el primer tapiz libre.'**
  String get categoryMatsSharedHint;

  /// No description provided for @categoryMatsLater.
  ///
  /// In es, this message translates to:
  /// **'Cambiarlo solo afecta a los grupos que se hagan después.'**
  String get categoryMatsLater;

  /// No description provided for @categoryPodium.
  ///
  /// In es, this message translates to:
  /// **'Podio y empates'**
  String get categoryPodium;

  /// No description provided for @categoryPodiumEvent.
  ///
  /// In es, this message translates to:
  /// **'Los del evento'**
  String get categoryPodiumEvent;

  /// No description provided for @categoryPodiumOwn.
  ///
  /// In es, this message translates to:
  /// **'Propios'**
  String get categoryPodiumOwn;

  /// No description provided for @categoryRowMatsShared.
  ///
  /// In es, this message translates to:
  /// **'Repartida entre tapices'**
  String get categoryRowMatsShared;

  /// No description provided for @categoryRowPodiumEvent.
  ///
  /// In es, this message translates to:
  /// **'Podio del evento'**
  String get categoryRowPodiumEvent;

  /// No description provided for @categoryRowPodiumOwn.
  ///
  /// In es, this message translates to:
  /// **'Podio propio: {summary}'**
  String categoryRowPodiumOwn(String summary);

  /// No description provided for @tiebreakMatchAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir combate de desempate'**
  String get tiebreakMatchAdd;

  /// No description provided for @tiebreakMatchAdded.
  ///
  /// In es, this message translates to:
  /// **'Combate de desempate añadido al tapiz'**
  String get tiebreakMatchAdded;

  /// No description provided for @tiebreakMatchDue.
  ///
  /// In es, this message translates to:
  /// **'Hay un empate por una medalla. Se desempata con un combate entre ellos en el mismo tapiz.'**
  String get tiebreakMatchDue;

  /// No description provided for @tiebreakMatchRunning.
  ///
  /// In es, this message translates to:
  /// **'El combate de desempate está en el tapiz: el puesto se decide al acabarlo.'**
  String get tiebreakMatchRunning;

  /// No description provided for @resultsGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number}'**
  String resultsGroup(int number);

  /// No description provided for @resultsGroupOf.
  ///
  /// In es, this message translates to:
  /// **'{category}, grupo {number}'**
  String resultsGroupOf(int number, String category);

  /// No description provided for @resultsGroupsDone.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} grupos acabados'**
  String resultsGroupsDone(int done, int total);

  /// No description provided for @resultsGroupsDonePodium.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} grupos acabados. Podio: {podium}'**
  String resultsGroupsDonePodium(int done, int total, String podium);

  /// No description provided for @resultsStateDone.
  ///
  /// In es, this message translates to:
  /// **'Acabado'**
  String get resultsStateDone;

  /// No description provided for @resultsStateTie.
  ///
  /// In es, this message translates to:
  /// **'Empate por decidir'**
  String get resultsStateTie;

  /// No description provided for @resultsStateLive.
  ///
  /// In es, this message translates to:
  /// **'En curso: {played} de {matches} combates'**
  String resultsStateLive(int played, int matches);

  /// No description provided for @resultsStateTodo.
  ///
  /// In es, this message translates to:
  /// **'Por empezar'**
  String get resultsStateTodo;

  /// No description provided for @resultsProvisional.
  ///
  /// In es, this message translates to:
  /// **'Provisional: puede cambiar'**
  String get resultsProvisional;

  /// No description provided for @resultsNotStarted.
  ///
  /// In es, this message translates to:
  /// **'Todavía no ha disputado ningún combate.'**
  String get resultsNotStarted;

  /// No description provided for @resultsTieDecide.
  ///
  /// In es, this message translates to:
  /// **'{names} siguen empatados tras los desempates. Elige quién queda {place}.º.'**
  String resultsTieDecide(String names, int place);

  /// No description provided for @resultsTieMatch.
  ///
  /// In es, this message translates to:
  /// **'{names} empatan por el {place}.º puesto. Se desempata con un combate entre ellos en el mismo tapiz.'**
  String resultsTieMatch(String names, int place);

  /// No description provided for @tieAlertMatchTitle.
  ///
  /// In es, this message translates to:
  /// **'Falta el combate de desempate'**
  String get tieAlertMatchTitle;

  /// No description provided for @tieAlertPlace.
  ///
  /// In es, this message translates to:
  /// **'{group}: el {place}.º puesto está sin decidir.'**
  String tieAlertPlace(String group, int place);

  /// No description provided for @tieAlertWaits.
  ///
  /// In es, this message translates to:
  /// **'{names}. Las medallas del grupo esperan.'**
  String tieAlertWaits(String names);

  /// No description provided for @tieAlertDecide.
  ///
  /// In es, this message translates to:
  /// **'Decidir ahora'**
  String get tieAlertDecide;

  /// No description provided for @tieDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Empate en el Grupo {number}'**
  String tieDialogTitle(int number);

  /// No description provided for @tieDialogLater.
  ///
  /// In es, this message translates to:
  /// **'Decidir después'**
  String get tieDialogLater;

  /// No description provided for @tiesWaiting.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 empate por decidir} other{{count} empates por decidir}}'**
  String tiesWaiting(int count);

  /// No description provided for @resultsTieDecideAction.
  ///
  /// In es, this message translates to:
  /// **'Decidir el {place}.º puesto'**
  String resultsTieDecideAction(int place);

  /// No description provided for @resultsNoGroupsTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay grupos'**
  String get resultsNoGroupsTitle;

  /// No description provided for @resultsNoGroupsBody.
  ///
  /// In es, this message translates to:
  /// **'Los resultados salen aquí en cuanto se crean los grupos y se disputa el primer combate.'**
  String get resultsNoGroupsBody;

  /// No description provided for @resultsNoGroupsAction.
  ///
  /// In es, this message translates to:
  /// **'Crear grupos'**
  String get resultsNoGroupsAction;

  /// No description provided for @matManagerTitle.
  ///
  /// In es, this message translates to:
  /// **'Encargado del tapiz {mat}'**
  String matManagerTitle(int mat);

  /// No description provided for @matManagerHint.
  ///
  /// In es, this message translates to:
  /// **'Quien lo lleve entra en la pantalla del tapiz y puntúa sus combates.'**
  String get matManagerHint;

  /// No description provided for @matManagerHere.
  ///
  /// In es, this message translates to:
  /// **'Lleva este tapiz ahora'**
  String get matManagerHere;

  /// No description provided for @matManagerFree.
  ///
  /// In es, this message translates to:
  /// **'{user}. Sin tapiz'**
  String matManagerFree(String user);

  /// No description provided for @matManagerUser.
  ///
  /// In es, this message translates to:
  /// **'Usuario: {user}'**
  String matManagerUser(String user);

  /// No description provided for @matManagerNoName.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre puesto'**
  String get matManagerNoName;

  /// No description provided for @matManagerElsewhere.
  ///
  /// In es, this message translates to:
  /// **'Lleva el tapiz {mat}: se quedaría sin encargado'**
  String matManagerElsewhere(int mat);

  /// No description provided for @matManagerNoneHint.
  ///
  /// In es, this message translates to:
  /// **'Nadie puede puntuar en este tapiz hasta que elijas a alguien'**
  String get matManagerNoneHint;

  /// No description provided for @addMatTitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir el tapiz {mat}'**
  String addMatTitle(int mat);

  /// No description provided for @addMatHint.
  ///
  /// In es, this message translates to:
  /// **'Se añade al final. ¿Quién lo llevará?'**
  String get addMatHint;

  /// No description provided for @addMatLater.
  ///
  /// In es, this message translates to:
  /// **'Lo decido después'**
  String get addMatLater;

  /// No description provided for @addMatLaterHint.
  ///
  /// In es, this message translates to:
  /// **'El tapiz se añade sin encargado'**
  String get addMatLaterHint;

  /// No description provided for @matQrTitle.
  ///
  /// In es, this message translates to:
  /// **'¿No tiene cuenta en Brackety?'**
  String get matQrTitle;

  /// No description provided for @matQrHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe su nombre y que escanee el QR con su móvil. Entra solo en este evento.'**
  String get matQrHint;

  /// No description provided for @matQrNameExample.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo, Marta Gil'**
  String get matQrNameExample;

  /// No description provided for @matQrCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear acceso por QR'**
  String get matQrCreate;

  /// No description provided for @matQrShort.
  ///
  /// In es, this message translates to:
  /// **'QR'**
  String get matQrShort;

  /// No description provided for @matManagerNone.
  ///
  /// In es, this message translates to:
  /// **'Sin encargado'**
  String get matManagerNone;

  /// No description provided for @importStepTemplate.
  ///
  /// In es, this message translates to:
  /// **'Plantilla'**
  String get importStepTemplate;

  /// No description provided for @importStepUpload.
  ///
  /// In es, this message translates to:
  /// **'Subir'**
  String get importStepUpload;

  /// No description provided for @importStepReview.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get importStepReview;

  /// No description provided for @importStepOf.
  ///
  /// In es, this message translates to:
  /// **'Paso {step} de {total}: {name}'**
  String importStepOf(int step, int total, String name);

  /// No description provided for @importTemplateTitle.
  ///
  /// In es, this message translates to:
  /// **'Rellena la plantilla'**
  String get importTemplateTitle;

  /// No description provided for @importTemplateBody.
  ///
  /// In es, this message translates to:
  /// **'Una fila por alumno. Rellénala con tu hoja de cálculo y guárdala como CSV, separado por punto y coma.'**
  String get importTemplateBody;

  /// No description provided for @importColColumn.
  ///
  /// In es, this message translates to:
  /// **'Columna'**
  String get importColColumn;

  /// No description provided for @importColWhat.
  ///
  /// In es, this message translates to:
  /// **'Qué poner'**
  String get importColWhat;

  /// No description provided for @importColExample.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo'**
  String get importColExample;

  /// No description provided for @importColRequired.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get importColRequired;

  /// No description provided for @importColBirth.
  ///
  /// In es, this message translates to:
  /// **'Día/mes/año. Obligatorio'**
  String get importColBirth;

  /// No description provided for @importColSex.
  ///
  /// In es, this message translates to:
  /// **'Mujer u Hombre (vale M, H o F)'**
  String get importColSex;

  /// No description provided for @importColIfAsked.
  ///
  /// In es, this message translates to:
  /// **'Si el evento lo pide'**
  String get importColIfAsked;

  /// No description provided for @importColWeight.
  ///
  /// In es, this message translates to:
  /// **'Si el evento lo pide. Con coma o punto'**
  String get importColWeight;

  /// No description provided for @importColCategory.
  ///
  /// In es, this message translates to:
  /// **'Opcional: sin ella, la de su edad'**
  String get importColCategory;

  /// No description provided for @importColFirstNameExample.
  ///
  /// In es, this message translates to:
  /// **'Lucía'**
  String get importColFirstNameExample;

  /// No description provided for @importColLastNameExample.
  ///
  /// In es, this message translates to:
  /// **'García López'**
  String get importColLastNameExample;

  /// No description provided for @importColSexExample.
  ///
  /// In es, this message translates to:
  /// **'Mujer'**
  String get importColSexExample;

  /// No description provided for @importColCategoryExample.
  ///
  /// In es, this message translates to:
  /// **'8-10 años'**
  String get importColCategoryExample;

  /// No description provided for @importAiTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Tienes la lista en PDF, en una foto o en otro formato?'**
  String get importAiTitle;

  /// No description provided for @importAiBody.
  ///
  /// In es, this message translates to:
  /// **'Puedes pedírselo a la IA que uses. Copia este texto y pégaselo junto con tu lista: te devolverá la plantilla rellena. Revisa el resultado antes de subirlo.'**
  String get importAiBody;

  /// No description provided for @importAiPrompt.
  ///
  /// In es, this message translates to:
  /// **'Convierte la lista de alumnos que te adjunto (PDF, foto, Excel o texto) en un CSV para Brackety.\nUsa esta cabecera exacta, separada por punto y coma:\n{header}\nReglas:\n- Una fila por alumno, en el mismo orden que la lista.\n- fecha_nacimiento en formato dd/mm/aaaa.\n- sexo: Mujer u Hombre. Si la lista no lo dice, déjalo vacío: no lo deduzcas del nombre.\n- estatura_cm en centímetros y peso_kg en kilos con coma decimal (27,5), solo si aparecen.\n- categoria vacía, salvo que la lista la indique.\n- No inventes nada: si falta un dato, deja la celda vacía y avísame al final de qué alumnos faltan datos.\nDevuélveme el CSV en un bloque de texto para copiarlo, sin nada más dentro.'**
  String importAiPrompt(String header);

  /// No description provided for @importAiCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar el texto'**
  String get importAiCopy;

  /// No description provided for @importAiCopied.
  ///
  /// In es, this message translates to:
  /// **'Texto copiado'**
  String get importAiCopied;

  /// No description provided for @importAiPrivacy.
  ///
  /// In es, this message translates to:
  /// **'La lista tiene datos personales, a menudo de menores. Al pegarla en una IA, esos datos llegan a ese servicio: usa solo una que tu club pueda usar con estos datos.'**
  String get importAiPrivacy;

  /// No description provided for @importTemplateDone.
  ///
  /// In es, this message translates to:
  /// **'Ya la tengo rellena'**
  String get importTemplateDone;

  /// No description provided for @liveSharedTitle.
  ///
  /// In es, this message translates to:
  /// **'Combates repartidos'**
  String get liveSharedTitle;

  /// No description provided for @liveSharedLeft.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Todos disputados} =1{Queda 1 combate: lo coge el primer tapiz libre} other{Quedan {count} combates: los coge el primer tapiz libre}}'**
  String liveSharedLeft(int count);

  /// No description provided for @errorMatsShared.
  ///
  /// In es, this message translates to:
  /// **'Esta categoría reparte sus combates entre los tapices libres: sus grupos no eligen tapiz.'**
  String get errorMatsShared;

  /// No description provided for @errorNoTiebreakDue.
  ///
  /// In es, this message translates to:
  /// **'Ningún empate de este grupo espera un combate de desempate.'**
  String get errorNoTiebreakDue;

  /// No description provided for @importPickCsv.
  ///
  /// In es, this message translates to:
  /// **'Elegir el CSV'**
  String get importPickCsv;

  /// No description provided for @importCsvBody.
  ///
  /// In es, this message translates to:
  /// **'Rellena la plantilla y guárdala como CSV (en Excel: Archivo > Guardar como > CSV). Se lee en este dispositivo y no se envía nada hasta revisar.'**
  String get importCsvBody;

  /// No description provided for @importCsvRead.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 alumno leído de {file}} other{{count} alumnos leídos de {file}}}'**
  String importCsvRead(int count, String file);

  /// No description provided for @importCsvErrors.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Corrige esta línea del archivo y vuelve a elegirlo:} other{Corrige estas {count} líneas del archivo y vuelve a elegirlo:}}'**
  String importCsvErrors(int count);

  /// No description provided for @importCsvLine.
  ///
  /// In es, this message translates to:
  /// **'Línea {line}: {problem}'**
  String importCsvLine(int line, String problem);

  /// No description provided for @importCsvEmpty.
  ///
  /// In es, this message translates to:
  /// **'el archivo está vacío'**
  String get importCsvEmpty;

  /// No description provided for @importCsvHeader.
  ///
  /// In es, this message translates to:
  /// **'la primera fila no es la de la plantilla ({header})'**
  String importCsvHeader(String header);

  /// No description provided for @importCsvExtra.
  ///
  /// In es, this message translates to:
  /// **'tiene más columnas que la plantilla'**
  String get importCsvExtra;

  /// No description provided for @importCsvSex.
  ///
  /// In es, this message translates to:
  /// **'sexo «{value}»: escribe Mujer u Hombre'**
  String importCsvSex(String value);

  /// No description provided for @importCsvHeight.
  ///
  /// In es, this message translates to:
  /// **'estatura «{value}»: centímetros sin decimales, como 128'**
  String importCsvHeight(String value);

  /// No description provided for @importCsvWeight.
  ///
  /// In es, this message translates to:
  /// **'peso «{value}»: kilos con coma, como 27,5'**
  String importCsvWeight(String value);

  /// No description provided for @importReview.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Revisar 1 alumno} other{Revisar {count} alumnos}}'**
  String importReview(int count);

  /// No description provided for @importCheckError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido comprobar la lista. Inténtalo de nuevo.'**
  String get importCheckError;

  /// No description provided for @entriesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 inscrito} other{{count} inscritos}}'**
  String entriesCount(int count);

  /// No description provided for @entriesSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre'**
  String get entriesSearch;

  /// No description provided for @entriesRegister.
  ///
  /// In es, this message translates to:
  /// **'Inscribir'**
  String get entriesRegister;

  /// No description provided for @entriesMore.
  ///
  /// In es, this message translates to:
  /// **'Más acciones'**
  String get entriesMore;

  /// No description provided for @entriesImportCsv.
  ///
  /// In es, this message translates to:
  /// **'Importar desde CSV'**
  String get entriesImportCsv;

  /// No description provided for @entriesExport.
  ///
  /// In es, this message translates to:
  /// **'Exportar inscripciones'**
  String get entriesExport;

  /// No description provided for @entriesAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get entriesAll;

  /// No description provided for @entriesUngrouped.
  ///
  /// In es, this message translates to:
  /// **'Sin grupo'**
  String get entriesUngrouped;

  /// No description provided for @entriesMissing.
  ///
  /// In es, this message translates to:
  /// **'Faltan datos'**
  String get entriesMissing;

  /// No description provided for @entriesAnyCategory.
  ///
  /// In es, this message translates to:
  /// **'Todas las categorías'**
  String get entriesAnyCategory;

  /// No description provided for @entriesAnyClub.
  ///
  /// In es, this message translates to:
  /// **'Todos los clubes'**
  String get entriesAnyClub;

  /// No description provided for @entriesNoMatch.
  ///
  /// In es, this message translates to:
  /// **'Nadie coincide con la búsqueda o los filtros.'**
  String get entriesNoMatch;

  /// No description provided for @entriesPick.
  ///
  /// In es, this message translates to:
  /// **'Elige a alguien de la lista para ver sus datos.'**
  String get entriesPick;

  /// No description provided for @entriesNoHeight.
  ///
  /// In es, this message translates to:
  /// **'Falta estatura'**
  String get entriesNoHeight;

  /// No description provided for @entriesNoWeight.
  ///
  /// In es, this message translates to:
  /// **'Falta peso'**
  String get entriesNoWeight;

  /// No description provided for @entriesAge.
  ///
  /// In es, this message translates to:
  /// **'{age} años'**
  String entriesAge(int age);

  /// No description provided for @entriesBirth.
  ///
  /// In es, this message translates to:
  /// **'Nacimiento'**
  String get entriesBirth;

  /// No description provided for @entriesHeight.
  ///
  /// In es, this message translates to:
  /// **'Estatura'**
  String get entriesHeight;

  /// No description provided for @entriesGroup.
  ///
  /// In es, this message translates to:
  /// **'Grupo'**
  String get entriesGroup;

  /// No description provided for @entriesEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar datos'**
  String get entriesEdit;

  /// No description provided for @entriesDelete.
  ///
  /// In es, this message translates to:
  /// **'Quitar inscripción'**
  String get entriesDelete;

  /// No description provided for @entriesDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Se borra su inscripción en este evento. No se puede deshacer.'**
  String get entriesDeleteBody;

  /// No description provided for @entryStepPerson.
  ///
  /// In es, this message translates to:
  /// **'Persona'**
  String get entryStepPerson;

  /// No description provided for @entryStepCompetition.
  ///
  /// In es, this message translates to:
  /// **'Competición'**
  String get entryStepCompetition;

  /// No description provided for @entryStepConfirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get entryStepConfirm;

  /// No description provided for @entryNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get entryNext;

  /// No description provided for @entryBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get entryBack;

  /// No description provided for @entryByAge.
  ///
  /// In es, this message translates to:
  /// **'Por edad le toca {category}.'**
  String entryByAge(String category);

  /// No description provided for @entryNoAgeCategory.
  ///
  /// In es, this message translates to:
  /// **'Ninguna categoría cubre su edad: elige una a mano.'**
  String get entryNoAgeCategory;

  /// No description provided for @entryConsent.
  ///
  /// In es, this message translates to:
  /// **'La persona inscrita (o su madre, padre o tutor si es menor) conoce la {privacy} de Brackety y acepta que sus datos se guarden para gestionar el evento.'**
  String entryConsent(String privacy);

  /// No description provided for @entryConsentRequired.
  ///
  /// In es, this message translates to:
  /// **'Marca la casilla para inscribir.'**
  String get entryConsentRequired;

  /// No description provided for @testRulebookHint.
  ///
  /// In es, this message translates to:
  /// **'Solo para esta prueba. Si no subes ninguno, el encargado ve el reglamento general.'**
  String get testRulebookHint;

  /// No description provided for @testRestTitle.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get testRestTitle;

  /// No description provided for @testRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso mínimo (segundos)'**
  String get testRest;

  /// No description provided for @testRestHint.
  ///
  /// In es, this message translates to:
  /// **'El del evento son {seconds} s. Se puede cambiar aunque ya haya enfrentamientos jugados.'**
  String testRestHint(int seconds);

  /// No description provided for @testRestInvalid.
  ///
  /// In es, this message translates to:
  /// **'Entre 0 y 600 segundos'**
  String get testRestInvalid;

  /// No description provided for @testWarningsTitle.
  ///
  /// In es, this message translates to:
  /// **'Advertencias'**
  String get testWarningsTitle;

  /// No description provided for @testOwnReasons.
  ///
  /// In es, this message translates to:
  /// **'Propios de esta prueba'**
  String get testOwnReasons;

  /// No description provided for @testOwnReasonsOn.
  ///
  /// In es, this message translates to:
  /// **'Una lista solo para esta prueba.'**
  String get testOwnReasonsOn;

  /// No description provided for @testOwnReasonsOff.
  ///
  /// In es, this message translates to:
  /// **'Los del evento, arriba en Pruebas.'**
  String get testOwnReasonsOff;

  /// No description provided for @testReasons.
  ///
  /// In es, this message translates to:
  /// **'Motivos'**
  String get testReasons;

  /// No description provided for @testRulebookTitle.
  ///
  /// In es, this message translates to:
  /// **'Reglamento de la prueba'**
  String get testRulebookTitle;

  /// No description provided for @testRulebookAfterSave.
  ///
  /// In es, this message translates to:
  /// **'Guarda la prueba para poder subir su reglamento.'**
  String get testRulebookAfterSave;

  /// No description provided for @rulebookNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora en tu tapiz'**
  String get rulebookNow;

  /// No description provided for @rulebookGeneral.
  ///
  /// In es, this message translates to:
  /// **'Reglamento general'**
  String get rulebookGeneral;

  /// No description provided for @rulebookGeneralHint.
  ///
  /// In es, this message translates to:
  /// **'Para las pruebas sin reglamento propio'**
  String get rulebookGeneralHint;

  /// No description provided for @rulebookLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando el reglamento…'**
  String get rulebookLoading;

  /// No description provided for @rulebookRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get rulebookRetry;

  /// No description provided for @rulebookUnreadable.
  ///
  /// In es, this message translates to:
  /// **'Este PDF no se puede mostrar'**
  String get rulebookUnreadable;

  /// No description provided for @rulebookUnreadableHint.
  ///
  /// In es, this message translates to:
  /// **'El archivo está dañado o protegido. Puedes descargarlo y abrirlo con otra app.'**
  String get rulebookUnreadableHint;

  /// No description provided for @rulebookDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar PDF'**
  String get rulebookDownload;

  /// No description provided for @rulebookFullScreen.
  ///
  /// In es, this message translates to:
  /// **'Abrir a pantalla completa'**
  String get rulebookFullScreen;

  /// No description provided for @rulebookClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar el reglamento'**
  String get rulebookClose;

  /// No description provided for @rulebookSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar en el reglamento'**
  String get rulebookSearch;

  /// No description provided for @rulebookSearchClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar búsqueda'**
  String get rulebookSearchClose;

  /// No description provided for @rulebookPrevMatch.
  ///
  /// In es, this message translates to:
  /// **'Resultado anterior'**
  String get rulebookPrevMatch;

  /// No description provided for @rulebookNextMatch.
  ///
  /// In es, this message translates to:
  /// **'Resultado siguiente'**
  String get rulebookNextMatch;

  /// No description provided for @rulebookNoMatches.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get rulebookNoMatches;

  /// No description provided for @rulebookPage.
  ///
  /// In es, this message translates to:
  /// **'Página {page} de {count}'**
  String rulebookPage(int page, int count);

  /// No description provided for @rulebookZoomIn.
  ///
  /// In es, this message translates to:
  /// **'Ampliar'**
  String get rulebookZoomIn;

  /// No description provided for @rulebookZoomOut.
  ///
  /// In es, this message translates to:
  /// **'Reducir'**
  String get rulebookZoomOut;

  /// No description provided for @rulebookFitWidth.
  ///
  /// In es, this message translates to:
  /// **'Ajustar al ancho'**
  String get rulebookFitWidth;

  /// No description provided for @rulebookOutline.
  ///
  /// In es, this message translates to:
  /// **'Índice'**
  String get rulebookOutline;

  /// No description provided for @rulebookMore.
  ///
  /// In es, this message translates to:
  /// **'Más opciones del reglamento'**
  String get rulebookMore;

  /// No description provided for @rulebookMatches.
  ///
  /// In es, this message translates to:
  /// **'{current} de {total}'**
  String rulebookMatches(int current, int total);

  /// No description provided for @groupCreatedTitle.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number} creado'**
  String groupCreatedTitle(int number);

  /// No description provided for @groupCreatedPeople.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 integrante} other{{count} integrantes}}'**
  String groupCreatedPeople(int count);

  /// No description provided for @groupWaiting.
  ///
  /// In es, this message translates to:
  /// **'Por enviar'**
  String get groupWaiting;

  /// No description provided for @waitingGroupsTitle.
  ///
  /// In es, this message translates to:
  /// **'Por enviar'**
  String get waitingGroupsTitle;

  /// No description provided for @waitingGroupsCount.
  ///
  /// In es, this message translates to:
  /// **'Por enviar: {count}'**
  String waitingGroupsCount(int count);

  /// No description provided for @waitingGroupsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay grupos por enviar'**
  String get waitingGroupsEmpty;

  /// No description provided for @waitingGroupsEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Los grupos que crees esperan aquí hasta que los envíes a un tapiz.'**
  String get waitingGroupsEmptyBody;

  /// No description provided for @waitingSharesMats.
  ///
  /// In es, this message translates to:
  /// **'Sus combates irán a los tapices libres.'**
  String get waitingSharesMats;

  /// No description provided for @sendGroup.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get sendGroup;

  /// No description provided for @sendGroupToMat.
  ///
  /// In es, this message translates to:
  /// **'Enviar al tapiz {number}'**
  String sendGroupToMat(int number);

  /// No description provided for @sendGroupsTo.
  ///
  /// In es, this message translates to:
  /// **'Enviar a:'**
  String get sendGroupsTo;

  /// No description provided for @sendAllGroups.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Enviar el grupo} other{Enviar los {count} grupos}}'**
  String sendAllGroups(int count);

  /// No description provided for @groupSentTo.
  ///
  /// In es, this message translates to:
  /// **'Grupo {number} · {mat}'**
  String groupSentTo(int number, String mat);

  /// No description provided for @sendGroupsOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: no se ha enviado ningún grupo.'**
  String get sendGroupsOffline;

  /// No description provided for @sendGroupsError.
  ///
  /// In es, this message translates to:
  /// **'No se han podido enviar los grupos.'**
  String get sendGroupsError;

  /// No description provided for @errorGroupAlreadySent.
  ///
  /// In es, this message translates to:
  /// **'Alguno de esos grupos ya está en un tapiz. La lista se ha actualizado.'**
  String get errorGroupAlreadySent;

  /// No description provided for @groupCreatedWaits.
  ///
  /// In es, this message translates to:
  /// **'Espera en «Por enviar» hasta que lo mandes a un tapiz'**
  String get groupCreatedWaits;

  /// No description provided for @phaseFinishWaitingGroups.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Queda 1 grupo sin enviar a ningún tapiz.} other{Quedan {count} grupos sin enviar a ningún tapiz.}}'**
  String phaseFinishWaitingGroups(int count);

  /// No description provided for @groupCreatedLeft.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Queda 1 sin grupo en {category}.} other{Quedan {count} sin grupo en {category}.}}'**
  String groupCreatedLeft(int count, String category);

  /// No description provided for @groupCreatedAllDone.
  ///
  /// In es, this message translates to:
  /// **'Todos los de {category} tienen grupo.'**
  String groupCreatedAllDone(String category);

  /// No description provided for @groupCreatedNext.
  ///
  /// In es, this message translates to:
  /// **'Crear el siguiente grupo'**
  String get groupCreatedNext;

  /// No description provided for @groupCreatedOtherCategory.
  ///
  /// In es, this message translates to:
  /// **'Ir a otra categoría'**
  String get groupCreatedOtherCategory;

  /// No description provided for @clubMatLive.
  ///
  /// In es, this message translates to:
  /// **'En directo'**
  String get clubMatLive;

  /// No description provided for @clubMatWatchFull.
  ///
  /// In es, this message translates to:
  /// **'Ver en pantalla completa'**
  String get clubMatWatchFull;

  /// No description provided for @clubMatWaiting.
  ///
  /// In es, this message translates to:
  /// **'Esperando combate'**
  String get clubMatWaiting;

  /// No description provided for @clubMatWaitingBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando el encargado empiece el siguiente, lo verás aquí en directo.'**
  String get clubMatWaitingBody;

  /// No description provided for @clubMatLastFinished.
  ///
  /// In es, this message translates to:
  /// **'Último acabado a las {time}'**
  String clubMatLastFinished(String time);

  /// No description provided for @clubMatDone.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {number} acabado'**
  String clubMatDone(int number);

  /// No description provided for @clubMatDoneBody.
  ///
  /// In es, this message translates to:
  /// **'El último acabó a las {time}.'**
  String clubMatDoneBody(String time);

  /// No description provided for @standingsTiesTitle.
  ///
  /// In es, this message translates to:
  /// **'Empate por decidir ({count})'**
  String standingsTiesTitle(int count);

  /// No description provided for @standingsInPlayTitle.
  ///
  /// In es, this message translates to:
  /// **'En juego ({count})'**
  String standingsInPlayTitle(int count);

  /// No description provided for @standingsDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'Acabados ({count})'**
  String standingsDoneTitle(int count);

  /// No description provided for @standingsAllDone.
  ///
  /// In es, this message translates to:
  /// **'Todos los grupos del Tapiz {mat} han acabado'**
  String standingsAllDone(int mat);

  /// No description provided for @standingsAllDoneBody.
  ///
  /// In es, this message translates to:
  /// **'Están en «Acabados», plegados. Ábrelo para ver cada podio.'**
  String get standingsAllDoneBody;

  /// No description provided for @watchLatest.
  ///
  /// In es, this message translates to:
  /// **'Lo último'**
  String get watchLatest;

  /// No description provided for @watchWaitingNext.
  ///
  /// In es, this message translates to:
  /// **'Esperando el siguiente combate del {mat}. Te avisamos aquí al empezar.'**
  String watchWaitingNext(String mat);

  /// No description provided for @watchNewMatch.
  ///
  /// In es, this message translates to:
  /// **'Ha empezado otro combate en el {mat}'**
  String watchNewMatch(String mat);

  /// No description provided for @watchNewMatchWho.
  ///
  /// In es, this message translates to:
  /// **'Grupo {group}: {red} contra {blue}'**
  String watchNewMatchWho(int group, String red, String blue);

  /// No description provided for @watchNewMatchOpen.
  ///
  /// In es, this message translates to:
  /// **'Ver el nuevo combate'**
  String get watchNewMatchOpen;

  /// No description provided for @watchStayHere.
  ///
  /// In es, this message translates to:
  /// **'Quedarme aquí'**
  String get watchStayHere;

  /// No description provided for @notFoundTitle.
  ///
  /// In es, this message translates to:
  /// **'Esta página no existe'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In es, this message translates to:
  /// **'La dirección {path} no lleva a ninguna pantalla. Puede que el enlace esté mal copiado o que la pantalla haya cambiado de sitio.'**
  String notFoundBody(String path);

  /// No description provided for @notFoundToEvents.
  ///
  /// In es, this message translates to:
  /// **'Ir a Mis eventos'**
  String get notFoundToEvents;

  /// No description provided for @notFoundToStart.
  ///
  /// In es, this message translates to:
  /// **'Ir al inicio'**
  String get notFoundToStart;

  /// No description provided for @setupLess.
  ///
  /// In es, this message translates to:
  /// **'Menos: {label}'**
  String setupLess(String label);

  /// No description provided for @setupMore.
  ///
  /// In es, this message translates to:
  /// **'Más: {label}'**
  String setupMore(String label);

  /// No description provided for @setupNoDate.
  ///
  /// In es, this message translates to:
  /// **'sin fecha'**
  String get setupNoDate;

  /// No description provided for @setupClearDate.
  ///
  /// In es, this message translates to:
  /// **'Quitar la fecha'**
  String get setupClearDate;

  /// No description provided for @sportPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige el deporte'**
  String get sportPickerTitle;

  /// No description provided for @sportPickerChoose.
  ///
  /// In es, this message translates to:
  /// **'Elige un deporte'**
  String get sportPickerChoose;

  /// No description provided for @sportPickerSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar deporte por nombre'**
  String get sportPickerSearch;

  /// No description provided for @sportPickerFilters.
  ///
  /// In es, this message translates to:
  /// **'Filtros · próximamente'**
  String get sportPickerFilters;

  /// No description provided for @sportPickerCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 deporte} other{{count} deportes}}'**
  String sportPickerCount(int count);

  /// No description provided for @sportPickerSorted.
  ///
  /// In es, this message translates to:
  /// **'A-Z'**
  String get sportPickerSorted;

  /// No description provided for @sportPickerRules.
  ///
  /// In es, this message translates to:
  /// **'Con sus reglas de partida'**
  String get sportPickerRules;

  /// No description provided for @sportPickerEmpty.
  ///
  /// In es, this message translates to:
  /// **'Ningún deporte con ese nombre.'**
  String get sportPickerEmpty;

  /// No description provided for @sportPickerMissingTitle.
  ///
  /// In es, this message translates to:
  /// **'¿No está tu deporte?'**
  String get sportPickerMissingTitle;

  /// No description provided for @sportPickerMissingBody.
  ///
  /// In es, this message translates to:
  /// **'Créalo con sus reglas y úsalo en tus eventos.'**
  String get sportPickerMissingBody;

  /// No description provided for @sportPickerCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear deporte'**
  String get sportPickerCreate;

  /// No description provided for @sportPickerName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del deporte'**
  String get sportPickerName;

  /// No description provided for @errorSportNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay un deporte con ese nombre.'**
  String get errorSportNameTaken;

  /// No description provided for @errorSportLimit.
  ///
  /// In es, this message translates to:
  /// **'Has llegado al máximo de deportes propios.'**
  String get errorSportLimit;

  /// No description provided for @eventSeveralSports.
  ///
  /// In es, this message translates to:
  /// **'Varios deportes dentro del mismo evento'**
  String get eventSeveralSports;

  /// No description provided for @eventSeveralSportsHint.
  ///
  /// In es, this message translates to:
  /// **'Se puede cambiar mientras no haya grupos.'**
  String get eventSeveralSportsHint;

  /// No description provided for @errorSportsModeLocked.
  ///
  /// In es, this message translates to:
  /// **'Con grupos hechos ya no se puede cambiar si el evento tiene uno o varios deportes.'**
  String get errorSportsModeLocked;

  /// No description provided for @errorSportsModeOff.
  ///
  /// In es, this message translates to:
  /// **'Activa «Varios deportes dentro del mismo evento» para elegir un deporte en cada prueba.'**
  String get errorSportsModeOff;

  /// No description provided for @testLadderRow.
  ///
  /// In es, this message translates to:
  /// **'{n}.ª advertencia'**
  String testLadderRow(int n);

  /// No description provided for @testLadderRowDisqualifies.
  ///
  /// In es, this message translates to:
  /// **'{n}.ª advertencia: descalifica'**
  String testLadderRowDisqualifies(int n);

  /// No description provided for @testLadderGives.
  ///
  /// In es, this message translates to:
  /// **'El rival suma'**
  String get testLadderGives;

  /// No description provided for @testLadderAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir advertencia'**
  String get testLadderAdd;

  /// No description provided for @testLadderRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar la última'**
  String get testLadderRemove;

  /// No description provided for @testLadderLastDisqualifies.
  ///
  /// In es, this message translates to:
  /// **'La última descalifica'**
  String get testLadderLastDisqualifies;

  /// No description provided for @testLadderRepeats.
  ///
  /// In es, this message translates to:
  /// **'Después de la última, vuelve a empezar desde la 1.ª.'**
  String get testLadderRepeats;

  /// No description provided for @testLadderStepNone.
  ///
  /// In es, this message translates to:
  /// **'la {n}.ª no da puntos'**
  String testLadderStepNone(int n);

  /// No description provided for @testLadderStep.
  ///
  /// In es, this message translates to:
  /// **'la {n}.ª da {p} al rival'**
  String testLadderStep(int n, int p);

  /// No description provided for @testLadderDisqualifies.
  ///
  /// In es, this message translates to:
  /// **'la {n}.ª descalifica'**
  String testLadderDisqualifies(int n);

  /// No description provided for @testLadderSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen: {text}.'**
  String testLadderSummary(String text);

  /// No description provided for @testTiesTitle.
  ///
  /// In es, this message translates to:
  /// **'Empates'**
  String get testTiesTitle;

  /// No description provided for @testOwnTies.
  ///
  /// In es, this message translates to:
  /// **'Esta prueba desempata a su manera'**
  String get testOwnTies;

  /// No description provided for @testOwnTiesOff.
  ///
  /// In es, this message translates to:
  /// **'Como el evento. Una categoría puede tener los suyos.'**
  String get testOwnTiesOff;

  /// No description provided for @testOwnTiesOn.
  ///
  /// In es, this message translates to:
  /// **'Solo para los grupos de esta prueba; si la categoría tiene los suyos, mandan los de la categoría.'**
  String get testOwnTiesOn;

  /// No description provided for @errorTestSportLocked.
  ///
  /// In es, this message translates to:
  /// **'Con enfrentamientos jugados, la prueba no puede cambiar de deporte. Puedes editarla.'**
  String get errorTestSportLocked;

  /// No description provided for @testsGeneralWarnings.
  ///
  /// In es, this message translates to:
  /// **'Advertencias generales'**
  String get testsGeneralWarnings;

  /// No description provided for @setupSport.
  ///
  /// In es, this message translates to:
  /// **'Deporte'**
  String get setupSport;

  /// No description provided for @setupSportNoRules.
  ///
  /// In es, this message translates to:
  /// **'{name} (sin reglas todavía)'**
  String setupSportNoRules(String name);

  /// No description provided for @setupKindTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué vas a organizar?'**
  String get setupKindTitle;

  /// No description provided for @setupKindHint.
  ///
  /// In es, this message translates to:
  /// **'Lo demás se elige en los pasos siguientes; todo se puede cambiar después en Ajustes.'**
  String get setupKindHint;

  /// No description provided for @setupKindLeagueHint.
  ///
  /// In es, this message translates to:
  /// **'Varias fases que suman en una clasificación.'**
  String get setupKindLeagueHint;

  /// No description provided for @setupLeagueTitle.
  ///
  /// In es, this message translates to:
  /// **'La liga'**
  String get setupLeagueTitle;

  /// No description provided for @setupLeagueHint.
  ///
  /// In es, this message translates to:
  /// **'Las fases, sus fechas y deportes van en el paso siguiente.'**
  String get setupLeagueHint;

  /// No description provided for @setupTournamentTitle.
  ///
  /// In es, this message translates to:
  /// **'El torneo'**
  String get setupTournamentTitle;

  /// No description provided for @setupDateTitle.
  ///
  /// In es, this message translates to:
  /// **'Fecha y lugar'**
  String get setupDateTitle;

  /// No description provided for @setupPhaseName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la fase'**
  String get setupPhaseName;

  /// No description provided for @setupDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get setupDate;

  /// No description provided for @setupPlace.
  ///
  /// In es, this message translates to:
  /// **'Lugar'**
  String get setupPlace;

  /// No description provided for @setupOptional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get setupOptional;

  /// No description provided for @setupGlobalStandings.
  ///
  /// In es, this message translates to:
  /// **'Clasificación global'**
  String get setupGlobalStandings;

  /// No description provided for @setupGlobalStandingsHint.
  ///
  /// In es, this message translates to:
  /// **'Además de la de cada categoría, una con todas juntas.'**
  String get setupGlobalStandingsHint;

  /// No description provided for @setupMedals.
  ///
  /// In es, this message translates to:
  /// **'Medallas y empates'**
  String get setupMedals;

  /// No description provided for @setupChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get setupChange;

  /// No description provided for @setupMedalsOwn.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 categoría con medallas propias} other{{count} categorías con medallas propias}}'**
  String setupMedalsOwn(int count);

  /// No description provided for @setupDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho'**
  String get setupDone;

  /// No description provided for @setupMedalsByCategory.
  ///
  /// In es, this message translates to:
  /// **'Categorías con medallas distintas'**
  String get setupMedalsByCategory;

  /// No description provided for @setupMedalsByCategoryHint.
  ///
  /// In es, this message translates to:
  /// **'Por defecto todas dan las mismas medallas.'**
  String get setupMedalsByCategoryHint;

  /// No description provided for @setupMedalsAsEvent.
  ///
  /// In es, this message translates to:
  /// **'Como el evento'**
  String get setupMedalsAsEvent;

  /// No description provided for @setupMatsKnown.
  ///
  /// In es, this message translates to:
  /// **'Ya lo sé'**
  String get setupMatsKnown;

  /// No description provided for @setupMatsOnTheDay.
  ///
  /// In es, this message translates to:
  /// **'Lo decido el día'**
  String get setupMatsOnTheDay;

  /// No description provided for @setupPhasesTitle.
  ///
  /// In es, this message translates to:
  /// **'Fases'**
  String get setupPhasesTitle;

  /// No description provided for @setupPhasesHint.
  ///
  /// In es, this message translates to:
  /// **'Ahora se crea la primera; cada una de las demás se prepara cuando le toque, con lo que ya sepas de ella.'**
  String get setupPhasesHint;

  /// No description provided for @setupSameSport.
  ///
  /// In es, this message translates to:
  /// **'¿Todas las fases del mismo deporte?'**
  String get setupSameSport;

  /// No description provided for @setupFirstPhaseSport.
  ///
  /// In es, this message translates to:
  /// **'Deporte de la Fase 1'**
  String get setupFirstPhaseSport;

  /// No description provided for @setupPhaseCount.
  ///
  /// In es, this message translates to:
  /// **'Número de fases'**
  String get setupPhaseCount;

  /// No description provided for @setupPhaseN.
  ///
  /// In es, this message translates to:
  /// **'Fase {number}'**
  String setupPhaseN(int number);

  /// No description provided for @setupMatsLabel.
  ///
  /// In es, this message translates to:
  /// **'Tapices (opcional)'**
  String get setupMatsLabel;

  /// No description provided for @setupAges.
  ///
  /// In es, this message translates to:
  /// **'De {min} a {max} años'**
  String setupAges(int min, int max);

  /// No description provided for @setupAgesFrom.
  ///
  /// In es, this message translates to:
  /// **'De {min} años en adelante'**
  String setupAgesFrom(int min);

  /// No description provided for @setupCategoriesTitle.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get setupCategoriesTitle;

  /// No description provided for @setupCategoriesHint.
  ///
  /// In es, this message translates to:
  /// **'Solo nombre y edades. Cómo compite cada una (individual o por equipos, grupos, tiempos) lo dice cada prueba.'**
  String get setupCategoriesHint;

  /// No description provided for @setupCategoriesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin categorías todavía: añade al menos una. Si van todos juntos, una de 0 años en adelante.'**
  String get setupCategoriesEmpty;

  /// No description provided for @setupAgesInvalid.
  ///
  /// In es, this message translates to:
  /// **'Edades entre 0 y 120.'**
  String get setupAgesInvalid;

  /// No description provided for @setupCategoryNameTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya hay una categoría con ese nombre.'**
  String get setupCategoryNameTaken;

  /// No description provided for @setupAgesNoTop.
  ///
  /// In es, this message translates to:
  /// **'Vacío: sin tope'**
  String get setupAgesNoTop;

  /// No description provided for @testFormatTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo se compite'**
  String get testFormatTitle;

  /// No description provided for @testFormatTeams.
  ///
  /// In es, this message translates to:
  /// **'Por equipos'**
  String get testFormatTeams;

  /// No description provided for @testTeamSize.
  ///
  /// In es, this message translates to:
  /// **'Personas por equipo'**
  String get testTeamSize;

  /// No description provided for @testGroupsFrom.
  ///
  /// In es, this message translates to:
  /// **'Grupos de, como mínimo'**
  String get testGroupsFrom;

  /// No description provided for @testGroupsTo.
  ///
  /// In es, this message translates to:
  /// **'Grupos de, como máximo'**
  String get testGroupsTo;

  /// No description provided for @testReturnLegHint.
  ///
  /// In es, this message translates to:
  /// **'Todos contra todos dos veces.'**
  String get testReturnLegHint;

  /// No description provided for @testMatsTitle.
  ///
  /// In es, this message translates to:
  /// **'Tapices'**
  String get testMatsTitle;

  /// No description provided for @testMatsOwn.
  ///
  /// In es, this message translates to:
  /// **'Un tapiz por grupo'**
  String get testMatsOwn;

  /// No description provided for @testMatsShared.
  ///
  /// In es, this message translates to:
  /// **'Al primer tapiz libre'**
  String get testMatsShared;

  /// No description provided for @testWildcards.
  ///
  /// In es, this message translates to:
  /// **'Comodines'**
  String get testWildcards;

  /// No description provided for @testWildcardsHint.
  ///
  /// In es, this message translates to:
  /// **'El ayudante puede completar un grupo o un equipo con alguien que ya tiene uno; sus combates no le puntúan. Vale para todo el evento.'**
  String get testWildcardsHint;

  /// No description provided for @testTeamsOf.
  ///
  /// In es, this message translates to:
  /// **'Equipos de {count}'**
  String testTeamsOf(int count);

  /// No description provided for @testNoLimit.
  ///
  /// In es, this message translates to:
  /// **'sin límite'**
  String get testNoLimit;

  /// No description provided for @testPlaysTitle.
  ///
  /// In es, this message translates to:
  /// **'Categorías que la juegan'**
  String get testPlaysTitle;

  /// No description provided for @testPlaysNoCategories.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay categorías: añádelas en su paso.'**
  String get testPlaysNoCategories;

  /// No description provided for @testVariantOf.
  ///
  /// In es, this message translates to:
  /// **'Variante: {summary}'**
  String testVariantOf(String summary);

  /// No description provided for @testVariant.
  ///
  /// In es, this message translates to:
  /// **'Variante'**
  String get testVariant;

  /// No description provided for @testVariantTitle.
  ///
  /// In es, this message translates to:
  /// **'Variante de {category}'**
  String testVariantTitle(String category);

  /// No description provided for @testAsTheTest.
  ///
  /// In es, this message translates to:
  /// **'Como la prueba'**
  String get testAsTheTest;

  /// No description provided for @testVariantEmptyHint.
  ///
  /// In es, this message translates to:
  /// **'Vacío: como la prueba'**
  String get testVariantEmptyHint;

  /// No description provided for @testVariantOwnActions.
  ///
  /// In es, this message translates to:
  /// **'Acciones propias'**
  String get testVariantOwnActions;

  /// No description provided for @setupTemplateTitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir prueba'**
  String get setupTemplateTitle;

  /// No description provided for @setupTemplateHint.
  ///
  /// In es, this message translates to:
  /// **'Empieza con las reglas de un deporte y cámbialas a tu gusto.'**
  String get setupTemplateHint;

  /// No description provided for @setupTemplateNoRules.
  ///
  /// In es, this message translates to:
  /// **'Reglas pendientes: todavía no se puede usar'**
  String get setupTemplateNoRules;

  /// No description provided for @setupTemplateRules.
  ///
  /// In es, this message translates to:
  /// **'{length} por combate, {count, plural, =1{1 acción} other{{count} acciones}}'**
  String setupTemplateRules(String length, int count);

  /// No description provided for @setupCopyFrom.
  ///
  /// In es, this message translates to:
  /// **'Copiar de otro evento o fase'**
  String get setupCopyFrom;

  /// No description provided for @setupCopyFromHint.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo, las pruebas del Trofeo de Navidad.'**
  String get setupCopyFromHint;

  /// No description provided for @setupBlankTest.
  ///
  /// In es, this message translates to:
  /// **'Prueba en blanco'**
  String get setupBlankTest;

  /// No description provided for @setupPointAction.
  ///
  /// In es, this message translates to:
  /// **'Punto'**
  String get setupPointAction;

  /// No description provided for @setupCopyAdd.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Añadir} =1{Añadir 1} other{Añadir {count}}}'**
  String setupCopyAdd(int count);

  /// No description provided for @setupCopyNoEvents.
  ///
  /// In es, this message translates to:
  /// **'No organizas otros eventos todavía.'**
  String get setupCopyNoEvents;

  /// No description provided for @setupCopyNoTests.
  ///
  /// In es, this message translates to:
  /// **'Este evento no tiene pruebas.'**
  String get setupCopyNoTests;

  /// No description provided for @setupTestsTitle.
  ///
  /// In es, this message translates to:
  /// **'Pruebas'**
  String get setupTestsTitle;

  /// No description provided for @setupTestsHint.
  ///
  /// In es, this message translates to:
  /// **'Cada prueba dice sus reglas, cómo compiten sus categorías y la variante de cada una.'**
  String get setupTestsHint;

  /// No description provided for @setupTestsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin pruebas todavía: añade al menos una.'**
  String get setupTestsEmpty;

  /// No description provided for @setupTestsEmptyPhase.
  ///
  /// In es, this message translates to:
  /// **'Sin pruebas propias: puedes traer las de la fase anterior en «Qué se trae» o prepararlas después en Ajustes.'**
  String get setupTestsEmptyPhase;

  /// No description provided for @setupTestPlayedBy.
  ///
  /// In es, this message translates to:
  /// **'La juegan: {categories}'**
  String setupTestPlayedBy(String categories);

  /// No description provided for @setupOrderTitle.
  ///
  /// In es, this message translates to:
  /// **'Orden en cada categoría'**
  String get setupOrderTitle;

  /// No description provided for @setupOrder.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get setupOrder;

  /// No description provided for @presetGroups.
  ///
  /// In es, this message translates to:
  /// **'Creador de grupos'**
  String get presetGroups;

  /// No description provided for @presetMat.
  ///
  /// In es, this message translates to:
  /// **'Encargado de tapiz'**
  String get presetMat;

  /// No description provided for @presetPodiums.
  ///
  /// In es, this message translates to:
  /// **'Entregador de premios'**
  String get presetPodiums;

  /// No description provided for @presetControl.
  ///
  /// In es, this message translates to:
  /// **'Mesa de control'**
  String get presetControl;

  /// No description provided for @presetEntries.
  ///
  /// In es, this message translates to:
  /// **'Inscripción y pesaje'**
  String get presetEntries;

  /// No description provided for @presetView.
  ///
  /// In es, this message translates to:
  /// **'Solo mirar'**
  String get presetView;

  /// No description provided for @personQrTitle.
  ///
  /// In es, this message translates to:
  /// **'Acceso por QR'**
  String get personQrTitle;

  /// No description provided for @personInviteTitle.
  ///
  /// In es, this message translates to:
  /// **'Invitar al equipo'**
  String get personInviteTitle;

  /// No description provided for @personCreateQr.
  ///
  /// In es, this message translates to:
  /// **'Crear QR'**
  String get personCreateQr;

  /// No description provided for @personSendInvite.
  ///
  /// In es, this message translates to:
  /// **'Enviar invitación'**
  String get personSendInvite;

  /// No description provided for @personByEmail.
  ///
  /// In es, this message translates to:
  /// **'Por email'**
  String get personByEmail;

  /// No description provided for @personByQr.
  ///
  /// In es, this message translates to:
  /// **'Por QR'**
  String get personByQr;

  /// No description provided for @personQrHint.
  ///
  /// In es, this message translates to:
  /// **'Para quien no tiene cuenta: entra escaneando el QR y solo vale para esta fase.'**
  String get personQrHint;

  /// No description provided for @personEmailHint.
  ///
  /// In es, this message translates to:
  /// **'Le llega un enlace; entra con su cuenta o la crea.'**
  String get personEmailHint;

  /// No description provided for @personEmail.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get personEmail;

  /// No description provided for @personEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un email válido.'**
  String get personEmailInvalid;

  /// No description provided for @personName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get personName;

  /// No description provided for @personScope.
  ///
  /// In es, this message translates to:
  /// **'Para'**
  String get personScope;

  /// No description provided for @personAllPhases.
  ///
  /// In es, this message translates to:
  /// **'Todas las fases'**
  String get personAllPhases;

  /// No description provided for @personThisPhase.
  ///
  /// In es, this message translates to:
  /// **'Solo esta fase'**
  String get personThisPhase;

  /// No description provided for @personWhatTheyDo.
  ///
  /// In es, this message translates to:
  /// **'Qué puede hacer'**
  String get personWhatTheyDo;

  /// No description provided for @setupTeamTitle.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get setupTeamTitle;

  /// No description provided for @setupTeamHint.
  ///
  /// In es, this message translates to:
  /// **'Ayudantes y encargados: cada uno con lo que puede hacer. Puedes añadirlos después en Ajustes.'**
  String get setupTeamHint;

  /// No description provided for @setupTeamEmpty.
  ///
  /// In es, this message translates to:
  /// **'Nadie todavía. Sin equipo, lo haces todo tú.'**
  String get setupTeamEmpty;

  /// No description provided for @setupTeamQrLater.
  ///
  /// In es, this message translates to:
  /// **'QR al crear'**
  String get setupTeamQrLater;

  /// No description provided for @setupTeamInviteLater.
  ///
  /// In es, this message translates to:
  /// **'Se invita al crear'**
  String get setupTeamInviteLater;

  /// No description provided for @setupRemovePerson.
  ///
  /// In es, this message translates to:
  /// **'Quitar a {name}'**
  String setupRemovePerson(String name);

  /// No description provided for @setupCreateQr.
  ///
  /// In es, this message translates to:
  /// **'Crear acceso por QR'**
  String get setupCreateQr;

  /// No description provided for @setupMatsAsBefore.
  ///
  /// In es, this message translates to:
  /// **'Como la anterior ({count})'**
  String setupMatsAsBefore(int count);

  /// No description provided for @setupMatsOther.
  ///
  /// In es, this message translates to:
  /// **'Otro número'**
  String get setupMatsOther;

  /// No description provided for @setupCarryTitle.
  ///
  /// In es, this message translates to:
  /// **'Qué se trae'**
  String get setupCarryTitle;

  /// No description provided for @setupCarryHint.
  ///
  /// In es, this message translates to:
  /// **'De la fase anterior. Lo que no traigas lo puedes preparar después en Ajustes.'**
  String get setupCarryHint;

  /// No description provided for @setupCarryStaff.
  ///
  /// In es, this message translates to:
  /// **'Equipo y permisos'**
  String get setupCarryStaff;

  /// No description provided for @setupCarryStaffHint.
  ///
  /// In es, this message translates to:
  /// **'Menos quien entró por QR o era solo para esa fase.'**
  String get setupCarryStaffHint;

  /// No description provided for @setupMatsManagersTitle.
  ///
  /// In es, this message translates to:
  /// **'Tapices y encargados'**
  String get setupMatsManagersTitle;

  /// No description provided for @setupMatsManagersHint.
  ///
  /// In es, this message translates to:
  /// **'Cada fase puede tener más o menos tapices. El encargado se puede cambiar luego en Ajustes › Tapices.'**
  String get setupMatsManagersHint;

  /// No description provided for @setupMatAsBefore.
  ///
  /// In es, this message translates to:
  /// **'Como en la fase anterior'**
  String get setupMatAsBefore;

  /// No description provided for @setupMatChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambiado'**
  String get setupMatChanged;

  /// No description provided for @setupMatNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo en esta fase'**
  String get setupMatNew;

  /// No description provided for @setupMatTaken.
  ///
  /// In es, this message translates to:
  /// **'{name} · Tapiz {number}'**
  String setupMatTaken(String name, int number);

  /// No description provided for @setupMatsNoStaff.
  ///
  /// In es, this message translates to:
  /// **'No traes el equipo de la fase anterior, así que aún no hay a quién elegir. Invítalo en Ajustes › Equipo y elige los encargados en Ajustes › Tapices.'**
  String get setupMatsNoStaff;

  /// No description provided for @setupMatsNobodyCan.
  ///
  /// In es, this message translates to:
  /// **'Nadie del equipo que traes puede llevar un tapiz. Dale el permiso «Llevar su tapiz» en Ajustes › Equipo y elige los encargados en Ajustes › Tapices.'**
  String get setupMatsNobodyCan;

  /// No description provided for @setupMatsSummary.
  ///
  /// In es, this message translates to:
  /// **'{mats, plural, =1{1 tapiz} other{{mats} tapices}} · {managed} con encargado'**
  String setupMatsSummary(int mats, int managed);

  /// No description provided for @setupCarryCategories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get setupCarryCategories;

  /// No description provided for @setupCarryCategoriesHint.
  ///
  /// In es, this message translates to:
  /// **'Las mismas en todas las fases. Sin ellas, todos juntos en una.'**
  String get setupCarryCategoriesHint;

  /// No description provided for @setupCarryClubs.
  ///
  /// In es, this message translates to:
  /// **'Clubes'**
  String get setupCarryClubs;

  /// No description provided for @setupCarryClubsHint.
  ///
  /// In es, this message translates to:
  /// **'Los clubes que participan.'**
  String get setupCarryClubsHint;

  /// No description provided for @setupCarryMeasures.
  ///
  /// In es, this message translates to:
  /// **'Peso y estatura'**
  String get setupCarryMeasures;

  /// No description provided for @setupCarryMeasuresHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que se pide de cada inscrito.'**
  String get setupCarryMeasuresHint;

  /// No description provided for @setupCarryTests.
  ///
  /// In es, this message translates to:
  /// **'Pruebas'**
  String get setupCarryTests;

  /// No description provided for @setupCarryTestsHint.
  ///
  /// In es, this message translates to:
  /// **'Apagado por defecto: cada fase prepara las suyas.'**
  String get setupCarryTestsHint;

  /// No description provided for @setupCarryTestsOwn.
  ///
  /// In es, this message translates to:
  /// **'Esta fase ya tiene las suyas.'**
  String get setupCarryTestsOwn;

  /// No description provided for @setupEntriesTitle.
  ///
  /// In es, this message translates to:
  /// **'Inscritos'**
  String get setupEntriesTitle;

  /// No description provided for @setupEntriesAll.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Volver a inscribir a 1 persona} other{Volver a inscribir a las {count}}}'**
  String setupEntriesAll(int count);

  /// No description provided for @setupEntriesAllHint.
  ///
  /// In es, this message translates to:
  /// **'Todos los de la liga, con sus datos de la última fase.'**
  String get setupEntriesAllHint;

  /// No description provided for @setupEntriesSome.
  ///
  /// In es, this message translates to:
  /// **'Elegir a quién'**
  String get setupEntriesSome;

  /// No description provided for @setupEntriesChosen.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Nadie elegido todavía} =1{1 elegida} other{{count} elegidas}}'**
  String setupEntriesChosen(int count);

  /// No description provided for @setupEntriesChoose.
  ///
  /// In es, this message translates to:
  /// **'Elegir a quién'**
  String get setupEntriesChoose;

  /// No description provided for @setupEntriesNone.
  ///
  /// In es, this message translates to:
  /// **'Nadie todavía'**
  String get setupEntriesNone;

  /// No description provided for @setupEntriesNoneHint.
  ///
  /// In es, this message translates to:
  /// **'Se inscriben después desde Inscripciones.'**
  String get setupEntriesNoneHint;

  /// No description provided for @setupEntriesMinors.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Hay 1 menor} other{Hay {count} menores}}: hace falta el consentimiento de sus tutores.'**
  String setupEntriesMinors(int count);

  /// No description provided for @setupEntriesEveryCategory.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get setupEntriesEveryCategory;

  /// No description provided for @setupEntriesMarkVisible.
  ///
  /// In es, this message translates to:
  /// **'Marcar los {count} que se ven'**
  String setupEntriesMarkVisible(int count);

  /// No description provided for @setupEntriesUnmarkVisible.
  ///
  /// In es, this message translates to:
  /// **'Desmarcar los {count} que se ven'**
  String setupEntriesUnmarkVisible(int count);

  /// No description provided for @setupProblemName.
  ///
  /// In es, this message translates to:
  /// **'Falta el nombre.'**
  String get setupProblemName;

  /// No description provided for @setupProblemDate.
  ///
  /// In es, this message translates to:
  /// **'Falta la fecha.'**
  String get setupProblemDate;

  /// No description provided for @setupProblemSport.
  ///
  /// In es, this message translates to:
  /// **'Falta el deporte.'**
  String get setupProblemSport;

  /// No description provided for @setupProblemCategories.
  ///
  /// In es, this message translates to:
  /// **'Falta al menos una categoría.'**
  String get setupProblemCategories;

  /// No description provided for @setupProblemTests.
  ///
  /// In es, this message translates to:
  /// **'Falta al menos una prueba.'**
  String get setupProblemTests;

  /// No description provided for @setupWarnCategoryWithoutTests.
  ///
  /// In es, this message translates to:
  /// **'{category} no juega ninguna prueba.'**
  String setupWarnCategoryWithoutTests(String category);

  /// No description provided for @setupWarnTestWithoutCategories.
  ///
  /// In es, this message translates to:
  /// **'Nadie juega {test}.'**
  String setupWarnTestWithoutCategories(String test);

  /// No description provided for @setupWarnNoMats.
  ///
  /// In es, this message translates to:
  /// **'Sin tapices todavía: los añades en Ajustes antes del día.'**
  String get setupWarnNoMats;

  /// No description provided for @setupReviewTitle.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get setupReviewTitle;

  /// No description provided for @setupReviewHint.
  ///
  /// In es, this message translates to:
  /// **'Todo se puede cambiar después en Ajustes.'**
  String get setupReviewHint;

  /// No description provided for @setupNoName.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get setupNoName;

  /// No description provided for @setupReviewPhases.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 fase} other{{count} fases}}; ahora se crea la primera'**
  String setupReviewPhases(int count);

  /// No description provided for @setupEntriesAllShort.
  ///
  /// In es, this message translates to:
  /// **'Todos los de la liga'**
  String get setupEntriesAllShort;

  /// No description provided for @setupStepKind.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get setupStepKind;

  /// No description provided for @setupStepEvent.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get setupStepEvent;

  /// No description provided for @setupNewLeague.
  ///
  /// In es, this message translates to:
  /// **'Nueva liga'**
  String get setupNewLeague;

  /// No description provided for @setupNewTournament.
  ///
  /// In es, this message translates to:
  /// **'Nuevo torneo'**
  String get setupNewTournament;

  /// No description provided for @setupPreparePhase.
  ///
  /// In es, this message translates to:
  /// **'Preparar la Fase {number}'**
  String setupPreparePhase(int number);

  /// No description provided for @setupDraftSaved.
  ///
  /// In es, this message translates to:
  /// **'Borrador guardado: lo sigues desde Mis eventos.'**
  String get setupDraftSaved;

  /// No description provided for @setupOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: no se ha creado nada. Inténtalo de nuevo cuando vuelva la red.'**
  String get setupOffline;

  /// No description provided for @setupFailed.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido crear: no se ha guardado nada.'**
  String get setupFailed;

  /// No description provided for @setupSaveDraft.
  ///
  /// In es, this message translates to:
  /// **'Guardar borrador y salir'**
  String get setupSaveDraft;

  /// No description provided for @setupCreateTournament.
  ///
  /// In es, this message translates to:
  /// **'Crear torneo'**
  String get setupCreateTournament;

  /// No description provided for @setupPrepare.
  ///
  /// In es, this message translates to:
  /// **'Preparar la fase'**
  String get setupPrepare;

  /// No description provided for @setupNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get setupNext;

  /// No description provided for @setupBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get setupBack;

  /// No description provided for @setupStepOf.
  ///
  /// In es, this message translates to:
  /// **'Paso {number} de {count}: {name}'**
  String setupStepOf(int number, int count, String name);

  /// No description provided for @draftsTitle.
  ///
  /// In es, this message translates to:
  /// **'Borradores'**
  String get draftsTitle;

  /// No description provided for @draftsSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado el {when}'**
  String draftsSaved(String when);

  /// No description provided for @draftsDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar borrador'**
  String get draftsDelete;

  /// No description provided for @draftsDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar el borrador «{title}»? No se puede deshacer.'**
  String draftsDeleteConfirm(String title);

  /// No description provided for @leagueClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la liga'**
  String get leagueClose;

  /// No description provided for @leagueCloseConfirm.
  ///
  /// In es, this message translates to:
  /// **'La liga pasa a Finalizados. Los resultados se pueden seguir corrigiendo, y se puede volver a abrir desde la liga.'**
  String get leagueCloseConfirm;

  /// No description provided for @leagueClosed.
  ///
  /// In es, this message translates to:
  /// **'Liga cerrada: está en Finalizados.'**
  String get leagueClosed;

  /// No description provided for @homeBetweenPhases.
  ///
  /// In es, this message translates to:
  /// **'Entre fases'**
  String get homeBetweenPhases;

  /// No description provided for @homeGoesOnQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Sigue la liga?'**
  String get homeGoesOnQuestion;

  /// No description provided for @homeGoesOnHint.
  ///
  /// In es, this message translates to:
  /// **'Esta liga no dijo cuántas fases tiene. Si sigue, prepara la siguiente; si no, ciérrala y pasará a Finalizados.'**
  String get homeGoesOnHint;

  /// No description provided for @homeGoesOnYes.
  ///
  /// In es, this message translates to:
  /// **'Sí, preparar la Fase {number}'**
  String homeGoesOnYes(int number);

  /// No description provided for @homeGoesOnNo.
  ///
  /// In es, this message translates to:
  /// **'No, cerrar la liga'**
  String get homeGoesOnNo;

  /// No description provided for @homePhaseOverOn.
  ///
  /// In es, this message translates to:
  /// **'Acabada el {date}'**
  String homePhaseOverOn(String date);

  /// No description provided for @homePhaseToPrepare.
  ///
  /// In es, this message translates to:
  /// **'{date} · por preparar'**
  String homePhaseToPrepare(String date);

  /// No description provided for @leaguePlanCount.
  ///
  /// In es, this message translates to:
  /// **'Número de fases'**
  String get leaguePlanCount;

  /// No description provided for @leaguePlanOpenHint.
  ///
  /// In es, this message translates to:
  /// **'Sin número fijo: al acabar cada fase se pregunta si la liga sigue.'**
  String get leaguePlanOpenHint;

  /// No description provided for @leaguePlanToPrepare.
  ///
  /// In es, this message translates to:
  /// **'por preparar'**
  String get leaguePlanToPrepare;

  /// No description provided for @leagueReopen.
  ///
  /// In es, this message translates to:
  /// **'Volver a abrir la liga'**
  String get leagueReopen;

  /// No description provided for @errorDraftTooBig.
  ///
  /// In es, this message translates to:
  /// **'El borrador es demasiado grande para guardarse.'**
  String get errorDraftTooBig;

  /// No description provided for @errorFormatDiffers.
  ///
  /// In es, this message translates to:
  /// **'Una categoría juega dos pruebas con formatos distintos: deja el mismo formato en las dos.'**
  String get errorFormatDiffers;

  /// No description provided for @errorOrderInvalid.
  ///
  /// In es, this message translates to:
  /// **'El orden de las pruebas no coincide con las pruebas de la categoría. Vuelve a abrir el evento y prueba otra vez.'**
  String get errorOrderInvalid;

  /// No description provided for @errorPhasesBelowPlayed.
  ///
  /// In es, this message translates to:
  /// **'La liga ya tiene más fases que ese número.'**
  String get errorPhasesBelowPlayed;

  /// No description provided for @errorPlanInvalid.
  ///
  /// In es, this message translates to:
  /// **'Hay una fase prevista repetida o más allá del número de fases.'**
  String get errorPlanInvalid;

  /// No description provided for @errorStaffEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Falta el email de una persona del equipo.'**
  String get errorStaffEmailRequired;

  /// No description provided for @errorStaffNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Falta el nombre de una persona del equipo con acceso por QR.'**
  String get errorStaffNameRequired;

  /// No description provided for @errorTooManyDrafts.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes 20 borradores: borra alguno para guardar otro.'**
  String get errorTooManyDrafts;

  /// No description provided for @errorUnknownCategory.
  ///
  /// In es, this message translates to:
  /// **'Una de las categorías ya no existe o está repetida. Vuelve a abrir el evento y prueba otra vez.'**
  String get errorUnknownCategory;

  /// No description provided for @settingsRulesInTests.
  ///
  /// In es, this message translates to:
  /// **'Cada prueba tiene su duración, sus puntos y su diferencia: se cambian en Ajustes › Pruebas.'**
  String get settingsRulesInTests;

  /// No description provided for @divisionTitle.
  ///
  /// In es, this message translates to:
  /// **'Dividir por peso o estatura'**
  String get divisionTitle;

  /// No description provided for @divisionHint.
  ///
  /// In es, this message translates to:
  /// **'Como en cualquier arte marcial: una categoría por cada clase dentro de estas edades.'**
  String get divisionHint;

  /// No description provided for @divisionNone.
  ///
  /// In es, this message translates to:
  /// **'No dividir'**
  String get divisionNone;

  /// No description provided for @divisionWeight.
  ///
  /// In es, this message translates to:
  /// **'Por peso'**
  String get divisionWeight;

  /// No description provided for @divisionHeight.
  ///
  /// In es, this message translates to:
  /// **'Por estatura'**
  String get divisionHeight;

  /// No description provided for @divisionLimits.
  ///
  /// In es, this message translates to:
  /// **'Límites en {unit}'**
  String divisionLimits(String unit);

  /// No description provided for @divisionLimitsHint.
  ///
  /// In es, this message translates to:
  /// **'Separados por comas. Ej.: 30, 40, 50'**
  String get divisionLimitsHint;

  /// No description provided for @divisionLimitsInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe números entre 1 y 300, separados por comas.'**
  String get divisionLimitsInvalid;

  /// No description provided for @divisionOver.
  ///
  /// In es, this message translates to:
  /// **'Más de'**
  String get divisionOver;

  /// No description provided for @divisionUpTo.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get divisionUpTo;

  /// No description provided for @divisionOpen.
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get divisionOpen;

  /// No description provided for @divisionEmptyClass.
  ///
  /// In es, this message translates to:
  /// **'«Más de» tiene que ser menor que «Hasta».'**
  String get divisionEmptyClass;

  /// No description provided for @divisionNoLimits.
  ///
  /// In es, this message translates to:
  /// **'Pon al menos un límite o elige «No dividir».'**
  String get divisionNoLimits;

  /// No description provided for @categoryNoTop.
  ///
  /// In es, this message translates to:
  /// **'Sin tope'**
  String get categoryNoTop;

  /// No description provided for @categoryAgesTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya usadas: {ages}'**
  String categoryAgesTaken(String ages);

  /// No description provided for @categoryClash.
  ///
  /// In es, this message translates to:
  /// **'Coincide con «{name}». Cambia las edades o divide por peso o estatura.'**
  String categoryClash(String name);

  /// No description provided for @categoryAddSeveral.
  ///
  /// In es, this message translates to:
  /// **'Añadir {count} categorías'**
  String categoryAddSeveral(int count);

  /// No description provided for @setupSeveralTests.
  ///
  /// In es, this message translates to:
  /// **'Varias pruebas en el evento'**
  String get setupSeveralTests;

  /// No description provided for @setupSeveralTestsHint.
  ///
  /// In es, this message translates to:
  /// **'Por ejemplo, Tambo y Grappling el mismo día. Si no, todas las categorías compiten con las reglas de {sport} y te saltas el paso Pruebas.'**
  String setupSeveralTestsHint(String sport);

  /// No description provided for @setupSportRules.
  ///
  /// In es, this message translates to:
  /// **'Todas las categorías, con las reglas de {sport}. Se cambian después en Ajustes › Pruebas.'**
  String setupSportRules(String sport);

  /// No description provided for @testMoreOptions.
  ///
  /// In es, this message translates to:
  /// **'Más opciones'**
  String get testMoreOptions;

  /// No description provided for @testMoreOptionsHint.
  ///
  /// In es, this message translates to:
  /// **'Grupos, tapices, desempates, descanso, advertencias y reglamento'**
  String get testMoreOptionsHint;

  /// No description provided for @setupCopyPickEvent.
  ///
  /// In es, this message translates to:
  /// **'¿De qué evento o fase?'**
  String get setupCopyPickEvent;

  /// No description provided for @setupCopyPickTests.
  ///
  /// In es, this message translates to:
  /// **'Marca las pruebas que quieres copiar'**
  String get setupCopyPickTests;

  /// No description provided for @setupTemplateBlankHint.
  ///
  /// In es, this message translates to:
  /// **'Pones tú la duración y las acciones que puntúan.'**
  String get setupTemplateBlankHint;

  /// No description provided for @categoryMoreFormat.
  ///
  /// In es, this message translates to:
  /// **'Duración propia, equipos, grupos, tapices y medallas'**
  String get categoryMoreFormat;

  /// No description provided for @categoryMorePodium.
  ///
  /// In es, this message translates to:
  /// **'Medallas y empates propios'**
  String get categoryMorePodium;

  /// No description provided for @settingsMoreHint.
  ///
  /// In es, this message translates to:
  /// **'Equipos, superioridad, descanso mínimo y puntos por asistir'**
  String get settingsMoreHint;

  /// No description provided for @setupMoreHint.
  ///
  /// In es, this message translates to:
  /// **'Medallas, empates, peso y estatura'**
  String get setupMoreHint;

  /// No description provided for @setupSaveDraftShort.
  ///
  /// In es, this message translates to:
  /// **'Guardar borrador'**
  String get setupSaveDraftShort;

  /// No description provided for @presetAdmin.
  ///
  /// In es, this message translates to:
  /// **'Administrador del evento'**
  String get presetAdmin;

  /// No description provided for @presetAdminHint.
  ///
  /// In es, this message translates to:
  /// **'Todo lo del día salvo el personal y reabrir'**
  String get presetAdminHint;

  /// No description provided for @presetMatHint.
  ///
  /// In es, this message translates to:
  /// **'Lleva lo que se juega en su tapiz'**
  String get presetMatHint;

  /// No description provided for @presetGroupsHint.
  ///
  /// In es, this message translates to:
  /// **'Hace grupos y equipos; apunta pesos'**
  String get presetGroupsHint;

  /// No description provided for @presetPodiumsHint.
  ///
  /// In es, this message translates to:
  /// **'Ve y entrega los podios'**
  String get presetPodiumsHint;

  /// No description provided for @presetControlHint.
  ///
  /// In es, this message translates to:
  /// **'Mueve grupos y resuelve revisiones'**
  String get presetControlHint;

  /// No description provided for @presetEntriesHint.
  ///
  /// In es, this message translates to:
  /// **'Da de alta y apunta pesos y estaturas'**
  String get presetEntriesHint;

  /// No description provided for @presetViewHint.
  ///
  /// In es, this message translates to:
  /// **'Ve grupos, tapices y resultados'**
  String get presetViewHint;

  /// No description provided for @presetCustom.
  ///
  /// In es, this message translates to:
  /// **'Personalizado'**
  String get presetCustom;

  /// No description provided for @presetCustomHint.
  ///
  /// In es, this message translates to:
  /// **'Marca tú cada permiso'**
  String get presetCustomHint;

  /// No description provided for @presetLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo de ayudante'**
  String get presetLabel;

  /// No description provided for @presetChoose.
  ///
  /// In es, this message translates to:
  /// **'Elige qué hará'**
  String get presetChoose;

  /// No description provided for @presetNoneYet.
  ///
  /// In es, this message translates to:
  /// **'Elige qué hará para poder continuar. No se marca nada por defecto.'**
  String get presetNoneYet;

  /// No description provided for @presetCan.
  ///
  /// In es, this message translates to:
  /// **'Podrá'**
  String get presetCan;

  /// No description provided for @presetSomethingElse.
  ///
  /// In es, this message translates to:
  /// **'¿Algo distinto? Elige «Personalizado».'**
  String get presetSomethingElse;

  /// No description provided for @permissionsBefore.
  ///
  /// In es, this message translates to:
  /// **'Antes de competir'**
  String get permissionsBefore;

  /// No description provided for @permissionsOnMat.
  ///
  /// In es, this message translates to:
  /// **'En el tapiz'**
  String get permissionsOnMat;

  /// No description provided for @permissionsDesk.
  ///
  /// In es, this message translates to:
  /// **'Mesa del evento'**
  String get permissionsDesk;

  /// No description provided for @permissionsEnd.
  ///
  /// In es, this message translates to:
  /// **'Al terminar'**
  String get permissionsEnd;

  /// No description provided for @permissionsSensitive.
  ///
  /// In es, this message translates to:
  /// **'Datos sensibles'**
  String get permissionsSensitive;

  /// No description provided for @permissionMoveGroupsNeedsMat.
  ///
  /// In es, this message translates to:
  /// **'Primero «Llevar su tapiz»'**
  String get permissionMoveGroupsNeedsMat;

  /// No description provided for @permissionViewIncluded.
  ///
  /// In es, this message translates to:
  /// **'Va incluido con el panel, las revisiones o los podios'**
  String get permissionViewIncluded;

  /// No description provided for @permissionPersonalDataNote.
  ///
  /// In es, this message translates to:
  /// **'Fechas de nacimiento y datos de menores'**
  String get permissionPersonalDataNote;

  /// No description provided for @testChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambia la prueba'**
  String get testChangeTitle;

  /// No description provided for @testChangeWhere.
  ///
  /// In es, this message translates to:
  /// **'Prueba {test} de {tests} · Grupo {group}'**
  String testChangeWhere(int test, int tests, int group);

  /// No description provided for @testChangeSamePairs.
  ///
  /// In es, this message translates to:
  /// **'Las parejas se repiten: es otra prueba, con otras reglas.'**
  String get testChangeSamePairs;

  /// No description provided for @testChangeTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get testChangeTime;

  /// No description provided for @testChangeNoClock.
  ///
  /// In es, this message translates to:
  /// **'Sin tiempo'**
  String get testChangeNoClock;

  /// No description provided for @testChangeWins.
  ///
  /// In es, this message translates to:
  /// **'Gana'**
  String get testChangeWins;

  /// No description provided for @testChangeWinsAt.
  ///
  /// In es, this message translates to:
  /// **'El primero en llegar a {points}'**
  String testChangeWinsAt(int points);

  /// No description provided for @testChangeScores.
  ///
  /// In es, this message translates to:
  /// **'Puntúa'**
  String get testChangeScores;

  /// No description provided for @testChangeStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar {test}'**
  String testChangeStart(String test);

  /// No description provided for @matTestsNow.
  ///
  /// In es, this message translates to:
  /// **'Se juega ahora'**
  String get matTestsNow;

  /// No description provided for @matTestsAllDone.
  ///
  /// In es, this message translates to:
  /// **'Todas las pruebas jugadas'**
  String get matTestsAllDone;

  /// No description provided for @matTestStepDone.
  ///
  /// In es, this message translates to:
  /// **'Hecha: {test}'**
  String matTestStepDone(String test);

  /// No description provided for @matTestStepNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora: {test}'**
  String matTestStepNow(String test);

  /// No description provided for @matTestStepLater.
  ///
  /// In es, this message translates to:
  /// **'Después: {test}'**
  String matTestStepLater(String test);

  /// No description provided for @matTestChanged.
  ///
  /// In es, this message translates to:
  /// **'Ha cambiado la prueba.'**
  String get matTestChanged;

  /// No description provided for @matTestChangedText.
  ///
  /// In es, this message translates to:
  /// **'{category}: ahora se juega {test}. Las parejas se repiten, con otras reglas.'**
  String matTestChangedText(String category, String test);

  /// No description provided for @matTestChangedOk.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get matTestChangedOk;

  /// No description provided for @matNewTestTag.
  ///
  /// In es, this message translates to:
  /// **'Prueba nueva para el grupo {group}'**
  String matNewTestTag(int group);

  /// No description provided for @standingsTapHint.
  ///
  /// In es, this message translates to:
  /// **'Toca a un alumno para ver o poner advertencias y notas fuera de los combates.'**
  String get standingsTapHint;

  /// No description provided for @standingsOffMatchLegend.
  ///
  /// In es, this message translates to:
  /// **'incluye advertencias fuera de combate'**
  String get standingsOffMatchLegend;

  /// No description provided for @standingsNoteLegend.
  ///
  /// In es, this message translates to:
  /// **'tiene nota'**
  String get standingsNoteLegend;

  /// No description provided for @remarksSplit.
  ///
  /// In es, this message translates to:
  /// **'{inMatch} en combate · {offMatch} fuera'**
  String remarksSplit(int inMatch, int offMatch);

  /// No description provided for @remarksSplitMatch.
  ///
  /// In es, this message translates to:
  /// **'{inMatch} en combate'**
  String remarksSplitMatch(int inMatch);

  /// No description provided for @remarksNone.
  ///
  /// In es, this message translates to:
  /// **'ninguna'**
  String get remarksNone;

  /// No description provided for @remarksAddWarning.
  ///
  /// In es, this message translates to:
  /// **'Poner advertencia'**
  String get remarksAddWarning;

  /// No description provided for @remarksAddNote.
  ///
  /// In es, this message translates to:
  /// **'Añadir nota'**
  String get remarksAddNote;

  /// No description provided for @remarksHistory.
  ///
  /// In es, this message translates to:
  /// **'Advertencias y notas'**
  String get remarksHistory;

  /// No description provided for @remarksEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin advertencias ni notas. Las de sus combates también aparecerán aquí.'**
  String get remarksEmpty;

  /// No description provided for @remarksKindWarning.
  ///
  /// In es, this message translates to:
  /// **'Advertencia · fuera de combate'**
  String get remarksKindWarning;

  /// No description provided for @remarksKindNote.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get remarksKindNote;

  /// No description provided for @remarksKindMatch.
  ///
  /// In es, this message translates to:
  /// **'Advertencia · combate {match} · {test}'**
  String remarksKindMatch(int match, String test);

  /// No description provided for @remarksKindMatchNoTest.
  ///
  /// In es, this message translates to:
  /// **'Advertencia · combate {match}'**
  String remarksKindMatchNoTest(int match);

  /// No description provided for @remarksOneHand.
  ///
  /// In es, this message translates to:
  /// **'Advertencia por golpear con una mano'**
  String get remarksOneHand;

  /// No description provided for @remarksFromMatch.
  ///
  /// In es, this message translates to:
  /// **'se quita desde el combate'**
  String get remarksFromMatch;

  /// No description provided for @remarksPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de enviar'**
  String get remarksPending;

  /// No description provided for @remarksRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get remarksRemove;

  /// No description provided for @remarksRemoveWarning.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar esta advertencia? Deja de contar en el desempate; queda quién la quitó y cuándo.'**
  String get remarksRemoveWarning;

  /// No description provided for @remarksRemoveNote.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar esta nota? Queda quién la quitó y cuándo.'**
  String get remarksRemoveNote;

  /// No description provided for @remarksRemoved.
  ///
  /// In es, this message translates to:
  /// **'Quitada'**
  String get remarksRemoved;

  /// No description provided for @remarksWarnTitle.
  ///
  /// In es, this message translates to:
  /// **'Poner advertencia fuera de combate'**
  String get remarksWarnTitle;

  /// No description provided for @remarksWarnHint.
  ///
  /// In es, this message translates to:
  /// **'Vale para todo el grupo, no para una prueba. Cuenta en el desempate «menos advertencias».'**
  String get remarksWarnHint;

  /// No description provided for @remarksReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get remarksReason;

  /// No description provided for @remarksOtherReason.
  ///
  /// In es, this message translates to:
  /// **'Otro motivo (opcional)'**
  String get remarksOtherReason;

  /// No description provided for @remarksOtherHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe el motivo'**
  String get remarksOtherHint;

  /// No description provided for @remarksPickReason.
  ///
  /// In es, this message translates to:
  /// **'Elige un motivo o escribe otro.'**
  String get remarksPickReason;

  /// No description provided for @remarksEffect.
  ///
  /// In es, this message translates to:
  /// **'Advertencias de {name} en el grupo: {from} → {to}.'**
  String remarksEffect(String name, int from, int to);

  /// No description provided for @remarksNoteHint.
  ///
  /// In es, this message translates to:
  /// **'No cambia la clasificación. La ven el club y quien tenga acceso a este tapiz.'**
  String get remarksNoteHint;

  /// No description provided for @remarksNoteLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get remarksNoteLabel;

  /// No description provided for @remarksNoteEmpty.
  ///
  /// In es, this message translates to:
  /// **'Escribe la nota.'**
  String get remarksNoteEmpty;

  /// No description provided for @remarksSaveNote.
  ///
  /// In es, this message translates to:
  /// **'Guardar nota'**
  String get remarksSaveNote;

  /// No description provided for @remarksWarned.
  ///
  /// In es, this message translates to:
  /// **'Advertencia puesta a {name}'**
  String remarksWarned(String name);

  /// No description provided for @remarksNoted.
  ///
  /// In es, this message translates to:
  /// **'Nota guardada'**
  String get remarksNoted;

  /// No description provided for @remarksTieTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambia un empate.'**
  String get remarksTieTitle;

  /// No description provided for @remarksTieBody.
  ///
  /// In es, this message translates to:
  /// **'Hay que decidir el orden otra vez.'**
  String get remarksTieBody;

  /// No description provided for @remarksDecide.
  ///
  /// In es, this message translates to:
  /// **'Decidir el orden'**
  String get remarksDecide;

  /// No description provided for @remarksReadOnlyTitle.
  ///
  /// In es, this message translates to:
  /// **'Solo lectura.'**
  String get remarksReadOnlyTitle;

  /// No description provided for @remarksReadOnly.
  ///
  /// In es, this message translates to:
  /// **'Ponen advertencias y notas el encargado de este tapiz y el club.'**
  String get remarksReadOnly;

  /// No description provided for @remarksOfflineTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin red.'**
  String get remarksOfflineTitle;

  /// No description provided for @remarksOffline.
  ///
  /// In es, this message translates to:
  /// **'Está guardada en este dispositivo y se enviará al volver la conexión.'**
  String get remarksOffline;

  /// No description provided for @remarksErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar.'**
  String get remarksErrorTitle;

  /// No description provided for @remarksError.
  ///
  /// In es, this message translates to:
  /// **'Inténtalo otra vez; no se ha perdido lo que has elegido.'**
  String get remarksError;

  /// No description provided for @remarksMeta.
  ///
  /// In es, this message translates to:
  /// **'{time} · {by}'**
  String remarksMeta(String time, String by);

  /// No description provided for @leagueSettingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes de la liga'**
  String get leagueSettingsTitle;

  /// No description provided for @leagueBackToLeague.
  ///
  /// In es, this message translates to:
  /// **'Volver a la liga'**
  String get leagueBackToLeague;

  /// No description provided for @leagueKindSport.
  ///
  /// In es, this message translates to:
  /// **'Liga por fases · {sport}'**
  String leagueKindSport(String sport);

  /// No description provided for @leagueMeta.
  ///
  /// In es, this message translates to:
  /// **'{phases, plural, =1{1 fase} other{{phases} fases}} · {played, plural, =0{ninguna jugada} =1{1 jugada} other{{played} jugadas}} · {categories, plural, =1{1 categoría} other{{categories} categorías}} · {people, plural, =1{1 persona} other{{people} personas}}'**
  String leagueMeta(int phases, int played, int categories, int people);

  /// No description provided for @leagueClosedChip.
  ///
  /// In es, this message translates to:
  /// **'Cerrada · en Finalizados'**
  String get leagueClosedChip;

  /// No description provided for @leaguePhaseTileDone.
  ///
  /// In es, this message translates to:
  /// **'Acabada · {count}'**
  String leaguePhaseTileDone(int count);

  /// No description provided for @leaguePhaseTileLive.
  ///
  /// In es, this message translates to:
  /// **'En curso · {count} inscritos'**
  String leaguePhaseTileLive(int count);

  /// No description provided for @leaguePhaseTileNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente · {count} inscritos'**
  String leaguePhaseTileNext(int count);

  /// No description provided for @leaguePhaseTilePlanned.
  ///
  /// In es, this message translates to:
  /// **'Prevista'**
  String get leaguePhaseTilePlanned;

  /// No description provided for @leaguePhaseNoDate.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha'**
  String get leaguePhaseNoDate;

  /// No description provided for @leagueStepLiveTitle.
  ///
  /// In es, this message translates to:
  /// **'La Fase {number} se juega hoy'**
  String leagueStepLiveTitle(int number);

  /// No description provided for @leagueStepLiveBody.
  ///
  /// In es, this message translates to:
  /// **'La clasificación suma cada combate al acabar. Sigue el día desde el panel de la fase.'**
  String get leagueStepLiveBody;

  /// No description provided for @leagueStepOpenPanel.
  ///
  /// In es, this message translates to:
  /// **'Abrir el panel de la Fase {number}'**
  String leagueStepOpenPanel(int number);

  /// No description provided for @leagueStepOpenPhase.
  ///
  /// In es, this message translates to:
  /// **'Abrir la Fase {number}'**
  String leagueStepOpenPhase(int number);

  /// No description provided for @leagueStepComingTitle.
  ///
  /// In es, this message translates to:
  /// **'La Fase {number} es el {date}'**
  String leagueStepComingTitle(int number, String date);

  /// No description provided for @leagueStepComingBody.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Aún no hay inscritos.} =1{Hay 1 inscrito.} other{Hay {count} inscritos.}} Termina de montar la fase (tapices, equipo, inscripciones) desde su panel.'**
  String leagueStepComingBody(int count);

  /// No description provided for @leagueStepBetweenTitle.
  ///
  /// In es, this message translates to:
  /// **'La Fase {number} acabó el {date}'**
  String leagueStepBetweenTitle(int number, String date);

  /// No description provided for @leagueStepBetweenBody.
  ///
  /// In es, this message translates to:
  /// **'Prepara la Fase {next} con lo que ya sabe la liga: categorías, equipo, clubes y quién se reinscribe.'**
  String leagueStepBetweenBody(int next);

  /// No description provided for @leagueStepOverTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{La fase ha acabado} other{Las {count} fases han acabado}}'**
  String leagueStepOverTitle(int count);

  /// No description provided for @leagueStepOverBody.
  ///
  /// In es, this message translates to:
  /// **'Entrega los premios de la liga por categoría y después ciérrala. Llevas {done} de {total} categorías entregadas.'**
  String leagueStepOverBody(int done, int total);

  /// No description provided for @leagueStepClosedTitle.
  ///
  /// In es, this message translates to:
  /// **'Liga cerrada'**
  String get leagueStepClosedTitle;

  /// No description provided for @leagueStepClosedBody.
  ///
  /// In es, this message translates to:
  /// **'Sigue en Finalizados. Puedes corregir resultados de cualquier fase y la clasificación se recalcula.'**
  String get leagueStepClosedBody;

  /// No description provided for @leagueDeliverPrizes.
  ///
  /// In es, this message translates to:
  /// **'Entregar los premios'**
  String get leagueDeliverPrizes;

  /// No description provided for @leagueSeePrizes.
  ///
  /// In es, this message translates to:
  /// **'Ver la entrega de premios'**
  String get leagueSeePrizes;

  /// No description provided for @leagueStandingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Clasificación'**
  String get leagueStandingsTitle;

  /// No description provided for @leagueStandingsAbout.
  ///
  /// In es, this message translates to:
  /// **'Suma de las fases: {points} por asistir más los puntos de los combates.'**
  String leagueStandingsAbout(int points);

  /// No description provided for @leagueDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar'**
  String get leagueDownload;

  /// No description provided for @leagueMedalsLine.
  ///
  /// In es, this message translates to:
  /// **'Medallas: {podium}'**
  String leagueMedalsLine(String podium);

  /// No description provided for @leaguePlace.
  ///
  /// In es, this message translates to:
  /// **'Puesto'**
  String get leaguePlace;

  /// No description provided for @leaguePerson.
  ///
  /// In es, this message translates to:
  /// **'Persona'**
  String get leaguePerson;

  /// No description provided for @leagueWarningsColumn.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get leagueWarningsColumn;

  /// No description provided for @leagueTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get leagueTotal;

  /// No description provided for @leaguePhaseShort.
  ///
  /// In es, this message translates to:
  /// **'F{number}'**
  String leaguePhaseShort(int number);

  /// No description provided for @leagueAbsent.
  ///
  /// In es, this message translates to:
  /// **'No vino'**
  String get leagueAbsent;

  /// No description provided for @leagueNoPointsYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay puntos'**
  String get leagueNoPointsYet;

  /// No description provided for @leagueNoPointsYetBody.
  ///
  /// In es, this message translates to:
  /// **'La clasificación aparece al acabar el primer combate.'**
  String get leagueNoPointsYetBody;

  /// No description provided for @leagueStandingsLegend.
  ///
  /// In es, this message translates to:
  /// **'Fila con borde grueso: corte del podio. «–»: no vino; «·»: aún no se ha jugado. Toca una persona para ver su ficha.'**
  String get leagueStandingsLegend;

  /// No description provided for @leagueWarningsShort.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 aviso} other{{count} avisos}}'**
  String leagueWarningsShort(int count);

  /// No description provided for @leagueDisqualifiedShort.
  ///
  /// In es, this message translates to:
  /// **'{count} descalif.'**
  String leagueDisqualifiedShort(int count);

  /// No description provided for @leagueSectionName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get leagueSectionName;

  /// No description provided for @leagueSectionPhases.
  ///
  /// In es, this message translates to:
  /// **'Fases'**
  String get leagueSectionPhases;

  /// No description provided for @leagueSectionAttendance.
  ///
  /// In es, this message translates to:
  /// **'Puntos por asistir'**
  String get leagueSectionAttendance;

  /// No description provided for @leagueSectionPodiums.
  ///
  /// In es, this message translates to:
  /// **'Podios y clasificación'**
  String get leagueSectionPodiums;

  /// No description provided for @leagueSectionDelivery.
  ///
  /// In es, this message translates to:
  /// **'Entrega de premios'**
  String get leagueSectionDelivery;

  /// No description provided for @leagueSectionClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la liga'**
  String get leagueSectionClose;

  /// No description provided for @leagueGroupLeague.
  ///
  /// In es, this message translates to:
  /// **'La liga'**
  String get leagueGroupLeague;

  /// No description provided for @leagueGroupStandings.
  ///
  /// In es, this message translates to:
  /// **'Clasificación'**
  String get leagueGroupStandings;

  /// No description provided for @leagueGroupPrizes.
  ///
  /// In es, this message translates to:
  /// **'Premios'**
  String get leagueGroupPrizes;

  /// No description provided for @leagueGroupEnd.
  ///
  /// In es, this message translates to:
  /// **'Final de la liga'**
  String get leagueGroupEnd;

  /// No description provided for @leagueAboutName.
  ///
  /// In es, this message translates to:
  /// **'Sale en Mis eventos, en la pantalla de la liga, en la clasificación y en las descargas. Cada fase tiene su nombre en sus propios Ajustes.'**
  String get leagueAboutName;

  /// No description provided for @leagueAboutPhases.
  ///
  /// In es, this message translates to:
  /// **'Cuántas fases tiene la liga y lo que ya sabes de las que faltan. Cada fase se monta del todo al prepararla.'**
  String get leagueAboutPhases;

  /// No description provided for @leagueAboutAttendance.
  ///
  /// In es, this message translates to:
  /// **'Los que suma cada persona por venir a una fase, además de los de sus combates. Cambiarlos recalcula la clasificación.'**
  String get leagueAboutAttendance;

  /// No description provided for @leagueAboutPodiums.
  ///
  /// In es, this message translates to:
  /// **'Las medallas que da la liga al final, sobre la suma de todas las fases.'**
  String get leagueAboutPodiums;

  /// No description provided for @leagueAboutDelivery.
  ///
  /// In es, this message translates to:
  /// **'Los podios finales de cada categoría, para marcarlos entregados.'**
  String get leagueAboutDelivery;

  /// No description provided for @leagueAboutClose.
  ///
  /// In es, this message translates to:
  /// **'La pasa a Finalizados en Mis eventos. Se pueden seguir corrigiendo resultados y se puede volver a abrir.'**
  String get leagueAboutClose;

  /// No description provided for @leagueHintPhases.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 fase} other{{count} fases}}: {played} jugadas'**
  String leagueHintPhases(int count, int played);

  /// No description provided for @leagueHintAttendance.
  ///
  /// In es, this message translates to:
  /// **'{points} en cada fase'**
  String leagueHintAttendance(int points);

  /// No description provided for @leagueHintAttendanceOwn.
  ///
  /// In es, this message translates to:
  /// **'{points} en cada fase; {count, plural, =1{1 fase con otros} other{{count} fases con otros}}'**
  String leagueHintAttendanceOwn(int points, int count);

  /// No description provided for @leagueHintDelivery.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} categorías entregadas'**
  String leagueHintDelivery(int done, int total);

  /// No description provided for @leagueHintDeliveryWaits.
  ///
  /// In es, this message translates to:
  /// **'Se abre al acabar la última fase'**
  String get leagueHintDeliveryWaits;

  /// No description provided for @leagueHintClose.
  ///
  /// In es, this message translates to:
  /// **'La pasa a Finalizados; se puede reabrir'**
  String get leagueHintClose;

  /// No description provided for @leagueHintClosed.
  ///
  /// In es, this message translates to:
  /// **'Cerrada; se puede reabrir'**
  String get leagueHintClosed;

  /// No description provided for @leaguePlayedPhase.
  ///
  /// In es, this message translates to:
  /// **'Fase {number} · jugada'**
  String leaguePlayedPhase(int number);

  /// No description provided for @leagueOpenItsPanel.
  ///
  /// In es, this message translates to:
  /// **'Abrir su panel'**
  String get leagueOpenItsPanel;

  /// No description provided for @leagueAttendanceAll.
  ///
  /// In es, this message translates to:
  /// **'En todas las fases'**
  String get leagueAttendanceAll;

  /// No description provided for @leagueAttendanceRange.
  ///
  /// In es, this message translates to:
  /// **'De 0 a 100.'**
  String get leagueAttendanceRange;

  /// No description provided for @leagueAttendanceOwnTitle.
  ///
  /// In es, this message translates to:
  /// **'Fases con otros puntos'**
  String get leagueAttendanceOwnTitle;

  /// No description provided for @leagueAttendanceOwnHint.
  ///
  /// In es, this message translates to:
  /// **'Por si una fase cuenta distinto. Las demás, {points}.'**
  String leagueAttendanceOwnHint(int points);

  /// No description provided for @leagueAttendanceAsLeague.
  ///
  /// In es, this message translates to:
  /// **'Como la liga'**
  String get leagueAttendanceAsLeague;

  /// No description provided for @leagueAttendanceOwn.
  ///
  /// In es, this message translates to:
  /// **'Propios: {points}'**
  String leagueAttendanceOwn(int points);

  /// No description provided for @leagueChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get leagueChange;

  /// No description provided for @leagueDeliveryWhoTitle.
  ///
  /// In es, this message translates to:
  /// **'Quién puede entregar'**
  String get leagueDeliveryWhoTitle;

  /// No description provided for @leagueDeliveryWhoClub.
  ///
  /// In es, this message translates to:
  /// **'El club, siempre. Y los ayudantes con el permiso Podios en la última fase (se da en Ajustes de la fase › Equipo).'**
  String get leagueDeliveryWhoClub;

  /// No description provided for @leagueDeliveryOpens.
  ///
  /// In es, this message translates to:
  /// **'Se abre al acabar la última fase'**
  String get leagueDeliveryOpens;

  /// No description provided for @leagueDeliveryOpensHint.
  ///
  /// In es, this message translates to:
  /// **'Cada categoría se puede entregar en cuanto termina en esa fase, sin esperar a las demás.'**
  String get leagueDeliveryOpensHint;

  /// No description provided for @leagueOpenDelivery.
  ///
  /// In es, this message translates to:
  /// **'Abrir la entrega'**
  String get leagueOpenDelivery;

  /// No description provided for @leagueClosePlayed.
  ///
  /// In es, this message translates to:
  /// **'Fases jugadas'**
  String get leagueClosePlayed;

  /// No description provided for @leagueCloseDelivered.
  ///
  /// In es, this message translates to:
  /// **'Premios entregados'**
  String get leagueCloseDelivered;

  /// No description provided for @leagueOf.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total}'**
  String leagueOf(int done, int total);

  /// No description provided for @leagueCloseNow.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la liga ahora'**
  String get leagueCloseNow;

  /// No description provided for @leagueCloseUndelivered.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Falta 1 categoría por entregar.} other{Faltan {count} categorías por entregar.}} Puedes cerrarla igual y entregarlas después.'**
  String leagueCloseUndelivered(int count);

  /// No description provided for @leaguePrizesTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrega de premios'**
  String get leaguePrizesTitle;

  /// No description provided for @leaguePrizesProgress.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} categorías entregadas'**
  String leaguePrizesProgress(int done, int total);

  /// No description provided for @leaguePrizesSub.
  ///
  /// In es, this message translates to:
  /// **'Clasificación final de la liga. Al entregar, se avisa si luego cambia el podio.'**
  String get leaguePrizesSub;

  /// No description provided for @leaguePrizesAllDone.
  ///
  /// In es, this message translates to:
  /// **'Todo entregado'**
  String get leaguePrizesAllDone;

  /// No description provided for @leaguePrizesAllDoneSub.
  ///
  /// In es, this message translates to:
  /// **'Ya puedes cerrar la liga; se puede reabrir.'**
  String get leaguePrizesAllDoneSub;

  /// No description provided for @leaguePrizesAll.
  ///
  /// In es, this message translates to:
  /// **'Todas ({count})'**
  String leaguePrizesAll(int count);

  /// No description provided for @leaguePrizesTodo.
  ///
  /// In es, this message translates to:
  /// **'Por entregar ({count})'**
  String leaguePrizesTodo(int count);

  /// No description provided for @leaguePrizesDone.
  ///
  /// In es, this message translates to:
  /// **'Entregadas ({count})'**
  String leaguePrizesDone(int count);

  /// No description provided for @leaguePrizeDelivered.
  ///
  /// In es, this message translates to:
  /// **'Entregado'**
  String get leaguePrizeDelivered;

  /// No description provided for @leaguePrizeTodo.
  ///
  /// In es, this message translates to:
  /// **'Por entregar'**
  String get leaguePrizeTodo;

  /// No description provided for @leaguePrizeWaits.
  ///
  /// In es, this message translates to:
  /// **'Aún combaten'**
  String get leaguePrizeWaits;

  /// No description provided for @leaguePrizePending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de enviar'**
  String get leaguePrizePending;

  /// No description provided for @leaguePrizeMark.
  ///
  /// In es, this message translates to:
  /// **'Marcar entregado'**
  String get leaguePrizeMark;

  /// No description provided for @leaguePrizeOpensLater.
  ///
  /// In es, this message translates to:
  /// **'Se abre al acabar la categoría'**
  String get leaguePrizeOpensLater;

  /// No description provided for @leaguePrizeNoMedals.
  ///
  /// In es, this message translates to:
  /// **'Sin medallas: nadie tiene puntos.'**
  String get leaguePrizeNoMedals;

  /// No description provided for @leaguePrizeOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin red: se enviará al volver la conexión.'**
  String get leaguePrizeOffline;

  /// No description provided for @leaguePrizeChanged.
  ///
  /// In es, this message translates to:
  /// **'El podio cambió después de entregar. Entonces era: {before}'**
  String leaguePrizeChanged(String before);

  /// No description provided for @leaguePrizeEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay categorías con personas en la liga.'**
  String get leaguePrizeEmpty;

  /// No description provided for @leagueAttendanceInLeague.
  ///
  /// In es, this message translates to:
  /// **'Puntos por asistir: {points}. Se cambian en Ajustes de la liga.'**
  String leagueAttendanceInLeague(int points);

  /// No description provided for @leagueCannotOpen.
  ///
  /// In es, this message translates to:
  /// **'No puedes ver esta liga'**
  String get leagueCannotOpen;

  /// No description provided for @leagueSeeRecord.
  ///
  /// In es, this message translates to:
  /// **'Ver su ficha'**
  String get leagueSeeRecord;

  /// No description provided for @remarksKindOut.
  ///
  /// In es, this message translates to:
  /// **'Descalificación · combate {match} · {test}'**
  String remarksKindOut(int match, String test);

  /// No description provided for @remarksKindOutNoTest.
  ///
  /// In es, this message translates to:
  /// **'Descalificación · combate {match}'**
  String remarksKindOutNoTest(int match);

  /// No description provided for @remarksAgainst.
  ///
  /// In es, this message translates to:
  /// **'contra {rival}'**
  String remarksAgainst(String rival);

  /// No description provided for @remarksClock.
  ///
  /// In es, this message translates to:
  /// **'reloj {clock}'**
  String remarksClock(String clock);

  /// No description provided for @remarksOpenMatch.
  ///
  /// In es, this message translates to:
  /// **'Abre el combate'**
  String get remarksOpenMatch;

  /// No description provided for @groupRemarksTitle.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Advertencias y notas del grupo} =1{Advertencias y notas del grupo · 1 advertencia} other{Advertencias y notas del grupo · {count} advertencias}}'**
  String groupRemarksTitle(int count);

  /// No description provided for @groupRemarksEmpty.
  ///
  /// In es, this message translates to:
  /// **'Nadie tiene advertencias, descalificaciones ni notas en este grupo.'**
  String get groupRemarksEmpty;

  /// No description provided for @resultsGroupWarnings.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin advertencias} =1{1 advertencia} other{{count} advertencias}}'**
  String resultsGroupWarnings(int count);

  /// No description provided for @resultsOpenGroup.
  ///
  /// In es, this message translates to:
  /// **'Ver clasificación'**
  String get resultsOpenGroup;

  /// No description provided for @resultsPoints.
  ///
  /// In es, this message translates to:
  /// **'{points} pts'**
  String resultsPoints(int points);

  /// No description provided for @resultsCloseGroup.
  ///
  /// In es, this message translates to:
  /// **'Cerrar la clasificación'**
  String get resultsCloseGroup;

  /// No description provided for @standingsColLosses.
  ///
  /// In es, this message translates to:
  /// **'D'**
  String get standingsColLosses;

  /// No description provided for @standingsColLossesFull.
  ///
  /// In es, this message translates to:
  /// **'Derrotas'**
  String get standingsColLossesFull;

  /// No description provided for @standingsLineCompetition.
  ///
  /// In es, this message translates to:
  /// **'{wins, plural, =1{1 victoria} other{{wins} victorias}}, {losses, plural, =1{1 derrota} other{{losses} derrotas}}, {warnings, plural, =1{1 advertencia} other{{warnings} advertencias}}'**
  String standingsLineCompetition(int wins, int losses, int warnings);

  /// No description provided for @sheetNowNotStarted.
  ///
  /// In es, this message translates to:
  /// **'Inscrito'**
  String get sheetNowNotStarted;

  /// No description provided for @sheetNowNotStartedHint.
  ///
  /// In es, this message translates to:
  /// **'El evento aún no ha comenzado.'**
  String get sheetNowNotStartedHint;

  /// No description provided for @sheetNowWaitingGroup.
  ///
  /// In es, this message translates to:
  /// **'Esperando grupo'**
  String get sheetNowWaitingGroup;

  /// No description provided for @sheetNowWaitingGroupHint.
  ///
  /// In es, this message translates to:
  /// **'Aún no está en ningún grupo.'**
  String get sheetNowWaitingGroupHint;

  /// No description provided for @sheetNowLive.
  ///
  /// In es, this message translates to:
  /// **'En juego ahora'**
  String get sheetNowLive;

  /// No description provided for @sheetNowLiveHint.
  ///
  /// In es, this message translates to:
  /// **'Contra {rival} · {mat}'**
  String sheetNowLiveHint(String rival, String mat);

  /// No description provided for @sheetNowQueued.
  ///
  /// In es, this message translates to:
  /// **'En cola'**
  String get sheetNowQueued;

  /// No description provided for @sheetNowQueuedHint.
  ///
  /// In es, this message translates to:
  /// **'Lo siguiente: contra {rival} · {mat}'**
  String sheetNowQueuedHint(String rival, String mat);

  /// No description provided for @sheetNowFinished.
  ///
  /// In es, this message translates to:
  /// **'Ha acabado: {place}.º del grupo'**
  String sheetNowFinished(int place);

  /// No description provided for @sheetNowFinishedHint.
  ///
  /// In es, this message translates to:
  /// **'Todos sus enfrentamientos están jugados.'**
  String get sheetNowFinishedHint;

  /// No description provided for @sheetGroupTitle.
  ///
  /// In es, this message translates to:
  /// **'Grupo {group} · va {place}.º de {count}'**
  String sheetGroupTitle(int group, int place, int count);

  /// No description provided for @sheetGroupTitleDone.
  ///
  /// In es, this message translates to:
  /// **'Grupo {group} · acabó {place}.º de {count}'**
  String sheetGroupTitleDone(int group, int place, int count);

  /// No description provided for @sheetWinsLosses.
  ///
  /// In es, this message translates to:
  /// **'{wins} ganados · {losses} perdidos'**
  String sheetWinsLosses(int wins, int losses);

  /// No description provided for @sheetOpenGroup.
  ///
  /// In es, this message translates to:
  /// **'Abrir la ficha del grupo'**
  String get sheetOpenGroup;

  /// No description provided for @sheetNoGroupTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún sin grupo'**
  String get sheetNoGroupTitle;

  /// No description provided for @sheetNoGroupBody.
  ///
  /// In es, this message translates to:
  /// **'Al meterlo en un grupo, aquí saldrán su grupo, sus enfrentamientos, sus advertencias y su puesto.'**
  String get sheetNoGroupBody;

  /// No description provided for @sheetRemarksTitle.
  ///
  /// In es, this message translates to:
  /// **'Advertencias y notas'**
  String get sheetRemarksTitle;

  /// No description provided for @sheetRemarksNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguna.'**
  String get sheetRemarksNone;

  /// No description provided for @sheetRemarkWarning.
  ///
  /// In es, this message translates to:
  /// **'Advertencia fuera de enfrentamiento · {reason}'**
  String sheetRemarkWarning(String reason);

  /// No description provided for @sheetRemarkNote.
  ///
  /// In es, this message translates to:
  /// **'Nota · {text}'**
  String sheetRemarkNote(String text);

  /// No description provided for @sheetPrize.
  ///
  /// In es, this message translates to:
  /// **'{medal} del grupo {group}'**
  String sheetPrize(String medal, int group);

  /// No description provided for @sheetPrizeDelivered.
  ///
  /// In es, this message translates to:
  /// **'Entregada a las {time} por {who}'**
  String sheetPrizeDelivered(String time, String who);

  /// No description provided for @sheetPrizeDeliveredAt.
  ///
  /// In es, this message translates to:
  /// **'Entregada a las {time}'**
  String sheetPrizeDeliveredAt(String time);

  /// No description provided for @sheetPrizeWaiting.
  ///
  /// In es, this message translates to:
  /// **'Aún sin entregar'**
  String get sheetPrizeWaiting;

  /// No description provided for @sheetMatchesTitle.
  ///
  /// In es, this message translates to:
  /// **'Enfrentamientos ({count})'**
  String sheetMatchesTitle(int count);

  /// No description provided for @sheetMatchPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente · {mat}'**
  String sheetMatchPending(String mat);

  /// No description provided for @sheetMatchLive.
  ///
  /// In es, this message translates to:
  /// **'En juego · {mat}'**
  String sheetMatchLive(String mat);

  /// No description provided for @sheetPaid.
  ///
  /// In es, this message translates to:
  /// **'Pagado'**
  String get sheetPaid;

  /// No description provided for @sheetPaidHint.
  ///
  /// In es, this message translates to:
  /// **'Solo la marca: la app no cobra.'**
  String get sheetPaidHint;

  /// No description provided for @sheetPaidBy.
  ///
  /// In es, this message translates to:
  /// **'Lo cambió {who} el {when}'**
  String sheetPaidBy(String who, String when);

  /// No description provided for @sheetConsent.
  ///
  /// In es, this message translates to:
  /// **'Consentimiento del tutor'**
  String get sheetConsent;

  /// No description provided for @sheetConsentYes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get sheetConsentYes;

  /// No description provided for @sheetConsentMissing.
  ///
  /// In es, this message translates to:
  /// **'Falta'**
  String get sheetConsentMissing;

  /// No description provided for @sheetConsentAdult.
  ///
  /// In es, this message translates to:
  /// **'No hace falta (adulto)'**
  String get sheetConsentAdult;

  /// No description provided for @sheetLeagueTitle.
  ///
  /// In es, this message translates to:
  /// **'En la liga'**
  String get sheetLeagueTitle;

  /// No description provided for @sheetLeaguePlace.
  ///
  /// In es, this message translates to:
  /// **'{place}.º en la clasificación general · {total} puntos'**
  String sheetLeaguePlace(int place, int total);

  /// No description provided for @sheetLeaguePhases.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 fase jugada} other{{count} fases jugadas}}'**
  String sheetLeaguePhases(int count);

  /// No description provided for @clubsEntered.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin inscritos} =1{1 inscrito} other{{count} inscritos}}'**
  String clubsEntered(int count);

  /// No description provided for @clubsStatEntered.
  ///
  /// In es, this message translates to:
  /// **'inscritos'**
  String get clubsStatEntered;

  /// No description provided for @clubsStatCategories.
  ///
  /// In es, this message translates to:
  /// **'categorías'**
  String get clubsStatCategories;

  /// No description provided for @clubsStatWarned.
  ///
  /// In es, this message translates to:
  /// **'con aviso'**
  String get clubsStatWarned;

  /// No description provided for @clubsDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar listado'**
  String get clubsDownload;

  /// No description provided for @clubsDownloadAll.
  ///
  /// In es, this message translates to:
  /// **'Descargar todos los listados'**
  String get clubsDownloadAll;

  /// No description provided for @clubsDownloadPdf.
  ///
  /// In es, this message translates to:
  /// **'PDF'**
  String get clubsDownloadPdf;

  /// No description provided for @clubsDownloadSheet.
  ///
  /// In es, this message translates to:
  /// **'Hoja de cálculo'**
  String get clubsDownloadSheet;

  /// No description provided for @clubsDownloadTitle.
  ///
  /// In es, this message translates to:
  /// **'Listado de {club}'**
  String clubsDownloadTitle(String club);

  /// No description provided for @clubsDownloadAllTitle.
  ///
  /// In es, this message translates to:
  /// **'Listados por club'**
  String get clubsDownloadAllTitle;

  /// No description provided for @clubsAthletes.
  ///
  /// In es, this message translates to:
  /// **'Sus inscritos'**
  String get clubsAthletes;

  /// No description provided for @clubsAthletesHint.
  ///
  /// In es, this message translates to:
  /// **'Cada nombre abre su ficha, la misma que en Inscripciones.'**
  String get clubsAthletesHint;

  /// No description provided for @clubsNoAthletes.
  ///
  /// In es, this message translates to:
  /// **'Este club aún no tiene inscritos.'**
  String get clubsNoAthletes;

  /// No description provided for @clubsGone.
  ///
  /// In es, this message translates to:
  /// **'Este club ya no está en el evento.'**
  String get clubsGone;

  /// No description provided for @clubsSaveNew.
  ///
  /// In es, this message translates to:
  /// **'Añadir club'**
  String get clubsSaveNew;

  /// No description provided for @staffPageEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay nadie en el personal. Añade a quien te ayuda.'**
  String get staffPageEmpty;

  /// No description provided for @staffPageMatManagers.
  ///
  /// In es, this message translates to:
  /// **'Encargados de tapiz'**
  String get staffPageMatManagers;

  /// No description provided for @staffPageMatManagersHint.
  ///
  /// In es, this message translates to:
  /// **'Llevan lo que se juega en su tapiz'**
  String get staffPageMatManagersHint;

  /// No description provided for @staffPageHelpers.
  ///
  /// In es, this message translates to:
  /// **'Ayudantes'**
  String get staffPageHelpers;

  /// No description provided for @staffPageHelpersHint.
  ///
  /// In es, this message translates to:
  /// **'Hacen grupos, entregan premios, controlan…'**
  String get staffPageHelpersHint;

  /// No description provided for @staffPagePending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes de entrar'**
  String get staffPagePending;

  /// No description provided for @staffPagePendingHint.
  ///
  /// In es, this message translates to:
  /// **'Aún no han entrado'**
  String get staffPagePendingHint;

  /// No description provided for @staffPageMat.
  ///
  /// In es, this message translates to:
  /// **'Tapiz {mat}'**
  String staffPageMat(int mat);

  /// No description provided for @staffPageNothingYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no puede hacer nada'**
  String get staffPageNothingYet;

  /// No description provided for @staffPageByEmail.
  ///
  /// In es, this message translates to:
  /// **'Invitación por email · {state}'**
  String staffPageByEmail(String state);

  /// No description provided for @staffPageQrNotYet.
  ///
  /// In es, this message translates to:
  /// **'Acceso por QR · aún no ha entrado'**
  String get staffPageQrNotYet;

  /// No description provided for @staffPageAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir persona'**
  String get staffPageAdd;

  /// No description provided for @staffPageEntersAccount.
  ///
  /// In es, this message translates to:
  /// **'Entra con su cuenta · {username}'**
  String staffPageEntersAccount(String username);

  /// No description provided for @staffPageEntersQr.
  ///
  /// In es, this message translates to:
  /// **'Entra con el QR del club · {signIn}'**
  String staffPageEntersQr(String signIn);

  /// No description provided for @staffPageNameHelp.
  ///
  /// In es, this message translates to:
  /// **'Para reconocerle en Personal y en los tapices.'**
  String get staffPageNameHelp;

  /// No description provided for @staffPageSignedInAt.
  ///
  /// In es, this message translates to:
  /// **'Entró a las {time}.'**
  String staffPageSignedInAt(String time);

  /// No description provided for @staffPageNotYet.
  ///
  /// In es, this message translates to:
  /// **'Aún no ha entrado.'**
  String get staffPageNotYet;

  /// No description provided for @staffPageQrEnded.
  ///
  /// In es, this message translates to:
  /// **'Ya no puede entrar.'**
  String get staffPageQrEnded;

  /// No description provided for @staffPageRenewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo QR y contraseña'**
  String get staffPageRenewTitle;

  /// No description provided for @staffPageRenewHint.
  ///
  /// In es, this message translates to:
  /// **'Si ha perdido el móvil o la contraseña. Cierra su sesión y enseña un QR, un usuario y una contraseña nuevos.'**
  String get staffPageRenewHint;

  /// No description provided for @staffPageRenew.
  ///
  /// In es, this message translates to:
  /// **'Crear nuevo QR'**
  String get staffPageRenew;

  /// No description provided for @staffPageEndHint.
  ///
  /// In es, this message translates to:
  /// **'Dejará de poder entrar y se cerrará su sesión.'**
  String get staffPageEndHint;

  /// No description provided for @staffPageWhatTheyDo.
  ///
  /// In es, this message translates to:
  /// **'Qué hace'**
  String get staffPageWhatTheyDo;

  /// No description provided for @staffPageWhatTheyDoHint.
  ///
  /// In es, this message translates to:
  /// **'Elige su papel: cada uno trae sus permisos.'**
  String get staffPageWhatTheyDoHint;

  /// No description provided for @staffPageNewKindHint.
  ///
  /// In es, this message translates to:
  /// **'Elígelo ahora o cámbialo luego en Personal.'**
  String get staffPageNewKindHint;

  /// No description provided for @staffPageCan.
  ///
  /// In es, this message translates to:
  /// **'Qué puede hacer'**
  String get staffPageCan;

  /// No description provided for @staffPageCanHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que trae «{kind}». Puedes ajustarlo a mano.'**
  String staffPageCanHint(String kind);

  /// No description provided for @staffPageCanCustom.
  ///
  /// In es, this message translates to:
  /// **'Ajustado a mano: no coincide con ningún papel.'**
  String get staffPageCanCustom;

  /// No description provided for @staffPageCanNone.
  ///
  /// In es, this message translates to:
  /// **'Elige qué hace o marca a mano lo que puede hacer.'**
  String get staffPageCanNone;

  /// No description provided for @staffPageRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar del personal'**
  String get staffPageRemove;

  /// No description provided for @staffPageRemoveConfirm.
  ///
  /// In es, this message translates to:
  /// **'{name} deja el personal de este evento. Puedes añadirle de nuevo.'**
  String staffPageRemoveConfirm(String name);

  /// No description provided for @staffPageHow.
  ///
  /// In es, this message translates to:
  /// **'Cómo entra'**
  String get staffPageHow;

  /// No description provided for @staffPageQrHint.
  ///
  /// In es, this message translates to:
  /// **'Para quien no tiene cuenta: escanea el QR y entra solo en este evento.'**
  String get staffPageQrHint;

  /// No description provided for @staffPageCredentialsTitle.
  ///
  /// In es, this message translates to:
  /// **'Si se le cierra la sesión'**
  String get staffPageCredentialsTitle;

  /// No description provided for @staffPageCredentialsEnd.
  ///
  /// In es, this message translates to:
  /// **'Entra solo en este evento y mientras dure. Al terminar, el acceso deja de funcionar.'**
  String get staffPageCredentialsEnd;

  /// No description provided for @staffPageDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get staffPageDone;

  /// No description provided for @sheetBackToEntries.
  ///
  /// In es, this message translates to:
  /// **'Volver a Inscripciones'**
  String get sheetBackToEntries;

  /// No description provided for @documentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Documentos de interés'**
  String get documentsTitle;

  /// No description provided for @documentsHint.
  ///
  /// In es, this message translates to:
  /// **'Otros archivos útiles para el evento. Cada uno con su nombre, para qué sirve y quién puede verlo.'**
  String get documentsHint;

  /// No description provided for @documentsRulebooks.
  ///
  /// In es, this message translates to:
  /// **'Reglamentos'**
  String get documentsRulebooks;

  /// No description provided for @documentsNone.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay documentos.'**
  String get documentsNone;

  /// No description provided for @documentAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir documento'**
  String get documentAdd;

  /// No description provided for @documentEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar documento'**
  String get documentEdit;

  /// No description provided for @documentName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get documentName;

  /// No description provided for @documentNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Pon un nombre al documento'**
  String get documentNameRequired;

  /// No description provided for @documentDescription.
  ///
  /// In es, this message translates to:
  /// **'Descripción (opcional)'**
  String get documentDescription;

  /// No description provided for @documentWho.
  ///
  /// In es, this message translates to:
  /// **'Quién puede verlo'**
  String get documentWho;

  /// No description provided for @documentAll.
  ///
  /// In es, this message translates to:
  /// **'Todo el personal'**
  String get documentAll;

  /// No description provided for @documentChooseFile.
  ///
  /// In es, this message translates to:
  /// **'Elegir PDF'**
  String get documentChooseFile;

  /// No description provided for @documentFileRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige el PDF del documento'**
  String get documentFileRequired;

  /// No description provided for @documentSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar documento'**
  String get documentSave;

  /// No description provided for @documentSaved.
  ///
  /// In es, this message translates to:
  /// **'Documento guardado'**
  String get documentSaved;

  /// No description provided for @documentFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el documento. Comprueba la conexión e inténtalo otra vez.'**
  String get documentFailed;

  /// No description provided for @documentUploadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo subir: tiene que ser un PDF de hasta 10 MB.'**
  String get documentUploadError;

  /// No description provided for @eventTabDocuments.
  ///
  /// In es, this message translates to:
  /// **'Documentos'**
  String get eventTabDocuments;

  /// No description provided for @menuToggle.
  ///
  /// In es, this message translates to:
  /// **'Mostrar u ocultar el menú'**
  String get menuToggle;

  /// No description provided for @settingsAboutMats.
  ///
  /// In es, this message translates to:
  /// **'Cuántos tapices hay, quién lleva cada uno y cuáles están en uso.'**
  String get settingsAboutMats;

  /// No description provided for @settingsSectionMatsHint.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 tapiz} other{{count} tapices}} · {managed} con encargado'**
  String settingsSectionMatsHint(int count, Object managed);

  /// No description provided for @eventFormat.
  ///
  /// In es, this message translates to:
  /// **'Formato'**
  String get eventFormat;

  /// No description provided for @eventFormatGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos'**
  String get eventFormatGroups;

  /// No description provided for @eventFormatGroupsHint.
  ///
  /// In es, this message translates to:
  /// **'Todos contra todos dentro de cada grupo.'**
  String get eventFormatGroupsHint;

  /// No description provided for @eventFormatKnockout.
  ///
  /// In es, this message translates to:
  /// **'Eliminatoria'**
  String get eventFormatKnockout;

  /// No description provided for @eventFormatKnockoutHint.
  ///
  /// In es, this message translates to:
  /// **'Próximamente: cuadro con eliminación directa.'**
  String get eventFormatKnockoutHint;

  /// No description provided for @settingsSectionPrizes.
  ///
  /// In es, this message translates to:
  /// **'Premios'**
  String get settingsSectionPrizes;

  /// No description provided for @settingsAboutPrizes.
  ///
  /// In es, this message translates to:
  /// **'Qué se entrega, cuándo y en qué orden lo ve quien entrega.'**
  String get settingsAboutPrizes;

  /// No description provided for @prizesHow.
  ///
  /// In es, this message translates to:
  /// **'Cómo se entregan'**
  String get prizesHow;

  /// No description provided for @prizesNone.
  ///
  /// In es, this message translates to:
  /// **'Sin premios'**
  String get prizesNone;

  /// No description provided for @prizesNoneHint.
  ///
  /// In es, this message translates to:
  /// **'No hay medallas: se ocultan en las clasificaciones.'**
  String get prizesNoneHint;

  /// No description provided for @prizesByGroup.
  ///
  /// In es, this message translates to:
  /// **'Por grupo'**
  String get prizesByGroup;

  /// No description provided for @prizesByGroupHint.
  ///
  /// In es, this message translates to:
  /// **'Cada grupo reparte sus medallas según su clasificación.'**
  String get prizesByGroupHint;

  /// No description provided for @prizesByStanding.
  ///
  /// In es, this message translates to:
  /// **'Por clasificación'**
  String get prizesByStanding;

  /// No description provided for @prizesByStandingHint.
  ///
  /// In es, this message translates to:
  /// **'Próximamente: medallas por la clasificación de la categoría.'**
  String get prizesByStandingHint;

  /// No description provided for @rulebookOfSport.
  ///
  /// In es, this message translates to:
  /// **'Reglamento de {sport}'**
  String rulebookOfSport(String sport);

  /// No description provided for @documentDescriptionTooLong.
  ///
  /// In es, this message translates to:
  /// **'La descripción puede tener hasta 300 caracteres.'**
  String get documentDescriptionTooLong;

  /// No description provided for @measuresTitle.
  ///
  /// In es, this message translates to:
  /// **'Peso y estatura'**
  String get measuresTitle;

  /// No description provided for @entriesNoSex.
  ///
  /// In es, this message translates to:
  /// **'Falta sexo'**
  String get entriesNoSex;

  /// No description provided for @levelBy.
  ///
  /// In es, this message translates to:
  /// **'Por {measure}'**
  String levelBy(String measure);

  /// No description provided for @levelMeasureSex.
  ///
  /// In es, this message translates to:
  /// **'sexo'**
  String get levelMeasureSex;

  /// No description provided for @levelMeasureWeight.
  ///
  /// In es, this message translates to:
  /// **'peso'**
  String get levelMeasureWeight;

  /// No description provided for @levelMeasureHeight.
  ///
  /// In es, this message translates to:
  /// **'estatura'**
  String get levelMeasureHeight;

  /// No description provided for @levelAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir nivel'**
  String get levelAdd;

  /// No description provided for @levelsHint.
  ///
  /// In es, this message translates to:
  /// **'Parte la categoría por niveles. Cada nivel divide lo que sale del anterior.'**
  String get levelsHint;

  /// No description provided for @levelsTree.
  ///
  /// In es, this message translates to:
  /// **'Así queda'**
  String get levelsTree;

  /// No description provided for @levelSplitBy.
  ///
  /// In es, this message translates to:
  /// **'Partir por'**
  String get levelSplitBy;

  /// No description provided for @levelSexChip.
  ///
  /// In es, this message translates to:
  /// **'Sexo'**
  String get levelSexChip;

  /// No description provided for @levelWeightChip.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get levelWeightChip;

  /// No description provided for @levelHeightChip.
  ///
  /// In es, this message translates to:
  /// **'Estatura'**
  String get levelHeightChip;

  /// No description provided for @levelWeightNote.
  ///
  /// In es, this message translates to:
  /// **'El peso lo apunta quien hace Inscripción y pesaje.'**
  String get levelWeightNote;

  /// No description provided for @levelHeightNote.
  ///
  /// In es, this message translates to:
  /// **'La estatura la apunta quien hace Inscripción y pesaje.'**
  String get levelHeightNote;

  /// No description provided for @levelBracketsWeight.
  ///
  /// In es, this message translates to:
  /// **'Tramos de peso'**
  String get levelBracketsWeight;

  /// No description provided for @levelBracketsHeight.
  ///
  /// In es, this message translates to:
  /// **'Tramos de estatura'**
  String get levelBracketsHeight;

  /// No description provided for @levelSameBrackets.
  ///
  /// In es, this message translates to:
  /// **'Los mismos tramos para masculino y femenino'**
  String get levelSameBrackets;

  /// No description provided for @levelBracketAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir tramo'**
  String get levelBracketAdd;

  /// No description provided for @levelBracketsNote.
  ///
  /// In es, this message translates to:
  /// **'El último tramo siempre es «Más de…». Sin el dato apuntado, el participante queda pendiente y no entra en grupos.'**
  String get levelBracketsNote;

  /// No description provided for @levelRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar este nivel'**
  String get levelRemove;

  /// No description provided for @levelInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe solo números del 1 al 300.'**
  String get levelInvalid;

  /// No description provided for @levelSexBoth.
  ///
  /// In es, this message translates to:
  /// **'Masculino · Femenino'**
  String get levelSexBoth;

  /// No description provided for @levelClassUpTo.
  ///
  /// In es, this message translates to:
  /// **'Hasta {limit} {unit}'**
  String levelClassUpTo(int limit, String unit);

  /// No description provided for @levelClassBetween.
  ///
  /// In es, this message translates to:
  /// **'De {over} a {upTo} {unit}'**
  String levelClassBetween(int over, int upTo, String unit);

  /// No description provided for @levelClassOver.
  ///
  /// In es, this message translates to:
  /// **'Más de {over} {unit}'**
  String levelClassOver(int over, String unit);

  /// No description provided for @levelTreeTop.
  ///
  /// In es, this message translates to:
  /// **'{name} · {count}'**
  String levelTreeTop(String name, String count);

  /// No description provided for @categoryAgesTitle.
  ///
  /// In es, this message translates to:
  /// **'Edades'**
  String get categoryAgesTitle;

  /// No description provided for @categoryWho.
  ///
  /// In es, this message translates to:
  /// **'Quién compite'**
  String get categoryWho;

  /// No description provided for @categoryHow.
  ///
  /// In es, this message translates to:
  /// **'Cómo compite'**
  String get categoryHow;

  /// No description provided for @categoryDivisionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Divisiones'**
  String get categoryDivisionsTitle;

  /// No description provided for @categoryDivisionsHint.
  ///
  /// In es, this message translates to:
  /// **'Dentro de estas edades, de fuera adentro: sexo, peso y estatura.'**
  String get categoryDivisionsHint;

  /// No description provided for @categorySexLevel.
  ///
  /// In es, this message translates to:
  /// **'Sexo'**
  String get categorySexLevel;

  /// No description provided for @categorySexAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get categorySexAll;

  /// No description provided for @categorySplit.
  ///
  /// In es, this message translates to:
  /// **'Dividir en varias categorías'**
  String get categorySplit;

  /// No description provided for @categorySplitHint.
  ///
  /// In es, this message translates to:
  /// **'Crea una categoría por cada combinación: sexo › peso › estatura.'**
  String get categorySplitHint;

  /// No description provided for @categorySplitSex.
  ///
  /// In es, this message translates to:
  /// **'Separar mujeres y hombres'**
  String get categorySplitSex;

  /// No description provided for @categorySplitWeight.
  ///
  /// In es, this message translates to:
  /// **'Límites de peso (kg)'**
  String get categorySplitWeight;

  /// No description provided for @categorySplitHeight.
  ///
  /// In es, this message translates to:
  /// **'Límites de estatura (cm)'**
  String get categorySplitHeight;

  /// No description provided for @categorySplitLimitsHint.
  ///
  /// In es, this message translates to:
  /// **'Separados por comas: 30, 40 crea -30, -40 y +40.'**
  String get categorySplitLimitsHint;

  /// No description provided for @categorySplitCount.
  ///
  /// In es, this message translates to:
  /// **'Se crearán {count} categorías'**
  String categorySplitCount(int count);

  /// No description provided for @categorySplitNames.
  ///
  /// In es, this message translates to:
  /// **'Se llamarán «{first}»…'**
  String categorySplitNames(String first);

  /// No description provided for @categoryDivisionWeightClass.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get categoryDivisionWeightClass;

  /// No description provided for @categoryDivisionHeightClass.
  ///
  /// In es, this message translates to:
  /// **'Estatura'**
  String get categoryDivisionHeightClass;

  /// No description provided for @categoryFormatTitle.
  ///
  /// In es, this message translates to:
  /// **'Formato'**
  String get categoryFormatTitle;

  /// No description provided for @categoryFormatGroupsTitle.
  ///
  /// In es, this message translates to:
  /// **'Grupos'**
  String get categoryFormatGroupsTitle;

  /// No description provided for @categoryFormatElimination.
  ///
  /// In es, this message translates to:
  /// **'Eliminatoria'**
  String get categoryFormatElimination;

  /// No description provided for @categoryFormatEliminationSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get categoryFormatEliminationSoon;

  /// No description provided for @categoryTestsTitle.
  ///
  /// In es, this message translates to:
  /// **'Pruebas'**
  String get categoryTestsTitle;

  /// No description provided for @categoryTestsNone.
  ///
  /// In es, this message translates to:
  /// **'Compite con las reglas del evento. Las pruebas se eligen en Ajustes › Pruebas.'**
  String get categoryTestsNone;

  /// No description provided for @categoryTestsPlays.
  ///
  /// In es, this message translates to:
  /// **'Juega: {names}. Se cambian en Ajustes › Pruebas.'**
  String categoryTestsPlays(String names);

  /// No description provided for @categoryMatsTitle.
  ///
  /// In es, this message translates to:
  /// **'Tapices'**
  String get categoryMatsTitle;

  /// No description provided for @categoryEnrolled.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin inscritos} =1{1 inscrito} other{{count} inscritos}}'**
  String categoryEnrolled(int count);

  /// No description provided for @categoryFewEnrolled.
  ///
  /// In es, this message translates to:
  /// **'Pocos para un grupo: junta esta división con otra o crea los grupos a mano.'**
  String get categoryFewEnrolled;

  /// No description provided for @categoryBandTitle.
  ///
  /// In es, this message translates to:
  /// **'{min}-{max} años'**
  String categoryBandTitle(int min, int max);

  /// No description provided for @entriesUnpaid.
  ///
  /// In es, this message translates to:
  /// **'Sin pagar'**
  String get entriesUnpaid;

  /// No description provided for @prizesOrder.
  ///
  /// In es, this message translates to:
  /// **'Orden en Podios'**
  String get prizesOrder;

  /// No description provided for @prizesOrderHint.
  ///
  /// In es, this message translates to:
  /// **'Cómo ve la lista quien entrega las medallas. No lo cambia el ayudante.'**
  String get prizesOrderHint;

  /// No description provided for @prizesOrderLatest.
  ///
  /// In es, this message translates to:
  /// **'Lo último primero'**
  String get prizesOrderLatest;

  /// No description provided for @prizesOrderCategory.
  ///
  /// In es, this message translates to:
  /// **'Por categoría'**
  String get prizesOrderCategory;

  /// No description provided for @testsTitleOne.
  ///
  /// In es, this message translates to:
  /// **'Config. Deporte'**
  String get testsTitleOne;

  /// No description provided for @settingsAboutTestsOne.
  ///
  /// In es, this message translates to:
  /// **'El deporte del evento y todo lo suyo. Los cambios valen para los combates que empiecen desde ahora.'**
  String get settingsAboutTestsOne;

  /// No description provided for @settingsSectionTestsHintOne.
  ///
  /// In es, this message translates to:
  /// **'{name} y empates'**
  String settingsSectionTestsHintOne(String name);

  /// No description provided for @categoryPageAbout.
  ///
  /// In es, this message translates to:
  /// **'Edades, divisiones y cómo compite.'**
  String get categoryPageAbout;

  /// No description provided for @categoryAge.
  ///
  /// In es, this message translates to:
  /// **'{years, plural, =1{1 año} other{{years} años}}'**
  String categoryAge(int years);

  /// No description provided for @categoryAges.
  ///
  /// In es, this message translates to:
  /// **'{min}-{max} años'**
  String categoryAges(int min, int max);

  /// No description provided for @categoryAgeLess.
  ///
  /// In es, this message translates to:
  /// **'Un año menos: {end}'**
  String categoryAgeLess(String end);

  /// No description provided for @categoryAgeMore.
  ///
  /// In es, this message translates to:
  /// **'Un año más: {end}'**
  String categoryAgeMore(String end);

  /// No description provided for @categoryBornBetween.
  ///
  /// In es, this message translates to:
  /// **'Entran quienes tienen de {min} a {max} años el día del evento: nacidos del {from} al {to}.'**
  String categoryBornBetween(int min, int max, String from, String to);

  /// No description provided for @categoryTiesTitle.
  ///
  /// In es, this message translates to:
  /// **'Empates'**
  String get categoryTiesTitle;

  /// No description provided for @categoryTiesEvent.
  ///
  /// In es, this message translates to:
  /// **'Los del evento'**
  String get categoryTiesEvent;

  /// No description provided for @categoryTiesOwn.
  ///
  /// In es, this message translates to:
  /// **'Propios'**
  String get categoryTiesOwn;

  /// No description provided for @categoryTiesOwnHint.
  ///
  /// In es, this message translates to:
  /// **'Solo para esta categoría.'**
  String get categoryTiesOwnHint;

  /// No description provided for @categoryPrizesOwnHint.
  ///
  /// In es, this message translates to:
  /// **'Solo para esta categoría.'**
  String get categoryPrizesOwnHint;

  /// No description provided for @categoryOneLeg.
  ///
  /// In es, this message translates to:
  /// **'solo ida'**
  String get categoryOneLeg;

  /// No description provided for @categoryOwnSummary.
  ///
  /// In es, this message translates to:
  /// **'Propio: {value}'**
  String categoryOwnSummary(String value);

  /// No description provided for @categoryEventSummary.
  ///
  /// In es, this message translates to:
  /// **'Como el evento: {value}'**
  String categoryEventSummary(String value);

  /// No description provided for @categoryTestsAbout.
  ///
  /// In es, this message translates to:
  /// **'Qué pruebas juega {name}.'**
  String categoryTestsAbout(String name);

  /// No description provided for @categoryFormatAbout.
  ///
  /// In es, this message translates to:
  /// **'Cómo se enfrentan los participantes de {name}.'**
  String categoryFormatAbout(String name);

  /// No description provided for @categoryMatsAbout.
  ///
  /// In es, this message translates to:
  /// **'Dónde se juega lo de {name}.'**
  String categoryMatsAbout(String name);

  /// No description provided for @categoryPrizesAbout.
  ///
  /// In es, this message translates to:
  /// **'Qué medallas se dan en {name}.'**
  String categoryPrizesAbout(String name);

  /// No description provided for @categoryTiesAbout.
  ///
  /// In es, this message translates to:
  /// **'Cómo se deshace un empate en la clasificación de {name}.'**
  String categoryTiesAbout(String name);

  /// No description provided for @categoryTestsOrder.
  ///
  /// In es, this message translates to:
  /// **'En el orden en que se juegan'**
  String get categoryTestsOrder;

  /// No description provided for @categoryTestUp.
  ///
  /// In es, this message translates to:
  /// **'Subir {test}'**
  String categoryTestUp(String test);

  /// No description provided for @categoryTestDown.
  ///
  /// In es, this message translates to:
  /// **'Bajar {test}'**
  String categoryTestDown(String test);

  /// No description provided for @categoryFormatOwn.
  ///
  /// In es, this message translates to:
  /// **'Propio de esta categoría'**
  String get categoryFormatOwn;

  /// No description provided for @categoryFormatOwnHint.
  ///
  /// In es, this message translates to:
  /// **'Grupos o eliminatoria, y de cuántos.'**
  String get categoryFormatOwnHint;

  /// No description provided for @categoryFormatOwnTitle.
  ///
  /// In es, this message translates to:
  /// **'Formato propio'**
  String get categoryFormatOwnTitle;

  /// No description provided for @categoryFormatGroupsHint.
  ///
  /// In es, this message translates to:
  /// **'Todos contra todos dentro de cada grupo.'**
  String get categoryFormatGroupsHint;

  /// No description provided for @categoryMatchesBySize.
  ///
  /// In es, this message translates to:
  /// **'Grupo de 3: {three} enfrentamientos · de 4: {four} · de 5: {five}.'**
  String categoryMatchesBySize(int three, int four, int five);

  /// No description provided for @categoryAsEvent.
  ///
  /// In es, this message translates to:
  /// **'Como el evento'**
  String get categoryAsEvent;

  /// No description provided for @categoryRowAges.
  ///
  /// In es, this message translates to:
  /// **'De {min} a {max} años'**
  String categoryRowAges(int min, int max);

  /// No description provided for @categoryRowTests.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{sin pruebas} =1{1 prueba} other{{count} pruebas}}'**
  String categoryRowTests(num count);

  /// No description provided for @categoryRowGroups.
  ///
  /// In es, this message translates to:
  /// **'grupos'**
  String get categoryRowGroups;

  /// No description provided for @categoryTestAsIs.
  ///
  /// In es, this message translates to:
  /// **'Como la prueba'**
  String get categoryTestAsIs;

  /// No description provided for @categoryTestOwn.
  ///
  /// In es, this message translates to:
  /// **'Con variante'**
  String get categoryTestOwn;

  /// No description provided for @eventModeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo es el evento'**
  String get eventModeTitle;

  /// No description provided for @eventFormatAbout.
  ///
  /// In es, this message translates to:
  /// **'Cómo se enfrentan los participantes. Cada categoría puede tener el suyo.'**
  String get eventFormatAbout;

  /// No description provided for @rulebookPerTestLater.
  ///
  /// In es, this message translates to:
  /// **'Cuando añadas una prueba, aparecerá aquí para subir su reglamento.'**
  String get rulebookPerTestLater;

  /// No description provided for @documentSeenBy.
  ///
  /// In es, this message translates to:
  /// **'Lo ven: {who}'**
  String documentSeenBy(String who);

  /// No description provided for @documentEditShort.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get documentEditShort;

  /// No description provided for @testLadderDisqualification.
  ///
  /// In es, this message translates to:
  /// **'Descalificación'**
  String get testLadderDisqualification;

  /// No description provided for @testLadderLess.
  ///
  /// In es, this message translates to:
  /// **'{n}.ª advertencia: un punto menos'**
  String testLadderLess(int n);

  /// No description provided for @testLadderMore.
  ///
  /// In es, this message translates to:
  /// **'{n}.ª advertencia: un punto más'**
  String testLadderMore(int n);

  /// No description provided for @testReasonsEvent.
  ///
  /// In es, this message translates to:
  /// **'Los del deporte'**
  String get testReasonsEvent;

  /// No description provided for @testIndividualHint.
  ///
  /// In es, this message translates to:
  /// **'Cada participante por su cuenta.'**
  String get testIndividualHint;

  /// No description provided for @testTeamsHint.
  ///
  /// In es, this message translates to:
  /// **'Equipos con un número fijo de personas.'**
  String get testTeamsHint;

  /// No description provided for @testTeamsOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo con «Por equipos».'**
  String get testTeamsOnly;

  /// No description provided for @testPageAbout.
  ///
  /// In es, this message translates to:
  /// **'Todo lo de esta prueba en una sola página. Los cambios valen para los combates que empiecen desde ahora: los ya empezados siguen con sus reglas.'**
  String get testPageAbout;

  /// No description provided for @testPlaysElsewhere.
  ///
  /// In es, this message translates to:
  /// **'Qué categorías la juegan se elige en cada categoría (Categorías › Cómo compite › Pruebas).'**
  String get testPlaysElsewhere;

  /// No description provided for @testWarningsAbout.
  ///
  /// In es, this message translates to:
  /// **'Qué pasa con cada advertencia que recibe un participante en esta prueba.'**
  String get testWarningsAbout;

  /// No description provided for @testTiebreakAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir desempate'**
  String get testTiebreakAdd;

  /// No description provided for @matsRowEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin grupos'**
  String get matsRowEmpty;

  /// No description provided for @matsRowDisabled.
  ///
  /// In es, this message translates to:
  /// **'Sin grupos nuevos mientras esté fuera de uso'**
  String get matsRowDisabled;

  /// No description provided for @matsRowGroups.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 grupo} other{{count} grupos}}'**
  String matsRowGroups(int count);

  /// No description provided for @matsRowLive.
  ///
  /// In es, this message translates to:
  /// **'en juego'**
  String get matsRowLive;

  /// No description provided for @matsRowOff.
  ///
  /// In es, this message translates to:
  /// **'Fuera de uso'**
  String get matsRowOff;

  /// No description provided for @matsRowByQr.
  ///
  /// In es, this message translates to:
  /// **'Nueva persona por QR…'**
  String get matsRowByQr;

  /// No description provided for @matsRowsNote.
  ///
  /// In es, this message translates to:
  /// **'Un tapiz fuera de uso no recibe grupos nuevos ni enfrentamientos repartidos. «Mover grupos de tapiz» sigue en Directo.'**
  String get matsRowsNote;

  /// No description provided for @documentNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo documento'**
  String get documentNew;

  /// No description provided for @documentsTrail.
  ///
  /// In es, this message translates to:
  /// **'Reglamento y documentos'**
  String get documentsTrail;

  /// No description provided for @documentPageAbout.
  ///
  /// In es, this message translates to:
  /// **'Un archivo con su nombre, para qué sirve y quién puede verlo.'**
  String get documentPageAbout;

  /// No description provided for @documentFileCard.
  ///
  /// In es, this message translates to:
  /// **'Archivo'**
  String get documentFileCard;

  /// No description provided for @documentFileHint.
  ///
  /// In es, this message translates to:
  /// **'PDF de hasta 10 MB'**
  String get documentFileHint;

  /// No description provided for @documentChangeFile.
  ///
  /// In es, this message translates to:
  /// **'Cambiar archivo'**
  String get documentChangeFile;

  /// No description provided for @documentNameCard.
  ///
  /// In es, this message translates to:
  /// **'Nombre y para qué sirve'**
  String get documentNameCard;

  /// No description provided for @documentNameHint.
  ///
  /// In es, this message translates to:
  /// **'El que verá el personal en su lista de documentos.'**
  String get documentNameHint;

  /// No description provided for @documentDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Una frase basta.'**
  String get documentDescriptionHint;

  /// No description provided for @documentWhoHint.
  ///
  /// In es, this message translates to:
  /// **'El club lo ve siempre. Marca el resto del personal que lo necesita.'**
  String get documentWhoHint;

  /// No description provided for @prizesOrderLatestHint.
  ///
  /// In es, this message translates to:
  /// **'El grupo que acaba sube arriba.'**
  String get prizesOrderLatestHint;

  /// No description provided for @prizesOrderCategoryHint.
  ///
  /// In es, this message translates to:
  /// **'En el orden de las categorías.'**
  String get prizesOrderCategoryHint;

  /// No description provided for @prizesPerCategory.
  ///
  /// In es, this message translates to:
  /// **'Por categoría'**
  String get prizesPerCategory;

  /// No description provided for @prizesPerCategoryHint.
  ///
  /// In es, this message translates to:
  /// **'Todas siguen al evento salvo las que cambies.'**
  String get prizesPerCategoryHint;

  /// No description provided for @prizesCategoryOwn.
  ///
  /// In es, this message translates to:
  /// **'Propios'**
  String get prizesCategoryOwn;

  /// No description provided for @prizesCategoryAsEvent.
  ///
  /// In es, this message translates to:
  /// **'Como el evento'**
  String get prizesCategoryAsEvent;

  /// No description provided for @staffNewAbout.
  ///
  /// In es, this message translates to:
  /// **'Por email si tiene cuenta; por QR si ayuda sin cuenta.'**
  String get staffNewAbout;

  /// No description provided for @staffQrAbout.
  ///
  /// In es, this message translates to:
  /// **'Enséñale este código: entra sin registrarse.'**
  String get staffQrAbout;

  /// No description provided for @staffPersonAbout.
  ///
  /// In es, this message translates to:
  /// **'Su papel y lo que puede hacer.'**
  String get staffPersonAbout;

  /// No description provided for @clubAbout.
  ///
  /// In es, this message translates to:
  /// **'Sus inscritos y su listado.'**
  String get clubAbout;

  /// No description provided for @tieCriteriaTitle.
  ///
  /// In es, this message translates to:
  /// **'Criterios, en orden'**
  String get tieCriteriaTitle;

  /// No description provided for @criterionDown.
  ///
  /// In es, this message translates to:
  /// **'Bajar «{name}»'**
  String criterionDown(String name);

  /// No description provided for @rulebookGeneralAbout.
  ///
  /// In es, this message translates to:
  /// **'Las normas comunes a todo el evento.'**
  String get rulebookGeneralAbout;

  /// No description provided for @clubsEntrantWaiting.
  ///
  /// In es, this message translates to:
  /// **'en cola'**
  String get clubsEntrantWaiting;

  /// No description provided for @clubsEntrantPlaying.
  ///
  /// In es, this message translates to:
  /// **'va {position}.º'**
  String clubsEntrantPlaying(int position);

  /// No description provided for @clubsEntrantFinished.
  ///
  /// In es, this message translates to:
  /// **'acabó {position}.º'**
  String clubsEntrantFinished(int position);

  /// No description provided for @clubsEntrantDisqualified.
  ///
  /// In es, this message translates to:
  /// **'Descalificado en un enfrentamiento'**
  String get clubsEntrantDisqualified;

  /// No description provided for @categoryRowMats.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Tapiz {mats}} other{Tapices {mats}}}'**
  String categoryRowMats(int count, String mats);

  /// No description provided for @testReasonsAlsoGeneral.
  ///
  /// In es, this message translates to:
  /// **'Ver también las generales'**
  String get testReasonsAlsoGeneral;

  /// No description provided for @reportTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisar de un problema'**
  String get reportTitle;

  /// No description provided for @reportWhat.
  ///
  /// In es, this message translates to:
  /// **'¿Qué ha pasado?'**
  String get reportWhat;

  /// No description provided for @reportEvent.
  ///
  /// In es, this message translates to:
  /// **'¿En qué evento?'**
  String get reportEvent;

  /// No description provided for @reportEventRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige el evento.'**
  String get reportEventRequired;

  /// No description provided for @reportNoEvents.
  ///
  /// In es, this message translates to:
  /// **'No tienes ningún evento. Elige «Algo no funciona».'**
  String get reportNoEvents;

  /// No description provided for @reportReason.
  ///
  /// In es, this message translates to:
  /// **'En pocas palabras'**
  String get reportReason;

  /// No description provided for @reportReasonRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe en pocas palabras qué ha pasado.'**
  String get reportReasonRequired;

  /// No description provided for @reportDescription.
  ///
  /// In es, this message translates to:
  /// **'Cuéntalo con detalle'**
  String get reportDescription;

  /// No description provided for @reportDescriptionHint.
  ///
  /// In es, this message translates to:
  /// **'Qué hacías, en qué pantalla y qué esperabas. No escribas datos de otras personas si no hacen falta.'**
  String get reportDescriptionHint;

  /// No description provided for @reportDescriptionRequired.
  ///
  /// In es, this message translates to:
  /// **'Cuenta qué hacías y qué ha pasado.'**
  String get reportDescriptionRequired;

  /// No description provided for @reportSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar aviso'**
  String get reportSend;

  /// No description provided for @reportSent.
  ///
  /// In es, this message translates to:
  /// **'Aviso enviado.'**
  String get reportSent;

  /// No description provided for @reportSentHint.
  ///
  /// In es, this message translates to:
  /// **'Puedes ver cómo va en «Tus avisos».'**
  String get reportSentHint;

  /// No description provided for @reportNotSent.
  ///
  /// In es, this message translates to:
  /// **'No se ha enviado.'**
  String get reportNotSent;

  /// No description provided for @reportOffline.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión. Lo que has escrito sigue aquí: vuelve a intentarlo.'**
  String get reportOffline;

  /// No description provided for @reportsMine.
  ///
  /// In es, this message translates to:
  /// **'Tus avisos'**
  String get reportsMine;

  /// No description provided for @reportsMineEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás en qué punto está cada aviso que envíes.'**
  String get reportsMineEmpty;

  /// No description provided for @reportToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get reportToday;

  /// No description provided for @eventBlockedTag.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado'**
  String get eventBlockedTag;

  /// No description provided for @eventBlockedTitle.
  ///
  /// In es, this message translates to:
  /// **'Evento bloqueado.'**
  String get eventBlockedTitle;

  /// No description provided for @eventBlockedBand.
  ///
  /// In es, this message translates to:
  /// **'Brackety lo está revisando: puedes consultarlo, pero no cambiar nada.'**
  String get eventBlockedBand;

  /// No description provided for @homeBlockedNote.
  ///
  /// In es, this message translates to:
  /// **'Brackety lo está revisando. Puedes consultarlo, pero no cambiar nada.'**
  String get homeBlockedNote;

  /// No description provided for @homeSeeEvent.
  ///
  /// In es, this message translates to:
  /// **'Ver el evento'**
  String get homeSeeEvent;

  /// No description provided for @eventBlockedPending.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 acción espera} other{{count} acciones esperan}} en este dispositivo.'**
  String eventBlockedPending(int count);

  /// No description provided for @eventBlockedPendingHint.
  ///
  /// In es, this message translates to:
  /// **'Lo apuntado sin conexión se enviará cuando se desbloquee. No cierres sesión.'**
  String get eventBlockedPendingHint;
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
