// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class StringsEs extends Strings {
  StringsEs([String locale = 'es']) : super(locale);

  @override
  String get welcomeTitle => '¿Qué te alegra\nel día?';

  @override
  String get welcomeJournal => 'Ánimo y notas';

  @override
  String get welcomeJournalDetail => 'Valora trabajo, ejercicio y relaciones.';

  @override
  String get welcomePlans => 'Planes recurrentes';

  @override
  String get welcomePlansDetail => 'Tareas, recordatorios y alarmas.';

  @override
  String get welcomeStats => 'Estadísticas y calendario';

  @override
  String get welcomeStatsDetail => 'Descubre qué días te sentiste mejor.';

  @override
  String get localPhone => 'Tu diario se queda en tu teléfono';

  @override
  String get localMac => 'Tu diario se queda en tu Mac';

  @override
  String get localDetail => 'Gratis y sin registro.';

  @override
  String get sync => 'Sincronización entre dispositivos';

  @override
  String get syncDetail => 'Próximamente · 5 USD al mes';

  @override
  String get syncPrivacy =>
      'El servidor guarda los cambios cifrados hasta su entrega, como máximo 30 días.';

  @override
  String get syncOnlineOnly =>
      'Ambos dispositivos deben estar en línea al mismo tiempo. Los cambios se quedarán en el dispositivo donde los hiciste hasta que el otro confirme su recepción.';

  @override
  String get syncConsentRequired =>
      'Necesitamos tu consentimiento de nuevo para la entrega diferida.';

  @override
  String get syncQueueConsent => 'Activar entrega diferida';

  @override
  String get syncQueueTerms =>
      'Al abrir Denoti, recibes los cambios automáticamente aunque el otro dispositivo esté sin conexión. La sincronización usa cifrado de extremo a extremo. Si la desactivas, se detienen las transferencias. El servidor elimina los cambios ya recibidos cuando el dispositivo de destino confirma que los guardó o, como máximo, a los 30 días.';

  @override
  String get authTitle => 'Cuenta';

  @override
  String get authLocal => 'Modo local';

  @override
  String get authLocalInfo =>
      'Al iniciar sesión, Denoti sincroniza automáticamente el historial, los cambios y las eliminaciones entre los dispositivos de la misma cuenta para las categorías seleccionadas en ambos. Si activas las categorías correspondientes, también se sincronizan los valores diarios del contador y los vínculos de las tareas con «Relaciones».';

  @override
  String get authUnavailable =>
      'El inicio de sesión aún no está configurado en esta versión.';

  @override
  String get authSignIn => 'Iniciar sesión sin contraseña de Denoti';

  @override
  String get authEnter => 'Iniciar sesión en Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Iniciar sesión con $provider';
  }

  @override
  String get authConnected => 'Sesión iniciada';

  @override
  String get authMethods => 'Métodos de inicio de sesión';

  @override
  String get authCode => 'Código de un solo uso';

  @override
  String get authCodeHint =>
      'Copia el código de 12 caracteres de la página de Denoti en el navegador y pégalo aquí en menos de 2 minutos.';

  @override
  String get authCodeInvalid =>
      'El código no es válido o ha caducado. Vuelve a iniciar sesión.';

  @override
  String get authLink => 'Añadir un método de inicio de sesión';

  @override
  String get authConfirmLink =>
      '¿Quieres añadir este método de inicio de sesión al perfil actual? Usa solo tu propia cuenta.';

  @override
  String get authConflict =>
      'Este método de inicio de sesión ya está vinculado a otro perfil o ya se ha añadido.';

  @override
  String get authError => 'No se pudo iniciar sesión. Vuelve a intentarlo.';

  @override
  String get authSignOut => 'Cerrar sesión';

  @override
  String get authSessionEnded =>
      'Tu sesión ha finalizado. Vuelve a iniciar sesión.';

  @override
  String get authSignOutError =>
      'No se pudo cerrar la sesión en el servidor. Comprueba tu conexión y vuelve a intentarlo.';

  @override
  String get trustTitle => 'Dispositivos de confianza';

  @override
  String get trustStart => 'Volver a conectar';

  @override
  String get trustHere => 'Este dispositivo';

  @override
  String get trustReady => 'De confianza';

  @override
  String get trustRefresh => 'Actualizar lista';

  @override
  String get trustRevoke => 'Revocar acceso';

  @override
  String get trustRevokeHint =>
      'Se cerrará la sesión en ese dispositivo. Sus entradas locales se conservarán. Para volver a conectarlo, inicia sesión de nuevo en él.';

  @override
  String get trustReset => 'Cambiar la clave del dispositivo';

  @override
  String get trustResetHint =>
      'Se eliminará la clave actual y se cerrará la sesión. Vuelve a iniciar sesión para crear una clave nueva.';

  @override
  String get trustDelete => 'Eliminar perfil';

  @override
  String get trustDeleteHint =>
      'Tu perfil, tus métodos de inicio de sesión y tus sesiones en todos los dispositivos se eliminarán de forma permanente. Conservarás tus entradas locales.';

  @override
  String get trustError =>
      'No se pudo confirmar el acceso. Actualiza la lista e inténtalo de nuevo.';

  @override
  String get trustUnlock => 'Permitir acceso al llavero';

  @override
  String get trustUnlockHint =>
      'Para recuperar la sesión, permite que Denoti la lea en el llavero de macOS. Escribe tu contraseña solo en la ventana del sistema.';

  @override
  String get syncAwaitingPair =>
      'Inicia sesión con la misma cuenta en otro dispositivo. La sincronización comenzará automáticamente.';

  @override
  String get syncUpdateDevice =>
      'Actualiza y abre Denoti en el otro dispositivo.';

  @override
  String get trustVaultError =>
      'El almacenamiento seguro no está disponible. Desbloquea tu dispositivo e inténtalo de nuevo.';

  @override
  String get trustSignOutHint =>
      'Al cerrar sesión se eliminará la clave de este dispositivo. Conservarás tus entradas locales.';

  @override
  String get syncConflicts => 'Cambios en conflicto';

  @override
  String get syncConflictHint =>
      'Elige la versión que quieres conservar. Los demás campos no cambiarán.';

  @override
  String get syncNoConflicts => 'Todos los conflictos se han resuelto.';

  @override
  String get syncQueue => 'Pendientes de entrega';

  @override
  String get syncToSend => 'Pendientes de envío';

  @override
  String get syncOnServer => 'En el servidor';

  @override
  String get syncNeedsChoice => 'Requieren una decisión';

  @override
  String get syncCompare => 'Comparar versiones';

  @override
  String get syncDecideLater => 'Decidir más tarde';

  @override
  String get syncOtherDevice => 'Otro dispositivo';

  @override
  String get syncMergeManually => 'Combinar manualmente';

  @override
  String get syncKeepBoth => 'Conservar ambas';

  @override
  String get syncPreview => 'Vista previa';

  @override
  String get syncOriginal => 'Original';

  @override
  String get syncCopy => 'Copia';

  @override
  String get syncLinks => 'Vínculos';

  @override
  String get syncNoLinks => 'Sin vínculos';

  @override
  String get syncChoose => 'Conservar esta versión';

  @override
  String get syncRemoved => 'Eliminar entrada';

  @override
  String get syncKeep => 'Conservar entrada';

  @override
  String get syncCleared => 'Vaciar campo';

  @override
  String get syncLocalVersion => 'En este dispositivo';

  @override
  String get syncStale =>
      'La entrada ha cambiado. Vuelve a revisar las versiones.';

  @override
  String get syncAreaName => 'Nombre del área';

  @override
  String get syncAreaIcon => 'Icono del área';

  @override
  String get syncAreaQuestion => 'Pregunta del área';

  @override
  String get syncCounterValue => 'Valor diario del contador';

  @override
  String get syncRelationshipLink => 'Vínculo de la tarea con «Relaciones»';

  @override
  String get syncEntry => 'Entrada';

  @override
  String get syncQueueHint =>
      'Los cambios quedan en la cola de este dispositivo hasta que cada destinatario confirma que los guardó. Con la entrega diferida, el servidor conserva los cambios cifrados hasta 30 días.';

  @override
  String get syncStart => 'Activar sincronización';

  @override
  String get syncScope =>
      'Los dispositivos verificados sincronizarán el historial guardado, las entradas nuevas, los cambios y las eliminaciones solo en las categorías activadas en ambos. Esto puede incluir los ajustes y valores diarios del contador y los vínculos de las tareas con «Relaciones».';

  @override
  String get syncCategories => 'Categorías de sincronización';

  @override
  String get syncCategoriesHint =>
      'Tu selección se aplica a este dispositivo. Solo se sincronizan el historial guardado, las entradas nuevas, los cambios y las eliminaciones de las categorías activadas en ambos dispositivos. Al desactivar una categoría, también se desactivan las que dependen de ella. Los datos locales se conservan. Los archivos adjuntos se activan por separado.';

  @override
  String syncRequires(String categories) {
    return 'Activa primero $categories';
  }

  @override
  String get syncCatDay => 'Ánimo y texto del día';

  @override
  String get syncCatAreas => 'Áreas, campos y orden';

  @override
  String get syncCatEntries => 'Entradas y valoraciones de las áreas';

  @override
  String get syncCatPlans => 'Tareas, repeticiones y subtareas';

  @override
  String get syncCatNotes => 'Notas y vínculos';

  @override
  String get syncCatTimers => 'Temporizadores';

  @override
  String get syncCatGoals => 'Objetivos y recompensas';

  @override
  String get syncCatReminders => 'Recordatorios y avisos';

  @override
  String get syncCatAlarms => 'Alarmas';

  @override
  String get syncCatCounter => 'Contador y valores diarios';

  @override
  String get syncCatRelationships => 'Vínculos de tareas con «Relaciones»';

  @override
  String get syncCatRules => 'Reglas de límites de tiempo de las apps';

  @override
  String get syncCatPreferences => 'Idioma, tema y tarjetas de estadísticas';

  @override
  String get syncAttachments => 'Notas de voz y dibujos';

  @override
  String get syncAttachmentsHint =>
      'Actívalo por separado en ambos dispositivos compatibles.';

  @override
  String get syncAttachmentsConsent =>
      'Los dispositivos verificados sincronizarán las notas de voz y los dibujos de todos los días guardados, incluidos los anteriores, así como los cambios y las eliminaciones. Los borradores y archivos de más de 5 MiB se quedan aquí. Al desactivar esta opción se conservan las copias guardadas.';

  @override
  String get syncAttachmentsLarge => 'Archivos locales de más de 5 MiB';

  @override
  String get syncAttachmentKeep => 'Conservar adjunto';

  @override
  String get syncExcluded =>
      'Las notas y demás registros de «Relaciones», los datos del ciclo, los borradores, los datos de salud y los ajustes de seguridad se quedan en este dispositivo. Las notas de voz y los dibujos requieren un permiso aparte.';

  @override
  String get syncWaiting => 'Esperando para sincronizar';

  @override
  String get syncSending => 'Enviando cambios…';

  @override
  String get syncOnline => 'Conectado';

  @override
  String get syncRetrying => 'Se reintentará automáticamente';

  @override
  String get syncLastExchange => 'Última sincronización correcta';

  @override
  String get syncNever => 'Aún no se ha sincronizado';

  @override
  String get syncQueued => 'De ellas, en el servidor';

  @override
  String get syncExpires => 'Próximo vencimiento';

  @override
  String get syncNoPackets => 'Cola vacía';

  @override
  String get syncRecovering => 'Revisando los cambios';

  @override
  String get syncFailed => 'Error de sincronización';

  @override
  String get syncConnectionError =>
      'Comprueba tu conexión a internet y si el servidor está disponible.';

  @override
  String get syncLocalError =>
      'No se pudieron preparar los cambios en este dispositivo.';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncServerMissing =>
      'Esta versión no tiene configurado un servidor de sincronización.';

  @override
  String get syncNeedsPeer => 'Esperando otro dispositivo';

  @override
  String get syncWaitingDelivery => 'Esperando la confirmación de entrega';

  @override
  String get syncReconcileHint =>
      'El plazo de conservación ha vencido. Denoti volverá a enviar los cambios más recientes.';

  @override
  String get supportTitle => 'Soporte';

  @override
  String get supportWrite => 'Escríbenos';

  @override
  String get supportIntro =>
      'El equipo de Denoti recibirá tu mensaje en un chat privado de Telegram.';

  @override
  String get supportTopic => 'Tema';

  @override
  String get supportBug => 'Error';

  @override
  String get supportIdea => 'Idea';

  @override
  String get supportQuestion => 'Pregunta';

  @override
  String get supportMessage => 'Mensaje';

  @override
  String get supportHint => '¿Qué ha pasado o qué podemos mejorar?';

  @override
  String get supportContact => 'Contacto para la respuesta';

  @override
  String get supportContactHint => 'Correo electrónico o @username';

  @override
  String get supportNoContact =>
      'Sin tus datos de contacto no podremos responderte.';

  @override
  String get supportInvalidContact =>
      'Indica un correo válido o un usuario de Telegram con el formato @username.';

  @override
  String get supportDevice => 'Incluir la plataforma y la versión de la app';

  @override
  String get supportPrivacyTitle => 'Qué enviamos';

  @override
  String get supportScreenshotAdd => 'Añadir captura';

  @override
  String get supportScreenshot => 'Captura de pantalla';

  @override
  String get supportScreenshotPreview => 'Ver captura';

  @override
  String get supportScreenshotRemove => 'Quitar captura';

  @override
  String get supportScreenshotError =>
      'No se pudo abrir la imagen. Elige otra.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Con una captura puedes enviar hasta $limit caracteres. Acorta el texto o quita la captura.';
  }

  @override
  String get supportPrivacy =>
      'Solo se adjunta la captura que elijas. Oculta las contraseñas y los códigos de acceso. Las entradas del diario y los registros de errores no se añaden automáticamente.';

  @override
  String get supportSend => 'Enviar';

  @override
  String get supportSending => 'Enviando…';

  @override
  String get supportSent => 'Mensaje entregado';

  @override
  String get supportThanks => '¡Gracias por ayudarnos a mejorar Denoti!';

  @override
  String get supportNew => 'Nuevo mensaje';

  @override
  String get supportOffline => 'Sin conexión';

  @override
  String get supportDraftSaved => 'Borrador guardado en este dispositivo.';

  @override
  String get supportDraftError =>
      'No se pudo guardar el borrador en este dispositivo.';

  @override
  String get supportUnknown => 'Esperando confirmación';

  @override
  String get supportUnknownDetail =>
      'Aún no sabemos si se entregó el mensaje. Comprueba su estado para evitar enviarlo dos veces.';

  @override
  String get supportCheck => 'Comprobar estado';

  @override
  String get supportLimited =>
      'Demasiadas solicitudes. Inténtalo en un minuto.';

  @override
  String get supportDailyLimit =>
      'Desde esta red se pueden enviar hasta 5 solicitudes en 24 horas. Inténtalo más tarde.';

  @override
  String get supportUnavailable => 'No se pudo enviar. Inténtalo más tarde.';

  @override
  String get supportInvalid => 'Revisa el mensaje y tus datos de contacto.';

  @override
  String get supportRetry => 'Reintentar envío';

  @override
  String get supportNumber => 'Número de solicitud';

  @override
  String get supportReply => 'Te responderemos por el medio que indicaste.';

  @override
  String get supportTeam => 'Equipo de Denoti';

  @override
  String get supportExplain =>
      'Describe el problema o comparte una idea. No necesitas una suscripción.';

  @override
  String get supportRequired => 'Obligatorio';

  @override
  String get supportSyncTitle => 'Si no ves los cambios';

  @override
  String get supportSyncOnline =>
      'Conecta ambos dispositivos a internet y abre Denoti en los dos.';

  @override
  String get supportSyncAccount =>
      'Comprueba que ambos usan el mismo perfil de Denoti.';

  @override
  String get supportSyncTrust =>
      'Comprueba que los dos dispositivos sean de confianza y que esté activa la sincronización de los datos que necesitas.';

  @override
  String get supportMine => 'Mi solicitud';

  @override
  String get supportNotProvided => 'Sin especificar';

  @override
  String get supportCheckInfo => 'Consultar el estado no crea otra solicitud.';

  @override
  String get supportChecking => 'Comprobando…';

  @override
  String get analyticsTitle => 'Análisis técnico';

  @override
  String get analyticsLocal =>
      'Denoti calcula las estadísticas del diario en este dispositivo.';

  @override
  String get analyticsReport =>
      'Con tu permiso, el servidor de sincronización de Denoti solo recibe la versión de la aplicación, la plataforma y la categoría del resultado de la sincronización. Los informes no contienen entradas ni identificadores.';

  @override
  String get analyticsRetention =>
      'El servidor solo mantiene contadores globales en memoria y los reinicia a diario a las 00:00 UTC.';

  @override
  String get analyticsToggle => 'Enviar informes técnicos';

  @override
  String get analyticsChoice =>
      'Puedes desactivar los informes aquí en cualquier momento. La sincronización seguirá funcionando.';

  @override
  String get analyticsUnavailable =>
      'Esta versión no tiene un servidor de sincronización configurado. No se envían informes.';

  @override
  String get planColor => 'Color de la tarea';

  @override
  String get colorAuto => 'Automático';

  @override
  String get colorAccent => 'Color de acento';

  @override
  String get colorLavender => 'Lavanda';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorMint => 'Menta';

  @override
  String get colorGold => 'Dorado';

  @override
  String get colorPink => 'Rosa';

  @override
  String get backupTitle => 'Copia de seguridad cifrada';

  @override
  String get backupAutomatic => 'Copias automáticas';

  @override
  String get backupAutomaticHint =>
      'Denoti guarda una copia aparte en este dispositivo 5 minutos después del último cambio.';

  @override
  String get backupAutomaticUnlock =>
      'Crea o verifica una copia manual para que Denoti guarde la clave en el llavero de este dispositivo.';

  @override
  String get backupAutomaticActive =>
      'Las copias se reanudan automáticamente al desbloquear o reiniciar la app.';

  @override
  String get backupAutomaticKeyError =>
      'No se puede acceder a la clave de la copia en el llavero. Vuelve a verificar la copia manual.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Las copias automáticas están desactivadas. Desbloquea el llavero para eliminar la clave guardada.';

  @override
  String get backupAutomaticKeyPending => 'Comprobando el llavero…';

  @override
  String get backupAutomaticFailed =>
      'No se pudo actualizar la copia automática.';

  @override
  String get backupAutomaticExport => 'Guardar copia automática…';

  @override
  String get backupAutomaticLatest => 'Última copia en este dispositivo';

  @override
  String get backupFolderLatest => 'Último guardado en la carpeta';

  @override
  String get backupTimeUnknown => 'Aún no hay datos';

  @override
  String get backupFolder => 'Carpeta de copia adicional';

  @override
  String get backupFolderHint =>
      'Denoti conserva las últimas 7 copias de seguridad cifradas de este dispositivo en la carpeta que elijas, ya sea local o de iCloud Drive.';

  @override
  String get backupFolderChoose => 'Elegir carpeta…';

  @override
  String get backupFolderChange => 'Cambiar carpeta…';

  @override
  String get backupFolderRemove => 'Dejar de usar esta carpeta';

  @override
  String get backupFolderError =>
      'No se puede usar esta carpeta. Revisa los permisos o elige otra.';

  @override
  String get backupFolderWriteError =>
      'La copia local está a salvo. No se pudo guardar la copia adicional.';

  @override
  String get backupFolderLocal => 'Solo en este dispositivo';

  @override
  String get backupAutomaticReadError => 'No se pudo cargar esta preferencia.';

  @override
  String get backupAutomaticError =>
      'No se pudo guardar tu preferencia. Vuelve a intentarlo.';

  @override
  String get backupIntro =>
      'La copia de seguridad incluye las entradas del diario, las notas de voz y los dibujos. Puedes crearla y verificarla sin iniciar sesión.';

  @override
  String get backupPasswordHint =>
      'Usa una contraseña distinta de al menos 12 caracteres. Guárdala en un lugar seguro. Denoti no podrá recuperarla.';

  @override
  String get backupCreate => 'Crear y verificar';

  @override
  String get backupReplace => 'Reemplazar copia';

  @override
  String get backupReplacePrompt =>
      '¿Reemplazar la copia anterior cuando se haya verificado la nueva?';

  @override
  String get backupVerify => 'Probar la restauración';

  @override
  String get backupSuccess =>
      'Restauración verificada. Tus entradas no se han modificado.';

  @override
  String get backupCreateError =>
      'No se pudo crear y verificar la copia. Comprueba el espacio disponible y vuelve a intentarlo.';

  @override
  String get backupVerifyError =>
      'Revisa la contraseña. Puede que la copia esté dañada o no esté disponible.';

  @override
  String get backupReadError =>
      'No se pudo comprobar si hay una copia de seguridad.';

  @override
  String get backupTooLarge =>
      'Tu diario es demasiado grande para hacer una copia en este dispositivo.';

  @override
  String get backupExport => 'Guardar archivo…';

  @override
  String get backupExportHint =>
      'El archivo contendrá los datos tal como estaban al crear la copia. Para abrirlo necesitarás la contraseña de esa copia.';

  @override
  String get backupExportSuccess => 'Se guardó el archivo cifrado.';

  @override
  String get backupExportError =>
      'No se pudo guardar el archivo. Comprueba el espacio disponible o elige otra carpeta.';

  @override
  String get backupExportStale =>
      'La copia local cambió o no está disponible. Actualiza los datos y vuelve a intentarlo.';

  @override
  String get backupImport => 'Restaurar desde un archivo…';

  @override
  String get backupImportHint =>
      'Introduce la contraseña de la copia seleccionada para verificarla sin modificar tu diario.';

  @override
  String get backupImportCheck => 'Verificar archivo';

  @override
  String get backupImportPreview => 'Vista previa';

  @override
  String get backupImportDate => 'Fecha de modificación del archivo';

  @override
  String get backupImportAttachments => 'Archivos adjuntos';

  @override
  String get backupImportWarning =>
      'Al restaurar, los datos de la copia reemplazarán tu diario actual. Se perderán todos los cambios que no figuren en la copia.';

  @override
  String get backupImportReadError =>
      'No se pudo abrir el archivo. Elige una copia en formato .denoti a la que tengas acceso.';

  @override
  String get backupImportIncompatible =>
      'Esta versión de Denoti no admite el formato o la estructura de datos de esta copia.';

  @override
  String get backupImportTooLarge =>
      'El archivo supera el tamaño máximo permitido para una copia de seguridad.';

  @override
  String get backupRestore => 'Restaurar diario…';

  @override
  String get backupRestoreConfirm => 'Reemplazar diario';

  @override
  String get backupRestoreHint =>
      'Vuelve a introducir la contraseña de esta copia para confirmar el reemplazo. La sincronización se desactivará en este dispositivo. Si algo falla, se conservarán tus datos actuales.';

  @override
  String get backupRestoreProgress => 'Restaurando el diario…';

  @override
  String get backupRestoreSuccess =>
      'Diario restaurado. La sincronización está desactivada en este dispositivo.';

  @override
  String get backupRestoreError =>
      'No se pudo restaurar el diario. Tus datos actuales se han conservado.';

  @override
  String get backupRestorePasswordError =>
      'La contraseña de la copia es incorrecta. Inténtalo de nuevo.';

  @override
  String get backupRestoreWarning =>
      'Los cambios sin enviar se eliminarán de la cola. Las entradas restauradas se quedarán en este dispositivo hasta que vuelvas a activar la sincronización.';

  @override
  String get backupRestoreAlarms =>
      'Las alarmas restauradas se pondrán en pausa.';

  @override
  String get start => 'Empezar';

  @override
  String get storage => 'Almacenamiento de datos';

  @override
  String get close => 'Cerrar';

  @override
  String get macFree => 'En tu Mac · Gratis';

  @override
  String get phoneFree => 'En tu teléfono · Gratis';

  @override
  String get offline =>
      'Puedes escribir sin conexión. Tus entradas se guardan en este dispositivo.';

  @override
  String get comingPrice => 'Próximamente · 5 USD al mes';

  @override
  String get planDetails =>
      'Solo necesitarás una suscripción para sincronizar el diario entre dispositivos.';

  @override
  String get goJournal => 'Abrir el diario';

  @override
  String get day => 'Día';

  @override
  String get calendar => 'Calendario';

  @override
  String get plans => 'Planes';

  @override
  String get tasks => 'Tareas';

  @override
  String get reminders => 'Recordatorios';

  @override
  String get alarms => 'Alarmas';

  @override
  String get alarm => 'Alarma';

  @override
  String get alarmAdd => 'Añadir alarma';

  @override
  String get alarmNew => 'Nueva alarma';

  @override
  String get alarmEdit => 'Editar alarma';

  @override
  String get alarmDelete => 'Eliminar alarma';

  @override
  String get alarmRemoveHint =>
      'Se eliminará esta alarma y se cancelará cualquier aviso pospuesto.';

  @override
  String get alarmName => 'Nombre de la alarma';

  @override
  String get alarmWake => 'Despertar';

  @override
  String get alarmNext => 'Próxima alarma';

  @override
  String get alarmEmpty => 'Aún no hay alarmas';

  @override
  String get alarmNoNext => 'No hay alarmas programadas';

  @override
  String get alarmSnooze => 'Posponer 10 min';

  @override
  String get alarmStop => 'Detener';

  @override
  String get alarmSnoozed => 'Pospuesta';

  @override
  String get alarmRinging => 'Ya es hora';

  @override
  String get alarmTest => 'Probar sonido';

  @override
  String get alarmPermission => 'Permitir alarmas';

  @override
  String get alarmDenied =>
      'Las alarmas están desactivadas en los ajustes del sistema. Se ha guardado tu programación.';

  @override
  String get alarmFallback =>
      'En este dispositivo solo están disponibles los recordatorios normales. El sonido depende de los ajustes de notificaciones y de los modos de concentración.';

  @override
  String get alarmLimit =>
      'No se han podido programar algunas alarmas. Desactiva las que no uses o acorta la programación.';

  @override
  String get alarmPast => 'Elige una hora futura o cambia la repetición.';

  @override
  String get alarmDevice => 'Dispositivo de la alarma';

  @override
  String get alarmDeviceHint =>
      'Abre Denoti en el dispositivo elegido para recibir el horario y permitir las alarmas.';

  @override
  String get alarmSignal => 'Hora de la alarma';

  @override
  String get alarmEnabled => 'Activada';

  @override
  String get alarmDisabled => 'Desactivada';

  @override
  String get alarmUnavailable =>
      'No se ha podido programar la alarma. Revisa los permisos e inténtalo de nuevo.';

  @override
  String get alarmHorizon =>
      'En los horarios complejos, Denoti programa las próximas alarmas con antelación. Abre la app con frecuencia para programar las siguientes.';

  @override
  String get alarmUsage =>
      'Denoti usa alarmas para avisarte a la hora que elijas, incluso con la pantalla bloqueada.';

  @override
  String get alarmPreview => 'Vista previa';

  @override
  String get alarmCancelSnooze => 'Cancelar aplazamiento';

  @override
  String get alarmCheck => 'Vista previa de la alarma';

  @override
  String get alarmMacNotice =>
      'El Mac usa notificaciones. El sonido depende de los ajustes de notificaciones y del modo de concentración. El aviso podría no sonar si el Mac está en reposo.';

  @override
  String get alarmHaptics => 'Vibración';

  @override
  String get alarmHapticsSystem => 'Controlada por iOS';

  @override
  String get alarmTrial => 'Aviso de prueba';

  @override
  String get alarmTrialAction => 'Programar un aviso de prueba';

  @override
  String get alarmTrialHint =>
      'Guarda para programar un único aviso real. Puede sonar incluso en modo Silencio.';

  @override
  String get alarmTrialFallback =>
      'Guarda para programar una sola notificación de prueba.';

  @override
  String get alarmSoundFallback =>
      'Sonido no disponible. Se usará el sonido del sistema.';

  @override
  String get newReminder => 'Nuevo recordatorio';

  @override
  String get editReminder => 'Editar recordatorio';

  @override
  String get addReminder => 'Añadir recordatorio';

  @override
  String get createReminder => 'Crear recordatorio';

  @override
  String get deleteReminder => 'Eliminar recordatorio';

  @override
  String get deleteReminderHint =>
      'Se eliminarán este recordatorio y todas sus notificaciones futuras.';

  @override
  String get reminderText => 'Texto del recordatorio';

  @override
  String get reminderPlaceholder => 'Por ejemplo, regar las plantas';

  @override
  String get reminderTimes => 'Horas de aviso';

  @override
  String get reminderTimeHint =>
      'Hasta tres veces al día. Cada notificación cuenta por separado.';

  @override
  String get addTime => 'Añadir hora';

  @override
  String get removeTime => 'Eliminar hora';

  @override
  String get duplicateTime => 'Ya has seleccionado esta hora';

  @override
  String get noReminderTimes =>
      'Ya pasaron todas las horas de aviso. Cambia la hora o la fecha.';

  @override
  String get activeReminders => 'Activos';

  @override
  String get taskReminders => 'Recordatorios de tareas';

  @override
  String get noReminders => 'Aún no hay recordatorios';

  @override
  String get noRemindersHint =>
      'Elige los días y las horas en que quieres recibir notificaciones.';

  @override
  String get pauseReminder => 'Pausar';

  @override
  String get resumeReminder => 'Reanudar';

  @override
  String get paused => 'En pausa';

  @override
  String get active => 'Activo';

  @override
  String get ended => 'Finalizado';

  @override
  String get nextAlert => 'Próxima notificación';

  @override
  String get alertSound => 'Sonido';

  @override
  String get alertSounds => 'Sonidos de notificación';

  @override
  String get alerts => 'Notificaciones';

  @override
  String get alertOff => 'Sin notificación';

  @override
  String get alertAtStart => 'Al empezar';

  @override
  String get alertBefore => 'Antes de empezar';

  @override
  String get alertDenied =>
      'Las notificaciones están desactivadas. Permítelas en los ajustes del sistema.';

  @override
  String get alertFailed =>
      'No se pudieron actualizar las notificaciones. Inténtalo de nuevo.';

  @override
  String get enableAlerts => 'Activar notificaciones';

  @override
  String get alertEnabled => 'Notificaciones permitidas';

  @override
  String get alertHorizon =>
      'Denoti programa hasta 60 notificaciones próximas. Abre la app para actualizar la programación.';

  @override
  String get soundSystem => 'Del sistema';

  @override
  String get soundSilent => 'Sin sonido';

  @override
  String get soundInherit => 'Predeterminado';

  @override
  String get soundDew => 'Gota';

  @override
  String get soundOrbit => 'Notas suaves';

  @override
  String get soundChime => 'Campanilla';

  @override
  String get soundTide => 'Marea';

  @override
  String get soundAdd => 'Importar sonido';

  @override
  String get soundBuiltIn => 'Sonidos integrados';

  @override
  String get soundCustom => 'Mis sonidos';

  @override
  String get soundPreview => 'Escuchar';

  @override
  String get soundRemove => 'Eliminar sonido';

  @override
  String get soundRemoveHint =>
      'Se usará el sonido predeterminado en lugar de este sonido.';

  @override
  String get soundInvalid =>
      'No se pudo abrir el sonido. Elige otro archivo de audio.';

  @override
  String get soundLimit => 'Elige un archivo de audio de menos de 30 segundos.';

  @override
  String get soundGroups => 'Tipos de notificación';

  @override
  String get soundAreaHint =>
      'El sonido del área tiene prioridad sobre el del grupo. También puedes elegir un sonido para un recordatorio concreto.';

  @override
  String get soundImportHint =>
      'El audio debe durar menos de 30 segundos. El archivo se guarda en este dispositivo.';

  @override
  String get reminderLabel => 'Recordatorio';

  @override
  String get planAdd => 'Añadir tarea';

  @override
  String get planNew => 'Nueva tarea';

  @override
  String get planCreate => 'Crear tarea';

  @override
  String get planNameHint => 'Por ejemplo, dar un paseo junto al río';

  @override
  String get planEdit => 'Editar tarea';

  @override
  String get planRemove => 'Eliminar tarea';

  @override
  String get planRemoveConfirm => '¿Eliminar tarea?';

  @override
  String get planOnlyThis => 'Solo esta tarea';

  @override
  String get planFollowing => 'Esta y las siguientes';

  @override
  String get planOnce => 'Una vez';

  @override
  String get planDaily => 'Cada día';

  @override
  String get planWeekly => 'Por días';

  @override
  String get planWeekdays => 'De lunes a viernes';

  @override
  String get planRepeat => 'Repetición';

  @override
  String get planChooseDays => 'Elige al menos un día de la semana';

  @override
  String get planNoArea => 'Sin área';

  @override
  String get planDate => 'Fecha';

  @override
  String get planTime => 'Hora';

  @override
  String get planPending => 'Pendientes';

  @override
  String get planCompleted => 'Completadas';

  @override
  String get planEmpty => 'No hay tareas para este día';

  @override
  String get planNext => 'Próxima repetición';

  @override
  String get planPrevWeek => 'Semana anterior';

  @override
  String get planNextWeek => 'Semana siguiente';

  @override
  String get planError =>
      'No se pudieron guardar los cambios. Inténtalo de nuevo.';

  @override
  String get planUndo => 'Marcar como pendiente';

  @override
  String get planCheck => 'Marcar como completada';

  @override
  String get planAllDone => 'Todas las tareas completadas';

  @override
  String get planOnceHint => 'La tarea no se repetirá cuando la completes.';

  @override
  String get planDailyHint => 'La tarea aparecerá todos los días.';

  @override
  String get planScope => '¿Qué quieres cambiar?';

  @override
  String get planSeriesHint => 'Los días anteriores no cambiarán.';

  @override
  String get repeatNone => 'No repetir';

  @override
  String get repeatWeekends => 'Fines de semana';

  @override
  String get repeatWeekly => 'Cada semana';

  @override
  String get repeatMonthly => 'Cada mes';

  @override
  String get repeatYearly => 'Cada año';

  @override
  String get repeatCustom => 'Horario personalizado';

  @override
  String get repeatCustomHint => 'Intervalo, días de la semana o del mes';

  @override
  String get repeatApply => 'Aplicar';

  @override
  String get repeatEnd => 'Finalización';

  @override
  String get repeatNever => 'Nunca';

  @override
  String get repeatUnlimited => 'Sin fecha de fin';

  @override
  String get repeatUntil => 'En una fecha';

  @override
  String get repeatCount => 'Tras un número de repeticiones';

  @override
  String get repeatCountHint => 'Cada repetición cuenta por separado.';

  @override
  String get repeatInclusive => 'Se incluye esta fecha';

  @override
  String get repeatEndTitle => '¿Cuándo terminan las repeticiones?';

  @override
  String get repeatDays => 'Días';

  @override
  String get repeatWeeks => 'Semanas';

  @override
  String get repeatMonths => 'Meses';

  @override
  String get repeatYears => 'Años';

  @override
  String get repeatDayUnit => 'd';

  @override
  String get repeatWeekUnit => 'sem.';

  @override
  String get repeatMonthUnit => 'mes.';

  @override
  String get repeatYearUnit => 'a';

  @override
  String get repeatEvery => 'Repetir cada';

  @override
  String get repeatOnDays => 'Días de la semana';

  @override
  String get repeatByDate => 'Por fecha';

  @override
  String get repeatByWeekday => 'Por día de la semana';

  @override
  String get repeatOrdinal => 'Semana del mes';

  @override
  String get repeatFirst => 'Primer';

  @override
  String get repeatSecond => 'Segundo';

  @override
  String get repeatThird => 'Tercer';

  @override
  String get repeatFourth => 'Cuarto';

  @override
  String get repeatLast => 'Último';

  @override
  String get repeatDayOfMonth => 'Día del mes';

  @override
  String get repeatSchedule => 'Horario';

  @override
  String get repeatNoDates =>
      'Ninguna fecha coincide con este horario. Cambia la repetición o la fecha de fin.';

  @override
  String get repeatMonday => 'La semana empieza el lunes.';

  @override
  String get repeatUpcoming => 'Próximas fechas';

  @override
  String get repeatShortMonth =>
      'Si un mes no tiene el día elegido, la tarea se programa para el último día de ese mes. Se conserva el día original para las próximas repeticiones.';

  @override
  String repeatEveryDays(String value) {
    return 'Cada $value días';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Cada $value semanas';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Cada $value meses';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Cada $value años';
  }

  @override
  String repeatOnDate(String value) {
    return 'Día $value';
  }

  @override
  String repeatUpTo(String value) {
    return 'Hasta el $value inclusive';
  }

  @override
  String repeatAfter(String value) {
    return 'Tras $value rep.';
  }

  @override
  String get stats => 'Estadísticas';

  @override
  String get apps => 'Apps';

  @override
  String get usageDevices => 'Por dispositivo';

  @override
  String get usagePhone => 'Teléfono';

  @override
  String get usageComputer => 'Ordenador';

  @override
  String get usageSum => 'Tiempo total de los dispositivos';

  @override
  String get usageSumHint =>
      'Si usas varios dispositivos a la vez, el tiempo se cuenta por separado. Los límites se aplican a cada dispositivo.';

  @override
  String get usageShare => 'Compartir totales diarios';

  @override
  String get usageShareHint =>
      'Solo se comparten el tiempo diario y el tipo de dispositivo, sin nombres de apps. Al desactivar esta opción, los totales se eliminarán en la próxima sincronización.';

  @override
  String get usageManual => 'Introducir el total diario';

  @override
  String get usageManualSource => 'Introducido manualmente';

  @override
  String get usageAppleHint =>
      'Apple solo muestra el tiempo de uso en el informe del sistema. Para ver el tiempo del iPhone en el ordenador, introduce el total diario a mano.';

  @override
  String get usageWaiting =>
      'Activa el uso compartido de totales diarios en ambos dispositivos.';

  @override
  String get usageNoSource =>
      'Este dispositivo no ha enviado datos de este periodo.';

  @override
  String get usageUpdated => 'Actualizado';

  @override
  String get usageInvalid => 'Introduce una duración de 0 a 24 horas.';

  @override
  String get usageNotConnected =>
      'Para compartir los totales, activa la sincronización de Denoti en ambos dispositivos.';

  @override
  String get usageUpgrade =>
      'El servidor y ambos dispositivos deben admitir el uso compartido de totales.';

  @override
  String get usagePartial => 'Solo se cuentan los días con datos.';

  @override
  String get usageClear => 'Eliminar el total diario';

  @override
  String get usageDeviceLocal => 'Este dispositivo';

  @override
  String get usageAutomatic => 'Automático';

  @override
  String get usageOff => 'El registro de tiempo está desactivado';

  @override
  String get appTimeTitle => 'Tiempo en apps';

  @override
  String get appTimeEmpty => 'Aún no hay datos de este periodo';

  @override
  String get appTimeUnavailable =>
      'El registro automático no está disponible en esta versión.';

  @override
  String get appTimePermission => '¿Permitir el registro del tiempo?';

  @override
  String get appTimeConsent =>
      'Permite que Denoti acceda a Tiempo de uso. Puedes retirar el permiso en los ajustes del sistema.';

  @override
  String get appTimeAndroidConsent =>
      'En los ajustes de Android, permite que Denoti acceda a las estadísticas de uso. Los datos de cada app se quedan en este dispositivo. El total diario solo se comparte con tu permiso.';

  @override
  String get appTimeAndroidSettings => 'Abrir ajustes';

  @override
  String get appTimeAndroidAlerts =>
      'La app seguirá disponible. Las notificaciones de Android pueden llegar con retraso.';

  @override
  String get appTimeAndroidTask =>
      'El informe incluye todo el tiempo que pasas en la app. El temporizador de la tarea funciona por separado.';

  @override
  String get appTimeAllow => 'Permitir acceso';

  @override
  String get appTimeDenied =>
      'El acceso a Tiempo de uso está desactivado. Revisa los ajustes del sistema.';

  @override
  String get appTimeCheck => 'Comprobar acceso';

  @override
  String get appTimeAppleGuide =>
      'En Ajustes, abre Tiempo de uso y activa la actividad de apps y sitios web. El sistema registra el tiempo aunque Denoti esté cerrado.';

  @override
  String get appTimePrivacy => 'Denoti no lee el contenido de tu pantalla.';

  @override
  String get appTimeTracking => 'Registro de tiempo';

  @override
  String get appTimeTrackingHint =>
      'Al activar esta opción, Denoti registra el tiempo que pasas en la app activa mientras Denoti está en ejecución. Los datos de cada app se quedan en este dispositivo. El total diario solo se comparte con tu permiso.';

  @override
  String get appTimeDesktopHint =>
      'Mientras está en ejecución, Denoti registra el tiempo que pasas en la app activa. Los datos de cada app se quedan en este dispositivo. El total diario solo se comparte con tu permiso.';

  @override
  String get appTimeWayland =>
      'Denoti no puede identificar la app activa en esta sesión de Wayland. Puedes usar el temporizador de una tarea o cambiar a una sesión de X11.';

  @override
  String get appTimeIdle =>
      'El registro se pausa tras 5 minutos de inactividad.';

  @override
  String get appTimeWaiting =>
      'Usa otra app durante unos segundos y vuelve aquí.';

  @override
  String get appTimeError =>
      'No se pudo actualizar el registro de tiempo. Inténtalo de nuevo.';

  @override
  String get appTimeManual =>
      'Para registrar el tiempo manualmente, inicia el temporizador de una tarea.';

  @override
  String get appTimeTasks => 'Ir a las tareas';

  @override
  String get appTimeLink => 'Vincular al diario';

  @override
  String get appTimeByArea => 'Por área';

  @override
  String get appTimeUnlinked => 'Sin vincular';

  @override
  String get appTimeAutomatic =>
      'Todo el tiempo de uso de la app se asigna al área seleccionada.';

  @override
  String get appTimeDuringTask =>
      'Solo se cuenta el tiempo de uso de la app mientras esté en marcha el temporizador de la tarea seleccionada o de una de sus subtareas. El temporizador no cambia.';

  @override
  String get appTimeSelectApps => 'Elegir apps';

  @override
  String get appTimeFilterHint =>
      'Elige apps individuales sin incluir categorías ni sitios web. El informe muestra el tiempo total de uso de esas apps por separado del temporizador.';

  @override
  String get appTimeNoTask => 'Sin tarea';

  @override
  String get appTimeLinkError =>
      'No se pudo cambiar el vínculo. Inténtalo de nuevo.';

  @override
  String get appTimeAllApps => 'Todas las apps';

  @override
  String get appRules => 'Reglas compartidas';

  @override
  String get appRuleName => 'Nombre de la regla';

  @override
  String get appRuleCreate => 'Crear regla compartida';

  @override
  String get appRuleUse => 'Aplicar regla';

  @override
  String get appRulesHint =>
      'El nombre de la regla, el límite de tiempo, los recordatorios y el vínculo con el diario se sincronizan entre dispositivos verificados. Elige la app en cada dispositivo por separado. El tiempo de uso y los ajustes de bloqueo se guardan en cada dispositivo.';

  @override
  String get appRuleStop => 'Desvincular app';

  @override
  String get appRuleStopHint =>
      'Los ajustes actuales se conservarán en este dispositivo.';

  @override
  String get appRuleDelete => '¿Eliminar la regla de todos los dispositivos?';

  @override
  String get appRulePending => 'Revisar cambios';

  @override
  String get appRulesUpdate =>
      'Para compartir reglas, actualiza Denoti en ambos dispositivos y en el servidor.';

  @override
  String get appRulesOffline =>
      'Activa la sincronización del diario para compartir reglas.';

  @override
  String get appRulePrivate =>
      'Este vínculo no se puede compartir con otros dispositivos.';

  @override
  String get appLimits => 'Límites de tiempo';

  @override
  String get appLimit => 'Límite de tiempo';

  @override
  String get appLimitAdd => 'Añadir límite';

  @override
  String get appLimitRemove => 'Eliminar límite';

  @override
  String get appLimitDaily => 'Diario';

  @override
  String get appLimitWeekly => 'Semanal';

  @override
  String get appLimitMonthly => 'Mensual';

  @override
  String get appLimitCustom => 'Período personalizado';

  @override
  String get appLimitGoal => 'Meta del período';

  @override
  String get appLimitLeft => 'Tiempo restante';

  @override
  String get appLimitReached => 'Límite alcanzado';

  @override
  String get appLimitOver => 'Tiempo extra';

  @override
  String get appLimitUpcoming => 'Aún no ha empezado';

  @override
  String get appLimitEnded => 'Período finalizado';

  @override
  String get appLimitUsed => 'Tiempo usado';

  @override
  String get appLimitHint =>
      'El límite muestra cuánto tiempo has usado la app durante el período. La app seguirá disponible.';

  @override
  String get appLimitSelect =>
      'Elige una sola app sin incluir categorías ni sitios web.';

  @override
  String get appLimitError =>
      'No se pudieron actualizar los límites. Inténtalo de nuevo.';

  @override
  String get appLimitMax => 'Máximo';

  @override
  String get appLimitAtEnd => 'Al alcanzar el límite';

  @override
  String get appLimitNotifyHint =>
      'Te avisaremos cuando se acabe el tiempo. También puedes recibir un aviso previo.';

  @override
  String appLimitWarning(int minutes) {
    return 'Quedan $minutes min para alcanzar el límite.';
  }

  @override
  String get appLimitRestrict => 'Restringir el acceso';

  @override
  String get appLimitRestricted => 'Acceso restringido';

  @override
  String appLimitRestore(String date) {
    return 'Podrás volver a usar la app el $date a las 00:00.';
  }

  @override
  String get appLimitRestrictHint =>
      'Cuando se agote el tiempo, Tiempo de uso bloqueará el acceso a la app.';

  @override
  String get appLimitAlertsOnly => 'Solo notificaciones';

  @override
  String get appLimitRestrictError =>
      'No se pudo configurar la restricción. Comprueba el acceso a Tiempo de uso e inténtalo de nuevo.';

  @override
  String get appLimitGoalHint =>
      'Para períodos de más de 7 días, este dispositivo solo muestra el tiempo de uso. No envía notificaciones ni bloquea la app.';

  @override
  String get appLimitMonitorError =>
      'No se pudieron activar las notificaciones para este límite. Prueba a desactivar otro límite o a cambiar el período.';

  @override
  String get settings => 'Ajustes';

  @override
  String get settingsJournal => 'Mi diario';

  @override
  String get settingsData => 'Mis datos';

  @override
  String get settingsOffline => 'Funciona sin conexión';

  @override
  String get settingsOn => 'Activado';

  @override
  String get settingsOff => 'Desactivado';

  @override
  String get settingsVisibleAreas => 'En el diario';

  @override
  String get settingsCustomSounds => 'Sonidos modificados';

  @override
  String get settingsSystemSounds => 'Sonidos del sistema';

  @override
  String get settingsSync => 'Sincronización';

  @override
  String get settingsSoon => 'Próximamente';

  @override
  String get settingsFree => 'Gratis';

  @override
  String get settingsNow => 'Ahora';

  @override
  String get settingsPrice => '5 USD al mes';

  @override
  String get settingsPhone => 'En tu teléfono';

  @override
  String get settingsMac => 'En tu Mac';

  @override
  String get settingsSyncInfo =>
      'Al abrir Denoti, recibes los cambios automáticamente aunque el otro dispositivo esté sin conexión.';

  @override
  String get protectTitle => 'Protección de la app';

  @override
  String get protectEnabled => 'Diario protegido';

  @override
  String get protectDisabled => 'Acceso sin contraseña';

  @override
  String get protectIntro =>
      'Crea una contraseña para que solo tú puedas abrir el diario en este dispositivo.';

  @override
  String get protectLocal => 'La contraseña se aplica a este dispositivo.';

  @override
  String get protectUnlocking => 'Desbloqueo';

  @override
  String get protectAppPassword => 'Contraseña de la app';

  @override
  String get protectPassword => 'Contraseña';

  @override
  String get protectCreate => 'Crear contraseña';

  @override
  String get protectChange => 'Cambiar contraseña';

  @override
  String get protectDisable => 'Desactivar protección';

  @override
  String get protectDisableHint =>
      'Si desactivas la protección, el diario se abrirá sin contraseña.';

  @override
  String get protectBioHint => 'En lugar de escribir la contraseña';

  @override
  String get protectBioUnavailable =>
      'La biometría no está disponible. Usa tu contraseña.';

  @override
  String get protectBioReason => 'Confirma el acceso a tu diario de Denoti.';

  @override
  String get protectConfirm => 'Confirma el acceso';

  @override
  String get protectAuto => 'Bloqueo automático';

  @override
  String get protectWhen =>
      '¿Cuándo quieres bloquear el diario al salir de la app?';

  @override
  String get protectNow => 'De inmediato';

  @override
  String get protectOne => 'Después de 1 minuto';

  @override
  String get protectFive => 'Después de 5 minutos';

  @override
  String get protectLock => 'Bloquear ahora';

  @override
  String get protectNew => 'Nueva contraseña';

  @override
  String get protectHeading => 'Contraseña del diario';

  @override
  String get protectCurrent => 'Contraseña actual';

  @override
  String get protectRepeat => 'Repite la contraseña';

  @override
  String get protectMinimum => 'Al menos 8 caracteres';

  @override
  String get protectMatches => 'Las contraseñas coinciden';

  @override
  String get protectMismatch => 'Las contraseñas no coinciden';

  @override
  String get protectSave => 'Guardar contraseña';

  @override
  String get protectSaved => 'Contraseña guardada';

  @override
  String get protectChanged => 'Contraseña cambiada';

  @override
  String get protectNext =>
      'La próxima vez que abras el diario, introduce la nueva contraseña.';

  @override
  String get protectCheck => 'Probar el bloqueo';

  @override
  String get protectCheckHint =>
      'Bloquea el diario ahora para ver la pantalla de acceso.';

  @override
  String get protectLocked => 'Diario bloqueado';

  @override
  String get protectEnter => 'Introduce la contraseña de la app.';

  @override
  String get protectOpen => 'Abrir diario';

  @override
  String get protectInvalid => 'Contraseña incorrecta. Inténtalo de nuevo.';

  @override
  String get protectWait =>
      'Demasiados intentos. Espera unos minutos o recupera el acceso.';

  @override
  String get protectForgot => '¿Olvidaste la contraseña?';

  @override
  String get protectRecover => 'Recuperar acceso';

  @override
  String get protectRecoveryHint =>
      'Puedes restablecer la contraseña verificando tu identidad en este dispositivo. Cualquiera que conozca el código o la contraseña del dispositivo puede hacerlo.';

  @override
  String get protectRecoveryReason =>
      'Verifica tu identidad para restablecer la contraseña de Denoti.';

  @override
  String get protectRecoveryFailed =>
      'No se pudo verificar tu identidad. Revisa los ajustes de seguridad del dispositivo.';

  @override
  String get protectError =>
      'No se pudieron verificar los ajustes de protección. Inténtalo de nuevo.';

  @override
  String get protectShow => 'Mostrar contraseña';

  @override
  String get protectHide => 'Ocultar contraseña';

  @override
  String get protectBiometrics => 'Biometría';

  @override
  String protectBiometricLogin(String method) {
    return 'Desbloquear con $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Introduce la contraseña de la app o usa $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'La próxima vez que abras el diario, introduce la nueva contraseña o usa $method.';
  }

  @override
  String get myDay => 'Mi día';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get moodTitle => '¿Cómo te fue hoy?';

  @override
  String get mood1 => 'Muy mal';

  @override
  String get mood2 => 'Mal';

  @override
  String get mood3 => 'Regular';

  @override
  String get mood4 => 'Bien';

  @override
  String get mood5 => 'Genial';

  @override
  String get note => 'Mi nota';

  @override
  String get noteHint => '¿Qué destacarías de hoy?';

  @override
  String get save => 'Guardar';

  @override
  String get saveError => 'No se pudo guardar. Vuelve a intentarlo.';

  @override
  String get readError =>
      'No se pudieron leer tus entradas. Siguen en este dispositivo.';

  @override
  String get retry => 'Reintentar';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLocalOnly => 'Tema solo en este dispositivo';

  @override
  String get themeLocalHint =>
      'Desactívalo para recuperar el último tema de la cuenta.';

  @override
  String get themeSharedHint =>
      'El tema es compartido. Actívalo para mantener aquí el tema actual.';

  @override
  String get themeOrbit => 'Órbita';

  @override
  String get themePorcelain => 'Porcelana';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Resplandor';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Estándar';

  @override
  String get themeHoliday => 'Festivos';

  @override
  String themeBase(String name) {
    return 'Tema base · $name';
  }

  @override
  String themeActive(String name) {
    return 'Ahora · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '«$name» vuelve el $date';
  }

  @override
  String themeUntil(String date) {
    return 'Hasta el $date inclusive';
  }

  @override
  String get holidayEnabled => 'Cambiar el tema en festivos';

  @override
  String get holidayHint => 'Desde 7 días antes hasta 7 días después';

  @override
  String get holidayCalendar => 'Calendario festivo';

  @override
  String get holidayAutomatic => 'Automático';

  @override
  String get holidayInternational => 'Festivos internacionales';

  @override
  String holidayDeviceRegion(String name) {
    return 'Región del dispositivo · $name';
  }

  @override
  String get holidayLanguageHint => 'El idioma de la app no cambiará';

  @override
  String get holidayRegionSearch => 'País o región';

  @override
  String get holidayRegions => 'Países y regiones';

  @override
  String get holidayNow => 'Ahora';

  @override
  String get holidayUpNext => 'Próximo tema';

  @override
  String holidayFrom(String date, String name) {
    return 'A partir del $date — $name';
  }

  @override
  String get holidayPreview => 'Vista previa';

  @override
  String get holidayPreviewAction => 'Ver tema';

  @override
  String get holidayPreviewTitle => 'Vista previa de temas';

  @override
  String get holidayBrowse => 'Todos los festivos';

  @override
  String get holidayCatalog => 'Temas festivos';

  @override
  String get holidayPreviewHint => 'La vista previa no cambia el tema base';

  @override
  String get holidaySearch => 'Nombre del festivo';

  @override
  String get holidayEndPreview => 'Salir de la vista previa';

  @override
  String get holidayDisable => 'Desactivar temas festivos';

  @override
  String get holidayEmpty => 'Aún no hay temas festivos';

  @override
  String get holidayEmptyHint =>
      'Cuando estén disponibles los primeros temas, podrás activar aquí el cambio automático.';

  @override
  String get holidayBackToStandard => 'Volver a los temas estándar';

  @override
  String get holidayNoResults => 'Sin resultados';

  @override
  String get holidayNoUpcoming => 'No hay cambios previstos';

  @override
  String get holidayLocalHint => 'Los temas y el calendario se guardan aquí';

  @override
  String get holidaySharedHint =>
      'Los temas y el calendario de festivos se sincronizan entre dispositivos compatibles';

  @override
  String get holidayNewYear => 'Año Nuevo';

  @override
  String get holidayChristmas => 'Navidad';

  @override
  String get holidayEaster => 'Pascua';

  @override
  String get holidayValentinesDay => 'Día de San Valentín';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Día del Trabajo';

  @override
  String get holidayPolandConstitution => 'Día de la Constitución de Polonia';

  @override
  String get holidayVyshyvanka => 'Día de la vyshyvanka';

  @override
  String get holidayUkraineConstitution => 'Día de la Constitución de Ucrania';

  @override
  String get holidayUkraineIndependence => 'Día de la Independencia de Ucrania';

  @override
  String get holidaySaintNicholas => 'Día de San Nicolás';

  @override
  String get holidaySpringFestival => 'Fiesta de la Primavera';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Tết';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Eid al-Fitr';

  @override
  String get holidayEidAlAdha => 'Eid al-Adha';

  @override
  String get holidayDiwali => 'Diwali';

  @override
  String get holidayHoli => 'Holi';

  @override
  String get holidayThanksgiving => 'Día de Acción de Gracias';

  @override
  String get holidayCanadaDay => 'Día de Canadá';

  @override
  String get holidayUsIndependence => 'Día de la Independencia de EE. UU.';

  @override
  String get holidayQuebecNationalDay => 'Fiesta Nacional de Quebec';

  @override
  String get holidayBastilleDay => 'Fiesta Nacional de Francia';

  @override
  String get holidayKingsDay => 'Día del Rey';

  @override
  String get holidayBelgiumNationalDay => 'Fiesta Nacional de Bélgica';

  @override
  String get holidayGermanUnity => 'Día de la Unidad Alemana';

  @override
  String get holidayPolandIndependence => 'Día de la Independencia de Polonia';

  @override
  String get holidayItalyRepublic => 'Día de la República Italiana';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Día de Reyes';

  @override
  String get holidaySpainNationalDay => 'Fiesta Nacional de España';

  @override
  String get holidayPortugalFreedom => 'Día de la Libertad';

  @override
  String get holidayPortugalDay => 'Día de Portugal';

  @override
  String get holidayBrazilCarnival => 'Carnaval de Brasil';

  @override
  String get holidayBrazilIndependence => 'Día de la Independencia de Brasil';

  @override
  String get holidayMexicoIndependence => 'Día de la Independencia de México';

  @override
  String get holidayDayOfTheDead => 'Día de Muertos';

  @override
  String get holidayLanternFestival => 'Festival de los Faroles';

  @override
  String get holidayDragonBoat => 'Festival del Bote del Dragón';

  @override
  String get holidayMidAutumn => 'Festival del Medio Otoño';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Día de la Naturaleza';

  @override
  String get holidayChildrensDay => 'Día de los Niños';

  @override
  String get holidayMarineDay => 'Día del Mar';

  @override
  String get holidayMountainDay => 'Día de la Montaña';

  @override
  String get holidayHangulDay => 'Día del Hangul';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Día de la Independencia de Vietnam';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Día de la República de la India';

  @override
  String get holidayIndiaIndependence => 'Día de la Independencia de la India';

  @override
  String get holidayDurgaPuja => 'Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Año Nuevo bengalí';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Vesak';

  @override
  String get holidayIndonesiaIndependence =>
      'Día de la Independencia de Indonesia';

  @override
  String get holidayBangladeshIndependence =>
      'Día de la Independencia de Bangladés';

  @override
  String get holidayUaeUnion => 'Día de la Unión de los EAU';

  @override
  String get holidayShamElNessim => 'Sham el-Nessim';

  @override
  String get holidayTurkeyChildren => 'Día de la Soberanía Nacional y del Niño';

  @override
  String get holidayTurkeyRepublic => 'Día de la República de Turquía';

  @override
  String get holidaySaintDavid => 'Día de San David';

  @override
  String get holidaySaintGeorge => 'Día de San Jorge';

  @override
  String get holidayWomensDay => 'Día Internacional de la Mujer';

  @override
  String get holidaySaintPatrick => 'Día de San Patricio';

  @override
  String get holidayAprilFools => 'Día de las Bromas de Abril';

  @override
  String get holidayInternationalCatDay => 'Día Internacional del Gato';

  @override
  String get holidayInternationalDogDay => 'Día Internacional del Perro';

  @override
  String get holidayWorldTourismDay => 'Día Mundial del Turismo';

  @override
  String get holidayInternationalCoffeeDay => 'Día Internacional del Café';

  @override
  String get holidayInternationalMusicDay => 'Día Internacional de la Música';

  @override
  String get holidayWorldSmileDay => 'Día Mundial de la Sonrisa';

  @override
  String get holidayWorldAnimalDay => 'Día Mundial de los Animales';

  @override
  String get holidayWorldKindnessDay => 'Día Mundial de la Amabilidad';

  @override
  String get holidayInternationalMensDay => 'Día Internacional del Hombre';

  @override
  String get holidayInternationalHappinessDay =>
      'Día Internacional de la Felicidad';

  @override
  String get holidayWorldHealthDay => 'Día Mundial de la Salud';

  @override
  String get holidayEarthDay => 'Día de la Tierra';

  @override
  String get holidayWorldBookDay => 'Día Mundial del Libro';

  @override
  String get holidayMothersDay => 'Día de la Madre';

  @override
  String get holidayInternationalFamilyDay =>
      'Día Internacional de las Familias';

  @override
  String get holidayWorldOceansDay => 'Día Mundial de los Océanos';

  @override
  String get holidayFathersDay => 'Día del Padre';

  @override
  String get holidayInternationalYogaDay => 'Día Internacional del Yoga';

  @override
  String get holidayInternationalFriendshipDay =>
      'Día Internacional de la Amistad';

  @override
  String get holidayInternationalPeaceDay => 'Día Internacional de la Paz';

  @override
  String get holidayWorldMentalHealthDay => 'Día Mundial de la Salud Mental';

  @override
  String get holidayWorldChildrensDay => 'Día Mundial de la Infancia';

  @override
  String get holidayWorldMeditationDay => 'Día Mundial de la Meditación';

  @override
  String get holidayUkraineUnity => 'Día de la Unidad de Ucrania';

  @override
  String get holidayUkraineTrinity => 'Pentecostés';

  @override
  String get holidayIvanKupala => 'Iván Kupala';

  @override
  String get holidayUkraineStatehood => 'Día de la Estatalidad de Ucrania';

  @override
  String get holidayUkraineFlag => 'Día de la Bandera Nacional de Ucrania';

  @override
  String get holidayUkraineDefenders =>
      'Día de los Defensores y las Defensoras de Ucrania';

  @override
  String get holidayUkraineArmedForces =>
      'Día de las Fuerzas Armadas de Ucrania';

  @override
  String get holidayBirthday => 'Cumpleaños';

  @override
  String get holidayBirthdaySet => 'Elegir fecha';

  @override
  String get holidayBirthdayHint =>
      'Solo se guardan el día y el mes. El tema aparece en este dispositivo solo el día de tu cumpleaños.';

  @override
  String get holidayBirthdayRemove => 'Quitar fecha';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del sistema';

  @override
  String get languageSyncHint =>
      'El idioma se sincroniza en tu cuenta. Con «Idioma del sistema», cada dispositivo usa su propio idioma.';

  @override
  String get searchLanguage => 'Buscar un idioma';

  @override
  String get noResults => 'No se encontraron idiomas';

  @override
  String get preferences => 'Preferencias';

  @override
  String get localOnly => 'Solo en este dispositivo';

  @override
  String get monthEmpty => 'No hay entradas este mes';

  @override
  String get weekEmpty => 'Añade tu primera entrada para ver tus estadísticas.';

  @override
  String get entries => 'Entradas';

  @override
  String get lastWeek => 'Últimos 7 días';

  @override
  String get averageMood => 'Estado de ánimo medio';

  @override
  String get mood => 'Estado de ánimo';

  @override
  String get notes => 'Notas';

  @override
  String get noEntry => 'No hay ninguna entrada para este día';

  @override
  String get editDay => 'Abrir en «Día»';

  @override
  String get statsAllTime => 'Todo el tiempo';

  @override
  String get statsCustomDates => 'Fechas propias';

  @override
  String get statsEmptyRange => 'Sin datos para estas fechas';

  @override
  String get statsCompare => 'Comparar con el período anterior';

  @override
  String get statsReset => 'Restablecer';

  @override
  String get statsAreas => 'Áreas';

  @override
  String get statsMyAi => 'Mi IA';

  @override
  String get statsCards => 'Personalizar métricas';

  @override
  String get statsByArea => 'Métricas por área';

  @override
  String get statsCompletedDaily => 'Completadas por día';

  @override
  String get statsRemaining => 'Pendientes';

  @override
  String get statsMultiHint =>
      'Toca un nombre para elegir un área o marca varias.';

  @override
  String get statsSeparate =>
      'El tiempo de concentración y el del temporizador se cuentan por separado.';

  @override
  String get statsLow => 'Mínimo';

  @override
  String get statsHigh => 'Máximo';

  @override
  String get statsDaily => 'Por día';

  @override
  String get statsSavedTimers => 'Tiempo de temporizadores guardados';

  @override
  String get statsTimerHint =>
      'Al completar una tarea, sus temporizadores se pausan y el tiempo registrado se conserva.';

  @override
  String get statsShortGoals => 'Objetivos';

  @override
  String get statsShortFocus => 'Concentración';

  @override
  String get statsShortMeetings => 'Reuniones';

  @override
  String get statsAiIntro =>
      'Elige el periodo, las áreas y los indicadores. Revisa el informe, cópialo junto con las instrucciones y pégalo en el chat de tu IA.';

  @override
  String get statsAiPrompt =>
      'Este informe es de mi diario de Denoti. Responde en español y usa solo los datos que aparecen aquí. Si he incluido una pregunta, respóndela primero. Identifica patrones, compara los periodos si es posible y sugiere dos pasos prácticos para seguir adelante. Señala qué datos faltan y no interpretes los valores ausentes como ceros.';

  @override
  String get statsAiNoteCount => 'Número de notas';

  @override
  String get statsAiDaysWithData => 'Solo días con datos';

  @override
  String get statsAiWeeklyGoals => 'Objetivos semanales';

  @override
  String get statsAiSummary => 'Resumen';

  @override
  String get statsAiMetrics => 'Incluir en el informe';

  @override
  String get statsAiQuestion => 'Pregunta para la IA';

  @override
  String get statsAiTemplates => 'Plantillas de preguntas';

  @override
  String get statsAiPatterns => 'Identifica patrones';

  @override
  String get statsAiCompare => 'Compara los períodos';

  @override
  String get statsAiPlan => 'Propón un plan';

  @override
  String get statsAiNoQuestion => 'Sin pregunta';

  @override
  String get statsAiExcluded => 'El informe excluye';

  @override
  String get statsAiPrivate =>
      'Textos de entradas y notas, adjuntos, nombres de tareas y áreas personalizadas, registros privados, datos de Apple Health, tiempo de pantalla y eventos del calendario. De «Relaciones» solo se incluyen las valoraciones con corazones.';

  @override
  String get statsAiOpen => 'Ver informe';

  @override
  String get statsAiPreview => 'Vista previa';

  @override
  String get statsAiMissing => '—  Sin valor para este día';

  @override
  String get statsAiSelect => 'Elige al menos un indicador';

  @override
  String get statsAiNoData => 'No hay datos para el informe';

  @override
  String get statsAiCopied => 'Informe copiado';

  @override
  String get statsAiFailed =>
      'No se pudo compartir el informe. Prueba otro método.';

  @override
  String get statsOverview => 'Resumen';

  @override
  String get calendarAll => 'Todas las áreas';

  @override
  String get calendarDots => 'Puntos';

  @override
  String get calendarScores => 'Valores';

  @override
  String get calendarFaces => 'Caritas';

  @override
  String get calendarFilter => 'Área';

  @override
  String get calendarFilterHint => '¿Qué quieres ver debajo de cada fecha?';

  @override
  String get calendarMood => 'Ánimo del día';

  @override
  String get calendarUnrated => 'Sin valorar';

  @override
  String get calendarAreaEmpty => 'No hay entradas de esta área para ese día';

  @override
  String get calendarDotsHint => 'Un punto marca un día con una entrada.';

  @override
  String get calendarHeartHint => 'El corazón muestra la valoración del día.';

  @override
  String get calendarAreaScore => 'Valoración del área';

  @override
  String get calendarDayDetails => 'Entrada del día';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get dataInfo => 'Tu diario';

  @override
  String get recentEntries => 'Entradas recientes';

  @override
  String get back => 'Atrás';

  @override
  String get noMood => 'Estado de ánimo sin indicar';

  @override
  String get editLanguage => 'Cambiar idioma';

  @override
  String get migrationWarning =>
      'No se pudieron importar algunas entradas antiguas. Los originales siguen en este dispositivo.';

  @override
  String get done => 'Listo';

  @override
  String get areas => 'Áreas de mi vida';

  @override
  String get manageAreas => 'Gestionar áreas';

  @override
  String get manage => 'Gestionar';

  @override
  String get addArea => 'Añadir área';

  @override
  String get editArea => 'Editar área';

  @override
  String get areaName => 'Nombre';

  @override
  String get areaExample => 'Por ejemplo, lectura';

  @override
  String get areaScale => 'Escala de valoración';

  @override
  String get faces => 'Caritas';

  @override
  String get points => 'De 1 a 5 puntos';

  @override
  String get hearts => 'Corazones';

  @override
  String get heartLow => 'Difícil';

  @override
  String get heartHigh => 'Juntos';

  @override
  String get scaleHint =>
      'Esta escala se aplicará a las nuevas valoraciones. Las anteriores conservarán su escala original.';

  @override
  String get metricName => 'Campo numérico adicional';

  @override
  String get metricExample => 'Por ejemplo, páginas';

  @override
  String get unit => 'Unidad';

  @override
  String get showInJournal => 'Mostrar en el diario';

  @override
  String get saveArea => 'Guardar área';

  @override
  String get emptyName => 'Escribe un nombre';

  @override
  String get duplicateName => 'Ya existe un área con este nombre';

  @override
  String get hidden => 'Oculta';

  @override
  String get moveUp => 'Subir';

  @override
  String get moveDown => 'Bajar';

  @override
  String get work => 'Trabajo';

  @override
  String get sport => 'Ejercicio';

  @override
  String get love => 'Relaciones';

  @override
  String get sleep => 'Sueño';

  @override
  String get duration => 'Duración';

  @override
  String get minutes => 'min';

  @override
  String get hours => 'h';

  @override
  String get walk => 'Paseo';

  @override
  String get draft => 'Borrador';

  @override
  String get savedState => 'Guardado';

  @override
  String get dayEdit => 'Editar';

  @override
  String get dayDiscard => 'Descartar cambios';

  @override
  String get dayDiscardTitle => '¿Descartar el borrador?';

  @override
  String get dayDiscardHint =>
      'Se perderán los cambios sin guardar de este día. La entrada guardada se conservará.';

  @override
  String get dayDelete => 'Eliminar entrada';

  @override
  String dayDeleteTitle(String date) {
    return '¿Eliminar la entrada del $date?';
  }

  @override
  String get dayDeleteHint =>
      'Se eliminarán el estado de ánimo, el texto de la entrada, las valoraciones y los comentarios de las áreas y el borrador de ese día. Se conservarán las notas vinculadas y el historial de seguimiento. Esta acción no se puede deshacer.';

  @override
  String get dayDeleted => 'Entrada eliminada';

  @override
  String get dayDraftError =>
      'No se pudo guardar el borrador en el dispositivo.';

  @override
  String get dayInvalidFields =>
      'Revisa los valores de los campos de las áreas';

  @override
  String get dayDeleteError =>
      'No se pudo eliminar la entrada. Vuelve a intentarlo.';

  @override
  String get dayActions => 'Acciones de la entrada';

  @override
  String get dayReadOnly => 'Solo lectura';

  @override
  String get dayOlderDrafts => 'Borradores anteriores';

  @override
  String get dayReadOnlyHint =>
      'Solo puedes editar las entradas de hoy y de los cinco días anteriores.';

  @override
  String get dayGoalAdd => 'Añadir objetivo';

  @override
  String get dayGoalHint =>
      'Por ejemplo, salir a pasear tres veces por semana.';

  @override
  String get dayGoalWalk => 'Pasear más';

  @override
  String get dayGoalWork => 'Nota sobre el trabajo';

  @override
  String get dayGoalFrequency => 'Días por semana';

  @override
  String get dayGoalMinutes => 'Duración mínima de cada paseo';

  @override
  String get dayGoalSave => 'Guardar objetivo';

  @override
  String get dayGoalEdit => 'Editar objetivo';

  @override
  String get dayGoalRemove => 'Eliminar objetivo';

  @override
  String get dayGoalRule =>
      'Solo cuentan las entradas guardadas de esta semana.';

  @override
  String get dayGoalError =>
      'No se pudo actualizar el objetivo. Vuelve a intentarlo.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count de $target';
  }

  @override
  String get dayGoalWeek => 'Objetivo semanal';

  @override
  String get areaNote => 'Nota';

  @override
  String get invalidNumber => 'Introduce un número entero';

  @override
  String get manageHint =>
      'Toca un área para editarla. Arrastra el control para cambiar el orden.';

  @override
  String get removeArea => 'Quitar área';

  @override
  String get removeAreaHint =>
      'Tus registros anteriores se conservarán. Puedes recuperar esta área desde «Añadir área».';

  @override
  String get removeCycleHint =>
      'También se desactivarán los recordatorios del ciclo.';

  @override
  String get removeLoveHint => 'Se desactivará el contador con emoji.';

  @override
  String get dragArea => 'Arrastra para cambiar el orden';

  @override
  String get areaTemplates => 'Áreas predeterminadas';

  @override
  String get restoreArea => 'Restaurar área';

  @override
  String get customArea => 'Área personalizada';

  @override
  String get removedAreas => 'Áreas eliminadas';

  @override
  String get activeArea => 'Ya añadida';

  @override
  String get enableArea => 'Añadir al diario';

  @override
  String get privateTrackers => 'Seguimiento';

  @override
  String get privacyHint =>
      'Si activas la sincronización, los dispositivos verificados comparten los ajustes y los valores diarios del contador. Los datos del ciclo se quedan en este dispositivo.';

  @override
  String get emojiCounter => 'Contador';

  @override
  String get counterHint =>
      'Aparece en «Relaciones». Elige un símbolo que solo tú entiendas.';

  @override
  String get counterStats => 'Historial del contador';

  @override
  String get counterUp => 'Sumar uno';

  @override
  String get counterDown => 'Restar uno';

  @override
  String get activeDays => 'Días activos';

  @override
  String get totalCount => 'Total';

  @override
  String get week => 'Semana';

  @override
  String get month => 'Mes';

  @override
  String get year => 'Año';

  @override
  String get withEvents => 'Días con eventos';

  @override
  String get withoutEvents => 'Otros días con entradas';

  @override
  String get noEvents => 'No hay eventos guardados en este periodo';

  @override
  String get cycle => 'Ciclo';

  @override
  String get cycleDay => 'Día del ciclo';

  @override
  String get periodDay => 'Día de la regla';

  @override
  String get estimatedStart => 'Próximo inicio estimado';

  @override
  String get estimateHint =>
      'Las fechas son aproximadas. No las uses como método anticonceptivo.';

  @override
  String get periodStart => 'Empezó la regla';

  @override
  String get periodEnd => 'Terminó la regla';

  @override
  String get periodHistory => 'Calendario menstrual';

  @override
  String get periodOverlap =>
      'Revisa las fechas. Las menstruaciones no pueden solaparse ni empezar en una fecha futura.';

  @override
  String get flow => 'Flujo';

  @override
  String get lightFlow => 'Leve';

  @override
  String get mediumFlow => 'Moderado';

  @override
  String get heavyFlow => 'Abundante';

  @override
  String get feeling => '¿Cómo te sientes?';

  @override
  String get symptoms => 'Síntomas';

  @override
  String get pain => 'Dolor';

  @override
  String get tired => 'Cansancio';

  @override
  String get bloating => 'Hinchazón';

  @override
  String get confirm => 'Confirmar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get cycleDayHint =>
      'Los detalles se guardan automáticamente con la entrada del día.';

  @override
  String get addPeriod => 'Añadir menstruación';

  @override
  String get editPeriod => 'Editar fechas';

  @override
  String get startDate => 'Fecha de inicio';

  @override
  String get endDate => 'Último día';

  @override
  String get ongoing => 'En curso';

  @override
  String get removePeriod => 'Eliminar fechas';

  @override
  String get removePeriodHint =>
      'Solo se eliminarán las fechas. Se conservarán tus registros diarios.';

  @override
  String get noPeriods =>
      'Añade las fechas de tu última regla para empezar el seguimiento.';

  @override
  String get cycleLength => 'Duración del ciclo';

  @override
  String get periodLength => 'Duración de la regla';

  @override
  String get daysUnit => 'días';

  @override
  String get optional => 'Opcional';

  @override
  String get cycleHint =>
      'Si conoces las duraciones habituales, indícalas en días. Tras tres ciclos completos, las estimaciones se basarán en tus registros recientes.';

  @override
  String get reminder => 'Recordatorio privado';

  @override
  String get reminderHint =>
      'En la fecha de inicio estimada, sin detalles personales.';

  @override
  String get reminderBody => 'Dedícate un momento.';

  @override
  String get reminderError =>
      'No se pudo programar el recordatorio. Comprueba los permisos de notificaciones.';

  @override
  String get reminderTime => 'Hora del recordatorio';

  @override
  String get lengthError =>
      'Indica días enteros. La regla no puede durar más que el ciclo.';

  @override
  String get cycleDetails => 'Registros diarios';

  @override
  String get areaIconTitle => 'Icono del área';

  @override
  String get areaQuestionLabel => 'Pregunta para la nota';

  @override
  String get areaQuestionHint => '¿Qué recuerdas en especial?';

  @override
  String get areaWorkPrompt => '¿Qué te salió bien hoy?';

  @override
  String get areaSportPrompt => '¿Cómo fue tu entrenamiento?';

  @override
  String get areaLovePrompt => '¿Qué nos unió más hoy?';

  @override
  String get areaSleepPrompt => '¿Cómo dormiste?';

  @override
  String get areaPreviewTitle => 'Vista previa de la tarjeta';

  @override
  String get areaCreate => 'Crear área';

  @override
  String get areaCreated => 'Área añadida';

  @override
  String get areaFieldsTitle => 'Campos diarios';

  @override
  String get areaAddField => 'Añadir campo';

  @override
  String get areaEditField => 'Editar campo';

  @override
  String get areaRemoveField => 'Quitar campo';

  @override
  String get areaRemoveFieldHint =>
      'El campo dejará de aparecer en las nuevas entradas. Las respuestas anteriores se conservarán.';

  @override
  String get areaFieldName => 'Nombre del campo';

  @override
  String get areaFieldDuplicate => 'Ya existe un campo con este nombre';

  @override
  String get areaFieldKind => 'Tipo de respuesta';

  @override
  String get areaFieldNumber => 'Número';

  @override
  String get areaFieldText => 'Texto';

  @override
  String get areaFieldYesNo => 'Sí o no';

  @override
  String get areaYes => 'Sí';

  @override
  String get areaNo => 'No';

  @override
  String get areaFocus => 'Tiempo de concentración';

  @override
  String get areaMeetings => 'Número de reuniones';

  @override
  String get areaDistance => 'Distancia';

  @override
  String get areaTogether => 'Tiempo juntos';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Ampliar nota';

  @override
  String get areaApplyNote => 'Volver a la entrada del día';

  @override
  String get areaDecimalHint =>
      'Introduce un número del 0 al 999999 con hasta tres decimales.';

  @override
  String get areaNoteLimit => 'Hasta 2000 caracteres';

  @override
  String get areaPreviousField => 'Campo de una entrada anterior';

  @override
  String get areaAnswerHint => 'Tu respuesta';

  @override
  String get areaFieldSample => 'Vista previa en el diario';

  @override
  String get areaFieldOptional => 'Todos los campos son opcionales.';

  @override
  String get areaFieldAdded => 'Campo añadido';

  @override
  String get areaGood => 'Bien';

  @override
  String get cycleNoEstimate =>
      'Para obtener una estimación, indica la fecha de inicio y la duración habitual del ciclo o registra cuatro fechas de inicio.';

  @override
  String get cycleMissed =>
      'La fecha estimada ya pasó. Añade las fechas que faltan para actualizar la estimación.';

  @override
  String get cycleOpen => 'Cuando termine la regla, indica el último día.';

  @override
  String get privateOnly =>
      'Se guarda por separado del diario. Las demás entradas del día no cambiarán.';

  @override
  String get editCheckIn => 'Editar registros del día';

  @override
  String get privateDraft =>
      'Se incluyen tus cambios sin guardar de esta fecha.';

  @override
  String get privateNoData => 'No hay registros en esta fecha';

  @override
  String get editCounter => 'Cambiar cantidad';

  @override
  String get privateCounterHint =>
      'Elige una fecha para añadir eventos o cambiar la cantidad. Pon el contador a cero para quitar la marca.';

  @override
  String get privateRestore =>
      'Vuelve a activar el seguimiento para ver el historial. Los recordatorios se activan por separado.';

  @override
  String get privateCounterHidden =>
      'Para ver el contador en «Mi día», muestra el área «Relaciones».';

  @override
  String get voiceTitle => 'Nota de voz';

  @override
  String get voiceStart => 'Iniciar grabación';

  @override
  String get voiceRecording => 'Grabando';

  @override
  String get voicePaused => 'Grabación en pausa';

  @override
  String get voiceResume => 'Reanudar grabación';

  @override
  String get voicePause => 'Pausar grabación';

  @override
  String get voiceFinish => 'Finalizar grabación';

  @override
  String get voicePlay => 'Escuchar grabación';

  @override
  String get voicePausePlay => 'Pausar reproducción';

  @override
  String get voiceRedo => 'Volver a grabar';

  @override
  String get voiceHint =>
      'Sincronizar el audio requiere un permiso aparte. Puedes añadir texto a tu entrada.';

  @override
  String get voicePermission =>
      'Para grabar una nota de voz, permite que Denoti acceda al micrófono en los ajustes del sistema.';

  @override
  String get voiceInterrupted =>
      'La grabación se ha interrumpido. Escúchala antes de continuar.';

  @override
  String get voiceTooShort =>
      'La grabación es demasiado corta. Vuelve a intentarlo.';

  @override
  String get voiceLimit =>
      'Se ha alcanzado el límite de grabación de 10 minutos.';

  @override
  String get voiceUnavailable =>
      'No hay ningún micrófono disponible. Comprueba el dispositivo de entrada.';

  @override
  String get voiceError => 'El audio no está disponible. Vuelve a intentarlo.';

  @override
  String get voiceDraftSaved =>
      'Grabación de voz guardada en el borrador del día';

  @override
  String get mediaNoSpace =>
      'No hay suficiente espacio. Libera espacio y vuelve a intentarlo.';

  @override
  String get mediaAttach => 'Adjuntar a la entrada';

  @override
  String get mediaDiscardTitle => '¿Descartar cambios?';

  @override
  String get mediaDiscardHint =>
      'Se perderán los cambios sin guardar de este archivo adjunto. Tu entrada no cambiará.';

  @override
  String get mediaDiscard => 'Descartar cambios';

  @override
  String get inkTitle => 'Nota manuscrita';

  @override
  String get inkPen => 'Lápiz';

  @override
  String get inkEraser => 'Goma';

  @override
  String get inkUndo => 'Deshacer';

  @override
  String get inkRedo => 'Rehacer';

  @override
  String get inkClear => 'Borrar lienzo';

  @override
  String get inkPreview => 'Vista previa';

  @override
  String get inkEdit => 'Editar dibujo';

  @override
  String get inkHint =>
      'Escribe con el lápiz digital, el dedo o el ratón. La nota se guardará como dibujo.';

  @override
  String get inkError => 'No se pudo abrir el dibujo.';

  @override
  String get inkColor => 'Color del lápiz';

  @override
  String get inkSize => 'Grosor del trazo';

  @override
  String get inkLimit =>
      'Se alcanzó el límite de trazos. Deshaz un trazo o borra el lienzo.';

  @override
  String get mediaVoice => 'Voz';

  @override
  String get mediaInk => 'A mano';

  @override
  String get mediaRemove => 'Quitar adjunto';

  @override
  String get mediaRemoveHint => 'Las demás notas se conservarán.';

  @override
  String get mediaOpenError =>
      'No se pudo abrir el archivo adjunto. Vuelve a intentarlo.';

  @override
  String get mediaMicUsage =>
      'Denoti usa el micrófono para grabar notas de voz y adjuntarlas a tu día. Sincronizar el audio requiere un permiso aparte.';

  @override
  String get voicePlaying => 'Reproduciendo';

  @override
  String get journalPromptTitle => 'Recordatorios del diario';

  @override
  String get journalPromptQuestion =>
      '¿Cuándo quieres que te recordemos escribir?';

  @override
  String get journalPromptBody =>
      '¿Cómo te ha ido hoy? Es hora de escribir una nota.';

  @override
  String get journalMorning => 'Mañana';

  @override
  String get journalNoon => 'Mediodía';

  @override
  String get journalEvening => 'Noche';

  @override
  String get journalCustomTime => 'Hora personalizada';

  @override
  String get journalWeekdays => 'Días de la semana';

  @override
  String get journalChooseDay => 'Elige al menos un día de la semana.';

  @override
  String get journalSkipSaved =>
      'Dejar de avisar al guardar la entrada del día';

  @override
  String get journalSameTime =>
      'Si dos horas coinciden, recibirás una sola notificación.';

  @override
  String get journalCustomHint =>
      'Puedes combinar una hora personalizada con otros recordatorios.';

  @override
  String get journalChooseTime => 'Elige la hora y los minutos.';

  @override
  String get journalPermissionHint =>
      'Permite las notificaciones de Denoti para recibir recordatorios.';

  @override
  String get journalTimeHint => 'Puedes elegir varias opciones.';

  @override
  String get journalChooseSlot => 'Elige una hora para el recordatorio.';

  @override
  String get journalSavedToday => 'Ya se ha guardado la entrada de hoy.';

  @override
  String get journalOtherReminders => 'Otros recordatorios';

  @override
  String get goalsTitle => 'Mis objetivos';

  @override
  String get goalNew => 'Nuevo objetivo';

  @override
  String get goalCreate => 'Crear objetivo';

  @override
  String get goalName => 'Nombre del objetivo';

  @override
  String get goalArea => 'Área';

  @override
  String get goalRuleTitle => 'Cómo hacer que el día cuente';

  @override
  String get goalNoteRule =>
      'Escribe una nota en el área elegida. Solo cuenta una entrada al día.';

  @override
  String get goalWalkRule =>
      'En «Ejercicio», selecciona «Paseo» e indica la duración.';

  @override
  String get goalNoteDays => 'Días con una nota';

  @override
  String get goalWalkFrom => 'Paseos de al menos';

  @override
  String get goalPrefs => '¿Qué te gusta?';

  @override
  String get goalPark => 'Parque';

  @override
  String get goalMusic => 'Música';

  @override
  String get goalFriends => 'Amigos';

  @override
  String get goalPrefsHint =>
      'Estos gustos nos ayudan a elegir tus sugerencias.';

  @override
  String get goalRemindDays => 'Días de recordatorio';

  @override
  String get goalRemindHint => 'Puedes avanzar cualquier día de la semana.';

  @override
  String get goalAlertBody => 'Es hora de dar un paso hacia tu objetivo.';

  @override
  String get goalEnd => 'Finalizar objetivo';

  @override
  String get goalEndHint =>
      'Dejarás de recibir recordatorios. Tu progreso de esta semana y de las anteriores se guardará en el historial.';

  @override
  String get goalEnded => 'Objetivo finalizado';

  @override
  String get goalAdded => 'Objetivo añadido';

  @override
  String get goalThisWeek => 'Esta semana';

  @override
  String get goalLastWeek => 'Semana pasada';

  @override
  String get goalEmpty => 'Aún no hay objetivos activos';

  @override
  String get goalEmptyHint =>
      'Elige un área y decide cuántos días a la semana quieres dedicarle.';

  @override
  String get goalNoAreas =>
      'Para crear un objetivo, añade o activa un área en Ajustes.';

  @override
  String get goalIdea => 'Idea para un nuevo objetivo';

  @override
  String get goalWorkHint => 'Anota lo que has conseguido hoy.';

  @override
  String get goalParkHint => 'Recorre un camino que conozcas en el parque.';

  @override
  String get goalMusicHint => 'Pon tu música favorita mientras paseas.';

  @override
  String get goalFriendsHint => 'Invita a tus amigos a dar un paseo.';

  @override
  String get goalCounted => 'Entradas que cuentan';

  @override
  String get goalNoEntries => 'Todavía no hay entradas que cuenten';

  @override
  String get goalReward => 'Tu recompensa';

  @override
  String get goalRewardItems => 'Tema «Amanecer» y sonido «Olas»';

  @override
  String get goalRewardHint =>
      'Se ha guardado tu recompensa por alcanzar el objetivo. Las opciones de personalización estarán disponibles más adelante.';

  @override
  String get goalArchived => 'Las semanas anteriores solo se pueden consultar.';

  @override
  String get goalHistoryEmpty => 'No hubo objetivos la semana pasada';

  @override
  String get goalInactive =>
      'El área está oculta. Los recordatorios están en pausa.';

  @override
  String get goalProgressTitle => 'Progreso del objetivo';

  @override
  String get goalOpenEntry => 'Abrir entrada';

  @override
  String get goalCountedToday => 'El día de hoy ya cuenta';

  @override
  String get calendarFirstTitle => 'Aquí aparecerán tus entradas';

  @override
  String get calendarFirstHint =>
      'Escribe tu primera entrada para encontrarla después por fecha.';

  @override
  String get calendarFirstAction => 'Crear la primera entrada';

  @override
  String get calendarNoMatches =>
      'No hay entradas de esta área en el mes seleccionado.';

  @override
  String get calendarClearFilter => 'Mostrar todas las áreas';

  @override
  String get calendarToday => 'Ir a hoy';

  @override
  String get archiveWeek => 'Estadísticas semanales';

  @override
  String get archiveWeekEmpty => 'No hay entradas esta semana.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Días valorados · $count de $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Has dado 4 o 5 puntos a $count de $total días.';
  }

  @override
  String get statsViewEntries => 'Ver todas las entradas';

  @override
  String get statsBestMonth => 'Mejor mes';

  @override
  String get statsStreak => 'Racha más larga (días)';

  @override
  String get statsUnrated => 'Entradas sin valorar';

  @override
  String get statsRatings => 'Valoraciones';

  @override
  String get statsPrevious => 'Periodo anterior';

  @override
  String get statsNext => 'Periodo siguiente';

  @override
  String get statsCurrent => 'Periodo actual';

  @override
  String get statsPeriod => 'Periodo del resumen';

  @override
  String statsThrough(String date) {
    return 'Hasta el $date incluido';
  }

  @override
  String get statsYearEmpty => 'No hay entradas este año';

  @override
  String get statsSample => 'Ejemplo · Resumen semanal';

  @override
  String get statsStart => '¿Qué te levanta el ánimo?';

  @override
  String get statsHint =>
      'Valora tu día y anota lo que hiciste. En unos días verás cuándo te sentiste mejor.';

  @override
  String get statsChange =>
      'En comparación con los mismos días de la semana anterior';

  @override
  String get statsInsight => 'La semana de un vistazo';

  @override
  String statsPeak(String score) {
    return 'Mejor estado de ánimo · $score de 5';
  }

  @override
  String get statsNoRatings => 'Valora tu estado de ánimo para ver la media.';

  @override
  String get statsFieldSummary => 'Campos adicionales';

  @override
  String get statsAverage => 'Media';

  @override
  String get statsWalks => 'Paseos';

  @override
  String get statsWalkTime => 'Tiempo de paseo';

  @override
  String get statsTimedWalks => 'Paseos con duración registrada';

  @override
  String get statsScaleNote =>
      'Solo se comparan las valoraciones de la misma escala.';

  @override
  String get statsNoAreaScore =>
      'No hay valoraciones de esta área en este periodo.';

  @override
  String get statsRelated => 'Entradas relacionadas';

  @override
  String get statsWalkMood => 'Paseos y estado de ánimo';

  @override
  String get statsWithWalk => 'Paseo marcado';

  @override
  String get statsNoWalkMark => 'Sin paseo marcado';

  @override
  String get statsWalkMissing =>
      'Para comparar, valora tu estado de ánimo en días con y sin un paseo marcado.';

  @override
  String get statsWalkCaution =>
      'Una semana es poco para sacar conclusiones. Quizá también diste paseos otros días sin marcarlos.';

  @override
  String get statsLocalTip => 'Según tus entradas · En este dispositivo';

  @override
  String statsWalkIdea(String minutes) {
    return '¿Qué tal un paseo de $minutes minutos? Valora tu estado de ánimo al volver.';
  }

  @override
  String get statsWalkPlan => 'Ver el plan de paseos';

  @override
  String get statsCreateWalk => 'Planificar un paseo';

  @override
  String get statsEnableSport =>
      'Activa el área «Ejercicio» para planificar un paseo.';

  @override
  String get statsWalkDiff => 'Diferencia entre las medias de ánimo';

  @override
  String get statsRatedDays => 'Días con valoración';

  @override
  String get statsWalkDays => 'Días con un paseo marcado';

  @override
  String get statsLowest => 'Valoración de ánimo más baja';

  @override
  String get planWhenAlert => 'Cuándo avisarme';

  @override
  String get planAlertPast => 'Ya pasó la hora del recordatorio.';

  @override
  String get planAlertMissing =>
      'Esa hora no existe ese día debido al cambio de hora.';

  @override
  String get planAlertNone =>
      'No hay notificaciones pendientes para esta tarea.';

  @override
  String get planAlertSkip => '¿Guardar sin notificación?';

  @override
  String get planAlertLater => 'Solo se programarán los recordatorios futuros.';

  @override
  String get planAlertFull =>
      'La cola de notificaciones está llena. Abre Denoti cuando se acerque la fecha de la tarea para actualizar la programación.';

  @override
  String get planSaved => 'Tarea guardada';

  @override
  String get planAlertScheduled => 'Notificación programada';

  @override
  String get planAlertNotSet => 'Notificación sin programar';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes minutos antes';
  }

  @override
  String get planHourBefore => '1 hora antes';

  @override
  String get repeatReminderMonth =>
      'Si el mes no tiene el día elegido, el recordatorio pasa al último día del mes. Las siguientes fechas no cambian.';

  @override
  String get repeatAlarmMonth =>
      'Si el mes no tiene el día elegido, la alarma suena el último día del mes. Las siguientes fechas no cambian.';

  @override
  String get repeatTaskCount =>
      'Cada tarea programada cuenta una vez, incluso si la omites.';

  @override
  String get repeatReminderCount =>
      'Cada hora de aviso cuenta por separado. Pausar el recordatorio no amplía el plazo.';

  @override
  String get repeatAlarmCount =>
      'Cada alarma programada cuenta una vez. Posponerla no añade otra repetición.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Avisos al día – $times · Días programados – $days';
  }

  @override
  String get repeatLastAlert => 'Última notificación';

  @override
  String get repeatLastAlarm => 'Última alarma';

  @override
  String get soundRemoveFailed =>
      'No se pudo eliminar el sonido. Inténtalo de nuevo.';

  @override
  String get soundFromArea => 'Sonido del área';

  @override
  String get soundFromGroup => 'Sonido del grupo';

  @override
  String get soundForReminder => 'Para este recordatorio';

  @override
  String get scheduleStartHint => 'La programación empieza este día.';

  @override
  String get scheduleEndTitle => 'Fecha de fin';

  @override
  String get scheduleEndHint => 'Este día se incluye en la programación.';

  @override
  String get scheduleChooseEnd => 'Elige una fecha';

  @override
  String scheduleTaskAt(String time) {
    return 'Tarea · $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Elige una fecha de inicio igual o anterior a la fecha de fin.';

  @override
  String get notesAllTab => 'Todas';

  @override
  String get notesFolders => 'Carpetas';

  @override
  String get notesFolder => 'Carpeta';

  @override
  String get notesFolderName => 'Nombre de la carpeta';

  @override
  String get notesUnfiled => 'Sin carpeta';

  @override
  String get notesMyFolders => 'Mis carpetas';

  @override
  String get notesByDate => 'Por fecha';

  @override
  String get notesNewFolder => 'Nueva carpeta';

  @override
  String get notesEditFolder => 'Editar carpeta';

  @override
  String get notesFolderColor => 'Color de carpeta';

  @override
  String get notesMoveFolder => 'Mover carpeta';

  @override
  String get notesMove => 'Mover a carpeta';

  @override
  String get notesDeleteFolder => '¿Eliminar carpeta?';

  @override
  String get notesDeleteFolderHint =>
      'Las notas pasarán a «Sin carpeta». Las subcarpetas subirán un nivel.';

  @override
  String get notesSorting => 'Orden';

  @override
  String get notesSortName => 'Por nombre';

  @override
  String get notesSortChanged => 'Modificación';

  @override
  String get notesSortNew => 'Más recientes primero';

  @override
  String get notesSortOld => 'Más antiguas primero';

  @override
  String get notesSortManual => 'Orden personal';

  @override
  String get notesFolderSearch => 'Buscar carpetas';

  @override
  String get notesEmptyFolder => 'Carpeta vacía';

  @override
  String get notesSubfolders => 'Subcarpetas';

  @override
  String get notesLinkDay => 'Vincular a un día';

  @override
  String get notesCreate => 'Crear nota';

  @override
  String get notesEmptyTitle => 'Anota tu primer pensamiento';

  @override
  String get notesEmptyBody => 'Empieza con unas palabras.';

  @override
  String get notesSearch => 'Buscar en las notas';

  @override
  String get notesPinned => 'Fijadas';

  @override
  String get notesRecent => 'Recientes';

  @override
  String get notesResults => 'Resultados de búsqueda';

  @override
  String get notesNoResults => 'No se encontraron notas';

  @override
  String get notesClearSearch => 'Borrar búsqueda';

  @override
  String get notesTitle => 'Título';

  @override
  String get notesBody => 'Escribe lo que piensas…';

  @override
  String get notesSaving => 'Guardando…';

  @override
  String get notesSaveError =>
      'No se pudo guardar la nota. Tu texto sigue en el editor.';

  @override
  String get notesPin => 'Fijar nota';

  @override
  String get notesUnpin => 'Desfijar nota';

  @override
  String get notesDelete => 'Eliminar nota';

  @override
  String get notesDeleteTitle => '¿Eliminar esta nota?';

  @override
  String get notesDeleteBody =>
      'Se eliminarán la nota y sus vínculos. Tu diario y tus tareas no cambiarán.';

  @override
  String get notesActionError =>
      'No se pudieron actualizar las notas. Inténtalo de nuevo.';

  @override
  String get notesEmptyError => 'Añade un título o texto para guardar la nota.';

  @override
  String get notesEdit => 'Editar nota';

  @override
  String get noteLink => 'Vincular';

  @override
  String get noteLinkTitle => 'Vincular nota';

  @override
  String get noteLinkHint => 'Puedes añadir varios vínculos.';

  @override
  String get noteUnlink => 'Desvincular';

  @override
  String get noteLinkTask => 'Elegir tarea';

  @override
  String get noteLinkArea => 'Elegir área';

  @override
  String get noteLinkDay => 'Elegir día';

  @override
  String get noteLinkSeries => 'Toda la serie';

  @override
  String get noteLinkOnce => 'Solo esta vez';

  @override
  String get noteLinkDayHint =>
      'Vincular un día no cambia su puntuación ni las estadísticas.';

  @override
  String get noteLinkNoResults => 'Sin resultados';

  @override
  String get notesForDay => 'Notas del día';

  @override
  String get notesAll => 'Todas las notas';

  @override
  String get notesLinkExisting => 'Vincular nota existente';

  @override
  String get notesNoneForDay => 'Aún no hay notas para este día';

  @override
  String get notesLinkEmpty => 'No hay más notas para vincular';

  @override
  String get notesUnlinkDayHint =>
      'La nota seguirá en la lista y conservará sus demás vínculos.';

  @override
  String get notesForDayFilter => 'Este día';

  @override
  String get notesForArea => 'Notas del área';

  @override
  String get notesAllInArea => 'Todas del área';

  @override
  String notesOnDate(String date) {
    return 'Del $date';
  }

  @override
  String get notesNoneForArea => 'Aún no hay notas en esta área';

  @override
  String get notesNoneForAreaDay =>
      'No hay notas en esta área para el día seleccionado';

  @override
  String get notesUnlinkAreaHint =>
      'La nota y sus demás vínculos se conservarán.';

  @override
  String get notesInactiveArea =>
      'Esta área se ha ocultado o eliminado. Recupérala en «Mi día» para vincular notas.';

  @override
  String get notesCreateHere => 'Crear aquí';

  @override
  String get notesNoActiveAreas =>
      'Añade un área en «Día» para vincular notas.';

  @override
  String get notesLinkAreaDay =>
      'La nota se vinculará tanto al área como al día seleccionado.';

  @override
  String get notesForTask => 'Notas de la tarea';

  @override
  String get notesThisOccurrence => 'Esta vez';

  @override
  String get notesNoneForTask => 'Aún no hay notas para esta tarea';

  @override
  String get notesNoneForOccurrence => 'Aún no hay notas para esta repetición';

  @override
  String get notesNoneForSeries =>
      'Aún no hay notas vinculadas a toda la serie';

  @override
  String get notesUnlinkTaskHint =>
      'La nota y sus demás vínculos se conservarán.';

  @override
  String get notesUnlinkSeriesHint =>
      'La nota dejará de aplicarse a toda la serie. Se conservarán los vínculos con repeticiones individuales.';

  @override
  String get notesAttachSeriesHint =>
      'La nota estará disponible en todas las repeticiones de esta tarea.';

  @override
  String get notesAttachOccurrenceHint =>
      'La nota se vinculará solo a esta repetición.';

  @override
  String get notesTaskUnavailable => 'Esta repetición ya no está disponible.';

  @override
  String get notesTaskCalendarHint =>
      'Elige un día en el que esté programada la tarea.';

  @override
  String get notesTextMode => 'Texto';

  @override
  String get notesReadMode => 'Leer';

  @override
  String get notesFormatting => 'Formato';

  @override
  String get notesPlain => 'Sin formato';

  @override
  String get notesHeading => 'Encabezado';

  @override
  String get notesBold => 'Negrita';

  @override
  String get notesItalic => 'Cursiva';

  @override
  String get notesBullets => 'Lista con viñetas';

  @override
  String get notesNumbered => 'Lista numerada';

  @override
  String get notesChecklist => 'Lista de verificación';

  @override
  String get notesQuote => 'Cita';

  @override
  String get notesCode => 'Código';

  @override
  String get notesStrike => 'Tachado';

  @override
  String get notesLargerText => 'Ampliar texto';

  @override
  String get notesNormalText => 'Tamaño de texto normal';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get notesUndo => 'Deshacer';

  @override
  String get notesRedo => 'Rehacer';

  @override
  String get notesImportFile => 'Importar .md';

  @override
  String get notesExportFile => 'Guardar .md';

  @override
  String get notesFilePreview => 'Solo lectura';

  @override
  String get notesFileCopyHint =>
      'Denoti añadirá una copia. El archivo original no cambiará.';

  @override
  String get notesFileAdd => 'Añadir a notas';

  @override
  String get notesFileInvalid =>
      'Elige un archivo de texto .md o .markdown con codificación UTF-8.';

  @override
  String get notesFileTooLarge => 'Elige un archivo de hasta 2 MB.';

  @override
  String get notesFileEmpty => 'El archivo no contiene texto.';

  @override
  String get notesFileReadError => 'No se pudo leer el archivo.';

  @override
  String get notesFileChooseAnother => 'Elegir otro archivo';

  @override
  String get notesFileWriteError =>
      'No se pudo guardar el archivo. Elige otra ubicación o vuelve a intentarlo.';

  @override
  String get notesFileSaved => 'Archivo guardado';

  @override
  String get notesFileExportTitle => 'Guardar como archivo';

  @override
  String get notesFileExportHint =>
      'El archivo solo incluirá el título y el texto. Los vínculos quedarán en Denoti. La contraseña de la aplicación no protegerá el archivo.';

  @override
  String get notesFileBack => 'Volver a la nota';

  @override
  String get notesFileName => 'Nombre del archivo';

  @override
  String get notesFileDuplicate =>
      'Esta nota ya existe. Si continúas, se creará otra copia.';

  @override
  String get notesFileUnsupported =>
      'No se pueden elegir archivos en este dispositivo.';

  @override
  String get hideKeyboard => 'Ocultar teclado';

  @override
  String get localDevice => 'Entradas solo en este dispositivo';

  @override
  String get settingsDevice => 'En este dispositivo';

  @override
  String get storagePrivacy =>
      'Las entradas se guardan en este dispositivo. Con tu permiso, Denoti sincroniza los cambios entre dispositivos verificados con cifrado de extremo a extremo. El servidor los elimina cuando se confirma que se guardaron o, como máximo, a los 30 días.';

  @override
  String get welcomeTasksDetail => 'Tareas puntuales y recurrentes.';

  @override
  String get subtaskList => 'Subtareas';

  @override
  String get subtaskAdd => 'Añadir subtarea';

  @override
  String get subtaskEdit => 'Editar subtarea';

  @override
  String get subtaskDetails => 'Descripción';

  @override
  String get subtaskClose => 'Completar subtarea';

  @override
  String get subtaskRemoved => 'Subtarea completada';

  @override
  String get areaCloseToday => 'Marcar como completada este día';

  @override
  String get areaReopenToday => 'Desmarcar como completada';

  @override
  String get areaClosedToday => 'Área completada este día';

  @override
  String get areaUndo => 'Deshacer';

  @override
  String get timerNotifications => 'Notificaciones del temporizador';

  @override
  String get timerLockScreen => 'Mostrar en la pantalla de bloqueo';

  @override
  String get timerLockDenied =>
      'Permite las actividades en directo de Denoti en los ajustes del iPhone.';

  @override
  String get timerLockFailed =>
      'No se pudo mostrar el temporizador en la pantalla de bloqueo.';

  @override
  String get timerNextTask => 'Siguiente';

  @override
  String get timerPause => 'Pausar';

  @override
  String get timerResume => 'Reanudar';

  @override
  String get timerEndedBody =>
      'Se acabó el tiempo. Revisa el temporizador en Denoti.';

  @override
  String get buildLabel => 'Compilación';

  @override
  String get workTimer => 'Temporizador';

  @override
  String get workEndTime => 'Hora de fin';

  @override
  String get workTimerReset => 'Reiniciar temporizador';

  @override
  String get workTimerResetHint =>
      'Se restablecerán el temporizador y el tiempo acumulado.';

  @override
  String get workTimerExpired => 'Se acabó el tiempo';

  @override
  String get workTimerAlert => 'Avisar al terminar';

  @override
  String get workTimerRunning => 'En marcha';

  @override
  String get subtaskClearConfirm =>
      '¿Completar la tarea y conservar sus subtareas?';

  @override
  String get workScheduleConfirm =>
      'Al cambiar la programación, se eliminarán algunas repeticiones junto con sus temporizadores y subtareas. ¿Guardar los cambios?';

  @override
  String get healthIntegrations => 'Integraciones';

  @override
  String get healthAutoImport => 'Añadir al diario automáticamente';

  @override
  String get healthAutoHint =>
      'La duración del sueño y el tipo y la duración de cada entrenamiento se actualizan automáticamente, incluso para días anteriores. Si activas la sincronización, estos datos se envían a tus dispositivos de confianza.';

  @override
  String get healthAutoRemove =>
      '¿Eliminar del diario y de los dispositivos sincronizados los totales automáticos de las categorías desactivadas? Se conservarán las entradas manuales.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Entrenamientos';

  @override
  String get healthHint =>
      'Consulta los datos seleccionados en este iPhone. Denoti no los guarda en tu diario ni los envía a ningún servidor.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'En Salud, ve a tu perfil → Apps y servicios → Connect. Permite que Connect registre el sueño y los entrenamientos. Mantén Garmin Connect abierto mientras sincronizas el reloj. En Denoti, permite la lectura de los datos que elijas.';

  @override
  String get healthSourceReview =>
      'Vuelve a Denoti. La vista previa abierta se actualizará automáticamente. Si dos fuentes muestran el mismo entrenamiento, añádelo solo una vez.';

  @override
  String get healthSources => 'Fuentes de datos';

  @override
  String get healthSourceSetup => 'Cómo conectar apps';

  @override
  String get healthStravaGuide =>
      'En Strava, ve a Tú → Ajustes → Gestionar apps y dispositivos → Health. Toca «+» → «Connect», permite que Strava registre los entrenamientos y activa «Send to Health».';

  @override
  String get healthPolarGuide =>
      'En Polar Flow, ve a Más → Ajustes generales y activa Apple Health. Permite que Polar Flow registre el sueño y los entrenamientos. Si no aparecen datos, toca «Sincronizar ahora».';

  @override
  String get healthOuraGuide =>
      'En el menú de Oura, ve a Ajustes → Compartir datos → Apple Health y activa «Connect to Health». Permite que Oura registre los entrenamientos y el sueño con sus fases. Los anillos Gen3 y posteriores requieren una suscripción activa a Oura.';

  @override
  String get healthSleepStages => 'Fases del sueño';

  @override
  String get healthSleepCore => 'Sueño ligero';

  @override
  String get healthSleepDeep => 'Sueño profundo';

  @override
  String get healthSleepREM => 'Sueño REM';

  @override
  String get healthSleepUnspecified => 'Fase sin especificar';

  @override
  String get healthAllSources => 'Todas las fuentes';

  @override
  String get healthWorkoutDuplicate =>
      'Es posible que varias fuentes hayan registrado el mismo entrenamiento. Elige el registro que quieres añadir.';

  @override
  String get healthRead => 'Solicitar acceso y ver datos';

  @override
  String get healthUnavailable =>
      'Salud de Apple no está disponible en este dispositivo.';

  @override
  String get healthEmpty => 'No hay registros disponibles';

  @override
  String get healthHelp =>
      'Comprueba el acceso de Denoti en Salud → Perfil → Apps. Puedes seguir introduciendo datos manualmente.';

  @override
  String get healthError =>
      'No se pudieron leer los datos. Inténtalo de nuevo.';

  @override
  String get healthCancelled => 'Solicitud cancelada.';

  @override
  String get healthSleepWindow =>
      'El sueño nocturno cuenta para el día en que te despiertas. Puedes añadir las siestas por separado.';

  @override
  String get healthOverlap =>
      'Los entrenamientos que se solapan se excluyen del total.';

  @override
  String get healthWalking => 'Caminata';

  @override
  String get healthRunning => 'Carrera';

  @override
  String get healthCycling => 'Ciclismo';

  @override
  String get healthSwimming => 'Natación';

  @override
  String get healthOtherWorkout => 'Otro entrenamiento';

  @override
  String get healthTotal => 'Total';

  @override
  String get healthPreview => 'Vista previa';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Entrenamiento de fuerza';

  @override
  String get healthHiking => 'Senderismo';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthHiit => 'Intervalos de alta intensidad';

  @override
  String get healthElliptical => 'Elíptica';

  @override
  String get healthRowing => 'Remo';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Añadir al día';

  @override
  String get healthSkip => 'Omitir';

  @override
  String get healthAdded => 'Añadido al día';

  @override
  String get healthSkipped => 'Omitido';

  @override
  String get healthKeep => 'Conservar el registro manual';

  @override
  String get healthSeparate => 'Contar por separado';

  @override
  String get healthConflict => '¿Ya se ha contado?';

  @override
  String get healthConflictHint =>
      'Si es otro entrenamiento, cuéntalo por separado. Tu registro y el temporizador no cambiarán.';

  @override
  String get healthManual => 'Registro manual';

  @override
  String get healthReplace =>
      '¿Reemplazar el entrenamiento que coincide en el tiempo?';

  @override
  String get healthReplaceHint =>
      'Solo se incluirá en el total el entrenamiento seleccionado.';

  @override
  String get healthShowSport => 'Mostrar «Ejercicio» en «Mi día»';

  @override
  String get healthClear => 'Borrar las selecciones de entrenamientos';

  @override
  String get healthClearHint =>
      '¿Borrar todas las selecciones guardadas para este diario en este iPhone? Los datos de Salud y los registros manuales no cambiarán.';

  @override
  String get healthMissing =>
      'Algunos entrenamientos confirmados no están disponibles. Revisa tus registros y permisos en la app Salud.';

  @override
  String get healthClearDay => 'Borrar la selección de este día';

  @override
  String get healthClearDayHint =>
      '¿Borrar la selección de entrenamientos de este día en este iPhone? Los registros manuales y los datos de Salud no cambiarán.';

  @override
  String get healthWorkoutHint =>
      'En este iPhone, solo aparecen en «Ejercicio» los entrenamientos confirmados. Tus datos de salud nunca se envían al servidor.';

  @override
  String get healthFrom => 'De Salud de Apple';

  @override
  String get healthReview => 'Revisar entrenamientos';

  @override
  String get healthNight => 'Sueño nocturno';

  @override
  String get healthNap => 'Siesta';

  @override
  String get healthReviewSleep => 'Revisar sueño';

  @override
  String get healthSleepHint =>
      'En «Sueño» solo aparecen los registros confirmados en este iPhone. Los datos se quedan en el dispositivo.';

  @override
  String get healthSleepManual =>
      'Ya hay un registro manual. Puedes conservarlo o mostrar el sueño de Apple Health por separado. El tiempo solo se contará una vez.';

  @override
  String get healthSleepSeparate => 'Mostrar por separado';

  @override
  String get healthSleepOverlap =>
      'Elige una fuente para cada periodo de sueño.';

  @override
  String get healthSleepReplace =>
      '¿Cambiar la fuente seleccionada para este periodo de sueño?';

  @override
  String get healthShowSleep => 'Mostrar «Sueño» en «Mi día»';

  @override
  String get healthSleepMissing =>
      'Algunos registros de sueño no están disponibles. Revisa los registros y los permisos en la app Salud.';

  @override
  String get healthClearSleep => 'Borrar selección de sueño';

  @override
  String get healthClearSleepDay => 'Borrar selección de sueño de este día';

  @override
  String get healthClearSleepHint =>
      '¿Borrar la selección de sueño de este diario en este iPhone? Los registros manuales y los datos de Salud no cambiarán.';

  @override
  String get healthClearSleepDayHint =>
      '¿Borrar la selección de sueño de este día? Los registros manuales y los datos de Salud no cambiarán.';

  @override
  String get healthAsNap => 'Marcar como siesta';

  @override
  String get healthAsNight => 'Marcar como sueño nocturno';
}
