// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class StringsFr extends Strings {
  StringsFr([String locale = 'fr']) : super(locale);

  @override
  String get welcomeTitle => 'Qu’est-ce qui\négaye ta journée ?';

  @override
  String get welcomeBody =>
      'Note ton humeur et ce qui s’est passé. Dans une semaine, tu verras quels jours tu te sentais mieux et ce qu’ils avaient en commun.';

  @override
  String get localPhone => 'Ton journal reste sur ton téléphone';

  @override
  String get localMac => 'Ton journal reste sur ton Mac';

  @override
  String get localDetail => 'Ton journal est gratuit, sans inscription.';

  @override
  String get sync => 'Synchronisation entre appareils';

  @override
  String get syncDetail => 'Bientôt · 5 \$ US par mois';

  @override
  String get start => 'Commencer';

  @override
  String get storage => 'Stockage des données';

  @override
  String get close => 'Fermer';

  @override
  String get macFree => 'Sur ton Mac · Gratuit';

  @override
  String get phoneFree => 'Sur ton téléphone · Gratuit';

  @override
  String get offline =>
      'Tu peux écrire hors ligne. Tes entrées sont enregistrées sur cet appareil.';

  @override
  String get comingPrice => 'Bientôt · 5 \$ US par mois';

  @override
  String get planDetails =>
      'Seule la synchronisation de ton journal entre appareils nécessitera un abonnement.';

  @override
  String get goJournal => 'Ouvrir le journal';

  @override
  String get day => 'Jour';

  @override
  String get calendar => 'Calendrier';

  @override
  String get stats => 'Statistiques';

  @override
  String get settings => 'Réglages';

  @override
  String get myDay => 'Ma journée';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get yesterday => 'Hier';

  @override
  String get moodTitle => 'Comment s’est passée ta journée ?';

  @override
  String get mood1 => 'Très mal';

  @override
  String get mood2 => 'Mal';

  @override
  String get mood3 => 'Ça va';

  @override
  String get mood4 => 'Bien';

  @override
  String get mood5 => 'Super';

  @override
  String get note => 'Ma note';

  @override
  String get noteHint => 'Que retiens-tu de cette journée ?';

  @override
  String get save => 'Enregistrer';

  @override
  String get saved => 'Entrée enregistrée';

  @override
  String get saveError => 'Échec de l’enregistrement. Réessaie.';

  @override
  String get readError =>
      'Impossible de lire tes entrées. Elles sont toujours sur cet appareil.';

  @override
  String get retry => 'Réessayer';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Langue du système';

  @override
  String get searchLanguage => 'Rechercher une langue';

  @override
  String get noResults => 'Aucune langue trouvée';

  @override
  String get preferences => 'Préférences';

  @override
  String get localOnly => 'Sur cet appareil uniquement';

  @override
  String get monthEmpty => 'Aucune entrée ce mois-ci';

  @override
  String get weekEmpty =>
      'Enregistre ta première entrée pour voir tes statistiques.';

  @override
  String get entries => 'Entrées';

  @override
  String get lastWeek => '7 derniers jours';

  @override
  String get averageMood => 'Humeur moyenne';

  @override
  String get mood => 'Humeur';

  @override
  String get notes => 'Notes';

  @override
  String get noEntry => 'Aucune entrée pour ce jour';

  @override
  String get editDay => 'Ouvrir dans « Jour »';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get dataInfo => 'Ton journal';

  @override
  String get recentEntries => 'Entrées récentes';

  @override
  String get back => 'Retour';

  @override
  String get noMood => 'Humeur non indiquée';

  @override
  String get editLanguage => 'Changer de langue';

  @override
  String get migrationWarning =>
      'Certaines anciennes entrées n’ont pas pu être importées. Les originaux sont toujours sur cet appareil.';

  @override
  String get done => 'Terminé';
}
