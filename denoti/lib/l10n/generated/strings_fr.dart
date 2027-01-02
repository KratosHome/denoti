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
  String get welcomeJournal => 'Humeur et notes';

  @override
  String get welcomeJournalDetail => 'Évalue travail, sport et relations.';

  @override
  String get welcomePlans => 'Plans récurrents';

  @override
  String get welcomePlansDetail => 'Tâches, rappels et alarmes.';

  @override
  String get welcomeStats => 'Statistiques et calendrier';

  @override
  String get welcomeStatsDetail => 'Quels jours étais-tu de meilleure humeur ?';

  @override
  String get localPhone => 'Ton journal reste sur ton téléphone';

  @override
  String get localMac => 'Ton journal reste sur ton Mac';

  @override
  String get localDetail => 'Gratuit, sans inscription.';

  @override
  String get sync => 'Synchronisation entre appareils';

  @override
  String get syncDetail => 'Bientôt · 5 \$ US par mois';

  @override
  String get syncPrivacy =>
      'Le serveur conserve les modifications chiffrées jusqu’à leur livraison, pendant 30 jours maximum.';

  @override
  String get syncOnlineOnly =>
      'Les deux appareils doivent être en ligne en même temps. Les modifications restent sur l’appareil où tu les as faites jusqu’à ce que l’autre confirme leur réception.';

  @override
  String get syncConsentRequired =>
      'La livraison différée nécessite à nouveau votre accord.';

  @override
  String get syncQueueConsent => 'Activer la livraison différée';

  @override
  String get syncQueueTerms =>
      'À l’ouverture, Denoti reçoit automatiquement les modifications, même si l’autre appareil est hors ligne. La synchronisation utilise le chiffrement de bout en bout. La désactiver interrompt les transferts. Le serveur supprime les modifications déjà reçues dès que l’appareil destinataire confirme leur enregistrement, au plus tard après 30 jours.';

  @override
  String get authTitle => 'Compte';

  @override
  String get authLocal => 'Mode local';

  @override
  String get authLocalInfo =>
      'À la connexion, Denoti synchronise automatiquement l’historique, les modifications et les suppressions entre les appareils du même compte pour les catégories sélectionnées sur les deux. Si tu actives les catégories concernées, cela inclut les valeurs quotidiennes du compteur et les liens des tâches avec « Relations ».';

  @override
  String get authUnavailable =>
      'La connexion n’est pas encore configurée dans cette version.';

  @override
  String get authSignIn => 'Se connecter sans mot de passe Denoti';

  @override
  String get authEnter => 'Se connecter à Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Se connecter avec $provider';
  }

  @override
  String get authConnected => 'Connexion réussie';

  @override
  String get authMethods => 'Méthodes de connexion';

  @override
  String get authCode => 'Code à usage unique';

  @override
  String get authCodeHint =>
      'Copie le code de 12 caractères sur la page Denoti dans ton navigateur et colle-le ici dans les 2 minutes.';

  @override
  String get authCodeInvalid =>
      'Ce code est incorrect ou a expiré. Relance la connexion.';

  @override
  String get authLink => 'Ajouter une méthode de connexion';

  @override
  String get authConfirmLink =>
      'Ajouter cette méthode de connexion au profil actuel ? Utilise uniquement ton propre compte.';

  @override
  String get authConflict =>
      'Cette méthode de connexion est déjà liée à un autre profil ou a déjà été ajoutée.';

  @override
  String get authError => 'Impossible de se connecter. Réessaie.';

  @override
  String get authSignOut => 'Se déconnecter';

  @override
  String get authSessionEnded => 'Ta session a pris fin. Reconnecte-toi.';

  @override
  String get authSignOutError =>
      'Impossible de fermer la session sur le serveur. Vérifie ta connexion et réessaie.';

  @override
  String get trustTitle => 'Appareils de confiance';

  @override
  String get trustStart => 'Réessayer la connexion';

  @override
  String get trustHere => 'Cet appareil';

  @override
  String get trustReady => 'Approuvé';

  @override
  String get trustRefresh => 'Actualiser la liste';

  @override
  String get trustRevoke => 'Révoquer l’accès';

  @override
  String get trustRevokeHint =>
      'La session sera fermée sur cet appareil. Ses entrées locales seront conservées. Pour le reconnecter, ouvrez une nouvelle session sur cet appareil.';

  @override
  String get trustReset => 'Changer la clé de l’appareil';

  @override
  String get trustResetHint =>
      'La clé actuelle sera supprimée et la session prendra fin. Reconnecte-toi pour créer une nouvelle clé.';

  @override
  String get trustDelete => 'Supprimer le profil';

  @override
  String get trustDeleteHint =>
      'Ton profil, tes méthodes de connexion et tes sessions sur tous les appareils seront définitivement supprimés. Tes entrées locales seront conservées.';

  @override
  String get trustError =>
      'Impossible de confirmer l’accès. Actualise la liste et réessaie.';

  @override
  String get trustUnlock => 'Autoriser l’accès au trousseau';

  @override
  String get trustUnlockHint =>
      'Pour rétablir la connexion, autorisez Denoti à lire la session enregistrée dans le trousseau macOS. Saisissez le mot de passe uniquement dans la fenêtre du système.';

  @override
  String get syncAwaitingPair =>
      'Connectez-vous au même compte sur un autre appareil. La synchronisation démarrera automatiquement.';

  @override
  String get syncUpdateDevice =>
      'Mettez à jour et ouvrez Denoti sur l’autre appareil.';

  @override
  String get trustVaultError =>
      'Le stockage sécurisé est indisponible. Déverrouille ton appareil et réessaie.';

  @override
  String get trustSignOutHint =>
      'La déconnexion supprimera la clé de cet appareil. Tes entrées locales seront conservées.';

  @override
  String get syncConflicts => 'Modifications incompatibles';

  @override
  String get syncConflictHint =>
      'Choisis la version à conserver. Les autres champs resteront inchangés.';

  @override
  String get syncNoConflicts => 'Tous les conflits sont résolus.';

  @override
  String get syncQueue => 'En attente de livraison';

  @override
  String get syncToSend => 'En attente d’envoi';

  @override
  String get syncOnServer => 'Sur le serveur';

  @override
  String get syncNeedsChoice => 'Choix requis';

  @override
  String get syncCompare => 'Comparer les versions';

  @override
  String get syncDecideLater => 'Décider plus tard';

  @override
  String get syncOtherDevice => 'Autre appareil';

  @override
  String get syncMergeManually => 'Fusionner manuellement';

  @override
  String get syncKeepBoth => 'Garder les deux';

  @override
  String get syncPreview => 'Aperçu';

  @override
  String get syncOriginal => 'Original';

  @override
  String get syncCopy => 'Copie';

  @override
  String get syncLinks => 'Liens';

  @override
  String get syncNoLinks => 'Aucun lien';

  @override
  String get syncChoose => 'Conserver cette version';

  @override
  String get syncRemoved => 'Supprimer l’entrée';

  @override
  String get syncKeep => 'Conserver l’entrée';

  @override
  String get syncCleared => 'Effacer le champ';

  @override
  String get syncLocalVersion => 'Sur cet appareil';

  @override
  String get syncStale => 'L’entrée a changé. Vérifie à nouveau les versions.';

  @override
  String get syncAreaName => 'Nom du domaine';

  @override
  String get syncAreaIcon => 'Icône du domaine';

  @override
  String get syncAreaQuestion => 'Question du domaine';

  @override
  String get syncCounterValue => 'Valeur quotidienne du compteur';

  @override
  String get syncRelationshipLink => 'Lien de la tâche avec « Relations »';

  @override
  String get syncEntry => 'Entrée';

  @override
  String get syncQueueHint =>
      'Les modifications restent en attente sur cet appareil jusqu’à ce que chaque destinataire confirme leur enregistrement. Si la livraison différée est activée, le serveur les conserve sous forme chiffrée pendant 30 jours maximum.';

  @override
  String get syncStart => 'Activer la synchronisation';

  @override
  String get syncScope =>
      'Les appareils vérifiés synchroniseront l’historique enregistré, les nouvelles entrées, les modifications et les suppressions uniquement pour les catégories activées sur les deux appareils. Cela peut inclure les réglages et les valeurs quotidiennes du compteur et les liens des tâches avec « Relations ».';

  @override
  String get syncCategories => 'Catégories à synchroniser';

  @override
  String get syncCategoriesHint =>
      'Ton choix s’applique à cet appareil. Seuls l’historique, les nouvelles entrées, les modifications et les suppressions des catégories activées sur les deux appareils sont synchronisés. Désactiver une catégorie désactive aussi celles qui en dépendent. Les données locales sont conservées. Les pièces jointes s’activent séparément.';

  @override
  String syncRequires(String categories) {
    return 'Active d’abord $categories';
  }

  @override
  String get syncCatDay => 'Humeur et texte du jour';

  @override
  String get syncCatAreas => 'Domaines, champs et ordre';

  @override
  String get syncCatEntries => 'Entrées et évaluations des domaines';

  @override
  String get syncCatPlans => 'Tâches, répétitions et sous-tâches';

  @override
  String get syncCatNotes => 'Notes et liens';

  @override
  String get syncCatTimers => 'Minuteurs';

  @override
  String get syncCatGoals => 'Objectifs et récompenses';

  @override
  String get syncCatReminders => 'Rappels et alertes';

  @override
  String get syncCatAlarms => 'Alarmes';

  @override
  String get syncCatCounter => 'Compteur et valeurs quotidiennes';

  @override
  String get syncCatRelationships => 'Liens des tâches avec « Relations »';

  @override
  String get syncCatRules => 'Règles de durée d’utilisation des apps';

  @override
  String get syncCatPreferences => 'Langue, thème et cartes de statistiques';

  @override
  String get syncAttachments => 'Notes vocales et dessins';

  @override
  String get syncAttachmentsHint =>
      'Active cette option séparément sur les deux appareils compatibles.';

  @override
  String get syncAttachmentsConsent =>
      'Les appareils vérifiés synchroniseront les notes vocales et les dessins de tous les jours enregistrés, y compris les précédents, ainsi que les modifications et suppressions. Les brouillons et fichiers de plus de 5 Mio restent ici. Désactiver cette option conserve les copies enregistrées.';

  @override
  String get syncAttachmentsLarge => 'Fichiers locaux de plus de 5 Mio';

  @override
  String get syncAttachmentKeep => 'Conserver la pièce jointe';

  @override
  String get syncExcluded =>
      'Les notes et autres entrées de « Relations », les données du cycle, les brouillons, les données de santé et les réglages de sécurité restent sur cet appareil. Les notes vocales et les dessins nécessitent un accord distinct.';

  @override
  String get syncWaiting => 'En attente de synchronisation';

  @override
  String get syncSending => 'Envoi des modifications…';

  @override
  String get syncOnline => 'Connecté';

  @override
  String get syncRetrying => 'Nouvel essai automatique';

  @override
  String get syncLastExchange => 'Dernière synchronisation réussie';

  @override
  String get syncNever => 'Aucune synchronisation à ce jour';

  @override
  String get syncQueued => 'Dont sur le serveur';

  @override
  String get syncExpires => 'Prochaine expiration';

  @override
  String get syncNoPackets => 'File d’attente vide';

  @override
  String get syncRecovering => 'Nouvelle vérification';

  @override
  String get syncFailed => 'Échec de la synchronisation';

  @override
  String get syncConnectionError =>
      'Vérifie ta connexion Internet et la disponibilité du serveur.';

  @override
  String get syncLocalError =>
      'Impossible de préparer les modifications sur cet appareil.';

  @override
  String get syncNow => 'Synchroniser maintenant';

  @override
  String get syncServerMissing =>
      'Aucun serveur de synchronisation n’est configuré pour cette version.';

  @override
  String get syncNeedsPeer => 'En attente d’un autre appareil';

  @override
  String get syncWaitingDelivery => 'En attente de confirmation de livraison';

  @override
  String get syncReconcileHint =>
      'Le délai de conservation a expiré. Denoti renverra les dernières modifications.';

  @override
  String get supportTitle => 'Assistance';

  @override
  String get supportWrite => 'Nous écrire';

  @override
  String get supportIntro =>
      'L’équipe Denoti recevra ton message dans une discussion privée sur Telegram.';

  @override
  String get supportTopic => 'Sujet';

  @override
  String get supportBug => 'Bug';

  @override
  String get supportIdea => 'Idée';

  @override
  String get supportQuestion => 'Question';

  @override
  String get supportMessage => 'Message';

  @override
  String get supportHint =>
      'Que s’est-il passé ou que pourrions-nous améliorer ?';

  @override
  String get supportContact => 'Coordonnées pour la réponse';

  @override
  String get supportContactHint => 'E-mail ou @username';

  @override
  String get supportNoContact =>
      'Sans tes coordonnées, nous ne pourrons pas te répondre.';

  @override
  String get supportInvalidContact =>
      'Indique une adresse e-mail valide ou un identifiant Telegram au format @username.';

  @override
  String get supportDevice => 'Inclure la plateforme et la version de l’appli';

  @override
  String get supportPrivacyTitle => 'Ce que nous envoyons';

  @override
  String get supportScreenshotAdd => 'Ajouter une capture';

  @override
  String get supportScreenshot => 'Capture d’écran';

  @override
  String get supportScreenshotPreview => 'Voir la capture';

  @override
  String get supportScreenshotRemove => 'Retirer la capture';

  @override
  String get supportScreenshotError =>
      'Impossible d’ouvrir cette image. Choisis-en une autre.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Avec une capture, le message est limité à $limit caractères. Raccourcis le texte ou retire la capture.';
  }

  @override
  String get supportPrivacy =>
      'Seule la capture sélectionnée est jointe. Masque les mots de passe et les codes d’accès. Les entrées du journal et les rapports d’erreur ne sont pas ajoutés automatiquement.';

  @override
  String get supportSend => 'Envoyer';

  @override
  String get supportSending => 'Envoi en cours…';

  @override
  String get supportSent => 'Message remis';

  @override
  String get supportThanks => 'Merci de nous aider à améliorer Denoti !';

  @override
  String get supportNew => 'Nouveau message';

  @override
  String get supportOffline => 'Hors connexion';

  @override
  String get supportDraftSaved => 'Brouillon enregistré sur cet appareil.';

  @override
  String get supportDraftError =>
      'Impossible d’enregistrer le brouillon sur cet appareil.';

  @override
  String get supportUnknown => 'En attente de confirmation';

  @override
  String get supportUnknownDetail =>
      'La réception du message n’est pas encore confirmée. Vérifie son statut pour éviter un double envoi.';

  @override
  String get supportCheck => 'Vérifier le statut';

  @override
  String get supportLimited => 'Trop de demandes. Réessaie dans une minute.';

  @override
  String get supportDailyLimit =>
      'Tu peux envoyer jusqu’à 5 demandes en 24 heures depuis ce réseau. Réessaie plus tard.';

  @override
  String get supportUnavailable => 'Échec de l’envoi. Réessaie plus tard.';

  @override
  String get supportInvalid => 'Vérifie ton message et tes coordonnées.';

  @override
  String get supportRetry => 'Renvoyer';

  @override
  String get supportNumber => 'Numéro de demande';

  @override
  String get supportReply => 'Nous te répondrons aux coordonnées indiquées.';

  @override
  String get supportTeam => 'Équipe Denoti';

  @override
  String get supportExplain =>
      'Décris un problème ou partage une idée. Aucun abonnement nécessaire.';

  @override
  String get supportRequired => 'Obligatoire';

  @override
  String get supportSyncTitle => 'Si les changements n’apparaissent pas';

  @override
  String get supportSyncOnline =>
      'Connecte les deux appareils à Internet et ouvre Denoti sur chacun.';

  @override
  String get supportSyncAccount =>
      'Vérifie que les deux utilisent le même profil Denoti.';

  @override
  String get supportSyncTrust =>
      'Vérifie que les deux appareils sont de confiance et que la synchronisation des données souhaitées est activée.';

  @override
  String get supportMine => 'Ma demande';

  @override
  String get supportNotProvided => 'Non renseigné';

  @override
  String get supportCheckInfo =>
      'Vérifier le statut ne créera pas de nouvelle demande.';

  @override
  String get supportChecking => 'Vérification…';

  @override
  String get analyticsTitle => 'Analyse technique';

  @override
  String get analyticsLocal =>
      'Denoti calcule les statistiques du journal sur cet appareil.';

  @override
  String get analyticsReport =>
      'Avec ton accord, le serveur de synchronisation de Denoti reçoit uniquement la version de l’appli, la plateforme et la catégorie du résultat de la synchronisation. Les rapports ne contiennent ni entrées du journal ni identifiants.';

  @override
  String get analyticsRetention =>
      'Le serveur conserve uniquement des compteurs globaux en mémoire et les remet à zéro chaque jour à 00:00 UTC.';

  @override
  String get analyticsToggle => 'Envoyer des rapports techniques';

  @override
  String get analyticsChoice =>
      'Tu peux désactiver les rapports ici à tout moment. La synchronisation continuera de fonctionner.';

  @override
  String get analyticsUnavailable =>
      'Aucun serveur de synchronisation n’est configuré pour cette version. Aucun rapport n’est envoyé.';

  @override
  String get planColor => 'Couleur de la tâche';

  @override
  String get colorAuto => 'Automatique';

  @override
  String get colorAccent => 'Couleur d’accentuation';

  @override
  String get colorLavender => 'Lavande';

  @override
  String get colorBlue => 'Bleu';

  @override
  String get colorMint => 'Menthe';

  @override
  String get colorGold => 'Or';

  @override
  String get colorPink => 'Rose';

  @override
  String get backupTitle => 'Sauvegarde chiffrée';

  @override
  String get backupAutomatic => 'Sauvegardes automatiques';

  @override
  String get backupAutomaticHint =>
      'Denoti enregistre une sauvegarde distincte sur cet appareil 5 minutes après la dernière modification.';

  @override
  String get backupAutomaticUnlock =>
      'Crée ou vérifie une sauvegarde manuelle pour que Denoti enregistre la clé dans le trousseau de cet appareil.';

  @override
  String get backupAutomaticActive =>
      'Les sauvegardes reprennent automatiquement au déverrouillage ou au redémarrage de l’app.';

  @override
  String get backupAutomaticKeyError =>
      'Impossible d’accéder à la clé de sauvegarde dans le trousseau. Vérifie à nouveau la sauvegarde manuelle.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Les sauvegardes automatiques sont désactivées. Déverrouille le trousseau pour supprimer la clé enregistrée.';

  @override
  String get backupAutomaticKeyPending => 'Vérification du trousseau…';

  @override
  String get backupAutomaticFailed =>
      'Impossible de mettre à jour la sauvegarde automatique.';

  @override
  String get backupAutomaticExport => 'Enregistrer la sauvegarde automatique…';

  @override
  String get backupAutomaticLatest => 'Dernière sauvegarde sur cet appareil';

  @override
  String get backupFolderLatest => 'Dernier enregistrement dans le dossier';

  @override
  String get backupTimeUnknown => 'Pas encore de données';

  @override
  String get backupFolder => 'Dossier de sauvegarde supplémentaire';

  @override
  String get backupFolderHint =>
      'Denoti conserve les 7 dernières sauvegardes chiffrées de cet appareil dans le dossier de ton choix, en local ou sur iCloud Drive.';

  @override
  String get backupFolderChoose => 'Choisir un dossier…';

  @override
  String get backupFolderChange => 'Changer de dossier…';

  @override
  String get backupFolderRemove => 'Ne plus utiliser ce dossier';

  @override
  String get backupFolderError =>
      'Dossier inaccessible. Vérifie les autorisations ou choisis un autre dossier.';

  @override
  String get backupFolderWriteError =>
      'La copie locale est en sécurité. Impossible d’enregistrer la copie supplémentaire.';

  @override
  String get backupFolderLocal => 'Uniquement sur cet appareil';

  @override
  String get backupAutomaticReadError =>
      'Impossible de charger cette préférence.';

  @override
  String get backupAutomaticError =>
      'Impossible d’enregistrer ton choix. Réessaie.';

  @override
  String get backupIntro =>
      'La sauvegarde comprend les entrées de ton journal, tes notes vocales et tes dessins. Tu peux la créer et la vérifier sans te connecter.';

  @override
  String get backupPasswordHint =>
      'Choisis un mot de passe distinct d’au moins 12 caractères. Garde-le en lieu sûr. Denoti ne pourra pas le récupérer.';

  @override
  String get backupCreate => 'Créer et vérifier';

  @override
  String get backupReplace => 'Remplacer la sauvegarde';

  @override
  String get backupReplacePrompt =>
      'Remplacer la sauvegarde précédente une fois la nouvelle vérifiée ?';

  @override
  String get backupVerify => 'Tester la restauration';

  @override
  String get backupSuccess =>
      'Restauration vérifiée. Tes entrées restent inchangées.';

  @override
  String get backupCreateError =>
      'Impossible de créer et de vérifier la sauvegarde. Vérifie l’espace disponible et réessaie.';

  @override
  String get backupVerifyError =>
      'Vérifie ton mot de passe. La sauvegarde est peut-être endommagée ou indisponible.';

  @override
  String get backupReadError =>
      'Impossible de vérifier s’il existe une sauvegarde.';

  @override
  String get backupTooLarge =>
      'Ton journal est trop volumineux pour être sauvegardé sur cet appareil.';

  @override
  String get backupExport => 'Enregistrer le fichier…';

  @override
  String get backupExportHint =>
      'Le fichier contiendra tes données telles qu’elles étaient au moment de la sauvegarde. Pour l’ouvrir, il te faudra le mot de passe de cette sauvegarde.';

  @override
  String get backupExportSuccess => 'Fichier chiffré enregistré.';

  @override
  String get backupExportError =>
      'Impossible d’enregistrer le fichier. Vérifie l’espace disponible ou choisis un autre dossier.';

  @override
  String get backupExportStale =>
      'La sauvegarde locale a changé ou n’est pas disponible. Actualise les données et réessaie.';

  @override
  String get backupImport => 'Restaurer à partir d’un fichier…';

  @override
  String get backupImportHint =>
      'Saisis le mot de passe de la sauvegarde sélectionnée pour la vérifier sans modifier ton journal.';

  @override
  String get backupImportCheck => 'Vérifier le fichier';

  @override
  String get backupImportPreview => 'Aperçu';

  @override
  String get backupImportDate => 'Date de modification du fichier';

  @override
  String get backupImportAttachments => 'Pièces jointes';

  @override
  String get backupImportWarning =>
      'La restauration remplacera ton journal actuel par les données de la sauvegarde. Les modifications absentes de la sauvegarde seront perdues.';

  @override
  String get backupImportReadError =>
      'Impossible d’ouvrir le fichier. Choisis une sauvegarde au format .denoti à laquelle tu as accès.';

  @override
  String get backupImportIncompatible =>
      'Cette version de Denoti ne prend pas en charge le format ou la structure des données de cette sauvegarde.';

  @override
  String get backupImportTooLarge =>
      'Le fichier dépasse la taille maximale autorisée pour une sauvegarde.';

  @override
  String get backupRestore => 'Restaurer le journal…';

  @override
  String get backupRestoreConfirm => 'Remplacer le journal';

  @override
  String get backupRestoreHint =>
      'Saisis à nouveau le mot de passe de cette sauvegarde pour confirmer le remplacement. La synchronisation sera désactivée sur cet appareil. En cas d’erreur, tes données actuelles seront conservées.';

  @override
  String get backupRestoreProgress => 'Restauration du journal…';

  @override
  String get backupRestoreSuccess =>
      'Journal restauré. La synchronisation est désactivée sur cet appareil.';

  @override
  String get backupRestoreError =>
      'Impossible de restaurer le journal. Tes données actuelles ont été conservées.';

  @override
  String get backupRestorePasswordError =>
      'Le mot de passe de la sauvegarde est incorrect. Réessaie.';

  @override
  String get backupRestoreWarning =>
      'Les modifications non envoyées seront retirées de la file d’attente. Les entrées restaurées resteront sur cet appareil jusqu’à ce que tu réactives la synchronisation.';

  @override
  String get backupRestoreAlarms =>
      'Les alarmes restaurées seront mises en pause.';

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
  String get plans => 'Planning';

  @override
  String get tasks => 'Tâches';

  @override
  String get reminders => 'Rappels';

  @override
  String get alarms => 'Alarmes';

  @override
  String get alarm => 'Alarme';

  @override
  String get alarmAdd => 'Ajouter une alarme';

  @override
  String get alarmNew => 'Nouvelle alarme';

  @override
  String get alarmEdit => 'Modifier l’alarme';

  @override
  String get alarmDelete => 'Supprimer l’alarme';

  @override
  String get alarmRemoveHint =>
      'Cette alarme sera supprimée, y compris tout rappel reporté.';

  @override
  String get alarmName => 'Nom de l’alarme';

  @override
  String get alarmWake => 'Réveil';

  @override
  String get alarmNext => 'Prochaine alarme';

  @override
  String get alarmEmpty => 'Pas encore d’alarme';

  @override
  String get alarmNoNext => 'Aucune alarme prévue';

  @override
  String get alarmSnooze => 'Reporter de 10 min';

  @override
  String get alarmStop => 'Arrêter';

  @override
  String get alarmSnoozed => 'Reportée';

  @override
  String get alarmRinging => 'C’est l’heure';

  @override
  String get alarmTest => 'Tester le son';

  @override
  String get alarmPermission => 'Autoriser les alarmes';

  @override
  String get alarmDenied =>
      'Les alarmes sont désactivées dans les réglages système. Ton programme est enregistré.';

  @override
  String get alarmFallback =>
      'Seuls les rappels ordinaires sont disponibles sur cet appareil. Le son dépend des réglages de notifications et du mode de concentration.';

  @override
  String get alarmLimit =>
      'Certaines alarmes n’ont pas pu être programmées. Désactive celles que tu n’utilises pas ou raccourcis la période prévue.';

  @override
  String get alarmPast => 'Choisis une heure à venir ou modifie la répétition.';

  @override
  String get alarmDevice => 'Appareil du réveil';

  @override
  String get alarmDeviceHint =>
      'Ouvrez Denoti sur l’appareil choisi pour recevoir le programme et autoriser les alarmes.';

  @override
  String get alarmSignal => 'Heure de l’alarme';

  @override
  String get alarmEnabled => 'Activée';

  @override
  String get alarmDisabled => 'Désactivée';

  @override
  String get alarmUnavailable =>
      'Impossible de programmer l’alarme. Vérifie les autorisations et réessaie.';

  @override
  String get alarmHorizon =>
      'Pour les horaires complexes, Denoti programme les prochaines alarmes à l’avance. Ouvre régulièrement l’app pour ajouter les suivantes.';

  @override
  String get alarmUsage =>
      'Denoti utilise des alarmes pour te prévenir à l’heure choisie, même quand l’écran est verrouillé.';

  @override
  String get alarmPreview => 'Aperçu';

  @override
  String get alarmCancelSnooze => 'Annuler le report';

  @override
  String get alarmCheck => 'Aperçu de l’alarme';

  @override
  String get alarmMacNotice =>
      'Le Mac utilise les notifications. Le son dépend des réglages de notifications et du mode de concentration. L’alerte risque de ne pas sonner si le Mac est en veille.';

  @override
  String get alarmHaptics => 'Vibration';

  @override
  String get alarmHapticsSystem => 'Gérée par iOS';

  @override
  String get alarmTrial => 'Alerte de test';

  @override
  String get alarmTrialAction => 'Programmer une alerte de test';

  @override
  String get alarmTrialHint =>
      'Enregistre pour programmer une seule alerte réelle. Elle peut sonner même en mode silencieux.';

  @override
  String get alarmTrialFallback =>
      'Enregistre pour programmer une seule notification de test.';

  @override
  String get alarmSoundFallback =>
      'Son indisponible. Le son du système sera utilisé à la place.';

  @override
  String get newReminder => 'Nouveau rappel';

  @override
  String get editReminder => 'Modifier le rappel';

  @override
  String get addReminder => 'Ajouter un rappel';

  @override
  String get createReminder => 'Créer un rappel';

  @override
  String get deleteReminder => 'Supprimer le rappel';

  @override
  String get deleteReminderHint =>
      'Ce rappel et toutes ses notifications à venir seront supprimés.';

  @override
  String get reminderText => 'Texte du rappel';

  @override
  String get reminderPlaceholder => 'Par exemple, arroser les plantes';

  @override
  String get reminderTimes => 'Heures des notifications';

  @override
  String get reminderTimeHint =>
      'Jusqu’à trois fois par jour. Chaque notification compte séparément.';

  @override
  String get addTime => 'Ajouter une heure';

  @override
  String get removeTime => 'Supprimer l’heure';

  @override
  String get duplicateTime => 'Cette heure est déjà sélectionnée';

  @override
  String get noReminderTimes =>
      'Toutes les heures prévues sont passées. Change l’heure ou la date.';

  @override
  String get activeReminders => 'Actifs';

  @override
  String get taskReminders => 'Rappels de tâches';

  @override
  String get noReminders => 'Aucun rappel pour le moment';

  @override
  String get noRemindersHint =>
      'Choisis les jours et les heures où tu souhaites recevoir des notifications.';

  @override
  String get pauseReminder => 'Mettre en pause';

  @override
  String get resumeReminder => 'Reprendre';

  @override
  String get paused => 'En pause';

  @override
  String get active => 'Actif';

  @override
  String get ended => 'Terminé';

  @override
  String get nextAlert => 'Prochaine notification';

  @override
  String get alertSound => 'Son';

  @override
  String get alertSounds => 'Sons des notifications';

  @override
  String get alerts => 'Notifications';

  @override
  String get alertOff => 'Sans notification';

  @override
  String get alertAtStart => 'Au début';

  @override
  String get alertBefore => 'Avant le début';

  @override
  String get alertDenied =>
      'Les notifications sont désactivées. Autorise-les dans les réglages du système.';

  @override
  String get alertFailed =>
      'Impossible de mettre à jour les notifications. Réessaie.';

  @override
  String get enableAlerts => 'Activer les notifications';

  @override
  String get alertEnabled => 'Notifications autorisées';

  @override
  String get alertHorizon =>
      'Denoti programme jusqu’à 60 notifications à venir. Ouvre l’app pour actualiser le calendrier.';

  @override
  String get soundSystem => 'Son du système';

  @override
  String get soundSilent => 'Silencieux';

  @override
  String get soundInherit => 'Par défaut';

  @override
  String get soundDew => 'Goutte';

  @override
  String get soundOrbit => 'Notes douces';

  @override
  String get soundChime => 'Clochette';

  @override
  String get soundTide => 'Marée';

  @override
  String get soundAdd => 'Importer un son';

  @override
  String get soundBuiltIn => 'Sons intégrés';

  @override
  String get soundCustom => 'Mes sons';

  @override
  String get soundPreview => 'Écouter';

  @override
  String get soundRemove => 'Supprimer le son';

  @override
  String get soundRemoveHint => 'Le son par défaut remplacera ce son.';

  @override
  String get soundInvalid =>
      'Impossible d’ouvrir ce son. Choisis un autre fichier audio.';

  @override
  String get soundLimit => 'Choisis un fichier audio de moins de 30 secondes.';

  @override
  String get soundGroups => 'Types de notifications';

  @override
  String get soundAreaHint =>
      'Le son du domaine est prioritaire sur celui du groupe. Tu peux aussi choisir un son pour un rappel précis.';

  @override
  String get soundImportHint =>
      'Le son doit durer moins de 30 secondes. Le fichier est enregistré sur cet appareil.';

  @override
  String get reminderLabel => 'Rappel';

  @override
  String get planAdd => 'Ajouter une tâche';

  @override
  String get planNew => 'Nouvelle tâche';

  @override
  String get planCreate => 'Créer la tâche';

  @override
  String get planNameHint => 'Par exemple, une promenade au bord de la rivière';

  @override
  String get planEdit => 'Modifier la tâche';

  @override
  String get planRemove => 'Supprimer la tâche';

  @override
  String get planRemoveConfirm => 'Supprimer la tâche ?';

  @override
  String get planOnlyThis => 'Cette tâche uniquement';

  @override
  String get planFollowing => 'Celle-ci et les suivantes';

  @override
  String get planOnce => 'Une fois';

  @override
  String get planDaily => 'Tous les jours';

  @override
  String get planWeekly => 'Jours choisis';

  @override
  String get planWeekdays => 'Du lundi au vendredi';

  @override
  String get planRepeat => 'Répétition';

  @override
  String get planChooseDays => 'Choisis au moins un jour de la semaine';

  @override
  String get planNoArea => 'Sans domaine';

  @override
  String get planDate => 'Date';

  @override
  String get planTime => 'Heure';

  @override
  String get planPending => 'À faire';

  @override
  String get planCompleted => 'Terminées';

  @override
  String get planEmpty => 'Aucune tâche prévue ce jour-là';

  @override
  String get planNext => 'Prochaine date';

  @override
  String get planPrevWeek => 'Semaine précédente';

  @override
  String get planNextWeek => 'Semaine suivante';

  @override
  String get planError =>
      'Impossible d’enregistrer les modifications. Réessaie.';

  @override
  String get planUndo => 'Marquer comme à faire';

  @override
  String get planCheck => 'Marquer comme terminée';

  @override
  String get planAllDone => 'Toutes les tâches sont terminées';

  @override
  String get planOnceHint =>
      'Une fois terminée, cette tâche ne se répétera pas.';

  @override
  String get planDailyHint => 'Cette tâche apparaîtra chaque jour.';

  @override
  String get planScope => 'Que veux-tu modifier ?';

  @override
  String get planSeriesHint => 'Les jours précédents resteront inchangés.';

  @override
  String get repeatNone => 'Ne pas répéter';

  @override
  String get repeatWeekends => 'Le week-end';

  @override
  String get repeatWeekly => 'Chaque semaine';

  @override
  String get repeatMonthly => 'Chaque mois';

  @override
  String get repeatYearly => 'Chaque année';

  @override
  String get repeatCustom => 'Fréquence personnalisée';

  @override
  String get repeatCustomHint => 'Intervalle, jours de la semaine ou du mois';

  @override
  String get repeatApply => 'Appliquer';

  @override
  String get repeatEnd => 'Fin';

  @override
  String get repeatNever => 'Jamais';

  @override
  String get repeatUnlimited => 'Sans date de fin';

  @override
  String get repeatUntil => 'À une date précise';

  @override
  String get repeatCount => 'Après un nombre de répétitions';

  @override
  String get repeatCountHint => 'Chaque répétition compte séparément.';

  @override
  String get repeatInclusive => 'Cette date est incluse';

  @override
  String get repeatEndTitle => 'Quand arrêter les répétitions ?';

  @override
  String get repeatDays => 'Jours';

  @override
  String get repeatWeeks => 'Semaines';

  @override
  String get repeatMonths => 'Mois';

  @override
  String get repeatYears => 'Années';

  @override
  String get repeatDayUnit => 'j';

  @override
  String get repeatWeekUnit => 'sem.';

  @override
  String get repeatMonthUnit => 'mois';

  @override
  String get repeatYearUnit => 'a';

  @override
  String get repeatEvery => 'Intervalle de répétition';

  @override
  String get repeatOnDays => 'Jours de la semaine';

  @override
  String get repeatByDate => 'Par date';

  @override
  String get repeatByWeekday => 'Par jour de la semaine';

  @override
  String get repeatOrdinal => 'Semaine du mois';

  @override
  String get repeatFirst => 'Premier';

  @override
  String get repeatSecond => 'Deuxième';

  @override
  String get repeatThird => 'Troisième';

  @override
  String get repeatFourth => 'Quatrième';

  @override
  String get repeatLast => 'Dernier';

  @override
  String get repeatDayOfMonth => 'Jour du mois';

  @override
  String get repeatSchedule => 'Fréquence';

  @override
  String get repeatNoDates =>
      'Aucune date ne correspond. Modifie la fréquence ou la date de fin.';

  @override
  String get repeatMonday => 'La semaine commence le lundi.';

  @override
  String get repeatUpcoming => 'Prochaines dates';

  @override
  String get repeatShortMonth =>
      'Si le jour choisi n’existe pas, la tâche tombe le dernier jour du mois. Le jour choisi reste inchangé pour les répétitions suivantes.';

  @override
  String repeatEveryDays(String value) {
    return 'Tous les $value jours';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Toutes les $value semaines';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Tous les $value mois';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Tous les $value ans';
  }

  @override
  String repeatOnDate(String value) {
    return 'Le $value du mois';
  }

  @override
  String repeatUpTo(String value) {
    return 'Jusqu’au $value inclus';
  }

  @override
  String repeatAfter(String value) {
    return 'Après $value répét.';
  }

  @override
  String get stats => 'Statistiques';

  @override
  String get apps => 'Apps';

  @override
  String get usageDevices => 'Par appareil';

  @override
  String get usagePhone => 'Téléphone';

  @override
  String get usageComputer => 'Ordinateur';

  @override
  String get usageSum => 'Temps cumulé des appareils';

  @override
  String get usageSumHint =>
      'Si tu utilises plusieurs appareils à la fois, le temps est compté séparément. Chaque appareil a ses propres limites.';

  @override
  String get usageShare => 'Partager les totaux quotidiens';

  @override
  String get usageShareHint =>
      'Seuls le temps total par jour et le type d’appareil sont partagés, sans les noms des apps. Si tu désactives le partage, les totaux seront supprimés à la prochaine synchronisation.';

  @override
  String get usageManual => 'Saisir le total du jour';

  @override
  String get usageManualSource => 'Saisie manuelle';

  @override
  String get usageAppleHint =>
      'Apple affiche le temps d’écran uniquement dans le rapport du système. Pour voir le temps de ton iPhone sur ton ordinateur, saisis le total du jour à la main.';

  @override
  String get usageWaiting =>
      'Active le partage des totaux sur les deux appareils.';

  @override
  String get usageNoSource =>
      'Cet appareil n’a envoyé aucune donnée pour cette période.';

  @override
  String get usageUpdated => 'Mise à jour';

  @override
  String get usageInvalid => 'Saisis une durée entre 0 et 24 heures.';

  @override
  String get usageNotConnected =>
      'Pour partager les totaux, active la synchronisation Denoti sur les deux appareils.';

  @override
  String get usageUpgrade =>
      'Le serveur et les deux appareils doivent prendre en charge le partage des totaux.';

  @override
  String get usagePartial => 'Seuls les jours avec des données sont comptés.';

  @override
  String get usageClear => 'Supprimer le total du jour';

  @override
  String get usageDeviceLocal => 'Cet appareil';

  @override
  String get usageAutomatic => 'Automatique';

  @override
  String get usageOff => 'Le suivi du temps est désactivé';

  @override
  String get appTimeTitle => 'Temps par app';

  @override
  String get appTimeEmpty => 'Aucune donnée pour cette période';

  @override
  String get appTimeUnavailable =>
      'Le suivi automatique est indisponible dans cette version.';

  @override
  String get appTimePermission => 'Autoriser le suivi du temps ?';

  @override
  String get appTimeConsent =>
      'Autorise Denoti à accéder à Temps d’écran. Tu peux retirer cette autorisation dans les réglages du système.';

  @override
  String get appTimeAndroidConsent =>
      'Dans les paramètres Android, autorise Denoti à accéder aux statistiques d’utilisation. Les données de chaque app restent sur cet appareil. Le total quotidien n’est partagé qu’avec ton accord.';

  @override
  String get appTimeAndroidSettings => 'Ouvrir les paramètres';

  @override
  String get appTimeAndroidAlerts =>
      'L’app reste accessible. Android peut transmettre les notifications avec un peu de retard.';

  @override
  String get appTimeAndroidTask =>
      'Le rapport inclut tout le temps passé dans l’app. Le minuteur de la tâche fonctionne indépendamment.';

  @override
  String get appTimeAllow => 'Autoriser l’accès';

  @override
  String get appTimeDenied =>
      'L’accès à Temps d’écran est désactivé. Vérifie les réglages du système.';

  @override
  String get appTimeCheck => 'Vérifier l’accès';

  @override
  String get appTimeAppleGuide =>
      'Dans Réglages, ouvre Temps d’écran et active l’activité dans les apps et sur les sites web. Le système mesure la durée même si Denoti est fermé.';

  @override
  String get appTimePrivacy => 'Denoti ne lit pas le contenu de ton écran.';

  @override
  String get appTimeTracking => 'Suivi du temps';

  @override
  String get appTimeTrackingHint =>
      'Si tu actives le suivi, Denoti mesure le temps passé dans l’app active tant que Denoti est en cours d’exécution. Les données de chaque app restent sur cet appareil. Le total quotidien n’est partagé qu’avec ton accord.';

  @override
  String get appTimeDesktopHint =>
      'Tant que Denoti fonctionne, il mesure le temps passé dans l’app active. Les données de chaque app restent sur cet appareil. Le total quotidien n’est partagé qu’avec ton accord.';

  @override
  String get appTimeWayland =>
      'Denoti ne peut pas identifier l’app active dans cette session Wayland. Tu peux utiliser le minuteur d’une tâche ou passer à une session X11.';

  @override
  String get appTimeIdle =>
      'Le suivi se met en pause après 5 minutes d’inactivité.';

  @override
  String get appTimeWaiting =>
      'Utilise une autre app pendant quelques secondes, puis reviens ici.';

  @override
  String get appTimeError =>
      'Impossible de mettre à jour le suivi du temps. Réessaie.';

  @override
  String get appTimeManual =>
      'Pour suivre le temps manuellement, lance le minuteur d’une tâche.';

  @override
  String get appTimeTasks => 'Accéder aux tâches';

  @override
  String get appTimeLink => 'Lier au journal';

  @override
  String get appTimeByArea => 'Par domaine';

  @override
  String get appTimeUnlinked => 'Sans lien';

  @override
  String get appTimeAutomatic =>
      'Tout le temps passé dans l’app est attribué au domaine choisi.';

  @override
  String get appTimeDuringTask =>
      'Le temps passé dans l’app compte uniquement si le minuteur de la tâche choisie ou de l’une de ses sous-tâches est en marche. Le minuteur reste inchangé.';

  @override
  String get appTimeSelectApps => 'Choisir des apps';

  @override
  String get appTimeFilterHint =>
      'Choisis les apps une par une, sans inclure de catégories ni de sites web. Le rapport affiche leur durée totale d’utilisation séparément du temps mesuré par le minuteur.';

  @override
  String get appTimeNoTask => 'Sans tâche';

  @override
  String get appTimeLinkError => 'Impossible de modifier le lien. Réessaie.';

  @override
  String get appTimeAllApps => 'Toutes les apps';

  @override
  String get appRules => 'Règles partagées';

  @override
  String get appRuleName => 'Nom de la règle';

  @override
  String get appRuleCreate => 'Créer une règle partagée';

  @override
  String get appRuleUse => 'Appliquer la règle';

  @override
  String get appRulesHint =>
      'Le nom de la règle, la limite de temps, les rappels et le lien avec le journal sont synchronisés entre les appareils vérifiés. Choisis l’app séparément sur chaque appareil. Le temps d’utilisation et les réglages de blocage restent propres à chaque appareil.';

  @override
  String get appRuleStop => 'Dissocier l’app';

  @override
  String get appRuleStopHint =>
      'Les réglages actuels seront conservés sur cet appareil.';

  @override
  String get appRuleDelete => 'Supprimer la règle sur tous les appareils ?';

  @override
  String get appRulePending => 'Vérifier les modifications';

  @override
  String get appRulesUpdate =>
      'Pour partager des règles, mets à jour Denoti sur les deux appareils et sur le serveur.';

  @override
  String get appRulesOffline =>
      'Active la synchronisation du journal pour partager des règles.';

  @override
  String get appRulePrivate =>
      'Ce lien ne peut pas être partagé avec d’autres appareils.';

  @override
  String get appLimits => 'Limites de temps';

  @override
  String get appLimit => 'Limite de temps';

  @override
  String get appLimitAdd => 'Ajouter une limite';

  @override
  String get appLimitRemove => 'Supprimer la limite';

  @override
  String get appLimitDaily => 'Par jour';

  @override
  String get appLimitWeekly => 'Par semaine';

  @override
  String get appLimitMonthly => 'Par mois';

  @override
  String get appLimitCustom => 'Période personnalisée';

  @override
  String get appLimitGoal => 'Objectif de la période';

  @override
  String get appLimitLeft => 'Temps restant';

  @override
  String get appLimitReached => 'Limite atteinte';

  @override
  String get appLimitOver => 'Dépassement';

  @override
  String get appLimitUpcoming => 'À venir';

  @override
  String get appLimitEnded => 'Période terminée';

  @override
  String get appLimitUsed => 'Temps utilisé';

  @override
  String get appLimitHint =>
      'La limite indique le temps passé dans l’app pendant la période choisie. L’app reste accessible.';

  @override
  String get appLimitSelect =>
      'Choisis une seule app sans sélectionner de catégories ni de sites web.';

  @override
  String get appLimitError =>
      'Impossible de mettre à jour les limites. Réessaie.';

  @override
  String get appLimitMax => 'Maximum';

  @override
  String get appLimitAtEnd => 'Quand la limite est atteinte';

  @override
  String get appLimitNotifyHint =>
      'Tu recevras une notification à la fin du temps imparti. Tu peux aussi recevoir un avertissement avant.';

  @override
  String appLimitWarning(int minutes) {
    return 'Il te reste $minutes min avant d’atteindre la limite.';
  }

  @override
  String get appLimitRestrict => 'Limiter l’accès';

  @override
  String get appLimitRestricted => 'Accès limité';

  @override
  String appLimitRestore(String date) {
    return 'Tu pourras à nouveau utiliser l’app le $date à 00 h 00.';
  }

  @override
  String get appLimitRestrictHint =>
      'Une fois la durée écoulée, Temps d’écran bloquera l’accès à l’app.';

  @override
  String get appLimitAlertsOnly => 'Notifications uniquement';

  @override
  String get appLimitRestrictError =>
      'Impossible de configurer la restriction. Vérifie l’accès à Temps d’écran et réessaie.';

  @override
  String get appLimitGoalHint =>
      'Pour les périodes de plus de 7 jours, cet appareil affiche uniquement le temps d’utilisation, sans envoyer de notifications ni bloquer l’app.';

  @override
  String get appLimitMonitorError =>
      'Impossible d’activer les notifications pour cette limite. Essaie de désactiver une autre limite ou de changer la période.';

  @override
  String get settings => 'Réglages';

  @override
  String get settingsJournal => 'Mon journal';

  @override
  String get settingsData => 'Mes données';

  @override
  String get settingsOffline => 'Fonctionne hors ligne';

  @override
  String get settingsOn => 'Activé';

  @override
  String get settingsOff => 'Désactivé';

  @override
  String get settingsVisibleAreas => 'Dans le journal';

  @override
  String get settingsCustomSounds => 'Sons modifiés';

  @override
  String get settingsSystemSounds => 'Sons du système';

  @override
  String get settingsSync => 'Synchronisation';

  @override
  String get settingsSoon => 'Bientôt';

  @override
  String get settingsFree => 'Gratuit';

  @override
  String get settingsNow => 'Maintenant';

  @override
  String get settingsPrice => '5 \$ US par mois';

  @override
  String get settingsPhone => 'Sur ton téléphone';

  @override
  String get settingsMac => 'Sur ton Mac';

  @override
  String get settingsSyncInfo =>
      'À l’ouverture, Denoti reçoit automatiquement les modifications, même si l’autre appareil est hors ligne.';

  @override
  String get protectTitle => 'Protection de l’app';

  @override
  String get protectEnabled => 'Journal protégé';

  @override
  String get protectDisabled => 'Accès sans mot de passe';

  @override
  String get protectIntro =>
      'Crée un mot de passe pour que toi seul puisses ouvrir ton journal sur cet appareil.';

  @override
  String get protectLocal => 'Le mot de passe s’applique à cet appareil.';

  @override
  String get protectUnlocking => 'Déverrouillage';

  @override
  String get protectAppPassword => 'Mot de passe de l’app';

  @override
  String get protectPassword => 'Mot de passe';

  @override
  String get protectCreate => 'Créer un mot de passe';

  @override
  String get protectChange => 'Changer le mot de passe';

  @override
  String get protectDisable => 'Désactiver la protection';

  @override
  String get protectDisableHint =>
      'Une fois la protection désactivée, ton journal s’ouvrira sans mot de passe.';

  @override
  String get protectBioHint => 'Pour éviter de saisir ton mot de passe';

  @override
  String get protectBioUnavailable =>
      'Biométrie indisponible. Utilise ton mot de passe.';

  @override
  String get protectBioReason => 'Confirme l’accès à ton journal Denoti.';

  @override
  String get protectConfirm => 'Confirme l’accès';

  @override
  String get protectAuto => 'Verrouillage automatique';

  @override
  String get protectWhen =>
      'Quand verrouiller ton journal après avoir quitté l’app ?';

  @override
  String get protectNow => 'Immédiatement';

  @override
  String get protectOne => 'Après 1 minute';

  @override
  String get protectFive => 'Après 5 minutes';

  @override
  String get protectLock => 'Verrouiller maintenant';

  @override
  String get protectNew => 'Nouveau mot de passe';

  @override
  String get protectHeading => 'Mot de passe du journal';

  @override
  String get protectCurrent => 'Mot de passe actuel';

  @override
  String get protectRepeat => 'Répète le mot de passe';

  @override
  String get protectMinimum => 'Au moins 8 caractères';

  @override
  String get protectMatches => 'Les mots de passe correspondent';

  @override
  String get protectMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get protectSave => 'Enregistrer le mot de passe';

  @override
  String get protectSaved => 'Mot de passe enregistré';

  @override
  String get protectChanged => 'Mot de passe modifié';

  @override
  String get protectNext =>
      'À la prochaine ouverture, saisis ton nouveau mot de passe.';

  @override
  String get protectCheck => 'Tester le verrouillage';

  @override
  String get protectCheckHint =>
      'Verrouille ton journal maintenant pour voir l’écran de déverrouillage.';

  @override
  String get protectLocked => 'Journal verrouillé';

  @override
  String get protectEnter => 'Saisis le mot de passe de l’app.';

  @override
  String get protectOpen => 'Ouvrir le journal';

  @override
  String get protectInvalid => 'Mot de passe incorrect. Réessaie.';

  @override
  String get protectWait =>
      'Trop de tentatives. Attends quelques minutes ou rétablis l’accès.';

  @override
  String get protectForgot => 'Mot de passe oublié ?';

  @override
  String get protectRecover => 'Rétablir l’accès';

  @override
  String get protectRecoveryHint =>
      'Tu peux réinitialiser ton mot de passe en confirmant ton identité sur cet appareil. Toute personne connaissant le code ou le mot de passe de l’appareil peut le faire.';

  @override
  String get protectRecoveryReason =>
      'Confirme ton identité pour réinitialiser ton mot de passe Denoti.';

  @override
  String get protectRecoveryFailed =>
      'Impossible de confirmer ton identité. Vérifie les réglages de sécurité de ton appareil.';

  @override
  String get protectError =>
      'Impossible de vérifier les réglages de protection. Réessaie.';

  @override
  String get protectShow => 'Afficher le mot de passe';

  @override
  String get protectHide => 'Masquer le mot de passe';

  @override
  String get protectBiometrics => 'Biométrie';

  @override
  String protectBiometricLogin(String method) {
    return 'Déverrouiller avec $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Saisis le mot de passe de l’app ou utilise $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'À la prochaine ouverture, saisis ton nouveau mot de passe ou utilise $method.';
  }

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
  String get saveError => 'Échec de l’enregistrement. Réessaie.';

  @override
  String get readError =>
      'Impossible de lire tes entrées. Elles sont toujours sur cet appareil.';

  @override
  String get retry => 'Réessayer';

  @override
  String get themeTitle => 'Thème';

  @override
  String get themeLocalOnly => 'Thème sur cet appareil uniquement';

  @override
  String get themeLocalHint =>
      'Désactive cette option pour retrouver le dernier thème du compte.';

  @override
  String get themeSharedHint =>
      'Ton thème est partagé. Active cette option pour garder ici le thème actuel.';

  @override
  String get themeOrbit => 'Orbite';

  @override
  String get themePorcelain => 'Porcelaine';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Lueur du soir';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Standard';

  @override
  String get themeHoliday => 'Fêtes';

  @override
  String themeBase(String name) {
    return 'Thème de base · $name';
  }

  @override
  String themeActive(String name) {
    return 'En ce moment · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '« $name » revient le $date';
  }

  @override
  String themeUntil(String date) {
    return 'Jusqu’au $date inclus';
  }

  @override
  String get holidayEnabled => 'Changer de thème pour les fêtes';

  @override
  String get holidayHint => 'De 7 jours avant à 7 jours après chaque fête';

  @override
  String get holidayCalendar => 'Calendrier des fêtes';

  @override
  String get holidayAutomatic => 'Automatique';

  @override
  String get holidayInternational => 'Fêtes internationales';

  @override
  String holidayDeviceRegion(String name) {
    return 'Région de l’appareil · $name';
  }

  @override
  String get holidayLanguageHint =>
      'La langue de l’application ne changera pas';

  @override
  String get holidayRegionSearch => 'Pays ou région';

  @override
  String get holidayRegions => 'Pays et régions';

  @override
  String get holidayNow => 'En ce moment';

  @override
  String get holidayUpNext => 'Prochain thème';

  @override
  String holidayFrom(String date, String name) {
    return 'Dès le $date — $name';
  }

  @override
  String get holidayPreview => 'Aperçu';

  @override
  String get holidayPreviewAction => 'Voir le thème';

  @override
  String get holidayPreviewTitle => 'Aperçu des thèmes';

  @override
  String get holidayBrowse => 'Toutes les fêtes';

  @override
  String get holidayCatalog => 'Thèmes de fête';

  @override
  String get holidayPreviewHint => 'L’aperçu ne modifie pas le thème de base';

  @override
  String get holidaySearch => 'Nom de la fête';

  @override
  String get holidayEndPreview => 'Quitter l’aperçu';

  @override
  String get holidayDisable => 'Désactiver les thèmes de fête';

  @override
  String get holidayEmpty => 'Pas encore de thèmes de fête';

  @override
  String get holidayEmptyHint =>
      'Dès que les premiers thèmes seront disponibles, tu pourras activer ici le changement automatique.';

  @override
  String get holidayBackToStandard => 'Retour aux thèmes standard';

  @override
  String get holidayNoResults => 'Aucun résultat';

  @override
  String get holidayNoUpcoming => 'Aucun changement prévu';

  @override
  String get holidayLocalHint => 'Thèmes et calendrier enregistrés ici';

  @override
  String get holidaySharedHint =>
      'Les thèmes et le calendrier des fêtes se synchronisent entre les appareils compatibles';

  @override
  String get holidayNewYear => 'Nouvel An';

  @override
  String get holidayChristmas => 'Noël';

  @override
  String get holidayEaster => 'Pâques';

  @override
  String get holidayValentinesDay => 'Saint-Valentin';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Fête du Travail';

  @override
  String get holidayPolandConstitution => 'Fête de la Constitution polonaise';

  @override
  String get holidayVyshyvanka => 'Journée de la vychyvanka';

  @override
  String get holidayUkraineConstitution =>
      'Fête de la Constitution ukrainienne';

  @override
  String get holidayUkraineIndependence =>
      'Fête de l’indépendance de l’Ukraine';

  @override
  String get holidaySaintNicholas => 'Saint-Nicolas';

  @override
  String get holidaySpringFestival => 'Fête du Printemps';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Têt';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Aïd el-Fitr';

  @override
  String get holidayEidAlAdha => 'Aïd el-Adha';

  @override
  String get holidayDiwali => 'Diwali';

  @override
  String get holidayHoli => 'Holi';

  @override
  String get holidayThanksgiving => 'Action de grâce';

  @override
  String get holidayCanadaDay => 'Fête du Canada';

  @override
  String get holidayUsIndependence => 'Fête de l’indépendance des États-Unis';

  @override
  String get holidayQuebecNationalDay => 'Fête nationale du Québec';

  @override
  String get holidayBastilleDay => 'Fête nationale française';

  @override
  String get holidayKingsDay => 'Fête du Roi';

  @override
  String get holidayBelgiumNationalDay => 'Fête nationale belge';

  @override
  String get holidayGermanUnity => 'Jour de l’unité allemande';

  @override
  String get holidayPolandIndependence =>
      'Fête de l’indépendance de la Pologne';

  @override
  String get holidayItalyRepublic => 'Fête de la République italienne';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Fête des Rois';

  @override
  String get holidaySpainNationalDay => 'Fête nationale espagnole';

  @override
  String get holidayPortugalFreedom => 'Jour de la Liberté';

  @override
  String get holidayPortugalDay => 'Jour du Portugal';

  @override
  String get holidayBrazilCarnival => 'Carnaval du Brésil';

  @override
  String get holidayBrazilIndependence => 'Fête de l’indépendance du Brésil';

  @override
  String get holidayMexicoIndependence => 'Fête de l’indépendance du Mexique';

  @override
  String get holidayDayOfTheDead => 'Fête des Morts';

  @override
  String get holidayLanternFestival => 'Fête des lanternes';

  @override
  String get holidayDragonBoat => 'Fête des bateaux-dragons';

  @override
  String get holidayMidAutumn => 'Fête de la mi-automne';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Journée de la verdure';

  @override
  String get holidayChildrensDay => 'Fête des enfants';

  @override
  String get holidayMarineDay => 'Jour de la mer';

  @override
  String get holidayMountainDay => 'Jour de la montagne';

  @override
  String get holidayHangulDay => 'Journée du hangeul';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Fête de l’indépendance du Vietnam';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Fête de la République indienne';

  @override
  String get holidayIndiaIndependence => 'Fête de l’indépendance de l’Inde';

  @override
  String get holidayDurgaPuja => 'Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Nouvel An bengali';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Vesak';

  @override
  String get holidayIndonesiaIndependence =>
      'Fête de l’indépendance de l’Indonésie';

  @override
  String get holidayBangladeshIndependence =>
      'Fête de l’indépendance du Bangladesh';

  @override
  String get holidayUaeUnion => 'Fête de l’Union des Émirats arabes unis';

  @override
  String get holidayShamElNessim => 'Cham el-Nessim';

  @override
  String get holidayTurkeyChildren =>
      'Fête de la souveraineté nationale et des enfants';

  @override
  String get holidayTurkeyRepublic => 'Fête de la République turque';

  @override
  String get holidaySaintDavid => 'Saint-David';

  @override
  String get holidaySaintGeorge => 'Saint-Georges';

  @override
  String get holidayWomensDay => 'Journée internationale des droits des femmes';

  @override
  String get holidaySaintPatrick => 'Saint-Patrick';

  @override
  String get holidayAprilFools => 'Poisson d’avril';

  @override
  String get holidayInternationalCatDay => 'Journée internationale du chat';

  @override
  String get holidayInternationalDogDay => 'Journée internationale du chien';

  @override
  String get holidayWorldTourismDay => 'Journée mondiale du tourisme';

  @override
  String get holidayInternationalCoffeeDay => 'Journée internationale du café';

  @override
  String get holidayInternationalMusicDay =>
      'Journée internationale de la musique';

  @override
  String get holidayWorldSmileDay => 'Journée mondiale du sourire';

  @override
  String get holidayWorldAnimalDay => 'Journée mondiale des animaux';

  @override
  String get holidayWorldKindnessDay => 'Journée mondiale de la gentillesse';

  @override
  String get holidayInternationalMensDay => 'Journée internationale des hommes';

  @override
  String get holidayInternationalHappinessDay =>
      'Journée internationale du bonheur';

  @override
  String get holidayWorldHealthDay => 'Journée mondiale de la santé';

  @override
  String get holidayEarthDay => 'Jour de la Terre';

  @override
  String get holidayWorldBookDay => 'Journée mondiale du livre';

  @override
  String get holidayMothersDay => 'Fête des Mères';

  @override
  String get holidayInternationalFamilyDay =>
      'Journée internationale des familles';

  @override
  String get holidayWorldOceansDay => 'Journée mondiale de l’océan';

  @override
  String get holidayFathersDay => 'Fête des Pères';

  @override
  String get holidayInternationalYogaDay => 'Journée internationale du yoga';

  @override
  String get holidayInternationalFriendshipDay =>
      'Journée internationale de l’amitié';

  @override
  String get holidayInternationalPeaceDay =>
      'Journée internationale de la paix';

  @override
  String get holidayWorldMentalHealthDay =>
      'Journée mondiale de la santé mentale';

  @override
  String get holidayWorldChildrensDay => 'Journée mondiale de l’enfance';

  @override
  String get holidayWorldMeditationDay => 'Journée mondiale de la méditation';

  @override
  String get holidayUkraineUnity => 'Journée de l’unité de l’Ukraine';

  @override
  String get holidayUkraineTrinity => 'Pentecôte';

  @override
  String get holidayIvanKupala => 'Ivan Koupala';

  @override
  String get holidayUkraineStatehood => 'Journée de l’État ukrainien';

  @override
  String get holidayUkraineFlag => 'Journée du drapeau national de l’Ukraine';

  @override
  String get holidayUkraineDefenders =>
      'Journée des défenseurs et défenseuses de l’Ukraine';

  @override
  String get holidayUkraineArmedForces =>
      'Journée des forces armées ukrainiennes';

  @override
  String get holidayBirthday => 'Anniversaire';

  @override
  String get holidayBirthdaySet => 'Choisir la date';

  @override
  String get holidayBirthdayHint =>
      'Seuls le jour et le mois sont enregistrés. Le thème s’affiche sur cet appareil uniquement le jour de votre anniversaire.';

  @override
  String get holidayBirthdayRemove => 'Supprimer la date';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Langue du système';

  @override
  String get languageSyncHint =>
      'La langue se synchronise sur ton compte. Avec « Langue du système », chaque appareil utilise sa propre langue.';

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
      'Ajoute ta première entrée pour voir tes statistiques.';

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
  String get statsAllTime => 'Depuis le début';

  @override
  String get statsCustomDates => 'Dates au choix';

  @override
  String get statsEmptyRange => 'Aucune donnée pour ces dates';

  @override
  String get statsCompare => 'Comparer à la période précédente';

  @override
  String get statsReset => 'Réinitialiser';

  @override
  String get statsAreas => 'Domaines';

  @override
  String get statsMyAi => 'Mon IA';

  @override
  String get statsCards => 'Personnaliser les indicateurs';

  @override
  String get statsByArea => 'Indicateurs par domaine';

  @override
  String get statsCompletedDaily => 'Terminées par jour';

  @override
  String get statsRemaining => 'Restantes';

  @override
  String get statsMultiHint =>
      'Touchez un nom pour un seul domaine ou cochez-en plusieurs.';

  @override
  String get statsSeparate =>
      'Les temps de concentration et du minuteur sont comptés séparément.';

  @override
  String get statsLow => 'Minimum';

  @override
  String get statsHigh => 'Maximum';

  @override
  String get statsDaily => 'Par jour';

  @override
  String get statsSavedTimers => 'Temps des minuteurs enregistrés';

  @override
  String get statsTimerHint =>
      'Terminer une tâche met ses minuteurs en pause et conserve le temps enregistré.';

  @override
  String get statsShortGoals => 'Objectifs';

  @override
  String get statsShortFocus => 'Concentration';

  @override
  String get statsShortMeetings => 'Réunions';

  @override
  String get statsAiIntro =>
      'Choisis la période, les domaines et les indicateurs. Vérifie le rapport, puis copie-le avec les consignes et colle-le dans la conversation avec ton IA.';

  @override
  String get statsAiPrompt =>
      'Voici un rapport tiré de mon journal Denoti. Réponds en français en utilisant uniquement les données présentées. Si j’ai posé une question, réponds-y d’abord. Repère les tendances, compare les périodes si possible et propose deux actions concrètes pour la suite. Signale les données manquantes sans les assimiler à des zéros.';

  @override
  String get statsAiNoteCount => 'Nombre de notes';

  @override
  String get statsAiDaysWithData => 'Jours avec données uniquement';

  @override
  String get statsAiWeeklyGoals => 'Objectifs de la semaine';

  @override
  String get statsAiSummary => 'Résumé';

  @override
  String get statsAiMetrics => 'À inclure dans le rapport';

  @override
  String get statsAiQuestion => 'Question pour l’IA';

  @override
  String get statsAiTemplates => 'Modèles de questions';

  @override
  String get statsAiPatterns => 'Repère les tendances';

  @override
  String get statsAiCompare => 'Compare les périodes';

  @override
  String get statsAiPlan => 'Propose un plan';

  @override
  String get statsAiNoQuestion => 'Sans question';

  @override
  String get statsAiExcluded => 'Éléments exclus du rapport';

  @override
  String get statsAiPrivate =>
      'Textes des entrées et des notes, pièces jointes, noms des tâches et des domaines personnalisés, suivis privés, données d’Apple Health, temps d’écran et événements du calendrier. Pour « Relations », seules les évaluations avec des cœurs sont incluses.';

  @override
  String get statsAiOpen => 'Aperçu du rapport';

  @override
  String get statsAiPreview => 'Aperçu';

  @override
  String get statsAiMissing => '—  Aucune valeur ce jour-là';

  @override
  String get statsAiSelect => 'Choisis au moins un indicateur';

  @override
  String get statsAiNoData => 'Aucune donnée pour le rapport';

  @override
  String get statsAiCopied => 'Rapport copié';

  @override
  String get statsAiFailed =>
      'Impossible de partager le rapport. Essaie une autre méthode.';

  @override
  String get statsOverview => 'Aperçu';

  @override
  String get calendarAll => 'Tous les domaines';

  @override
  String get calendarDots => 'Points';

  @override
  String get calendarScores => 'Notes';

  @override
  String get calendarFaces => 'Visages';

  @override
  String get calendarFilter => 'Domaine';

  @override
  String get calendarFilterHint => 'Que veux-tu voir sous chaque date ?';

  @override
  String get calendarMood => 'Humeur du jour';

  @override
  String get calendarUnrated => 'Sans note';

  @override
  String get calendarAreaEmpty => 'Aucune entrée pour ce domaine ce jour-là';

  @override
  String get calendarDotsHint => 'Un point indique un jour avec une entrée.';

  @override
  String get calendarHeartHint => 'Le cœur indique la note du jour.';

  @override
  String get calendarAreaScore => 'Note du domaine';

  @override
  String get calendarDayDetails => 'Entrée du jour';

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

  @override
  String get areas => 'Domaines de vie';

  @override
  String get manageAreas => 'Gérer les domaines';

  @override
  String get manage => 'Gérer';

  @override
  String get addArea => 'Ajouter un domaine';

  @override
  String get editArea => 'Modifier le domaine';

  @override
  String get areaName => 'Nom';

  @override
  String get areaExample => 'Par exemple, lecture';

  @override
  String get areaScale => 'Échelle d’évaluation';

  @override
  String get faces => 'Visages';

  @override
  String get points => 'Points de 1 à 5';

  @override
  String get hearts => 'Cœurs';

  @override
  String get heartLow => 'Difficile';

  @override
  String get heartHigh => 'Ensemble';

  @override
  String get scaleHint =>
      'Cette échelle s’applique aux nouvelles évaluations. Les précédentes conservent leur échelle d’origine.';

  @override
  String get metricName => 'Champ numérique supplémentaire';

  @override
  String get metricExample => 'Par exemple, pages';

  @override
  String get unit => 'Unité';

  @override
  String get showInJournal => 'Afficher dans le journal';

  @override
  String get saveArea => 'Enregistrer le domaine';

  @override
  String get emptyName => 'Saisis un nom';

  @override
  String get duplicateName => 'Ce nom est déjà utilisé';

  @override
  String get hidden => 'Masqué';

  @override
  String get moveUp => 'Monter';

  @override
  String get moveDown => 'Descendre';

  @override
  String get work => 'Travail';

  @override
  String get sport => 'Sport';

  @override
  String get love => 'Relations';

  @override
  String get sleep => 'Sommeil';

  @override
  String get duration => 'Durée';

  @override
  String get minutes => 'min';

  @override
  String get hours => 'h';

  @override
  String get walk => 'Promenade';

  @override
  String get draft => 'Brouillon';

  @override
  String get savedState => 'Enregistré';

  @override
  String get dayEdit => 'Modifier';

  @override
  String get dayDiscard => 'Annuler les modifications';

  @override
  String get dayDiscardTitle => 'Supprimer le brouillon ?';

  @override
  String get dayDiscardHint =>
      'Les modifications non enregistrées de cette journée seront perdues. L’entrée enregistrée sera conservée.';

  @override
  String get dayDelete => 'Supprimer l’entrée';

  @override
  String dayDeleteTitle(String date) {
    return 'Supprimer l’entrée du $date ?';
  }

  @override
  String get dayDeleteHint =>
      'L’humeur, le texte de l’entrée, les évaluations et commentaires par domaine ainsi que le brouillon de cette journée seront supprimés. Les notes associées et l’historique de suivi seront conservés. Cette action est irréversible.';

  @override
  String get dayDeleted => 'Entrée supprimée';

  @override
  String get dayDraftError =>
      'Impossible d’enregistrer le brouillon sur l’appareil.';

  @override
  String get dayInvalidFields =>
      'Vérifie les valeurs des champs de chaque domaine';

  @override
  String get dayDeleteError => 'Impossible de supprimer l’entrée. Réessaie.';

  @override
  String get dayActions => 'Actions sur l’entrée';

  @override
  String get dayReadOnly => 'Lecture seule';

  @override
  String get dayOlderDrafts => 'Brouillons précédents';

  @override
  String get dayReadOnlyHint =>
      'Tu peux modifier uniquement les entrées d’aujourd’hui et des cinq jours précédents.';

  @override
  String get dayGoalAdd => 'Ajouter un objectif';

  @override
  String get dayGoalHint => 'Par exemple, se promener trois fois par semaine.';

  @override
  String get dayGoalWalk => 'Se promener davantage';

  @override
  String get dayGoalWork => 'Note sur le travail';

  @override
  String get dayGoalFrequency => 'Jours par semaine';

  @override
  String get dayGoalMinutes => 'Durée minimale par promenade';

  @override
  String get dayGoalSave => 'Enregistrer l’objectif';

  @override
  String get dayGoalEdit => 'Modifier l’objectif';

  @override
  String get dayGoalRemove => 'Supprimer l’objectif';

  @override
  String get dayGoalRule =>
      'Seules les entrées enregistrées de cette semaine comptent.';

  @override
  String get dayGoalError =>
      'Impossible de mettre à jour l’objectif. Réessaie.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count sur $target';
  }

  @override
  String get dayGoalWeek => 'Objectif de la semaine';

  @override
  String get areaNote => 'Note';

  @override
  String get invalidNumber => 'Saisis un nombre entier';

  @override
  String get manageHint =>
      'Touche un domaine pour le modifier. Fais glisser la poignée pour changer l’ordre.';

  @override
  String get removeArea => 'Retirer le domaine';

  @override
  String get removeAreaHint =>
      'Tes entrées précédentes seront conservées. Tu pourras rétablir ce domaine via « Ajouter un domaine ».';

  @override
  String get removeCycleHint =>
      'Les rappels du cycle seront également désactivés.';

  @override
  String get removeLoveHint => 'Le compteur avec emoji sera désactivé.';

  @override
  String get dragArea => 'Fais glisser pour réorganiser';

  @override
  String get areaTemplates => 'Domaines prédéfinis';

  @override
  String get restoreArea => 'Rétablir le domaine';

  @override
  String get customArea => 'Domaine personnalisé';

  @override
  String get removedAreas => 'Domaines retirés';

  @override
  String get activeArea => 'Déjà ajouté';

  @override
  String get enableArea => 'Ajouter au journal';

  @override
  String get privateTrackers => 'Suivi';

  @override
  String get privacyHint =>
      'Si tu actives la synchronisation, tes appareils vérifiés partagent les réglages et les valeurs quotidiennes du compteur. Les données du cycle restent sur cet appareil.';

  @override
  String get emojiCounter => 'Compteur';

  @override
  String get counterHint =>
      'S’affiche dans « Relations ». Choisis un symbole dont le sens n’est connu que de toi.';

  @override
  String get counterStats => 'Historique du compteur';

  @override
  String get counterUp => 'Augmenter de 1';

  @override
  String get counterDown => 'Diminuer de 1';

  @override
  String get activeDays => 'Jours actifs';

  @override
  String get totalCount => 'Total';

  @override
  String get week => 'Semaine';

  @override
  String get month => 'Mois';

  @override
  String get year => 'Année';

  @override
  String get withEvents => 'Jours avec événements';

  @override
  String get withoutEvents => 'Autres jours renseignés';

  @override
  String get noEvents => 'Aucun événement enregistré sur cette période';

  @override
  String get cycle => 'Cycle';

  @override
  String get cycleDay => 'Jour du cycle';

  @override
  String get periodDay => 'Jour des règles';

  @override
  String get estimatedStart => 'Prochaines règles estimées';

  @override
  String get estimateHint =>
      'Ces dates sont approximatives. Ne les utilise pas comme moyen de contraception.';

  @override
  String get periodStart => 'Début des règles';

  @override
  String get periodEnd => 'Fin des règles';

  @override
  String get periodHistory => 'Calendrier des règles';

  @override
  String get periodOverlap =>
      'Vérifie les dates. Les règles ne peuvent pas se chevaucher ni commencer à une date future.';

  @override
  String get flow => 'Flux';

  @override
  String get lightFlow => 'Léger';

  @override
  String get mediumFlow => 'Modéré';

  @override
  String get heavyFlow => 'Abondant';

  @override
  String get feeling => 'Comment te sens-tu ?';

  @override
  String get symptoms => 'Symptômes';

  @override
  String get pain => 'Douleurs';

  @override
  String get tired => 'Fatigue';

  @override
  String get bloating => 'Ballonnements';

  @override
  String get confirm => 'Confirmer';

  @override
  String get cancel => 'Annuler';

  @override
  String get cycleDayHint =>
      'Les détails sont enregistrés automatiquement avec l’entrée du jour.';

  @override
  String get addPeriod => 'Ajouter des règles';

  @override
  String get editPeriod => 'Modifier les dates';

  @override
  String get startDate => 'Date de début';

  @override
  String get endDate => 'Dernier jour';

  @override
  String get ongoing => 'En cours';

  @override
  String get removePeriod => 'Supprimer les dates';

  @override
  String get removePeriodHint =>
      'Seules les dates seront supprimées. Tes données quotidiennes seront conservées.';

  @override
  String get noPeriods =>
      'Ajoute les dates de tes dernières règles pour commencer le suivi.';

  @override
  String get cycleLength => 'Durée du cycle';

  @override
  String get periodLength => 'Durée des règles';

  @override
  String get daysUnit => 'jours';

  @override
  String get optional => 'Facultatif';

  @override
  String get cycleHint =>
      'Si tu connais les durées habituelles, indique-les en jours. Après trois cycles complets, les estimations se baseront sur tes derniers relevés.';

  @override
  String get reminder => 'Rappel privé';

  @override
  String get reminderHint =>
      'À la date de début estimée, sans détails personnels.';

  @override
  String get reminderBody => 'Prends un moment pour toi.';

  @override
  String get reminderError =>
      'Impossible de programmer le rappel. Vérifie que les notifications sont autorisées.';

  @override
  String get reminderTime => 'Heure du rappel';

  @override
  String get lengthError =>
      'Indique un nombre entier de jours. Les règles ne peuvent pas durer plus longtemps que le cycle.';

  @override
  String get cycleDetails => 'Suivi quotidien';

  @override
  String get areaIconTitle => 'Icône du domaine';

  @override
  String get areaQuestionLabel => 'Question pour la note';

  @override
  String get areaQuestionHint => 'Qu’est-ce qui t’a marqué ?';

  @override
  String get areaWorkPrompt => 'Qu’as-tu réussi aujourd’hui ?';

  @override
  String get areaSportPrompt => 'Comment s’est passé ton entraînement ?';

  @override
  String get areaLovePrompt => 'Qu’est-ce qui nous a rapprochés aujourd’hui ?';

  @override
  String get areaSleepPrompt => 'Comment as-tu dormi ?';

  @override
  String get areaPreviewTitle => 'Aperçu de la carte du journal';

  @override
  String get areaCreate => 'Créer un domaine';

  @override
  String get areaCreated => 'Domaine ajouté';

  @override
  String get areaFieldsTitle => 'Champs quotidiens';

  @override
  String get areaAddField => 'Ajouter un champ';

  @override
  String get areaEditField => 'Modifier le champ';

  @override
  String get areaRemoveField => 'Retirer le champ';

  @override
  String get areaRemoveFieldHint =>
      'Ce champ n’apparaîtra plus dans les nouvelles entrées. Les réponses précédentes seront conservées.';

  @override
  String get areaFieldName => 'Nom du champ';

  @override
  String get areaFieldDuplicate => 'Un champ porte déjà ce nom';

  @override
  String get areaFieldKind => 'Type de réponse';

  @override
  String get areaFieldNumber => 'Nombre';

  @override
  String get areaFieldText => 'Texte';

  @override
  String get areaFieldYesNo => 'Oui ou non';

  @override
  String get areaYes => 'Oui';

  @override
  String get areaNo => 'Non';

  @override
  String get areaFocus => 'Temps de concentration';

  @override
  String get areaMeetings => 'Nombre de réunions';

  @override
  String get areaDistance => 'Distance';

  @override
  String get areaTogether => 'Temps passé ensemble';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Agrandir la note';

  @override
  String get areaApplyNote => 'Retour à l’entrée du jour';

  @override
  String get areaDecimalHint =>
      'Saisis un nombre de 0 à 999 999 avec trois décimales au maximum.';

  @override
  String get areaNoteLimit => 'Jusqu’à 2 000 caractères';

  @override
  String get areaPreviousField => 'Champ d’une entrée précédente';

  @override
  String get areaAnswerHint => 'Ta réponse';

  @override
  String get areaFieldSample => 'Aperçu dans le journal';

  @override
  String get areaFieldOptional => 'Tous les champs sont facultatifs.';

  @override
  String get areaFieldAdded => 'Champ ajouté';

  @override
  String get areaGood => 'Bien';

  @override
  String get cycleNoEstimate =>
      'Pour obtenir une estimation, indique une date de début et la durée habituelle de ton cycle, ou saisis quatre dates de début.';

  @override
  String get cycleMissed =>
      'La date estimée est passée. Ajoute les dates manquantes pour actualiser l’estimation.';

  @override
  String get cycleOpen => 'À la fin de tes règles, indique le dernier jour.';

  @override
  String get privateOnly =>
      'L’enregistrement se fait séparément du journal. Les autres entrées du jour ne changeront pas.';

  @override
  String get editCheckIn => 'Modifier le suivi du jour';

  @override
  String get privateDraft =>
      'Tes modifications non enregistrées pour cette date sont incluses.';

  @override
  String get privateNoData => 'Aucun relevé à cette date';

  @override
  String get editCounter => 'Modifier le nombre';

  @override
  String get privateCounterHint =>
      'Choisis une date pour ajouter des événements ou modifier leur nombre. Remets le compteur à zéro pour retirer la marque.';

  @override
  String get privateRestore =>
      'Réactive le suivi pour voir ton historique. Les rappels restent désactivés jusqu’à ce que tu les réactives.';

  @override
  String get privateCounterHidden =>
      'Pour voir le compteur dans « Ma journée », affiche le domaine « Relations ».';

  @override
  String get voiceTitle => 'Note vocale';

  @override
  String get voiceStart => 'Démarrer l’enregistrement';

  @override
  String get voiceRecording => 'Enregistrement en cours';

  @override
  String get voicePaused => 'Enregistrement en pause';

  @override
  String get voiceResume => 'Reprendre l’enregistrement';

  @override
  String get voicePause => 'Mettre en pause';

  @override
  String get voiceFinish => 'Terminer l’enregistrement';

  @override
  String get voicePlay => 'Écouter l’enregistrement';

  @override
  String get voicePausePlay => 'Mettre la lecture en pause';

  @override
  String get voiceRedo => 'Réenregistrer';

  @override
  String get voiceHint =>
      'La synchronisation audio nécessite un accord distinct. Tu peux ajouter du texte à ton entrée.';

  @override
  String get voicePermission =>
      'Pour enregistrer une note vocale, autorise Denoti à accéder au micro dans les réglages du système.';

  @override
  String get voiceInterrupted =>
      'Enregistrement interrompu. Écoute-le avant de continuer.';

  @override
  String get voiceTooShort => 'Enregistrement trop court. Réessaie.';

  @override
  String get voiceLimit => 'La durée maximale de 10 minutes est atteinte.';

  @override
  String get voiceUnavailable =>
      'Aucun micro disponible. Vérifie le périphérique d’entrée.';

  @override
  String get voiceError => 'Audio indisponible. Réessaie.';

  @override
  String get voiceDraftSaved =>
      'Enregistrement vocal ajouté au brouillon du jour';

  @override
  String get mediaNoSpace =>
      'Espace insuffisant. Libère de l’espace et réessaie.';

  @override
  String get mediaAttach => 'Joindre à l’entrée';

  @override
  String get mediaDiscardTitle => 'Annuler les modifications ?';

  @override
  String get mediaDiscardHint =>
      'Les modifications non enregistrées de cette pièce jointe seront perdues. Ton entrée restera inchangée.';

  @override
  String get mediaDiscard => 'Annuler les modifications';

  @override
  String get inkTitle => 'Note manuscrite';

  @override
  String get inkPen => 'Stylo';

  @override
  String get inkEraser => 'Gomme';

  @override
  String get inkUndo => 'Annuler';

  @override
  String get inkRedo => 'Rétablir';

  @override
  String get inkClear => 'Tout effacer';

  @override
  String get inkPreview => 'Aperçu';

  @override
  String get inkEdit => 'Modifier le dessin';

  @override
  String get inkHint =>
      'Écris avec un stylet, le doigt ou la souris. Ta note sera enregistrée sous forme de dessin.';

  @override
  String get inkError => 'Impossible d’ouvrir le dessin.';

  @override
  String get inkColor => 'Couleur du stylo';

  @override
  String get inkSize => 'Épaisseur du trait';

  @override
  String get inkLimit =>
      'Nombre maximal de traits atteint. Annule un trait ou efface tout.';

  @override
  String get mediaVoice => 'Voix';

  @override
  String get mediaInk => 'À la main';

  @override
  String get mediaRemove => 'Retirer la pièce jointe';

  @override
  String get mediaRemoveHint => 'Les autres notes seront conservées.';

  @override
  String get mediaOpenError => 'Impossible d’ouvrir la pièce jointe. Réessaie.';

  @override
  String get mediaMicUsage =>
      'Denoti utilise le micro pour enregistrer des notes vocales à joindre à ta journée. La synchronisation audio nécessite un accord distinct.';

  @override
  String get voicePlaying => 'Lecture en cours';

  @override
  String get journalPromptTitle => 'Rappels du journal';

  @override
  String get journalPromptQuestion =>
      'Quand veux-tu qu’on te rappelle d’écrire ?';

  @override
  String get journalPromptBody =>
      'Comment s’est passée ta journée ? Prends un instant pour écrire.';

  @override
  String get journalMorning => 'Matin';

  @override
  String get journalNoon => 'Midi';

  @override
  String get journalEvening => 'Soir';

  @override
  String get journalCustomTime => 'Heure personnalisée';

  @override
  String get journalWeekdays => 'Jours de la semaine';

  @override
  String get journalChooseDay => 'Choisis au moins un jour de la semaine.';

  @override
  String get journalSkipSaved =>
      'Arrêter les rappels une fois la journée enregistrée';

  @override
  String get journalSameTime =>
      'Si deux horaires coïncident, tu ne recevras qu’une notification.';

  @override
  String get journalCustomHint =>
      'Tu peux combiner une heure personnalisée avec les autres rappels.';

  @override
  String get journalChooseTime => 'Choisis l’heure et les minutes.';

  @override
  String get journalPermissionHint =>
      'Autorise les notifications de Denoti pour recevoir des rappels.';

  @override
  String get journalTimeHint => 'Tu peux choisir plusieurs options.';

  @override
  String get journalChooseSlot => 'Choisis une heure de rappel.';

  @override
  String get journalSavedToday => 'Ta journée est déjà enregistrée.';

  @override
  String get journalOtherReminders => 'Autres rappels';

  @override
  String get goalsTitle => 'Mes objectifs';

  @override
  String get goalNew => 'Nouvel objectif';

  @override
  String get goalCreate => 'Créer un objectif';

  @override
  String get goalName => 'Nom de l’objectif';

  @override
  String get goalArea => 'Domaine';

  @override
  String get goalRuleTitle => 'Pour que la journée compte';

  @override
  String get goalNoteRule =>
      'Écris une note dans le domaine choisi. Une seule entrée par jour compte.';

  @override
  String get goalWalkRule =>
      'Dans « Sport », sélectionne « Promenade » et indique la durée.';

  @override
  String get goalNoteDays => 'Jours avec une note';

  @override
  String get goalWalkFrom => 'Promenades d’au moins';

  @override
  String get goalPrefs => 'Qu’est-ce que tu aimes ?';

  @override
  String get goalPark => 'Parc';

  @override
  String get goalMusic => 'Musique';

  @override
  String get goalFriends => 'Amis';

  @override
  String get goalPrefsHint =>
      'Les suggestions tiennent compte de tes préférences.';

  @override
  String get goalRemindDays => 'Jours de rappel';

  @override
  String get goalRemindHint =>
      'Tu peux progresser tous les jours de la semaine.';

  @override
  String get goalAlertBody =>
      'C’est le moment de faire un pas vers ton objectif.';

  @override
  String get goalEnd => 'Mettre fin à l’objectif';

  @override
  String get goalEndHint =>
      'Les rappels s’arrêteront. Tes progrès de cette semaine et des semaines précédentes resteront dans l’historique.';

  @override
  String get goalEnded => 'Objectif terminé';

  @override
  String get goalAdded => 'Objectif ajouté';

  @override
  String get goalThisWeek => 'Cette semaine';

  @override
  String get goalLastWeek => 'Semaine dernière';

  @override
  String get goalEmpty => 'Aucun objectif actif pour le moment';

  @override
  String get goalEmptyHint =>
      'Choisis un domaine et décide combien de jours par semaine tu souhaites y consacrer.';

  @override
  String get goalNoAreas =>
      'Pour créer un objectif, ajoute ou active un domaine dans les réglages.';

  @override
  String get goalIdea => 'Idée pour un nouvel objectif';

  @override
  String get goalWorkHint => 'Note ce que tu as accompli aujourd’hui.';

  @override
  String get goalParkHint => 'Emprunte un sentier familier au parc.';

  @override
  String get goalMusicHint =>
      'Écoute ta musique préférée pendant ta promenade.';

  @override
  String get goalFriendsHint => 'Invite tes amis à se promener avec toi.';

  @override
  String get goalCounted => 'Entrées prises en compte';

  @override
  String get goalNoEntries => 'Aucune entrée prise en compte pour le moment';

  @override
  String get goalReward => 'Ta récompense';

  @override
  String get goalRewardItems => 'Thème « Aube » et son « Vagues »';

  @override
  String get goalRewardHint =>
      'Ta récompense pour avoir atteint cet objectif est enregistrée. Les options de personnalisation seront disponibles plus tard.';

  @override
  String get goalArchived =>
      'Tu peux seulement consulter les semaines passées.';

  @override
  String get goalHistoryEmpty => 'Aucun objectif la semaine dernière';

  @override
  String get goalInactive =>
      'Ce domaine est masqué. Les rappels sont en pause.';

  @override
  String get goalProgressTitle => 'Progression de l’objectif';

  @override
  String get goalOpenEntry => 'Ouvrir l’entrée';

  @override
  String get goalCountedToday => 'La journée d’aujourd’hui compte déjà';

  @override
  String get calendarFirstTitle => 'Tes entrées apparaîtront ici';

  @override
  String get calendarFirstHint =>
      'Rédige ta première entrée pour la retrouver plus tard par date.';

  @override
  String get calendarFirstAction => 'Créer ma première entrée';

  @override
  String get calendarNoMatches =>
      'Aucune entrée ce mois-ci pour le domaine choisi.';

  @override
  String get calendarClearFilter => 'Afficher tous les domaines';

  @override
  String get calendarToday => 'Revenir à aujourd’hui';

  @override
  String get archiveWeek => 'Statistiques de la semaine';

  @override
  String get archiveWeekEmpty => 'Aucune entrée cette semaine.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Jours notés · $count sur $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Tu as donné une note de 4 ou 5 à $count jours sur $total.';
  }

  @override
  String get statsViewEntries => 'Voir toutes les entrées';

  @override
  String get statsBestMonth => 'Meilleur mois';

  @override
  String get statsStreak => 'Plus longue série (jours)';

  @override
  String get statsUnrated => 'Entrées sans note';

  @override
  String get statsRatings => 'Notes';

  @override
  String get statsPrevious => 'Période précédente';

  @override
  String get statsNext => 'Période suivante';

  @override
  String get statsCurrent => 'Période en cours';

  @override
  String get statsPeriod => 'Période de l’aperçu';

  @override
  String statsThrough(String date) {
    return 'Jusqu’au $date inclus';
  }

  @override
  String get statsYearEmpty => 'Aucune entrée cette année';

  @override
  String get statsSample => 'Exemple · Bilan de la semaine';

  @override
  String get statsStart => 'Qu’est-ce qui te met de bonne humeur ?';

  @override
  String get statsHint =>
      'Évalue ta journée et note ce que tu as fait. Après quelques jours, tu verras quand tu te sentais mieux.';

  @override
  String get statsChange =>
      'Par rapport aux mêmes jours de la semaine précédente';

  @override
  String get statsInsight => 'La semaine en bref';

  @override
  String statsPeak(String score) {
    return 'Meilleure humeur · $score sur 5';
  }

  @override
  String get statsNoRatings => 'Évalue ton humeur pour voir ta moyenne.';

  @override
  String get statsFieldSummary => 'Champs supplémentaires';

  @override
  String get statsAverage => 'Moyenne';

  @override
  String get statsWalks => 'Promenades';

  @override
  String get statsWalkTime => 'Temps de promenade';

  @override
  String get statsTimedWalks => 'Promenades avec durée renseignée';

  @override
  String get statsScaleNote =>
      'Seules les notes sur une même échelle sont comparées.';

  @override
  String get statsNoAreaScore =>
      'Aucune note pour ce domaine sur cette période.';

  @override
  String get statsRelated => 'Entrées associées';

  @override
  String get statsWalkMood => 'Promenades et humeur';

  @override
  String get statsWithWalk => 'Promenade indiquée';

  @override
  String get statsNoWalkMark => 'Aucune promenade indiquée';

  @override
  String get statsWalkMissing =>
      'Pour comparer, évalue ton humeur les jours où tu indiques une promenade et ceux où tu n’en indiques pas.';

  @override
  String get statsWalkCaution =>
      'Une semaine ne suffit pas pour tirer des conclusions. Tu as peut-être aussi fait des promenades sans les noter.';

  @override
  String get statsLocalTip => 'D’après tes entrées · Sur cet appareil';

  @override
  String statsWalkIdea(String minutes) {
    return 'Et si tu faisais une promenade de $minutes minutes ? Évalue ton humeur au retour.';
  }

  @override
  String get statsWalkPlan => 'Voir le programme de promenades';

  @override
  String get statsCreateWalk => 'Prévoir une promenade';

  @override
  String get statsEnableSport =>
      'Active le domaine « Sport » pour prévoir une promenade.';

  @override
  String get statsWalkDiff => 'Écart entre les notes moyennes d’humeur';

  @override
  String get statsRatedDays => 'Jours avec une note';

  @override
  String get statsWalkDays => 'Jours avec promenade indiquée';

  @override
  String get statsLowest => 'Note d’humeur la plus basse';

  @override
  String get planWhenAlert => 'Quand me prévenir';

  @override
  String get planAlertPast => 'L’heure du rappel est déjà passée.';

  @override
  String get planAlertMissing =>
      'Cette heure n’existe pas ce jour-là à cause du changement d’heure.';

  @override
  String get planAlertNone => 'Aucune notification à venir pour cette tâche.';

  @override
  String get planAlertSkip => 'Enregistrer sans notification ?';

  @override
  String get planAlertLater => 'Seuls les rappels à venir seront programmés.';

  @override
  String get planAlertFull =>
      'La file des notifications est pleine. Ouvre Denoti à l’approche de la date de la tâche pour actualiser le calendrier.';

  @override
  String get planSaved => 'Tâche enregistrée';

  @override
  String get planAlertScheduled => 'Notification programmée';

  @override
  String get planAlertNotSet => 'Notification non programmée';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes minutes avant';
  }

  @override
  String get planHourBefore => '1 heure avant';

  @override
  String get repeatReminderMonth =>
      'Si le jour choisi n’existe pas, le rappel est prévu le dernier jour du mois. Les dates suivantes restent inchangées.';

  @override
  String get repeatAlarmMonth =>
      'Si le jour choisi n’existe pas, l’alarme sonne le dernier jour du mois. Les dates suivantes restent inchangées.';

  @override
  String get repeatTaskCount =>
      'Chaque tâche prévue compte une fois, même si tu la sautes.';

  @override
  String get repeatReminderCount =>
      'Chaque horaire de rappel compte séparément. Une pause ne repousse pas la fin du calendrier.';

  @override
  String get repeatAlarmCount =>
      'Chaque alarme prévue compte une fois. La reporter n’ajoute pas de répétition.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Par jour – $times · Jours prévus – $days';
  }

  @override
  String get repeatLastAlert => 'Dernière notification';

  @override
  String get repeatLastAlarm => 'Dernière alarme';

  @override
  String get soundRemoveFailed => 'Impossible de supprimer le son. Réessaie.';

  @override
  String get soundFromArea => 'Son du domaine';

  @override
  String get soundFromGroup => 'Son du groupe';

  @override
  String get soundForReminder => 'Pour ce rappel';

  @override
  String get scheduleStartHint => 'Le calendrier commence ce jour-là.';

  @override
  String get scheduleEndTitle => 'Date de fin';

  @override
  String get scheduleEndHint =>
      'Cette journée est comprise dans le calendrier.';

  @override
  String get scheduleChooseEnd => 'Choisis une date';

  @override
  String scheduleTaskAt(String time) {
    return 'Tâche à $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Choisis une date de début antérieure ou égale à la date de fin.';

  @override
  String get notesAllTab => 'Tout';

  @override
  String get notesFolders => 'Dossiers';

  @override
  String get notesFolder => 'Dossier';

  @override
  String get notesFolderName => 'Nom du dossier';

  @override
  String get notesUnfiled => 'Sans dossier';

  @override
  String get notesMyFolders => 'Mes dossiers';

  @override
  String get notesByDate => 'Par date';

  @override
  String get notesNewFolder => 'Nouveau dossier';

  @override
  String get notesEditFolder => 'Modifier le dossier';

  @override
  String get notesFolderColor => 'Couleur du dossier';

  @override
  String get notesMoveFolder => 'Déplacer le dossier';

  @override
  String get notesMove => 'Déplacer vers un dossier';

  @override
  String get notesDeleteFolder => 'Supprimer le dossier ?';

  @override
  String get notesDeleteFolderHint =>
      'Les notes iront dans « Sans dossier ». Les sous-dossiers remonteront d’un niveau.';

  @override
  String get notesSorting => 'Ordre de tri';

  @override
  String get notesSortName => 'Par nom';

  @override
  String get notesSortChanged => 'Modification';

  @override
  String get notesSortNew => 'Plus récents en premier';

  @override
  String get notesSortOld => 'Plus anciens en premier';

  @override
  String get notesSortManual => 'Ordre personnalisé';

  @override
  String get notesFolderSearch => 'Rechercher un dossier';

  @override
  String get notesEmptyFolder => 'Dossier vide';

  @override
  String get notesSubfolders => 'Sous-dossiers';

  @override
  String get notesLinkDay => 'Associer à un jour';

  @override
  String get notesCreate => 'Créer une note';

  @override
  String get notesEmptyTitle => 'Note ta première pensée';

  @override
  String get notesEmptyBody => 'Commencez par quelques mots.';

  @override
  String get notesSearch => 'Rechercher dans les notes';

  @override
  String get notesPinned => 'Épinglées';

  @override
  String get notesRecent => 'Récentes';

  @override
  String get notesResults => 'Résultats de recherche';

  @override
  String get notesNoResults => 'Aucune note trouvée';

  @override
  String get notesClearSearch => 'Effacer la recherche';

  @override
  String get notesTitle => 'Titre';

  @override
  String get notesBody => 'Écris ce qui te vient à l’esprit…';

  @override
  String get notesSaving => 'Enregistrement…';

  @override
  String get notesSaveError =>
      'Impossible d’enregistrer la note. Ton texte est toujours dans l’éditeur.';

  @override
  String get notesPin => 'Épingler la note';

  @override
  String get notesUnpin => 'Désépingler la note';

  @override
  String get notesDelete => 'Supprimer la note';

  @override
  String get notesDeleteTitle => 'Supprimer cette note ?';

  @override
  String get notesDeleteBody =>
      'La note et ses liens seront supprimés. Ton journal et tes tâches resteront inchangés.';

  @override
  String get notesActionError =>
      'Impossible de mettre à jour les notes. Réessaie.';

  @override
  String get notesEmptyError =>
      'Ajoute un titre ou du texte pour enregistrer la note.';

  @override
  String get notesEdit => 'Modifier la note';

  @override
  String get noteLink => 'Associer';

  @override
  String get noteLinkTitle => 'Associer la note';

  @override
  String get noteLinkHint => 'Tu peux ajouter plusieurs liens.';

  @override
  String get noteUnlink => 'Dissocier';

  @override
  String get noteLinkTask => 'Choisir une tâche';

  @override
  String get noteLinkArea => 'Choisir un domaine';

  @override
  String get noteLinkDay => 'Choisir un jour';

  @override
  String get noteLinkSeries => 'Toute la série';

  @override
  String get noteLinkOnce => 'Cette fois seulement';

  @override
  String get noteLinkDayHint =>
      'L’association à un jour ne modifie ni son évaluation ni les statistiques.';

  @override
  String get noteLinkNoResults => 'Aucun résultat';

  @override
  String get notesForDay => 'Notes du jour';

  @override
  String get notesAll => 'Toutes les notes';

  @override
  String get notesLinkExisting => 'Associer une note existante';

  @override
  String get notesNoneForDay => 'Pas encore de notes pour cette date';

  @override
  String get notesLinkEmpty => 'Aucune autre note à associer';

  @override
  String get notesUnlinkDayHint =>
      'La note restera dans la liste et conservera ses autres liens.';

  @override
  String get notesForDayFilter => 'Ce jour';

  @override
  String get notesForArea => 'Notes du domaine';

  @override
  String get notesAllInArea => 'Tout le domaine';

  @override
  String notesOnDate(String date) {
    return 'Du $date';
  }

  @override
  String get notesNoneForArea => 'Pas encore de notes dans ce domaine';

  @override
  String get notesNoneForAreaDay =>
      'Aucune note dans ce domaine pour le jour sélectionné';

  @override
  String get notesUnlinkAreaHint =>
      'La note et ses autres liens seront conservés.';

  @override
  String get notesInactiveArea =>
      'Ce domaine est masqué ou supprimé. Rétablis-le dans « Ma journée » pour y associer des notes.';

  @override
  String get notesCreateHere => 'Créer ici';

  @override
  String get notesNoActiveAreas =>
      'Ajoute un domaine dans « Jour » pour y associer des notes.';

  @override
  String get notesLinkAreaDay =>
      'La note sera associée à la fois au domaine et au jour sélectionné.';

  @override
  String get notesForTask => 'Notes de la tâche';

  @override
  String get notesThisOccurrence => 'Cette occurrence';

  @override
  String get notesNoneForTask => 'Pas encore de notes pour cette tâche';

  @override
  String get notesNoneForOccurrence =>
      'Pas encore de notes pour cette occurrence';

  @override
  String get notesNoneForSeries =>
      'Aucune note n’est encore associée à toute la série';

  @override
  String get notesUnlinkTaskHint =>
      'La note et ses autres liens seront conservés.';

  @override
  String get notesUnlinkSeriesHint =>
      'La note ne s’appliquera plus à toute la série. Les liens avec les occurrences individuelles seront conservés.';

  @override
  String get notesAttachSeriesHint =>
      'La note sera disponible pour toutes les occurrences de cette tâche.';

  @override
  String get notesAttachOccurrenceHint =>
      'La note sera associée uniquement à cette occurrence.';

  @override
  String get notesTaskUnavailable => 'Cette occurrence n’est plus disponible.';

  @override
  String get notesTaskCalendarHint => 'Choisis un jour où la tâche est prévue.';

  @override
  String get notesTextMode => 'Texte';

  @override
  String get notesReadMode => 'Lire';

  @override
  String get notesFormatting => 'Mise en forme';

  @override
  String get notesPlain => 'Sans mise en forme';

  @override
  String get notesHeading => 'Titre';

  @override
  String get notesBold => 'Gras';

  @override
  String get notesItalic => 'Italique';

  @override
  String get notesBullets => 'Liste à puces';

  @override
  String get notesNumbered => 'Liste numérotée';

  @override
  String get notesChecklist => 'Liste à cocher';

  @override
  String get notesQuote => 'Citation';

  @override
  String get notesCode => 'Code';

  @override
  String get notesStrike => 'Barré';

  @override
  String get notesLargerText => 'Agrandir le texte';

  @override
  String get notesNormalText => 'Taille de texte normale';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get notesUndo => 'Annuler';

  @override
  String get notesRedo => 'Rétablir';

  @override
  String get notesImportFile => 'Importer un .md';

  @override
  String get notesExportFile => 'Enregistrer en .md';

  @override
  String get notesFilePreview => 'Lecture seule';

  @override
  String get notesFileCopyHint =>
      'Denoti ajoutera une copie. Le fichier d’origine restera intact.';

  @override
  String get notesFileAdd => 'Ajouter aux notes';

  @override
  String get notesFileInvalid =>
      'Choisis un fichier texte .md ou .markdown encodé en UTF-8.';

  @override
  String get notesFileTooLarge => 'Choisis un fichier de 2 Mo maximum.';

  @override
  String get notesFileEmpty => 'Le fichier ne contient pas de texte.';

  @override
  String get notesFileReadError => 'Impossible de lire le fichier.';

  @override
  String get notesFileChooseAnother => 'Choisir un autre fichier';

  @override
  String get notesFileWriteError =>
      'Impossible d’enregistrer le fichier. Choisis un autre emplacement ou réessaie.';

  @override
  String get notesFileSaved => 'Fichier enregistré';

  @override
  String get notesFileExportTitle => 'Enregistrer dans un fichier';

  @override
  String get notesFileExportHint =>
      'Le fichier contiendra uniquement le titre et le texte. Les liens resteront dans Denoti. Le mot de passe de l’appli ne protégera pas le fichier.';

  @override
  String get notesFileBack => 'Retour à la note';

  @override
  String get notesFileName => 'Nom du fichier';

  @override
  String get notesFileDuplicate =>
      'Cette note existe déjà. Si tu continues, une autre copie sera créée.';

  @override
  String get notesFileUnsupported =>
      'La sélection de fichiers est indisponible sur cet appareil.';

  @override
  String get hideKeyboard => 'Masquer le clavier';

  @override
  String get localDevice => 'Entrées sur cet appareil uniquement';

  @override
  String get settingsDevice => 'Sur cet appareil';

  @override
  String get storagePrivacy =>
      'Vos entrées sont enregistrées sur cet appareil. Avec votre accord, Denoti synchronise les modifications entre appareils vérifiés avec un chiffrement de bout en bout. Le serveur les supprime dès confirmation de leur enregistrement, au plus tard après 30 jours.';

  @override
  String get welcomeTasksDetail => 'Tâches ponctuelles et récurrentes.';

  @override
  String get subtaskList => 'Sous-tâches';

  @override
  String get subtaskAdd => 'Ajouter une sous-tâche';

  @override
  String get subtaskEdit => 'Modifier la sous-tâche';

  @override
  String get subtaskDetails => 'Description';

  @override
  String get subtaskClose => 'Terminer la sous-tâche';

  @override
  String get subtaskRemoved => 'Sous-tâche terminée';

  @override
  String get areaCloseToday => 'Marquer comme terminé pour ce jour';

  @override
  String get areaReopenToday => 'Annuler la marque de fin';

  @override
  String get areaClosedToday => 'Domaine terminé pour ce jour';

  @override
  String get areaUndo => 'Annuler';

  @override
  String get timerNotifications => 'Notifications du minuteur';

  @override
  String get timerLockScreen => 'Afficher sur l’écran verrouillé';

  @override
  String get timerLockDenied =>
      'Autorise les activités en direct pour Denoti dans les réglages de l’iPhone.';

  @override
  String get timerLockFailed =>
      'Impossible d’afficher le minuteur sur l’écran verrouillé.';

  @override
  String get timerNextTask => 'Suivante';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Reprendre';

  @override
  String get timerEndedBody =>
      'Le temps est écoulé. Consulte le minuteur dans Denoti.';

  @override
  String get buildLabel => 'Build';

  @override
  String get workTimer => 'Minuteur';

  @override
  String get workEndTime => 'Heure de fin';

  @override
  String get workTimerReset => 'Réinitialiser le minuteur';

  @override
  String get workTimerResetHint =>
      'Le minuteur et le temps écoulé seront remis à zéro.';

  @override
  String get workTimerExpired => 'Temps écoulé';

  @override
  String get workTimerAlert => 'Me prévenir à la fin';

  @override
  String get workTimerRunning => 'En cours';

  @override
  String get subtaskClearConfirm =>
      'Terminer cette tâche et conserver ses sous-tâches ?';

  @override
  String get workScheduleConfirm =>
      'La modification du calendrier supprimera certaines occurrences, leurs minuteurs et leurs sous-tâches. Enregistrer les modifications ?';

  @override
  String get healthIntegrations => 'Intégrations';

  @override
  String get healthAutoImport => 'Ajouter automatiquement au journal';

  @override
  String get healthAutoHint =>
      'La durée du sommeil ainsi que le type et la durée de chaque entraînement sont mis à jour automatiquement, y compris pour les jours précédents. Si la synchronisation est activée, ces données sont envoyées à vos appareils de confiance.';

  @override
  String get healthAutoRemove =>
      'Supprimer les totaux automatiques des catégories désactivées du journal et des appareils synchronisés ? Les entrées manuelles seront conservées.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Entraînements';

  @override
  String get healthHint =>
      'Consulte les données sélectionnées sur cet iPhone. Denoti ne les enregistre pas dans ton journal et ne les envoie à aucun serveur.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'Dans Santé, ouvre ton profil → Apps et services → Connect. Autorise l’enregistrement de ton sommeil et de tes entraînements. Laisse Garmin Connect ouvert pendant la synchronisation de ta montre. Dans Denoti, autorise la lecture des données de ton choix.';

  @override
  String get healthSourceReview =>
      'Reviens dans Denoti. L’aperçu ouvert se met à jour automatiquement. Si deux sources affichent le même entraînement, ajoute-le une seule fois.';

  @override
  String get healthSources => 'Sources de données';

  @override
  String get healthSourceSetup => 'Comment connecter les apps';

  @override
  String get healthStravaGuide =>
      'Dans Strava, va dans Vous → Paramètres → Gérer les applications et les appareils → Health. Touche « + » puis « Connect », autorise l’enregistrement de tes entraînements et active « Send to Health ».';

  @override
  String get healthPolarGuide =>
      'Dans Polar Flow, va dans Plus → Réglages généraux et active Apple Health. Autorise l’enregistrement de ton sommeil et de tes entraînements. Si aucune donnée ne s’affiche, touche « Synchroniser maintenant ».';

  @override
  String get healthOuraGuide =>
      'Dans le menu Oura, va dans Paramètres → Partage de données → Apple Health et active « Connect to Health ». Autorise l’enregistrement de tes entraînements et de ton sommeil, y compris les phases de sommeil. À partir de la Gen3, un abonnement Oura actif est nécessaire.';

  @override
  String get healthSleepStages => 'Phases de sommeil';

  @override
  String get healthSleepCore => 'Sommeil léger';

  @override
  String get healthSleepDeep => 'Sommeil profond';

  @override
  String get healthSleepREM => 'Sommeil paradoxal';

  @override
  String get healthSleepUnspecified => 'Phase non précisée';

  @override
  String get healthAllSources => 'Toutes les sources';

  @override
  String get healthWorkoutDuplicate =>
      'Plusieurs sources ont peut-être enregistré le même entraînement. Choisis l’entrée que tu veux ajouter.';

  @override
  String get healthRead => 'Demander l’accès et afficher';

  @override
  String get healthUnavailable =>
      'Apple Santé est indisponible sur cet appareil.';

  @override
  String get healthEmpty => 'Aucun enregistrement disponible';

  @override
  String get healthHelp =>
      'Vérifie l’accès de Denoti dans Santé → Profil → Apps. Tu peux toujours saisir des données manuellement.';

  @override
  String get healthError => 'Lecture impossible. Réessaie.';

  @override
  String get healthCancelled => 'Demande annulée.';

  @override
  String get healthSleepWindow =>
      'Le sommeil nocturne est rattaché au jour du réveil. Vous pouvez ajouter les siestes séparément.';

  @override
  String get healthOverlap =>
      'Les entraînements qui se chevauchent sont exclus du total.';

  @override
  String get healthWalking => 'Marche';

  @override
  String get healthRunning => 'Course à pied';

  @override
  String get healthCycling => 'Vélo';

  @override
  String get healthSwimming => 'Natation';

  @override
  String get healthOtherWorkout => 'Autre entraînement';

  @override
  String get healthTotal => 'Total';

  @override
  String get healthPreview => 'Aperçu';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Musculation';

  @override
  String get healthHiking => 'Randonnée';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthHiit => 'Intervalles à haute intensité';

  @override
  String get healthElliptical => 'Vélo elliptique';

  @override
  String get healthRowing => 'Aviron';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Ajouter à la journée';

  @override
  String get healthSkip => 'Ignorer';

  @override
  String get healthAdded => 'Ajouté à la journée';

  @override
  String get healthSkipped => 'Ignoré';

  @override
  String get healthKeep => 'Garder la saisie manuelle';

  @override
  String get healthSeparate => 'Compter séparément';

  @override
  String get healthConflict => 'Déjà compté ?';

  @override
  String get healthConflictHint =>
      'S’il s’agit d’un autre entraînement, comptez-le séparément. Votre saisie et le minuteur resteront inchangés.';

  @override
  String get healthManual => 'Saisie manuelle';

  @override
  String get healthReplace =>
      'Remplacer l’entraînement qui chevauche celui-ci ?';

  @override
  String get healthReplaceHint =>
      'Seul l’entraînement sélectionné sera pris en compte dans le total.';

  @override
  String get healthShowSport => 'Afficher « Exercice » dans « Ma journée »';

  @override
  String get healthClear => 'Effacer les choix d’entraînement';

  @override
  String get healthClearHint =>
      'Effacer tous les choix enregistrés pour ce journal sur cet iPhone ? Les données de Santé et les saisies manuelles resteront inchangées.';

  @override
  String get healthMissing =>
      'Certains entraînements confirmés sont indisponibles. Vérifie tes données et tes autorisations dans l’app Santé.';

  @override
  String get healthClearDay => 'Effacer les choix de cette journée';

  @override
  String get healthClearDayHint =>
      'Effacer les choix d’entraînement de cette journée sur cet iPhone ? Les saisies manuelles et les données de Santé resteront inchangées.';

  @override
  String get healthWorkoutHint =>
      'Sur cet iPhone, seuls les entraînements confirmés s’affichent dans « Exercice ». Vos données de santé ne sont jamais envoyées au serveur.';

  @override
  String get healthFrom => 'Depuis l’app Santé d’Apple';

  @override
  String get healthReview => 'Vérifier les entraînements';

  @override
  String get healthNight => 'Sommeil nocturne';

  @override
  String get healthNap => 'Sieste';

  @override
  String get healthReviewSleep => 'Vérifier le sommeil';

  @override
  String get healthSleepHint =>
      'Seuls les relevés confirmés apparaissent dans « Sommeil » sur cet iPhone. Vos données restent sur cet appareil.';

  @override
  String get healthSleepManual =>
      'Une saisie manuelle existe déjà. Vous pouvez la conserver ou afficher les données de sommeil de l’app Santé séparément. La durée ne sera comptée qu’une fois.';

  @override
  String get healthSleepSeparate => 'Afficher séparément';

  @override
  String get healthSleepOverlap =>
      'Choisissez une seule source par période de sommeil.';

  @override
  String get healthSleepReplace =>
      'Remplacer la source choisie pour cette période de sommeil ?';

  @override
  String get healthShowSleep => 'Afficher « Sommeil » dans « Ma journée »';

  @override
  String get healthSleepMissing =>
      'Certains relevés de sommeil sont indisponibles. Vérifiez vos données et vos autorisations dans l’app Santé.';

  @override
  String get healthClearSleep => 'Effacer les choix de sommeil';

  @override
  String get healthClearSleepDay =>
      'Effacer les choix de sommeil de cette journée';

  @override
  String get healthClearSleepHint =>
      'Effacer les choix de sommeil de ce journal sur cet iPhone ? Les saisies manuelles et les données de Santé resteront inchangées.';

  @override
  String get healthClearSleepDayHint =>
      'Effacer les choix de sommeil de cette journée ? Les saisies manuelles et les données de Santé resteront inchangées.';

  @override
  String get healthAsNap => 'Marquer comme sieste';

  @override
  String get healthAsNight => 'Marquer comme sommeil nocturne';
}
