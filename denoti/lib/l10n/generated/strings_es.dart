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
  String get welcomeBody =>
      'Anota cómo te sientes y qué pasó. En una semana verás qué días te sentiste mejor y qué tenían en común.';

  @override
  String get localPhone => 'Tu diario se queda en tu teléfono';

  @override
  String get localMac => 'Tu diario se queda en tu Mac';

  @override
  String get localDetail => 'Diario gratis y sin registro.';

  @override
  String get sync => 'Sincronización entre dispositivos';

  @override
  String get syncDetail => 'Próximamente · 5 USD al mes';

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
  String get stats => 'Estadísticas';

  @override
  String get settings => 'Ajustes';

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
  String get saved => 'Entrada guardada';

  @override
  String get saveError => 'No se pudo guardar. Vuelve a intentarlo.';

  @override
  String get readError =>
      'No se pudieron leer tus entradas. Siguen en este dispositivo.';

  @override
  String get retry => 'Reintentar';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del sistema';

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
  String get weekEmpty =>
      'Guarda tu primera entrada para ver tus estadísticas.';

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
}
