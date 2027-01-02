// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class StringsDe extends Strings {
  StringsDe([String locale = 'de']) : super(locale);

  @override
  String get welcomeTitle => 'Was macht deinen\nTag besser?';

  @override
  String get welcomeJournal => 'Stimmung und Notizen';

  @override
  String get welcomeJournalDetail => 'Bewerte Arbeit, Sport und Beziehungen.';

  @override
  String get welcomePlans => 'Wiederkehrende Pläne';

  @override
  String get welcomePlansDetail => 'Aufgaben, Erinnerungen und Wecker.';

  @override
  String get welcomeStats => 'Statistik und Kalender';

  @override
  String get welcomeStatsDetail => 'Wann war deine Stimmung besser?';

  @override
  String get localPhone => 'Einträge bleiben auf deinem Handy';

  @override
  String get localMac => 'Einträge bleiben auf deinem Mac';

  @override
  String get localDetail => 'Kostenlos und ohne Anmeldung.';

  @override
  String get sync => 'Geräte synchronisieren';

  @override
  String get syncDetail => 'Demnächst · 5 US-\$ im Monat';

  @override
  String get syncPrivacy =>
      'Der Server speichert verschlüsselte Änderungen bis zur Zustellung, höchstens 30 Tage.';

  @override
  String get syncOnlineOnly =>
      'Beide Geräte müssen gleichzeitig online sein. Änderungen bleiben auf dem Gerät, auf dem du sie vorgenommen hast, bis das andere Gerät den Empfang bestätigt.';

  @override
  String get syncConsentRequired =>
      'Für die zeitversetzte Zustellung ist deine erneute Zustimmung erforderlich.';

  @override
  String get syncQueueConsent => 'Zeitversetzte Zustellung aktivieren';

  @override
  String get syncQueueTerms =>
      'Beim Öffnen empfängt Denoti Änderungen automatisch, auch wenn das andere Gerät offline ist. Die Synchronisierung ist Ende-zu-Ende-verschlüsselt. Wenn du sie ausschaltest, stoppt der Austausch. Der Server löscht bereits empfangene Änderungen, sobald das Zielgerät die Speicherung bestätigt, spätestens nach 30 Tagen.';

  @override
  String get authTitle => 'Konto';

  @override
  String get authLocal => 'Lokaler Modus';

  @override
  String get authLocalInfo =>
      'Nach der Anmeldung synchronisiert Denoti den Verlauf, Änderungen und Löschungen automatisch zwischen Geräten desselben Kontos. Das gilt nur für beidseitig ausgewählte Kategorien. Je nach Auswahl gehören auch die Tageswerte des Zählers und Aufgabenverknüpfungen mit „Beziehungen“ dazu.';

  @override
  String get authUnavailable =>
      'Die Anmeldung ist in dieser Version noch nicht eingerichtet.';

  @override
  String get authSignIn => 'Ohne Denoti-Passwort anmelden';

  @override
  String get authEnter => 'Bei Denoti anmelden';

  @override
  String authContinueWith(String provider) {
    return 'Mit $provider anmelden';
  }

  @override
  String get authConnected => 'Angemeldet';

  @override
  String get authMethods => 'Anmeldemethoden';

  @override
  String get authCode => 'Einmalcode';

  @override
  String get authCodeHint =>
      'Kopiere den 12-stelligen Code von der Denoti-Seite im Browser und füge ihn hier innerhalb von 2 Minuten ein.';

  @override
  String get authCodeInvalid =>
      'Der Code ist ungültig oder abgelaufen. Starte die Anmeldung erneut.';

  @override
  String get authLink => 'Anmeldemethode hinzufügen';

  @override
  String get authConfirmLink =>
      'Diese Anmeldemethode zum aktuellen Profil hinzufügen? Verwende nur dein eigenes Konto.';

  @override
  String get authConflict =>
      'Diese Anmeldemethode ist bereits mit einem anderen Profil verknüpft oder wurde schon hinzugefügt.';

  @override
  String get authError => 'Anmeldung fehlgeschlagen. Versuche es erneut.';

  @override
  String get authSignOut => 'Abmelden';

  @override
  String get authSessionEnded =>
      'Deine Sitzung ist abgelaufen. Melde dich erneut an.';

  @override
  String get authSignOutError =>
      'Die Sitzung auf dem Server konnte nicht beendet werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get trustTitle => 'Vertrauenswürdige Geräte';

  @override
  String get trustStart => 'Erneut verbinden';

  @override
  String get trustHere => 'Dieses Gerät';

  @override
  String get trustReady => 'Vertrauenswürdig';

  @override
  String get trustRefresh => 'Liste aktualisieren';

  @override
  String get trustRevoke => 'Zugriff entziehen';

  @override
  String get trustRevokeHint =>
      'Das Gerät wird abgemeldet. Lokale Einträge bleiben erhalten. Melde dich dort erneut an, um die Verbindung wiederherzustellen.';

  @override
  String get trustReset => 'Geräteschlüssel ändern';

  @override
  String get trustResetHint =>
      'Der aktuelle Schlüssel wird gelöscht und die Sitzung beendet. Melde dich erneut an, um einen neuen Schlüssel zu erstellen.';

  @override
  String get trustDelete => 'Profil löschen';

  @override
  String get trustDeleteHint =>
      'Dein Profil, deine Anmeldemethoden und alle Sitzungen auf allen Geräten werden dauerhaft gelöscht. Lokale Einträge bleiben erhalten.';

  @override
  String get trustError =>
      'Der Zugriff konnte nicht bestätigt werden. Aktualisiere die Liste und versuche es erneut.';

  @override
  String get trustUnlock => 'Zugriff auf den Schlüsselbund erlauben';

  @override
  String get trustUnlockHint =>
      'Erlaube Denoti, die gespeicherte Sitzung im macOS-Schlüsselbund zu lesen. Gib dein Passwort nur im Systemdialog ein.';

  @override
  String get syncAwaitingPair =>
      'Melde dich auf einem anderen Gerät mit demselben Konto an. Die Synchronisierung startet automatisch.';

  @override
  String get syncUpdateDevice =>
      'Aktualisiere und öffne Denoti auf dem anderen Gerät.';

  @override
  String get trustVaultError =>
      'Der sichere Speicher ist nicht verfügbar. Entsperre dein Gerät und versuche es erneut.';

  @override
  String get trustSignOutHint =>
      'Beim Abmelden wird der Schlüssel dieses Geräts gelöscht. Lokale Einträge bleiben erhalten.';

  @override
  String get syncConflicts => 'Widersprüchliche Änderungen';

  @override
  String get syncConflictHint =>
      'Wähle die Version aus, die du behalten möchtest. Andere Felder bleiben unverändert.';

  @override
  String get syncNoConflicts => 'Alle Konflikte sind gelöst.';

  @override
  String get syncQueue => 'Ausstehende Übertragungen';

  @override
  String get syncToSend => 'Versand ausstehend';

  @override
  String get syncOnServer => 'Auf dem Server';

  @override
  String get syncNeedsChoice => 'Auswahl erforderlich';

  @override
  String get syncCompare => 'Versionen vergleichen';

  @override
  String get syncDecideLater => 'Später entscheiden';

  @override
  String get syncOtherDevice => 'Anderes Gerät';

  @override
  String get syncMergeManually => 'Manuell zusammenführen';

  @override
  String get syncKeepBoth => 'Beide behalten';

  @override
  String get syncPreview => 'Vorschau';

  @override
  String get syncOriginal => 'Original';

  @override
  String get syncCopy => 'Kopie';

  @override
  String get syncLinks => 'Verknüpfungen';

  @override
  String get syncNoLinks => 'Keine Verknüpfungen';

  @override
  String get syncChoose => 'Diese Version behalten';

  @override
  String get syncRemoved => 'Eintrag löschen';

  @override
  String get syncKeep => 'Eintrag behalten';

  @override
  String get syncCleared => 'Feld leeren';

  @override
  String get syncLocalVersion => 'Auf diesem Gerät';

  @override
  String get syncStale =>
      'Der Eintrag hat sich geändert. Prüfe die Versionen noch einmal.';

  @override
  String get syncAreaName => 'Name des Bereichs';

  @override
  String get syncAreaIcon => 'Symbol des Bereichs';

  @override
  String get syncAreaQuestion => 'Frage zum Bereich';

  @override
  String get syncCounterValue => 'Tageswert des Zählers';

  @override
  String get syncRelationshipLink => 'Aufgabenverknüpfung mit „Beziehungen“';

  @override
  String get syncEntry => 'Eintrag';

  @override
  String get syncQueueHint =>
      'Änderungen bleiben auf diesem Gerät in der Warteschlange, bis jedes Zielgerät die Speicherung bestätigt. Bei zeitversetzter Zustellung speichert der Server die Änderungen verschlüsselt für höchstens 30 Tage.';

  @override
  String get syncStart => 'Synchronisierung aktivieren';

  @override
  String get syncScope =>
      'Verifizierte Geräte synchronisieren den gespeicherten Verlauf, neue Einträge, Änderungen und Löschungen nur für Kategorien, die auf beiden Geräten aktiviert sind. Dazu können die Einstellungen und Tageswerte des Zählers sowie Aufgabenverknüpfungen mit „Beziehungen“ gehören.';

  @override
  String get syncCategories => 'Synchronisierung nach Kategorien';

  @override
  String get syncCategoriesHint =>
      'Deine Auswahl gilt für dieses Gerät. Verlauf, neue Einträge, Änderungen und Löschungen werden nur für Kategorien synchronisiert, die auf beiden Geräten aktiviert sind. Schaltest du eine Kategorie aus, werden auch die davon abhängigen Kategorien deaktiviert. Lokale Daten bleiben erhalten. Anhänge aktivierst du separat.';

  @override
  String syncRequires(String categories) {
    return 'Aktiviere zuerst $categories';
  }

  @override
  String get syncCatDay => 'Stimmung und Text des Tages';

  @override
  String get syncCatAreas => 'Bereiche, Felder und Reihenfolge';

  @override
  String get syncCatEntries => 'Einträge und Bewertungen der Bereiche';

  @override
  String get syncCatPlans => 'Aufgaben, Wiederholungen und Teilaufgaben';

  @override
  String get syncCatNotes => 'Notizen und Verknüpfungen';

  @override
  String get syncCatTimers => 'Timer';

  @override
  String get syncCatGoals => 'Ziele und Belohnungen';

  @override
  String get syncCatReminders => 'Erinnerungen und Hinweise';

  @override
  String get syncCatAlarms => 'Wecker';

  @override
  String get syncCatCounter => 'Zähler und Tageswerte';

  @override
  String get syncCatRelationships => 'Aufgabenverknüpfungen mit „Beziehungen“';

  @override
  String get syncCatRules => 'Regeln für App-Zeitlimits';

  @override
  String get syncCatPreferences => 'Sprache, Design und Statistikkarten';

  @override
  String get syncAttachments => 'Sprachnotizen und Zeichnungen';

  @override
  String get syncAttachmentsHint =>
      'Auf beiden kompatiblen Geräten separat aktivieren.';

  @override
  String get syncAttachmentsConsent =>
      'Verifizierte Geräte synchronisieren Sprachnotizen und Zeichnungen aller gespeicherten Tage, auch frühere Einträge, Änderungen und Löschungen. Entwürfe und Dateien über 5 MiB bleiben hier. Beim Ausschalten bleiben gespeicherte Kopien erhalten.';

  @override
  String get syncAttachmentsLarge => 'Lokale Dateien über 5 MiB';

  @override
  String get syncAttachmentKeep => 'Anhang behalten';

  @override
  String get syncExcluded =>
      'Notizen und andere Einträge im Bereich „Beziehungen“, Zyklusdaten, Entwürfe, Gesundheitsdaten und Sicherheitseinstellungen bleiben auf diesem Gerät. Für Sprachnotizen und Zeichnungen ist eine separate Zustimmung nötig.';

  @override
  String get syncWaiting => 'Warten auf Synchronisierung';

  @override
  String get syncSending => 'Änderungen werden gesendet…';

  @override
  String get syncOnline => 'Verbunden';

  @override
  String get syncRetrying => 'Automatischer Neuversuch';

  @override
  String get syncLastExchange => 'Letzte erfolgreiche Synchronisierung';

  @override
  String get syncNever => 'Noch nicht synchronisiert';

  @override
  String get syncQueued => 'Davon auf dem Server';

  @override
  String get syncExpires => 'Nächster Fristablauf';

  @override
  String get syncNoPackets => 'Warteschlange leer';

  @override
  String get syncRecovering => 'Erneuter Abgleich';

  @override
  String get syncFailed => 'Synchronisierung fehlgeschlagen';

  @override
  String get syncConnectionError =>
      'Prüfe deine Internetverbindung und ob der Server erreichbar ist.';

  @override
  String get syncLocalError =>
      'Die Änderungen konnten auf diesem Gerät nicht vorbereitet werden.';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get syncServerMissing =>
      'Für diese Version ist kein Synchronisierungsserver eingerichtet.';

  @override
  String get syncNeedsPeer => 'Warten auf ein weiteres Gerät';

  @override
  String get syncWaitingDelivery => 'Warten auf Zustellbestätigung';

  @override
  String get syncReconcileHint =>
      'Die Aufbewahrungsfrist ist abgelaufen. Denoti sendet die aktuellen Änderungen erneut.';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportWrite => 'Schreib uns';

  @override
  String get supportIntro =>
      'Das Denoti-Team erhält deine Nachricht in einem privaten Telegram-Chat.';

  @override
  String get supportTopic => 'Thema';

  @override
  String get supportBug => 'Fehler';

  @override
  String get supportIdea => 'Idee';

  @override
  String get supportQuestion => 'Frage';

  @override
  String get supportMessage => 'Nachricht';

  @override
  String get supportHint => 'Was ist passiert oder was können wir verbessern?';

  @override
  String get supportContact => 'Kontakt für die Antwort';

  @override
  String get supportContactHint => 'E-Mail oder @username';

  @override
  String get supportNoContact =>
      'Ohne Kontaktdaten können wir dir nicht antworten.';

  @override
  String get supportInvalidContact =>
      'Gib eine gültige E-Mail-Adresse oder einen Telegram-Namen im Format @username ein.';

  @override
  String get supportDevice => 'Plattform und App-Version mitsenden';

  @override
  String get supportPrivacyTitle => 'Was wir senden';

  @override
  String get supportScreenshotAdd => 'Screenshot hinzufügen';

  @override
  String get supportScreenshot => 'Screenshot';

  @override
  String get supportScreenshotPreview => 'Screenshot ansehen';

  @override
  String get supportScreenshotRemove => 'Screenshot entfernen';

  @override
  String get supportScreenshotError =>
      'Dieses Bild lässt sich nicht öffnen. Wähle ein anderes.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Mit Screenshot sind bis zu $limit Zeichen möglich. Kürze den Text oder entferne den Screenshot.';
  }

  @override
  String get supportPrivacy =>
      'Nur der ausgewählte Screenshot wird angehängt. Verbirg Passwörter und Zugangscodes. Tagebucheinträge und Fehlerprotokolle werden nicht automatisch hinzugefügt.';

  @override
  String get supportSend => 'Senden';

  @override
  String get supportSending => 'Wird gesendet…';

  @override
  String get supportSent => 'Nachricht zugestellt';

  @override
  String get supportThanks =>
      'Danke, dass du uns hilfst, Denoti zu verbessern!';

  @override
  String get supportNew => 'Neue Anfrage';

  @override
  String get supportOffline => 'Keine Verbindung';

  @override
  String get supportDraftSaved => 'Entwurf auf diesem Gerät gespeichert.';

  @override
  String get supportDraftError =>
      'Der Entwurf konnte auf diesem Gerät nicht gespeichert werden.';

  @override
  String get supportUnknown => 'Bestätigung ausstehend';

  @override
  String get supportUnknownDetail =>
      'Wir wissen noch nicht, ob deine Nachricht angekommen ist. Prüfe den Status, damit du sie nicht doppelt sendest.';

  @override
  String get supportCheck => 'Status prüfen';

  @override
  String get supportLimited =>
      'Zu viele Anfragen. Versuche es in einer Minute erneut.';

  @override
  String get supportDailyLimit =>
      'Aus diesem Netzwerk sind bis zu 5 Anfragen in 24 Stunden möglich. Versuche es später erneut.';

  @override
  String get supportUnavailable =>
      'Senden fehlgeschlagen. Versuche es später erneut.';

  @override
  String get supportInvalid => 'Prüfe deine Nachricht und deine Kontaktdaten.';

  @override
  String get supportRetry => 'Erneut senden';

  @override
  String get supportNumber => 'Anfragenummer';

  @override
  String get supportReply => 'Wir antworten über die angegebenen Kontaktdaten.';

  @override
  String get supportTeam => 'Denoti-Team';

  @override
  String get supportExplain =>
      'Beschreibe ein Problem oder teile deine Idee. Du brauchst dafür kein Abo.';

  @override
  String get supportRequired => 'Pflichtfeld';

  @override
  String get supportSyncTitle => 'Wenn Änderungen fehlen';

  @override
  String get supportSyncOnline =>
      'Verbinde beide Geräte mit dem Internet und öffne Denoti auf beiden.';

  @override
  String get supportSyncAccount =>
      'Prüfe, ob auf beiden dasselbe Denoti-Profil ausgewählt ist.';

  @override
  String get supportSyncTrust =>
      'Stelle sicher, dass beide Geräte als vertrauenswürdig gelten und die gewünschten Daten synchronisiert werden.';

  @override
  String get supportMine => 'Meine Anfrage';

  @override
  String get supportNotProvided => 'Nicht angegeben';

  @override
  String get supportCheckInfo =>
      'Die Statusprüfung erstellt keine neue Anfrage.';

  @override
  String get supportChecking => 'Wird geprüft…';

  @override
  String get analyticsTitle => 'Technische Analyse';

  @override
  String get analyticsLocal =>
      'Denoti berechnet deine Tagebuchstatistiken auf diesem Gerät.';

  @override
  String get analyticsReport =>
      'Mit deiner Zustimmung erhält der Denoti-Synchronisierungsserver nur die App-Version, die Plattform und die Kategorie des Synchronisierungsergebnisses. Berichte enthalten weder Einträge noch Kennungen.';

  @override
  String get analyticsRetention =>
      'Der Server hält nur Gesamtzahlen im Arbeitsspeicher und setzt sie täglich um 00:00 UTC zurück.';

  @override
  String get analyticsToggle => 'Technische Berichte senden';

  @override
  String get analyticsChoice =>
      'Du kannst die Berichte hier jederzeit deaktivieren. Die Synchronisierung funktioniert weiterhin.';

  @override
  String get analyticsUnavailable =>
      'Für diese Version ist kein Synchronisierungsserver eingerichtet. Es werden keine Berichte gesendet.';

  @override
  String get planColor => 'Aufgabenfarbe';

  @override
  String get colorAuto => 'Automatisch';

  @override
  String get colorAccent => 'Akzentfarbe';

  @override
  String get colorLavender => 'Lavendel';

  @override
  String get colorBlue => 'Blau';

  @override
  String get colorMint => 'Mint';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorPink => 'Rosa';

  @override
  String get backupTitle => 'Verschlüsseltes Backup';

  @override
  String get backupAutomatic => 'Automatische Backups';

  @override
  String get backupAutomaticHint =>
      'Denoti speichert auf diesem Gerät 5 Minuten nach der letzten Änderung ein separates Backup.';

  @override
  String get backupAutomaticUnlock =>
      'Erstelle oder prüfe ein manuelles Backup, damit Denoti den Schlüssel im Schlüsselbund dieses Geräts speichern kann.';

  @override
  String get backupAutomaticActive =>
      'Nach dem Entsperren oder Neustart der App werden Backups automatisch fortgesetzt.';

  @override
  String get backupAutomaticKeyError =>
      'Kein Zugriff auf den Backup-Schlüssel im Schlüsselbund. Prüfe das manuelle Backup erneut.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Automatische Backups sind aus. Entsperre den Schlüsselbund, um den gespeicherten Schlüssel zu entfernen.';

  @override
  String get backupAutomaticKeyPending => 'Schlüsselbund wird geprüft…';

  @override
  String get backupAutomaticFailed =>
      'Das automatische Backup konnte nicht aktualisiert werden.';

  @override
  String get backupAutomaticExport => 'Automatisches Backup speichern…';

  @override
  String get backupAutomaticLatest => 'Letztes Backup auf diesem Gerät';

  @override
  String get backupFolderLatest => 'Zuletzt im Ordner gespeichert';

  @override
  String get backupTimeUnknown => 'Noch keine Daten';

  @override
  String get backupFolder => 'Zusätzlicher Backup-Ordner';

  @override
  String get backupFolderHint =>
      'Denoti behält die letzten 7 verschlüsselten Backups dieses Geräts im gewählten Ordner auf dem Gerät oder in iCloud Drive.';

  @override
  String get backupFolderChoose => 'Ordner auswählen…';

  @override
  String get backupFolderChange => 'Ordner ändern…';

  @override
  String get backupFolderRemove => 'Ordner nicht mehr verwenden';

  @override
  String get backupFolderError =>
      'Prüfe die Zugriffsrechte oder wähle einen anderen Ordner.';

  @override
  String get backupFolderWriteError =>
      'Das lokale Backup ist sicher. Die zusätzliche Kopie konnte nicht gespeichert werden.';

  @override
  String get backupFolderLocal => 'Nur auf diesem Gerät';

  @override
  String get backupAutomaticReadError =>
      'Diese Einstellung konnte nicht geladen werden.';

  @override
  String get backupAutomaticError =>
      'Deine Auswahl konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get backupIntro =>
      'Das Backup enthält deine Tagebucheinträge, Sprachnotizen und Zeichnungen. Du kannst es ohne Anmeldung erstellen und prüfen.';

  @override
  String get backupPasswordHint =>
      'Verwende ein separates Passwort mit mindestens 12 Zeichen. Bewahre es sicher auf. Denoti kann es nicht wiederherstellen.';

  @override
  String get backupCreate => 'Erstellen und prüfen';

  @override
  String get backupReplace => 'Backup ersetzen';

  @override
  String get backupReplacePrompt =>
      'Das bisherige Backup ersetzen, sobald das neue erfolgreich geprüft wurde?';

  @override
  String get backupVerify => 'Wiederherstellung testen';

  @override
  String get backupSuccess =>
      'Wiederherstellung erfolgreich getestet. Deine Tagebucheinträge sind unverändert.';

  @override
  String get backupCreateError =>
      'Das Backup konnte nicht erstellt und geprüft werden. Prüfe den freien Speicherplatz und versuche es erneut.';

  @override
  String get backupVerifyError =>
      'Prüfe dein Passwort. Das Backup ist möglicherweise beschädigt oder nicht verfügbar.';

  @override
  String get backupReadError =>
      'Es konnte nicht geprüft werden, ob ein Backup vorhanden ist.';

  @override
  String get backupTooLarge =>
      'Dein Tagebuch ist zu groß für ein Backup auf diesem Gerät.';

  @override
  String get backupExport => 'Datei speichern…';

  @override
  String get backupExportHint =>
      'Die Datei enthält den Stand deiner Daten zum Zeitpunkt des Backups. Zum Öffnen brauchst du das Passwort dieses Backups.';

  @override
  String get backupExportSuccess => 'Verschlüsselte Datei gespeichert.';

  @override
  String get backupExportError =>
      'Die Datei konnte nicht gespeichert werden. Prüfe den freien Speicherplatz oder wähle einen anderen Ordner.';

  @override
  String get backupExportStale =>
      'Das lokale Backup wurde geändert oder ist nicht verfügbar. Aktualisiere die Ansicht und versuche es erneut.';

  @override
  String get backupImport => 'Aus Datei wiederherstellen…';

  @override
  String get backupImportHint =>
      'Gib das Passwort für das ausgewählte Backup ein, um es zu prüfen, ohne dein Tagebuch zu ändern.';

  @override
  String get backupImportCheck => 'Datei prüfen';

  @override
  String get backupImportPreview => 'Vorschau';

  @override
  String get backupImportDate => 'Änderungsdatum der Datei';

  @override
  String get backupImportAttachments => 'Anhänge';

  @override
  String get backupImportWarning =>
      'Bei der Wiederherstellung wird dein aktuelles Tagebuch durch die Daten aus dem Backup ersetzt. Alle Änderungen, die im Backup fehlen, gehen verloren.';

  @override
  String get backupImportReadError =>
      'Die Datei konnte nicht geöffnet werden. Wähle ein zugängliches Backup im Format .denoti aus.';

  @override
  String get backupImportIncompatible =>
      'Diese Version von Denoti unterstützt das Format oder die Datenstruktur dieses Backups nicht.';

  @override
  String get backupImportTooLarge =>
      'Die Datei überschreitet die maximale Größe für Backups.';

  @override
  String get backupRestore => 'Tagebuch wiederherstellen…';

  @override
  String get backupRestoreConfirm => 'Tagebuch ersetzen';

  @override
  String get backupRestoreHint =>
      'Gib das Passwort für dieses Backup erneut ein, um das Ersetzen zu bestätigen. Die Synchronisierung wird auf diesem Gerät deaktiviert. Bei einem Fehler bleiben deine aktuellen Daten erhalten.';

  @override
  String get backupRestoreProgress => 'Tagebuch wird wiederhergestellt…';

  @override
  String get backupRestoreSuccess =>
      'Tagebuch wiederhergestellt. Die Synchronisierung ist auf diesem Gerät deaktiviert.';

  @override
  String get backupRestoreError =>
      'Das Tagebuch konnte nicht wiederhergestellt werden. Deine aktuellen Daten sind erhalten geblieben.';

  @override
  String get backupRestorePasswordError =>
      'Das Passwort für das Backup ist falsch. Versuche es erneut.';

  @override
  String get backupRestoreWarning =>
      'Noch nicht gesendete Änderungen werden aus der Warteschlange entfernt. Die wiederhergestellten Einträge bleiben auf diesem Gerät, bis du die Synchronisierung wieder aktivierst.';

  @override
  String get backupRestoreAlarms =>
      'Wiederhergestellte Wecker werden pausiert.';

  @override
  String get start => 'Loslegen';

  @override
  String get storage => 'Datenspeicherung';

  @override
  String get close => 'Schließen';

  @override
  String get macFree => 'Auf deinem Mac · Kostenlos';

  @override
  String get phoneFree => 'Auf deinem Handy · Kostenlos';

  @override
  String get offline =>
      'Du kannst offline schreiben. Deine Einträge werden auf diesem Gerät gespeichert.';

  @override
  String get comingPrice => 'Demnächst · 5 US-\$ im Monat';

  @override
  String get planDetails =>
      'Ein Abo brauchst du nur, wenn du dein Tagebuch auf mehreren Geräten synchronisieren möchtest.';

  @override
  String get goJournal => 'Tagebuch öffnen';

  @override
  String get day => 'Tag';

  @override
  String get calendar => 'Kalender';

  @override
  String get plans => 'Pläne';

  @override
  String get tasks => 'Aufgaben';

  @override
  String get reminders => 'Erinnerungen';

  @override
  String get alarms => 'Wecker';

  @override
  String get alarm => 'Wecker';

  @override
  String get alarmAdd => 'Wecker hinzufügen';

  @override
  String get alarmNew => 'Neuer Wecker';

  @override
  String get alarmEdit => 'Wecker bearbeiten';

  @override
  String get alarmDelete => 'Wecker löschen';

  @override
  String get alarmRemoveHint =>
      'Dieser Wecker wird gelöscht, auch wenn gerade die Schlummerfunktion aktiv ist.';

  @override
  String get alarmName => 'Name des Weckers';

  @override
  String get alarmWake => 'Aufstehen';

  @override
  String get alarmNext => 'Nächster Weckruf';

  @override
  String get alarmEmpty => 'Noch keine Wecker';

  @override
  String get alarmNoNext => 'Keine Weckrufe geplant';

  @override
  String get alarmSnooze => '10 Min. schlummern';

  @override
  String get alarmStop => 'Stopp';

  @override
  String get alarmSnoozed => 'Schlummern';

  @override
  String get alarmRinging => 'Es ist Zeit';

  @override
  String get alarmTest => 'Ton testen';

  @override
  String get alarmPermission => 'Wecker erlauben';

  @override
  String get alarmDenied =>
      'Wecker sind in den Systemeinstellungen deaktiviert. Dein Zeitplan wurde gespeichert.';

  @override
  String get alarmFallback =>
      'Auf diesem Gerät sind nur normale Erinnerungen verfügbar. Der Ton hängt von deinen Einstellungen für Mitteilungen und Fokus ab.';

  @override
  String get alarmLimit =>
      'Einige Weckrufe konnten nicht geplant werden. Schalte ungenutzte Wecker aus oder verkürze den Zeitplan.';

  @override
  String get alarmPast =>
      'Wähle eine zukünftige Uhrzeit oder ändere die Wiederholung.';

  @override
  String get alarmDevice => 'Weckergerät';

  @override
  String get alarmDeviceHint =>
      'Öffne Denoti auf dem gewählten Gerät, um den Zeitplan zu empfangen und Wecker zu erlauben.';

  @override
  String get alarmSignal => 'Weckzeit';

  @override
  String get alarmEnabled => 'Ein';

  @override
  String get alarmDisabled => 'Aus';

  @override
  String get alarmUnavailable =>
      'Der Wecker konnte nicht gestellt werden. Prüfe die Berechtigungen und versuche es erneut.';

  @override
  String get alarmHorizon =>
      'Bei komplexen Zeitplänen plant Denoti die nächsten Weckrufe im Voraus. Öffne die App regelmäßig, um weitere zu planen.';

  @override
  String get alarmUsage =>
      'Denoti nutzt Wecker, um dich zur gewählten Uhrzeit zu benachrichtigen, auch bei gesperrtem Bildschirm.';

  @override
  String get alarmPreview => 'Vorschau';

  @override
  String get alarmCancelSnooze => 'Schlummern beenden';

  @override
  String get alarmCheck => 'Weckervorschau';

  @override
  String get alarmMacNotice =>
      'Der Mac nutzt Mitteilungen. Der Ton hängt von den Mitteilungseinstellungen und vom Fokus ab. Im Ruhezustand bleibt der Mac möglicherweise stumm.';

  @override
  String get alarmHaptics => 'Vibration';

  @override
  String get alarmHapticsSystem => 'Von iOS gesteuert';

  @override
  String get alarmTrial => 'Testsignal';

  @override
  String get alarmTrialAction => 'Testsignal planen';

  @override
  String get alarmTrialHint =>
      'Speichere, um ein einmaliges Signal zu planen. Es kann auch im Stummmodus ertönen.';

  @override
  String get alarmTrialFallback =>
      'Speichere, um eine einmalige Testmitteilung zu planen.';

  @override
  String get alarmSoundFallback =>
      'Ton nicht verfügbar. Stattdessen wird der Systemton abgespielt.';

  @override
  String get newReminder => 'Neue Erinnerung';

  @override
  String get editReminder => 'Erinnerung bearbeiten';

  @override
  String get addReminder => 'Erinnerung hinzufügen';

  @override
  String get createReminder => 'Erinnerung erstellen';

  @override
  String get deleteReminder => 'Erinnerung löschen';

  @override
  String get deleteReminderHint =>
      'Diese Erinnerung und alle zugehörigen künftigen Mitteilungen werden gelöscht.';

  @override
  String get reminderText => 'Erinnerungstext';

  @override
  String get reminderPlaceholder => 'Zum Beispiel die Pflanzen gießen';

  @override
  String get reminderTimes => 'Uhrzeiten';

  @override
  String get reminderTimeHint =>
      'Bis zu dreimal am Tag. Jede Mitteilung zählt einzeln.';

  @override
  String get addTime => 'Uhrzeit hinzufügen';

  @override
  String get removeTime => 'Uhrzeit entfernen';

  @override
  String get duplicateTime => 'Diese Uhrzeit ist bereits ausgewählt';

  @override
  String get noReminderTimes =>
      'Alle Termine sind verstrichen. Ändere die Uhrzeit oder das Datum.';

  @override
  String get activeReminders => 'Aktiv';

  @override
  String get taskReminders => 'Aufgabenerinnerungen';

  @override
  String get noReminders => 'Noch keine Erinnerungen';

  @override
  String get noRemindersHint =>
      'Wähle die Tage und Uhrzeiten, an denen du Mitteilungen erhalten möchtest.';

  @override
  String get pauseReminder => 'Pausieren';

  @override
  String get resumeReminder => 'Fortsetzen';

  @override
  String get paused => 'Pausiert';

  @override
  String get active => 'Aktiv';

  @override
  String get ended => 'Beendet';

  @override
  String get nextAlert => 'Nächste Mitteilung';

  @override
  String get alertSound => 'Ton';

  @override
  String get alertSounds => 'Mitteilungstöne';

  @override
  String get alerts => 'Mitteilungen';

  @override
  String get alertOff => 'Keine Mitteilung';

  @override
  String get alertAtStart => 'Zu Beginn';

  @override
  String get alertBefore => 'Vor Beginn';

  @override
  String get alertDenied =>
      'Mitteilungen sind deaktiviert. Erlaube sie in den Systemeinstellungen.';

  @override
  String get alertFailed =>
      'Mitteilungen konnten nicht aktualisiert werden. Versuche es erneut.';

  @override
  String get enableAlerts => 'Mitteilungen aktivieren';

  @override
  String get alertEnabled => 'Mitteilungen erlaubt';

  @override
  String get alertHorizon =>
      'Denoti plant bis zu 60 anstehende Mitteilungen. Öffne die App, um den Zeitplan zu aktualisieren.';

  @override
  String get soundSystem => 'Systemton';

  @override
  String get soundSilent => 'Lautlos';

  @override
  String get soundInherit => 'Standard';

  @override
  String get soundDew => 'Tropfen';

  @override
  String get soundOrbit => 'Sanfte Töne';

  @override
  String get soundChime => 'Glöckchen';

  @override
  String get soundTide => 'Flut';

  @override
  String get soundAdd => 'Ton importieren';

  @override
  String get soundBuiltIn => 'Integrierte Töne';

  @override
  String get soundCustom => 'Meine Töne';

  @override
  String get soundPreview => 'Anhören';

  @override
  String get soundRemove => 'Ton löschen';

  @override
  String get soundRemoveHint =>
      'Statt dieses Tons wird wieder der Standardton verwendet.';

  @override
  String get soundInvalid =>
      'Der Ton konnte nicht geöffnet werden. Wähle eine andere Audiodatei.';

  @override
  String get soundLimit =>
      'Wähle eine Audiodatei, die kürzer als 30 Sekunden ist.';

  @override
  String get soundGroups => 'Mitteilungsarten';

  @override
  String get soundAreaHint =>
      'Der Ton des Bereichs hat Vorrang vor dem Gruppenton. Für einzelne Erinnerungen kannst du einen eigenen Ton wählen.';

  @override
  String get soundImportHint =>
      'Die Audiodatei muss kürzer als 30 Sekunden sein. Sie wird auf diesem Gerät gespeichert.';

  @override
  String get reminderLabel => 'Erinnerung';

  @override
  String get planAdd => 'Aufgabe hinzufügen';

  @override
  String get planNew => 'Neue Aufgabe';

  @override
  String get planCreate => 'Aufgabe erstellen';

  @override
  String get planNameHint => 'Zum Beispiel ein Spaziergang am Fluss';

  @override
  String get planEdit => 'Aufgabe bearbeiten';

  @override
  String get planRemove => 'Aufgabe löschen';

  @override
  String get planRemoveConfirm => 'Aufgabe löschen?';

  @override
  String get planOnlyThis => 'Nur diese Aufgabe';

  @override
  String get planFollowing => 'Diese und alle folgenden';

  @override
  String get planOnce => 'Einmal';

  @override
  String get planDaily => 'Täglich';

  @override
  String get planWeekly => 'Tage wählen';

  @override
  String get planWeekdays => 'Mo. bis Fr.';

  @override
  String get planRepeat => 'Wiederholen';

  @override
  String get planChooseDays => 'Wähle mindestens einen Wochentag';

  @override
  String get planNoArea => 'Ohne Bereich';

  @override
  String get planDate => 'Datum';

  @override
  String get planTime => 'Uhrzeit';

  @override
  String get planPending => 'Geplant';

  @override
  String get planCompleted => 'Erledigt';

  @override
  String get planEmpty => 'Keine Aufgaben für diesen Tag';

  @override
  String get planNext => 'Nächste Wiederholung';

  @override
  String get planPrevWeek => 'Vorherige Woche';

  @override
  String get planNextWeek => 'Nächste Woche';

  @override
  String get planError =>
      'Änderungen konnten nicht gespeichert werden. Versuche es erneut.';

  @override
  String get planUndo => 'Als offen markieren';

  @override
  String get planCheck => 'Als erledigt markieren';

  @override
  String get planAllDone => 'Alle Aufgaben erledigt';

  @override
  String get planOnceHint => 'Du musst diese Aufgabe nur einmal erledigen.';

  @override
  String get planDailyHint => 'Die Aufgabe erscheint jeden Tag.';

  @override
  String get planScope => 'Was möchtest du ändern?';

  @override
  String get planSeriesHint => 'Frühere Tage bleiben unverändert.';

  @override
  String get repeatNone => 'Nicht wiederholen';

  @override
  String get repeatWeekends => 'Am Wochenende';

  @override
  String get repeatWeekly => 'Wöchentlich';

  @override
  String get repeatMonthly => 'Monatlich';

  @override
  String get repeatYearly => 'Jährlich';

  @override
  String get repeatCustom => 'Eigener Zeitplan';

  @override
  String get repeatCustomHint => 'Intervall, Wochen- oder Monatstage';

  @override
  String get repeatApply => 'Anwenden';

  @override
  String get repeatEnd => 'Ende';

  @override
  String get repeatNever => 'Nie';

  @override
  String get repeatUnlimited => 'Kein Enddatum';

  @override
  String get repeatUntil => 'An einem Datum';

  @override
  String get repeatCount => 'Nach Anzahl';

  @override
  String get repeatCountHint => 'Jede Wiederholung zählt einzeln.';

  @override
  String get repeatInclusive => 'Einschließlich dieses Tages';

  @override
  String get repeatEndTitle => 'Wann sollen die Wiederholungen enden?';

  @override
  String get repeatDays => 'Tage';

  @override
  String get repeatWeeks => 'Wochen';

  @override
  String get repeatMonths => 'Monate';

  @override
  String get repeatYears => 'Jahre';

  @override
  String get repeatDayUnit => 'Tg.';

  @override
  String get repeatWeekUnit => 'Wo.';

  @override
  String get repeatMonthUnit => 'Mon.';

  @override
  String get repeatYearUnit => 'J.';

  @override
  String get repeatEvery => 'Wiederholungsintervall';

  @override
  String get repeatOnDays => 'Wochentage';

  @override
  String get repeatByDate => 'Nach Datum';

  @override
  String get repeatByWeekday => 'Nach Wochentag';

  @override
  String get repeatOrdinal => 'Woche im Monat';

  @override
  String get repeatFirst => 'Erster';

  @override
  String get repeatSecond => 'Zweiter';

  @override
  String get repeatThird => 'Dritter';

  @override
  String get repeatFourth => 'Vierter';

  @override
  String get repeatLast => 'Letzter';

  @override
  String get repeatDayOfMonth => 'Tag im Monat';

  @override
  String get repeatSchedule => 'Zeitplan';

  @override
  String get repeatNoDates =>
      'Kein Datum passt zum Zeitplan. Ändere die Regel oder das Enddatum.';

  @override
  String get repeatMonday => 'Die Woche beginnt am Montag.';

  @override
  String get repeatUpcoming => 'Nächste Termine';

  @override
  String get repeatShortMonth =>
      'Fehlt der gewählte Tag in einem Monat, fällt die Aufgabe auf den letzten Tag des Monats. Für weitere Wiederholungen bleibt der gewählte Tag gespeichert.';

  @override
  String repeatEveryDays(String value) {
    return 'Alle $value Tage';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Alle $value Wochen';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Alle $value Monate';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Alle $value Jahre';
  }

  @override
  String repeatOnDate(String value) {
    return 'Am $value.';
  }

  @override
  String repeatUpTo(String value) {
    return 'Bis einschließlich $value';
  }

  @override
  String repeatAfter(String value) {
    return 'Nach $value Wdh.';
  }

  @override
  String get stats => 'Statistik';

  @override
  String get apps => 'Apps';

  @override
  String get usageDevices => 'Nach Gerät';

  @override
  String get usagePhone => 'Telefon';

  @override
  String get usageComputer => 'Computer';

  @override
  String get usageSum => 'Gesamtzeit aller Geräte';

  @override
  String get usageSumHint =>
      'Bei gleichzeitiger Nutzung zählt die Zeit für jedes Gerät einzeln. Limits gelten pro Gerät.';

  @override
  String get usageShare => 'Tageswerte teilen';

  @override
  String get usageShareHint =>
      'Nur die Tagesdauer und der Gerätetyp werden geteilt, keine App-Namen. Wenn du die Freigabe beendest, werden die Werte bei der nächsten Synchronisierung entfernt.';

  @override
  String get usageManual => 'Tagesdauer eingeben';

  @override
  String get usageManualSource => 'Manuell eingegeben';

  @override
  String get usageAppleHint =>
      'Apple zeigt die Bildschirmzeit nur im Systembericht an. Gib die Tagesdauer manuell ein, um die iPhone-Nutzung auf deinem Computer zu sehen.';

  @override
  String get usageWaiting =>
      'Aktiviere das Teilen der Tageswerte auf beiden Geräten.';

  @override
  String get usageNoSource =>
      'Dieses Gerät hat für den Zeitraum keine Daten geteilt.';

  @override
  String get usageUpdated => 'Aktualisiert';

  @override
  String get usageInvalid => 'Gib eine Dauer zwischen 0 und 24 Stunden ein.';

  @override
  String get usageNotConnected =>
      'Aktiviere die Denoti-Synchronisierung auf beiden Geräten, um Tageswerte zu teilen.';

  @override
  String get usageUpgrade =>
      'Der Server und beide Geräte müssen das Teilen von Tageswerten unterstützen.';

  @override
  String get usagePartial => 'Nur Tage mit Daten werden berücksichtigt.';

  @override
  String get usageClear => 'Tageswert entfernen';

  @override
  String get usageDeviceLocal => 'Dieses Gerät';

  @override
  String get usageAutomatic => 'Automatisch';

  @override
  String get usageOff => 'Zeiterfassung ist deaktiviert';

  @override
  String get appTimeTitle => 'App-Nutzung';

  @override
  String get appTimeEmpty => 'Noch keine Daten für diesen Zeitraum';

  @override
  String get appTimeUnavailable =>
      'Die automatische Zeiterfassung ist in dieser Version nicht verfügbar.';

  @override
  String get appTimePermission => 'Zeiterfassung erlauben?';

  @override
  String get appTimeConsent =>
      'Erlaube Denoti den Zugriff auf die Bildschirmzeit. Du kannst die Erlaubnis in den Systemeinstellungen widerrufen.';

  @override
  String get appTimeAndroidConsent =>
      'Erlaube Denoti in den Android-Einstellungen den Zugriff auf die Nutzungsstatistiken. Daten zu einzelnen Apps bleiben auf diesem Gerät. Die Tagesdauer wird nur mit deiner Zustimmung geteilt.';

  @override
  String get appTimeAndroidSettings => 'Einstellungen öffnen';

  @override
  String get appTimeAndroidAlerts =>
      'Die App bleibt verfügbar. Android stellt Benachrichtigungen möglicherweise verzögert zu.';

  @override
  String get appTimeAndroidTask =>
      'Der Bericht erfasst die gesamte Nutzungszeit der App. Der Timer für die Aufgabe läuft unabhängig davon.';

  @override
  String get appTimeAllow => 'Zugriff erlauben';

  @override
  String get appTimeDenied =>
      'Der Zugriff auf die Bildschirmzeit ist deaktiviert. Prüfe die Systemeinstellungen.';

  @override
  String get appTimeCheck => 'Zugriff prüfen';

  @override
  String get appTimeAppleGuide =>
      'Öffne „Bildschirmzeit“ in den Einstellungen und aktiviere „App- & Websiteaktivität“. Das System erfasst die Zeit auch bei geschlossener Denoti-App.';

  @override
  String get appTimePrivacy => 'Denoti liest keine Bildschirminhalte.';

  @override
  String get appTimeTracking => 'Zeiterfassung';

  @override
  String get appTimeTrackingHint =>
      'Wenn du die Zeiterfassung aktivierst, erfasst Denoti die Nutzungsdauer der aktiven App, solange Denoti läuft. Daten zu einzelnen Apps bleiben auf diesem Gerät. Die Tagesdauer wird nur mit deiner Zustimmung geteilt.';

  @override
  String get appTimeDesktopHint =>
      'Solange Denoti läuft, erfasst es die Nutzungsdauer der aktiven App. Daten zu einzelnen Apps bleiben auf diesem Gerät. Die Tagesdauer wird nur mit deiner Zustimmung geteilt.';

  @override
  String get appTimeWayland =>
      'In dieser Wayland-Sitzung kann Denoti die aktive App nicht erkennen. Du kannst den Timer einer Aufgabe nutzen oder zu einer X11-Sitzung wechseln.';

  @override
  String get appTimeIdle =>
      'Nach 5 Minuten Inaktivität pausiert die Zeiterfassung.';

  @override
  String get appTimeWaiting =>
      'Nutze ein paar Sekunden lang eine andere App und kehre dann hierher zurück.';

  @override
  String get appTimeError =>
      'Die Zeiterfassung konnte nicht aktualisiert werden. Versuche es erneut.';

  @override
  String get appTimeManual =>
      'Starte den Timer in einer Aufgabe, um die Zeit manuell zu erfassen.';

  @override
  String get appTimeTasks => 'Zu den Aufgaben';

  @override
  String get appTimeLink => 'Mit dem Tagebuch verknüpfen';

  @override
  String get appTimeByArea => 'Nach Bereich';

  @override
  String get appTimeUnlinked => 'Nicht verknüpft';

  @override
  String get appTimeAutomatic =>
      'Die gesamte Nutzungszeit der App zählt zum gewählten Bereich.';

  @override
  String get appTimeDuringTask =>
      'Die Zeit in der App zählt nur, solange der Timer für die gewählte Aufgabe oder eine ihrer Unteraufgaben läuft. Der Timer bleibt unverändert.';

  @override
  String get appTimeSelectApps => 'Apps auswählen';

  @override
  String get appTimeFilterHint =>
      'Wähle einzelne Apps aus und lasse Kategorien und Websites aus. Der Bericht zeigt die gesamte Nutzungszeit dieser Apps getrennt von der Timerzeit an.';

  @override
  String get appTimeNoTask => 'Ohne Aufgabe';

  @override
  String get appTimeLinkError =>
      'Die Verknüpfung konnte nicht geändert werden. Versuche es erneut.';

  @override
  String get appTimeAllApps => 'Alle Apps';

  @override
  String get appRules => 'Gemeinsame Regeln';

  @override
  String get appRuleName => 'Regelname';

  @override
  String get appRuleCreate => 'Gemeinsame Regel erstellen';

  @override
  String get appRuleUse => 'Regel anwenden';

  @override
  String get appRulesHint =>
      'Regelname, Zeitlimit, Erinnerungen und Tagebuchverknüpfung werden zwischen bestätigten Geräten synchronisiert. Wähle die App auf jedem Gerät einzeln aus. Nutzungszeit und Sperreinstellungen bleiben auf dem jeweiligen Gerät.';

  @override
  String get appRuleStop => 'App-Verknüpfung aufheben';

  @override
  String get appRuleStopHint =>
      'Die aktuellen Einstellungen bleiben auf diesem Gerät erhalten.';

  @override
  String get appRuleDelete => 'Regel auf allen Geräten löschen?';

  @override
  String get appRulePending => 'Änderungen prüfen';

  @override
  String get appRulesUpdate =>
      'Aktualisiere Denoti auf beiden Geräten und auf dem Server, um Regeln zu teilen.';

  @override
  String get appRulesOffline =>
      'Aktiviere die Tagebuchsynchronisierung, um Regeln zu teilen.';

  @override
  String get appRulePrivate =>
      'Diese Verknüpfung lässt sich nicht auf andere Geräte übertragen.';

  @override
  String get appLimits => 'Zeitlimits';

  @override
  String get appLimit => 'Zeitlimit';

  @override
  String get appLimitAdd => 'Limit hinzufügen';

  @override
  String get appLimitRemove => 'Limit entfernen';

  @override
  String get appLimitDaily => 'Täglich';

  @override
  String get appLimitWeekly => 'Wöchentlich';

  @override
  String get appLimitMonthly => 'Monatlich';

  @override
  String get appLimitCustom => 'Eigener Zeitraum';

  @override
  String get appLimitGoal => 'Ziel für den Zeitraum';

  @override
  String get appLimitLeft => 'Verbleibend';

  @override
  String get appLimitReached => 'Limit erreicht';

  @override
  String get appLimitOver => 'Überschritten um';

  @override
  String get appLimitUpcoming => 'Noch nicht begonnen';

  @override
  String get appLimitEnded => 'Zeitraum beendet';

  @override
  String get appLimitUsed => 'Genutzt';

  @override
  String get appLimitHint =>
      'Das Limit zeigt, wie viel Zeit du in diesem Zeitraum genutzt hast. Die App bleibt verfügbar.';

  @override
  String get appLimitSelect =>
      'Wähle eine einzelne App ohne Kategorien oder Websites aus.';

  @override
  String get appLimitError =>
      'Die Limits konnten nicht aktualisiert werden. Versuche es erneut.';

  @override
  String get appLimitMax => 'Maximum';

  @override
  String get appLimitAtEnd => 'Bei Erreichen des Limits';

  @override
  String get appLimitNotifyHint =>
      'Du erhältst eine Mitteilung, wenn die Zeit abgelaufen ist. Du kannst dich auch vorab warnen lassen.';

  @override
  String appLimitWarning(int minutes) {
    return 'Noch $minutes Min. bis zum Limit.';
  }

  @override
  String get appLimitRestrict => 'Zugriff beschränken';

  @override
  String get appLimitRestricted => 'Zugriff eingeschränkt';

  @override
  String appLimitRestore(String date) {
    return 'Der Zugriff ist ab dem $date um 00:00 Uhr wieder möglich.';
  }

  @override
  String get appLimitRestrictHint =>
      'Wenn die Zeit abgelaufen ist, sperrt die Bildschirmzeit den Zugriff auf die App.';

  @override
  String get appLimitAlertsOnly => 'Nur Mitteilungen';

  @override
  String get appLimitRestrictError =>
      'Die Beschränkung konnte nicht eingerichtet werden. Prüfe den Zugriff auf die Bildschirmzeit und versuche es erneut.';

  @override
  String get appLimitGoalHint =>
      'Für Zeiträume über 7 Tage zeigt dieses Gerät nur die Nutzungszeit an. Es sendet keine Mitteilungen und sperrt die App nicht.';

  @override
  String get appLimitMonitorError =>
      'Mitteilungen für dieses Limit konnten nicht aktiviert werden. Deaktiviere ein anderes Limit oder ändere den Zeitraum.';

  @override
  String get settings => 'Einstellungen';

  @override
  String get settingsJournal => 'Mein Tagebuch';

  @override
  String get settingsData => 'Meine Daten';

  @override
  String get settingsOffline => 'Funktioniert offline';

  @override
  String get settingsOn => 'Ein';

  @override
  String get settingsOff => 'Aus';

  @override
  String get settingsVisibleAreas => 'Im Tagebuch';

  @override
  String get settingsCustomSounds => 'Geänderte Töne';

  @override
  String get settingsSystemSounds => 'Systemtöne';

  @override
  String get settingsSync => 'Synchronisierung';

  @override
  String get settingsSoon => 'Demnächst';

  @override
  String get settingsFree => 'Kostenlos';

  @override
  String get settingsNow => 'Jetzt';

  @override
  String get settingsPrice => '5 US-\$ im Monat';

  @override
  String get settingsPhone => 'Auf deinem Handy';

  @override
  String get settingsMac => 'Auf deinem Mac';

  @override
  String get settingsSyncInfo =>
      'Beim Öffnen empfängt Denoti Änderungen automatisch, auch wenn das andere Gerät offline ist.';

  @override
  String get protectTitle => 'App-Schutz';

  @override
  String get protectEnabled => 'Tagebuch geschützt';

  @override
  String get protectDisabled => 'Zugriff ohne Passwort';

  @override
  String get protectIntro =>
      'Lege ein Passwort fest, damit nur du dein Tagebuch auf diesem Gerät öffnen kannst.';

  @override
  String get protectLocal => 'Das Passwort gilt für dieses Gerät.';

  @override
  String get protectUnlocking => 'Entsperren';

  @override
  String get protectAppPassword => 'App-Passwort';

  @override
  String get protectPassword => 'Passwort';

  @override
  String get protectCreate => 'Passwort erstellen';

  @override
  String get protectChange => 'Passwort ändern';

  @override
  String get protectDisable => 'Schutz deaktivieren';

  @override
  String get protectDisableHint =>
      'Wenn du den Schutz deaktivierst, lässt sich dein Tagebuch ohne Passwort öffnen.';

  @override
  String get protectBioHint => 'Statt das Passwort einzugeben';

  @override
  String get protectBioUnavailable =>
      'Biometrie nicht verfügbar. Verwende dein Passwort.';

  @override
  String get protectBioReason =>
      'Bestätige den Zugriff auf dein Denoti-Tagebuch.';

  @override
  String get protectConfirm => 'Zugriff bestätigen';

  @override
  String get protectAuto => 'Automatische Sperre';

  @override
  String get protectWhen =>
      'Wann soll dein Tagebuch nach dem Verlassen der App gesperrt werden?';

  @override
  String get protectNow => 'Sofort';

  @override
  String get protectOne => 'Nach 1 Minute';

  @override
  String get protectFive => 'Nach 5 Minuten';

  @override
  String get protectLock => 'Jetzt sperren';

  @override
  String get protectNew => 'Neues Passwort';

  @override
  String get protectHeading => 'Passwort fürs Tagebuch';

  @override
  String get protectCurrent => 'Aktuelles Passwort';

  @override
  String get protectRepeat => 'Passwort wiederholen';

  @override
  String get protectMinimum => 'Mindestens 8 Zeichen';

  @override
  String get protectMatches => 'Passwörter stimmen überein';

  @override
  String get protectMismatch => 'Passwörter stimmen nicht überein';

  @override
  String get protectSave => 'Passwort sichern';

  @override
  String get protectSaved => 'Passwort gesichert';

  @override
  String get protectChanged => 'Passwort geändert';

  @override
  String get protectNext => 'Gib beim nächsten Öffnen dein neues Passwort ein.';

  @override
  String get protectCheck => 'Sperre testen';

  @override
  String get protectCheckHint =>
      'Sperre dein Tagebuch jetzt, um den Sperrbildschirm zu sehen.';

  @override
  String get protectLocked => 'Tagebuch gesperrt';

  @override
  String get protectEnter => 'Gib dein App-Passwort ein.';

  @override
  String get protectOpen => 'Tagebuch öffnen';

  @override
  String get protectInvalid => 'Falsches Passwort. Versuche es erneut.';

  @override
  String get protectWait =>
      'Zu viele Versuche. Warte ein paar Minuten oder stelle den Zugriff wieder her.';

  @override
  String get protectForgot => 'Passwort vergessen?';

  @override
  String get protectRecover => 'Zugriff wiederherstellen';

  @override
  String get protectRecoveryHint =>
      'Du kannst dein Passwort zurücksetzen, indem du deine Identität auf diesem Gerät bestätigst. Wer den Gerätecode oder das Gerätepasswort kennt, kann das ebenfalls tun.';

  @override
  String get protectRecoveryReason =>
      'Bestätige deine Identität, um dein Denoti-Passwort zurückzusetzen.';

  @override
  String get protectRecoveryFailed =>
      'Deine Identität konnte nicht bestätigt werden. Prüfe die Sicherheitseinstellungen deines Geräts.';

  @override
  String get protectError =>
      'Die Schutzeinstellungen konnten nicht überprüft werden. Versuche es erneut.';

  @override
  String get protectShow => 'Passwort anzeigen';

  @override
  String get protectHide => 'Passwort ausblenden';

  @override
  String get protectBiometrics => 'Biometrie';

  @override
  String protectBiometricLogin(String method) {
    return 'Mit $method entsperren';
  }

  @override
  String protectEnterBio(String method) {
    return 'Gib dein App-Passwort ein oder verwende $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'Gib beim nächsten Öffnen dein neues Passwort ein oder verwende $method.';
  }

  @override
  String get myDay => 'Mein Tag';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String get moodTitle => 'Wie war dein Tag?';

  @override
  String get mood1 => 'Sehr schlecht';

  @override
  String get mood2 => 'Schlecht';

  @override
  String get mood3 => 'Okay';

  @override
  String get mood4 => 'Gut';

  @override
  String get mood5 => 'Super';

  @override
  String get note => 'Meine Notiz';

  @override
  String get noteHint => 'Was ist dir heute in Erinnerung geblieben?';

  @override
  String get save => 'Speichern';

  @override
  String get saveError => 'Speichern fehlgeschlagen. Versuch es noch einmal.';

  @override
  String get readError =>
      'Deine Einträge konnten nicht geladen werden. Sie sind weiterhin auf diesem Gerät gespeichert.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get themeTitle => 'Design';

  @override
  String get themeLocalOnly => 'Design nur auf diesem Gerät';

  @override
  String get themeLocalHint =>
      'Ausschalten, um das aktuelle Kontodesign wiederherzustellen.';

  @override
  String get themeSharedHint =>
      'Das Design wird synchronisiert. Schalte die Option ein, um das aktuelle Design hier zu behalten.';

  @override
  String get themeOrbit => 'Umlaufbahn';

  @override
  String get themePorcelain => 'Porzellan';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Abendrot';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Standard';

  @override
  String get themeHoliday => 'Feiertage';

  @override
  String themeBase(String name) {
    return 'Standarddesign · $name';
  }

  @override
  String themeActive(String name) {
    return 'Aktuell · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return 'Am $date kehrt „$name“ zurück';
  }

  @override
  String themeUntil(String date) {
    return 'Bis einschließlich $date';
  }

  @override
  String get holidayEnabled => 'Design an Feiertagen wechseln';

  @override
  String get holidayHint => '7 Tage vor bis 7 Tage nach dem Feiertag';

  @override
  String get holidayCalendar => 'Feiertagskalender';

  @override
  String get holidayAutomatic => 'Automatisch';

  @override
  String get holidayInternational => 'Internationale Feiertage';

  @override
  String holidayDeviceRegion(String name) {
    return 'Geräteregion · $name';
  }

  @override
  String get holidayLanguageHint => 'Die App-Sprache bleibt unverändert';

  @override
  String get holidayRegionSearch => 'Land oder Region';

  @override
  String get holidayRegions => 'Länder und Regionen';

  @override
  String get holidayNow => 'Aktuell';

  @override
  String get holidayUpNext => 'Nächstes Design';

  @override
  String holidayFrom(String date, String name) {
    return 'Ab $date – $name';
  }

  @override
  String get holidayPreview => 'Vorschau';

  @override
  String get holidayPreviewAction => 'Design ansehen';

  @override
  String get holidayPreviewTitle => 'Designvorschau';

  @override
  String get holidayBrowse => 'Alle Feiertage';

  @override
  String get holidayCatalog => 'Feiertagsdesigns';

  @override
  String get holidayPreviewHint =>
      'Die Vorschau ändert das Standarddesign nicht';

  @override
  String get holidaySearch => 'Name des Feiertags';

  @override
  String get holidayEndPreview => 'Vorschau beenden';

  @override
  String get holidayDisable => 'Feiertagsdesigns deaktivieren';

  @override
  String get holidayEmpty => 'Noch keine Feiertagsdesigns';

  @override
  String get holidayEmptyHint =>
      'Sobald die ersten Designs verfügbar sind, kannst du hier den automatischen Wechsel aktivieren.';

  @override
  String get holidayBackToStandard => 'Zu den Standarddesigns';

  @override
  String get holidayNoResults => 'Keine Treffer';

  @override
  String get holidayNoUpcoming => 'Kein Wechsel geplant';

  @override
  String get holidayLocalHint => 'Designs und Kalender sind hier gespeichert';

  @override
  String get holidaySharedHint =>
      'Designs und Feiertagskalender werden zwischen kompatiblen Geräten synchronisiert';

  @override
  String get holidayNewYear => 'Neujahr';

  @override
  String get holidayChristmas => 'Weihnachten';

  @override
  String get holidayEaster => 'Ostern';

  @override
  String get holidayValentinesDay => 'Valentinstag';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Tag der Arbeit';

  @override
  String get holidayPolandConstitution => 'Polnischer Verfassungstag';

  @override
  String get holidayVyshyvanka => 'Tag der Wyschywanka';

  @override
  String get holidayUkraineConstitution => 'Verfassungstag der Ukraine';

  @override
  String get holidayUkraineIndependence => 'Unabhängigkeitstag der Ukraine';

  @override
  String get holidaySaintNicholas => 'Nikolaustag';

  @override
  String get holidaySpringFestival => 'Frühlingsfest';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Tết';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Fest des Fastenbrechens';

  @override
  String get holidayEidAlAdha => 'Opferfest';

  @override
  String get holidayDiwali => 'Diwali';

  @override
  String get holidayHoli => 'Holi';

  @override
  String get holidayThanksgiving => 'Thanksgiving';

  @override
  String get holidayCanadaDay => 'Kanada-Tag';

  @override
  String get holidayUsIndependence => 'Unabhängigkeitstag der USA';

  @override
  String get holidayQuebecNationalDay => 'Nationalfeiertag Québecs';

  @override
  String get holidayBastilleDay => 'Französischer Nationalfeiertag';

  @override
  String get holidayKingsDay => 'Königstag';

  @override
  String get holidayBelgiumNationalDay => 'Belgischer Nationalfeiertag';

  @override
  String get holidayGermanUnity => 'Tag der Deutschen Einheit';

  @override
  String get holidayPolandIndependence => 'Polnischer Unabhängigkeitstag';

  @override
  String get holidayItalyRepublic => 'Tag der Italienischen Republik';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Heilige Drei Könige';

  @override
  String get holidaySpainNationalDay => 'Spanischer Nationalfeiertag';

  @override
  String get holidayPortugalFreedom => 'Tag der Freiheit';

  @override
  String get holidayPortugalDay => 'Portugal-Tag';

  @override
  String get holidayBrazilCarnival => 'Karneval in Brasilien';

  @override
  String get holidayBrazilIndependence => 'Unabhängigkeitstag Brasiliens';

  @override
  String get holidayMexicoIndependence => 'Unabhängigkeitstag Mexikos';

  @override
  String get holidayDayOfTheDead => 'Tag der Toten';

  @override
  String get holidayLanternFestival => 'Laternenfest';

  @override
  String get holidayDragonBoat => 'Drachenbootfest';

  @override
  String get holidayMidAutumn => 'Mondfest';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Tag des Grüns';

  @override
  String get holidayChildrensDay => 'Kindertag';

  @override
  String get holidayMarineDay => 'Tag des Meeres';

  @override
  String get holidayMountainDay => 'Tag der Berge';

  @override
  String get holidayHangulDay => 'Hangeul-Tag';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Unabhängigkeitstag Vietnams';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Tag der Republik Indien';

  @override
  String get holidayIndiaIndependence => 'Unabhängigkeitstag Indiens';

  @override
  String get holidayDurgaPuja => 'Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Bengalisches Neujahr';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Vesakh';

  @override
  String get holidayIndonesiaIndependence => 'Unabhängigkeitstag Indonesiens';

  @override
  String get holidayBangladeshIndependence => 'Unabhängigkeitstag Bangladeschs';

  @override
  String get holidayUaeUnion => 'Tag der Union der VAE';

  @override
  String get holidayShamElNessim => 'Scham el-Nessim';

  @override
  String get holidayTurkeyChildren =>
      'Tag der nationalen Souveränität und des Kindes';

  @override
  String get holidayTurkeyRepublic => 'Tag der Republik Türkei';

  @override
  String get holidaySaintDavid => 'Tag des heiligen David';

  @override
  String get holidaySaintGeorge => 'Georgstag';

  @override
  String get holidayWomensDay => 'Internationaler Frauentag';

  @override
  String get holidaySaintPatrick => 'St. Patrick’s Day';

  @override
  String get holidayAprilFools => '1. April';

  @override
  String get holidayInternationalCatDay => 'Internationaler Katzentag';

  @override
  String get holidayInternationalDogDay => 'Internationaler Hundetag';

  @override
  String get holidayWorldTourismDay => 'Welttourismustag';

  @override
  String get holidayInternationalCoffeeDay => 'Internationaler Tag des Kaffees';

  @override
  String get holidayInternationalMusicDay => 'Internationaler Tag der Musik';

  @override
  String get holidayWorldSmileDay => 'Welttag des Lächelns';

  @override
  String get holidayWorldAnimalDay => 'Welttierschutztag';

  @override
  String get holidayWorldKindnessDay => 'Welttag der Freundlichkeit';

  @override
  String get holidayInternationalMensDay => 'Internationaler Männertag';

  @override
  String get holidayInternationalHappinessDay =>
      'Internationaler Tag des Glücks';

  @override
  String get holidayWorldHealthDay => 'Weltgesundheitstag';

  @override
  String get holidayEarthDay => 'Tag der Erde';

  @override
  String get holidayWorldBookDay => 'Welttag des Buches';

  @override
  String get holidayMothersDay => 'Muttertag';

  @override
  String get holidayInternationalFamilyDay => 'Internationaler Tag der Familie';

  @override
  String get holidayWorldOceansDay => 'Welttag der Ozeane';

  @override
  String get holidayFathersDay => 'Vatertag';

  @override
  String get holidayInternationalYogaDay => 'Internationaler Tag des Yoga';

  @override
  String get holidayInternationalFriendshipDay =>
      'Internationaler Tag der Freundschaft';

  @override
  String get holidayInternationalPeaceDay => 'Internationaler Tag des Friedens';

  @override
  String get holidayWorldMentalHealthDay =>
      'Welttag der psychischen Gesundheit';

  @override
  String get holidayWorldChildrensDay => 'Weltkindertag';

  @override
  String get holidayWorldMeditationDay => 'Weltmeditationstag';

  @override
  String get holidayUkraineUnity => 'Tag der Einheit der Ukraine';

  @override
  String get holidayUkraineTrinity => 'Pfingsten';

  @override
  String get holidayIvanKupala => 'Iwan Kupala';

  @override
  String get holidayUkraineStatehood => 'Tag der ukrainischen Staatlichkeit';

  @override
  String get holidayUkraineFlag => 'Tag der Nationalflagge der Ukraine';

  @override
  String get holidayUkraineDefenders =>
      'Tag der Verteidigerinnen und Verteidiger der Ukraine';

  @override
  String get holidayUkraineArmedForces => 'Tag der Streitkräfte der Ukraine';

  @override
  String get holidayBirthday => 'Geburtstag';

  @override
  String get holidayBirthdaySet => 'Datum festlegen';

  @override
  String get holidayBirthdayHint =>
      'Nur Tag und Monat werden gespeichert. Das Design erscheint nur an deinem Geburtstag auf diesem Gerät.';

  @override
  String get holidayBirthdayRemove => 'Datum entfernen';

  @override
  String get language => 'Sprache';

  @override
  String get systemLanguage => 'Systemsprache';

  @override
  String get languageSyncHint =>
      'Die Sprache wird über dein Konto synchronisiert. Mit „Systemsprache“ verwendet jedes Gerät seine eigene Sprache.';

  @override
  String get searchLanguage => 'Sprache suchen';

  @override
  String get noResults => 'Keine Sprachen gefunden';

  @override
  String get preferences => 'Allgemein';

  @override
  String get localOnly => 'Nur auf diesem Gerät';

  @override
  String get monthEmpty => 'Keine Einträge in diesem Monat';

  @override
  String get weekEmpty =>
      'Erstelle deinen ersten Eintrag, um deine Statistik zu sehen.';

  @override
  String get entries => 'Einträge';

  @override
  String get lastWeek => 'Letzte 7 Tage';

  @override
  String get averageMood => 'Durchschnittliche Stimmung';

  @override
  String get mood => 'Stimmung';

  @override
  String get notes => 'Notizen';

  @override
  String get noEntry => 'Kein Eintrag für diesen Tag';

  @override
  String get editDay => 'In „Tag“ öffnen';

  @override
  String get statsAllTime => 'Gesamter Zeitraum';

  @override
  String get statsCustomDates => 'Eigene Daten';

  @override
  String get statsEmptyRange => 'Keine Daten für diesen Zeitraum';

  @override
  String get statsCompare => 'Mit vorherigem Zeitraum vergleichen';

  @override
  String get statsReset => 'Zurücksetzen';

  @override
  String get statsAreas => 'Bereiche';

  @override
  String get statsMyAi => 'Meine KI';

  @override
  String get statsCards => 'Kennzahlen anpassen';

  @override
  String get statsByArea => 'Kennzahlen je Bereich';

  @override
  String get statsCompletedDaily => 'Pro Tag erledigt';

  @override
  String get statsRemaining => 'Übrig';

  @override
  String get statsMultiHint =>
      'Tippe für einen Bereich auf den Namen oder markiere mehrere Bereiche.';

  @override
  String get statsSeparate => 'Fokus- und Timerzeit werden getrennt gezählt.';

  @override
  String get statsLow => 'Minimum';

  @override
  String get statsHigh => 'Maximum';

  @override
  String get statsDaily => 'Pro Tag';

  @override
  String get statsSavedTimers => 'Gespeicherte Timerzeiten';

  @override
  String get statsTimerHint =>
      'Beim Abschließen einer Aufgabe pausieren die Timer. Die erfasste Zeit bleibt erhalten.';

  @override
  String get statsShortGoals => 'Ziele';

  @override
  String get statsShortFocus => 'Fokus';

  @override
  String get statsShortMeetings => 'Besprechungen';

  @override
  String get statsAiIntro =>
      'Wähle Zeitraum, Bereiche und Kennzahlen. Prüfe die Vorschau, kopiere den Bericht samt Prompt und füge ihn in deinen KI-Chat ein.';

  @override
  String get statsAiPrompt =>
      'Das ist ein Bericht aus meinem Denoti-Tagebuch. Antworte auf Deutsch und nutze nur die angegebenen Daten. Falls ich eine Frage gestellt habe, beantworte sie zuerst. Zeige Muster auf, vergleiche nach Möglichkeit die Zeiträume und schlage zwei konkrete nächste Schritte vor. Weise auf Lücken hin und werte fehlende Angaben nicht als null.';

  @override
  String get statsAiNoteCount => 'Anzahl der Notizen';

  @override
  String get statsAiDaysWithData => 'Nur Tage mit Daten';

  @override
  String get statsAiWeeklyGoals => 'Wochenziele';

  @override
  String get statsAiSummary => 'Übersicht';

  @override
  String get statsAiMetrics => 'In den Bericht aufnehmen';

  @override
  String get statsAiQuestion => 'Frage an die KI';

  @override
  String get statsAiTemplates => 'Fragevorlagen';

  @override
  String get statsAiPatterns => 'Finde Muster';

  @override
  String get statsAiCompare => 'Vergleiche die Zeiträume';

  @override
  String get statsAiPlan => 'Schlage einen Plan vor';

  @override
  String get statsAiNoQuestion => 'Ohne Frage';

  @override
  String get statsAiExcluded => 'Nicht im Bericht enthalten';

  @override
  String get statsAiPrivate =>
      'Texte von Einträgen und Notizen, Anhänge, Namen von Aufgaben und eigenen Bereichen, private Tracker, Daten aus Apple Health, Bildschirmzeit und Kalendertermine. Aus „Beziehungen“ werden nur Bewertungen mit Herzen übernommen.';

  @override
  String get statsAiOpen => 'Bericht ansehen';

  @override
  String get statsAiPreview => 'Vorschau';

  @override
  String get statsAiMissing => '—  Kein Wert für diesen Tag';

  @override
  String get statsAiSelect => 'Wähle mindestens eine Kennzahl';

  @override
  String get statsAiNoData => 'Keine Daten für den Bericht';

  @override
  String get statsAiCopied => 'Bericht kopiert';

  @override
  String get statsAiFailed =>
      'Der Bericht konnte nicht geteilt werden. Versuche es auf anderem Weg.';

  @override
  String get statsOverview => 'Übersicht';

  @override
  String get calendarAll => 'Alle Bereiche';

  @override
  String get calendarDots => 'Punkte';

  @override
  String get calendarScores => 'Zahlen';

  @override
  String get calendarFaces => 'Smileys';

  @override
  String get calendarFilter => 'Bereich';

  @override
  String get calendarFilterHint => 'Was soll unter dem Datum stehen?';

  @override
  String get calendarMood => 'Tagesstimmung';

  @override
  String get calendarUnrated => 'Unbewertet';

  @override
  String get calendarAreaEmpty =>
      'Für diesen Bereich gibt es an diesem Tag keinen Eintrag';

  @override
  String get calendarDotsHint => 'Ein Punkt markiert einen Tag mit Eintrag.';

  @override
  String get calendarHeartHint =>
      'Das Herz zeigt die Bewertung für diesen Tag.';

  @override
  String get calendarAreaScore => 'Bewertung des Bereichs';

  @override
  String get calendarDayDetails => 'Tageseintrag';

  @override
  String get previousMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get dataInfo => 'Dein Tagebuch';

  @override
  String get recentEntries => 'Letzte Einträge';

  @override
  String get back => 'Zurück';

  @override
  String get noMood => 'Keine Stimmung ausgewählt';

  @override
  String get editLanguage => 'Sprache ändern';

  @override
  String get migrationWarning =>
      'Einige ältere Einträge konnten nicht importiert werden. Die Originale sind noch auf diesem Gerät gespeichert.';

  @override
  String get done => 'Fertig';

  @override
  String get areas => 'Lebensbereiche';

  @override
  String get manageAreas => 'Bereiche verwalten';

  @override
  String get manage => 'Verwalten';

  @override
  String get addArea => 'Bereich hinzufügen';

  @override
  String get editArea => 'Bereich bearbeiten';

  @override
  String get areaName => 'Name';

  @override
  String get areaExample => 'Zum Beispiel Lesen';

  @override
  String get areaScale => 'Bewertungsskala';

  @override
  String get faces => 'Smileys';

  @override
  String get points => '1–5 Punkte';

  @override
  String get hearts => 'Herzen';

  @override
  String get heartLow => 'Schwierig';

  @override
  String get heartHigh => 'Zusammen';

  @override
  String get scaleHint =>
      'Die neue Skala gilt nur für neue Bewertungen. Frühere Bewertungen behalten ihre ursprüngliche Skala.';

  @override
  String get metricName => 'Zusätzliches Zahlenfeld';

  @override
  String get metricExample => 'Zum Beispiel Seiten';

  @override
  String get unit => 'Einheit';

  @override
  String get showInJournal => 'Im Tagebuch anzeigen';

  @override
  String get saveArea => 'Bereich speichern';

  @override
  String get emptyName => 'Gib einen Namen ein';

  @override
  String get duplicateName => 'Dieser Name ist schon vergeben';

  @override
  String get hidden => 'Ausgeblendet';

  @override
  String get moveUp => 'Nach oben';

  @override
  String get moveDown => 'Nach unten';

  @override
  String get work => 'Arbeit';

  @override
  String get sport => 'Sport';

  @override
  String get love => 'Beziehungen';

  @override
  String get sleep => 'Schlaf';

  @override
  String get duration => 'Dauer';

  @override
  String get minutes => 'Min.';

  @override
  String get hours => 'Std.';

  @override
  String get walk => 'Spaziergang';

  @override
  String get draft => 'Entwurf';

  @override
  String get savedState => 'Gespeichert';

  @override
  String get dayEdit => 'Bearbeiten';

  @override
  String get dayDiscard => 'Änderungen verwerfen';

  @override
  String get dayDiscardTitle => 'Entwurf verwerfen?';

  @override
  String get dayDiscardHint =>
      'Nicht gespeicherte Änderungen für diesen Tag gehen verloren. Der gespeicherte Eintrag bleibt erhalten.';

  @override
  String get dayDelete => 'Eintrag löschen';

  @override
  String dayDeleteTitle(String date) {
    return 'Eintrag vom $date löschen?';
  }

  @override
  String get dayDeleteHint =>
      'Stimmung, Eintragstext, Bewertungen und Kommentare zu Lebensbereichen sowie der Entwurf für diesen Tag werden gelöscht. Verknüpfte Notizen und der Tracker-Verlauf bleiben erhalten. Das lässt sich nicht rückgängig machen.';

  @override
  String get dayDeleted => 'Eintrag gelöscht';

  @override
  String get dayDraftError =>
      'Der Entwurf konnte nicht auf dem Gerät gespeichert werden.';

  @override
  String get dayInvalidFields =>
      'Prüfe die Eingaben in den Feldern der Lebensbereiche';

  @override
  String get dayDeleteError =>
      'Der Eintrag konnte nicht gelöscht werden. Versuch es noch einmal.';

  @override
  String get dayActions => 'Aktionen für den Eintrag';

  @override
  String get dayReadOnly => 'Nur ansehen';

  @override
  String get dayOlderDrafts => 'Ältere Entwürfe';

  @override
  String get dayReadOnlyHint =>
      'Du kannst nur den heutigen Tag und die fünf vorherigen Tage bearbeiten.';

  @override
  String get dayGoalAdd => 'Ziel hinzufügen';

  @override
  String get dayGoalHint => 'Zum Beispiel dreimal pro Woche spazieren gehen.';

  @override
  String get dayGoalWalk => 'Mehr spazieren gehen';

  @override
  String get dayGoalWork => 'Notiz zur Arbeit';

  @override
  String get dayGoalFrequency => 'Tage pro Woche';

  @override
  String get dayGoalMinutes => 'Mindestdauer pro Spaziergang';

  @override
  String get dayGoalSave => 'Ziel speichern';

  @override
  String get dayGoalEdit => 'Ziel bearbeiten';

  @override
  String get dayGoalRemove => 'Ziel löschen';

  @override
  String get dayGoalRule => 'Nur gespeicherte Einträge dieser Woche zählen.';

  @override
  String get dayGoalError =>
      'Das Ziel konnte nicht aktualisiert werden. Versuch es noch einmal.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count von $target';
  }

  @override
  String get dayGoalWeek => 'Wochenziel';

  @override
  String get areaNote => 'Notiz';

  @override
  String get invalidNumber => 'Gib eine ganze Zahl ein';

  @override
  String get manageHint =>
      'Tippe auf einen Bereich, um ihn zu bearbeiten. Ziehe am Griff, um die Reihenfolge zu ändern.';

  @override
  String get removeArea => 'Bereich entfernen';

  @override
  String get removeAreaHint =>
      'Deine bisherigen Einträge bleiben erhalten. Über „Bereich hinzufügen“ kannst du diesen Bereich wiederherstellen.';

  @override
  String get removeCycleHint =>
      'Auch die Zykluserinnerungen werden deaktiviert.';

  @override
  String get removeLoveHint => 'Der Emoji-Zähler wird deaktiviert.';

  @override
  String get dragArea => 'Zum Sortieren ziehen';

  @override
  String get areaTemplates => 'Vorgegebene Bereiche';

  @override
  String get restoreArea => 'Bereich wiederherstellen';

  @override
  String get customArea => 'Eigener Bereich';

  @override
  String get removedAreas => 'Entfernte Bereiche';

  @override
  String get activeArea => 'Bereits hinzugefügt';

  @override
  String get enableArea => 'Zum Tagebuch hinzufügen';

  @override
  String get privateTrackers => 'Tracker';

  @override
  String get privacyHint =>
      'Bei aktivierter Synchronisierung werden die Einstellungen und Tageswerte des Zählers zwischen verifizierten Geräten abgeglichen. Zyklusdaten bleiben auf diesem Gerät.';

  @override
  String get emojiCounter => 'Zähler';

  @override
  String get counterHint =>
      'Erscheint unter „Beziehungen“. Wähle ein Symbol, dessen Bedeutung nur du kennst.';

  @override
  String get counterStats => 'Zählerverlauf';

  @override
  String get counterUp => 'Eins hinzufügen';

  @override
  String get counterDown => 'Eins abziehen';

  @override
  String get activeDays => 'Aktive Tage';

  @override
  String get totalCount => 'Gesamt';

  @override
  String get week => 'Woche';

  @override
  String get month => 'Monat';

  @override
  String get year => 'Jahr';

  @override
  String get withEvents => 'Tage mit Ereignissen';

  @override
  String get withoutEvents => 'Andere Tage mit Einträgen';

  @override
  String get noEvents => 'Keine Ereignisse in diesem Zeitraum gespeichert';

  @override
  String get cycle => 'Zyklus';

  @override
  String get cycleDay => 'Zyklustag';

  @override
  String get periodDay => 'Periodentag';

  @override
  String get estimatedStart => 'Nächster Beginn (geschätzt)';

  @override
  String get estimateHint =>
      'Die Daten sind Schätzungen. Verwende sie nicht zur Verhütung.';

  @override
  String get periodStart => 'Periode hat begonnen';

  @override
  String get periodEnd => 'Periode beenden';

  @override
  String get periodHistory => 'Periodenkalender';

  @override
  String get periodOverlap =>
      'Prüfe die Daten. Perioden dürfen sich nicht überschneiden oder in der Zukunft beginnen.';

  @override
  String get flow => 'Blutungsstärke';

  @override
  String get lightFlow => 'Schwach';

  @override
  String get mediumFlow => 'Mittel';

  @override
  String get heavyFlow => 'Stark';

  @override
  String get feeling => 'Befinden';

  @override
  String get symptoms => 'Symptome';

  @override
  String get pain => 'Schmerzen';

  @override
  String get tired => 'Müdigkeit';

  @override
  String get bloating => 'Blähbauch';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get cycleDayHint =>
      'Die Angaben werden automatisch mit dem Tageseintrag gespeichert.';

  @override
  String get addPeriod => 'Periode hinzufügen';

  @override
  String get editPeriod => 'Daten ändern';

  @override
  String get startDate => 'Startdatum';

  @override
  String get endDate => 'Letzter Tag';

  @override
  String get ongoing => 'Dauert noch an';

  @override
  String get removePeriod => 'Datumsangaben löschen';

  @override
  String get removePeriodHint =>
      'Nur die Datumsangaben werden gelöscht. Deine täglichen Angaben bleiben erhalten.';

  @override
  String get noPeriods =>
      'Trage die Daten deiner letzten Periode ein, um zu beginnen.';

  @override
  String get cycleLength => 'Zykluslänge';

  @override
  String get periodLength => 'Dauer der Periode';

  @override
  String get daysUnit => 'Tage';

  @override
  String get optional => 'Optional';

  @override
  String get cycleHint =>
      'Wenn du die übliche Dauer kennst, gib sie in Tagen an. Nach drei vollständigen Zyklen basiert die Schätzung auf deinen letzten Einträgen.';

  @override
  String get reminder => 'Private Erinnerung';

  @override
  String get reminderHint =>
      'Am voraussichtlichen ersten Tag, ohne persönliche Details.';

  @override
  String get reminderBody => 'Nimm dir einen Moment für dich.';

  @override
  String get reminderError =>
      'Die Erinnerung konnte nicht eingerichtet werden. Prüfe, ob Mitteilungen erlaubt sind.';

  @override
  String get reminderTime => 'Uhrzeit der Erinnerung';

  @override
  String get lengthError =>
      'Gib ganze Tage an. Die Periode darf nicht länger als der Zyklus sein.';

  @override
  String get cycleDetails => 'Tägliche Einträge';

  @override
  String get areaIconTitle => 'Bereichssymbol';

  @override
  String get areaQuestionLabel => 'Frage zur Notiz';

  @override
  String get areaQuestionHint => 'Was ist dir in Erinnerung geblieben?';

  @override
  String get areaWorkPrompt => 'Was ist dir heute gelungen?';

  @override
  String get areaSportPrompt => 'Wie war dein Training?';

  @override
  String get areaLovePrompt => 'Was hat uns heute nähergebracht?';

  @override
  String get areaSleepPrompt => 'Wie hast du geschlafen?';

  @override
  String get areaPreviewTitle => 'Kartenvorschau im Tagebuch';

  @override
  String get areaCreate => 'Bereich erstellen';

  @override
  String get areaCreated => 'Bereich hinzugefügt';

  @override
  String get areaFieldsTitle => 'Tägliche Felder';

  @override
  String get areaAddField => 'Feld hinzufügen';

  @override
  String get areaEditField => 'Feld bearbeiten';

  @override
  String get areaRemoveField => 'Feld entfernen';

  @override
  String get areaRemoveFieldHint =>
      'Das Feld wird in neuen Einträgen nicht mehr angezeigt. Frühere Antworten bleiben erhalten.';

  @override
  String get areaFieldName => 'Feldname';

  @override
  String get areaFieldDuplicate => 'Ein Feld mit diesem Namen gibt es schon';

  @override
  String get areaFieldKind => 'Antworttyp';

  @override
  String get areaFieldNumber => 'Zahl';

  @override
  String get areaFieldText => 'Text';

  @override
  String get areaFieldYesNo => 'Ja oder nein';

  @override
  String get areaYes => 'Ja';

  @override
  String get areaNo => 'Nein';

  @override
  String get areaFocus => 'Fokuszeit';

  @override
  String get areaMeetings => 'Anzahl der Treffen';

  @override
  String get areaDistance => 'Strecke';

  @override
  String get areaTogether => 'Gemeinsame Zeit';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Notiz erweitern';

  @override
  String get areaApplyNote => 'Zurück zum Tageseintrag';

  @override
  String get areaDecimalHint =>
      'Gib eine Zahl von 0 bis 999999 mit bis zu drei Nachkommastellen ein.';

  @override
  String get areaNoteLimit => 'Bis zu 2.000 Zeichen';

  @override
  String get areaPreviousField => 'Feld aus einem früheren Eintrag';

  @override
  String get areaAnswerHint => 'Deine Antwort';

  @override
  String get areaFieldSample => 'Vorschau im Tagebuch';

  @override
  String get areaFieldOptional => 'Alle Felder sind optional.';

  @override
  String get areaFieldAdded => 'Feld hinzugefügt';

  @override
  String get areaGood => 'Gut';

  @override
  String get cycleNoEstimate =>
      'Für eine Schätzung gib den Beginn deiner Periode und deine übliche Zykluslänge an oder trage vier Startdaten ein.';

  @override
  String get cycleMissed =>
      'Der geschätzte Termin ist vorbei. Ergänze fehlende Daten, um die Schätzung zu aktualisieren.';

  @override
  String get cycleOpen =>
      'Trage den letzten Tag ein, wenn deine Periode vorbei ist.';

  @override
  String get privateOnly =>
      'Die Daten werden getrennt vom Tagebuch gespeichert. Andere Einträge für diesen Tag bleiben unverändert.';

  @override
  String get editCheckIn => 'Tageseinträge bearbeiten';

  @override
  String get privateDraft =>
      'Deine ungespeicherten Änderungen für diesen Tag sind berücksichtigt.';

  @override
  String get privateNoData => 'Keine Einträge an diesem Tag';

  @override
  String get editCounter => 'Anzahl ändern';

  @override
  String get privateCounterHint =>
      'Wähle einen Tag, um Ereignisse hinzuzufügen oder die Anzahl zu ändern. Mit null entfernst du die Markierung.';

  @override
  String get privateRestore =>
      'Schalte den Tracker wieder ein, um deinen Verlauf zu sehen. Erinnerungen musst du separat aktivieren.';

  @override
  String get privateCounterHidden =>
      'Blende den Bereich „Beziehungen“ ein, damit der Zähler unter „Mein Tag“ erscheint.';

  @override
  String get voiceTitle => 'Sprachnotiz';

  @override
  String get voiceStart => 'Aufnahme starten';

  @override
  String get voiceRecording => 'Aufnahme läuft';

  @override
  String get voicePaused => 'Aufnahme pausiert';

  @override
  String get voiceResume => 'Aufnahme fortsetzen';

  @override
  String get voicePause => 'Aufnahme pausieren';

  @override
  String get voiceFinish => 'Aufnahme beenden';

  @override
  String get voicePlay => 'Aufnahme anhören';

  @override
  String get voicePausePlay => 'Wiedergabe pausieren';

  @override
  String get voiceRedo => 'Neu aufnehmen';

  @override
  String get voiceHint =>
      'Audio wird nur mit separater Zustimmung synchronisiert. Du kannst deinem Eintrag Text hinzufügen.';

  @override
  String get voicePermission =>
      'Erlaube Denoti in den Systemeinstellungen den Mikrofonzugriff, um eine Sprachnotiz aufzunehmen.';

  @override
  String get voiceInterrupted =>
      'Aufnahme unterbrochen. Hör sie dir an, bevor du fortfährst.';

  @override
  String get voiceTooShort =>
      'Die Aufnahme ist zu kurz. Versuch es noch einmal.';

  @override
  String get voiceLimit =>
      'Die maximale Aufnahmedauer von 10 Minuten ist erreicht.';

  @override
  String get voiceUnavailable =>
      'Kein Mikrofon verfügbar. Prüfe das Eingabegerät.';

  @override
  String get voiceError => 'Audio nicht verfügbar. Versuch es noch einmal.';

  @override
  String get voiceDraftSaved =>
      'Sprachaufnahme im Entwurf des Tageseintrags gespeichert';

  @override
  String get mediaNoSpace =>
      'Nicht genug Speicherplatz. Gib Speicherplatz frei und versuch es noch einmal.';

  @override
  String get mediaAttach => 'An Eintrag anhängen';

  @override
  String get mediaDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get mediaDiscardHint =>
      'Ungespeicherte Änderungen an diesem Anhang gehen verloren. Dein Eintrag bleibt unverändert.';

  @override
  String get mediaDiscard => 'Änderungen verwerfen';

  @override
  String get inkTitle => 'Handschriftliche Notiz';

  @override
  String get inkPen => 'Stift';

  @override
  String get inkEraser => 'Radierer';

  @override
  String get inkUndo => 'Rückgängig';

  @override
  String get inkRedo => 'Wiederholen';

  @override
  String get inkClear => 'Zeichenfläche leeren';

  @override
  String get inkPreview => 'Vorschau';

  @override
  String get inkEdit => 'Zeichnung bearbeiten';

  @override
  String get inkHint =>
      'Schreib mit Stift, Finger oder Maus. Deine Notiz wird als Zeichnung gespeichert.';

  @override
  String get inkError => 'Die Zeichnung konnte nicht geöffnet werden.';

  @override
  String get inkColor => 'Stiftfarbe';

  @override
  String get inkSize => 'Strichstärke';

  @override
  String get inkLimit =>
      'Zu viele Striche. Mach einen Strich rückgängig oder leere die Zeichenfläche.';

  @override
  String get mediaVoice => 'Audio';

  @override
  String get mediaInk => 'Handschrift';

  @override
  String get mediaRemove => 'Anhang entfernen';

  @override
  String get mediaRemoveHint => 'Andere Notizen bleiben erhalten.';

  @override
  String get mediaOpenError =>
      'Der Anhang konnte nicht geöffnet werden. Versuch es noch einmal.';

  @override
  String get mediaMicUsage =>
      'Denoti braucht das Mikrofon für Sprachnotizen zu deinem Tag. Audio wird nur mit separater Zustimmung synchronisiert.';

  @override
  String get voicePlaying => 'Wiedergabe läuft';

  @override
  String get journalPromptTitle => 'Tagebucherinnerungen';

  @override
  String get journalPromptQuestion =>
      'Wann möchtest du ans Schreiben erinnert werden?';

  @override
  String get journalPromptBody => 'Wie war dein Tag? Zeit für eine Notiz.';

  @override
  String get journalMorning => 'Morgens';

  @override
  String get journalNoon => 'Mittags';

  @override
  String get journalEvening => 'Abends';

  @override
  String get journalCustomTime => 'Eigene Uhrzeit';

  @override
  String get journalWeekdays => 'Wochentage';

  @override
  String get journalChooseDay => 'Wähle mindestens einen Wochentag aus.';

  @override
  String get journalSkipSaved => 'Nach dem Tageseintrag nicht mehr erinnern';

  @override
  String get journalSameTime =>
      'Bei gleicher Uhrzeit erhältst du nur eine Mitteilung.';

  @override
  String get journalCustomHint =>
      'Du kannst deine eigene Uhrzeit mit anderen Erinnerungen kombinieren.';

  @override
  String get journalChooseTime => 'Wähle die Stunde und die Minute aus.';

  @override
  String get journalPermissionHint =>
      'Erlaube Mitteilungen für Denoti, um Erinnerungen zu erhalten.';

  @override
  String get journalTimeHint => 'Du kannst mehrere Optionen auswählen.';

  @override
  String get journalChooseSlot => 'Wähle eine Uhrzeit für die Erinnerung aus.';

  @override
  String get journalSavedToday =>
      'Dein heutiger Eintrag ist bereits gespeichert.';

  @override
  String get journalOtherReminders => 'Weitere Erinnerungen';

  @override
  String get goalsTitle => 'Meine Ziele';

  @override
  String get goalNew => 'Neues Ziel';

  @override
  String get goalCreate => 'Ziel erstellen';

  @override
  String get goalName => 'Name des Ziels';

  @override
  String get goalArea => 'Lebensbereich';

  @override
  String get goalRuleTitle => 'So zählt ein Tag';

  @override
  String get goalNoteRule =>
      'Schreibe eine Notiz im gewählten Bereich. Pro Tag zählt nur ein Eintrag.';

  @override
  String get goalWalkRule =>
      'Wähle unter „Sport“ die Option „Spaziergang“ und gib die Dauer ein.';

  @override
  String get goalNoteDays => 'Tage mit Notiz';

  @override
  String get goalWalkFrom => 'Spaziergänge ab';

  @override
  String get goalPrefs => 'Was magst du?';

  @override
  String get goalPark => 'Park';

  @override
  String get goalMusic => 'Musik';

  @override
  String get goalFriends => 'Freunde';

  @override
  String get goalPrefsHint => 'Deine Tipps richten sich nach diesen Vorlieben.';

  @override
  String get goalRemindDays => 'Erinnerungstage';

  @override
  String get goalRemindHint =>
      'Du kannst an jedem Wochentag Fortschritte machen.';

  @override
  String get goalAlertBody =>
      'Zeit für einen Schritt in Richtung deines Ziels.';

  @override
  String get goalEnd => 'Ziel beenden';

  @override
  String get goalEndHint =>
      'Die Erinnerungen enden. Deine Fortschritte aus dieser und den vergangenen Wochen bleiben im Verlauf erhalten.';

  @override
  String get goalEnded => 'Ziel beendet';

  @override
  String get goalAdded => 'Ziel hinzugefügt';

  @override
  String get goalThisWeek => 'Diese Woche';

  @override
  String get goalLastWeek => 'Letzte Woche';

  @override
  String get goalEmpty => 'Noch keine aktiven Ziele';

  @override
  String get goalEmptyHint =>
      'Wähle einen Bereich und lege fest, an wie vielen Tagen pro Woche du dir dafür Zeit nehmen möchtest.';

  @override
  String get goalNoAreas =>
      'Um ein Ziel zu erstellen, füge in den Einstellungen einen Bereich hinzu oder aktiviere einen.';

  @override
  String get goalIdea => 'Idee für ein neues Ziel';

  @override
  String get goalWorkHint => 'Schreib auf, was du heute geschafft hast.';

  @override
  String get goalParkHint => 'Geh im Park einen vertrauten Weg entlang.';

  @override
  String get goalMusicHint => 'Hör beim Spaziergang deine Lieblingsmusik.';

  @override
  String get goalFriendsHint => 'Lade Freunde zu einem Spaziergang ein.';

  @override
  String get goalCounted => 'Gewertete Einträge';

  @override
  String get goalNoEntries => 'Noch keine gewerteten Einträge';

  @override
  String get goalReward => 'Deine Belohnung';

  @override
  String get goalRewardItems => 'Design „Morgenrot“ und Ton „Wellen“';

  @override
  String get goalRewardHint =>
      'Deine Belohnung für das erreichte Ziel ist gespeichert. Das Design kannst du später auswählen.';

  @override
  String get goalArchived => 'Vergangene Wochen kannst du nur ansehen.';

  @override
  String get goalHistoryEmpty => 'Letzte Woche gab es keine Ziele';

  @override
  String get goalInactive =>
      'Dieser Bereich ist ausgeblendet. Erinnerungen sind pausiert.';

  @override
  String get goalProgressTitle => 'Zielfortschritt';

  @override
  String get goalOpenEntry => 'Eintrag öffnen';

  @override
  String get goalCountedToday => 'Heute zählt schon mit';

  @override
  String get calendarFirstTitle => 'Hier erscheinen deine Einträge';

  @override
  String get calendarFirstHint =>
      'Schreibe deinen ersten Eintrag. Du findest ihn später über das Datum wieder.';

  @override
  String get calendarFirstAction => 'Zum ersten Eintrag';

  @override
  String get calendarNoMatches =>
      'Für diesen Bereich gibt es in diesem Monat keine Einträge.';

  @override
  String get calendarClearFilter => 'Alle Bereiche anzeigen';

  @override
  String get calendarToday => 'Zu heute';

  @override
  String get archiveWeek => 'Wochenstatistik';

  @override
  String get archiveWeekEmpty => 'Für diese Woche gibt es keine Einträge.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Bewertete Tage · $count von $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'An $count von $total Tagen hast du 4 oder 5 Punkte vergeben.';
  }

  @override
  String get statsViewEntries => 'Alle Einträge ansehen';

  @override
  String get statsBestMonth => 'Bester Monat';

  @override
  String get statsStreak => 'Längste Serie (Tage)';

  @override
  String get statsUnrated => 'Einträge ohne Bewertung';

  @override
  String get statsRatings => 'Bewertungen';

  @override
  String get statsPrevious => 'Vorheriger Zeitraum';

  @override
  String get statsNext => 'Nächster Zeitraum';

  @override
  String get statsCurrent => 'Aktueller Zeitraum';

  @override
  String get statsPeriod => 'Zeitraum der Übersicht';

  @override
  String statsThrough(String date) {
    return 'Bis einschließlich $date';
  }

  @override
  String get statsYearEmpty => 'Keine Einträge in diesem Jahr';

  @override
  String get statsSample => 'Beispiel · Wochenübersicht';

  @override
  String get statsStart => 'Was hebt deine Stimmung?';

  @override
  String get statsHint =>
      'Bewerte deinen Tag und halte fest, was du gemacht hast. Nach ein paar Tagen siehst du, wann du dich besser gefühlt hast.';

  @override
  String get statsChange =>
      'Im Vergleich zu denselben Wochentagen der Vorwoche';

  @override
  String get statsInsight => 'Die Woche im Überblick';

  @override
  String statsPeak(String score) {
    return 'Beste Stimmung · $score von 5';
  }

  @override
  String get statsNoRatings =>
      'Bewerte deine Stimmung, um den Durchschnitt zu sehen.';

  @override
  String get statsFieldSummary => 'Zusätzliche Felder';

  @override
  String get statsAverage => 'Durchschnitt';

  @override
  String get statsWalks => 'Spaziergänge';

  @override
  String get statsWalkTime => 'Zeit beim Spazierengehen';

  @override
  String get statsTimedWalks => 'Spaziergänge mit Zeitangabe';

  @override
  String get statsScaleNote =>
      'Nur Bewertungen auf derselben Skala werden verglichen.';

  @override
  String get statsNoAreaScore =>
      'Für diesen Bereich gibt es im gewählten Zeitraum keine Bewertungen.';

  @override
  String get statsRelated => 'Zugehörige Einträge';

  @override
  String get statsWalkMood => 'Spaziergänge und Stimmung';

  @override
  String get statsWithWalk => 'Spaziergang markiert';

  @override
  String get statsNoWalkMark => 'Kein Spaziergang markiert';

  @override
  String get statsWalkMissing =>
      'Bewerte deine Stimmung an Tagen mit und ohne markierten Spaziergang, um sie zu vergleichen.';

  @override
  String get statsWalkCaution =>
      'Eine Woche reicht für Schlussfolgerungen nicht aus. Vielleicht warst du auch an anderen Tagen spazieren, ohne es zu markieren.';

  @override
  String get statsLocalTip => 'Aus deinen Einträgen · Auf diesem Gerät';

  @override
  String statsWalkIdea(String minutes) {
    return 'Wie wäre es mit einem Spaziergang von $minutes Minuten? Bewerte danach deine Stimmung.';
  }

  @override
  String get statsWalkPlan => 'Plan für Spaziergänge ansehen';

  @override
  String get statsCreateWalk => 'Spaziergang planen';

  @override
  String get statsEnableSport =>
      'Aktiviere den Bereich „Sport“, um einen Spaziergang zu planen.';

  @override
  String get statsWalkDiff => 'Differenz der mittleren Stimmungswerte';

  @override
  String get statsRatedDays => 'Tage mit Bewertung';

  @override
  String get statsWalkDays => 'Tage mit markiertem Spaziergang';

  @override
  String get statsLowest => 'Niedrigste Stimmungsbewertung';

  @override
  String get planWhenAlert => 'Wann erinnern?';

  @override
  String get planAlertPast =>
      'Der Zeitpunkt für die Erinnerung ist schon vorbei.';

  @override
  String get planAlertMissing =>
      'Diese Uhrzeit gibt es an diesem Tag wegen der Zeitumstellung nicht.';

  @override
  String get planAlertNone =>
      'Für diese Aufgabe stehen keine weiteren Mitteilungen an.';

  @override
  String get planAlertSkip => 'Ohne Mitteilung speichern?';

  @override
  String get planAlertLater => 'Nur künftige Erinnerungen werden geplant.';

  @override
  String get planAlertFull =>
      'Die Warteschlange für Mitteilungen ist voll. Öffne Denoti kurz vor dem Aufgabentermin, um den Zeitplan zu aktualisieren.';

  @override
  String get planSaved => 'Aufgabe gespeichert';

  @override
  String get planAlertScheduled => 'Mitteilung geplant';

  @override
  String get planAlertNotSet => 'Mitteilung nicht geplant';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes Minuten vorher';
  }

  @override
  String get planHourBefore => '1 Stunde vorher';

  @override
  String get repeatReminderMonth =>
      'Fehlt der gewählte Tag im Monat, fällt die Erinnerung auf den letzten Tag. Danach gilt wieder der ursprüngliche Zeitplan.';

  @override
  String get repeatAlarmMonth =>
      'Fehlt der gewählte Tag im Monat, klingelt der Wecker am letzten Tag. Danach gilt wieder der ursprüngliche Zeitplan.';

  @override
  String get repeatTaskCount =>
      'Jede geplante Aufgabe zählt einmal, auch wenn du sie überspringst.';

  @override
  String get repeatReminderCount =>
      'Jede Erinnerungszeit zählt einzeln. Eine Pause verlängert den Zeitplan nicht.';

  @override
  String get repeatAlarmCount =>
      'Jeder geplante Weckruf zählt einmal. Schlummern zählt nicht als weitere Wiederholung.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Pro Tag – $times · Geplante Tage – $days';
  }

  @override
  String get repeatLastAlert => 'Letzte Mitteilung';

  @override
  String get repeatLastAlarm => 'Letzter Weckruf';

  @override
  String get soundRemoveFailed =>
      'Der Ton konnte nicht gelöscht werden. Versuche es noch einmal.';

  @override
  String get soundFromArea => 'Ton des Bereichs';

  @override
  String get soundFromGroup => 'Gruppenton';

  @override
  String get soundForReminder => 'Für diese Erinnerung';

  @override
  String get scheduleStartHint => 'Der Zeitplan beginnt an diesem Tag.';

  @override
  String get scheduleEndTitle => 'Enddatum';

  @override
  String get scheduleEndHint => 'Dieser Tag ist im Zeitplan enthalten.';

  @override
  String get scheduleChooseEnd => 'Datum auswählen';

  @override
  String scheduleTaskAt(String time) {
    return 'Aufgabe um $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Wähle ein Startdatum, das nicht nach dem Enddatum liegt.';

  @override
  String get notesAllTab => 'Alle';

  @override
  String get notesFolders => 'Ordner';

  @override
  String get notesFolder => 'Ordner';

  @override
  String get notesFolderName => 'Ordnername';

  @override
  String get notesUnfiled => 'Ohne Ordner';

  @override
  String get notesMyFolders => 'Meine Ordner';

  @override
  String get notesByDate => 'Nach Datum';

  @override
  String get notesNewFolder => 'Neuer Ordner';

  @override
  String get notesEditFolder => 'Ordner bearbeiten';

  @override
  String get notesFolderColor => 'Ordnerfarbe';

  @override
  String get notesMoveFolder => 'Ordner verschieben';

  @override
  String get notesMove => 'In Ordner verschieben';

  @override
  String get notesDeleteFolder => 'Ordner löschen?';

  @override
  String get notesDeleteFolderHint =>
      'Notizen werden unter „Ohne Ordner“ abgelegt. Unterordner rücken eine Ebene nach oben.';

  @override
  String get notesSorting => 'Sortierung';

  @override
  String get notesSortName => 'Nach Name';

  @override
  String get notesSortChanged => 'Zuletzt geändert';

  @override
  String get notesSortNew => 'Neueste zuerst';

  @override
  String get notesSortOld => 'Älteste zuerst';

  @override
  String get notesSortManual => 'Eigene Reihenfolge';

  @override
  String get notesFolderSearch => 'Ordner suchen';

  @override
  String get notesEmptyFolder => 'Leerer Ordner';

  @override
  String get notesSubfolders => 'Unterordner';

  @override
  String get notesLinkDay => 'Mit Tag verknüpfen';

  @override
  String get notesCreate => 'Notiz erstellen';

  @override
  String get notesEmptyTitle => 'Halte deinen ersten Gedanken fest';

  @override
  String get notesEmptyBody => 'Beginne mit ein paar Worten.';

  @override
  String get notesSearch => 'Notizen durchsuchen';

  @override
  String get notesPinned => 'Angeheftet';

  @override
  String get notesRecent => 'Zuletzt bearbeitet';

  @override
  String get notesResults => 'Suchergebnisse';

  @override
  String get notesNoResults => 'Keine Notizen gefunden';

  @override
  String get notesClearSearch => 'Suche löschen';

  @override
  String get notesTitle => 'Titel';

  @override
  String get notesBody => 'Schreib deinen Gedanken auf…';

  @override
  String get notesSaving => 'Wird gespeichert…';

  @override
  String get notesSaveError =>
      'Die Notiz konnte nicht gespeichert werden. Dein Text ist noch im Editor.';

  @override
  String get notesPin => 'Notiz anheften';

  @override
  String get notesUnpin => 'Notiz lösen';

  @override
  String get notesDelete => 'Notiz löschen';

  @override
  String get notesDeleteTitle => 'Diese Notiz löschen?';

  @override
  String get notesDeleteBody =>
      'Die Notiz und ihre Verknüpfungen werden gelöscht. Dein Tagebuch und deine Aufgaben bleiben unverändert.';

  @override
  String get notesActionError =>
      'Die Notizen konnten nicht aktualisiert werden. Versuche es erneut.';

  @override
  String get notesEmptyError =>
      'Gib einen Titel oder Text ein, um die Notiz zu speichern.';

  @override
  String get notesEdit => 'Notiz bearbeiten';

  @override
  String get noteLink => 'Verknüpfen';

  @override
  String get noteLinkTitle => 'Notiz verknüpfen';

  @override
  String get noteLinkHint => 'Du kannst mehrere Verknüpfungen hinzufügen.';

  @override
  String get noteUnlink => 'Verknüpfung lösen';

  @override
  String get noteLinkTask => 'Aufgabe wählen';

  @override
  String get noteLinkArea => 'Bereich wählen';

  @override
  String get noteLinkDay => 'Tag wählen';

  @override
  String get noteLinkSeries => 'Ganze Serie';

  @override
  String get noteLinkOnce => 'Nur dieses Mal';

  @override
  String get noteLinkDayHint =>
      'Die Verknüpfung mit einem Tag ändert weder seine Bewertung noch die Statistik.';

  @override
  String get noteLinkNoResults => 'Keine Treffer';

  @override
  String get notesForDay => 'Notizen für diesen Tag';

  @override
  String get notesAll => 'Alle Notizen';

  @override
  String get notesLinkExisting => 'Bestehende Notiz verknüpfen';

  @override
  String get notesNoneForDay => 'Für diesen Tag gibt es noch keine Notizen';

  @override
  String get notesLinkEmpty => 'Keine weiteren Notizen zum Verknüpfen';

  @override
  String get notesUnlinkDayHint =>
      'Die Notiz bleibt in der Liste. Andere Verknüpfungen bleiben erhalten.';

  @override
  String get notesForDayFilter => 'Dieser Tag';

  @override
  String get notesForArea => 'Notizen zum Bereich';

  @override
  String get notesAllInArea => 'Alle im Bereich';

  @override
  String notesOnDate(String date) {
    return 'Am $date';
  }

  @override
  String get notesNoneForArea => 'Noch keine Notizen in diesem Bereich';

  @override
  String get notesNoneForAreaDay =>
      'Für den gewählten Tag gibt es in diesem Bereich keine Notizen';

  @override
  String get notesUnlinkAreaHint =>
      'Die Notiz und ihre anderen Verknüpfungen bleiben erhalten.';

  @override
  String get notesInactiveArea =>
      'Dieser Bereich ist ausgeblendet oder gelöscht. Stelle ihn in „Mein Tag“ wieder her, um Notizen zu verknüpfen.';

  @override
  String get notesCreateHere => 'Hier erstellen';

  @override
  String get notesNoActiveAreas =>
      'Füge unter „Tag“ einen Bereich hinzu, um Notizen damit zu verknüpfen.';

  @override
  String get notesLinkAreaDay =>
      'Die Notiz wird mit dem Bereich und dem ausgewählten Tag verknüpft.';

  @override
  String get notesForTask => 'Aufgabennotizen';

  @override
  String get notesThisOccurrence => 'Dieser Termin';

  @override
  String get notesNoneForTask => 'Noch keine Notizen zu dieser Aufgabe';

  @override
  String get notesNoneForOccurrence => 'Noch keine Notizen zu diesem Termin';

  @override
  String get notesNoneForSeries => 'Noch keine Notizen für die ganze Serie';

  @override
  String get notesUnlinkTaskHint =>
      'Die Notiz und ihre anderen Verknüpfungen bleiben erhalten.';

  @override
  String get notesUnlinkSeriesHint =>
      'Die Notiz gilt nicht mehr für die ganze Serie. Verknüpfungen mit einzelnen Terminen bleiben erhalten.';

  @override
  String get notesAttachSeriesHint =>
      'Die Notiz ist bei jedem Termin dieser Aufgabe verfügbar.';

  @override
  String get notesAttachOccurrenceHint =>
      'Die Notiz wird nur mit diesem Termin verknüpft.';

  @override
  String get notesTaskUnavailable => 'Dieser Termin ist nicht mehr verfügbar.';

  @override
  String get notesTaskCalendarHint =>
      'Wähle einen Tag, an dem die Aufgabe geplant ist.';

  @override
  String get notesTextMode => 'Text';

  @override
  String get notesReadMode => 'Lesen';

  @override
  String get notesFormatting => 'Formatierung';

  @override
  String get notesPlain => 'Ohne Formatierung';

  @override
  String get notesHeading => 'Überschrift';

  @override
  String get notesBold => 'Fett';

  @override
  String get notesItalic => 'Kursiv';

  @override
  String get notesBullets => 'Aufzählung';

  @override
  String get notesNumbered => 'Nummerierte Liste';

  @override
  String get notesChecklist => 'Checkliste';

  @override
  String get notesQuote => 'Zitat';

  @override
  String get notesCode => 'Code';

  @override
  String get notesStrike => 'Durchgestrichen';

  @override
  String get notesLargerText => 'Text vergrößern';

  @override
  String get notesNormalText => 'Normale Textgröße';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done von $total';
  }

  @override
  String get notesUndo => 'Rückgängig';

  @override
  String get notesRedo => 'Wiederholen';

  @override
  String get notesImportFile => '.md importieren';

  @override
  String get notesExportFile => 'Als .md speichern';

  @override
  String get notesFilePreview => 'Schreibgeschützt';

  @override
  String get notesFileCopyHint =>
      'Denoti fügt eine Kopie hinzu. Die Originaldatei bleibt unverändert.';

  @override
  String get notesFileAdd => 'Zu Notizen hinzufügen';

  @override
  String get notesFileInvalid =>
      'Wähle eine UTF-8-Textdatei mit der Endung .md oder .markdown.';

  @override
  String get notesFileTooLarge => 'Wähle eine Datei mit höchstens 2 MB.';

  @override
  String get notesFileEmpty => 'Die Datei enthält keinen Text.';

  @override
  String get notesFileReadError => 'Die Datei konnte nicht gelesen werden.';

  @override
  String get notesFileChooseAnother => 'Andere Datei wählen';

  @override
  String get notesFileWriteError =>
      'Die Datei konnte nicht gespeichert werden. Wähle einen anderen Speicherort oder versuche es erneut.';

  @override
  String get notesFileSaved => 'Datei gespeichert';

  @override
  String get notesFileExportTitle => 'Als Datei speichern';

  @override
  String get notesFileExportHint =>
      'Die Datei enthält nur Titel und Text. Verknüpfungen bleiben in Denoti. Dein App-Passwort schützt die Datei nicht.';

  @override
  String get notesFileBack => 'Zurück zur Notiz';

  @override
  String get notesFileName => 'Dateiname';

  @override
  String get notesFileDuplicate =>
      'Diese Notiz ist bereits vorhanden. Wenn du fortfährst, wird eine weitere Kopie erstellt.';

  @override
  String get notesFileUnsupported =>
      'Auf diesem Gerät können keine Dateien ausgewählt werden.';

  @override
  String get hideKeyboard => 'Tastatur ausblenden';

  @override
  String get localDevice => 'Einträge nur auf diesem Gerät';

  @override
  String get settingsDevice => 'Auf diesem Gerät';

  @override
  String get storagePrivacy =>
      'Deine Einträge werden auf diesem Gerät gespeichert. Mit deiner Zustimmung synchronisiert Denoti Änderungen zwischen verifizierten Geräten mit Ende-zu-Ende-Verschlüsselung. Der Server löscht die Änderungen nach Bestätigung der Speicherung, spätestens nach 30 Tagen.';

  @override
  String get welcomeTasksDetail => 'Einmalige und wiederkehrende Aufgaben.';

  @override
  String get subtaskList => 'Unteraufgaben';

  @override
  String get subtaskAdd => 'Unteraufgabe hinzufügen';

  @override
  String get subtaskEdit => 'Unteraufgabe bearbeiten';

  @override
  String get subtaskDetails => 'Beschreibung';

  @override
  String get subtaskClose => 'Unteraufgabe abschließen';

  @override
  String get subtaskRemoved => 'Unteraufgabe abgeschlossen';

  @override
  String get areaCloseToday => 'Für diesen Tag abhaken';

  @override
  String get areaReopenToday => 'Häkchen entfernen';

  @override
  String get areaClosedToday => 'Bereich für diesen Tag abgehakt';

  @override
  String get areaUndo => 'Rückgängig';

  @override
  String get timerNotifications => 'Timer-Mitteilungen';

  @override
  String get timerLockScreen => 'Auf dem Sperrbildschirm anzeigen';

  @override
  String get timerLockDenied =>
      'Erlaube Live-Aktivitäten für Denoti in den iPhone-Einstellungen.';

  @override
  String get timerLockFailed =>
      'Der Timer konnte auf dem Sperrbildschirm nicht angezeigt werden.';

  @override
  String get timerNextTask => 'Nächste';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Fortsetzen';

  @override
  String get timerEndedBody =>
      'Die Zeit ist um. Schau in Denoti nach dem Timer.';

  @override
  String get buildLabel => 'Build';

  @override
  String get workTimer => 'Timer';

  @override
  String get workEndTime => 'Endzeit';

  @override
  String get workTimerReset => 'Timer zurücksetzen';

  @override
  String get workTimerResetHint =>
      'Der Timer und die erfasste Zeit werden zurückgesetzt.';

  @override
  String get workTimerExpired => 'Die Zeit ist um';

  @override
  String get workTimerAlert => 'Bei Ablauf benachrichtigen';

  @override
  String get workTimerRunning => 'Läuft';

  @override
  String get subtaskClearConfirm =>
      'Aufgabe abschließen und Unteraufgaben behalten?';

  @override
  String get workScheduleConfirm =>
      'Wenn du den Zeitplan änderst, werden einige Wiederholungen samt Timern und Unteraufgaben gelöscht. Änderungen speichern?';

  @override
  String get healthIntegrations => 'Integrationen';

  @override
  String get healthAutoImport => 'Automatisch ins Tagebuch eintragen';

  @override
  String get healthAutoHint =>
      'Die Schlafdauer sowie Art und Dauer jedes Trainings werden auch für frühere Tage automatisch aktualisiert. Bei aktivierter Synchronisierung werden diese Daten an deine vertrauenswürdigen Geräte übertragen.';

  @override
  String get healthAutoRemove =>
      'Automatische Summen für deaktivierte Kategorien aus dem Tagebuch und von synchronisierten Geräten entfernen? Manuelle Einträge bleiben erhalten.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Trainings';

  @override
  String get healthHint =>
      'Sieh dir die ausgewählten Daten auf diesem iPhone an. Denoti speichert sie weder im Tagebuch noch auf einem Server.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'Öffne in Health dein Profil → „Apps und Dienste“ → Connect. Erlaube das Speichern von Schlafdaten und Trainings. Lass Garmin Connect geöffnet, während du deine Uhr synchronisierst. Erlaube Denoti, die ausgewählten Daten zu lesen.';

  @override
  String get healthSourceReview =>
      'Kehre zu Denoti zurück. Die offene Vorschau aktualisiert sich automatisch. Wird dasselbe Training aus zwei Quellen angezeigt, füge es nur einmal hinzu.';

  @override
  String get healthSources => 'Datenquellen';

  @override
  String get healthSourceSetup => 'So verbindest du Apps';

  @override
  String get healthStravaGuide =>
      'Gehe in Strava zu „Du“ → „Einstellungen“ → „Apps und Geräte verwalten“ → Health. Tippe auf „+“ → „Connect“, erlaube das Speichern von Trainings und aktiviere „Send to Health“.';

  @override
  String get healthPolarGuide =>
      'Gehe in Polar Flow zu „Mehr“ → „Allgemeine Einstellungen“ und aktiviere Apple Health. Erlaube das Speichern von Schlafdaten und Trainings. Wenn keine Daten angezeigt werden, tippe auf „Jetzt synchronisieren“.';

  @override
  String get healthOuraGuide =>
      'Gehe im Menü von Oura zu „Einstellungen“ → „Datenfreigabe“ → Apple Health und aktiviere „Connect to Health“. Erlaube das Speichern von Trainings und Schlafdaten einschließlich der Schlafphasen. Ab Gen3 brauchst du eine aktive Oura-Mitgliedschaft.';

  @override
  String get healthSleepStages => 'Schlafphasen';

  @override
  String get healthSleepCore => 'Leichtschlaf';

  @override
  String get healthSleepDeep => 'Tiefschlaf';

  @override
  String get healthSleepREM => 'REM-Schlaf';

  @override
  String get healthSleepUnspecified => 'Phase nicht angegeben';

  @override
  String get healthAllSources => 'Alle Quellen';

  @override
  String get healthWorkoutDuplicate =>
      'Verschiedene Quellen haben möglicherweise dasselbe Training erfasst. Wähle den Eintrag aus, den du hinzufügen möchtest.';

  @override
  String get healthRead => 'Zugriff anfragen und ansehen';

  @override
  String get healthUnavailable =>
      'Apple Health ist auf diesem Gerät nicht verfügbar.';

  @override
  String get healthEmpty => 'Keine Einträge verfügbar';

  @override
  String get healthHelp =>
      'Prüfe den Zugriff von Denoti unter Health → Profil → Apps. Du kannst Daten weiterhin manuell eingeben.';

  @override
  String get healthError =>
      'Daten konnten nicht gelesen werden. Versuche es erneut.';

  @override
  String get healthCancelled => 'Anfrage abgebrochen.';

  @override
  String get healthSleepWindow =>
      'Nachtschlaf zählt für den Tag, an dem du aufwachst. Nickerchen kannst du separat hinzufügen.';

  @override
  String get healthOverlap =>
      'Zeitlich überlappende Trainings sind von der Summe ausgeschlossen.';

  @override
  String get healthWalking => 'Gehen';

  @override
  String get healthRunning => 'Laufen';

  @override
  String get healthCycling => 'Radfahren';

  @override
  String get healthSwimming => 'Schwimmen';

  @override
  String get healthOtherWorkout => 'Anderes Training';

  @override
  String get healthTotal => 'Gesamt';

  @override
  String get healthPreview => 'Vorschau';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Krafttraining';

  @override
  String get healthHiking => 'Wandern';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthHiit => 'Hochintensives Intervalltraining';

  @override
  String get healthElliptical => 'Crosstrainer';

  @override
  String get healthRowing => 'Rudern';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Zum Tag hinzufügen';

  @override
  String get healthSkip => 'Überspringen';

  @override
  String get healthAdded => 'Zum Tag hinzugefügt';

  @override
  String get healthSkipped => 'Übersprungen';

  @override
  String get healthKeep => 'Manuellen Eintrag behalten';

  @override
  String get healthSeparate => 'Separat zählen';

  @override
  String get healthConflict => 'Schon gezählt?';

  @override
  String get healthConflictHint =>
      'Wenn es sich um ein anderes Training handelt, zähle es separat. Dein Eintrag und dein Timer bleiben unverändert.';

  @override
  String get healthManual => 'Manueller Eintrag';

  @override
  String get healthReplace => 'Das zeitlich überlappende Training ersetzen?';

  @override
  String get healthReplaceHint =>
      'Nur das ausgewählte Training zählt zur Gesamtsumme.';

  @override
  String get healthShowSport => '„Sport“ in „Mein Tag“ anzeigen';

  @override
  String get healthClear => 'Trainingsauswahl zurücksetzen';

  @override
  String get healthClearHint =>
      'Alle für dieses Tagebuch auf diesem iPhone gespeicherten Entscheidungen löschen? Health-Daten und manuelle Einträge bleiben unverändert.';

  @override
  String get healthMissing =>
      'Einige bestätigte Trainings sind nicht verfügbar. Prüfe deine Einträge und Zugriffsrechte in Apple Health.';

  @override
  String get healthClearDay => 'Auswahl für diesen Tag zurücksetzen';

  @override
  String get healthClearDayHint =>
      'Trainingsauswahl für diesen Tag auf diesem iPhone zurücksetzen? Manuelle Einträge und Health-Daten bleiben unverändert.';

  @override
  String get healthWorkoutHint =>
      'Auf diesem iPhone erscheinen unter „Sport“ nur bestätigte Trainings. Deine Gesundheitsdaten werden nie an den Server gesendet.';

  @override
  String get healthFrom => 'Aus Apple Health';

  @override
  String get healthReview => 'Trainings prüfen';

  @override
  String get healthNight => 'Nachtschlaf';

  @override
  String get healthNap => 'Nickerchen';

  @override
  String get healthReviewSleep => 'Schlaf prüfen';

  @override
  String get healthSleepHint =>
      'Unter „Schlaf“ erscheinen auf diesem iPhone nur bestätigte Einträge. Deine Daten bleiben auf diesem Gerät.';

  @override
  String get healthSleepManual =>
      'Es gibt bereits einen manuellen Eintrag. Du kannst ihn behalten oder den Schlaf aus Apple Health separat anzeigen. Die Zeit zählt nur einmal.';

  @override
  String get healthSleepSeparate => 'Separat anzeigen';

  @override
  String get healthSleepOverlap =>
      'Wähle für jeden Schlafzeitraum eine Quelle.';

  @override
  String get healthSleepReplace =>
      'Die ausgewählte Quelle für diesen Schlafzeitraum ersetzen?';

  @override
  String get healthShowSleep => '„Schlaf“ in „Mein Tag“ anzeigen';

  @override
  String get healthSleepMissing =>
      'Einige Schlafeinträge sind nicht verfügbar. Prüfe deine Einträge und Zugriffsrechte in Apple Health.';

  @override
  String get healthClearSleep => 'Schlafauswahl zurücksetzen';

  @override
  String get healthClearSleepDay => 'Schlafauswahl für diesen Tag zurücksetzen';

  @override
  String get healthClearSleepHint =>
      'Schlafauswahl für dieses Tagebuch auf diesem iPhone zurücksetzen? Manuelle Einträge und Health-Daten bleiben unverändert.';

  @override
  String get healthClearSleepDayHint =>
      'Schlafauswahl für diesen Tag zurücksetzen? Manuelle Einträge und Health-Daten bleiben unverändert.';

  @override
  String get healthAsNap => 'Als Nickerchen markieren';

  @override
  String get healthAsNight => 'Als Nachtschlaf markieren';
}
