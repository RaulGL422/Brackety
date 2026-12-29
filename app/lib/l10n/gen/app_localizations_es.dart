// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get liveNow => 'Ahora';

  @override
  String get liveLegendDone => 'Disputado';

  @override
  String get liveLegendLive => 'En curso';

  @override
  String get liveLegendTodo => 'Por disputar';

  @override
  String liveAgendaEnds(String time) {
    return 'Acaba hacia las $time';
  }

  @override
  String liveAgendaDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grupos disputados',
      one: '1 grupo disputado',
    );
    return '$_temp0';
  }

  @override
  String liveAgendaTimes(String from, String to) {
    return 'de $from a $to';
  }

  @override
  String get liveNotStarted =>
      'El evento aún no ha comenzado. El día del evento verás aquí lo que falta para comenzarlo.';

  @override
  String liveFinishedAt(String time) {
    return 'Finalizado a las $time';
  }

  @override
  String liveStartedAt(String time) {
    return 'En curso desde las $time';
  }

  @override
  String get liveRecentTitle => 'Últimos resultados';

  @override
  String get liveRecentEmpty => 'Aún no ha acabado ningún combate.';

  @override
  String liveRecentMore(int count) {
    return 'Ver más (quedan $count)';
  }

  @override
  String matShort(int mat) {
    return 'Tapiz $mat';
  }

  @override
  String get liveRecentAllMats => 'Todos';

  @override
  String get liveResultDraw => 'Empate';

  @override
  String liveResultDisqualified(String name) {
    return 'Descalificación de $name';
  }

  @override
  String get liveTagDisqualified => 'Descalificación';

  @override
  String get liveTagMatManager => 'Decidió el encargado';

  @override
  String liveResultLength(String length) {
    return 'Duró $length';
  }

  @override
  String get matsMoveGroups => 'Mover grupos entre tapices';

  @override
  String get matsInUse => 'En uso';

  @override
  String get matsChange => 'Cambiar';

  @override
  String matsChooseMatManager(int mat) {
    return 'Encargado del tapiz $mat';
  }

  @override
  String matsGroupsProgress(int groups, String progress) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups grupos',
      one: '1 grupo',
    );
    return '$_temp0, $progress combates';
  }

  @override
  String get importOpsHint =>
      'Si el móvil o la tableta de un encargado perdió la conexión, guarda sus acciones en un archivo desde el icono de la nube. Súbelo aquí tal cual, sin abrirlo ni editarlo: va firmado por ese dispositivo.';

  @override
  String get importOpsPick => 'Subir archivo del dispositivo';

  @override
  String get importOpsUnsigned =>
      'El archivo no lleva firma: es de una versión anterior. Actualiza la app del dispositivo y guárdalo otra vez.';

  @override
  String get importOpsBadSignature =>
      'El archivo se ha cambiado después de guardarlo, o no es de un dispositivo. No se ha importado nada.';

  @override
  String get importOpsOtherMat =>
      'El archivo tiene combates de un tapiz que no es de ese encargado. No se ha importado nada.';

  @override
  String get importOpsNotStaff =>
      'Quien firmó el archivo no puede puntuar en este evento. No se ha importado nada.';

  @override
  String get importOpsOutOfTime =>
      'El archivo tiene acciones de antes de comenzar el evento o de más tarde que ahora. No se ha importado nada.';

  @override
  String get resultsByGroup => 'Por grupos';

  @override
  String get resultsByCategory => 'Por categoría';

  @override
  String get resultsGlobal => 'Global';

  @override
  String get resultsSearch => 'Buscar por nombre';

  @override
  String get resultsExport => 'Exportar clasificaciones';

  @override
  String get resultsNoMatch => 'Nadie con ese nombre.';

  @override
  String resultsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get resultsShowLess => 'Ver menos';

  @override
  String resultsShowAll(int count) {
    return 'Ver los $count';
  }

  @override
  String get settingsSectionDownloads => 'Descargas y copias';

  @override
  String get settingsSectionDownloadsHint =>
      'Archivos del evento y copia completa';

  @override
  String get settingsGroupEvent => 'El evento';

  @override
  String get settingsGroupCompetition => 'Deporte';

  @override
  String get settingsGroupPeople => 'Personas';

  @override
  String get settingsGroupData => 'Datos';

  @override
  String get settingsAboutEvent =>
      'Cómo se llama, cuándo y dónde es, y cómo se compite.';

  @override
  String get settingsAboutRulebook =>
      'Los reglamentos y demás documentos del evento.';

  @override
  String get settingsAboutCategories =>
      'Quién compite en cada categoría y cómo.';

  @override
  String get settingsAboutTests =>
      'Las pruebas del evento. Toca una para ver y cambiar todo lo suyo.';

  @override
  String get settingsAboutStaff =>
      'Quién ayuda en el evento y qué puede hacer cada uno.';

  @override
  String get settingsAboutOrganizations =>
      'Los clubes que inscriben participantes.';

  @override
  String get settingsAboutDownloads =>
      'Los archivos del evento, su copia completa y quién descargó datos personales.';

  @override
  String get downloadsWebOnly =>
      'Las descargas se hacen desde la web, en un ordenador.';

  @override
  String get downloadsFiles => 'Archivos';

  @override
  String get downloadsCustomHint => 'Elige columnas, filtros y orden';

  @override
  String get downloadsCopies => 'Copias';

  @override
  String get downloadsFullHint => 'Todo el evento en un archivo .zip';

  @override
  String get downloadsImportResultsHint =>
      'Los resultados del servidor del pabellón';

  @override
  String syncExportUnsigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count acciones no se han guardado: este dispositivo nunca abrió su tapiz con conexión',
      one: '1 acción no se ha guardado: este dispositivo nunca abrió su tapiz con conexión',
    );
    return '$_temp0';
  }

  @override
  String get draftGhostTeamPanelHint =>
      'Hasta 3 equipos comodín: combaten pero no puntúan. Uno de otro grupo lo es siempre.';

  @override
  String get teamJoinsAsWildcard => 'Toca para que entre como equipo comodín';

  @override
  String get ghostTeamPageTitle => 'Formar equipo comodín';

  @override
  String get ghostTeamSearch => 'Buscar alumno';

  @override
  String get formGhostTeam => 'Formar equipo comodín con alumnos sueltos';

  @override
  String get teamPickWildcards => 'Elegir comodines';

  @override
  String get matLaterTest =>
      'Después: primero se acaba la prueba anterior en este tapiz';

  @override
  String matReservedElsewhere(int mat) {
    return 'Alguien de este combate lo espera ahora el tapiz $mat';
  }

  @override
  String get matAfterIndividual => 'Después de tu grupo individual';

  @override
  String matPlannedAt(String time) {
    return 'Previsto hacia las $time';
  }

  @override
  String get controlMenu => 'Cambiar';

  @override
  String get permissionMoveGroups => 'Mover grupos entre tapices';

  @override
  String get permissionPersonalData => 'Descargar datos personales';

  @override
  String get matGroupsTitle => 'Grupos por tapiz';

  @override
  String matGroupsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terminados',
      one: '1 terminado',
    );
    return '$_temp0';
  }

  @override
  String get matGroupsEmpty => 'Sin grupos por acabar';

  @override
  String matGroupsMoveGroup(int number) {
    return 'Mover el grupo $number';
  }

  @override
  String get matGroupsInProgress => 'En combate: no se puede mover';

  @override
  String matGroupsProgress(int played, int matches) {
    return '$played de $matches disputados';
  }

  @override
  String get matGroupsDisabled => 'Inhabilitado';

  @override
  String matGroupsDropHere(int number) {
    return 'Suelta aquí para moverlo al tapiz $number';
  }

  @override
  String matGroupsGroup(int number, String category) {
    return 'Grupo $number · $category';
  }

  @override
  String get matGroupsDragHint =>
      'Mantén pulsado un grupo y arrástralo a otro tapiz, o usa «Mover a…».';

  @override
  String get controlDone => 'Hecho';

  @override
  String get controlError =>
      'No se pudo hacer el cambio. Recarga y vuelve a intentarlo.';

  @override
  String get controlMatchInProgress =>
      'Hay un combate de este grupo en curso: espera a que acabe.';

  @override
  String get controlMatchNotPending =>
      'Ese combate ya ha empezado: no se puede cambiar.';

  @override
  String get controlMatIsDisabled =>
      'Ese tapiz está inhabilitado: reactívalo o elige otro.';

  @override
  String get controlOrderChanged =>
      'Los combates han cambiado mientras tanto: recarga y vuelve a ordenarlos.';

  @override
  String get controlTeamSize => 'Los equipos tienen que quedar de 2 o 3.';

  @override
  String get controlGroupStarted =>
      'El grupo de esos equipos ya ha empezado: sus equipos ya no cambian.';

  @override
  String get controlSameFighter =>
      'Esa persona ya lucha en el grupo del otro equipo (como comodín).';

  @override
  String get controlMatInReview =>
      'Un combate de este tapiz espera revisión: resuélvela antes.';

  @override
  String get controlMatBusy =>
      'Hay un combate en curso en este tapiz: espera a que acabe.';

  @override
  String get controlDisableMat => 'Inhabilitar tapiz';

  @override
  String controlDisableMatTitle(int number) {
    return '¿Inhabilitar el tapiz $number?';
  }

  @override
  String get controlDisableMatBody =>
      'Elige a qué tapiz va cada grupo con combates pendientes (Automático: el que acabe antes). Los combates de equipos se reparten entre los demás tapices. Para volver a usarlo, «Reactivar tapiz» en Tapices le devuelve su encargado.';

  @override
  String controlMatDisabled(int groups, int pool) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups grupos movidos',
      one: '1 grupo movido',
      zero: 'ningún grupo movido',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pool,
      locale: localeName,
      other: ', $pool combates de equipos vuelven al bote',
      one: ', 1 combate de equipos vuelve al bote',
      zero: '',
    );
    return 'Tapiz inhabilitado: $_temp0$_temp1.';
  }

  @override
  String get controlPickMat => '¿A qué tapiz?';

  @override
  String get controlEnableMat => 'Reactivar tapiz';

  @override
  String controlMatEnabled(int number) {
    return 'Tapiz $number reactivado con su encargado.';
  }

  @override
  String get controlMatNotDisabled => 'Este tapiz ya está en uso.';

  @override
  String get controlMatManagerTaken =>
      'Su encargado ya no está libre: asígnale uno en Configuración.';

  @override
  String get matDisabled => 'Inhabilitado';

  @override
  String matDisabledSince(String time) {
    return 'Inhabilitado desde las $time';
  }

  @override
  String matDisabledMatManager(String name) {
    return 'Encargado: $name';
  }

  @override
  String get controlNoOtherMat => 'No hay otro tapiz en uso.';

  @override
  String controlMatOption(int number, String matManager, int pending) {
    String _temp0 = intl.Intl.pluralLogic(
      pending,
      locale: localeName,
      other: '$pending pendientes',
      one: '1 pendiente',
      zero: 'sin combates pendientes',
    );
    return 'Tapiz $number · $matManager · $_temp0';
  }

  @override
  String get controlMoveMatch => 'Mover este combate a otro tapiz';

  @override
  String get controlWaiveRest => 'Dejar empezar sin esperar el descanso';

  @override
  String get controlWaiveRestTitle => '¿Empezar sin el descanso mínimo?';

  @override
  String controlWaiveRestBody(String red, String blue) {
    return '$red contra $blue podrá empezar aunque alguien no haya descansado. Queda registrado quién lo permitió.';
  }

  @override
  String get controlConfirm => 'Sí, permitir';

  @override
  String get controlMoveGroup => 'Mover el grupo a otro tapiz';

  @override
  String get controlReorder => 'Cambiar el orden de los combates';

  @override
  String get controlReorderHint =>
      'Arrastra para ordenar los combates pendientes. Los jugados no cambian.';

  @override
  String get controlMoveMember => 'Mover un alumno a otro equipo';

  @override
  String get controlMoveMemberWho => '¿Quién se cambia?';

  @override
  String get controlMoveMemberTo => '¿A qué equipo?';

  @override
  String get settingsMatNeedsMatManager =>
      'Ese tapiz tiene combates por jugar: no puede quedarse sin encargado. Pon otro encargado o espera a que acaben.';

  @override
  String get refusalResting =>
      'Todavía no: alguien de este combate no ha cumplido el descanso mínimo desde su último combate. Espera a que se desbloquee en el tablero.';

  @override
  String cornerFightingNow(int mat) {
    return 'Luchando en el tapiz $mat';
  }

  @override
  String cornerFighting(int mat, String time) {
    return 'Luchando en el tapiz $mat · libre hacia las $time';
  }

  @override
  String cornerResting(String time) {
    return 'Descansando hasta las $time';
  }

  @override
  String cornerPending(int count, String mats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le quedan $count combates',
      one: 'Le queda otro combate',
    );
    return '$_temp0 en tapiz $mats';
  }

  @override
  String cornerPendingHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le quedan $count combates',
      one: 'Le queda otro combate',
    );
    return '$_temp0';
  }

  @override
  String get rulebookTitle => 'Reglamento y documentos';

  @override
  String get rulebookTitleEvent => 'Reglamento y documentos';

  @override
  String get rulebookHint =>
      'El PDF con el reglamento general. Los encargados lo abren desde «Documentos» en su tapiz, también en el portátil del pabellón (va dentro del paquete del evento).';

  @override
  String get rulebookGeneralNone => 'Todavía no hay reglamento general.';

  @override
  String get rulebookPerTest => 'Reglamento de cada prueba';

  @override
  String get rulebookPerTestHint =>
      'Las normas propias de cada prueba. Quien la lleva lo abre desde ella durante el evento.';

  @override
  String get rulebookNone => 'Sin reglamento';

  @override
  String get rulebookUpload => 'Subir PDF';

  @override
  String get rulebookReplace => 'Cambiar PDF';

  @override
  String get rulebookOpen => 'Ver reglamento';

  @override
  String get rulebookRemove => 'Quitar';

  @override
  String get rulebookChange => 'Cambiar';

  @override
  String get rulebookUploaded => 'Reglamento subido';

  @override
  String get rulebookUploadError =>
      'No se pudo subir: tiene que ser un PDF de hasta 10 MB.';

  @override
  String get rulebookUploadFailed =>
      'No se pudo subir el reglamento. Comprueba la conexión e inténtalo otra vez.';

  @override
  String get fileUploadWebOnly =>
      'Subir archivos solo se puede desde la web por ahora.';

  @override
  String get rulebookRemoveError => 'No se pudo quitar el reglamento.';

  @override
  String get rulebookOpenError =>
      'No se pudo abrir el reglamento. Comprueba la conexión.';

  @override
  String get appTitle => 'Brackety';

  @override
  String get navConnection => 'Conexión';

  @override
  String get connectionSupportHint =>
      'Servidor, versión y día del servidor. Solo soporte.';

  @override
  String get loading => 'Cargando…';

  @override
  String get noServer => 'No hay conexión con el servidor.';

  @override
  String get unexpectedError => 'Algo ha ido mal. Inténtalo de nuevo.';

  @override
  String tooManyRequests(int seconds) {
    return 'Demasiadas peticiones. Espera $seconds s y vuelve a intentarlo.';
  }

  @override
  String get tooManyRequestsWait =>
      'Demasiadas peticiones. Espera un momento y vuelve a intentarlo.';

  @override
  String get continueAction => 'Continuar';

  @override
  String get fieldRequired => 'Campo obligatorio.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailInvalid => 'Escribe un email válido.';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get passwordHint => 'Mínimo 10 caracteres.';

  @override
  String get passwordTooShort =>
      'La contraseña necesita al menos 10 caracteres.';

  @override
  String get passwordTooLong =>
      'La contraseña admite como máximo 128 caracteres.';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get goToLogin => 'Ir a iniciar sesión';

  @override
  String get loginTitle => 'Entrar';

  @override
  String get loginSubmit => 'Entrar';

  @override
  String get loginInvalid => 'Email o contraseña incorrectos.';

  @override
  String loginLocked(String lockId) {
    return 'Cuenta bloqueada 15 minutos por demasiados intentos fallidos. Si necesitas ayuda, indica el código $lockId.';
  }

  @override
  String get loginForgot => '¿Has olvidado la contraseña?';

  @override
  String get loginNoAccount => '¿Aún no tienes cuenta?';

  @override
  String get loginPasswordChanged =>
      'Contraseña cambiada. Ya puedes entrar con la nueva.';

  @override
  String get loginDemoAccounts => 'Cuentas de prueba (solo en desarrollo)';

  @override
  String get restoreTitle => 'Cuenta pendiente de borrado';

  @override
  String restoreBody(String date) {
    return 'Tu cuenta se borrará el $date. ¿Quieres recuperarla?';
  }

  @override
  String get restoreConfirm => 'Recuperar cuenta';

  @override
  String get restoreExpired =>
      'Ha pasado demasiado tiempo. Vuelve a entrar para recuperar la cuenta.';

  @override
  String get registerTitle => 'Crear una cuenta';

  @override
  String get registerSubmit => 'Crear la cuenta';

  @override
  String get registerBirthDate => 'Fecha de nacimiento';

  @override
  String get registerUnderage =>
      'Los menores de 14 años no pueden crear su propia cuenta. Su padre, madre o tutor lo da de alta desde su cuenta añadiendo un perfil de menor (disponible próximamente).';

  @override
  String get registerProfile => 'Tipo de cuenta';

  @override
  String get registerProfileRequired => 'Elige el tipo de cuenta.';

  @override
  String get profileClub => 'Club';

  @override
  String get profileClubHint =>
      'Organiza eventos e inscribe a sus deportistas.';

  @override
  String get profileExternalEntity => 'Entidad externa';

  @override
  String get profileExternalEntityHint =>
      'Federación, ayuntamiento u otra entidad que organiza eventos.';

  @override
  String get profileHelper => 'Ayudante';

  @override
  String get profileHelperHint =>
      'Colabora en los eventos: grupos, mesa o llevar un tapiz.';

  @override
  String get profileExternal => 'Externo';

  @override
  String get profileExternalHint =>
      'Sigue eventos y resultados sin pertenecer a un club.';

  @override
  String get profileStudent => 'Alumno';

  @override
  String get profileStudentHint => 'Deportista que compite con su club.';

  @override
  String registerAccept(String terms, String privacy) {
    return 'Acepto los $terms y la $privacy.';
  }

  @override
  String get registerAcceptRequired => 'Debes aceptarlos para crear la cuenta.';

  @override
  String get registerOrganizationName => 'Nombre de la organización';

  @override
  String get registerOrganizationNameLength => 'Entre 2 y 200 caracteres.';

  @override
  String get registerTaxId => 'CIF';

  @override
  String get registerTaxIdHelper =>
      'Lo revisamos antes de que pueda publicar eventos.';

  @override
  String get registerTaxIdInvalid => 'CIF no válido.';

  @override
  String get registerRepresentative =>
      'Soy mayor de edad y represento a esta organización.';

  @override
  String get registerRepresentativeRequired =>
      'Debes confirmarlo para registrar la organización.';

  @override
  String get checkEmailTitle => 'Revisa tu email';

  @override
  String get checkEmailBody =>
      'Te hemos enviado un email. Abre su enlace para verificar la cuenta; caduca en 24 horas.';

  @override
  String get resendEmail => 'Reenviar el email';

  @override
  String get resendSent => 'Email enviado.';

  @override
  String get verifyBanner =>
      'Verifica tu email: algunas acciones lo necesitan.';

  @override
  String get verifyTitle => 'Verificar email';

  @override
  String get verifySuccess => 'Email verificado. ¡Gracias!';

  @override
  String get linkInvalid => 'El enlace no es válido o ha caducado.';

  @override
  String get forgotTitle => '¿Has olvidado la contraseña?';

  @override
  String get forgotIntro =>
      'Escribe el email de tu cuenta y te enviaremos un enlace para elegir otra.';

  @override
  String get forgotSubmit => 'Enviar el enlace';

  @override
  String get resetTitle => 'Elige otra contraseña';

  @override
  String get resetNewPassword => 'Contraseña nueva';

  @override
  String get resetConfirmPassword => 'Repítela';

  @override
  String get resetMismatch => 'Las contraseñas no coinciden.';

  @override
  String get resetSubmit => 'Guardar la contraseña';

  @override
  String get resetRequestNew => 'Pedir otro enlace';

  @override
  String get registerSubtitle =>
      'Brackety es gratuito. Lo que pidamos depende de cómo lo vayas a usar.';

  @override
  String get registerHaveAccountQuestion => '¿Ya tienes cuenta?';

  @override
  String get registerProfileHint => 'Elige uno';

  @override
  String get registerSectionClub => 'Tu club';

  @override
  String get registerSectionOrganization => 'Tu entidad';

  @override
  String get registerSectionYou => 'Tus datos';

  @override
  String get registerSectionAccount => 'Tu cuenta';

  @override
  String get registerClubName => 'Nombre del club';

  @override
  String get registerRepresentativeClub =>
      'Soy mayor de edad y represento a este club.';

  @override
  String registerFormErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count cosas por revisar. Te llevamos a la primera.',
      one: 'Falta una cosa por revisar. Te llevamos a ella.',
    );
    return '$_temp0';
  }

  @override
  String get registerAcceptTick => 'Marca la casilla para crear la cuenta.';

  @override
  String get emailMissingDomain =>
      'Falta el final del email, como «.es» o «.com».';

  @override
  String passwordRuleLength(int min) {
    return 'Al menos $min caracteres';
  }

  @override
  String passwordRuleProgress(int min, int count) {
    return 'Al menos $min caracteres (llevas $count)';
  }

  @override
  String get passwordRuleMatch => 'Coinciden';

  @override
  String checkEmailSentTo(String email) {
    return 'Te hemos enviado un enlace a $email. Ábrelo para activar la cuenta: caduca en 24 horas.';
  }

  @override
  String get checkEmailSpam => 'Si no lo ves, mira en spam o en promociones.';

  @override
  String get checkEmailThenSignIn =>
      'Después entra con tu email y tu contraseña.';

  @override
  String get forgotQrHint =>
      '¿Entras con el usuario que te dio el club? Pide al club un QR nuevo.';

  @override
  String get forgotRemembered => '¿Ya la recuerdas?';

  @override
  String forgotSentTo(String email) {
    return 'Si hay una cuenta con $email, ya tiene un email con el enlace. Caduca en 1 hora.';
  }

  @override
  String get forgotCloseHint =>
      'Puedes cerrar esta pantalla: el enlace te trae de vuelta.';

  @override
  String get forgotBackToLogin => 'Volver a entrar';

  @override
  String get forgotOtherEmail => 'Probar con otro email';

  @override
  String get resetSubtitle =>
      'Al guardarla se cierran todas las sesiones abiertas con la contraseña anterior; después entras con la nueva.';

  @override
  String get resetLinkExpiredTitle => 'Este enlace ya no sirve';

  @override
  String get resetLinkExpired =>
      'Los enlaces para cambiar la contraseña caducan en 1 hora y sirven una sola vez.';

  @override
  String get resetLinkExpiredNext =>
      'Pide otro y ábrelo desde el último email que te llegue.';

  @override
  String qrAccessOpenSession(String email) {
    return 'Este dispositivo ya tiene una sesión abierta con $email.';
  }

  @override
  String get qrAccessOpenSessionUnnamed =>
      'Este dispositivo ya tiene una sesión abierta.';

  @override
  String get qrAccessIfYouEnter => 'Si entras con el QR:';

  @override
  String get qrAccessEndsSession => 'Se cierra esa sesión en este dispositivo.';

  @override
  String get qrAccessOnlyEvent =>
      'Entras solo en el evento del club y mientras dure la fase.';

  @override
  String get qrAccessKeepSession => 'Seguir con mi cuenta';

  @override
  String get logout => 'Salir';

  @override
  String get eventsTitle => 'Mis eventos';

  @override
  String get homeLive => 'En curso';

  @override
  String get homeUpcoming => 'Próximos';

  @override
  String get homeFinished => 'Finalizados';

  @override
  String homeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
    );
    return '$_temp0';
  }

  @override
  String get homeLiveToday => 'En curso hoy';

  @override
  String homePhase(int number) {
    return 'Fase $number';
  }

  @override
  String homePhaseOf(int number, int total) {
    return 'Fase $number de $total';
  }

  @override
  String get homePhaseDone => 'Terminada';

  @override
  String get homePhaseLive => 'En curso';

  @override
  String get homePhaseRail =>
      'Fases de la liga: desliza para ver más y toca una para abrirla';

  @override
  String homeOpenPhase(int number) {
    return 'Abrir la fase $number';
  }

  @override
  String get homeOpenEvent => 'Abrir el evento';

  @override
  String homePreparePhase(int number) {
    return 'Preparar la fase $number';
  }

  @override
  String get homePrepareEvent => 'Preparar el evento';

  @override
  String get homeSeeLeague => 'Ver la liga y sus fases';

  @override
  String get homeEnterEvent => 'Entrar al evento';

  @override
  String homeOpenMyMat(int number) {
    return 'Abrir mi tapiz $number';
  }

  @override
  String get eventSections => 'Secciones del evento';

  @override
  String get eventTabMatches => 'Combates';

  @override
  String get eventTabStandings => 'Clasificación';

  @override
  String get eventTabRulebook => 'Reglamento';

  @override
  String get eventTabMore => 'Más';

  @override
  String get standingsOffline => 'Sin conexión: la clasificación necesita red.';

  @override
  String get standingsDraft => 'Provisional';

  @override
  String get standingsDone => 'Acabado';

  @override
  String get homeMat => 'Tapiz';

  @override
  String get homeRoleClub => 'Lo organizas tú';

  @override
  String get homeRoleMatManager => 'Encargado';

  @override
  String homeRoleMatManagerMat(int number) {
    return 'Encargado del tapiz $number';
  }

  @override
  String get homeRoleHelper => 'Ayudante';

  @override
  String get homeTasks => 'Tus tareas';

  @override
  String homeTasksMore(int count) {
    return 'y $count más';
  }

  @override
  String get homeTask => 'Tarea';

  @override
  String get homeTaskPending => 'Por decidir';

  @override
  String homeClubNote(String date) {
    return 'Empieza el $date. Hasta entonces puedes preparar inscripciones, grupos y tapices.';
  }

  @override
  String get homeClubNoteToday =>
      'Es hoy. Empiézalo desde su panel cuando estéis listos; hasta entonces puedes preparar inscripciones, grupos y tapices.';

  @override
  String homeMatNote(String date) {
    return 'Tu tapiz se abre el $date, cuando el club empiece.';
  }

  @override
  String homeSeeAllFinished(int count) {
    return 'Ver los $count finalizados';
  }

  @override
  String get homeSeeFewerFinished => 'Ver menos';

  @override
  String homeLeaguePhases(int count) {
    return 'Liga de $count fases';
  }

  @override
  String get homeEmptyTitle => 'Aún no tienes eventos';

  @override
  String get homeEmptyOrganizer =>
      'Aquí aparecerán las ligas y competiciones que organices y aquellas en las que ayudes o arbitres.';

  @override
  String get homeEmptyHelper =>
      'Cuando un club te añada a una liga o una competición, aparecerá aquí con lo que puedes hacer en ella.';

  @override
  String get homeCreateFirst => 'Crear el primer evento';

  @override
  String get homeChooseTask => '¿Qué quieres abrir?';

  @override
  String get newEventButton => 'Nuevo evento';

  @override
  String get newEventTitle => 'Nuevo evento';

  @override
  String get newEventHint =>
      'Las categorías, los inscritos y los encargados se añaden después desde su panel.';

  @override
  String get newEventName => 'Nombre del evento';

  @override
  String get newEventMats => 'Tapices';

  @override
  String newEventMatsInvalid(int max) {
    return 'Entre 1 y $max';
  }

  @override
  String get newEventCreate => 'Crear torneo';

  @override
  String get newEventDone => 'Evento creado';

  @override
  String get newEventCreateLeague => 'Crear liga';

  @override
  String get newEventTournament => 'Torneo';

  @override
  String get newEventLeague => 'Liga';

  @override
  String get newEventTournamentHint => 'Un solo día.';

  @override
  String get newEventLeagueHint =>
      'Varias jornadas que suman; esta es la primera.';

  @override
  String get optionTeamCategoriesInUse =>
      'No se puede apagar: hay categorías por equipos. Pásalas a individuales o bórralas antes.';

  @override
  String get startReady => 'Todo listo para comenzar';

  @override
  String get startReview => 'Antes de comenzar, revisa';

  @override
  String get startBlocked => 'No se puede comenzar';

  @override
  String get startFootReady =>
      'Hasta comenzarlo no se crean grupos ni se lleva ningún tapiz.';

  @override
  String get startFootWarnings => 'Puedes comenzar igualmente.';

  @override
  String get startFootBlocked => 'Avisa a quien administra el servidor.';

  @override
  String get checkDone => 'Hecho.';

  @override
  String get checkWarning => 'Aviso.';

  @override
  String get checkNote => 'Nota.';

  @override
  String get checkBlocked => 'Bloqueado.';

  @override
  String get checkNoPrivacy => 'El servidor no tiene contacto de privacidad.';

  @override
  String get checkNoEntries =>
      'Nadie inscrito todavía: se puede inscribir el mismo día.';

  @override
  String checkEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscritos',
      one: '1 inscrito',
    );
    return '$_temp0';
  }

  @override
  String checkEntriesInCategories(int count, int categories) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscritos',
      one: '1 inscrito',
    );
    return '$_temp0 en $categories categorías';
  }

  @override
  String checkOutside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count inscritos fuera de las categorías: no entrarán en ningún grupo',
      one: '1 inscrito fuera de las categorías: no entrará en ningún grupo',
    );
    return '$_temp0';
  }

  @override
  String checkNoHeight(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin estatura: no podrán entrar en un grupo',
      one: '1 sin estatura: no podrá entrar en un grupo',
    );
    return '$_temp0';
  }

  @override
  String checkNoWeight(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sin peso: no podrán entrar en un grupo',
      one: '1 sin peso: no podrá entrar en un grupo',
    );
    return '$_temp0';
  }

  @override
  String checkRules(String length, int points) {
    return 'Combates de $length, a $points puntos';
  }

  @override
  String checkRulesNoLimit(String length) {
    return 'Combates de $length, sin límite de puntos';
  }

  @override
  String checkRulesWithTeams(String rules, String length) {
    return '$rules; equipos de $length';
  }

  @override
  String get checkTests => 'Cada categoría con sus pruebas';

  @override
  String checkWithoutTests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías sin pruebas: jugarán con las reglas del evento',
      one: '1 categoría sin pruebas: jugará con las reglas del evento',
    );
    return '$_temp0';
  }

  @override
  String checkMats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tapices con encargado',
      one: '1 tapiz con encargado',
    );
    return '$_temp0';
  }

  @override
  String get checkNoMatManagers =>
      'Ningún tapiz tiene encargado: no se pueden repartir grupos';

  @override
  String checkMatsWithoutMatManager(int count, String mats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tapices $mats sin encargado: no recibirán grupos',
      one: 'Tapiz $mats sin encargado: no recibirá grupos',
    );
    return '$_temp0';
  }

  @override
  String get checkGroupsYou => 'Nadie más puede hacer grupos: los haces tú.';

  @override
  String get homeWaitsForStart => 'Se abre cuando el club lo comience';

  @override
  String get roleClub => 'Club';

  @override
  String get roleGrouper => 'Ayudante';

  @override
  String get roleMatManager => 'Encargado';

  @override
  String get eventMakeGroups => 'Crear grupos';

  @override
  String eventMyMat(int number) {
    return 'Tapiz $number';
  }

  @override
  String get eventClubPanel => 'Panel del club';

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String get categoriesEmpty => 'Todavía no hay inscritos.';

  @override
  String categoryCounts(int participants, int grouped) {
    return '$participants inscritos · $grouped en grupos';
  }

  @override
  String get sortByName => 'Nombre';

  @override
  String get sortByHeight => 'Estatura';

  @override
  String participantDetails(int age, String height) {
    return '$age años · $height';
  }

  @override
  String heightCm(int cm) {
    return '$cm cm';
  }

  @override
  String get heightUnknown => 'sin estatura';

  @override
  String participantGrouped(int group, String mat) {
    return 'Grupo $group · $mat';
  }

  @override
  String draftGroup(int number) {
    return 'Grupo $number';
  }

  @override
  String get draftGhost => 'Comodín';

  @override
  String get draftGhostHint =>
      'Hasta 3 comodines: combaten pero no puntúan. Quien ya tiene grupo y el 4.º lo son siempre.';

  @override
  String get draftAddAs => 'Añadir como';

  @override
  String get draftAddAsReal => 'Normal';

  @override
  String get draftAddAsGhost => 'Comodín';

  @override
  String createGroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Crear grupos',
      one: 'Crear grupo',
    );
    return '$_temp0';
  }

  @override
  String get groupsConflict =>
      'Algún alumno ya está en otro grupo. La lista se ha actualizado.';

  @override
  String get groupsError => 'No se ha podido crear el grupo.';

  @override
  String get ok => 'Aceptar';

  @override
  String get ghostBadge => 'Comodín';

  @override
  String matTitle(int number) {
    return 'Tapiz $number';
  }

  @override
  String get matPool => 'Tapices libres';

  @override
  String queuedOffline(String what) {
    return 'Sin conexión: $what se enviará al volver la red. Mientras, sus alumnos salen como pendientes.';
  }

  @override
  String queuedSent(String what) {
    return 'Enviado: $what';
  }

  @override
  String queuedRefused(String what) {
    return 'No se pudo crear $what: alguien ya estaba en otro grupo o equipo. Revisa la lista.';
  }

  @override
  String get queuedPending => 'Pendiente de enviar (sin conexión)';

  @override
  String queuedGroupLabel(String names) {
    return 'el grupo de $names';
  }

  @override
  String queuedTeamLabel(String names) {
    return 'el equipo de $names';
  }

  @override
  String get matEmpty => 'Todavía no hay grupos en este tapiz.';

  @override
  String matGroupHeader(int number, String category) {
    return 'Grupo $number · $category';
  }

  @override
  String get matRecommended => 'Combate recomendado';

  @override
  String get matInProgress => 'En curso';

  @override
  String matAfterTest(String test) {
    return 'Cuando acabe $test';
  }

  @override
  String matAroundTime(String time) {
    return 'Hacia las $time';
  }

  @override
  String get matNothingToPlay => 'Nada por jugar';

  @override
  String get matNothingToPlayBody =>
      'Todos los combates de este tapiz están disputados. Si llega otro grupo, saldrá aquí.';

  @override
  String matTestNumber(int number, int tests) {
    return 'Prueba $number de $tests';
  }

  @override
  String get matToPlayTitle => 'Por disputar';

  @override
  String get matInReviewShort => 'En revisión';

  @override
  String get matNoticeShort => 'Aviso';

  @override
  String get standingsColPlace => 'Puesto';

  @override
  String get standingsColName => 'Nombre';

  @override
  String get standingsColWins => 'V';

  @override
  String get standingsColWinsFull => 'Victorias';

  @override
  String get standingsColPoints => 'Pts';

  @override
  String get standingsColPointsFull => 'Puntos';

  @override
  String get standingsColWarnings => 'Adv';

  @override
  String get standingsColWarningsFull => 'Advertencias';

  @override
  String matToPlay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count por disputar',
      one: '1 por disputar',
    );
    return '$_temp0';
  }

  @override
  String get matOpenScoreboard => 'Abrir el marcador';

  @override
  String get matBackToScoreboard => 'Volver al marcador';

  @override
  String get matGroups => 'Grupos en este tapiz';

  @override
  String get matFinished => 'Disputados';

  @override
  String get matWaiting => 'Un luchador está combatiendo ahora';

  @override
  String matResting(String time) {
    return 'Descansando hasta las $time';
  }

  @override
  String matProposedElsewhere(int number) {
    return 'Propuesto en el tapiz $number';
  }

  @override
  String get matPoolOffline =>
      'Sin conexión: otro tapiz puede estar haciéndolo';

  @override
  String get matTeamPoolNotice =>
      'Sin grupos individuales pendientes: este tapiz coge los combates de equipos del bote común, repartidos entre los tapices libres. Primero los que más han descansado.';

  @override
  String get matNoneAvailable => 'Ningún combate puede empezar ahora.';

  @override
  String get versus => 'vs';

  @override
  String scoreboardTitle(String mat, int group) {
    return '$mat, grupo $group';
  }

  @override
  String get cornerRed => 'Rojo';

  @override
  String get cornerBlue => 'Azul';

  @override
  String get clockStart => 'Empezar';

  @override
  String get clockStop => 'Parar';

  @override
  String get clockResume => 'Seguir';

  @override
  String get finishMatch => 'Finalizar combate';

  @override
  String get matchFinished => 'Combate finalizado';

  @override
  String get backToMat => 'Volver al tapiz';

  @override
  String get undo => 'Deshacer';

  @override
  String get timeline => 'Línea de tiempo';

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
      other: 'Quitar $points puntos a $corner',
      one: 'Quitar 1 punto a $corner',
    );
    return '$_temp0';
  }

  @override
  String finishFor(String finish, String corner) {
    return '$finish: $corner';
  }

  @override
  String get extraTimeWon => 'Gana la prórroga';

  @override
  String extraTimeWonBy(String corner) {
    return '$corner gana la prórroga';
  }

  @override
  String winConfirmTitle(String what) {
    return '¿$what?';
  }

  @override
  String winConfirmBody(String corner) {
    return 'Gana $corner y el combate termina. Se puede deshacer.';
  }

  @override
  String get winConfirm => 'Dar la victoria';

  @override
  String addPointFor(String corner) {
    return '+1 $corner';
  }

  @override
  String sanctionsFor(String corner) {
    return 'Avisos: $corner';
  }

  @override
  String warningsCount(int count) {
    return 'Advertencias: $count';
  }

  @override
  String oneHandCount(int count) {
    return 'Una mano: $count';
  }

  @override
  String get disqualified => 'Descalificado';

  @override
  String get actionWarning => 'Advertencia';

  @override
  String get actionOneHand => 'Advertencia por golpear con una mano';

  @override
  String get actionDisqualify => 'Descalificación';

  @override
  String reasonTitle(String action, String fighter) {
    return '$action: $fighter';
  }

  @override
  String get reasonLabel => 'Motivo';

  @override
  String get reasonConfirm =>
      'Escribe el motivo. Queda en el historial del combate.';

  @override
  String get confirm => 'Confirmar';

  @override
  String get endPoints => 'Fin por puntos';

  @override
  String get endTime => 'Fin del tiempo';

  @override
  String get endDisqualification => 'Fin por descalificación';

  @override
  String get endSuperiority => 'Fin por superioridad';

  @override
  String get endWarnings => 'Fin por amonestaciones';

  @override
  String get endSubmission => 'Fin por sumisión';

  @override
  String get endExtraTime => 'Fin en la prórroga';

  @override
  String get endMatManager => 'Decisión del encargado';

  @override
  String actionRefused(String detail) {
    return 'No se ha podido registrar. $detail';
  }

  @override
  String get tlStart => 'Inicio del tiempo';

  @override
  String get tlStop => 'Parada';

  @override
  String tlPoints(int points) {
    return '$points puntos';
  }

  @override
  String tlPointsRemoved(int points) {
    return '$points puntos quitados';
  }

  @override
  String get tlPoint => 'Punto';

  @override
  String get tlUndo => 'Deshacer';

  @override
  String get tlFinish => 'Fin del combate';

  @override
  String get tlAutomatic => 'automático';

  @override
  String get tlOvertime => 'fuera de tiempo';

  @override
  String get tlUndone => 'deshecho';

  @override
  String get tlRivalPoint => 'punto al rival';

  @override
  String whatPointRemoved(int points, String corner) {
    return '−$points $corner';
  }

  @override
  String whatClockAdjust(String delta) {
    return '$delta s al reloj';
  }

  @override
  String clockAdjustBy(String delta) {
    return '$delta s';
  }

  @override
  String clockAdjustTooltip(String delta) {
    return 'Ajustar el reloj $delta s';
  }

  @override
  String get clockAdjustHint => 'Ajustar el reloj (parado)';

  @override
  String get tlPointRemoved => 'Punto quitado';

  @override
  String get tlClockAdjust => 'Ajuste del reloj';

  @override
  String get tlNextUndo => 'lo siguiente que deshace Deshacer';

  @override
  String undoDetail(String what, String clock) {
    return 'Deshacer $what · $clock';
  }

  @override
  String get recentActions => 'Últimas acciones';

  @override
  String get refusalNoPoints => 'No tiene puntos que quitar.';

  @override
  String get refusalClockRunning => 'Para el reloj antes de ajustarlo.';

  @override
  String get refusalClockLimit => 'El reloj no puede ir más allá.';

  @override
  String get refusalNotInThisSport => 'Esta acción no existe en este deporte.';

  @override
  String get refusalInvalidValue => 'Ninguna acción de este deporte vale eso.';

  @override
  String get refusalNoExtraTime =>
      'La prórroga es solo para un empate al final que no resuelve ningún desempate.';

  @override
  String get refusalExtraTimePending =>
      'Empate tras todos los desempates: primero la prórroga.';

  @override
  String get refusalReasonNeeded => 'Elige qué acción ha sido.';

  @override
  String get refusalLocked => 'Esta acción aún no se puede repetir.';

  @override
  String get refusalMissingRequired =>
      'Antes hay que puntuar las acciones que pide.';

  @override
  String get refusalNoMatManagerDecision =>
      'El encargado solo decide un empate al acabar el tiempo.';

  @override
  String get refusalMatManagerPending =>
      'Empate tras todos los desempates: primero decide el encargado.';

  @override
  String get settingsMatchRules => 'Combates';

  @override
  String get settingsMatchLength => 'Individual: duración del combate (min:s)';

  @override
  String get settingsTeamMatchLength => 'Equipos: duración del combate (min:s)';

  @override
  String get settingsTeamPointsLimit =>
      'Equipos: puntos para acabar el combate';

  @override
  String get settingsTeamPointsLimitHint =>
      'Vacío = sin límite: acaba por tiempo. Descalificar da al rival 15 puntos, o los suyos si lleva más.';

  @override
  String get settingsMinRest => 'Descanso mínimo entre combates (segundos)';

  @override
  String get settingsMinRestHint =>
      'Nadie empieza un combate sin este descanso desde el anterior, en cualquier tapiz. Hasta entonces el combate sale en espera.';

  @override
  String get settingsMinRestInvalid => 'Entre 0 y 600 segundos.';

  @override
  String get settingsMatchLengthHint =>
      'De 0:30 a 20:00. No cambia con un combate en curso.';

  @override
  String get settingsMatchLengthInvalid =>
      'Escribe minutos y segundos entre 0:30 y 20:00, por ejemplo 3:00.';

  @override
  String get settingsPointsLimit => 'Individual: puntos para acabar el combate';

  @override
  String get settingsPointsLimitHint =>
      'Al llegar uno, acaba. Vacío = sin límite: acaba por tiempo. La descalificación da estos puntos al rival. No cambia una vez empezado un combate.';

  @override
  String get settingsMatchRulesConflict =>
      'No se puede cambiar ahora: hay un combate en curso o ya empezado.';

  @override
  String get settingsPointsLimitInvalid => 'Entre 0 y 99 (vacío = sin límite).';

  @override
  String get settingsSuperiorityGap =>
      'Diferencia de puntos que acaba el combate';

  @override
  String get settingsSuperiorityGapHint =>
      'Gana quien saque esta ventaja (grappling: 15). Vacío = no acaba por diferencia. No cambia una vez empezado un combate.';

  @override
  String get settingsSuperiorityGapInvalid =>
      'Entre 0 y 100 (vacío = no acaba por diferencia).';

  @override
  String get matWaitingTitle => 'En espera';

  @override
  String get matStartRecommended => 'Empezar este combate';

  @override
  String get matRecommendedWhy =>
      'Sus luchadores son los que más han descansado y ninguno acaba de combatir.';

  @override
  String get matAfterCurrent => 'Cuando acabe el combate en curso.';

  @override
  String get undoGroup => 'Deshacer grupo';

  @override
  String undoGroupNumber(int number) {
    return 'Deshacer el Grupo $number';
  }

  @override
  String undoGroupConfirm(int number) {
    return 'Se deshace el Grupo $number y sus combates. Sus alumnos vuelven a la lista para agruparlos de nuevo.';
  }

  @override
  String undoGroupDone(int number) {
    return 'Grupo $number deshecho';
  }

  @override
  String get undoGroupStarted =>
      'Ya ha empezado un combate de este grupo: solo el administrador puede deshacerlo.';

  @override
  String get undoGroupError => 'No se ha podido deshacer el grupo.';

  @override
  String get clubStandings => 'Puntos';

  @override
  String get clubMats => 'Tapices';

  @override
  String get clubParticipants => 'Inscritos';

  @override
  String get clubSettings => 'Ajustes';

  @override
  String get allCategories => 'Todas las categorías';

  @override
  String get noCategory => 'Sin categoría';

  @override
  String get sortByPoints => 'Puntos';

  @override
  String get standingsEmpty => 'Todavía no hay puntuaciones.';

  @override
  String standingsClassification(int points) {
    return '$points pts clas.';
  }

  @override
  String standingsWinsDetail(int wins, int points, int matches) {
    return 'Victorias $wins · Puntos técnicos $points ($matches)';
  }

  @override
  String standingsMatchesDetail(int points, int matches) {
    return 'Combates $points ($matches)';
  }

  @override
  String standingsTotal(int total) {
    return '$total pts';
  }

  @override
  String standingsDetail(int attendance, int points, int matches) {
    return 'Asistencia $attendance · Combates $points ($matches)';
  }

  @override
  String get matsEmpty => 'No hay tapices.';

  @override
  String matSummary(int groups, int pending) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups grupos',
      one: '1 grupo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pending,
      locale: localeName,
      other: '$pending combates pendientes',
      one: '1 combate pendiente',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get matNoMatManager => 'Sin encargado';

  @override
  String matEstimatedEnd(String time) {
    return 'Fin estimado $time';
  }

  @override
  String get matFighting => 'Combate en curso';

  @override
  String get matIdle => 'Parado';

  @override
  String get participantAdd => 'Inscribir alumno';

  @override
  String get participantEdit => 'Editar alumno';

  @override
  String get firstName => 'Nombre';

  @override
  String get lastName => 'Apellidos';

  @override
  String get birthDate => 'Fecha de nacimiento';

  @override
  String get heightOptional => 'Estatura en cm (opcional)';

  @override
  String get heightInvalid => 'Entre 50 y 250 cm';

  @override
  String get sexLabel => 'Sexo';

  @override
  String get sexFemale => 'Mujer';

  @override
  String get sexMale => 'Hombre';

  @override
  String get sexUnknown => 'sexo sin declarar';

  @override
  String get weightOptional => 'Peso en kg (opcional)';

  @override
  String get weightInvalid => 'Entre 10 y 250 kg, con un decimal como mucho';

  @override
  String get weightUnknown => 'sin peso';

  @override
  String get weightMissing => 'falta el peso';

  @override
  String get heightMissing => 'falta la estatura';

  @override
  String get measuresHint =>
      'Obligatorio: nadie entra en un grupo ni en un equipo sin el dato, y el ayudante puede apuntarlo ese día. Opcional: se avisa al crear los grupos de quién no lo tiene.';

  @override
  String get measureWeight => 'Peso';

  @override
  String get measureHeight => 'Estatura';

  @override
  String requirementSport(String value) {
    return 'Como el deporte ($value)';
  }

  @override
  String get requirementOff => 'No se pide';

  @override
  String get requirementOptional => 'Opcional';

  @override
  String get requirementRequired => 'Obligatorio';

  @override
  String measuresOf(String name) {
    return 'Peso y estatura de $name';
  }

  @override
  String get measuresWrite => 'Apuntar peso y estatura';

  @override
  String get measuresMissingError =>
      'Falta el peso o la estatura obligatorios de alguien: apúntalo antes de agrupar.';

  @override
  String weightKg(String kg) {
    return '$kg kg';
  }

  @override
  String get guardianConsent => 'El tutor legal está de acuerdo';

  @override
  String get guardianConsentRequired => 'Obligatorio para menores de 18 años.';

  @override
  String participantAgeCategory(int age, String category) {
    return '$age años · $category';
  }

  @override
  String deleteParticipantTitle(String name) {
    return '¿Borrar a $name?';
  }

  @override
  String get delete => 'Borrar';

  @override
  String get saveConflict => 'No se puede: ya hay grupos que dependen de esto.';

  @override
  String get saveInvalid => 'Revisa los datos.';

  @override
  String get saveError => 'No se ha podido guardar.';

  @override
  String get settingsName => 'Nombre del evento';

  @override
  String get settingsDate => 'Fecha';

  @override
  String get settingsAddMat => 'Añadir tapiz';

  @override
  String get settingsRemoveMat => 'Quitar el último tapiz';

  @override
  String get settingsMatManager => 'Encargado';

  @override
  String get settingsUnsaved => 'Cambios sin guardar';

  @override
  String get settingsDiscard => 'Descartar';

  @override
  String settingsFixFields(String fields) {
    return 'No se ha guardado. Revisa: $fields.';
  }

  @override
  String get settingsLeaveUnsaved =>
      'Hay cambios en Ajustes sin guardar. Si sales, se pierden.';

  @override
  String get settingsLeaveWithoutSaving => 'Salir sin guardar';

  @override
  String categoryRange(String name, int min, int max) {
    return '$name · de $min a $max años';
  }

  @override
  String get exportMenu => 'Exportar';

  @override
  String get exportStandings => 'Clasificación (CSV)';

  @override
  String get exportMatches => 'Combates (CSV)';

  @override
  String get exportTimeline => 'Línea de tiempo (CSV)';

  @override
  String get organizationsTitle => 'Clubes';

  @override
  String get organizationsEmpty =>
      'Todavía no hay clubes. Añádelos para indicar el de cada inscrito.';

  @override
  String get organizationAdd => 'Añadir club';

  @override
  String get organizationEdit => 'Editar el club';

  @override
  String get organizationRemove => 'Quitar club';

  @override
  String get organizationName => 'Nombre del club';

  @override
  String get organizationShortName => 'Abreviatura (opcional)';

  @override
  String get organizationLabel => 'Club';

  @override
  String get organizationNone => 'Sin club';

  @override
  String get organizationsConflict =>
      'No se puede: ese club tiene inscritos o ya hay otro con el mismo nombre.';

  @override
  String get exportParticipants => 'Inscritos (CSV)';

  @override
  String get exportFull => 'Todo el evento (.zip)';

  @override
  String get importResults => 'Importar resultados del pabellón';

  @override
  String get importResultsTitle => '¿Importar estos resultados?';

  @override
  String importResultsBody(
    int groups,
    int matches,
    int actions,
    int participants,
  ) {
    return 'Se añadirán $groups grupos, $matches combates y $actions acciones del marcador, y $participants inscritos que aquí no estaban. No se puede deshacer.';
  }

  @override
  String get importResultsConfirm => 'Importar';

  @override
  String get importResultsDone => 'Resultados importados.';

  @override
  String get importResultsAlready =>
      'Estos resultados ya estaban importados: no cambia nada.';

  @override
  String get importResultsOtherEvent =>
      'El fichero es de otro evento (otro nombre o fecha).';

  @override
  String get importResultsConflict =>
      'Este evento ya tiene grupos propios: los resultados solo se importan en un evento sin competición.';

  @override
  String get importResultsInvalid =>
      'El fichero no es una exportación de Brackety (.zip o .brackety) con resultados.';

  @override
  String get importResultsError => 'No se han podido importar los resultados.';

  @override
  String get exportError => 'No se ha podido exportar.';

  @override
  String get matchLive => 'En curso';

  @override
  String get matchNotStarted => 'Sin empezar';

  @override
  String teamName(int number) {
    return 'Equipo $number';
  }

  @override
  String teamGhostName(int number) {
    return 'Equipo $number (comodín)';
  }

  @override
  String get tabParticipants => 'Alumnos';

  @override
  String get tabTeams => 'Equipos';

  @override
  String get individualGroup => 'Grupo individual';

  @override
  String get teamGroup => 'Grupo por equipos';

  @override
  String get matPickerLabel => 'Tapiz';

  @override
  String get matAuto => 'Automático';

  @override
  String get matAutoOption => 'El que antes quede libre';

  @override
  String get matAutoHint =>
      'Se asignará automáticamente al tapiz que antes quede libre.';

  @override
  String matManualHint(String mat) {
    return 'Irá al $mat, elegido a mano.';
  }

  @override
  String get individualGroupHint =>
      'Para quien se quede sin equipo: grupos de 4 alumnos.';

  @override
  String categoryTeamCounts(int participants, int teams, int grouped) {
    return '$participants inscritos · $teams equipos · $grouped en grupos';
  }

  @override
  String newTeamCount(int count, int size) {
    return 'Equipo nuevo · $count/$size';
  }

  @override
  String get createTeam => 'Crear equipo';

  @override
  String teamCreated(String team) {
    return 'Creado el $team';
  }

  @override
  String get teamConflict =>
      'Algún alumno ya está en un equipo o grupo. La lista se ha actualizado.';

  @override
  String get teamError => 'No se ha podido crear el equipo.';

  @override
  String get teamsEmpty => 'Todavía no hay equipos: créalos en Alumnos.';

  @override
  String get deleteTeam => 'Deshacer equipo';

  @override
  String deleteTeamConfirm(String team) {
    return '¿Deshacer el $team? Sus alumnos quedan libres.';
  }

  @override
  String get deleteTeamError => 'No se ha podido deshacer el equipo.';

  @override
  String get draftGhostTeam => 'Equipo comodín';

  @override
  String draftGhostTeamHint(int size) {
    return 'Equipos comodín (hasta 3): de 2 o hasta $size alumnos cualesquiera de la categoría que no estén ya en el grupo. Combaten pero no puntúan.';
  }

  @override
  String get addGhostTeam => 'Añadir equipo comodín';

  @override
  String get teamGroupPoolHint =>
      'Sin tapiz: sus combates se reparten entre los tapices sin grupos individuales.';

  @override
  String pickGhostTeam(int count, int size) {
    return 'Elegir alumnos · $count/$size';
  }

  @override
  String get settingsTitle => 'Mi cuenta';

  @override
  String get appSettingsTitle => 'Ajustes de la app';

  @override
  String get menuAccountHint => 'Email, perfiles, acceso y tus datos';

  @override
  String get menuAppSettingsHint => 'Idioma, apariencia y versión';

  @override
  String get accountGroupAccess => 'Acceso';

  @override
  String get accountGroupWho => 'Quién eres en Brackety';

  @override
  String get accountGroupPrivacy => 'Privacidad y datos';

  @override
  String get appGroupAbout => 'Acerca de Brackety';

  @override
  String settingsEmailRowSummary(String email, String state) {
    return '$email · $state';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get settingsEmailRow => 'Email';

  @override
  String get settingsAccessRow => 'Contraseña y formas de entrar';

  @override
  String get settingsDataRow => 'Descargar mis datos';

  @override
  String get settingsDataRowHint =>
      'Un archivo con todo lo que guardamos de ti';

  @override
  String get settingsLegalRow => 'Textos legales';

  @override
  String get settingsDeleteRow => 'Borrar la cuenta';

  @override
  String get appGroupPrefs => 'Preferencias';

  @override
  String get appLanguageAppearance => 'Idioma y apariencia';

  @override
  String get appGoToAccount => 'Ir a Mi cuenta';

  @override
  String get appGoToAppSettings => 'Ir a Ajustes de la app';

  @override
  String get prefsTextDevice => 'Como en el dispositivo';

  @override
  String get prefsTextDeviceHint =>
      'Sigue al tamaño que elijas en el móvil o el navegador.';

  @override
  String get prefsTextOwn => 'Elegirlo aquí';

  @override
  String get prefsTextOwnHint => 'Solo para Brackety.';

  @override
  String get prefsContrast => 'Contraste';

  @override
  String get settingsAppearanceNote =>
      'Se guarda solo en este dispositivo. El marcador también lo sigue.';

  @override
  String get prefsContrastNote =>
      'Aun sin activarlo, todos los textos y botones de Brackety cumplen el contraste mínimo de accesibilidad, en claro y en oscuro.';

  @override
  String get prefsBellShort => 'campana';

  @override
  String get prefsVibrateShort => 'vibración';

  @override
  String get prefsScreenOnShort => 'pantalla encendida';

  @override
  String get prefsAllOff => 'Todo desactivado';

  @override
  String get prefsText => 'Texto y contraste';

  @override
  String get prefsTextSize => 'Tamaño del texto';

  @override
  String prefsTextSizePercent(int percent) {
    return '$percent %';
  }

  @override
  String get prefsTextPreview => 'Así se verá el texto en Brackety.';

  @override
  String get prefsMoreContrast => 'Más contraste';

  @override
  String get prefsMoreContrastHint =>
      'Los textos grises pasan a negro y los bordes se marcan más. Útil al sol o con poca vista.';

  @override
  String get prefsFinished => 'Finalizados que se muestran';

  @override
  String get prefsFinishedLatest => 'Los 3 últimos';

  @override
  String get prefsFinishedAll => 'Todos';

  @override
  String get prefsFinishedNone => 'Ninguno';

  @override
  String get prefsScoreboard => 'Marcador y tapiz';

  @override
  String get prefsScoreboardHint =>
      'Para quien lleva un tapiz o la mesa. Cada dispositivo puede tenerlo distinto.';

  @override
  String get prefsBell => 'Campana';

  @override
  String get prefsBellHint => 'Al empezar, a falta de 10 segundos y al acabar.';

  @override
  String get prefsVibrate => 'Vibrar a 10 s del final y al acabar';

  @override
  String get prefsVibrateHint => 'En los móviles que lo permiten.';

  @override
  String get prefsScreenOn => 'Mantener la pantalla encendida';

  @override
  String get prefsScreenOnHint =>
      'Mientras están abiertos el marcador o el tapiz.';

  @override
  String get settingsEmailVerified => 'Verificado';

  @override
  String get settingsEmailUnverified => 'Sin verificar';

  @override
  String get settingsChangeEmail => 'Cambiar email';

  @override
  String get changeEmailNew => 'Email nuevo';

  @override
  String get changeEmailSubmit => 'Enviar enlace';

  @override
  String changeEmailSent(String email) {
    return 'Hemos enviado un email a $email. Abre su enlace para terminar el cambio (caduca en 24 horas).';
  }

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageHint =>
      'También es el de los emails que te enviamos.';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsLanguageError => 'No se ha podido cambiar el idioma.';

  @override
  String get settingsProfiles => 'Perfiles';

  @override
  String get profileValidated => 'Validado';

  @override
  String get profilePendingValidation => 'Pendiente de validación';

  @override
  String profileTaxId(String taxId) {
    return 'CIF: $taxId';
  }

  @override
  String get profileAdd => 'Añadir perfil';

  @override
  String get profileAdded => 'Perfil añadido.';

  @override
  String get profileRemove => 'Quitar perfil';

  @override
  String profileRemoveConfirm(String profile) {
    return '¿Quitar el perfil $profile?';
  }

  @override
  String get profileRemoved => 'Perfil quitado.';

  @override
  String get removeAction => 'Quitar';

  @override
  String get profileLast => 'Tu cuenta necesita al menos un perfil.';

  @override
  String get profileCombination =>
      'Ese perfil no se puede combinar con los que ya tienes.';

  @override
  String get profileNeedsVerifiedEmail =>
      'Verifica tu email antes de añadir perfiles.';

  @override
  String get signInPassword => 'Email y contraseña';

  @override
  String get signInGoogle => 'Google';

  @override
  String get googleUnlink => 'Desvincular';

  @override
  String get googleUnlinkConfirm =>
      '¿Desvincular tu cuenta de Google? Solo podrás entrar con email y contraseña.';

  @override
  String get googleUnlinked => 'Google desvinculado.';

  @override
  String get passwordRemove => 'Quitar contraseña';

  @override
  String get passwordRemoveConfirm =>
      'Solo podrás entrar con Google y se cerrarán todas tus sesiones, también esta. Para volver a tener contraseña, usa «¿Has olvidado la contraseña?».';

  @override
  String get lastSignInMethod =>
      'Es tu único método de acceso. Añade otro antes.';

  @override
  String get needsGoogle =>
      'Esta acción pide confirmar con Google, que llegará pronto a la app.';

  @override
  String get settingsDataHint =>
      'Descarga una copia de los datos de tu cuenta (JSON).';

  @override
  String get settingsExport => 'Exportar mis datos';

  @override
  String get deleteAccount => 'Borrar cuenta';

  @override
  String get deleteAccountHint =>
      'Se borra definitivamente a los 30 días. Hasta entonces puedes recuperarla iniciando sesión.';

  @override
  String get deleteAccountTitle => '¿Borrar tu cuenta?';

  @override
  String get deleteAccountBody =>
      'Se cerrarán todas tus sesiones. La cuenta, con sus perfiles y datos, se borrará definitivamente a los 30 días. Hasta entonces puedes recuperarla iniciando sesión.';

  @override
  String get deleteOwnsEvents =>
      'Eres responsable de eventos. Cédelos a otra persona o bórralos antes de borrar tu cuenta.';

  @override
  String loginAccountDeleted(String date) {
    return 'Tu cuenta se borrará el $date. Inicia sesión antes para recuperarla.';
  }

  @override
  String get loginUserLabel => 'Email o usuario';

  @override
  String get loginQrLostTitle => 'Se ha cerrado tu sesión';

  @override
  String get loginQrLostBody =>
      'Escribe la contraseña que te dio el club. No hace falta otro QR.';

  @override
  String get loginQrUser => 'Tu usuario';

  @override
  String get loginOtherAccount => 'Entrar con otra cuenta';

  @override
  String get loginPasswordRemoved =>
      'Contraseña quitada y sesiones cerradas. Ya solo puedes entrar con Google.';

  @override
  String get reauthTitle => 'Confirma que eres tú';

  @override
  String get reauthBody => 'Escribe tu contraseña para continuar.';

  @override
  String get reauthSubmit => 'Confirmar';

  @override
  String get reauthFailed => 'Contraseña incorrecta.';

  @override
  String get settingsLogout => 'Cerrar sesión';

  @override
  String get confirmEmailChangeTitle => 'Cambio de email';

  @override
  String get confirmEmailChangeDone =>
      'Email cambiado. Se han cerrado todas las sesiones: inicia sesión con el email nuevo.';

  @override
  String get categoryIndividual => 'Individual';

  @override
  String get categoryTeams => 'Equipos de 2 o 3';

  @override
  String get categoryAdd => 'Añadir categoría';

  @override
  String get categoryEdit => 'Editar categoría';

  @override
  String get categoryRemove => 'Quitar la categoría';

  @override
  String get categoryNameLabel => 'Nombre';

  @override
  String get categoryMinAge => 'Desde';

  @override
  String get categoryMaxAge => 'Hasta';

  @override
  String categoryOwnLength(String length) {
    return '$length por combate';
  }

  @override
  String get categoryMatchLength => 'Duración propia (min:s)';

  @override
  String get categoryMatchLengthHint =>
      'Vacía: la del evento. En grappling, 4:00 para U13, U15 y veteranos.';

  @override
  String get categoryByTeams => 'Por equipos';

  @override
  String categoryGroupSizes(int min, int max) {
    return 'Grupos de $min a $max';
  }

  @override
  String get categoryReturnLeg => 'Ida y vuelta';

  @override
  String get categoryGroups => 'Grupos';

  @override
  String get categoryGroupFrom => 'De';

  @override
  String get categoryGroupTo => 'A';

  @override
  String categoryGroupLess(String label) {
    return '$label: uno menos';
  }

  @override
  String categoryGroupMore(String label) {
    return '$label: uno más';
  }

  @override
  String get categoryReturnLegInUse =>
      'Esta categoría ya tiene grupos: no puede cambiar la ida y vuelta.';

  @override
  String categoryGroupSize(int size) {
    return 'Grupos de $size';
  }

  @override
  String get categoryAgesInvalid =>
      'La edad mínima no puede ser mayor que la máxima.';

  @override
  String get categoriesInUse =>
      'Una categoría con grupos o equipos solo puede cambiar de nombre.';

  @override
  String get categoriesInvalid =>
      'Revisa las categorías: las edades no pueden solaparse.';

  @override
  String standingTeam(String team, String detail) {
    return '$team · $detail';
  }

  @override
  String get categoryAgeSuffix => 'años';

  @override
  String get splitByAge => 'Separar por edad';

  @override
  String ageHeading(int age, int count) {
    return '$age años · $count';
  }

  @override
  String get categoryLabel => 'Categoría';

  @override
  String get categoryByAge => 'Automática por edad';

  @override
  String get importButton => 'Importar alumnos';

  @override
  String get importFormatTitle => 'Cómo debe ser la lista';

  @override
  String get importTemplate => 'Descargar plantilla';

  @override
  String get importConsent =>
      'Confirmo que todos los alumnos de esta lista, y sus tutores si son menores, han aceptado inscribirse en este evento sin excepción.';

  @override
  String importSummary(int total, int errors, int warnings) {
    return '$total alumnos · $errors con errores · $warnings para revisar';
  }

  @override
  String importRegister(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inscribir $count alumnos',
      one: 'Inscribir 1 alumno',
    );
    return '$_temp0';
  }

  @override
  String importRegistered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alumnos inscritos',
      one: '1 alumno inscrito',
    );
    return '$_temp0';
  }

  @override
  String get importRegisterRefused =>
      'No se ha inscrito nadie: revisa las filas marcadas.';

  @override
  String get importAddRow => 'Añadir alumno';

  @override
  String get importEditRow => 'Editar alumno';

  @override
  String get importRemoveRow => 'Quitar de la lista';

  @override
  String get importStartOver => 'Volver a subir';

  @override
  String get importEmpty => 'La lista no tiene alumnos.';

  @override
  String importUseCategory(String name) {
    return 'Usar $name';
  }

  @override
  String get fieldFirstName => 'el nombre';

  @override
  String get fieldLastName => 'los apellidos';

  @override
  String get fieldBirthDate => 'la fecha de nacimiento';

  @override
  String get fieldHeight => 'la estatura';

  @override
  String get fieldSex => 'el sexo';

  @override
  String get fieldWeight => 'el peso';

  @override
  String issueWeight(String kg) {
    return 'Peso $kg: tiene que estar entre 10 y 250 kg, con un decimal como mucho';
  }

  @override
  String get fieldCategory => 'la categoría';

  @override
  String issueMissing(String field) {
    return 'Falta $field';
  }

  @override
  String issueTooLong(String field) {
    return 'Demasiado largo: $field';
  }

  @override
  String issueInvalidDate(String text) {
    return 'Fecha no válida: $text';
  }

  @override
  String get issueFutureDate =>
      'La fecha de nacimiento tiene que ser anterior a hoy';

  @override
  String issueHeight(String cm) {
    return 'Estatura $cm: tiene que estar entre 50 y 250 cm';
  }

  @override
  String issueNoCategory(String age) {
    return 'Ninguna categoría del evento es para $age años';
  }

  @override
  String issueUnknownCategory(String name) {
    return 'La categoría «$name» no existe en el evento';
  }

  @override
  String get issueChosenCategoryGone => 'La categoría elegida ya no existe';

  @override
  String issueCategoryMismatch(String written, String byAge) {
    return 'Indica $written, pero por su edad le corresponde $byAge';
  }

  @override
  String issueDuplicate(String row) {
    return 'Repetido en la lista (fila $row)';
  }

  @override
  String get issueAlreadyRegistered => 'Ya está inscrito en el evento';

  @override
  String issueUnsure(String field) {
    return 'Revisa $field: no se leyó con seguridad';
  }

  @override
  String get legalPrivacy => 'Política de privacidad';

  @override
  String get legalTerms => 'Términos de uso';

  @override
  String get legalCookies => 'Política de cookies';

  @override
  String get legalNotice => 'Aviso legal';

  @override
  String get legalPrivacyShort => 'Privacidad';

  @override
  String get legalTermsShort => 'Términos';

  @override
  String get legalCookiesShort => 'Cookies';

  @override
  String get legalLicenses => 'Licencias';

  @override
  String get legalPrivacyLink => 'política de privacidad';

  @override
  String get legalTermsLink => 'términos de uso';

  @override
  String get legalNotFound => 'Esta página legal no existe.';

  @override
  String get registerLegalOutdated =>
      'Los términos de uso o la política de privacidad han cambiado. Revísalos y vuelve a aceptarlos.';

  @override
  String participantPrivacyNotice(String privacy) {
    return 'Los datos del alumno se tratan según la $privacy.';
  }

  @override
  String importPrivacyNotice(String privacy) {
    return 'Los datos de los alumnos se tratan según la $privacy.';
  }

  @override
  String serverCurrent(String name) {
    return 'Servidor: $name';
  }

  @override
  String get serverChange => 'Cambiar';

  @override
  String get serverDialogTitle => 'Elegir servidor';

  @override
  String get serverHall => 'Pabellón';

  @override
  String get serverInternet => 'Internet';

  @override
  String get serverOther => 'Otra URL';

  @override
  String get serverUrlLabel => 'URL del servidor';

  @override
  String get serverUrlHint => 'https://servidor.ejemplo';

  @override
  String get serverUrlInvalid =>
      'Escribe una URL que empiece por http:// o https:// y tenga servidor.';

  @override
  String get serverUrlCleartext =>
      'Sin https la app solo llega al pabellón (192.168.137.1): con esta URL no conectará.';

  @override
  String get serverUse => 'Usar';

  @override
  String get syncConnected => 'Conectado';

  @override
  String get syncOffline => 'Sin conexión';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones pendientes',
      one: '1 acción pendiente',
    );
    return '$_temp0';
  }

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones rechazadas',
      one: '1 acción rechazada',
    );
    return '$_temp0';
  }

  @override
  String get syncRejectedShow => 'Ver';

  @override
  String get syncRejectedTitle => 'Acciones rechazadas';

  @override
  String get syncRejectedBody =>
      'El servidor no aceptó estas acciones y no cuentan en el combate. Avisa al club si hace falta.';

  @override
  String get syncRejectedDismiss => 'Quitar de la lista';

  @override
  String get syncExport => 'Exportar acciones pendientes';

  @override
  String get syncExportBody =>
      'Si este dispositivo no vuelve a conectar, entrega el fichero al club: lo importa desde su panel y no se pierde nada.';

  @override
  String get syncExportSave => 'Descargar CSV';

  @override
  String get importOps => 'Recuperar un dispositivo sin conexión';

  @override
  String importOpsResult(
    int applied,
    int duplicates,
    int inReview,
    int skipped,
  ) {
    return 'Importadas: $applied nuevas · $duplicates ya estaban · $inReview a revisión · $skipped rechazadas';
  }

  @override
  String get importOpsError =>
      'No se ha podido importar: el fichero no es de acciones pendientes o es de otro evento.';

  @override
  String get matOfflineBoard =>
      'Sin conexión: tablero guardado en este dispositivo. Sin recomendado; puedes empezar un pendiente si no hay otro en curso.';

  @override
  String get matSyncingTitle => 'Sincronizando combates';

  @override
  String matSyncingBody(int count, String mats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Han cambiado los tapices y a los tapices $mats aún no les ha llegado. Hasta que les llegue, sus combates propuestos pueden cambiar.',
      one:
          'Han cambiado los tapices y al tapiz $mats aún no le ha llegado. Hasta que le llegue, su combate propuesto puede cambiar.',
    );
    return '$_temp0';
  }

  @override
  String get matInReview => 'En revisión del club';

  @override
  String get refusalFinished => 'El combate ya está finalizado.';

  @override
  String get refusalOver => 'El combate ya ha acabado.';

  @override
  String get refusalRunning => 'El reloj ya está en marcha.';

  @override
  String get refusalNotRunning => 'El reloj no está en marcha.';

  @override
  String get refusalNothingToUndo => 'No hay nada que deshacer.';

  @override
  String get refusalNotOver => 'El combate todavía no ha acabado.';

  @override
  String get refusalNotForAge =>
      'El aviso de una mano solo es para alumnos de 4 a 8 años.';

  @override
  String get refusalInReview => 'El combate está en revisión del club.';

  @override
  String get refusalMatBusy => 'Hay otro combate en curso en este tapiz.';

  @override
  String get reviewBannerMatManager =>
      'En revisión del club: este combate queda parado hasta que el club aplique o descarte las acciones de este móvil.';

  @override
  String get reviewTitle => 'Acciones del móvil en revisión';

  @override
  String get reviewReasonKnownEvents =>
      'Otro dispositivo escribió en el combate mientras el móvil estaba sin conexión.';

  @override
  String get reviewReasonRules =>
      'Las reglas del marcador no permitían una acción del móvil.';

  @override
  String get reviewReasonAge =>
      'Aviso de una mano a quien no tiene de 4 a 8 años.';

  @override
  String get reviewReasonMatBusy => 'Había otro combate en curso en el tapiz.';

  @override
  String get reviewReasonFighterBusy =>
      'Un alumno estaba combatiendo en otro tapiz.';

  @override
  String get reviewReasonUnknown => 'Choque con el servidor.';

  @override
  String get reviewApply => 'Aplicar';

  @override
  String get reviewDiscard => 'Descartar';

  @override
  String get reviewApplyConfirm =>
      'Se añaden las acciones del móvil en orden y con su hora. Las que las reglas no permitan se saltan.';

  @override
  String get reviewDiscardConfirm =>
      'Las acciones del móvil no cuentan en el combate. Quedan guardadas en el registro.';

  @override
  String reviewApplied(int applied, int skipped) {
    return 'Aplicadas: $applied · Saltadas: $skipped';
  }

  @override
  String get reviewDiscarded => 'Acciones descartadas.';

  @override
  String matsInReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count combates en revisión',
      one: '1 combate en revisión',
    );
    return '$_temp0';
  }

  @override
  String logoutPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tienes $count acciones sin enviar; si sales se perderán.',
      one: 'Tienes 1 acción sin enviar; si sales se perderá.',
    );
    return '$_temp0';
  }

  @override
  String get refusalNotStarted => 'Inicia el tiempo antes de puntuar.';

  @override
  String undoneWhat(String what) {
    return 'Deshecho: $what';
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
    return 'advertencia $corner';
  }

  @override
  String whatOneHand(String corner) {
    return 'una mano $corner';
  }

  @override
  String whatDisqualification(String corner) {
    return 'descalificación $corner';
  }

  @override
  String get winner => 'Ganador';

  @override
  String get draw => 'Empate';

  @override
  String get matLocked => 'No se puede abrir todavía';

  @override
  String get needsGuardian => 'Falta tutor';

  @override
  String settingsRemoveMatConfirm(int number) {
    return 'Se quita el Tapiz $number; su encargado deja de estar asignado.';
  }

  @override
  String get draftSize => 'Tamaño';

  @override
  String draftSizeOf(int size) {
    return 'Grupo de $size';
  }

  @override
  String get draftTitle => 'Grupo nuevo';

  @override
  String groupingCounts(int free, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups grupos hechos',
      one: '1 grupo hecho',
    );
    return '$free sin grupo · $_temp0';
  }

  @override
  String get allGroupedTitle => 'Todos tienen grupo';

  @override
  String get allGroupedBody =>
      'Si llega alguien nuevo de esta categoría, el club lo añade y saldrá aquí.';

  @override
  String get measuresWriteShort => 'Apuntar';

  @override
  String get doneGroupsPending => 'Pendiente de enviar';

  @override
  String get draftReady => 'Completo';

  @override
  String draftMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count',
      one: 'Falta 1',
    );
    return '$_temp0';
  }

  @override
  String draftSlot(int number) {
    return 'Hueco $number';
  }

  @override
  String ghostOf(String name) {
    return '$name (comodín)';
  }

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get accountSuspended =>
      'Esta cuenta está suspendida. Si crees que es un error, escribe al contacto de privacidad que aparece en las páginas legales.';

  @override
  String backTo(String place) {
    return 'Volver a $place';
  }

  @override
  String get reasonApplyWarning => 'Poner advertencia';

  @override
  String get reasonApplyDisqualify => 'Descalificar';

  @override
  String get accountMenu => 'Cuenta';

  @override
  String get back => 'Volver';

  @override
  String get clubLeague => 'Liga';

  @override
  String phaseNumber(int number) {
    return 'Fase $number';
  }

  @override
  String get leagueSwitchPhase => 'Cambiar de fase';

  @override
  String leaguePodiumSummary(int firsts, int seconds, int thirds) {
    return 'Podio: $firsts oros, $seconds platas y $thirds bronces por categoría';
  }

  @override
  String get leagueEdit => 'Editar liga';

  @override
  String get leaguePhases => 'Fases';

  @override
  String get leagueNewPhase => 'Nueva fase';

  @override
  String leaguePhaseEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscritos',
      one: '1 inscrito',
    );
    return '$_temp0';
  }

  @override
  String get leagueCurrentPhase => 'Esta fase';

  @override
  String disciplineSoon(String name) {
    return '$name (próximamente)';
  }

  @override
  String get leagueStandings => 'Clasificación de la liga';

  @override
  String get leagueStandingsCsv => 'Descargar CSV';

  @override
  String get leagueStandingsByCategory => 'Un CSV por categoría (.zip)';

  @override
  String get leagueStandingsPdf => 'Clasificación en PDF';

  @override
  String leaguePhasePoints(int number, int total, int attendance, int matches) {
    return 'Fase $number: $total ($attendance por asistir + $matches en combates)';
  }

  @override
  String leaguePhaseAbsent(int number) {
    return 'Fase $number: no inscrito';
  }

  @override
  String get leagueNoPoints => 'Sin puntos todavía: sin puesto';

  @override
  String leagueCategoryHeader(String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '$category · $_temp0';
  }

  @override
  String get medalGold => 'Oro';

  @override
  String get medalSilver => 'Plata';

  @override
  String get medalBronze => 'Bronce';

  @override
  String leaguePhaseDefaultName(String league, int number) {
    return '$league · Fase $number';
  }

  @override
  String leagueNewPhaseTitle(int number) {
    return 'Nueva fase $number';
  }

  @override
  String get leagueNewPhaseHint =>
      'Se copian de esta fase los tapices con sus encargados, los ayudantes, las categorías, los clubes y las reglas del marcador. Las inscripciones empiezan vacías: después puedes inscribir a los de otras fases.';

  @override
  String get leaguePhaseName => 'Nombre de la fase';

  @override
  String get leagueDiscipline => 'Modalidad';

  @override
  String get leagueAttendancePoints => 'Puntos por asistir';

  @override
  String get leagueAttendanceInvalid => 'Entre 0 y 100';

  @override
  String get leagueNewPhaseCreate => 'Crear fase';

  @override
  String leagueNewPhaseDone(int number) {
    return 'Fase $number creada';
  }

  @override
  String get leagueName => 'Nombre de la liga';

  @override
  String get leaguePodium => 'Podio general';

  @override
  String get leaguePodiumHint =>
      'Cuántos oros, platas y bronces da cada categoría en la clasificación final. Los empates comparten medalla.';

  @override
  String get leagueCategoryPodiums => 'Categorías con podio propio';

  @override
  String get leagueOwnPodium => 'Podio propio';

  @override
  String get reenrolButton => 'Inscribir de otras fases';

  @override
  String get reenrolTitle => 'Inscribir de otras fases';

  @override
  String get reenrolEmpty =>
      'Todos los de otras fases ya están inscritos en esta.';

  @override
  String get reenrolHint =>
      'Se inscriben con sus datos de la última fase; la categoría sale de su edad en esta.';

  @override
  String get reenrolSearch => 'Buscar por nombre, categoría o club';

  @override
  String reenrolSelectAll(int count) {
    return 'Seleccionar todos ($count)';
  }

  @override
  String reenrolLastPhase(int number) {
    return 'Última: fase $number';
  }

  @override
  String get reenrolGuardianConsent =>
      'Tengo el consentimiento de los tutores de los menores seleccionados';

  @override
  String reenrolConfirm(int count) {
    return 'Inscribir ($count)';
  }

  @override
  String reenrolDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscritos',
      one: '1 inscrito',
    );
    return '$_temp0';
  }

  @override
  String get settingsAttendanceHint =>
      'Los suma a la clasificación quien compite en un grupo de esta fase. Al cambiarlos se recalcula la clasificación.';

  @override
  String draftTakenElsewhere(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$names ya están en otro grupo: se han quitado del grupo nuevo.',
      one: '$names ya está en otro grupo: se ha quitado del grupo nuevo.',
    );
    return '$_temp0';
  }

  @override
  String get teamGhostMember => 'entra como comodín';

  @override
  String get teamGhostHint =>
      'Quien ya tiene equipo o grupo entra como comodín: combate, pero no puntúa por este equipo.';

  @override
  String ghostMemberName(String name) {
    return '$name (comodín)';
  }

  @override
  String get teamOverlapTitle =>
      'No se puede: alumnos en dos equipos del grupo';

  @override
  String teamOverlapLine(String name, String teams) {
    return '$name: $teams';
  }

  @override
  String groupCreatedBy(String name) {
    return 'por $name';
  }

  @override
  String get staffTitle => 'Personal';

  @override
  String get staffNameHint => 'Nombre de la persona';

  @override
  String get staffMatManager => 'encargado';

  @override
  String get staffHelper => 'ayudante';

  @override
  String get cancelMatch => 'Cancelar combate';

  @override
  String get cancelMatchTitle =>
      'Cancelar el combate: vuelve a pendiente y todo a 0. ¿Por qué?';

  @override
  String get cancelMatchDone => 'Combate cancelado: vuelve a estar pendiente.';

  @override
  String get reopenMatch => 'Reabrir combate';

  @override
  String get reopenMatchTitle =>
      'Reabrir el combate para corregirlo. ¿Por qué?';

  @override
  String get reopenMatchDone =>
      'Combate reabierto: corrige y vuelve a finalizar.';

  @override
  String get refusalNotFinished => 'El combate no está finalizado.';

  @override
  String get tlCancel => 'Combate cancelado';

  @override
  String get tlReopen => 'Combate reabierto';

  @override
  String get tlSubmission => 'Sumisión';

  @override
  String get tlExtraTime => 'Prórroga ganada';

  @override
  String get tlMatManagerDecision => 'Decisión del encargado';

  @override
  String get tlPositionReset => 'Posición reiniciada';

  @override
  String get matOneAtATime =>
      'Hay un combate en curso: el siguiente se podrá empezar cuando acabe.';

  @override
  String get keepMatch => 'Seguir con el combate';

  @override
  String get watchClockRunning => 'Reloj en marcha';

  @override
  String get watchClockStopped => 'Reloj parado';

  @override
  String placeInCategory(int place, String category, int age) {
    return '$place.º en $category · $age años';
  }

  @override
  String recordTotals(int attendance, int matches, int total) {
    return 'Asistencia $attendance + combates $matches = $total puntos';
  }

  @override
  String recordTotalOnly(int total) {
    return '$total puntos';
  }

  @override
  String get recordNoMatches => 'Aún no está en ningún grupo.';

  @override
  String recordVs(String rival) {
    return 'Contra $rival';
  }

  @override
  String recordWhere(String mat, int group) {
    return '$mat · Grupo $group';
  }

  @override
  String get recordWon => 'Ganado';

  @override
  String get recordLost => 'Perdido';

  @override
  String get recordDraw => 'Empate';

  @override
  String get recordAsGhost => 'como comodín (no puntúa)';

  @override
  String recordWarnings(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count advertencias',
      one: '1 advertencia',
    );
    return '$_temp0';
  }

  @override
  String recordOneHand(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de una mano',
      one: '1 de una mano',
    );
    return '$_temp0';
  }

  @override
  String get recordDisqualified => 'Descalificado';

  @override
  String get recordNoIncidents => 'Sin advertencias en este evento.';

  @override
  String get recordNoIncidentsLeague => 'Sin advertencias en la liga.';

  @override
  String recordWarningsLeague(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count advertencias en la liga',
      one: '1 advertencia en la liga',
      zero: 'Sin advertencias en la liga',
    );
    return '$_temp0';
  }

  @override
  String get recordIncidentsHint =>
      'Toca para ver en qué combate, el minuto y el motivo.';

  @override
  String recordPhase(int number, String name) {
    return 'Fase $number · $name';
  }

  @override
  String get incidentWarning => 'Advertencia';

  @override
  String get incidentOneHand => 'Advertencia de una mano';

  @override
  String get incidentOvertimePoint => 'Punto fuera de tiempo';

  @override
  String incidentBy(String who) {
    return 'puesta por $who';
  }

  @override
  String get incidentGavePoint => '+1 al rival';

  @override
  String leagueDisqualifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descalificaciones',
      one: '1 descalificación',
    );
    return '$_temp0';
  }

  @override
  String get recordRivalDisqualified => 'Rival descalificado';

  @override
  String podiumPreset(int gold, int silver, int bronze) {
    String _temp0 = intl.Intl.pluralLogic(
      gold,
      locale: localeName,
      other: '$gold oros',
      one: '1 oro',
    );
    String _temp1 = intl.Intl.pluralLogic(
      silver,
      locale: localeName,
      other: '$silver platas',
      one: '1 plata',
    );
    String _temp2 = intl.Intl.pluralLogic(
      bronze,
      locale: localeName,
      other: '$bronze bronces',
      one: '1 bronce',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String get podiumOther => 'Otro';

  @override
  String podiumAsGeneral(String podium) {
    return 'Como el general ($podium)';
  }

  @override
  String get podiumOwn => 'Propio';

  @override
  String podiumLess(String metal) {
    return 'Uno menos: $metal';
  }

  @override
  String podiumMore(String metal) {
    return 'Uno más: $metal';
  }

  @override
  String get leagueCategoryPodiumsHint =>
      'Casi todas usan el general; elige \"Propio\" solo en las que den otras medallas.';

  @override
  String get warningReasonsSportHint =>
      'Los del deporte. El encargado los elige con un toque; para otro, escribe el suyo. Cambia la lista para este evento.';

  @override
  String get warningReasonsHint =>
      'Los de este evento. El encargado los elige con un toque; para otro, escribe el suyo.';

  @override
  String get warningReasonsAdd => 'Nuevo motivo';

  @override
  String get warningReasonsAddButton => 'Añadir';

  @override
  String warningReasonsFull(int count) {
    return 'Máximo $count motivos';
  }

  @override
  String warningReasonsRemove(String reason) {
    return 'Quitar «$reason»';
  }

  @override
  String get warningReasonsUseSport => 'Volver a los del deporte';

  @override
  String get reasonPick =>
      'Elige el motivo. Queda en el historial del combate.';

  @override
  String get reasonOther => 'Otro motivo';

  @override
  String get invitationInvite => 'Invitar';

  @override
  String get invitationHint =>
      'Le llega un email con un enlace. Entra, o crea su cuenta, con ese mismo email y acepta. El enlace caduca en 14 días.';

  @override
  String get invitationEmail => 'Email';

  @override
  String get invitationEmailInvalid => 'Escribe un email válido';

  @override
  String get invitationSend => 'Enviar invitación';

  @override
  String invitationSent(String email) {
    return 'Invitación enviada a $email';
  }

  @override
  String get invitationPending => 'pendiente';

  @override
  String get invitationExpired => 'caducada: invita de nuevo';

  @override
  String get invitationCancel => 'Anular invitación';

  @override
  String get invitationCancelled => 'Invitación anulada';

  @override
  String get staffRemove => 'Quitar';

  @override
  String staffRemoveAs(String role) {
    return 'Quitar como $role';
  }

  @override
  String staffRemoveTooltip(String name) {
    return 'Quitar a $name';
  }

  @override
  String staffRemoveConfirm(String name, String role) {
    return '$name deja de ser $role en este evento. Puedes invitarle de nuevo.';
  }

  @override
  String get staffRemoved => 'Quitado del evento';

  @override
  String get staffErrorAlready => 'Ya tiene ese papel en el evento.';

  @override
  String get staffErrorTooSoon => 'Espera un minuto antes de reenviarla.';

  @override
  String get staffErrorTooMany =>
      'Demasiadas invitaciones pendientes: anula alguna.';

  @override
  String get reportErrorTooMany =>
      'Has enviado demasiados avisos hoy. Vuelve a intentarlo mañana.';

  @override
  String get staffErrorOnMat => 'Quítale antes de su tapiz.';

  @override
  String get invitationTitle => 'Invitación';

  @override
  String invitationFrom(String organizer, String role) {
    return '$organizer te invita como $role a:';
  }

  @override
  String get invitationAccept => 'Aceptar';

  @override
  String get invitationAccepted => 'Ya estás en el evento';

  @override
  String invitationOtherEmail(String email) {
    return 'Esta invitación es para $email. Entra con esa cuenta para aceptarla.';
  }

  @override
  String get invitationSwitchAccount => 'Entrar con otra cuenta';

  @override
  String get invitationInvalid =>
      'La invitación no existe, ya se usó o ha caducado. Pide al club que te invite de nuevo.';

  @override
  String get invitationVerifyFirst =>
      'Confirma antes tu email con el enlace que te enviamos al registrarte.';

  @override
  String get leagueGlobalStandings => 'Clasificación global';

  @override
  String get leagueGlobalStandingsHint =>
      'Todas las categorías juntas en Puntuaciones y en Liga. Apagada, solo se ve una categoría cada vez.';

  @override
  String get settingsMatHasGroups =>
      'Ese tapiz ya tiene grupos y guarda dónde se jugaron: no se puede quitar. Si ha terminado, usa «Inhabilitar tapiz» en la pestaña de tapices.';

  @override
  String get phaseInProgress => 'Fase en curso';

  @override
  String get phaseFinished => 'Fase finalizada: solo lectura';

  @override
  String get phaseStart => 'Comenzar fase';

  @override
  String get phaseFinish => 'Finalizar fase';

  @override
  String get phaseReopen => 'Reabrir fase';

  @override
  String get phaseFinishTitle => '¿Finalizar la fase?';

  @override
  String get phaseFinishBody =>
      'Nadie podrá crear grupos, puntuar ni mover combates. Podrás reabrirla con un motivo.';

  @override
  String phaseFinishPending(int count) {
    return 'Quedan $count combates sin jugar y así quedarán en el historial. Nadie podrá crear grupos, puntuar ni mover combates. Podrás reabrirla con un motivo.';
  }

  @override
  String get phaseReopenTitle => '¿Por qué reabres la fase?';

  @override
  String get phaseNotStartedError =>
      'Aún no ha comenzado: el club tiene que pulsar «Comenzar».';

  @override
  String get phaseFinishedError =>
      'Ya está finalizado: el club tiene que pulsar «Reabrir» para cambiar algo.';

  @override
  String get eventDeletedError =>
      'Brackety ha borrado este evento: ya no se puede cambiar nada en él.';

  @override
  String get eventBlockedError =>
      'Brackety ha bloqueado este evento mientras lo revisa: solo se puede consultar.';

  @override
  String get competitionInProgress => 'Evento en curso';

  @override
  String get competitionFinished => 'Evento finalizado: solo lectura';

  @override
  String get competitionStart => 'Comenzar evento';

  @override
  String get competitionFinish => 'Finalizar evento';

  @override
  String get competitionReopen => 'Reabrir evento';

  @override
  String get competitionFinishTitle => '¿Finalizar el evento?';

  @override
  String get competitionFinishBody =>
      'Nadie podrá crear grupos, puntuar ni mover combates. Podrás reabrirlo con un motivo.';

  @override
  String competitionFinishPending(int count) {
    return 'Quedan $count combates sin jugar y así quedarán en el historial. Nadie podrá crear grupos, puntuar ni mover combates. Podrás reabrirlo con un motivo.';
  }

  @override
  String get competitionReopenTitle => '¿Por qué reabres el evento?';

  @override
  String get eventKindLeague => 'Liga';

  @override
  String get eventKindCompetition => 'Competición';

  @override
  String get errorCompetitionHasNoPhases =>
      'Una competición es un solo evento: no tiene fase siguiente.';

  @override
  String get phaseMatchInProgressError =>
      'Hay un combate en curso o pendiente de revisión: termínalo antes.';

  @override
  String get legalGateError =>
      'El servidor no tiene contacto de privacidad, así que no se puede empezar ni crear una fase. Avisa a quien lo administra (PRIVACY_CONTACT_EMAIL).';

  @override
  String permissionsTooltip(String name) {
    return 'Permisos de $name';
  }

  @override
  String permissionsTitle(String name) {
    return 'Qué puede hacer $name';
  }

  @override
  String get permissionsHint =>
      'El club siempre puede hacerlo todo. Reabrir el evento y gestionar el personal son solo del club.';

  @override
  String get permissionsSaved => 'Permisos guardados';

  @override
  String get permissionGroups => 'Crear y deshacer grupos';

  @override
  String get permissionTeams => 'Formar equipos';

  @override
  String get permissionMeasures => 'Registrar pesos y estaturas';

  @override
  String get permissionOwnMat => 'Llevar su tapiz';

  @override
  String get permissionPhase => 'Comenzar y finalizar el evento';

  @override
  String get permissionControl =>
      'Panel de control: mover grupos y enfrentamientos, reordenar, saltar el descanso, inhabilitar tapices';

  @override
  String get permissionReviews =>
      'Resolver enfrentamientos en revisión e importar las acciones de un dispositivo (CSV)';

  @override
  String get permissionParticipants => 'Dar de alta y editar alumnos';

  @override
  String get eventStaffPanel => 'Panel del evento';

  @override
  String get staffPanelNothing =>
      'Con tus permisos no hay nada que ver en este panel.';

  @override
  String get permissionView =>
      'Ver grupos, tapices y enfrentamientos (solo lectura)';

  @override
  String get permissionsReadOnly =>
      'Solo puedes mirar: el club no te ha dado permiso para cambiar nada aquí.';

  @override
  String get qrAccessCreateHelper => 'Ayudante por QR';

  @override
  String qrAccessCreateMatManager(int mat) {
    return 'Encargado del tapiz $mat por QR';
  }

  @override
  String get qrAccessHint =>
      'Para quien ayuda sin cuenta en Brackety: escribe su nombre y que escanee el QR con su móvil. Entra sin registrarse, solo en este evento y mientras dure.';

  @override
  String get qrAccessPermissions =>
      'Qué puede hacer: elígelo ahora o cámbialo luego en «Personal».';

  @override
  String get qrAccessName => 'Nombre y apellidos';

  @override
  String get qrAccessCreate => 'Crear QR';

  @override
  String get qrAccessPhaseFinished =>
      'El evento ha terminado: ya no hay accesos por QR.';

  @override
  String get qrAccessTooMany =>
      'Este evento ya tiene demasiados accesos por QR.';

  @override
  String qrAccessCodeLabel(String name) {
    return 'QR de acceso de $name';
  }

  @override
  String get qrAccessScan =>
      'Que lo escanee con la cámara de su móvil. Sirve una sola vez.';

  @override
  String get qrAccessWaiting => 'Esperando a que entre…';

  @override
  String qrAccessSignedIn(String name) {
    return '$name ha entrado.';
  }

  @override
  String get qrAccessTitle => 'Acceso por QR';

  @override
  String get qrAccessSectionHint =>
      'Ayudantes y encargados sin cuenta. Cada QR sirve una vez; si se le cierra la sesión, vuelve a entrar con su usuario y contraseña. Al terminar la fase dejan de funcionar; la fase que crees antes de terminarla se los queda.';

  @override
  String get qrAccessSectionHintCompetition =>
      'Ayudantes y encargados sin cuenta. Cada QR sirve una vez; si se le cierra la sesión, vuelve a entrar con su usuario y contraseña. Al terminar el evento dejan de funcionar.';

  @override
  String get qrAccessSignInLabel => 'Usuario';

  @override
  String get qrAccessPasswordLabel => 'Contraseña';

  @override
  String get qrAccessCredentialsHint =>
      'Si se le cierra la sesión, que entre con estos datos en «Iniciar sesión». Apúntalos: la contraseña solo se ve ahora.';

  @override
  String qrAccessMatsWithoutMatManager(String mats) {
    return 'Tapices sin encargado: $mats. Usa el QR junto a cada tapiz.';
  }

  @override
  String get qrAccessNoGrouper => 'Nadie más que el club puede crear grupos.';

  @override
  String qrAccessMatManagerOf(int mat) {
    return 'Encargado del tapiz $mat';
  }

  @override
  String get qrAccessMatManager => 'Encargado';

  @override
  String get qrAccessHelper => 'Ayudante';

  @override
  String get qrAccessEnded => 'sin acceso';

  @override
  String qrAccessSignedInAt(String time) {
    return 'entró a las $time';
  }

  @override
  String get qrAccessNotYet => 'aún no ha entrado';

  @override
  String get qrAccessRenew => 'Nuevo QR (cierra su sesión)';

  @override
  String get qrAccessEnd => 'Quitar acceso';

  @override
  String qrAccessEndConfirm(String name) {
    return '$name dejará de poder entrar y se cerrará su sesión.';
  }

  @override
  String get qrAccessSignInTitle => 'Entrar con el QR del club';

  @override
  String get qrAccessInvalid => 'Este QR ya no sirve: pide al club uno nuevo.';

  @override
  String get qrAccessGoToLogin => 'Ir a iniciar sesión';

  @override
  String get qrAccessEnter => 'Entrar con el QR';

  @override
  String get exportCustom => 'Exportar a medida';

  @override
  String get exportAuditTitle => 'Descargas con datos personales';

  @override
  String get exportAuditHint =>
      'Quién descargó datos personales, cuándo y cuáles. Los archivos no se guardan.';

  @override
  String get exportAuditEmpty => 'Nadie ha descargado datos personales.';

  @override
  String get exportForPublishing => 'Para publicar';

  @override
  String get exportForPublishingHelp =>
      'Nombre e inicial del apellido, sin datos personales. Para la web o las redes del club.';

  @override
  String get exportStepData => 'Qué datos';

  @override
  String get exportStepColumns => 'Columnas';

  @override
  String get exportStepRows => 'Filas';

  @override
  String get exportStepFile => 'Archivo';

  @override
  String get exportStepPreview => 'Vista previa';

  @override
  String exportStepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get exportNext => 'Siguiente';

  @override
  String get exportBack => 'Atrás';

  @override
  String get exportSheetHelp =>
      'Cada uno trae sus columnas. Al cambiarlo se empieza de nuevo.';

  @override
  String get exportColumnsHelp =>
      'Arrastra para cambiar el orden. Toca el título para cambiarlo.';

  @override
  String get exportAddColumn => 'Añadir columna';

  @override
  String get exportNoColumns => 'Elige al menos una columna.';

  @override
  String get exportPersonal => 'Dato personal';

  @override
  String get exportMinors => 'Dato de menores';

  @override
  String exportMoveUp(String column) {
    return 'Subir $column';
  }

  @override
  String exportMoveDown(String column) {
    return 'Bajar $column';
  }

  @override
  String exportRename(String column) {
    return 'Cambiar el título de $column';
  }

  @override
  String exportRemove(String column) {
    return 'Quitar $column';
  }

  @override
  String get exportRenameTitle => 'Título de la columna';

  @override
  String exportRenameHelp(String original) {
    return 'Vacío, vuelve a «$original».';
  }

  @override
  String get exportFilters => 'Filtrar filas';

  @override
  String get exportFiltersHelp =>
      'Solo las filas que cumplan todos los filtros.';

  @override
  String get exportAddFilter => 'Añadir filtro';

  @override
  String get exportFilterValues => 'Es alguno de (separados por comas)';

  @override
  String get exportFilterMin => 'Desde';

  @override
  String get exportFilterMax => 'Hasta';

  @override
  String exportRemoveFilter(String column) {
    return 'Quitar el filtro de $column';
  }

  @override
  String get exportSort => 'Ordenar filas';

  @override
  String get exportSortHelp =>
      'Sin orden, salen como en la hoja. El primero manda; los demás deshacen empates.';

  @override
  String get exportAddSort => 'Añadir orden';

  @override
  String get exportAscending => 'De menor a mayor';

  @override
  String get exportDescending => 'De mayor a menor';

  @override
  String exportRaiseSort(String column) {
    return 'Dar más prioridad a $column';
  }

  @override
  String exportRemoveSort(String column) {
    return 'Quitar el orden por $column';
  }

  @override
  String get exportSplit => 'Separar por';

  @override
  String get exportNoSplit => 'No separar';

  @override
  String get exportSplitCsv => 'Un CSV por valor, en un .zip.';

  @override
  String get exportSplitExcel => 'Una hoja del libro por valor.';

  @override
  String get exportSplitPdf => 'Una página por valor.';

  @override
  String get exportFormat => 'Formato';

  @override
  String get exportHeaders => 'Idioma de las cabeceras';

  @override
  String get exportSpanish => 'Español';

  @override
  String get exportEnglish => 'Inglés';

  @override
  String get exportPdfTitle => 'Título del PDF';

  @override
  String get exportPdfTitleHelp => 'Vacío, el nombre de los datos.';

  @override
  String get exportOrientation => 'Orientación';

  @override
  String get exportAutomatic => 'Automática';

  @override
  String get exportPortrait => 'Vertical';

  @override
  String get exportLandscape => 'Horizontal';

  @override
  String get exportPreviewEmpty => 'Ninguna fila cumple los filtros.';

  @override
  String get exportPreviewError =>
      'No se ha podido preparar la vista previa. Revisa los filtros.';

  @override
  String get exportDownload => 'Descargar';

  @override
  String get exportReset => 'Restablecer';

  @override
  String exportRowsTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas',
      one: '1 fila',
    );
    return '$_temp0';
  }

  @override
  String exportMoreRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'y $count filas más',
      one: 'y 1 fila más',
    );
    return '$_temp0';
  }

  @override
  String get exportPersonalTitle => 'Lleva datos personales';

  @override
  String exportPersonalBody(String columns) {
    return 'Incluye $columns. Guárdala solo donde haga falta y bórrala cuando ya no la necesites.';
  }

  @override
  String get exportChooseColumn => 'Elige una columna';

  @override
  String legalVersion(String version) {
    return 'Versión $version';
  }

  @override
  String legalVersionOn(String date) {
    return 'Versión del $date';
  }

  @override
  String get legalContents => 'En esta página';

  @override
  String get legalBackToContents => 'Volver al índice';

  @override
  String get legalOtherTexts => 'Otros textos';

  @override
  String legalUpdateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Han cambiado $count textos legales',
      one: 'Ha cambiado un texto legal',
    );
    return '$_temp0';
  }

  @override
  String legalUpdateBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Para seguir usando Brackety, léelos y acéptalos.',
      one: 'Para seguir usando Brackety, léelo y acéptalo.',
    );
    return '$_temp0';
  }

  @override
  String get legalUpdateRead => 'Leer';

  @override
  String get legalUpdateWasRead => 'Leído';

  @override
  String legalUpdateAcceptDocuments(String documents) {
    return 'He leído y acepto $documents.';
  }

  @override
  String legalListAnd(String first, String last) {
    return '$first y $last';
  }

  @override
  String get legalAcceptPrivacy => 'la política de privacidad';

  @override
  String get legalAcceptTerms => 'los términos de uso';

  @override
  String get legalAcceptCookies => 'la política de cookies';

  @override
  String get legalAcceptNotice => 'el aviso legal';

  @override
  String get legalUpdateSubmit => 'Aceptar y seguir';

  @override
  String get legalUpdateDisagree => '¿No estás de acuerdo?';

  @override
  String get legalUpdateSignOut => 'Cerrar sesión';

  @override
  String get legalUpdateChangedAgain =>
      'Los textos han vuelto a cambiar mientras los leías. Revisa la versión nueva y acéptala.';

  @override
  String get loginSubtitle =>
      'Con tu email o con el usuario que te dio el club.';

  @override
  String get loginCreateAccount => 'Crear una cuenta';

  @override
  String get legalFooterLabel => 'Textos legales';

  @override
  String get errorAlreadyGrouped =>
      'Alguien ya está en un grupo o equipo: quítalo de ahí antes.';

  @override
  String get errorCategoryAgesInverted =>
      'La edad mínima de una categoría es mayor que la máxima.';

  @override
  String get errorCategoryAgesOverlap =>
      'Dos categorías comparten edades: cada edad va a una sola.';

  @override
  String get errorGroupNotOver =>
      'El encargado desempata cuando el grupo ha acabado todos sus combates.';

  @override
  String get errorLeagueCategoryNotOver =>
      'La categoría aún combate en la última fase: sus premios se entregan al acabar.';

  @override
  String get errorNotInGroup => 'Ese alumno no está en este grupo.';

  @override
  String get errorNotTheTie =>
      'Ordena exactamente a los empatados al primer o segundo puesto.';

  @override
  String get errorTestsInUse =>
      'Una categoría con grupos mantiene sus pruebas.';

  @override
  String get errorTestInUse =>
      'No se puede quitar una prueba que usa alguna categoría.';

  @override
  String get errorTestNameRepeated => 'Dos pruebas tienen el mismo nombre.';

  @override
  String get errorUnknownTest =>
      'Las pruebas de una categoría deben ser del evento, cada una una vez.';

  @override
  String get errorCategoryInUse =>
      'Esa categoría ya tiene grupos o equipos: no se puede quitar.';

  @override
  String get errorCategoryOnlyName =>
      'Esa categoría ya tiene grupos o equipos: solo se puede cambiar su nombre.';

  @override
  String get errorConsentRequired =>
      'Acepta las condiciones actuales de la importación para seguir.';

  @override
  String get errorDateLocked =>
      'Ya hay grupos o equipos: la fecha no puede cambiar, porque fija la edad y la categoría de cada uno.';

  @override
  String get errorExportFilterNotANumber =>
      'Un filtro de números tiene algo que no es un número.';

  @override
  String get errorExportRepeatedColumn => 'Hay una columna repetida.';

  @override
  String get errorExportUnknownColumn =>
      'Una columna ya no existe: vuelve a elegir las columnas.';

  @override
  String get errorExportUnknownSheet => 'Esa hoja ya no existe: elige otra.';

  @override
  String get errorExportUnknownPreset =>
      'Esa descarga no existe en este evento.';

  @override
  String get errorExportPresetSheet =>
      'Esa descarga es de otra hoja: restablécela.';

  @override
  String get errorGroupSize =>
      'El grupo no tiene el tamaño de su categoría (comodines incluidos) o no tiene a nadie que no sea comodín.';

  @override
  String get errorGroupSizeInverted =>
      'El grupo más pequeño de una categoría es mayor que el más grande.';

  @override
  String get errorGuardianConsentRequired =>
      'Falta el consentimiento del tutor legal de un menor.';

  @override
  String get errorImportTooManyRows =>
      'Como mucho 200 personas por importación: divide la lista.';

  @override
  String get errorInvitationOtherEmail =>
      'Esta invitación es para otro email: entra con la cuenta que la recibió.';

  @override
  String get errorMatchNotInReview =>
      'Ese combate ya no espera revisión: alguien la ha resuelto.';

  @override
  String get errorMatchStale =>
      'El combate ha cambiado en otro dispositivo: revisa el marcador y vuelve a intentarlo.';

  @override
  String get errorMatHasIndividual =>
      'Este tapiz tiene antes combates individuales por jugar.';

  @override
  String get errorNoMatManagerOnMats =>
      'Ningún tapiz tiene encargado todavía: asigna uno en Configuración.';

  @override
  String get errorOrganizationDuplicate => 'Dos clubes tienen el mismo nombre.';

  @override
  String get errorOrganizationInUse =>
      'Ese club tiene inscritos: no se puede quitar.';

  @override
  String get errorParticipantInGroup =>
      'Está en un grupo o equipo: no se puede quitar.';

  @override
  String get errorParticipantLocked =>
      'Ya está en un grupo o equipo: su fecha de nacimiento y su categoría no pueden cambiar.';

  @override
  String get errorPhaseAlreadyStarted => 'La fase ya ha comenzado.';

  @override
  String get errorPhaseNotFinished => 'La fase aún no está finalizada.';

  @override
  String get errorPodiumTwice => 'Una categoría tiene dos podios.';

  @override
  String get errorReenrolInvalid =>
      'Alguien no está en otra fase de la liga o ya está inscrito.';

  @override
  String get errorMatManagerGone => 'Ese encargado ya no está en el evento.';

  @override
  String get errorMatManagerWithoutMat => 'Ese encargado ya no tiene tapiz.';

  @override
  String get errorRulebookNotPdf => 'El reglamento tiene que ser un PDF.';

  @override
  String get errorRulebookTooLarge => 'El reglamento puede tener hasta 10 MB.';

  @override
  String get errorTeamAlreadyGrouped => 'Ese equipo ya está en un grupo.';

  @override
  String get errorTeamInGroup =>
      'Ese equipo está en un grupo: no se puede deshacer.';

  @override
  String get errorFighterResting =>
      'Alguien de este combate aún está descansando.';

  @override
  String get clockUntimed => 'Sin tiempo';

  @override
  String get positionReset => 'Reiniciar posición';

  @override
  String get positionResetShort => 'Reiniciar';

  @override
  String get matManagerWins => 'Gana por decisión';

  @override
  String matManagerWinsFor(String corner) {
    return '$corner gana por decisión del encargado';
  }

  @override
  String chooseActionTitle(int points, String corner) {
    return '+$points para $corner: ¿qué ha hecho?';
  }

  @override
  String get lockOnce => 'Solo una vez por combate';

  @override
  String lockUntil(String actions) {
    return 'Hasta $actions o reiniciar';
  }

  @override
  String lockRequires(String actions) {
    return 'Antes: $actions';
  }

  @override
  String lockedAction(String action, String why) {
    return '$action bloqueado: $why';
  }

  @override
  String get testsTitle => 'Pruebas';

  @override
  String get testsHint =>
      'Cada prueba tiene su tiempo, su límite y sus acciones. Cada categoría elige cuáles juega y en qué orden; sin pruebas, juega con las reglas del evento.';

  @override
  String get eventModeOne => 'Un solo deporte';

  @override
  String get eventModeOneHint => 'El mismo deporte para todo el evento.';

  @override
  String get eventModeSeveral => 'Varias pruebas';

  @override
  String get eventModeSeveralHint => 'Varios deportes dentro del mismo evento.';

  @override
  String get testsCardTitle => 'Pruebas del evento';

  @override
  String get testsAdd => 'Añadir prueba';

  @override
  String get testNewTitle => 'Nueva prueba';

  @override
  String get testEditTitle => 'Editar prueba';

  @override
  String get testName => 'Nombre de la prueba';

  @override
  String get testNameRepeated => 'Ya hay una prueba con ese nombre.';

  @override
  String get testLength => 'Duración';

  @override
  String get testLengthHint =>
      'm:ss, por ejemplo 1:30. 0: sin tiempo, acaba por puntos.';

  @override
  String get testLengthInvalid =>
      'Escribe 0 o una duración entre 0:30 y 20:00.';

  @override
  String get testLimit => 'Gana quien llega a';

  @override
  String get testLimitHint => 'Puntos. Vacío o 0: sin límite.';

  @override
  String get testPointsAfterTime =>
      'Vale el punto de la última acción al llegar a 0:00';

  @override
  String get testTimeTitle => 'Tiempo y puntos';

  @override
  String get testActions => 'Acciones que puntúan';

  @override
  String get testActionsHint =>
      'Cada una con su valor. Si varias valen lo mismo, el encargado elige cuál fue.';

  @override
  String get testAddAction => 'Añadir acción';

  @override
  String get testTiebreaks => 'Desempates, en orden';

  @override
  String get testTiebreaksNone => 'Ninguno: el empate se queda';

  @override
  String testSummaryLimit(int points) {
    return 'gana con $points';
  }

  @override
  String testSummaryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones',
      one: '1 acción',
    );
    return '$_temp0';
  }

  @override
  String get testRemove => 'Quitar prueba';

  @override
  String testRemoveConfirm(String name) {
    return 'Se quita «$name». Si alguna categoría la juega, quítasela antes.';
  }

  @override
  String get testsByCategory => 'Pruebas de cada categoría';

  @override
  String get testsByCategoryHint =>
      'Toca una categoría con varias pruebas para cambiar su orden. Quién juega cada prueba se elige dentro de la prueba.';

  @override
  String get testsNone => 'Reglas del evento';

  @override
  String testsPickTitle(String category) {
    return 'Pruebas de $category';
  }

  @override
  String get moveUp => 'Subir';

  @override
  String get moveDown => 'Bajar';

  @override
  String get actionNew => 'Nueva acción';

  @override
  String get actionEdit => 'Editar acción';

  @override
  String get actionValue => 'Puntos';

  @override
  String get actionValueInvalid => 'Entre 1 y 20.';

  @override
  String get actionLabel => 'Qué es, por ejemplo Derribar';

  @override
  String get actionLabelRepeated => 'Ya hay una acción con ese nombre.';

  @override
  String get actionRepeat => 'Cuántas veces';

  @override
  String get repeatFree => 'Sin límite';

  @override
  String get repeatOnce => 'Una vez por combate';

  @override
  String get repeatUntil => 'No se repite hasta otra acción o reiniciar';

  @override
  String get actionUnlockedBy =>
      'La vuelven a permitir (además de «Reiniciar posición»)';

  @override
  String get actionRequires => 'Antes hace falta';

  @override
  String get actionRemove => 'Quitar acción';

  @override
  String get tiebreakBestAction => 'Acción de más valor';

  @override
  String get tiebreakFewerWarnings => 'Menos advertencias';

  @override
  String get tiebreakLastToScore => 'Último en puntuar';

  @override
  String get tiebreakExtraTime => 'Prórroga';

  @override
  String get tiebreakMatManager => 'Decide el encargado';

  @override
  String get groupStandingsAction => 'Clasificación';

  @override
  String groupStandingsTitle(int number) {
    return 'Clasificación del grupo $number';
  }

  @override
  String get standingsProvisional => 'Provisional: quedan combates por jugar.';

  @override
  String get standingsTieLater =>
      'Provisional, con un empate: lo decidirá el encargado cuando acabe el grupo.';

  @override
  String standingsPlace(int place) {
    return '$place.º';
  }

  @override
  String standingsLine(int wins, int points, int warnings) {
    String _temp0 = intl.Intl.pluralLogic(
      wins,
      locale: localeName,
      other: '$wins victorias',
      one: '1 victoria',
    );
    String _temp1 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puntos',
      one: '1 punto',
    );
    String _temp2 = intl.Intl.pluralLogic(
      warnings,
      locale: localeName,
      other: '$warnings advertencias',
      one: '1 advertencia',
    );
    return '$_temp0, $_temp1, $_temp2';
  }

  @override
  String get standingsTied => 'Empatado';

  @override
  String get standingsDecided => 'desempatado';

  @override
  String get standingsTieTitle => 'Empate: el encargado decide el orden';

  @override
  String get standingsTieHint =>
      'Ordena a los empatados del mejor al peor y guarda.';

  @override
  String get standingsTieSave => 'Guardar el orden';

  @override
  String get standingsTieSaved => 'Orden guardado';

  @override
  String bandMatchOf(int match, int matches) {
    return 'Combate $match de $matches';
  }

  @override
  String bandTestOf(int test, int tests) {
    return 'prueba $test de $tests';
  }

  @override
  String bandMat(int number) {
    return 'Tapiz $number';
  }

  @override
  String bandGroup(int number) {
    return 'Grupo $number';
  }

  @override
  String cornerOfClub(String corner, String club) {
    return '$corner · $club';
  }

  @override
  String get winnerBadge => 'Gana';

  @override
  String orList(String rest, String last) {
    return '$rest o $last';
  }

  @override
  String lockMissing(String actions) {
    return 'Falta: $actions';
  }

  @override
  String lockedCaption(int points, String label, String why) {
    return '+$points $label: $why';
  }

  @override
  String decideWins(String name) {
    return 'Gana $name';
  }

  @override
  String get decideByMatManager => 'por decisión del encargado';

  @override
  String get decideByExtraTime => 'con la prórroga';

  @override
  String noteLimit(int points) {
    return 'Gana quien llega a $points';
  }

  @override
  String get noteStopped => 'Reloj parado';

  @override
  String get noteTimeUpLastPoint =>
      'Tiempo acabado: aún puedes dar el último punto';

  @override
  String get noteTimeUp => 'Tiempo acabado';

  @override
  String get noteMatManagerTie => 'Empate: decide el encargado';

  @override
  String get noteExtraTimeTie => 'Empate: decide la prórroga';

  @override
  String noteWins(String name, String how, int red, int blue) {
    return 'Gana $name $how, $red a $blue';
  }

  @override
  String noteDraw(int red, int blue) {
    return 'Empate, $red a $blue';
  }

  @override
  String get howPoints => 'por puntos';

  @override
  String get howSuperiority => 'por superioridad';

  @override
  String get howDisqualification => 'por descalificación';

  @override
  String get howWarnings => 'por advertencias';

  @override
  String howFinish(String finish) {
    return 'por $finish';
  }

  @override
  String get howExtraTime => 'en la prórroga';

  @override
  String get howMatManager => 'por decisión del encargado';

  @override
  String get clockFinished => 'Fin';

  @override
  String get stripFinish => 'Finalizar';

  @override
  String get nextMatch => 'Siguiente combate';

  @override
  String get adjustClock => 'Ajustar el reloj';

  @override
  String get clockTapToAdjust => 'Reloj parado · toca para ajustar';

  @override
  String clockAdjustNow(String clock) {
    return 'Ajustar el reloj, ahora $clock';
  }

  @override
  String get clockAdjustRules =>
      'Solo con el reloj parado. Queda en el historial.';

  @override
  String clockAdjustDone(String from, String to) {
    return 'Hecho · $from → $to';
  }

  @override
  String get bandMore => 'Más: cancelar el combate';

  @override
  String get finishConfirmTitle => '¿Finalizar el combate?';

  @override
  String get finishConfirmNote => 'Después solo se cambia con Corregir.';

  @override
  String finishConfirmWins(String name) {
    return 'Finalizar: gana $name';
  }

  @override
  String get finishConfirmBack => 'Volver al marcador';

  @override
  String get footerCallFighters => 'Llama a los dos al tapiz';

  @override
  String footerLast(String what) {
    return 'Último: $what';
  }

  @override
  String footerLastPoint(int points, String reason, String name) {
    return '+$points $reason, $name';
  }

  @override
  String footerWinsIfFinish(String name, String how) {
    return 'Gana $name $how si finalizas';
  }

  @override
  String get footerMissingPoint => '¿Falta un punto del final?';

  @override
  String get footerSaved => 'Combate guardado';

  @override
  String get footerQueued => 'Se enviará al volver la conexión';

  @override
  String get correct => 'Corregir';

  @override
  String warnSheetTitle(String name) {
    return 'Avisos para $name';
  }

  @override
  String get warnHintNone =>
      'Advertencia: elige el motivo. No da puntos al rival.';

  @override
  String warnHintPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Da $points puntos al rival.',
      one: 'Da 1 punto al rival.',
    );
    return 'Advertencia: elige el motivo. $_temp0';
  }

  @override
  String get warnHintDisqualifies =>
      'Advertencia: elige el motivo. Esta descalifica.';

  @override
  String get warnOtherReason => 'Otro motivo…';

  @override
  String get warnOneHand => 'Aviso de una mano';

  @override
  String warnDisqualify(String name) {
    return 'Descalificar a $name…';
  }

  @override
  String get flagShort => 'Avisos';

  @override
  String flagWarnings(String corner, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count advertencias',
      one: '1 advertencia',
    );
    return 'Avisos de $corner: $_temp0';
  }

  @override
  String get clubLive => 'Directo';

  @override
  String get clubEntries => 'Inscripciones';

  @override
  String get clubResults => 'Resultados';

  @override
  String get liveTitle => 'Directo';

  @override
  String get livePlayed => 'Disputados';

  @override
  String liveOf(int done, int all) {
    return '$done de $all';
  }

  @override
  String get liveEnd => 'Fin previsto';

  @override
  String get liveMatsInUse => 'Tapices en uso';

  @override
  String get liveUngrouped => 'Sin grupo';

  @override
  String get liveAssignMatManager => 'Asignar encargado';

  @override
  String get liveReview => 'Revisar resultado';

  @override
  String get liveAssign => 'Asignar';

  @override
  String get liveTimelineTitle => 'Previsión del día';

  @override
  String get liveTimelineEmpty => 'Sin grupos en ningún tapiz todavía.';

  @override
  String liveTimelineMat(int mat, String stretches) {
    return 'Tapiz $mat: $stretches';
  }

  @override
  String liveTimelineStretch(int group, String from, String to, String state) {
    return 'grupo $group, de $from a $to, $state';
  }

  @override
  String get liveStretchDone => 'disputado';

  @override
  String get liveStretchLive => 'en curso';

  @override
  String get liveStretchTodo => 'por disputar';

  @override
  String get liveStateLive => 'En curso';

  @override
  String get liveStateReview => 'Parado: revisar';

  @override
  String get liveStateNoMatManager => 'Sin encargado';

  @override
  String get liveStateIdle => 'Libre';

  @override
  String get liveStateDone => 'Acabado';

  @override
  String get liveGroup => 'Grupo';

  @override
  String liveGroupValue(int number, String category) {
    return 'Grupo $number, $category';
  }

  @override
  String liveGroupNumber(int number) {
    return 'Grupo $number';
  }

  @override
  String get liveTest => 'Prueba';

  @override
  String liveTestValue(String test, int number, int of) {
    return '$test, prueba $number de $of';
  }

  @override
  String get liveProgress => 'Avance';

  @override
  String get liveMatManager => 'Encargado';

  @override
  String liveVs(String red, String blue) {
    return '$red contra $blue';
  }

  @override
  String get liveNothingQueued => 'Nada en cola';

  @override
  String get liveNoGroupsHint =>
      'Sin grupos. El próximo grupo puede venir aquí.';

  @override
  String get liveNoMatManagerHint =>
      'Nadie puede arbitrar aquí hasta que le asignes un encargado.';

  @override
  String get liveSectionNext => 'Después';

  @override
  String get liveSectionMat => 'Todo el tapiz';

  @override
  String liveStartedAtTime(String time) {
    return 'Empezó a las $time';
  }

  @override
  String liveMatchesOf(int done, int all) {
    return '$done de $all combates';
  }

  @override
  String liveMatEnds(String time) {
    return 'Termina hacia las $time';
  }

  @override
  String liveDoneNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ha terminado sus $count combates.',
      one: 'Ha terminado su único combate.',
    );
    return '$_temp0';
  }

  @override
  String liveLastAt(String time) {
    return 'Último a las $time';
  }

  @override
  String get liveIdleNote =>
      'Sin combate. Esperando a que el encargado empiece el siguiente.';

  @override
  String liveMatManagerIs(String name) {
    return 'Encargado: $name';
  }

  @override
  String get liveInReviewHint =>
      'Un móvil mandó un resultado distinto al del servidor. El tapiz no sigue hasta que decidas cuál vale.';

  @override
  String liveOpenBoard(int mat) {
    return 'Ver el tablero del tapiz $mat';
  }

  @override
  String get settingsMissingTitle => 'Te falta para el día';

  @override
  String get settingsMissingCategories => 'Crear las categorías';

  @override
  String get settingsMissingCategoriesHint =>
      'Sin categorías no se pueden hacer grupos';

  @override
  String get settingsMissingTests => 'Pruebas de cada categoría';

  @override
  String settingsMissingTestsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías sin pruebas',
      one: '1 categoría sin pruebas',
    );
    return '$_temp0';
  }

  @override
  String get settingsMissingMatManagers => 'Tapices con encargado';

  @override
  String get settingsMissingParticipants => 'Inscribir alumnos';

  @override
  String get settingsMissingParticipantsHint => 'Nadie inscrito todavía';

  @override
  String get settingsSectionEvent => 'Evento';

  @override
  String get settingsSectionEventHint => 'Nombre, fecha, lugar y formato';

  @override
  String settingsSectionStaffHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas y el club',
      one: '1 persona y el club',
      zero: 'Nadie todavía',
    );
    return '$_temp0';
  }

  @override
  String settingsSectionCategoriesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías',
      one: '1 categoría',
      zero: 'Ninguna todavía',
    );
    return '$_temp0';
  }

  @override
  String settingsSectionTestsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pruebas y empates',
      one: '1 prueba y empates',
      zero: 'Sin pruebas: un combate por pareja',
    );
    return '$_temp0';
  }

  @override
  String settingsSectionOrganizationsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clubes',
      one: '1 club',
      zero: 'Ninguno todavía',
    );
    return '$_temp0';
  }

  @override
  String get settingsSectionRulebookHint =>
      'El reglamento y los documentos de interés';

  @override
  String get settingsBackToIndex => 'Ajustes';

  @override
  String get settingsMissingOpen => 'Abrir';

  @override
  String get permissionPodiums => 'Ver los podios de los grupos acabados';

  @override
  String get podiumsTitle => 'Podios';

  @override
  String get podiumsEmpty =>
      'Aún no ha acabado ningún grupo. Aparecerán aquí solos, el último arriba.';

  @override
  String podiumGroup(String category, int number) {
    return '$category, grupo $number';
  }

  @override
  String podiumMatAt(int mat, String time) {
    return 'Tapiz $mat, acabó a las $time';
  }

  @override
  String podiumAt(String time) {
    return 'Acabó a las $time';
  }

  @override
  String get errorMedalsDelivered =>
      'Las medallas de este grupo ya se entregaron y su resultado no se puede cambiar. Si hace falta, deshaz «Entregado» en Podios.';

  @override
  String get liveMedalsTitle => 'Medallas por entregar';

  @override
  String get liveMedalsDeliver => 'Entregados';

  @override
  String get liveMedalsNotYet => 'Aún no';

  @override
  String get liveMedalsTieWaits => 'Falta el desempate del encargado';

  @override
  String liveMedalsOpen(int count) {
    return 'Ver podios y entregados ($count)';
  }

  @override
  String liveMedalsAllDone(int count) {
    return 'Medallas: todo entregado ($count)';
  }

  @override
  String get liveMedalsSeePodiums => 'Ver podios';

  @override
  String podiumsCount(int pending, int done) {
    String _temp0 = intl.Intl.pluralLogic(
      pending,
      locale: localeName,
      other: '$pending por entregar',
      one: '1 por entregar',
    );
    String _temp1 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done entregados',
      one: '1 entregado',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get podiumDeliver => 'Premios entregados';

  @override
  String get podiumDeliverAfterTie => 'Se podrá marcar al decidir el empate';

  @override
  String podiumsDelivered(int count) {
    return 'Entregados ($count)';
  }

  @override
  String podiumDeliveredBy(String time, String who) {
    return 'Entregado a las $time por $who';
  }

  @override
  String podiumDeliveredAt(String time) {
    return 'Entregado a las $time';
  }

  @override
  String get podiumDeliveryPending =>
      'Entregado. Pendiente de enviar: se enviará al volver la conexión.';

  @override
  String podiumDeliveredDone(String group) {
    return '$group: entregado';
  }

  @override
  String get podiumDeliverRefused =>
      'No se ha podido marcar: puede que el grupo haya cambiado. Vuelve a mirarlo.';

  @override
  String get podiumsAllDelivered => 'Todo entregado';

  @override
  String get podiumsAllDeliveredHint =>
      'Los grupos que acaben aparecerán aquí solos.';

  @override
  String podiumUndoLabel(String group) {
    return 'Deshacer: $group';
  }

  @override
  String get podiumAwaitsMatManager =>
      'Falta el desempate del encargado: no entregues aún.';

  @override
  String get errorWildcardsOff =>
      'Este evento no usa comodines: el club puede activarlos en Ajustes.';

  @override
  String get groupingTabFree => 'Sin grupo';

  @override
  String get groupingTabDone => 'Grupos hechos';

  @override
  String groupingFreeCount(int count) {
    return '$count sin grupo';
  }

  @override
  String groupingDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grupos hechos',
      one: '1 grupo hecho',
    );
    return '$_temp0';
  }

  @override
  String get groupingByAge => 'Por edad';

  @override
  String get columnStudent => 'Alumno';

  @override
  String get columnWeight => 'Peso';

  @override
  String get columnAge => 'Edad';

  @override
  String sortedAscending(String column) {
    return '$column, de menor a mayor. Toca para invertir';
  }

  @override
  String sortedDescending(String column) {
    return '$column, de mayor a menor. Toca para invertir';
  }

  @override
  String sortedAz(String column) {
    return '$column, de la A a la Z. Toca para invertir';
  }

  @override
  String sortedZa(String column) {
    return '$column, de la Z a la A. Toca para invertir';
  }

  @override
  String sortBy(String column) {
    return 'Ordenar por $column';
  }

  @override
  String get measureMissingShort => 'Falta';

  @override
  String participantInSlot(String name, int slot) {
    return '$name, en el hueco $slot';
  }

  @override
  String get draftOptions => 'Opciones';

  @override
  String get draftOptionsOpen => 'Opciones del grupo nuevo';

  @override
  String get draftFold => 'Plegar el grupo nuevo';

  @override
  String draftOfSize(int size) {
    return 'de $size';
  }

  @override
  String get draftHowMany => 'Cuántos por grupo';

  @override
  String get matLoad => 'por disputar';

  @override
  String get matNoGroups => 'Inhabilitado: no admite grupos';

  @override
  String matManagerGroups(String matManager, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups grupos',
      one: '1 grupo',
    );
    return '$matManager · $_temp0';
  }

  @override
  String createGroupMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count para crear',
      one: 'Falta 1 para crear',
    );
    return '$_temp0';
  }

  @override
  String get doneGroupNotStarted => 'Sin empezar';

  @override
  String get doneGroupStarted => 'Combates empezados';

  @override
  String get doneGroupsNote =>
      'Un grupo con combates empezados ya no se deshace aquí.';

  @override
  String get doneGroupsEmpty => 'Aún no hay grupos en esta categoría.';

  @override
  String get chooseActionHint =>
      'Queda guardado con el punto: se ve en «Último», en Últimas acciones y en la línea de tiempo.';

  @override
  String bandMatchShort(int match, int matches) {
    return 'Combate $match/$matches';
  }

  @override
  String whatPointWhy(int points, String reason, String corner) {
    return '+$points $reason, $corner';
  }

  @override
  String get settingsSectionPodiums => 'Podios y empates';

  @override
  String get settingsAboutPodiums =>
      'Quién recibe cada medalla y qué pasa si empatan a combates ganados.';

  @override
  String podiumFirsts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count primeros',
      one: '1 primero',
    );
    return '$_temp0';
  }

  @override
  String podiumSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      one: '1 segundo',
      zero: 'ningún segundo',
    );
    return '$_temp0';
  }

  @override
  String podiumThirds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terceros',
      one: '1 tercero',
      zero: 'ningún tercero',
    );
    return '$_temp0';
  }

  @override
  String listTwo(String first, String last) {
    return '$first y $last';
  }

  @override
  String get podiumMedalsTitle => 'Medallas de cada grupo';

  @override
  String get podiumMedalsHint =>
      'Se reparten en el orden de la clasificación del grupo.';

  @override
  String get podiumFirstsLabel => 'Primeros';

  @override
  String get podiumSecondsLabel => 'Segundos';

  @override
  String get podiumThirdsLabel => 'Terceros';

  @override
  String podiumNobody(String metal) {
    return '$metal: nadie';
  }

  @override
  String podiumPlaces(String metal, String places) {
    return '$metal: $places de la clasificación';
  }

  @override
  String podiumPlaceRange(int from, int to) {
    return 'del $from.º al $to.º';
  }

  @override
  String podiumPlaceThe(int place) {
    return 'el $place.º';
  }

  @override
  String get podiumNoMedal => 'sin medalla';

  @override
  String podiumExample(String four, String three) {
    return 'Así queda un grupo de 4: $four. Un grupo de 3: $three.';
  }

  @override
  String get podiumTieTitle => 'Empates en la clasificación';

  @override
  String get tieShare => 'Comparten el puesto';

  @override
  String get tieShareHint => 'Los dos quedan 2.º y el siguiente pasa a 3.º.';

  @override
  String get tieCriteria => 'Desempatar con criterios';

  @override
  String get tieCriteriaHint =>
      'Se aplican en orden hasta que uno quede por delante.';

  @override
  String get tieMatch => 'Combate de desempate';

  @override
  String get tieMatchHint =>
      'Se añade un combate entre los empatados en el mismo tapiz.';

  @override
  String get tieClub => 'Lo decide el club';

  @override
  String get tieClubHint =>
      'Resultados avisa del empate y el club elige el orden.';

  @override
  String get criterionHeadToHead => 'Quién ganó el combate entre ellos';

  @override
  String get criterionPoints => 'Más puntos a favor';

  @override
  String get criterionPointDiff => 'Más diferencia de puntos a favor';

  @override
  String get criterionFewerWarnings => 'Menos advertencias';

  @override
  String criterionUp(String name) {
    return 'Subir: $name';
  }

  @override
  String criterionRemove(String name) {
    return 'Quitar: $name';
  }

  @override
  String get criterionAdd => 'Añadir criterio';

  @override
  String get tieStillTied => 'Si siguen empatados';

  @override
  String get podiumPerCategoryTitle => 'Por categoría';

  @override
  String get podiumPerCategoryBody =>
      'Estos valen para todas las categorías. Una categoría puede tener los suyos: se cambia al editarla, en Categorías.';

  @override
  String get podiumInvalid =>
      'Revisa el podio: hace falta al menos un primero y como mucho 16 medallas.';

  @override
  String get categoryMats => 'Tapices';

  @override
  String get categoryMatsOwn => 'Cada grupo en su tapiz';

  @override
  String get categoryMatsShared => 'Repartidos';

  @override
  String get categoryMatsOwnHint =>
      'Cada grupo combate entero en el tapiz que se le da.';

  @override
  String get categoryMatsSharedHint =>
      'Repartidos: sus combates no tienen tapiz fijo y los coge el primer tapiz libre.';

  @override
  String get categoryMatsLater =>
      'Cambiarlo solo afecta a los grupos que se hagan después.';

  @override
  String get categoryPodium => 'Podio y empates';

  @override
  String get categoryPodiumEvent => 'Los del evento';

  @override
  String get categoryPodiumOwn => 'Propios';

  @override
  String get categoryRowMatsShared => 'Repartida entre tapices';

  @override
  String get categoryRowPodiumEvent => 'Podio del evento';

  @override
  String categoryRowPodiumOwn(String summary) {
    return 'Podio propio: $summary';
  }

  @override
  String get tiebreakMatchAdd => 'Añadir combate de desempate';

  @override
  String get tiebreakMatchAdded => 'Combate de desempate añadido al tapiz';

  @override
  String get tiebreakMatchDue =>
      'Hay un empate por una medalla. Se desempata con un combate entre ellos en el mismo tapiz.';

  @override
  String get tiebreakMatchRunning =>
      'El combate de desempate está en el tapiz: el puesto se decide al acabarlo.';

  @override
  String resultsGroup(int number) {
    return 'Grupo $number';
  }

  @override
  String resultsGroupOf(int number, String category) {
    return '$category, grupo $number';
  }

  @override
  String resultsGroupsDone(int done, int total) {
    return '$done de $total grupos acabados';
  }

  @override
  String resultsGroupsDonePodium(int done, int total, String podium) {
    return '$done de $total grupos acabados. Podio: $podium';
  }

  @override
  String get resultsStateDone => 'Acabado';

  @override
  String get resultsStateTie => 'Empate por decidir';

  @override
  String resultsStateLive(int played, int matches) {
    return 'En curso: $played de $matches combates';
  }

  @override
  String get resultsStateTodo => 'Por empezar';

  @override
  String get resultsProvisional => 'Provisional: puede cambiar';

  @override
  String get resultsNotStarted => 'Todavía no ha disputado ningún combate.';

  @override
  String resultsTieDecide(String names, int place) {
    return '$names siguen empatados tras los desempates. Elige quién queda $place.º.';
  }

  @override
  String resultsTieMatch(String names, int place) {
    return '$names empatan por el $place.º puesto. Se desempata con un combate entre ellos en el mismo tapiz.';
  }

  @override
  String get tieAlertMatchTitle => 'Falta el combate de desempate';

  @override
  String tieAlertPlace(String group, int place) {
    return '$group: el $place.º puesto está sin decidir.';
  }

  @override
  String tieAlertWaits(String names) {
    return '$names. Las medallas del grupo esperan.';
  }

  @override
  String get tieAlertDecide => 'Decidir ahora';

  @override
  String tieDialogTitle(int number) {
    return 'Empate en el Grupo $number';
  }

  @override
  String get tieDialogLater => 'Decidir después';

  @override
  String tiesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count empates por decidir',
      one: '1 empate por decidir',
    );
    return '$_temp0';
  }

  @override
  String resultsTieDecideAction(int place) {
    return 'Decidir el $place.º puesto';
  }

  @override
  String get resultsNoGroupsTitle => 'Todavía no hay grupos';

  @override
  String get resultsNoGroupsBody =>
      'Los resultados salen aquí en cuanto se crean los grupos y se disputa el primer combate.';

  @override
  String get resultsNoGroupsAction => 'Crear grupos';

  @override
  String matManagerTitle(int mat) {
    return 'Encargado del tapiz $mat';
  }

  @override
  String get matManagerHint =>
      'Quien lo lleve entra en la pantalla del tapiz y puntúa sus combates.';

  @override
  String get matManagerHere => 'Lleva este tapiz ahora';

  @override
  String matManagerFree(String user) {
    return '$user. Sin tapiz';
  }

  @override
  String matManagerUser(String user) {
    return 'Usuario: $user';
  }

  @override
  String get matManagerNoName => 'Sin nombre puesto';

  @override
  String matManagerElsewhere(int mat) {
    return 'Lleva el tapiz $mat: se quedaría sin encargado';
  }

  @override
  String get matManagerNoneHint =>
      'Nadie puede puntuar en este tapiz hasta que elijas a alguien';

  @override
  String addMatTitle(int mat) {
    return 'Añadir el tapiz $mat';
  }

  @override
  String get addMatHint => 'Se añade al final. ¿Quién lo llevará?';

  @override
  String get addMatLater => 'Lo decido después';

  @override
  String get addMatLaterHint => 'El tapiz se añade sin encargado';

  @override
  String get matQrTitle => '¿No tiene cuenta en Brackety?';

  @override
  String get matQrHint =>
      'Escribe su nombre y que escanee el QR con su móvil. Entra solo en este evento.';

  @override
  String get matQrNameExample => 'Por ejemplo, Marta Gil';

  @override
  String get matQrCreate => 'Crear acceso por QR';

  @override
  String get matQrShort => 'QR';

  @override
  String get matManagerNone => 'Sin encargado';

  @override
  String get importStepTemplate => 'Plantilla';

  @override
  String get importStepUpload => 'Subir';

  @override
  String get importStepReview => 'Revisar';

  @override
  String importStepOf(int step, int total, String name) {
    return 'Paso $step de $total: $name';
  }

  @override
  String get importTemplateTitle => 'Rellena la plantilla';

  @override
  String get importTemplateBody =>
      'Una fila por alumno. Rellénala con tu hoja de cálculo y guárdala como CSV, separado por punto y coma.';

  @override
  String get importColColumn => 'Columna';

  @override
  String get importColWhat => 'Qué poner';

  @override
  String get importColExample => 'Ejemplo';

  @override
  String get importColRequired => 'Obligatorio';

  @override
  String get importColBirth => 'Día/mes/año. Obligatorio';

  @override
  String get importColSex => 'Mujer u Hombre (vale M, H o F)';

  @override
  String get importColIfAsked => 'Si el evento lo pide';

  @override
  String get importColWeight => 'Si el evento lo pide. Con coma o punto';

  @override
  String get importColCategory => 'Opcional: sin ella, la de su edad';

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
      '¿Tienes la lista en PDF, en una foto o en otro formato?';

  @override
  String get importAiBody =>
      'Puedes pedírselo a la IA que uses. Copia este texto y pégaselo junto con tu lista: te devolverá la plantilla rellena. Revisa el resultado antes de subirlo.';

  @override
  String importAiPrompt(String header) {
    return 'Convierte la lista de alumnos que te adjunto (PDF, foto, Excel o texto) en un CSV para Brackety.\nUsa esta cabecera exacta, separada por punto y coma:\n$header\nReglas:\n- Una fila por alumno, en el mismo orden que la lista.\n- fecha_nacimiento en formato dd/mm/aaaa.\n- sexo: Mujer u Hombre. Si la lista no lo dice, déjalo vacío: no lo deduzcas del nombre.\n- estatura_cm en centímetros y peso_kg en kilos con coma decimal (27,5), solo si aparecen.\n- categoria vacía, salvo que la lista la indique.\n- No inventes nada: si falta un dato, deja la celda vacía y avísame al final de qué alumnos faltan datos.\nDevuélveme el CSV en un bloque de texto para copiarlo, sin nada más dentro.';
  }

  @override
  String get importAiCopy => 'Copiar el texto';

  @override
  String get importAiCopied => 'Texto copiado';

  @override
  String get importAiPrivacy =>
      'La lista tiene datos personales, a menudo de menores. Al pegarla en una IA, esos datos llegan a ese servicio: usa solo una que tu club pueda usar con estos datos.';

  @override
  String get importTemplateDone => 'Ya la tengo rellena';

  @override
  String get liveSharedTitle => 'Combates repartidos';

  @override
  String liveSharedLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count combates: los coge el primer tapiz libre',
      one: 'Queda 1 combate: lo coge el primer tapiz libre',
      zero: 'Todos disputados',
    );
    return '$_temp0';
  }

  @override
  String get errorMatsShared =>
      'Esta categoría reparte sus combates entre los tapices libres: sus grupos no eligen tapiz.';

  @override
  String get errorNoTiebreakDue =>
      'Ningún empate de este grupo espera un combate de desempate.';

  @override
  String get importPickCsv => 'Elegir el CSV';

  @override
  String get importCsvBody =>
      'Rellena la plantilla y guárdala como CSV (en Excel: Archivo > Guardar como > CSV). Se lee en este dispositivo y no se envía nada hasta revisar.';

  @override
  String importCsvRead(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alumnos leídos de $file',
      one: '1 alumno leído de $file',
    );
    return '$_temp0';
  }

  @override
  String importCsvErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Corrige estas $count líneas del archivo y vuelve a elegirlo:',
      one: 'Corrige esta línea del archivo y vuelve a elegirlo:',
    );
    return '$_temp0';
  }

  @override
  String importCsvLine(int line, String problem) {
    return 'Línea $line: $problem';
  }

  @override
  String get importCsvEmpty => 'el archivo está vacío';

  @override
  String importCsvHeader(String header) {
    return 'la primera fila no es la de la plantilla ($header)';
  }

  @override
  String get importCsvExtra => 'tiene más columnas que la plantilla';

  @override
  String importCsvSex(String value) {
    return 'sexo «$value»: escribe Mujer u Hombre';
  }

  @override
  String importCsvHeight(String value) {
    return 'estatura «$value»: centímetros sin decimales, como 128';
  }

  @override
  String importCsvWeight(String value) {
    return 'peso «$value»: kilos con coma, como 27,5';
  }

  @override
  String importReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revisar $count alumnos',
      one: 'Revisar 1 alumno',
    );
    return '$_temp0';
  }

  @override
  String get importCheckError =>
      'No se ha podido comprobar la lista. Inténtalo de nuevo.';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscritos',
      one: '1 inscrito',
    );
    return '$_temp0';
  }

  @override
  String get entriesSearch => 'Buscar por nombre';

  @override
  String get entriesRegister => 'Inscribir';

  @override
  String get entriesMore => 'Más acciones';

  @override
  String get entriesImportCsv => 'Importar desde CSV';

  @override
  String get entriesExport => 'Exportar inscripciones';

  @override
  String get entriesAll => 'Todos';

  @override
  String get entriesUngrouped => 'Sin grupo';

  @override
  String get entriesMissing => 'Faltan datos';

  @override
  String get entriesAnyCategory => 'Todas las categorías';

  @override
  String get entriesAnyClub => 'Todos los clubes';

  @override
  String get entriesNoMatch => 'Nadie coincide con la búsqueda o los filtros.';

  @override
  String get entriesPick => 'Elige a alguien de la lista para ver sus datos.';

  @override
  String get entriesNoHeight => 'Falta estatura';

  @override
  String get entriesNoWeight => 'Falta peso';

  @override
  String entriesAge(int age) {
    return '$age años';
  }

  @override
  String get entriesBirth => 'Nacimiento';

  @override
  String get entriesHeight => 'Estatura';

  @override
  String get entriesGroup => 'Grupo';

  @override
  String get entriesEdit => 'Editar datos';

  @override
  String get entriesDelete => 'Quitar inscripción';

  @override
  String get entriesDeleteBody =>
      'Se borra su inscripción en este evento. No se puede deshacer.';

  @override
  String get entryStepPerson => 'Persona';

  @override
  String get entryStepCompetition => 'Competición';

  @override
  String get entryStepConfirm => 'Confirmar';

  @override
  String get entryNext => 'Siguiente';

  @override
  String get entryBack => 'Atrás';

  @override
  String entryByAge(String category) {
    return 'Por edad le toca $category.';
  }

  @override
  String get entryNoAgeCategory =>
      'Ninguna categoría cubre su edad: elige una a mano.';

  @override
  String entryConsent(String privacy) {
    return 'La persona inscrita (o su madre, padre o tutor si es menor) conoce la $privacy de Brackety y acepta que sus datos se guarden para gestionar el evento.';
  }

  @override
  String get entryConsentRequired => 'Marca la casilla para inscribir.';

  @override
  String get testRulebookHint =>
      'Solo para esta prueba. Si no subes ninguno, el encargado ve el reglamento general.';

  @override
  String get testRestTitle => 'Descanso';

  @override
  String get testRest => 'Descanso mínimo (segundos)';

  @override
  String testRestHint(int seconds) {
    return 'El del evento son $seconds s. Se puede cambiar aunque ya haya enfrentamientos jugados.';
  }

  @override
  String get testRestInvalid => 'Entre 0 y 600 segundos';

  @override
  String get testWarningsTitle => 'Advertencias';

  @override
  String get testOwnReasons => 'Propios de esta prueba';

  @override
  String get testOwnReasonsOn => 'Una lista solo para esta prueba.';

  @override
  String get testOwnReasonsOff => 'Los del evento, arriba en Pruebas.';

  @override
  String get testReasons => 'Motivos';

  @override
  String get testRulebookTitle => 'Reglamento de la prueba';

  @override
  String get testRulebookAfterSave =>
      'Guarda la prueba para poder subir su reglamento.';

  @override
  String get rulebookNow => 'Ahora en tu tapiz';

  @override
  String get rulebookGeneral => 'Reglamento general';

  @override
  String get rulebookGeneralHint => 'Para las pruebas sin reglamento propio';

  @override
  String get rulebookLoading => 'Cargando el reglamento…';

  @override
  String get rulebookRetry => 'Reintentar';

  @override
  String get rulebookUnreadable => 'Este PDF no se puede mostrar';

  @override
  String get rulebookUnreadableHint =>
      'El archivo está dañado o protegido. Puedes descargarlo y abrirlo con otra app.';

  @override
  String get rulebookDownload => 'Descargar PDF';

  @override
  String get rulebookFullScreen => 'Abrir a pantalla completa';

  @override
  String get rulebookClose => 'Cerrar el reglamento';

  @override
  String get rulebookSearch => 'Buscar en el reglamento';

  @override
  String get rulebookSearchClose => 'Cerrar búsqueda';

  @override
  String get rulebookPrevMatch => 'Resultado anterior';

  @override
  String get rulebookNextMatch => 'Resultado siguiente';

  @override
  String get rulebookNoMatches => 'Sin resultados';

  @override
  String rulebookPage(int page, int count) {
    return 'Página $page de $count';
  }

  @override
  String get rulebookZoomIn => 'Ampliar';

  @override
  String get rulebookZoomOut => 'Reducir';

  @override
  String get rulebookFitWidth => 'Ajustar al ancho';

  @override
  String get rulebookOutline => 'Índice';

  @override
  String get rulebookMore => 'Más opciones del reglamento';

  @override
  String rulebookMatches(int current, int total) {
    return '$current de $total';
  }

  @override
  String groupCreatedTitle(int number) {
    return 'Grupo $number creado';
  }

  @override
  String groupCreatedPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count integrantes',
      one: '1 integrante',
    );
    return '$_temp0';
  }

  @override
  String get groupWaiting => 'Por enviar';

  @override
  String get waitingGroupsTitle => 'Por enviar';

  @override
  String waitingGroupsCount(int count) {
    return 'Por enviar: $count';
  }

  @override
  String get waitingGroupsEmpty => 'No hay grupos por enviar';

  @override
  String get waitingGroupsEmptyBody =>
      'Los grupos que crees esperan aquí hasta que los envíes a un tapiz.';

  @override
  String get waitingSharesMats => 'Sus combates irán a los tapices libres.';

  @override
  String get sendGroup => 'Enviar';

  @override
  String sendGroupToMat(int number) {
    return 'Enviar al tapiz $number';
  }

  @override
  String get sendGroupsTo => 'Enviar a:';

  @override
  String sendAllGroups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar los $count grupos',
      one: 'Enviar el grupo',
    );
    return '$_temp0';
  }

  @override
  String groupSentTo(int number, String mat) {
    return 'Grupo $number · $mat';
  }

  @override
  String get sendGroupsOffline =>
      'Sin conexión: no se ha enviado ningún grupo.';

  @override
  String get sendGroupsError => 'No se han podido enviar los grupos.';

  @override
  String get errorGroupAlreadySent =>
      'Alguno de esos grupos ya está en un tapiz. La lista se ha actualizado.';

  @override
  String get groupCreatedWaits =>
      'Espera en «Por enviar» hasta que lo mandes a un tapiz';

  @override
  String phaseFinishWaitingGroups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count grupos sin enviar a ningún tapiz.',
      one: 'Queda 1 grupo sin enviar a ningún tapiz.',
    );
    return '$_temp0';
  }

  @override
  String groupCreatedLeft(int count, String category) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count sin grupo en $category.',
      one: 'Queda 1 sin grupo en $category.',
    );
    return '$_temp0';
  }

  @override
  String groupCreatedAllDone(String category) {
    return 'Todos los de $category tienen grupo.';
  }

  @override
  String get groupCreatedNext => 'Crear el siguiente grupo';

  @override
  String get groupCreatedOtherCategory => 'Ir a otra categoría';

  @override
  String get clubMatLive => 'En directo';

  @override
  String get clubMatWatchFull => 'Ver en pantalla completa';

  @override
  String get clubMatWaiting => 'Esperando combate';

  @override
  String get clubMatWaitingBody =>
      'Cuando el encargado empiece el siguiente, lo verás aquí en directo.';

  @override
  String clubMatLastFinished(String time) {
    return 'Último acabado a las $time';
  }

  @override
  String clubMatDone(int number) {
    return 'Tapiz $number acabado';
  }

  @override
  String clubMatDoneBody(String time) {
    return 'El último acabó a las $time.';
  }

  @override
  String standingsTiesTitle(int count) {
    return 'Empate por decidir ($count)';
  }

  @override
  String standingsInPlayTitle(int count) {
    return 'En juego ($count)';
  }

  @override
  String standingsDoneTitle(int count) {
    return 'Acabados ($count)';
  }

  @override
  String standingsAllDone(int mat) {
    return 'Todos los grupos del Tapiz $mat han acabado';
  }

  @override
  String get standingsAllDoneBody =>
      'Están en «Acabados», plegados. Ábrelo para ver cada podio.';

  @override
  String get watchLatest => 'Lo último';

  @override
  String watchWaitingNext(String mat) {
    return 'Esperando el siguiente combate del $mat. Te avisamos aquí al empezar.';
  }

  @override
  String watchNewMatch(String mat) {
    return 'Ha empezado otro combate en el $mat';
  }

  @override
  String watchNewMatchWho(int group, String red, String blue) {
    return 'Grupo $group: $red contra $blue';
  }

  @override
  String get watchNewMatchOpen => 'Ver el nuevo combate';

  @override
  String get watchStayHere => 'Quedarme aquí';

  @override
  String get notFoundTitle => 'Esta página no existe';

  @override
  String notFoundBody(String path) {
    return 'La dirección $path no lleva a ninguna pantalla. Puede que el enlace esté mal copiado o que la pantalla haya cambiado de sitio.';
  }

  @override
  String get notFoundToEvents => 'Ir a Mis eventos';

  @override
  String get notFoundToStart => 'Ir al inicio';

  @override
  String setupLess(String label) {
    return 'Menos: $label';
  }

  @override
  String setupMore(String label) {
    return 'Más: $label';
  }

  @override
  String get setupNoDate => 'sin fecha';

  @override
  String get setupClearDate => 'Quitar la fecha';

  @override
  String get sportPickerTitle => 'Elige el deporte';

  @override
  String get sportPickerChoose => 'Elige un deporte';

  @override
  String get sportPickerSearch => 'Buscar deporte por nombre';

  @override
  String get sportPickerFilters => 'Filtros · próximamente';

  @override
  String sportPickerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deportes',
      one: '1 deporte',
    );
    return '$_temp0';
  }

  @override
  String get sportPickerSorted => 'A-Z';

  @override
  String get sportPickerRules => 'Con sus reglas de partida';

  @override
  String get sportPickerEmpty => 'Ningún deporte con ese nombre.';

  @override
  String get sportPickerMissingTitle => '¿No está tu deporte?';

  @override
  String get sportPickerMissingBody =>
      'Créalo con sus reglas y úsalo en tus eventos.';

  @override
  String get sportPickerCreate => 'Crear deporte';

  @override
  String get sportPickerName => 'Nombre del deporte';

  @override
  String get errorSportNameTaken => 'Ya hay un deporte con ese nombre.';

  @override
  String get errorSportLimit => 'Has llegado al máximo de deportes propios.';

  @override
  String get eventSeveralSports => 'Varios deportes dentro del mismo evento';

  @override
  String get eventSeveralSportsHint =>
      'Se puede cambiar mientras no haya grupos.';

  @override
  String get errorSportsModeLocked =>
      'Con grupos hechos ya no se puede cambiar si el evento tiene uno o varios deportes.';

  @override
  String get errorSportsModeOff =>
      'Activa «Varios deportes dentro del mismo evento» para elegir un deporte en cada prueba.';

  @override
  String testLadderRow(int n) {
    return '$n.ª advertencia';
  }

  @override
  String testLadderRowDisqualifies(int n) {
    return '$n.ª advertencia: descalifica';
  }

  @override
  String get testLadderGives => 'El rival suma';

  @override
  String get testLadderAdd => 'Añadir advertencia';

  @override
  String get testLadderRemove => 'Quitar la última';

  @override
  String get testLadderLastDisqualifies => 'La última descalifica';

  @override
  String get testLadderRepeats =>
      'Después de la última, vuelve a empezar desde la 1.ª.';

  @override
  String testLadderStepNone(int n) {
    return 'la $n.ª no da puntos';
  }

  @override
  String testLadderStep(int n, int p) {
    return 'la $n.ª da $p al rival';
  }

  @override
  String testLadderDisqualifies(int n) {
    return 'la $n.ª descalifica';
  }

  @override
  String testLadderSummary(String text) {
    return 'Resumen: $text.';
  }

  @override
  String get testTiesTitle => 'Empates';

  @override
  String get testOwnTies => 'Esta prueba desempata a su manera';

  @override
  String get testOwnTiesOff =>
      'Como el evento. Una categoría puede tener los suyos.';

  @override
  String get testOwnTiesOn =>
      'Solo para los grupos de esta prueba; si la categoría tiene los suyos, mandan los de la categoría.';

  @override
  String get errorTestSportLocked =>
      'Con enfrentamientos jugados, la prueba no puede cambiar de deporte. Puedes editarla.';

  @override
  String get testsGeneralWarnings => 'Advertencias generales';

  @override
  String get setupSport => 'Deporte';

  @override
  String setupSportNoRules(String name) {
    return '$name (sin reglas todavía)';
  }

  @override
  String get setupKindTitle => '¿Qué vas a organizar?';

  @override
  String get setupKindHint =>
      'Lo demás se elige en los pasos siguientes; todo se puede cambiar después en Ajustes.';

  @override
  String get setupKindLeagueHint =>
      'Varias fases que suman en una clasificación.';

  @override
  String get setupLeagueTitle => 'La liga';

  @override
  String get setupLeagueHint =>
      'Las fases, sus fechas y deportes van en el paso siguiente.';

  @override
  String get setupTournamentTitle => 'El torneo';

  @override
  String get setupDateTitle => 'Fecha y lugar';

  @override
  String get setupPhaseName => 'Nombre de la fase';

  @override
  String get setupDate => 'Fecha';

  @override
  String get setupPlace => 'Lugar';

  @override
  String get setupOptional => 'Opcional';

  @override
  String get setupGlobalStandings => 'Clasificación global';

  @override
  String get setupGlobalStandingsHint =>
      'Además de la de cada categoría, una con todas juntas.';

  @override
  String get setupMedals => 'Medallas y empates';

  @override
  String get setupChange => 'Cambiar';

  @override
  String setupMedalsOwn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías con medallas propias',
      one: '1 categoría con medallas propias',
    );
    return '$_temp0';
  }

  @override
  String get setupDone => 'Hecho';

  @override
  String get setupMedalsByCategory => 'Categorías con medallas distintas';

  @override
  String get setupMedalsByCategoryHint =>
      'Por defecto todas dan las mismas medallas.';

  @override
  String get setupMedalsAsEvent => 'Como el evento';

  @override
  String get setupMatsKnown => 'Ya lo sé';

  @override
  String get setupMatsOnTheDay => 'Lo decido el día';

  @override
  String get setupPhasesTitle => 'Fases';

  @override
  String get setupPhasesHint =>
      'Ahora se crea la primera; cada una de las demás se prepara cuando le toque, con lo que ya sepas de ella.';

  @override
  String get setupSameSport => '¿Todas las fases del mismo deporte?';

  @override
  String get setupFirstPhaseSport => 'Deporte de la Fase 1';

  @override
  String get setupPhaseCount => 'Número de fases';

  @override
  String setupPhaseN(int number) {
    return 'Fase $number';
  }

  @override
  String get setupMatsLabel => 'Tapices (opcional)';

  @override
  String setupAges(int min, int max) {
    return 'De $min a $max años';
  }

  @override
  String setupAgesFrom(int min) {
    return 'De $min años en adelante';
  }

  @override
  String get setupCategoriesTitle => 'Categorías';

  @override
  String get setupCategoriesHint =>
      'Solo nombre y edades. Cómo compite cada una (individual o por equipos, grupos, tiempos) lo dice cada prueba.';

  @override
  String get setupCategoriesEmpty =>
      'Sin categorías todavía: añade al menos una. Si van todos juntos, una de 0 años en adelante.';

  @override
  String get setupAgesInvalid => 'Edades entre 0 y 120.';

  @override
  String get setupCategoryNameTaken => 'Ya hay una categoría con ese nombre.';

  @override
  String get setupAgesNoTop => 'Vacío: sin tope';

  @override
  String get testFormatTitle => 'Cómo se compite';

  @override
  String get testFormatTeams => 'Por equipos';

  @override
  String get testTeamSize => 'Personas por equipo';

  @override
  String get testGroupsFrom => 'Grupos de, como mínimo';

  @override
  String get testGroupsTo => 'Grupos de, como máximo';

  @override
  String get testReturnLegHint => 'Todos contra todos dos veces.';

  @override
  String get testMatsTitle => 'Tapices';

  @override
  String get testMatsOwn => 'Un tapiz por grupo';

  @override
  String get testMatsShared => 'Al primer tapiz libre';

  @override
  String get testWildcards => 'Comodines';

  @override
  String get testWildcardsHint =>
      'El ayudante puede completar un grupo o un equipo con alguien que ya tiene uno; sus combates no le puntúan. Vale para todo el evento.';

  @override
  String testTeamsOf(int count) {
    return 'Equipos de $count';
  }

  @override
  String get testNoLimit => 'sin límite';

  @override
  String get testPlaysTitle => 'Categorías que la juegan';

  @override
  String get testPlaysNoCategories =>
      'Todavía no hay categorías: añádelas en su paso.';

  @override
  String testVariantOf(String summary) {
    return 'Variante: $summary';
  }

  @override
  String get testVariant => 'Variante';

  @override
  String testVariantTitle(String category) {
    return 'Variante de $category';
  }

  @override
  String get testAsTheTest => 'Como la prueba';

  @override
  String get testVariantEmptyHint => 'Vacío: como la prueba';

  @override
  String get testVariantOwnActions => 'Acciones propias';

  @override
  String get setupTemplateTitle => 'Añadir prueba';

  @override
  String get setupTemplateHint =>
      'Empieza con las reglas de un deporte y cámbialas a tu gusto.';

  @override
  String get setupTemplateNoRules =>
      'Reglas pendientes: todavía no se puede usar';

  @override
  String setupTemplateRules(String length, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones',
      one: '1 acción',
    );
    return '$length por combate, $_temp0';
  }

  @override
  String get setupCopyFrom => 'Copiar de otro evento o fase';

  @override
  String get setupCopyFromHint =>
      'Por ejemplo, las pruebas del Trofeo de Navidad.';

  @override
  String get setupBlankTest => 'Prueba en blanco';

  @override
  String get setupPointAction => 'Punto';

  @override
  String setupCopyAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count',
      one: 'Añadir 1',
      zero: 'Añadir',
    );
    return '$_temp0';
  }

  @override
  String get setupCopyNoEvents => 'No organizas otros eventos todavía.';

  @override
  String get setupCopyNoTests => 'Este evento no tiene pruebas.';

  @override
  String get setupTestsTitle => 'Pruebas';

  @override
  String get setupTestsHint =>
      'Cada prueba dice sus reglas, cómo compiten sus categorías y la variante de cada una.';

  @override
  String get setupTestsEmpty => 'Sin pruebas todavía: añade al menos una.';

  @override
  String get setupTestsEmptyPhase =>
      'Sin pruebas propias: puedes traer las de la fase anterior en «Qué se trae» o prepararlas después en Ajustes.';

  @override
  String setupTestPlayedBy(String categories) {
    return 'La juegan: $categories';
  }

  @override
  String get setupOrderTitle => 'Orden en cada categoría';

  @override
  String get setupOrder => 'Ordenar';

  @override
  String get presetGroups => 'Creador de grupos';

  @override
  String get presetMat => 'Encargado de tapiz';

  @override
  String get presetPodiums => 'Entregador de premios';

  @override
  String get presetControl => 'Mesa de control';

  @override
  String get presetEntries => 'Inscripción y pesaje';

  @override
  String get presetView => 'Solo mirar';

  @override
  String get personQrTitle => 'Acceso por QR';

  @override
  String get personInviteTitle => 'Invitar al equipo';

  @override
  String get personCreateQr => 'Crear QR';

  @override
  String get personSendInvite => 'Enviar invitación';

  @override
  String get personByEmail => 'Por email';

  @override
  String get personByQr => 'Por QR';

  @override
  String get personQrHint =>
      'Para quien no tiene cuenta: entra escaneando el QR y solo vale para esta fase.';

  @override
  String get personEmailHint =>
      'Le llega un enlace; entra con su cuenta o la crea.';

  @override
  String get personEmail => 'Email';

  @override
  String get personEmailInvalid => 'Escribe un email válido.';

  @override
  String get personName => 'Nombre';

  @override
  String get personScope => 'Para';

  @override
  String get personAllPhases => 'Todas las fases';

  @override
  String get personThisPhase => 'Solo esta fase';

  @override
  String get personWhatTheyDo => 'Qué puede hacer';

  @override
  String get setupTeamTitle => 'Equipo';

  @override
  String get setupTeamHint =>
      'Ayudantes y encargados: cada uno con lo que puede hacer. Puedes añadirlos después en Ajustes.';

  @override
  String get setupTeamEmpty => 'Nadie todavía. Sin equipo, lo haces todo tú.';

  @override
  String get setupTeamQrLater => 'QR al crear';

  @override
  String get setupTeamInviteLater => 'Se invita al crear';

  @override
  String setupRemovePerson(String name) {
    return 'Quitar a $name';
  }

  @override
  String get setupCreateQr => 'Crear acceso por QR';

  @override
  String setupMatsAsBefore(int count) {
    return 'Como la anterior ($count)';
  }

  @override
  String get setupMatsOther => 'Otro número';

  @override
  String get setupCarryTitle => 'Qué se trae';

  @override
  String get setupCarryHint =>
      'De la fase anterior. Lo que no traigas lo puedes preparar después en Ajustes.';

  @override
  String get setupCarryStaff => 'Equipo y permisos';

  @override
  String get setupCarryStaffHint =>
      'Menos quien entró por QR o era solo para esa fase.';

  @override
  String get setupMatsManagersTitle => 'Tapices y encargados';

  @override
  String get setupMatsManagersHint =>
      'Cada fase puede tener más o menos tapices. El encargado se puede cambiar luego en Ajustes › Tapices.';

  @override
  String get setupMatAsBefore => 'Como en la fase anterior';

  @override
  String get setupMatChanged => 'Cambiado';

  @override
  String get setupMatNew => 'Nuevo en esta fase';

  @override
  String setupMatTaken(String name, int number) {
    return '$name · Tapiz $number';
  }

  @override
  String get setupMatsNoStaff =>
      'No traes el equipo de la fase anterior, así que aún no hay a quién elegir. Invítalo en Ajustes › Equipo y elige los encargados en Ajustes › Tapices.';

  @override
  String get setupMatsNobodyCan =>
      'Nadie del equipo que traes puede llevar un tapiz. Dale el permiso «Llevar su tapiz» en Ajustes › Equipo y elige los encargados en Ajustes › Tapices.';

  @override
  String setupMatsSummary(int mats, int managed) {
    String _temp0 = intl.Intl.pluralLogic(
      mats,
      locale: localeName,
      other: '$mats tapices',
      one: '1 tapiz',
    );
    return '$_temp0 · $managed con encargado';
  }

  @override
  String get setupCarryCategories => 'Categorías';

  @override
  String get setupCarryCategoriesHint =>
      'Las mismas en todas las fases. Sin ellas, todos juntos en una.';

  @override
  String get setupCarryClubs => 'Clubes';

  @override
  String get setupCarryClubsHint => 'Los clubes que participan.';

  @override
  String get setupCarryMeasures => 'Peso y estatura';

  @override
  String get setupCarryMeasuresHint => 'Lo que se pide de cada inscrito.';

  @override
  String get setupCarryTests => 'Pruebas';

  @override
  String get setupCarryTestsHint =>
      'Apagado por defecto: cada fase prepara las suyas.';

  @override
  String get setupCarryTestsOwn => 'Esta fase ya tiene las suyas.';

  @override
  String get setupEntriesTitle => 'Inscritos';

  @override
  String setupEntriesAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Volver a inscribir a las $count',
      one: 'Volver a inscribir a 1 persona',
    );
    return '$_temp0';
  }

  @override
  String get setupEntriesAllHint =>
      'Todos los de la liga, con sus datos de la última fase.';

  @override
  String get setupEntriesSome => 'Elegir a quién';

  @override
  String setupEntriesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elegidas',
      one: '1 elegida',
      zero: 'Nadie elegido todavía',
    );
    return '$_temp0';
  }

  @override
  String get setupEntriesChoose => 'Elegir a quién';

  @override
  String get setupEntriesNone => 'Nadie todavía';

  @override
  String get setupEntriesNoneHint =>
      'Se inscriben después desde Inscripciones.';

  @override
  String setupEntriesMinors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hay $count menores',
      one: 'Hay 1 menor',
    );
    return '$_temp0: hace falta el consentimiento de sus tutores.';
  }

  @override
  String get setupEntriesEveryCategory => 'Todas';

  @override
  String setupEntriesMarkVisible(int count) {
    return 'Marcar los $count que se ven';
  }

  @override
  String setupEntriesUnmarkVisible(int count) {
    return 'Desmarcar los $count que se ven';
  }

  @override
  String get setupProblemName => 'Falta el nombre.';

  @override
  String get setupProblemDate => 'Falta la fecha.';

  @override
  String get setupProblemSport => 'Falta el deporte.';

  @override
  String get setupProblemCategories => 'Falta al menos una categoría.';

  @override
  String get setupProblemTests => 'Falta al menos una prueba.';

  @override
  String setupWarnCategoryWithoutTests(String category) {
    return '$category no juega ninguna prueba.';
  }

  @override
  String setupWarnTestWithoutCategories(String test) {
    return 'Nadie juega $test.';
  }

  @override
  String get setupWarnNoMats =>
      'Sin tapices todavía: los añades en Ajustes antes del día.';

  @override
  String get setupReviewTitle => 'Revisar';

  @override
  String get setupReviewHint => 'Todo se puede cambiar después en Ajustes.';

  @override
  String get setupNoName => 'Sin nombre';

  @override
  String setupReviewPhases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fases',
      one: '1 fase',
    );
    return '$_temp0; ahora se crea la primera';
  }

  @override
  String get setupEntriesAllShort => 'Todos los de la liga';

  @override
  String get setupStepKind => 'Tipo';

  @override
  String get setupStepEvent => 'Datos';

  @override
  String get setupNewLeague => 'Nueva liga';

  @override
  String get setupNewTournament => 'Nuevo torneo';

  @override
  String setupPreparePhase(int number) {
    return 'Preparar la Fase $number';
  }

  @override
  String get setupDraftSaved =>
      'Borrador guardado: lo sigues desde Mis eventos.';

  @override
  String get setupOffline =>
      'Sin conexión: no se ha creado nada. Inténtalo de nuevo cuando vuelva la red.';

  @override
  String get setupFailed => 'No se ha podido crear: no se ha guardado nada.';

  @override
  String get setupSaveDraft => 'Guardar borrador y salir';

  @override
  String get setupCreateTournament => 'Crear torneo';

  @override
  String get setupPrepare => 'Preparar la fase';

  @override
  String get setupNext => 'Siguiente';

  @override
  String get setupBack => 'Atrás';

  @override
  String setupStepOf(int number, int count, String name) {
    return 'Paso $number de $count: $name';
  }

  @override
  String get draftsTitle => 'Borradores';

  @override
  String draftsSaved(String when) {
    return 'Guardado el $when';
  }

  @override
  String get draftsDelete => 'Borrar borrador';

  @override
  String draftsDeleteConfirm(String title) {
    return '¿Borrar el borrador «$title»? No se puede deshacer.';
  }

  @override
  String get leagueClose => 'Cerrar la liga';

  @override
  String get leagueCloseConfirm =>
      'La liga pasa a Finalizados. Los resultados se pueden seguir corrigiendo, y se puede volver a abrir desde la liga.';

  @override
  String get leagueClosed => 'Liga cerrada: está en Finalizados.';

  @override
  String get homeBetweenPhases => 'Entre fases';

  @override
  String get homeGoesOnQuestion => '¿Sigue la liga?';

  @override
  String get homeGoesOnHint =>
      'Esta liga no dijo cuántas fases tiene. Si sigue, prepara la siguiente; si no, ciérrala y pasará a Finalizados.';

  @override
  String homeGoesOnYes(int number) {
    return 'Sí, preparar la Fase $number';
  }

  @override
  String get homeGoesOnNo => 'No, cerrar la liga';

  @override
  String homePhaseOverOn(String date) {
    return 'Acabada el $date';
  }

  @override
  String homePhaseToPrepare(String date) {
    return '$date · por preparar';
  }

  @override
  String get leaguePlanCount => 'Número de fases';

  @override
  String get leaguePlanOpenHint =>
      'Sin número fijo: al acabar cada fase se pregunta si la liga sigue.';

  @override
  String get leaguePlanToPrepare => 'por preparar';

  @override
  String get leagueReopen => 'Volver a abrir la liga';

  @override
  String get errorDraftTooBig =>
      'El borrador es demasiado grande para guardarse.';

  @override
  String get errorFormatDiffers =>
      'Una categoría juega dos pruebas con formatos distintos: deja el mismo formato en las dos.';

  @override
  String get errorOrderInvalid =>
      'El orden de las pruebas no coincide con las pruebas de la categoría. Vuelve a abrir el evento y prueba otra vez.';

  @override
  String get errorPhasesBelowPlayed =>
      'La liga ya tiene más fases que ese número.';

  @override
  String get errorPlanInvalid =>
      'Hay una fase prevista repetida o más allá del número de fases.';

  @override
  String get errorStaffEmailRequired =>
      'Falta el email de una persona del equipo.';

  @override
  String get errorStaffNameRequired =>
      'Falta el nombre de una persona del equipo con acceso por QR.';

  @override
  String get errorTooManyDrafts =>
      'Ya tienes 20 borradores: borra alguno para guardar otro.';

  @override
  String get errorUnknownCategory =>
      'Una de las categorías ya no existe o está repetida. Vuelve a abrir el evento y prueba otra vez.';

  @override
  String get settingsRulesInTests =>
      'Cada prueba tiene su duración, sus puntos y su diferencia: se cambian en Ajustes › Pruebas.';

  @override
  String get divisionTitle => 'Dividir por peso o estatura';

  @override
  String get divisionHint =>
      'Como en cualquier arte marcial: una categoría por cada clase dentro de estas edades.';

  @override
  String get divisionNone => 'No dividir';

  @override
  String get divisionWeight => 'Por peso';

  @override
  String get divisionHeight => 'Por estatura';

  @override
  String divisionLimits(String unit) {
    return 'Límites en $unit';
  }

  @override
  String get divisionLimitsHint => 'Separados por comas. Ej.: 30, 40, 50';

  @override
  String get divisionLimitsInvalid =>
      'Escribe números entre 1 y 300, separados por comas.';

  @override
  String get divisionOver => 'Más de';

  @override
  String get divisionUpTo => 'Hasta';

  @override
  String get divisionOpen => 'Sin límite';

  @override
  String get divisionEmptyClass => '«Más de» tiene que ser menor que «Hasta».';

  @override
  String get divisionNoLimits => 'Pon al menos un límite o elige «No dividir».';

  @override
  String get categoryNoTop => 'Sin tope';

  @override
  String categoryAgesTaken(String ages) {
    return 'Ya usadas: $ages';
  }

  @override
  String categoryClash(String name) {
    return 'Coincide con «$name». Cambia las edades o divide por peso o estatura.';
  }

  @override
  String categoryAddSeveral(int count) {
    return 'Añadir $count categorías';
  }

  @override
  String get setupSeveralTests => 'Varias pruebas en el evento';

  @override
  String setupSeveralTestsHint(String sport) {
    return 'Por ejemplo, Tambo y Grappling el mismo día. Si no, todas las categorías compiten con las reglas de $sport y te saltas el paso Pruebas.';
  }

  @override
  String setupSportRules(String sport) {
    return 'Todas las categorías, con las reglas de $sport. Se cambian después en Ajustes › Pruebas.';
  }

  @override
  String get testMoreOptions => 'Más opciones';

  @override
  String get testMoreOptionsHint =>
      'Grupos, tapices, desempates, descanso, advertencias y reglamento';

  @override
  String get setupCopyPickEvent => '¿De qué evento o fase?';

  @override
  String get setupCopyPickTests => 'Marca las pruebas que quieres copiar';

  @override
  String get setupTemplateBlankHint =>
      'Pones tú la duración y las acciones que puntúan.';

  @override
  String get categoryMoreFormat =>
      'Duración propia, equipos, grupos, tapices y medallas';

  @override
  String get categoryMorePodium => 'Medallas y empates propios';

  @override
  String get settingsMoreHint =>
      'Equipos, superioridad, descanso mínimo y puntos por asistir';

  @override
  String get setupMoreHint => 'Medallas, empates, peso y estatura';

  @override
  String get setupSaveDraftShort => 'Guardar borrador';

  @override
  String get presetAdmin => 'Administrador del evento';

  @override
  String get presetAdminHint => 'Todo lo del día salvo el personal y reabrir';

  @override
  String get presetMatHint => 'Lleva lo que se juega en su tapiz';

  @override
  String get presetGroupsHint => 'Hace grupos y equipos; apunta pesos';

  @override
  String get presetPodiumsHint => 'Ve y entrega los podios';

  @override
  String get presetControlHint => 'Mueve grupos y resuelve revisiones';

  @override
  String get presetEntriesHint => 'Da de alta y apunta pesos y estaturas';

  @override
  String get presetViewHint => 'Ve grupos, tapices y resultados';

  @override
  String get presetCustom => 'Personalizado';

  @override
  String get presetCustomHint => 'Marca tú cada permiso';

  @override
  String get presetLabel => 'Tipo de ayudante';

  @override
  String get presetChoose => 'Elige qué hará';

  @override
  String get presetNoneYet =>
      'Elige qué hará para poder continuar. No se marca nada por defecto.';

  @override
  String get presetCan => 'Podrá';

  @override
  String get presetSomethingElse => '¿Algo distinto? Elige «Personalizado».';

  @override
  String get permissionsBefore => 'Antes de competir';

  @override
  String get permissionsOnMat => 'En el tapiz';

  @override
  String get permissionsDesk => 'Mesa del evento';

  @override
  String get permissionsEnd => 'Al terminar';

  @override
  String get permissionsSensitive => 'Datos sensibles';

  @override
  String get permissionMoveGroupsNeedsMat => 'Primero «Llevar su tapiz»';

  @override
  String get permissionViewIncluded =>
      'Va incluido con el panel, las revisiones o los podios';

  @override
  String get permissionPersonalDataNote =>
      'Fechas de nacimiento y datos de menores';

  @override
  String get testChangeTitle => 'Cambia la prueba';

  @override
  String testChangeWhere(int test, int tests, int group) {
    return 'Prueba $test de $tests · Grupo $group';
  }

  @override
  String get testChangeSamePairs =>
      'Las parejas se repiten: es otra prueba, con otras reglas.';

  @override
  String get testChangeTime => 'Tiempo';

  @override
  String get testChangeNoClock => 'Sin tiempo';

  @override
  String get testChangeWins => 'Gana';

  @override
  String testChangeWinsAt(int points) {
    return 'El primero en llegar a $points';
  }

  @override
  String get testChangeScores => 'Puntúa';

  @override
  String testChangeStart(String test) {
    return 'Empezar $test';
  }

  @override
  String get matTestsNow => 'Se juega ahora';

  @override
  String get matTestsAllDone => 'Todas las pruebas jugadas';

  @override
  String matTestStepDone(String test) {
    return 'Hecha: $test';
  }

  @override
  String matTestStepNow(String test) {
    return 'Ahora: $test';
  }

  @override
  String matTestStepLater(String test) {
    return 'Después: $test';
  }

  @override
  String get matTestChanged => 'Ha cambiado la prueba.';

  @override
  String matTestChangedText(String category, String test) {
    return '$category: ahora se juega $test. Las parejas se repiten, con otras reglas.';
  }

  @override
  String get matTestChangedOk => 'Entendido';

  @override
  String matNewTestTag(int group) {
    return 'Prueba nueva para el grupo $group';
  }

  @override
  String get standingsTapHint =>
      'Toca a un alumno para ver o poner advertencias y notas fuera de los combates.';

  @override
  String get standingsOffMatchLegend => 'incluye advertencias fuera de combate';

  @override
  String get standingsNoteLegend => 'tiene nota';

  @override
  String remarksSplit(int inMatch, int offMatch) {
    return '$inMatch en combate · $offMatch fuera';
  }

  @override
  String remarksSplitMatch(int inMatch) {
    return '$inMatch en combate';
  }

  @override
  String get remarksNone => 'ninguna';

  @override
  String get remarksAddWarning => 'Poner advertencia';

  @override
  String get remarksAddNote => 'Añadir nota';

  @override
  String get remarksHistory => 'Advertencias y notas';

  @override
  String get remarksEmpty =>
      'Sin advertencias ni notas. Las de sus combates también aparecerán aquí.';

  @override
  String get remarksKindWarning => 'Advertencia · fuera de combate';

  @override
  String get remarksKindNote => 'Nota';

  @override
  String remarksKindMatch(int match, String test) {
    return 'Advertencia · combate $match · $test';
  }

  @override
  String remarksKindMatchNoTest(int match) {
    return 'Advertencia · combate $match';
  }

  @override
  String get remarksOneHand => 'Advertencia por golpear con una mano';

  @override
  String get remarksFromMatch => 'se quita desde el combate';

  @override
  String get remarksPending => 'Pendiente de enviar';

  @override
  String get remarksRemove => 'Quitar';

  @override
  String get remarksRemoveWarning =>
      '¿Quitar esta advertencia? Deja de contar en el desempate; queda quién la quitó y cuándo.';

  @override
  String get remarksRemoveNote =>
      '¿Quitar esta nota? Queda quién la quitó y cuándo.';

  @override
  String get remarksRemoved => 'Quitada';

  @override
  String get remarksWarnTitle => 'Poner advertencia fuera de combate';

  @override
  String get remarksWarnHint =>
      'Vale para todo el grupo, no para una prueba. Cuenta en el desempate «menos advertencias».';

  @override
  String get remarksReason => 'Motivo';

  @override
  String get remarksOtherReason => 'Otro motivo (opcional)';

  @override
  String get remarksOtherHint => 'Escribe el motivo';

  @override
  String get remarksPickReason => 'Elige un motivo o escribe otro.';

  @override
  String remarksEffect(String name, int from, int to) {
    return 'Advertencias de $name en el grupo: $from → $to.';
  }

  @override
  String get remarksNoteHint =>
      'No cambia la clasificación. La ven el club y quien tenga acceso a este tapiz.';

  @override
  String get remarksNoteLabel => 'Nota';

  @override
  String get remarksNoteEmpty => 'Escribe la nota.';

  @override
  String get remarksSaveNote => 'Guardar nota';

  @override
  String remarksWarned(String name) {
    return 'Advertencia puesta a $name';
  }

  @override
  String get remarksNoted => 'Nota guardada';

  @override
  String get remarksTieTitle => 'Cambia un empate.';

  @override
  String get remarksTieBody => 'Hay que decidir el orden otra vez.';

  @override
  String get remarksDecide => 'Decidir el orden';

  @override
  String get remarksReadOnlyTitle => 'Solo lectura.';

  @override
  String get remarksReadOnly =>
      'Ponen advertencias y notas el encargado de este tapiz y el club.';

  @override
  String get remarksOfflineTitle => 'Sin red.';

  @override
  String get remarksOffline =>
      'Está guardada en este dispositivo y se enviará al volver la conexión.';

  @override
  String get remarksErrorTitle => 'No se ha podido guardar.';

  @override
  String get remarksError =>
      'Inténtalo otra vez; no se ha perdido lo que has elegido.';

  @override
  String remarksMeta(String time, String by) {
    return '$time · $by';
  }

  @override
  String get leagueSettingsTitle => 'Ajustes de la liga';

  @override
  String get leagueBackToLeague => 'Volver a la liga';

  @override
  String leagueKindSport(String sport) {
    return 'Liga por fases · $sport';
  }

  @override
  String leagueMeta(int phases, int played, int categories, int people) {
    String _temp0 = intl.Intl.pluralLogic(
      phases,
      locale: localeName,
      other: '$phases fases',
      one: '1 fase',
    );
    String _temp1 = intl.Intl.pluralLogic(
      played,
      locale: localeName,
      other: '$played jugadas',
      one: '1 jugada',
      zero: 'ninguna jugada',
    );
    String _temp2 = intl.Intl.pluralLogic(
      categories,
      locale: localeName,
      other: '$categories categorías',
      one: '1 categoría',
    );
    String _temp3 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people personas',
      one: '1 persona',
    );
    return '$_temp0 · $_temp1 · $_temp2 · $_temp3';
  }

  @override
  String get leagueClosedChip => 'Cerrada · en Finalizados';

  @override
  String leaguePhaseTileDone(int count) {
    return 'Acabada · $count';
  }

  @override
  String leaguePhaseTileLive(int count) {
    return 'En curso · $count inscritos';
  }

  @override
  String leaguePhaseTileNext(int count) {
    return 'Siguiente · $count inscritos';
  }

  @override
  String get leaguePhaseTilePlanned => 'Prevista';

  @override
  String get leaguePhaseNoDate => 'Sin fecha';

  @override
  String leagueStepLiveTitle(int number) {
    return 'La Fase $number se juega hoy';
  }

  @override
  String get leagueStepLiveBody =>
      'La clasificación suma cada combate al acabar. Sigue el día desde el panel de la fase.';

  @override
  String leagueStepOpenPanel(int number) {
    return 'Abrir el panel de la Fase $number';
  }

  @override
  String leagueStepOpenPhase(int number) {
    return 'Abrir la Fase $number';
  }

  @override
  String leagueStepComingTitle(int number, String date) {
    return 'La Fase $number es el $date';
  }

  @override
  String leagueStepComingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hay $count inscritos.',
      one: 'Hay 1 inscrito.',
      zero: 'Aún no hay inscritos.',
    );
    return '$_temp0 Termina de montar la fase (tapices, equipo, inscripciones) desde su panel.';
  }

  @override
  String leagueStepBetweenTitle(int number, String date) {
    return 'La Fase $number acabó el $date';
  }

  @override
  String leagueStepBetweenBody(int next) {
    return 'Prepara la Fase $next con lo que ya sabe la liga: categorías, equipo, clubes y quién se reinscribe.';
  }

  @override
  String leagueStepOverTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las $count fases han acabado',
      one: 'La fase ha acabado',
    );
    return '$_temp0';
  }

  @override
  String leagueStepOverBody(int done, int total) {
    return 'Entrega los premios de la liga por categoría y después ciérrala. Llevas $done de $total categorías entregadas.';
  }

  @override
  String get leagueStepClosedTitle => 'Liga cerrada';

  @override
  String get leagueStepClosedBody =>
      'Sigue en Finalizados. Puedes corregir resultados de cualquier fase y la clasificación se recalcula.';

  @override
  String get leagueDeliverPrizes => 'Entregar los premios';

  @override
  String get leagueSeePrizes => 'Ver la entrega de premios';

  @override
  String get leagueStandingsTitle => 'Clasificación';

  @override
  String leagueStandingsAbout(int points) {
    return 'Suma de las fases: $points por asistir más los puntos de los combates.';
  }

  @override
  String get leagueDownload => 'Descargar';

  @override
  String leagueMedalsLine(String podium) {
    return 'Medallas: $podium';
  }

  @override
  String get leaguePlace => 'Puesto';

  @override
  String get leaguePerson => 'Persona';

  @override
  String get leagueWarningsColumn => 'Avisos';

  @override
  String get leagueTotal => 'Total';

  @override
  String leaguePhaseShort(int number) {
    return 'F$number';
  }

  @override
  String get leagueAbsent => 'No vino';

  @override
  String get leagueNoPointsYet => 'Aún no hay puntos';

  @override
  String get leagueNoPointsYetBody =>
      'La clasificación aparece al acabar el primer combate.';

  @override
  String get leagueStandingsLegend =>
      'Fila con borde grueso: corte del podio. «–»: no vino; «·»: aún no se ha jugado. Toca una persona para ver su ficha.';

  @override
  String leagueWarningsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avisos',
      one: '1 aviso',
    );
    return '$_temp0';
  }

  @override
  String leagueDisqualifiedShort(int count) {
    return '$count descalif.';
  }

  @override
  String get leagueSectionName => 'Nombre';

  @override
  String get leagueSectionPhases => 'Fases';

  @override
  String get leagueSectionAttendance => 'Puntos por asistir';

  @override
  String get leagueSectionPodiums => 'Podios y clasificación';

  @override
  String get leagueSectionDelivery => 'Entrega de premios';

  @override
  String get leagueSectionClose => 'Cerrar la liga';

  @override
  String get leagueGroupLeague => 'La liga';

  @override
  String get leagueGroupStandings => 'Clasificación';

  @override
  String get leagueGroupPrizes => 'Premios';

  @override
  String get leagueGroupEnd => 'Final de la liga';

  @override
  String get leagueAboutName =>
      'Sale en Mis eventos, en la pantalla de la liga, en la clasificación y en las descargas. Cada fase tiene su nombre en sus propios Ajustes.';

  @override
  String get leagueAboutPhases =>
      'Cuántas fases tiene la liga y lo que ya sabes de las que faltan. Cada fase se monta del todo al prepararla.';

  @override
  String get leagueAboutAttendance =>
      'Los que suma cada persona por venir a una fase, además de los de sus combates. Cambiarlos recalcula la clasificación.';

  @override
  String get leagueAboutPodiums =>
      'Las medallas que da la liga al final, sobre la suma de todas las fases.';

  @override
  String get leagueAboutDelivery =>
      'Los podios finales de cada categoría, para marcarlos entregados.';

  @override
  String get leagueAboutClose =>
      'La pasa a Finalizados en Mis eventos. Se pueden seguir corrigiendo resultados y se puede volver a abrir.';

  @override
  String leagueHintPhases(int count, int played) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fases',
      one: '1 fase',
    );
    return '$_temp0: $played jugadas';
  }

  @override
  String leagueHintAttendance(int points) {
    return '$points en cada fase';
  }

  @override
  String leagueHintAttendanceOwn(int points, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fases con otros',
      one: '1 fase con otros',
    );
    return '$points en cada fase; $_temp0';
  }

  @override
  String leagueHintDelivery(int done, int total) {
    return '$done de $total categorías entregadas';
  }

  @override
  String get leagueHintDeliveryWaits => 'Se abre al acabar la última fase';

  @override
  String get leagueHintClose => 'La pasa a Finalizados; se puede reabrir';

  @override
  String get leagueHintClosed => 'Cerrada; se puede reabrir';

  @override
  String leaguePlayedPhase(int number) {
    return 'Fase $number · jugada';
  }

  @override
  String get leagueOpenItsPanel => 'Abrir su panel';

  @override
  String get leagueAttendanceAll => 'En todas las fases';

  @override
  String get leagueAttendanceRange => 'De 0 a 100.';

  @override
  String get leagueAttendanceOwnTitle => 'Fases con otros puntos';

  @override
  String leagueAttendanceOwnHint(int points) {
    return 'Por si una fase cuenta distinto. Las demás, $points.';
  }

  @override
  String get leagueAttendanceAsLeague => 'Como la liga';

  @override
  String leagueAttendanceOwn(int points) {
    return 'Propios: $points';
  }

  @override
  String get leagueChange => 'Cambiar';

  @override
  String get leagueDeliveryWhoTitle => 'Quién puede entregar';

  @override
  String get leagueDeliveryWhoClub =>
      'El club, siempre. Y los ayudantes con el permiso Podios en la última fase (se da en Ajustes de la fase › Equipo).';

  @override
  String get leagueDeliveryOpens => 'Se abre al acabar la última fase';

  @override
  String get leagueDeliveryOpensHint =>
      'Cada categoría se puede entregar en cuanto termina en esa fase, sin esperar a las demás.';

  @override
  String get leagueOpenDelivery => 'Abrir la entrega';

  @override
  String get leagueClosePlayed => 'Fases jugadas';

  @override
  String get leagueCloseDelivered => 'Premios entregados';

  @override
  String leagueOf(int done, int total) {
    return '$done de $total';
  }

  @override
  String get leagueCloseNow => 'Cerrar la liga ahora';

  @override
  String leagueCloseUndelivered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count categorías por entregar.',
      one: 'Falta 1 categoría por entregar.',
    );
    return '$_temp0 Puedes cerrarla igual y entregarlas después.';
  }

  @override
  String get leaguePrizesTitle => 'Entrega de premios';

  @override
  String leaguePrizesProgress(int done, int total) {
    return '$done de $total categorías entregadas';
  }

  @override
  String get leaguePrizesSub =>
      'Clasificación final de la liga. Al entregar, se avisa si luego cambia el podio.';

  @override
  String get leaguePrizesAllDone => 'Todo entregado';

  @override
  String get leaguePrizesAllDoneSub =>
      'Ya puedes cerrar la liga; se puede reabrir.';

  @override
  String leaguePrizesAll(int count) {
    return 'Todas ($count)';
  }

  @override
  String leaguePrizesTodo(int count) {
    return 'Por entregar ($count)';
  }

  @override
  String leaguePrizesDone(int count) {
    return 'Entregadas ($count)';
  }

  @override
  String get leaguePrizeDelivered => 'Entregado';

  @override
  String get leaguePrizeTodo => 'Por entregar';

  @override
  String get leaguePrizeWaits => 'Aún combaten';

  @override
  String get leaguePrizePending => 'Pendiente de enviar';

  @override
  String get leaguePrizeMark => 'Marcar entregado';

  @override
  String get leaguePrizeOpensLater => 'Se abre al acabar la categoría';

  @override
  String get leaguePrizeNoMedals => 'Sin medallas: nadie tiene puntos.';

  @override
  String get leaguePrizeOffline => 'Sin red: se enviará al volver la conexión.';

  @override
  String leaguePrizeChanged(String before) {
    return 'El podio cambió después de entregar. Entonces era: $before';
  }

  @override
  String get leaguePrizeEmpty =>
      'Aún no hay categorías con personas en la liga.';

  @override
  String leagueAttendanceInLeague(int points) {
    return 'Puntos por asistir: $points. Se cambian en Ajustes de la liga.';
  }

  @override
  String get leagueCannotOpen => 'No puedes ver esta liga';

  @override
  String get leagueSeeRecord => 'Ver su ficha';

  @override
  String remarksKindOut(int match, String test) {
    return 'Descalificación · combate $match · $test';
  }

  @override
  String remarksKindOutNoTest(int match) {
    return 'Descalificación · combate $match';
  }

  @override
  String remarksAgainst(String rival) {
    return 'contra $rival';
  }

  @override
  String remarksClock(String clock) {
    return 'reloj $clock';
  }

  @override
  String get remarksOpenMatch => 'Abre el combate';

  @override
  String groupRemarksTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Advertencias y notas del grupo · $count advertencias',
      one: 'Advertencias y notas del grupo · 1 advertencia',
      zero: 'Advertencias y notas del grupo',
    );
    return '$_temp0';
  }

  @override
  String get groupRemarksEmpty =>
      'Nadie tiene advertencias, descalificaciones ni notas en este grupo.';

  @override
  String resultsGroupWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count advertencias',
      one: '1 advertencia',
      zero: 'Sin advertencias',
    );
    return '$_temp0';
  }

  @override
  String get resultsOpenGroup => 'Ver clasificación';

  @override
  String resultsPoints(int points) {
    return '$points pts';
  }

  @override
  String get resultsCloseGroup => 'Cerrar la clasificación';

  @override
  String get standingsColLosses => 'D';

  @override
  String get standingsColLossesFull => 'Derrotas';

  @override
  String standingsLineCompetition(int wins, int losses, int warnings) {
    String _temp0 = intl.Intl.pluralLogic(
      wins,
      locale: localeName,
      other: '$wins victorias',
      one: '1 victoria',
    );
    String _temp1 = intl.Intl.pluralLogic(
      losses,
      locale: localeName,
      other: '$losses derrotas',
      one: '1 derrota',
    );
    String _temp2 = intl.Intl.pluralLogic(
      warnings,
      locale: localeName,
      other: '$warnings advertencias',
      one: '1 advertencia',
    );
    return '$_temp0, $_temp1, $_temp2';
  }

  @override
  String get sheetNowNotStarted => 'Inscrito';

  @override
  String get sheetNowNotStartedHint => 'El evento aún no ha comenzado.';

  @override
  String get sheetNowWaitingGroup => 'Esperando grupo';

  @override
  String get sheetNowWaitingGroupHint => 'Aún no está en ningún grupo.';

  @override
  String get sheetNowLive => 'En juego ahora';

  @override
  String sheetNowLiveHint(String rival, String mat) {
    return 'Contra $rival · $mat';
  }

  @override
  String get sheetNowQueued => 'En cola';

  @override
  String sheetNowQueuedHint(String rival, String mat) {
    return 'Lo siguiente: contra $rival · $mat';
  }

  @override
  String sheetNowFinished(int place) {
    return 'Ha acabado: $place.º del grupo';
  }

  @override
  String get sheetNowFinishedHint => 'Todos sus enfrentamientos están jugados.';

  @override
  String sheetGroupTitle(int group, int place, int count) {
    return 'Grupo $group · va $place.º de $count';
  }

  @override
  String sheetGroupTitleDone(int group, int place, int count) {
    return 'Grupo $group · acabó $place.º de $count';
  }

  @override
  String sheetWinsLosses(int wins, int losses) {
    return '$wins ganados · $losses perdidos';
  }

  @override
  String get sheetOpenGroup => 'Abrir la ficha del grupo';

  @override
  String get sheetNoGroupTitle => 'Aún sin grupo';

  @override
  String get sheetNoGroupBody =>
      'Al meterlo en un grupo, aquí saldrán su grupo, sus enfrentamientos, sus advertencias y su puesto.';

  @override
  String get sheetRemarksTitle => 'Advertencias y notas';

  @override
  String get sheetRemarksNone => 'Ninguna.';

  @override
  String sheetRemarkWarning(String reason) {
    return 'Advertencia fuera de enfrentamiento · $reason';
  }

  @override
  String sheetRemarkNote(String text) {
    return 'Nota · $text';
  }

  @override
  String sheetPrize(String medal, int group) {
    return '$medal del grupo $group';
  }

  @override
  String sheetPrizeDelivered(String time, String who) {
    return 'Entregada a las $time por $who';
  }

  @override
  String sheetPrizeDeliveredAt(String time) {
    return 'Entregada a las $time';
  }

  @override
  String get sheetPrizeWaiting => 'Aún sin entregar';

  @override
  String sheetMatchesTitle(int count) {
    return 'Enfrentamientos ($count)';
  }

  @override
  String sheetMatchPending(String mat) {
    return 'Pendiente · $mat';
  }

  @override
  String sheetMatchLive(String mat) {
    return 'En juego · $mat';
  }

  @override
  String get sheetPaid => 'Pagado';

  @override
  String get sheetPaidHint => 'Solo la marca: la app no cobra.';

  @override
  String sheetPaidBy(String who, String when) {
    return 'Lo cambió $who el $when';
  }

  @override
  String get sheetConsent => 'Consentimiento del tutor';

  @override
  String get sheetConsentYes => 'Sí';

  @override
  String get sheetConsentMissing => 'Falta';

  @override
  String get sheetConsentAdult => 'No hace falta (adulto)';

  @override
  String get sheetLeagueTitle => 'En la liga';

  @override
  String sheetLeaguePlace(int place, int total) {
    return '$place.º en la clasificación general · $total puntos';
  }

  @override
  String sheetLeaguePhases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fases jugadas',
      one: '1 fase jugada',
    );
    return '$_temp0';
  }

  @override
  String clubsEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscritos',
      one: '1 inscrito',
      zero: 'Sin inscritos',
    );
    return '$_temp0';
  }

  @override
  String get clubsStatEntered => 'inscritos';

  @override
  String get clubsStatCategories => 'categorías';

  @override
  String get clubsStatWarned => 'con aviso';

  @override
  String get clubsDownload => 'Descargar listado';

  @override
  String get clubsDownloadAll => 'Descargar todos los listados';

  @override
  String get clubsDownloadPdf => 'PDF';

  @override
  String get clubsDownloadSheet => 'Hoja de cálculo';

  @override
  String clubsDownloadTitle(String club) {
    return 'Listado de $club';
  }

  @override
  String get clubsDownloadAllTitle => 'Listados por club';

  @override
  String get clubsAthletes => 'Sus inscritos';

  @override
  String get clubsAthletesHint =>
      'Cada nombre abre su ficha, la misma que en Inscripciones.';

  @override
  String get clubsNoAthletes => 'Este club aún no tiene inscritos.';

  @override
  String get clubsGone => 'Este club ya no está en el evento.';

  @override
  String get clubsSaveNew => 'Añadir club';

  @override
  String get staffPageEmpty =>
      'Aún no hay nadie en el personal. Añade a quien te ayuda.';

  @override
  String get staffPageMatManagers => 'Encargados de tapiz';

  @override
  String get staffPageMatManagersHint => 'Llevan lo que se juega en su tapiz';

  @override
  String get staffPageHelpers => 'Ayudantes';

  @override
  String get staffPageHelpersHint =>
      'Hacen grupos, entregan premios, controlan…';

  @override
  String get staffPagePending => 'Pendientes de entrar';

  @override
  String get staffPagePendingHint => 'Aún no han entrado';

  @override
  String staffPageMat(int mat) {
    return 'Tapiz $mat';
  }

  @override
  String get staffPageNothingYet => 'Aún no puede hacer nada';

  @override
  String staffPageByEmail(String state) {
    return 'Invitación por email · $state';
  }

  @override
  String get staffPageQrNotYet => 'Acceso por QR · aún no ha entrado';

  @override
  String get staffPageAdd => 'Añadir persona';

  @override
  String staffPageEntersAccount(String username) {
    return 'Entra con su cuenta · $username';
  }

  @override
  String staffPageEntersQr(String signIn) {
    return 'Entra con el QR del club · $signIn';
  }

  @override
  String get staffPageNameHelp =>
      'Para reconocerle en Personal y en los tapices.';

  @override
  String staffPageSignedInAt(String time) {
    return 'Entró a las $time.';
  }

  @override
  String get staffPageNotYet => 'Aún no ha entrado.';

  @override
  String get staffPageQrEnded => 'Ya no puede entrar.';

  @override
  String get staffPageRenewTitle => 'Nuevo QR y contraseña';

  @override
  String get staffPageRenewHint =>
      'Si ha perdido el móvil o la contraseña. Cierra su sesión y enseña un QR, un usuario y una contraseña nuevos.';

  @override
  String get staffPageRenew => 'Crear nuevo QR';

  @override
  String get staffPageEndHint =>
      'Dejará de poder entrar y se cerrará su sesión.';

  @override
  String get staffPageWhatTheyDo => 'Qué hace';

  @override
  String get staffPageWhatTheyDoHint =>
      'Elige su papel: cada uno trae sus permisos.';

  @override
  String get staffPageNewKindHint =>
      'Elígelo ahora o cámbialo luego en Personal.';

  @override
  String get staffPageCan => 'Qué puede hacer';

  @override
  String staffPageCanHint(String kind) {
    return 'Lo que trae «$kind». Puedes ajustarlo a mano.';
  }

  @override
  String get staffPageCanCustom =>
      'Ajustado a mano: no coincide con ningún papel.';

  @override
  String get staffPageCanNone =>
      'Elige qué hace o marca a mano lo que puede hacer.';

  @override
  String get staffPageRemove => 'Quitar del personal';

  @override
  String staffPageRemoveConfirm(String name) {
    return '$name deja el personal de este evento. Puedes añadirle de nuevo.';
  }

  @override
  String get staffPageHow => 'Cómo entra';

  @override
  String get staffPageQrHint =>
      'Para quien no tiene cuenta: escanea el QR y entra solo en este evento.';

  @override
  String get staffPageCredentialsTitle => 'Si se le cierra la sesión';

  @override
  String get staffPageCredentialsEnd =>
      'Entra solo en este evento y mientras dure. Al terminar, el acceso deja de funcionar.';

  @override
  String get staffPageDone => 'Listo';

  @override
  String get sheetBackToEntries => 'Volver a Inscripciones';

  @override
  String get documentsTitle => 'Documentos de interés';

  @override
  String get documentsHint =>
      'Otros archivos útiles para el evento. Cada uno con su nombre, para qué sirve y quién puede verlo.';

  @override
  String get documentsRulebooks => 'Reglamentos';

  @override
  String get documentsNone => 'Aún no hay documentos.';

  @override
  String get documentAdd => 'Añadir documento';

  @override
  String get documentEdit => 'Editar documento';

  @override
  String get documentName => 'Nombre';

  @override
  String get documentNameRequired => 'Pon un nombre al documento';

  @override
  String get documentDescription => 'Descripción (opcional)';

  @override
  String get documentWho => 'Quién puede verlo';

  @override
  String get documentAll => 'Todo el personal';

  @override
  String get documentChooseFile => 'Elegir PDF';

  @override
  String get documentFileRequired => 'Elige el PDF del documento';

  @override
  String get documentSave => 'Guardar documento';

  @override
  String get documentSaved => 'Documento guardado';

  @override
  String get documentFailed =>
      'No se pudo guardar el documento. Comprueba la conexión e inténtalo otra vez.';

  @override
  String get documentUploadError =>
      'No se pudo subir: tiene que ser un PDF de hasta 10 MB.';

  @override
  String get eventTabDocuments => 'Documentos';

  @override
  String get menuToggle => 'Mostrar u ocultar el menú';

  @override
  String get settingsAboutMats =>
      'Cuántos tapices hay, quién lleva cada uno y cuáles están en uso.';

  @override
  String settingsSectionMatsHint(int count, Object managed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tapices',
      one: '1 tapiz',
    );
    return '$_temp0 · $managed con encargado';
  }

  @override
  String get eventFormat => 'Formato';

  @override
  String get eventFormatGroups => 'Grupos';

  @override
  String get eventFormatGroupsHint =>
      'Todos contra todos dentro de cada grupo.';

  @override
  String get eventFormatKnockout => 'Eliminatoria';

  @override
  String get eventFormatKnockoutHint =>
      'Próximamente: cuadro con eliminación directa.';

  @override
  String get settingsSectionPrizes => 'Premios';

  @override
  String get settingsAboutPrizes =>
      'Qué se entrega, cuándo y en qué orden lo ve quien entrega.';

  @override
  String get prizesHow => 'Cómo se entregan';

  @override
  String get prizesNone => 'Sin premios';

  @override
  String get prizesNoneHint =>
      'No hay medallas: se ocultan en las clasificaciones.';

  @override
  String get prizesByGroup => 'Por grupo';

  @override
  String get prizesByGroupHint =>
      'Cada grupo reparte sus medallas según su clasificación.';

  @override
  String get prizesByStanding => 'Por clasificación';

  @override
  String get prizesByStandingHint =>
      'Próximamente: medallas por la clasificación de la categoría.';

  @override
  String rulebookOfSport(String sport) {
    return 'Reglamento de $sport';
  }

  @override
  String get documentDescriptionTooLong =>
      'La descripción puede tener hasta 300 caracteres.';

  @override
  String get measuresTitle => 'Peso y estatura';

  @override
  String get entriesNoSex => 'Falta sexo';

  @override
  String levelBy(String measure) {
    return 'Por $measure';
  }

  @override
  String get levelMeasureSex => 'sexo';

  @override
  String get levelMeasureWeight => 'peso';

  @override
  String get levelMeasureHeight => 'estatura';

  @override
  String get levelAdd => 'Añadir nivel';

  @override
  String get levelsHint =>
      'Parte la categoría por niveles. Cada nivel divide lo que sale del anterior.';

  @override
  String get levelsTree => 'Así queda';

  @override
  String get levelSplitBy => 'Partir por';

  @override
  String get levelSexChip => 'Sexo';

  @override
  String get levelWeightChip => 'Peso';

  @override
  String get levelHeightChip => 'Estatura';

  @override
  String get levelWeightNote =>
      'El peso lo apunta quien hace Inscripción y pesaje.';

  @override
  String get levelHeightNote =>
      'La estatura la apunta quien hace Inscripción y pesaje.';

  @override
  String get levelBracketsWeight => 'Tramos de peso';

  @override
  String get levelBracketsHeight => 'Tramos de estatura';

  @override
  String get levelSameBrackets => 'Los mismos tramos para masculino y femenino';

  @override
  String get levelBracketAdd => 'Añadir tramo';

  @override
  String get levelBracketsNote =>
      'El último tramo siempre es «Más de…». Sin el dato apuntado, el participante queda pendiente y no entra en grupos.';

  @override
  String get levelRemove => 'Quitar este nivel';

  @override
  String get levelInvalid => 'Escribe solo números del 1 al 300.';

  @override
  String get levelSexBoth => 'Masculino · Femenino';

  @override
  String levelClassUpTo(int limit, String unit) {
    return 'Hasta $limit $unit';
  }

  @override
  String levelClassBetween(int over, int upTo, String unit) {
    return 'De $over a $upTo $unit';
  }

  @override
  String levelClassOver(int over, String unit) {
    return 'Más de $over $unit';
  }

  @override
  String levelTreeTop(String name, String count) {
    return '$name · $count';
  }

  @override
  String get categoryAgesTitle => 'Edades';

  @override
  String get categoryWho => 'Quién compite';

  @override
  String get categoryHow => 'Cómo compite';

  @override
  String get categoryDivisionsTitle => 'Divisiones';

  @override
  String get categoryDivisionsHint =>
      'Dentro de estas edades, de fuera adentro: sexo, peso y estatura.';

  @override
  String get categorySexLevel => 'Sexo';

  @override
  String get categorySexAll => 'Todos';

  @override
  String get categorySplit => 'Dividir en varias categorías';

  @override
  String get categorySplitHint =>
      'Crea una categoría por cada combinación: sexo › peso › estatura.';

  @override
  String get categorySplitSex => 'Separar mujeres y hombres';

  @override
  String get categorySplitWeight => 'Límites de peso (kg)';

  @override
  String get categorySplitHeight => 'Límites de estatura (cm)';

  @override
  String get categorySplitLimitsHint =>
      'Separados por comas: 30, 40 crea -30, -40 y +40.';

  @override
  String categorySplitCount(int count) {
    return 'Se crearán $count categorías';
  }

  @override
  String categorySplitNames(String first) {
    return 'Se llamarán «$first»…';
  }

  @override
  String get categoryDivisionWeightClass => 'Peso';

  @override
  String get categoryDivisionHeightClass => 'Estatura';

  @override
  String get categoryFormatTitle => 'Formato';

  @override
  String get categoryFormatGroupsTitle => 'Grupos';

  @override
  String get categoryFormatElimination => 'Eliminatoria';

  @override
  String get categoryFormatEliminationSoon => 'Próximamente';

  @override
  String get categoryTestsTitle => 'Pruebas';

  @override
  String get categoryTestsNone =>
      'Compite con las reglas del evento. Las pruebas se eligen en Ajustes › Pruebas.';

  @override
  String categoryTestsPlays(String names) {
    return 'Juega: $names. Se cambian en Ajustes › Pruebas.';
  }

  @override
  String get categoryMatsTitle => 'Tapices';

  @override
  String categoryEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscritos',
      one: '1 inscrito',
      zero: 'Sin inscritos',
    );
    return '$_temp0';
  }

  @override
  String get categoryFewEnrolled =>
      'Pocos para un grupo: junta esta división con otra o crea los grupos a mano.';

  @override
  String categoryBandTitle(int min, int max) {
    return '$min-$max años';
  }

  @override
  String get entriesUnpaid => 'Sin pagar';

  @override
  String get prizesOrder => 'Orden en Podios';

  @override
  String get prizesOrderHint =>
      'Cómo ve la lista quien entrega las medallas. No lo cambia el ayudante.';

  @override
  String get prizesOrderLatest => 'Lo último primero';

  @override
  String get prizesOrderCategory => 'Por categoría';

  @override
  String get testsTitleOne => 'Config. Deporte';

  @override
  String get settingsAboutTestsOne =>
      'El deporte del evento y todo lo suyo. Los cambios valen para los combates que empiecen desde ahora.';

  @override
  String settingsSectionTestsHintOne(String name) {
    return '$name y empates';
  }

  @override
  String get categoryPageAbout => 'Edades, divisiones y cómo compite.';

  @override
  String categoryAge(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String categoryAges(int min, int max) {
    return '$min-$max años';
  }

  @override
  String categoryAgeLess(String end) {
    return 'Un año menos: $end';
  }

  @override
  String categoryAgeMore(String end) {
    return 'Un año más: $end';
  }

  @override
  String categoryBornBetween(int min, int max, String from, String to) {
    return 'Entran quienes tienen de $min a $max años el día del evento: nacidos del $from al $to.';
  }

  @override
  String get categoryTiesTitle => 'Empates';

  @override
  String get categoryTiesEvent => 'Los del evento';

  @override
  String get categoryTiesOwn => 'Propios';

  @override
  String get categoryTiesOwnHint => 'Solo para esta categoría.';

  @override
  String get categoryPrizesOwnHint => 'Solo para esta categoría.';

  @override
  String get categoryOneLeg => 'solo ida';

  @override
  String categoryOwnSummary(String value) {
    return 'Propio: $value';
  }

  @override
  String categoryEventSummary(String value) {
    return 'Como el evento: $value';
  }

  @override
  String categoryTestsAbout(String name) {
    return 'Qué pruebas juega $name.';
  }

  @override
  String categoryFormatAbout(String name) {
    return 'Cómo se enfrentan los participantes de $name.';
  }

  @override
  String categoryMatsAbout(String name) {
    return 'Dónde se juega lo de $name.';
  }

  @override
  String categoryPrizesAbout(String name) {
    return 'Qué medallas se dan en $name.';
  }

  @override
  String categoryTiesAbout(String name) {
    return 'Cómo se deshace un empate en la clasificación de $name.';
  }

  @override
  String get categoryTestsOrder => 'En el orden en que se juegan';

  @override
  String categoryTestUp(String test) {
    return 'Subir $test';
  }

  @override
  String categoryTestDown(String test) {
    return 'Bajar $test';
  }

  @override
  String get categoryFormatOwn => 'Propio de esta categoría';

  @override
  String get categoryFormatOwnHint => 'Grupos o eliminatoria, y de cuántos.';

  @override
  String get categoryFormatOwnTitle => 'Formato propio';

  @override
  String get categoryFormatGroupsHint =>
      'Todos contra todos dentro de cada grupo.';

  @override
  String categoryMatchesBySize(int three, int four, int five) {
    return 'Grupo de 3: $three enfrentamientos · de 4: $four · de 5: $five.';
  }

  @override
  String get categoryAsEvent => 'Como el evento';

  @override
  String categoryRowAges(int min, int max) {
    return 'De $min a $max años';
  }

  @override
  String categoryRowTests(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pruebas',
      one: '1 prueba',
      zero: 'sin pruebas',
    );
    return '$_temp0';
  }

  @override
  String get categoryRowGroups => 'grupos';

  @override
  String get categoryTestAsIs => 'Como la prueba';

  @override
  String get categoryTestOwn => 'Con variante';

  @override
  String get eventModeTitle => 'Cómo es el evento';

  @override
  String get eventFormatAbout =>
      'Cómo se enfrentan los participantes. Cada categoría puede tener el suyo.';

  @override
  String get rulebookPerTestLater =>
      'Cuando añadas una prueba, aparecerá aquí para subir su reglamento.';

  @override
  String documentSeenBy(String who) {
    return 'Lo ven: $who';
  }

  @override
  String get documentEditShort => 'Editar';

  @override
  String get testLadderDisqualification => 'Descalificación';

  @override
  String testLadderLess(int n) {
    return '$n.ª advertencia: un punto menos';
  }

  @override
  String testLadderMore(int n) {
    return '$n.ª advertencia: un punto más';
  }

  @override
  String get testReasonsEvent => 'Los del deporte';

  @override
  String get testIndividualHint => 'Cada participante por su cuenta.';

  @override
  String get testTeamsHint => 'Equipos con un número fijo de personas.';

  @override
  String get testTeamsOnly => 'Solo con «Por equipos».';

  @override
  String get testPageAbout =>
      'Todo lo de esta prueba en una sola página. Los cambios valen para los combates que empiecen desde ahora: los ya empezados siguen con sus reglas.';

  @override
  String get testPlaysElsewhere =>
      'Qué categorías la juegan se elige en cada categoría (Categorías › Cómo compite › Pruebas).';

  @override
  String get testWarningsAbout =>
      'Qué pasa con cada advertencia que recibe un participante en esta prueba.';

  @override
  String get testTiebreakAdd => 'Añadir desempate';

  @override
  String get matsRowEmpty => 'Sin grupos';

  @override
  String get matsRowDisabled => 'Sin grupos nuevos mientras esté fuera de uso';

  @override
  String matsRowGroups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grupos',
      one: '1 grupo',
    );
    return '$_temp0';
  }

  @override
  String get matsRowLive => 'en juego';

  @override
  String get matsRowOff => 'Fuera de uso';

  @override
  String get matsRowByQr => 'Nueva persona por QR…';

  @override
  String get matsRowsNote =>
      'Un tapiz fuera de uso no recibe grupos nuevos ni enfrentamientos repartidos. «Mover grupos de tapiz» sigue en Directo.';

  @override
  String get documentNew => 'Nuevo documento';

  @override
  String get documentsTrail => 'Reglamento y documentos';

  @override
  String get documentPageAbout =>
      'Un archivo con su nombre, para qué sirve y quién puede verlo.';

  @override
  String get documentFileCard => 'Archivo';

  @override
  String get documentFileHint => 'PDF de hasta 10 MB';

  @override
  String get documentChangeFile => 'Cambiar archivo';

  @override
  String get documentNameCard => 'Nombre y para qué sirve';

  @override
  String get documentNameHint =>
      'El que verá el personal en su lista de documentos.';

  @override
  String get documentDescriptionHint => 'Opcional. Una frase basta.';

  @override
  String get documentWhoHint =>
      'El club lo ve siempre. Marca el resto del personal que lo necesita.';

  @override
  String get prizesOrderLatestHint => 'El grupo que acaba sube arriba.';

  @override
  String get prizesOrderCategoryHint => 'En el orden de las categorías.';

  @override
  String get prizesPerCategory => 'Por categoría';

  @override
  String get prizesPerCategoryHint =>
      'Todas siguen al evento salvo las que cambies.';

  @override
  String get prizesCategoryOwn => 'Propios';

  @override
  String get prizesCategoryAsEvent => 'Como el evento';

  @override
  String get staffNewAbout =>
      'Por email si tiene cuenta; por QR si ayuda sin cuenta.';

  @override
  String get staffQrAbout => 'Enséñale este código: entra sin registrarse.';

  @override
  String get staffPersonAbout => 'Su papel y lo que puede hacer.';

  @override
  String get clubAbout => 'Sus inscritos y su listado.';

  @override
  String get tieCriteriaTitle => 'Criterios, en orden';

  @override
  String criterionDown(String name) {
    return 'Bajar «$name»';
  }

  @override
  String get rulebookGeneralAbout => 'Las normas comunes a todo el evento.';

  @override
  String get clubsEntrantWaiting => 'en cola';

  @override
  String clubsEntrantPlaying(int position) {
    return 'va $position.º';
  }

  @override
  String clubsEntrantFinished(int position) {
    return 'acabó $position.º';
  }

  @override
  String get clubsEntrantDisqualified => 'Descalificado en un enfrentamiento';

  @override
  String categoryRowMats(int count, String mats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tapices $mats',
      one: 'Tapiz $mats',
    );
    return '$_temp0';
  }

  @override
  String get testReasonsAlsoGeneral => 'Ver también las generales';

  @override
  String get reportTitle => 'Avisar de un problema';

  @override
  String get reportWhat => '¿Qué ha pasado?';

  @override
  String get reportEvent => '¿En qué evento?';

  @override
  String get reportEventRequired => 'Elige el evento.';

  @override
  String get reportNoEvents =>
      'No tienes ningún evento. Elige «Algo no funciona».';

  @override
  String get reportReason => 'En pocas palabras';

  @override
  String get reportReasonRequired => 'Escribe en pocas palabras qué ha pasado.';

  @override
  String get reportDescription => 'Cuéntalo con detalle';

  @override
  String get reportDescriptionHint =>
      'Qué hacías, en qué pantalla y qué esperabas. No escribas datos de otras personas si no hacen falta.';

  @override
  String get reportDescriptionRequired => 'Cuenta qué hacías y qué ha pasado.';

  @override
  String get reportSend => 'Enviar aviso';

  @override
  String get reportSent => 'Aviso enviado.';

  @override
  String get reportSentHint => 'Puedes ver cómo va en «Tus avisos».';

  @override
  String get reportNotSent => 'No se ha enviado.';

  @override
  String get reportOffline =>
      'No hay conexión. Lo que has escrito sigue aquí: vuelve a intentarlo.';

  @override
  String get reportsMine => 'Tus avisos';

  @override
  String get reportsMineEmpty =>
      'Aquí verás en qué punto está cada aviso que envíes.';

  @override
  String get reportToday => 'Hoy';

  @override
  String get eventBlockedTag => 'Bloqueado';

  @override
  String get eventBlockedTitle => 'Evento bloqueado.';

  @override
  String get eventBlockedBand =>
      'Brackety lo está revisando: puedes consultarlo, pero no cambiar nada.';

  @override
  String get homeBlockedNote =>
      'Brackety lo está revisando. Puedes consultarlo, pero no cambiar nada.';

  @override
  String get homeSeeEvent => 'Ver el evento';

  @override
  String eventBlockedPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones esperan',
      one: '1 acción espera',
    );
    return '$_temp0 en este dispositivo.';
  }

  @override
  String get eventBlockedPendingHint =>
      'Lo apuntado sin conexión se enviará cuando se desbloquee. No cierres sesión.';
}
