// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class StringsNl extends Strings {
  StringsNl([String locale = 'nl']) : super(locale);

  @override
  String get welcomeTitle => 'Wat maakt je\ndag beter?';

  @override
  String get welcomeJournal => 'Stemming en notities';

  @override
  String get welcomeJournalDetail => 'Beoordeel werk, sport en relaties apart.';

  @override
  String get welcomePlans => 'Terugkerende plannen';

  @override
  String get welcomePlansDetail => 'Taken, herinneringen en wekkers.';

  @override
  String get welcomeStats => 'Statistieken en kalender';

  @override
  String get welcomeStatsDetail => 'Op welke dagen voelde je je beter?';

  @override
  String get localPhone => 'Je dagboek blijft op je telefoon';

  @override
  String get localMac => 'Je dagboek blijft op je Mac';

  @override
  String get localDetail => 'Gratis en zonder aanmelding.';

  @override
  String get sync => 'Synchronisatie tussen apparaten';

  @override
  String get syncDetail => 'Binnenkort · 5 USD per maand';

  @override
  String get syncPrivacy =>
      'De server bewaart versleutelde wijzigingen tot de levering, maximaal 30 dagen.';

  @override
  String get syncOnlineOnly =>
      'Beide apparaten moeten tegelijk online zijn. Wijzigingen blijven op het apparaat waarop je ze hebt gemaakt tot het andere apparaat de ontvangst bevestigt.';

  @override
  String get syncConsentRequired =>
      'Voor uitgestelde levering is opnieuw je toestemming nodig.';

  @override
  String get syncQueueConsent => 'Uitgestelde levering inschakelen';

  @override
  String get syncQueueTerms =>
      'Zodra je Denoti opent, ontvang je automatisch wijzigingen, ook als het andere apparaat offline is. Synchronisatie gebruikt end-to-endversleuteling. Schakel je synchronisatie uit, dan stopt de uitwisseling. De server verwijdert al ontvangen wijzigingen zodra het ontvangende apparaat de opslag bevestigt, uiterlijk na 30 dagen.';

  @override
  String get authTitle => 'Account';

  @override
  String get authLocal => 'Lokale modus';

  @override
  String get authLocalInfo =>
      'Na het inloggen synchroniseert Denoti automatisch de geschiedenis, wijzigingen en verwijderingen tussen apparaten met hetzelfde account voor de categorieën die op beide zijn gekozen. Als je de bijbehorende categorieën inschakelt, geldt dit ook voor de dagstanden van de teller en de koppelingen van taken met ‘Relaties’.';

  @override
  String get authUnavailable =>
      'Inloggen is nog niet ingesteld in deze versie.';

  @override
  String get authSignIn => 'Inloggen zonder Denoti-wachtwoord';

  @override
  String get authEnter => 'Inloggen bij Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Inloggen met $provider';
  }

  @override
  String get authConnected => 'Ingelogd';

  @override
  String get authMethods => 'Inlogmethoden';

  @override
  String get authCode => 'Eenmalige code';

  @override
  String get authCodeHint =>
      'Kopieer de code van 12 tekens van de Denoti-pagina in je browser en plak de code hier binnen 2 minuten.';

  @override
  String get authCodeInvalid =>
      'Deze code is ongeldig of verlopen. Log opnieuw in.';

  @override
  String get authLink => 'Inlogmethode toevoegen';

  @override
  String get authConfirmLink =>
      'Deze inlogmethode aan het huidige profiel toevoegen? Gebruik alleen je eigen account.';

  @override
  String get authConflict =>
      'Deze inlogmethode is al aan een ander profiel gekoppeld of is al toegevoegd.';

  @override
  String get authError => 'Inloggen is niet gelukt. Probeer het opnieuw.';

  @override
  String get authSignOut => 'Uitloggen';

  @override
  String get authSessionEnded => 'Je sessie is beëindigd. Log opnieuw in.';

  @override
  String get authSignOutError =>
      'De sessie op de server kon niet worden beëindigd. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get trustTitle => 'Vertrouwde apparaten';

  @override
  String get trustStart => 'Opnieuw verbinden';

  @override
  String get trustHere => 'Dit apparaat';

  @override
  String get trustReady => 'Vertrouwd';

  @override
  String get trustRefresh => 'Lijst vernieuwen';

  @override
  String get trustRevoke => 'Toegang intrekken';

  @override
  String get trustRevokeHint =>
      'Het apparaat wordt uitgelogd. Lokale notities blijven erop staan. Log opnieuw in op dat apparaat om weer verbinding te maken.';

  @override
  String get trustReset => 'Apparaatsleutel wijzigen';

  @override
  String get trustResetHint =>
      'De huidige sleutel wordt verwijderd en de sessie wordt beëindigd. Log opnieuw in om een nieuwe sleutel te maken.';

  @override
  String get trustDelete => 'Profiel verwijderen';

  @override
  String get trustDeleteHint =>
      'Je profiel, inlogmethoden en sessies op alle apparaten worden definitief verwijderd. Je lokale berichten blijven behouden.';

  @override
  String get trustError =>
      'De toegang kon niet worden bevestigd. Vernieuw de lijst en probeer het opnieuw.';

  @override
  String get trustUnlock => 'Sta toegang tot de sleutelhanger toe';

  @override
  String get trustUnlockHint =>
      'Laat Denoti je bewaarde sessie uit de macOS-sleutelhanger lezen om je aanmelding te herstellen. Vul je wachtwoord alleen in het systeemvenster in.';

  @override
  String get syncAwaitingPair =>
      'Log op een ander apparaat in met hetzelfde account. De synchronisatie start automatisch.';

  @override
  String get syncUpdateDevice =>
      'Werk Denoti bij en open de app op het andere apparaat.';

  @override
  String get trustVaultError =>
      'Beveiligde opslag is niet beschikbaar. Ontgrendel je apparaat en probeer het opnieuw.';

  @override
  String get trustSignOutHint =>
      'Als je uitlogt, wordt de sleutel van dit apparaat verwijderd. Je lokale berichten blijven behouden.';

  @override
  String get syncConflicts => 'Conflicterende wijzigingen';

  @override
  String get syncConflictHint =>
      'Kies welke versie je wilt bewaren. De andere velden blijven ongewijzigd.';

  @override
  String get syncNoConflicts => 'Alle conflicten zijn opgelost.';

  @override
  String get syncQueue => 'Wachten op aflevering';

  @override
  String get syncToSend => 'Wacht op verzending';

  @override
  String get syncOnServer => 'Op de server';

  @override
  String get syncNeedsChoice => 'Keuze nodig';

  @override
  String get syncCompare => 'Versies vergelijken';

  @override
  String get syncDecideLater => 'Later beslissen';

  @override
  String get syncOtherDevice => 'Ander apparaat';

  @override
  String get syncMergeManually => 'Handmatig samenvoegen';

  @override
  String get syncKeepBoth => 'Beide bewaren';

  @override
  String get syncPreview => 'Voorbeeld';

  @override
  String get syncOriginal => 'Origineel';

  @override
  String get syncCopy => 'Kopie';

  @override
  String get syncLinks => 'Koppelingen';

  @override
  String get syncNoLinks => 'Geen koppelingen';

  @override
  String get syncChoose => 'Deze versie behouden';

  @override
  String get syncRemoved => 'Bericht verwijderen';

  @override
  String get syncKeep => 'Bericht behouden';

  @override
  String get syncCleared => 'Veld wissen';

  @override
  String get syncLocalVersion => 'Op dit apparaat';

  @override
  String get syncStale =>
      'Het bericht is gewijzigd. Bekijk de versies opnieuw.';

  @override
  String get syncAreaName => 'Naam van het gebied';

  @override
  String get syncAreaIcon => 'Pictogram van het gebied';

  @override
  String get syncAreaQuestion => 'Vraag over het gebied';

  @override
  String get syncCounterValue => 'Dagstand van de teller';

  @override
  String get syncRelationshipLink => 'Taakkoppeling met ‘Relaties’';

  @override
  String get syncEntry => 'Bericht';

  @override
  String get syncQueueHint =>
      'Wijzigingen blijven in de wachtrij op dit apparaat tot elk ontvangend apparaat de opslag bevestigt. Bij uitgestelde levering bewaart de server versleutelde wijzigingen maximaal 30 dagen.';

  @override
  String get syncStart => 'Synchronisatie inschakelen';

  @override
  String get syncScope =>
      'Geverifieerde apparaten synchroniseren de opgeslagen geschiedenis, nieuwe gegevens, wijzigingen en verwijderingen alleen voor categorieën die op beide apparaten aanstaan. Dit kan ook de instellingen en dagstanden van de teller en de koppelingen van taken met ‘Relaties’ omvatten.';

  @override
  String get syncCategories => 'Synchronisatiecategorieën';

  @override
  String get syncCategoriesHint =>
      'Je keuze geldt voor dit apparaat. Opgeslagen geschiedenis, nieuwe gegevens, wijzigingen en verwijderingen worden alleen gesynchroniseerd voor categorieën die op beide apparaten aanstaan. Als je een categorie uitzet, gaan de categorieën die ervan afhangen ook uit. Lokale gegevens blijven bewaard. Bijlagen zet je apart aan.';

  @override
  String syncRequires(String categories) {
    return 'Schakel eerst $categories in';
  }

  @override
  String get syncCatDay => 'Stemming en tekst van de dag';

  @override
  String get syncCatAreas => 'Gebieden, velden en volgorde';

  @override
  String get syncCatEntries => 'Gegevens en scores per gebied';

  @override
  String get syncCatPlans => 'Taken, herhalingen en subtaken';

  @override
  String get syncCatNotes => 'Notities en koppelingen';

  @override
  String get syncCatTimers => 'Timers';

  @override
  String get syncCatGoals => 'Doelen en beloningen';

  @override
  String get syncCatReminders => 'Herinneringen en meldingen';

  @override
  String get syncCatAlarms => 'Wekkers';

  @override
  String get syncCatCounter => 'Teller en dagstanden';

  @override
  String get syncCatRelationships => 'Koppelingen van taken met ‘Relaties’';

  @override
  String get syncCatRules => 'Regels voor tijdslimieten per app';

  @override
  String get syncCatPreferences => 'Taal, thema en statistiekkaarten';

  @override
  String get syncAttachments => 'Spraaknotities en tekeningen';

  @override
  String get syncAttachmentsHint =>
      'Schakel dit op beide compatibele apparaten apart in.';

  @override
  String get syncAttachmentsConsent =>
      'Geverifieerde apparaten synchroniseren spraaknotities en tekeningen van alle opgeslagen dagen, ook eerdere dagen, inclusief wijzigingen en verwijderingen. Concepten en bestanden groter dan 5 MiB blijven hier. Bij uitschakelen blijven opgeslagen kopieën behouden.';

  @override
  String get syncAttachmentsLarge => 'Lokale bestanden groter dan 5 MiB';

  @override
  String get syncAttachmentKeep => 'Bijlage behouden';

  @override
  String get syncExcluded =>
      'Notities en andere registraties bij ‘Relaties’, cyclusgegevens, concepten, gezondheidsgegevens en beveiligingsinstellingen blijven op dit apparaat. Voor spraaknotities en tekeningen is aparte toestemming nodig.';

  @override
  String get syncWaiting => 'Wachten op synchronisatie';

  @override
  String get syncSending => 'Wijzigingen versturen…';

  @override
  String get syncOnline => 'Verbonden';

  @override
  String get syncRetrying => 'Automatisch opnieuw proberen';

  @override
  String get syncLastExchange => 'Laatste geslaagde synchronisatie';

  @override
  String get syncNever => 'Nog niet gesynchroniseerd';

  @override
  String get syncQueued => 'Waarvan op de server';

  @override
  String get syncExpires => 'Eerstvolgende vervaldatum';

  @override
  String get syncNoPackets => 'Wachtrij leeg';

  @override
  String get syncRecovering => 'Opnieuw controleren';

  @override
  String get syncFailed => 'Synchronisatie mislukt';

  @override
  String get syncConnectionError =>
      'Controleer je internetverbinding en of de server bereikbaar is.';

  @override
  String get syncLocalError =>
      'De wijzigingen konden niet op dit apparaat worden voorbereid.';

  @override
  String get syncNow => 'Nu synchroniseren';

  @override
  String get syncServerMissing =>
      'Voor deze versie is geen synchronisatieserver ingesteld.';

  @override
  String get syncNeedsPeer => 'Wachten op een ander apparaat';

  @override
  String get syncWaitingDelivery => 'Wachten op ontvangstbevestiging';

  @override
  String get syncReconcileHint =>
      'De bewaartermijn is verstreken. Denoti verstuurt de laatste wijzigingen opnieuw.';

  @override
  String get supportTitle => 'Ondersteuning';

  @override
  String get supportWrite => 'Neem contact op';

  @override
  String get supportIntro =>
      'Het Denoti-team ontvangt je bericht in een privéchat op Telegram.';

  @override
  String get supportTopic => 'Onderwerp';

  @override
  String get supportBug => 'Fout';

  @override
  String get supportIdea => 'Idee';

  @override
  String get supportQuestion => 'Vraag';

  @override
  String get supportMessage => 'Bericht';

  @override
  String get supportHint => 'Wat is er gebeurd of wat kunnen we verbeteren?';

  @override
  String get supportContact => 'Contactgegevens';

  @override
  String get supportContactHint => 'E-mailadres of @username';

  @override
  String get supportNoContact =>
      'Zonder contactgegevens kunnen we je niet antwoorden.';

  @override
  String get supportInvalidContact =>
      'Vul een geldig e-mailadres in of een Telegram-naam in de vorm @username.';

  @override
  String get supportDevice => 'Platform en appversie meesturen';

  @override
  String get supportPrivacyTitle => 'Wat we versturen';

  @override
  String get supportScreenshotAdd => 'Schermafbeelding toevoegen';

  @override
  String get supportScreenshot => 'Schermafbeelding';

  @override
  String get supportScreenshotPreview => 'Schermafbeelding bekijken';

  @override
  String get supportScreenshotRemove => 'Schermafbeelding verwijderen';

  @override
  String get supportScreenshotError =>
      'Deze afbeelding kan niet worden geopend. Kies een andere.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Met een schermafbeelding kun je tot $limit tekens sturen. Kort de tekst in of verwijder de schermafbeelding.';
  }

  @override
  String get supportPrivacy =>
      'Alleen de gekozen schermafbeelding wordt bijgevoegd. Verberg wachtwoorden en toegangscodes. Dagboeknotities en foutlogboeken worden niet automatisch toegevoegd.';

  @override
  String get supportSend => 'Versturen';

  @override
  String get supportSending => 'Versturen…';

  @override
  String get supportSent => 'Bericht afgeleverd';

  @override
  String get supportThanks => 'Bedankt dat je ons helpt Denoti te verbeteren!';

  @override
  String get supportNew => 'Nieuw bericht';

  @override
  String get supportOffline => 'Geen verbinding';

  @override
  String get supportDraftSaved => 'Concept opgeslagen op dit apparaat.';

  @override
  String get supportDraftError =>
      'Het concept kon niet op dit apparaat worden opgeslagen.';

  @override
  String get supportUnknown => 'Wachten op bevestiging';

  @override
  String get supportUnknownDetail =>
      'We weten nog niet of je bericht is aangekomen. Controleer de status om te voorkomen dat je het twee keer verstuurt.';

  @override
  String get supportCheck => 'Status controleren';

  @override
  String get supportLimited =>
      'Te veel verzoeken. Probeer het over een minuut opnieuw.';

  @override
  String get supportDailyLimit =>
      'Via dit netwerk kun je maximaal 5 verzoeken per 24 uur versturen. Probeer het later opnieuw.';

  @override
  String get supportUnavailable =>
      'Versturen mislukt. Probeer het later opnieuw.';

  @override
  String get supportInvalid => 'Controleer je bericht en contactgegevens.';

  @override
  String get supportRetry => 'Opnieuw versturen';

  @override
  String get supportNumber => 'Meldingsnummer';

  @override
  String get supportReply =>
      'We gebruiken je contactgegevens om te antwoorden.';

  @override
  String get supportTeam => 'Denoti-team';

  @override
  String get supportExplain =>
      'Beschrijf je probleem of deel een idee. Je hebt geen abonnement nodig.';

  @override
  String get supportRequired => 'Verplicht';

  @override
  String get supportSyncTitle => 'Als je geen wijzigingen ziet';

  @override
  String get supportSyncOnline =>
      'Verbind beide apparaten met internet en open Denoti op beide.';

  @override
  String get supportSyncAccount =>
      'Controleer of je op beide apparaten hetzelfde Denoti-profiel gebruikt.';

  @override
  String get supportSyncTrust =>
      'Controleer of beide apparaten vertrouwd zijn en of synchronisatie aanstaat voor de gewenste gegevens.';

  @override
  String get supportMine => 'Mijn verzoek';

  @override
  String get supportNotProvided => 'Niet opgegeven';

  @override
  String get supportCheckInfo =>
      'De status controleren maakt geen nieuw verzoek aan.';

  @override
  String get supportChecking => 'Controleren…';

  @override
  String get analyticsTitle => 'Technische analyse';

  @override
  String get analyticsLocal =>
      'Denoti berekent de statistieken van je dagboek op dit apparaat.';

  @override
  String get analyticsReport =>
      'Met jouw toestemming ontvangt de synchronisatieserver van Denoti alleen de appversie, het platform en de resultaatcategorie van de synchronisatie. Rapporten bevatten geen dagboekgegevens of identificatiecodes.';

  @override
  String get analyticsRetention =>
      'De server houdt alleen totaaltellingen bij in het geheugen en zet ze dagelijks om 00:00 UTC op nul.';

  @override
  String get analyticsToggle => 'Technische rapporten sturen';

  @override
  String get analyticsChoice =>
      'Je kunt de rapporten hier altijd uitzetten. De synchronisatie blijft werken.';

  @override
  String get analyticsUnavailable =>
      'Er is geen synchronisatieserver ingesteld voor deze versie. Er worden geen rapporten verstuurd.';

  @override
  String get planColor => 'Taakkleur';

  @override
  String get colorAuto => 'Automatisch';

  @override
  String get colorAccent => 'Accentkleur';

  @override
  String get colorLavender => 'Lavendel';

  @override
  String get colorBlue => 'Blauw';

  @override
  String get colorMint => 'Mint';

  @override
  String get colorGold => 'Goud';

  @override
  String get colorPink => 'Roze';

  @override
  String get backupTitle => 'Versleutelde back-up';

  @override
  String get backupAutomatic => 'Automatische back-ups';

  @override
  String get backupAutomaticHint =>
      'Denoti bewaart op dit apparaat 5 minuten na de laatste wijziging een aparte back-up.';

  @override
  String get backupAutomaticUnlock =>
      'Maak of controleer een handmatige back-up zodat Denoti de sleutel in de sleutelhanger van dit apparaat kan bewaren.';

  @override
  String get backupAutomaticActive =>
      'Back-ups worden automatisch hervat als je de app ontgrendelt of opnieuw start.';

  @override
  String get backupAutomaticKeyError =>
      'Geen toegang tot de back-upsleutel in de sleutelhanger. Controleer de handmatige back-up opnieuw.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Automatische reservekopieën zijn uitgeschakeld. Ontgrendel de sleutelhanger om de bewaarde sleutel te verwijderen.';

  @override
  String get backupAutomaticKeyPending => 'Sleutelhanger controleren…';

  @override
  String get backupAutomaticFailed =>
      'De automatische back-up kon niet worden bijgewerkt.';

  @override
  String get backupAutomaticExport => 'Automatische back-up opslaan…';

  @override
  String get backupAutomaticLatest => 'Laatste back-up op dit apparaat';

  @override
  String get backupFolderLatest => 'Laatst opgeslagen in de map';

  @override
  String get backupTimeUnknown => 'Nog geen gegevens';

  @override
  String get backupFolder => 'Extra map voor reservekopieën';

  @override
  String get backupFolderHint =>
      'Denoti bewaart de laatste 7 versleutelde reservekopieën van dit apparaat in de gekozen map op het apparaat of in iCloud Drive.';

  @override
  String get backupFolderChoose => 'Kies map…';

  @override
  String get backupFolderChange => 'Wijzig map…';

  @override
  String get backupFolderRemove => 'Deze map niet meer gebruiken';

  @override
  String get backupFolderError =>
      'Geen toegang tot deze map. Controleer de rechten of kies een andere map.';

  @override
  String get backupFolderWriteError =>
      'De lokale kopie is veilig. De extra kopie kon niet worden bewaard.';

  @override
  String get backupFolderLocal => 'Alleen op dit apparaat';

  @override
  String get backupAutomaticReadError =>
      'Deze voorkeur kon niet worden geladen.';

  @override
  String get backupAutomaticError =>
      'Je voorkeur kon niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String get backupIntro =>
      'De back-up bevat je dagboekberichten, spraaknotities en tekeningen. Je kunt de back-up maken en controleren zonder in te loggen.';

  @override
  String get backupPasswordHint =>
      'Gebruik een apart wachtwoord van minstens 12 tekens. Bewaar het op een veilige plek. Denoti kan het niet herstellen.';

  @override
  String get backupCreate => 'Aanmaken en controleren';

  @override
  String get backupReplace => 'Back-up vervangen';

  @override
  String get backupReplacePrompt =>
      'Wil je de vorige back-up vervangen zodra de nieuwe de controle heeft doorstaan?';

  @override
  String get backupVerify => 'Herstel testen';

  @override
  String get backupSuccess =>
      'Hersteltest geslaagd. De berichten in je dagboek zijn ongewijzigd.';

  @override
  String get backupCreateError =>
      'Het is niet gelukt om de back-up te maken en te controleren. Controleer de vrije opslagruimte en probeer het opnieuw.';

  @override
  String get backupVerifyError =>
      'Controleer je wachtwoord. De back-up is mogelijk beschadigd of niet beschikbaar.';

  @override
  String get backupReadError =>
      'Er kon niet worden gecontroleerd of er een back-up is.';

  @override
  String get backupTooLarge =>
      'Je dagboek is te groot voor een back-up op dit apparaat.';

  @override
  String get backupExport => 'Bestand opslaan…';

  @override
  String get backupExportHint =>
      'Het bestand bevat je gegevens zoals ze waren toen je de back-up maakte. Je hebt het wachtwoord van die back-up nodig om het bestand te openen.';

  @override
  String get backupExportSuccess => 'Versleuteld bestand opgeslagen.';

  @override
  String get backupExportError =>
      'Het bestand kon niet worden opgeslagen. Controleer de beschikbare opslagruimte of kies een andere map.';

  @override
  String get backupExportStale =>
      'De lokale back-up is gewijzigd of niet beschikbaar. Vernieuw de gegevens en probeer het opnieuw.';

  @override
  String get backupImport => 'Herstellen uit bestand…';

  @override
  String get backupImportHint =>
      'Voer het wachtwoord van de gekozen back-up in om deze te controleren zonder je dagboek te wijzigen.';

  @override
  String get backupImportCheck => 'Bestand controleren';

  @override
  String get backupImportPreview => 'Voorbeeld';

  @override
  String get backupImportDate => 'Wijzigingsdatum van bestand';

  @override
  String get backupImportAttachments => 'Bijlagen';

  @override
  String get backupImportWarning =>
      'Bij herstel wordt je huidige dagboek vervangen door de gegevens uit de back-up. Alle wijzigingen die ontbreken in de back-up gaan verloren.';

  @override
  String get backupImportReadError =>
      'Het bestand kan niet worden geopend. Kies een .denoti-back-up waartoe je toegang hebt.';

  @override
  String get backupImportIncompatible =>
      'Deze versie van Denoti ondersteunt de bestandsindeling of gegevensstructuur van deze back-up niet.';

  @override
  String get backupImportTooLarge =>
      'Het bestand is groter dan de toegestane maximumgrootte voor een back-up.';

  @override
  String get backupRestore => 'Dagboek herstellen…';

  @override
  String get backupRestoreConfirm => 'Dagboek vervangen';

  @override
  String get backupRestoreHint =>
      'Voer het wachtwoord van deze back-up opnieuw in om de vervanging te bevestigen. Synchronisatie wordt op dit apparaat uitgeschakeld. Als er iets misgaat, blijven je huidige gegevens behouden.';

  @override
  String get backupRestoreProgress => 'Dagboek wordt hersteld…';

  @override
  String get backupRestoreSuccess =>
      'Dagboek hersteld. Synchronisatie staat uit op dit apparaat.';

  @override
  String get backupRestoreError =>
      'Het dagboek kon niet worden hersteld. Je huidige gegevens zijn behouden.';

  @override
  String get backupRestorePasswordError =>
      'Het wachtwoord van de back-up is onjuist. Probeer het opnieuw.';

  @override
  String get backupRestoreWarning =>
      'Niet-verzonden wijzigingen worden uit de wachtrij verwijderd. De herstelde dagboekberichten blijven op dit apparaat totdat je synchronisatie weer inschakelt.';

  @override
  String get backupRestoreAlarms => 'Herstelde wekkers worden gepauzeerd.';

  @override
  String get start => 'Beginnen';

  @override
  String get storage => 'Gegevensopslag';

  @override
  String get close => 'Sluiten';

  @override
  String get macFree => 'Op je Mac · Gratis';

  @override
  String get phoneFree => 'Op je telefoon · Gratis';

  @override
  String get offline =>
      'Je kunt offline schrijven. Je dagboek wordt op dit apparaat bewaard.';

  @override
  String get comingPrice => 'Binnenkort · 5 USD per maand';

  @override
  String get planDetails =>
      'Je hebt straks alleen een abonnement nodig om je dagboek tussen apparaten te synchroniseren.';

  @override
  String get goJournal => 'Dagboek openen';

  @override
  String get day => 'Dag';

  @override
  String get calendar => 'Kalender';

  @override
  String get plans => 'Plannen';

  @override
  String get tasks => 'Taken';

  @override
  String get reminders => 'Herinneringen';

  @override
  String get alarms => 'Wekkers';

  @override
  String get alarm => 'Wekker';

  @override
  String get alarmAdd => 'Wekker toevoegen';

  @override
  String get alarmNew => 'Nieuwe wekker';

  @override
  String get alarmEdit => 'Wekker bewerken';

  @override
  String get alarmDelete => 'Wekker verwijderen';

  @override
  String get alarmRemoveHint =>
      'Deze wekker wordt verwijderd, ook als je hem hebt gesluimerd.';

  @override
  String get alarmName => 'Naam van wekker';

  @override
  String get alarmWake => 'Opstaan';

  @override
  String get alarmNext => 'Volgende wekker';

  @override
  String get alarmEmpty => 'Nog geen wekkers';

  @override
  String get alarmNoNext => 'Geen wekkers gepland';

  @override
  String get alarmSnooze => '10 min sluimeren';

  @override
  String get alarmStop => 'Stop';

  @override
  String get alarmSnoozed => 'Sluimert';

  @override
  String get alarmRinging => 'Het is tijd';

  @override
  String get alarmTest => 'Geluid testen';

  @override
  String get alarmPermission => 'Wekkers toestaan';

  @override
  String get alarmDenied =>
      'Wekkers staan uit in de systeeminstellingen. Je planning is opgeslagen.';

  @override
  String get alarmFallback =>
      'Op dit apparaat zijn alleen gewone herinneringen beschikbaar. Het geluid hangt af van je instellingen voor meldingen en Focus.';

  @override
  String get alarmLimit =>
      'Niet alle wekkers konden worden ingepland. Schakel ongebruikte wekkers uit of verkort de planning.';

  @override
  String get alarmPast =>
      'Kies een tijd in de toekomst of pas de herhaling aan.';

  @override
  String get alarmDevice => 'Apparaat voor de wekker';

  @override
  String get alarmDeviceHint =>
      'Open Denoti op het gekozen apparaat om het schema te ontvangen en wekkers toe te staan.';

  @override
  String get alarmSignal => 'Wektijd';

  @override
  String get alarmEnabled => 'Aan';

  @override
  String get alarmDisabled => 'Uit';

  @override
  String get alarmUnavailable =>
      'De wekker kon niet worden ingesteld. Controleer de toegangsrechten en probeer het opnieuw.';

  @override
  String get alarmHorizon =>
      'Bij complexe schema’s plant Denoti de eerstvolgende wektijden vooruit. Open de app regelmatig om nieuwe wektijden in te plannen.';

  @override
  String get alarmUsage =>
      'Denoti gebruikt wekkers om je op de gekozen tijd te waarschuwen, ook als je scherm is vergrendeld.';

  @override
  String get alarmPreview => 'Voorbeeld';

  @override
  String get alarmCancelSnooze => 'Sluimeren annuleren';

  @override
  String get alarmCheck => 'Voorbeeld van de wekker';

  @override
  String get alarmMacNotice =>
      'De Mac gebruikt meldingen. Het geluid hangt af van je instellingen voor meldingen en Focus. In de sluimerstand hoor je het signaal mogelijk niet.';

  @override
  String get alarmHaptics => 'Trillen';

  @override
  String get alarmHapticsSystem => 'Geregeld door iOS';

  @override
  String get alarmTrial => 'Testsignaal';

  @override
  String get alarmTrialAction => 'Testsignaal inplannen';

  @override
  String get alarmTrialHint =>
      'Sla op om één echt signaal in te plannen. Het kan ook klinken in de stille modus.';

  @override
  String get alarmTrialFallback => 'Sla op om één testmelding in te plannen.';

  @override
  String get alarmSoundFallback =>
      'Geluid niet beschikbaar. In plaats daarvan hoor je het systeemgeluid.';

  @override
  String get newReminder => 'Nieuwe herinnering';

  @override
  String get editReminder => 'Wijzig herinnering';

  @override
  String get addReminder => 'Voeg herinnering toe';

  @override
  String get createReminder => 'Maak herinnering aan';

  @override
  String get deleteReminder => 'Verwijder herinnering';

  @override
  String get deleteReminderHint =>
      'Deze herinnering en alle bijbehorende toekomstige meldingen worden verwijderd.';

  @override
  String get reminderText => 'Tekst van de herinnering';

  @override
  String get reminderPlaceholder => 'Bijvoorbeeld de planten water geven';

  @override
  String get reminderTimes => 'Tijdstippen van meldingen';

  @override
  String get reminderTimeHint =>
      'Tot drie keer per dag. Elke melding telt apart mee.';

  @override
  String get addTime => 'Voeg tijdstip toe';

  @override
  String get removeTime => 'Verwijder tijdstip';

  @override
  String get duplicateTime => 'Dit tijdstip is al gekozen';

  @override
  String get noReminderTimes =>
      'Alle tijdstippen zijn verstreken. Wijzig de tijd of de datum.';

  @override
  String get activeReminders => 'Actief';

  @override
  String get taskReminders => 'Taakherinneringen';

  @override
  String get noReminders => 'Nog geen herinneringen';

  @override
  String get noRemindersHint =>
      'Kies op welke dagen en tijdstippen je meldingen wilt ontvangen.';

  @override
  String get pauseReminder => 'Pauzeer';

  @override
  String get resumeReminder => 'Hervat';

  @override
  String get paused => 'Gepauzeerd';

  @override
  String get active => 'Actief';

  @override
  String get ended => 'Beëindigd';

  @override
  String get nextAlert => 'Volgende melding';

  @override
  String get alertSound => 'Geluid';

  @override
  String get alertSounds => 'Meldingsgeluiden';

  @override
  String get alerts => 'Meldingen';

  @override
  String get alertOff => 'Geen melding';

  @override
  String get alertAtStart => 'Bij aanvang';

  @override
  String get alertBefore => 'Voor aanvang';

  @override
  String get alertDenied =>
      'Meldingen zijn uitgeschakeld. Sta ze toe in de systeeminstellingen.';

  @override
  String get alertFailed =>
      'De meldingen konden niet worden bijgewerkt. Probeer het opnieuw.';

  @override
  String get enableAlerts => 'Schakel meldingen in';

  @override
  String get alertEnabled => 'Meldingen toegestaan';

  @override
  String get alertHorizon =>
      'Denoti plant tot 60 komende meldingen. Open de app om de planning bij te werken.';

  @override
  String get soundSystem => 'Systeemgeluid';

  @override
  String get soundSilent => 'Stil';

  @override
  String get soundInherit => 'Standaard';

  @override
  String get soundDew => 'Druppel';

  @override
  String get soundOrbit => 'Zachte tonen';

  @override
  String get soundChime => 'Belletje';

  @override
  String get soundTide => 'Vloed';

  @override
  String get soundAdd => 'Importeer geluid';

  @override
  String get soundBuiltIn => 'Ingebouwde geluiden';

  @override
  String get soundCustom => 'Mijn geluiden';

  @override
  String get soundPreview => 'Beluister';

  @override
  String get soundRemove => 'Verwijder geluid';

  @override
  String get soundRemoveHint =>
      'Het standaardgeluid wordt weer gebruikt in plaats van dit geluid.';

  @override
  String get soundInvalid =>
      'Kan dit geluid niet openen. Kies een ander audiobestand.';

  @override
  String get soundLimit =>
      'Kies een audiobestand dat korter is dan 30 seconden.';

  @override
  String get soundGroups => 'Soorten meldingen';

  @override
  String get soundAreaHint =>
      'Het geluid van het gebied gaat voor dat van de groep. Je kunt ook voor een aparte herinnering een geluid kiezen.';

  @override
  String get soundImportHint =>
      'Het geluid moet korter zijn dan 30 seconden. Het bestand wordt op dit apparaat bewaard.';

  @override
  String get reminderLabel => 'Herinnering';

  @override
  String get planAdd => 'Voeg taak toe';

  @override
  String get planNew => 'Nieuwe taak';

  @override
  String get planCreate => 'Maak taak aan';

  @override
  String get planNameHint => 'Bijvoorbeeld een wandeling langs de rivier';

  @override
  String get planEdit => 'Wijzig taak';

  @override
  String get planRemove => 'Verwijder taak';

  @override
  String get planRemoveConfirm => 'Taak verwijderen?';

  @override
  String get planOnlyThis => 'Alleen deze taak';

  @override
  String get planFollowing => 'Deze en volgende taken';

  @override
  String get planOnce => 'Eenmalig';

  @override
  String get planDaily => 'Dagelijks';

  @override
  String get planWeekly => 'Kies dagen';

  @override
  String get planWeekdays => 'Op werkdagen';

  @override
  String get planRepeat => 'Herhaling';

  @override
  String get planChooseDays => 'Kies minstens één dag van de week';

  @override
  String get planNoArea => 'Geen gebied';

  @override
  String get planDate => 'Datum';

  @override
  String get planTime => 'Tijd';

  @override
  String get planPending => 'Gepland';

  @override
  String get planCompleted => 'Voltooid';

  @override
  String get planEmpty => 'Geen taken voor deze dag';

  @override
  String get planNext => 'Volgende keer';

  @override
  String get planPrevWeek => 'Vorige week';

  @override
  String get planNextWeek => 'Volgende week';

  @override
  String get planError =>
      'Je wijzigingen zijn niet opgeslagen. Probeer het opnieuw.';

  @override
  String get planUndo => 'Markeer als openstaand';

  @override
  String get planCheck => 'Markeer als voltooid';

  @override
  String get planAllDone => 'Alle taken zijn voltooid';

  @override
  String get planOnceHint => 'Na voltooiing wordt deze taak niet herhaald.';

  @override
  String get planDailyHint => 'Deze taak verschijnt elke dag.';

  @override
  String get planScope => 'Wat wil je wijzigen?';

  @override
  String get planSeriesHint => 'Eerdere dagen blijven ongewijzigd.';

  @override
  String get repeatNone => 'Niet herhalen';

  @override
  String get repeatWeekends => 'In het weekend';

  @override
  String get repeatWeekly => 'Wekelijks';

  @override
  String get repeatMonthly => 'Maandelijks';

  @override
  String get repeatYearly => 'Jaarlijks';

  @override
  String get repeatCustom => 'Eigen schema';

  @override
  String get repeatCustomHint => 'Interval, dagen van de week of maand';

  @override
  String get repeatApply => 'Toepassen';

  @override
  String get repeatEnd => 'Einde';

  @override
  String get repeatNever => 'Nooit';

  @override
  String get repeatUnlimited => 'Geen einddatum';

  @override
  String get repeatUntil => 'Op een datum';

  @override
  String get repeatCount => 'Na een aantal herhalingen';

  @override
  String get repeatCountHint => 'Elke herhaling telt apart mee.';

  @override
  String get repeatInclusive => 'Inclusief deze datum';

  @override
  String get repeatEndTitle => 'Wanneer stopt de herhaling?';

  @override
  String get repeatDays => 'Dagen';

  @override
  String get repeatWeeks => 'Weken';

  @override
  String get repeatMonths => 'Maanden';

  @override
  String get repeatYears => 'Jaren';

  @override
  String get repeatDayUnit => 'd';

  @override
  String get repeatWeekUnit => 'wk';

  @override
  String get repeatMonthUnit => 'mnd';

  @override
  String get repeatYearUnit => 'jr';

  @override
  String get repeatEvery => 'Herhaal elke';

  @override
  String get repeatOnDays => 'Dagen van de week';

  @override
  String get repeatByDate => 'Op datum';

  @override
  String get repeatByWeekday => 'Op weekdag';

  @override
  String get repeatOrdinal => 'Week van de maand';

  @override
  String get repeatFirst => 'Eerste';

  @override
  String get repeatSecond => 'Tweede';

  @override
  String get repeatThird => 'Derde';

  @override
  String get repeatFourth => 'Vierde';

  @override
  String get repeatLast => 'Laatste';

  @override
  String get repeatDayOfMonth => 'Dag van de maand';

  @override
  String get repeatSchedule => 'Schema';

  @override
  String get repeatNoDates =>
      'Geen enkele datum past bij dit schema. Pas de herhaling of einddatum aan.';

  @override
  String get repeatMonday => 'De week begint op maandag.';

  @override
  String get repeatUpcoming => 'Komende datums';

  @override
  String get repeatShortMonth =>
      'Als de gekozen dag niet in een maand voorkomt, valt de taak op de laatste dag van die maand. De oorspronkelijke dag blijft gelden voor volgende herhalingen.';

  @override
  String repeatEveryDays(String value) {
    return 'Elke $value dagen';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Elke $value weken';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Elke $value maanden';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Elke $value jaar';
  }

  @override
  String repeatOnDate(String value) {
    return 'Dag $value';
  }

  @override
  String repeatUpTo(String value) {
    return 'Tot en met $value';
  }

  @override
  String repeatAfter(String value) {
    return 'Na $value keer';
  }

  @override
  String get stats => 'Statistieken';

  @override
  String get apps => 'Apps';

  @override
  String get usageDevices => 'Per apparaat';

  @override
  String get usagePhone => 'Telefoon';

  @override
  String get usageComputer => 'Computer';

  @override
  String get usageSum => 'Totale tijd op alle apparaten';

  @override
  String get usageSumHint =>
      'Als je meerdere apparaten tegelijk gebruikt, telt de tijd per apparaat mee. Limieten gelden voor elk apparaat afzonderlijk.';

  @override
  String get usageShare => 'Dagtotalen delen';

  @override
  String get usageShareHint =>
      'Je deelt alleen het dagtotaal en het soort apparaat, zonder appnamen. Als je delen uitzet, verdwijnen de totalen bij de volgende synchronisatie.';

  @override
  String get usageManual => 'Dagtotaal invoeren';

  @override
  String get usageManualSource => 'Handmatig ingevoerd';

  @override
  String get usageAppleHint =>
      'Apple toont de schermtijd alleen in het systeemrapport. Voer het dagtotaal handmatig in om de tijd van je iPhone op je computer te zien.';

  @override
  String get usageWaiting =>
      'Zet het delen van dagtotalen aan op beide apparaten.';

  @override
  String get usageNoSource =>
      'Dit apparaat heeft voor deze periode geen gegevens gedeeld.';

  @override
  String get usageUpdated => 'Bijgewerkt';

  @override
  String get usageInvalid => 'Voer een duur in van 0 tot 24 uur.';

  @override
  String get usageNotConnected =>
      'Zet Denoti-synchronisatie aan op beide apparaten om dagtotalen te delen.';

  @override
  String get usageUpgrade =>
      'De server en beide apparaten moeten het delen van dagtotalen ondersteunen.';

  @override
  String get usagePartial => 'Alleen dagen met gegevens tellen mee.';

  @override
  String get usageClear => 'Dagtotaal verwijderen';

  @override
  String get usageDeviceLocal => 'Dit apparaat';

  @override
  String get usageAutomatic => 'Automatisch';

  @override
  String get usageOff => 'Tijdregistratie staat uit';

  @override
  String get appTimeTitle => 'Tijd in apps';

  @override
  String get appTimeEmpty => 'Nog geen gegevens voor deze periode';

  @override
  String get appTimeUnavailable =>
      'Automatische tijdregistratie is in deze versie niet beschikbaar.';

  @override
  String get appTimePermission => 'Tijdregistratie toestaan?';

  @override
  String get appTimeConsent =>
      'Geef Denoti toegang tot Schermtijd. Je kunt de toestemming intrekken in de systeeminstellingen.';

  @override
  String get appTimeAndroidConsent =>
      'Geef Denoti in de Android-instellingen toegang tot de gebruiksstatistieken. Gegevens per app blijven op dit apparaat. Het dagtotaal wordt alleen met jouw toestemming gedeeld.';

  @override
  String get appTimeAndroidSettings => 'Instellingen openen';

  @override
  String get appTimeAndroidAlerts =>
      'De app blijft beschikbaar. Android kan meldingen met vertraging afleveren.';

  @override
  String get appTimeAndroidTask =>
      'Het rapport bevat alle tijd die je in de app doorbrengt. De timer van de taak loopt onafhankelijk daarvan.';

  @override
  String get appTimeAllow => 'Toegang toestaan';

  @override
  String get appTimeDenied =>
      'Toegang tot Schermtijd staat uit. Controleer de systeeminstellingen.';

  @override
  String get appTimeCheck => 'Toegang controleren';

  @override
  String get appTimeAppleGuide =>
      'Open Schermtijd in Instellingen en schakel app- en websiteactiviteit in. Het systeem houdt de tijd ook bij als Denoti gesloten is.';

  @override
  String get appTimePrivacy => 'Denoti leest de inhoud van je scherm niet.';

  @override
  String get appTimeTracking => 'Tijdregistratie';

  @override
  String get appTimeTrackingHint =>
      'Als je tijdregistratie inschakelt, houdt Denoti bij hoelang je de actieve app gebruikt zolang Denoti draait. Gegevens per app blijven op dit apparaat. Het dagtotaal wordt alleen met jouw toestemming gedeeld.';

  @override
  String get appTimeDesktopHint =>
      'Zolang Denoti draait, houdt het bij hoelang je de actieve app gebruikt. Gegevens per app blijven op dit apparaat. Het dagtotaal wordt alleen met jouw toestemming gedeeld.';

  @override
  String get appTimeWayland =>
      'Denoti kan in deze Wayland-sessie niet bepalen welke app actief is. Je kunt de timer van een taak gebruiken of overschakelen naar een X11-sessie.';

  @override
  String get appTimeIdle =>
      'De tijdregistratie pauzeert na 5 minuten inactiviteit.';

  @override
  String get appTimeWaiting =>
      'Gebruik een andere app een paar seconden en kom dan hier terug.';

  @override
  String get appTimeError =>
      'De tijdregistratie kon niet worden bijgewerkt. Probeer het opnieuw.';

  @override
  String get appTimeManual =>
      'Start de timer bij een taak om de tijd handmatig bij te houden.';

  @override
  String get appTimeTasks => 'Naar taken';

  @override
  String get appTimeLink => 'Koppelen aan dagboek';

  @override
  String get appTimeByArea => 'Per gebied';

  @override
  String get appTimeUnlinked => 'Niet gekoppeld';

  @override
  String get appTimeAutomatic =>
      'Alle tijd die je in de app doorbrengt, telt mee voor het gekozen gebied.';

  @override
  String get appTimeDuringTask =>
      'Alleen de tijd die je in de app doorbrengt terwijl de timer van de gekozen taak of een van de subtaken loopt, telt mee. De timer blijft ongewijzigd.';

  @override
  String get appTimeSelectApps => 'Apps kiezen';

  @override
  String get appTimeFilterHint =>
      'Kies afzonderlijke apps en laat categorieën en websites buiten de selectie. Het rapport toont de totale gebruiksduur van de apps los van de timer.';

  @override
  String get appTimeNoTask => 'Geen taak';

  @override
  String get appTimeLinkError =>
      'De koppeling kon niet worden gewijzigd. Probeer het opnieuw.';

  @override
  String get appTimeAllApps => 'Alle apps';

  @override
  String get appRules => 'Gedeelde regels';

  @override
  String get appRuleName => 'Naam van de regel';

  @override
  String get appRuleCreate => 'Gedeelde regel maken';

  @override
  String get appRuleUse => 'Regel toepassen';

  @override
  String get appRulesHint =>
      'De naam van de regel, de tijdslimiet, herinneringen en de koppeling met het dagboek worden gesynchroniseerd tussen geverifieerde apparaten. Kies de app op elk apparaat afzonderlijk. Gebruikstijd en blokkeerinstellingen blijven op het apparaat zelf.';

  @override
  String get appRuleStop => 'App loskoppelen';

  @override
  String get appRuleStopHint =>
      'De huidige instellingen blijven op dit apparaat bewaard.';

  @override
  String get appRuleDelete => 'Regel op alle apparaten verwijderen?';

  @override
  String get appRulePending => 'Wijzigingen bekijken';

  @override
  String get appRulesUpdate =>
      'Werk Denoti op beide apparaten en op de server bij om regels te delen.';

  @override
  String get appRulesOffline =>
      'Schakel dagboeksynchronisatie in om regels te delen.';

  @override
  String get appRulePrivate =>
      'Deze koppeling kan niet met andere apparaten worden gedeeld.';

  @override
  String get appLimits => 'Tijdslimieten';

  @override
  String get appLimit => 'Tijdslimiet';

  @override
  String get appLimitAdd => 'Limiet toevoegen';

  @override
  String get appLimitRemove => 'Limiet verwijderen';

  @override
  String get appLimitDaily => 'Per dag';

  @override
  String get appLimitWeekly => 'Per week';

  @override
  String get appLimitMonthly => 'Per maand';

  @override
  String get appLimitCustom => 'Aangepaste periode';

  @override
  String get appLimitGoal => 'Doel voor deze periode';

  @override
  String get appLimitLeft => 'Resterend';

  @override
  String get appLimitReached => 'Limiet bereikt';

  @override
  String get appLimitOver => 'Overschrijding';

  @override
  String get appLimitUpcoming => 'Nog niet begonnen';

  @override
  String get appLimitEnded => 'Periode afgelopen';

  @override
  String get appLimitUsed => 'Gebruikt';

  @override
  String get appLimitHint =>
      'De limiet laat zien hoelang je de app in deze periode hebt gebruikt. De app blijft beschikbaar.';

  @override
  String get appLimitSelect =>
      'Kies één app zonder categorieën of websites te selecteren.';

  @override
  String get appLimitError =>
      'De limieten konden niet worden bijgewerkt. Probeer het opnieuw.';

  @override
  String get appLimitMax => 'Maximum';

  @override
  String get appLimitAtEnd => 'Bij het bereiken van de limiet';

  @override
  String get appLimitNotifyHint =>
      'Je krijgt een melding als de tijd om is. Je kunt ook vooraf een waarschuwing krijgen.';

  @override
  String appLimitWarning(int minutes) {
    return 'Nog $minutes min. tot je de limiet bereikt.';
  }

  @override
  String get appLimitRestrict => 'Toegang beperken';

  @override
  String get appLimitRestricted => 'Toegang beperkt';

  @override
  String appLimitRestore(String date) {
    return 'Je kunt de app op $date om 00.00 uur weer gebruiken.';
  }

  @override
  String get appLimitRestrictHint =>
      'Als de tijd om is, blokkeert Schermtijd de toegang tot de app.';

  @override
  String get appLimitAlertsOnly => 'Alleen meldingen';

  @override
  String get appLimitRestrictError =>
      'Kan de beperking niet instellen. Controleer de toegang tot Schermtijd en probeer het opnieuw.';

  @override
  String get appLimitGoalHint =>
      'Voor periodes langer dan 7 dagen toont dit apparaat alleen de gebruiksduur. Het stuurt geen meldingen en blokkeert de app niet.';

  @override
  String get appLimitMonitorError =>
      'Kan meldingen voor deze limiet niet inschakelen. Schakel een andere limiet uit of wijzig de periode.';

  @override
  String get settings => 'Instellingen';

  @override
  String get settingsJournal => 'Mijn dagboek';

  @override
  String get settingsData => 'Mijn gegevens';

  @override
  String get settingsOffline => 'Werkt offline';

  @override
  String get settingsOn => 'Aan';

  @override
  String get settingsOff => 'Uit';

  @override
  String get settingsVisibleAreas => 'In dagboek';

  @override
  String get settingsCustomSounds => 'Aangepaste geluiden';

  @override
  String get settingsSystemSounds => 'Systeemgeluiden';

  @override
  String get settingsSync => 'Synchronisatie';

  @override
  String get settingsSoon => 'Binnenkort';

  @override
  String get settingsFree => 'Gratis';

  @override
  String get settingsNow => 'Nu';

  @override
  String get settingsPrice => '5 USD per maand';

  @override
  String get settingsPhone => 'Op je telefoon';

  @override
  String get settingsMac => 'Op je Mac';

  @override
  String get settingsSyncInfo =>
      'Zodra je Denoti opent, ontvang je automatisch wijzigingen, ook als het andere apparaat offline is.';

  @override
  String get protectTitle => 'Appbeveiliging';

  @override
  String get protectEnabled => 'Dagboek beveiligd';

  @override
  String get protectDisabled => 'Toegang zonder wachtwoord';

  @override
  String get protectIntro =>
      'Maak een wachtwoord aan zodat alleen jij je dagboek op dit apparaat kunt openen.';

  @override
  String get protectLocal => 'Het wachtwoord geldt voor dit apparaat.';

  @override
  String get protectUnlocking => 'Ontgrendelen';

  @override
  String get protectAppPassword => 'Appwachtwoord';

  @override
  String get protectPassword => 'Wachtwoord';

  @override
  String get protectCreate => 'Wachtwoord aanmaken';

  @override
  String get protectChange => 'Wachtwoord wijzigen';

  @override
  String get protectDisable => 'Beveiliging uitschakelen';

  @override
  String get protectDisableHint =>
      'Als je de beveiliging uitschakelt, opent je dagboek zonder wachtwoord.';

  @override
  String get protectBioHint => 'In plaats van je wachtwoord in te voeren';

  @override
  String get protectBioUnavailable =>
      'Biometrie is niet beschikbaar. Gebruik je wachtwoord.';

  @override
  String get protectBioReason => 'Bevestig de toegang tot je Denoti-dagboek.';

  @override
  String get protectConfirm => 'Toegang bevestigen';

  @override
  String get protectAuto => 'Automatisch vergrendelen';

  @override
  String get protectWhen =>
      'Wanneer moet je dagboek worden vergrendeld nadat je de app verlaat?';

  @override
  String get protectNow => 'Meteen';

  @override
  String get protectOne => 'Na 1 minuut';

  @override
  String get protectFive => 'Na 5 minuten';

  @override
  String get protectLock => 'Nu vergrendelen';

  @override
  String get protectNew => 'Nieuw wachtwoord';

  @override
  String get protectHeading => 'Wachtwoord voor je dagboek';

  @override
  String get protectCurrent => 'Huidig wachtwoord';

  @override
  String get protectRepeat => 'Herhaal je wachtwoord';

  @override
  String get protectMinimum => 'Minimaal 8 tekens';

  @override
  String get protectMatches => 'De wachtwoorden komen overeen';

  @override
  String get protectMismatch => 'De wachtwoorden komen niet overeen';

  @override
  String get protectSave => 'Wachtwoord bewaren';

  @override
  String get protectSaved => 'Wachtwoord bewaard';

  @override
  String get protectChanged => 'Wachtwoord gewijzigd';

  @override
  String get protectNext => 'Voer de volgende keer je nieuwe wachtwoord in.';

  @override
  String get protectCheck => 'Vergrendeling testen';

  @override
  String get protectCheckHint =>
      'Vergrendel je dagboek nu om het toegangsscherm te bekijken.';

  @override
  String get protectLocked => 'Dagboek vergrendeld';

  @override
  String get protectEnter => 'Voer je appwachtwoord in.';

  @override
  String get protectOpen => 'Dagboek openen';

  @override
  String get protectInvalid => 'Onjuist wachtwoord. Probeer het opnieuw.';

  @override
  String get protectWait =>
      'Te veel pogingen. Wacht een paar minuten of herstel de toegang.';

  @override
  String get protectForgot => 'Wachtwoord vergeten?';

  @override
  String get protectRecover => 'Toegang herstellen';

  @override
  String get protectRecoveryHint =>
      'Je kunt je wachtwoord opnieuw instellen door je identiteit te bevestigen op dit apparaat. Iedereen die de toegangscode of het wachtwoord van het apparaat kent, kan dit doen.';

  @override
  String get protectRecoveryReason =>
      'Bevestig je identiteit om je Denoti-wachtwoord opnieuw in te stellen.';

  @override
  String get protectRecoveryFailed =>
      'Je identiteit kon niet worden bevestigd. Controleer de beveiligingsinstellingen van je apparaat.';

  @override
  String get protectError =>
      'De beveiligingsinstellingen konden niet worden gecontroleerd. Probeer het opnieuw.';

  @override
  String get protectShow => 'Wachtwoord tonen';

  @override
  String get protectHide => 'Wachtwoord verbergen';

  @override
  String get protectBiometrics => 'Biometrie';

  @override
  String protectBiometricLogin(String method) {
    return 'Ontgrendelen met $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Voer je appwachtwoord in of gebruik $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'Voer de volgende keer je nieuwe wachtwoord in of gebruik $method.';
  }

  @override
  String get myDay => 'Mijn dag';

  @override
  String get today => 'Vandaag';

  @override
  String get yesterday => 'Gisteren';

  @override
  String get moodTitle => 'Hoe was je dag?';

  @override
  String get mood1 => 'Heel slecht';

  @override
  String get mood2 => 'Slecht';

  @override
  String get mood3 => 'Redelijk';

  @override
  String get mood4 => 'Goed';

  @override
  String get mood5 => 'Geweldig';

  @override
  String get note => 'Mijn notitie';

  @override
  String get noteHint => 'Wat viel je vandaag op?';

  @override
  String get save => 'Bewaar';

  @override
  String get saveError => 'Bewaren is mislukt. Probeer het opnieuw.';

  @override
  String get readError =>
      'Je dagboekpagina’s kunnen niet worden gelezen. Ze staan nog op dit apparaat.';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get themeTitle => 'Thema';

  @override
  String get themeLocalOnly => 'Thema alleen op dit apparaat';

  @override
  String get themeLocalHint =>
      'Schakel uit om het nieuwste accountthema terug te zetten.';

  @override
  String get themeSharedHint =>
      'Je thema wordt gedeeld. Schakel in om het huidige thema hier te houden.';

  @override
  String get themeOrbit => 'Omloopbaan';

  @override
  String get themePorcelain => 'Porselein';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Avondgloed';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Standaard';

  @override
  String get themeHoliday => 'Feestdagen';

  @override
  String themeBase(String name) {
    return 'Basisthema · $name';
  }

  @override
  String themeActive(String name) {
    return 'Nu · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '‘$name’ komt terug op $date';
  }

  @override
  String themeUntil(String date) {
    return 'Tot en met $date';
  }

  @override
  String get holidayEnabled => 'Thema wisselen op feestdagen';

  @override
  String get holidayHint => 'Van 7 dagen voor tot 7 dagen na de feestdag';

  @override
  String get holidayCalendar => 'Feestdagenkalender';

  @override
  String get holidayAutomatic => 'Automatisch';

  @override
  String get holidayInternational => 'Internationale feestdagen';

  @override
  String holidayDeviceRegion(String name) {
    return 'Regio van apparaat · $name';
  }

  @override
  String get holidayLanguageHint => 'De taal van de app blijft hetzelfde';

  @override
  String get holidayRegionSearch => 'Land of regio';

  @override
  String get holidayRegions => 'Landen en regio’s';

  @override
  String get holidayNow => 'Nu';

  @override
  String get holidayUpNext => 'Volgend thema';

  @override
  String holidayFrom(String date, String name) {
    return 'Vanaf $date — $name';
  }

  @override
  String get holidayPreview => 'Voorbeeld';

  @override
  String get holidayPreviewAction => 'Thema bekijken';

  @override
  String get holidayPreviewTitle => 'Thema’s bekijken';

  @override
  String get holidayBrowse => 'Alle feestdagen';

  @override
  String get holidayCatalog => 'Feestdagenthema’s';

  @override
  String get holidayPreviewHint => 'Het voorbeeld verandert je basisthema niet';

  @override
  String get holidaySearch => 'Naam van feestdag';

  @override
  String get holidayEndPreview => 'Voorbeeld sluiten';

  @override
  String get holidayDisable => 'Feestdagenthema’s uitzetten';

  @override
  String get holidayEmpty => 'Nog geen feestdagenthema’s';

  @override
  String get holidayEmptyHint =>
      'Zodra de eerste thema’s beschikbaar zijn, kun je hier automatisch wisselen aanzetten.';

  @override
  String get holidayBackToStandard => 'Terug naar standaardthema’s';

  @override
  String get holidayNoResults => 'Geen resultaten';

  @override
  String get holidayNoUpcoming => 'Geen wijzigingen gepland';

  @override
  String get holidayLocalHint => 'Thema’s en kalender zijn hier opgeslagen';

  @override
  String get holidaySharedHint =>
      'Thema’s en de feestdagenkalender worden gesynchroniseerd tussen compatibele apparaten';

  @override
  String get holidayNewYear => 'Nieuwjaar';

  @override
  String get holidayChristmas => 'Kerstmis';

  @override
  String get holidayEaster => 'Pasen';

  @override
  String get holidayValentinesDay => 'Valentijnsdag';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Dag van de Arbeid';

  @override
  String get holidayPolandConstitution => 'Dag van de Poolse Grondwet';

  @override
  String get holidayVyshyvanka => 'Dag van de vysjyvanka';

  @override
  String get holidayUkraineConstitution => 'Dag van de Oekraïense Grondwet';

  @override
  String get holidayUkraineIndependence => 'Onafhankelijkheidsdag van Oekraïne';

  @override
  String get holidaySaintNicholas => 'Sint-Nicolaasdag';

  @override
  String get holidaySpringFestival => 'Lentefeest';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Tết';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Suikerfeest';

  @override
  String get holidayEidAlAdha => 'Offerfeest';

  @override
  String get holidayDiwali => 'Divali';

  @override
  String get holidayHoli => 'Holi';

  @override
  String get holidayThanksgiving => 'Thanksgiving';

  @override
  String get holidayCanadaDay => 'Canada Day';

  @override
  String get holidayUsIndependence => 'Onafhankelijkheidsdag van de VS';

  @override
  String get holidayQuebecNationalDay => 'Nationale feestdag van Québec';

  @override
  String get holidayBastilleDay => 'Franse nationale feestdag';

  @override
  String get holidayKingsDay => 'Koningsdag';

  @override
  String get holidayBelgiumNationalDay => 'Belgische nationale feestdag';

  @override
  String get holidayGermanUnity => 'Dag van de Duitse eenheid';

  @override
  String get holidayPolandIndependence => 'Poolse Onafhankelijkheidsdag';

  @override
  String get holidayItalyRepublic => 'Dag van de Italiaanse Republiek';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Driekoningen';

  @override
  String get holidaySpainNationalDay => 'Spaanse nationale feestdag';

  @override
  String get holidayPortugalFreedom => 'Dag van de Vrijheid';

  @override
  String get holidayPortugalDay => 'Dag van Portugal';

  @override
  String get holidayBrazilCarnival => 'Carnaval in Brazilië';

  @override
  String get holidayBrazilIndependence => 'Onafhankelijkheidsdag van Brazilië';

  @override
  String get holidayMexicoIndependence => 'Onafhankelijkheidsdag van Mexico';

  @override
  String get holidayDayOfTheDead => 'Dag van de Doden';

  @override
  String get holidayLanternFestival => 'Lantaarnfestival';

  @override
  String get holidayDragonBoat => 'Drakenbootfestival';

  @override
  String get holidayMidAutumn => 'Midherfstfestival';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Dag van het Groen';

  @override
  String get holidayChildrensDay => 'Kinderdag';

  @override
  String get holidayMarineDay => 'Dag van de Zee';

  @override
  String get holidayMountainDay => 'Dag van de Bergen';

  @override
  String get holidayHangulDay => 'Hanguldag';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Onafhankelijkheidsdag van Vietnam';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Dag van de Republiek India';

  @override
  String get holidayIndiaIndependence => 'Onafhankelijkheidsdag van India';

  @override
  String get holidayDurgaPuja => 'Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Bengaals Nieuwjaar';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Vesak';

  @override
  String get holidayIndonesiaIndependence =>
      'Onafhankelijkheidsdag van Indonesië';

  @override
  String get holidayBangladeshIndependence =>
      'Onafhankelijkheidsdag van Bangladesh';

  @override
  String get holidayUaeUnion => 'Dag van de Unie van de VAE';

  @override
  String get holidayShamElNessim => 'Sham el-Nessim';

  @override
  String get holidayTurkeyChildren =>
      'Dag van de Nationale Soevereiniteit en het Kind';

  @override
  String get holidayTurkeyRepublic => 'Dag van de Turkse Republiek';

  @override
  String get holidaySaintDavid => 'Sint-Davidsdag';

  @override
  String get holidaySaintGeorge => 'Sint-Jorisdag';

  @override
  String get holidayWomensDay => 'Internationale Vrouwendag';

  @override
  String get holidaySaintPatrick => 'Sint-Patricksdag';

  @override
  String get holidayAprilFools => '1 april';

  @override
  String get holidayInternationalCatDay => 'Internationale Kattendag';

  @override
  String get holidayInternationalDogDay => 'Internationale Hondendag';

  @override
  String get holidayWorldTourismDay => 'Wereldtoerismedag';

  @override
  String get holidayInternationalCoffeeDay =>
      'Internationale Dag van de Koffie';

  @override
  String get holidayInternationalMusicDay => 'Internationale Dag van de Muziek';

  @override
  String get holidayWorldSmileDay => 'Wereldglimlachdag';

  @override
  String get holidayWorldAnimalDay => 'Werelddierendag';

  @override
  String get holidayWorldKindnessDay => 'Werelddag van de Vriendelijkheid';

  @override
  String get holidayInternationalMensDay => 'Internationale Mannendag';

  @override
  String get holidayInternationalHappinessDay =>
      'Internationale Dag van het Geluk';

  @override
  String get holidayWorldHealthDay => 'Wereldgezondheidsdag';

  @override
  String get holidayEarthDay => 'Dag van de Aarde';

  @override
  String get holidayWorldBookDay => 'Wereldboekendag';

  @override
  String get holidayMothersDay => 'Moederdag';

  @override
  String get holidayInternationalFamilyDay =>
      'Internationale Dag van het Gezin';

  @override
  String get holidayWorldOceansDay => 'Wereldoceanendag';

  @override
  String get holidayFathersDay => 'Vaderdag';

  @override
  String get holidayInternationalYogaDay => 'Internationale Yogadag';

  @override
  String get holidayInternationalFriendshipDay =>
      'Internationale Dag van de Vriendschap';

  @override
  String get holidayInternationalPeaceDay => 'Internationale Dag van de Vrede';

  @override
  String get holidayWorldMentalHealthDay =>
      'Werelddag van de Geestelijke Gezondheid';

  @override
  String get holidayWorldChildrensDay => 'Wereldkinderdag';

  @override
  String get holidayWorldMeditationDay => 'Wereldmeditatiedag';

  @override
  String get holidayUkraineUnity => 'Dag van de Eenheid van Oekraïne';

  @override
  String get holidayUkraineTrinity => 'Pinksteren';

  @override
  String get holidayIvanKupala => 'Ivan Koepala';

  @override
  String get holidayUkraineStatehood => 'Dag van de Oekraïense staat';

  @override
  String get holidayUkraineFlag => 'Dag van de nationale vlag van Oekraïne';

  @override
  String get holidayUkraineDefenders => 'Dag van de verdedigers van Oekraïne';

  @override
  String get holidayUkraineArmedForces =>
      'Dag van de Oekraïense strijdkrachten';

  @override
  String get holidayBirthday => 'Verjaardag';

  @override
  String get holidayBirthdaySet => 'Datum instellen';

  @override
  String get holidayBirthdayHint =>
      'Alleen de dag en de maand worden bewaard. Het thema verschijnt op dit apparaat alleen op je verjaardag.';

  @override
  String get holidayBirthdayRemove => 'Datum verwijderen';

  @override
  String get language => 'Taal';

  @override
  String get systemLanguage => 'Systeemtaal';

  @override
  String get languageSyncHint =>
      'De taal wordt via je account gesynchroniseerd. Bij ‘Systeemtaal’ gebruikt elk apparaat zijn eigen taal.';

  @override
  String get searchLanguage => 'Zoek een taal';

  @override
  String get noResults => 'Geen talen gevonden';

  @override
  String get preferences => 'Voorkeuren';

  @override
  String get localOnly => 'Alleen op dit apparaat';

  @override
  String get monthEmpty => 'Geen dagboekpagina’s deze maand';

  @override
  String get weekEmpty =>
      'Maak je eerste dagboekpagina om je statistieken te bekijken.';

  @override
  String get entries => 'Pagina’s';

  @override
  String get lastWeek => 'Afgelopen 7 dagen';

  @override
  String get averageMood => 'Gemiddelde stemming';

  @override
  String get mood => 'Stemming';

  @override
  String get notes => 'Notities';

  @override
  String get noEntry => 'Geen dagboekpagina voor deze dag';

  @override
  String get editDay => 'Open in ‘Dag’';

  @override
  String get statsAllTime => 'Altijd';

  @override
  String get statsCustomDates => 'Eigen datums';

  @override
  String get statsEmptyRange => 'Geen gegevens voor deze datums';

  @override
  String get statsCompare => 'Vergelijk met vorige periode';

  @override
  String get statsReset => 'Herstellen';

  @override
  String get statsAreas => 'Gebieden';

  @override
  String get statsMyAi => 'Mijn AI';

  @override
  String get statsCards => 'Statistieken aanpassen';

  @override
  String get statsByArea => 'Cijfers per gebied';

  @override
  String get statsCompletedDaily => 'Voltooid per dag';

  @override
  String get statsRemaining => 'Resterend';

  @override
  String get statsMultiHint =>
      'Tik op een naam voor één gebied of vink er meerdere aan.';

  @override
  String get statsSeparate => 'Focustijd en timertijd worden apart geteld.';

  @override
  String get statsLow => 'Minimum';

  @override
  String get statsHigh => 'Maximum';

  @override
  String get statsDaily => 'Per dag';

  @override
  String get statsSavedTimers => 'Opgeslagen timertijd';

  @override
  String get statsTimerHint =>
      'Bij het voltooien van een taak pauzeren de timers en blijft de bijgehouden tijd bewaard.';

  @override
  String get statsShortGoals => 'Doelen';

  @override
  String get statsShortFocus => 'Focus';

  @override
  String get statsShortMeetings => 'Vergaderingen';

  @override
  String get statsAiIntro =>
      'Kies een periode, gebieden en meetwaarden. Bekijk het rapport, kopieer het samen met de instructies en plak het in je AI-chat.';

  @override
  String get statsAiPrompt =>
      'Dit is een rapport uit mijn Denoti-dagboek. Antwoord in het Nederlands en gebruik alleen de getoonde gegevens. Als ik een vraag heb toegevoegd, beantwoord die dan eerst. Benoem patronen, vergelijk waar mogelijk de periodes en stel twee praktische vervolgstappen voor. Geef aan welke gegevens ontbreken en tel ontbrekende waarden niet als nul.';

  @override
  String get statsAiNoteCount => 'Aantal notities';

  @override
  String get statsAiDaysWithData => 'Alleen dagen met gegevens';

  @override
  String get statsAiWeeklyGoals => 'Weekdoelen';

  @override
  String get statsAiSummary => 'Samenvatting';

  @override
  String get statsAiMetrics => 'Opnemen in rapport';

  @override
  String get statsAiQuestion => 'Vraag voor AI';

  @override
  String get statsAiTemplates => 'Voorbeeldvragen';

  @override
  String get statsAiPatterns => 'Zoek patronen';

  @override
  String get statsAiCompare => 'Vergelijk perioden';

  @override
  String get statsAiPlan => 'Stel een plan voor';

  @override
  String get statsAiNoQuestion => 'Zonder vraag';

  @override
  String get statsAiExcluded => 'Niet in het rapport';

  @override
  String get statsAiPrivate =>
      'Tekst van dagboekfragmenten en notities, bijlagen, namen van taken en eigen gebieden, privétrackers, gegevens uit Apple Health, schermtijd en agenda-afspraken. Van ‘Relaties’ worden alleen beoordelingen met hartjes opgenomen.';

  @override
  String get statsAiOpen => 'Rapport bekijken';

  @override
  String get statsAiPreview => 'Voorbeeld';

  @override
  String get statsAiMissing => '—  Geen waarde voor deze dag';

  @override
  String get statsAiSelect => 'Kies minstens één meetwaarde';

  @override
  String get statsAiNoData => 'Geen gegevens voor het rapport';

  @override
  String get statsAiCopied => 'Rapport gekopieerd';

  @override
  String get statsAiFailed =>
      'Kan het rapport niet delen. Probeer een andere manier.';

  @override
  String get statsOverview => 'Overzicht';

  @override
  String get calendarAll => 'Alle gebieden';

  @override
  String get calendarDots => 'Stippen';

  @override
  String get calendarScores => 'Scores';

  @override
  String get calendarFaces => 'Smileys';

  @override
  String get calendarFilter => 'Gebied';

  @override
  String get calendarFilterHint => 'Wat wil je onder elke datum zien?';

  @override
  String get calendarMood => 'Stemming van de dag';

  @override
  String get calendarUnrated => 'Geen score';

  @override
  String get calendarAreaEmpty => 'Geen notitie voor dit gebied op deze dag';

  @override
  String get calendarDotsHint => 'Een stip markeert een dag met een notitie.';

  @override
  String get calendarHeartHint => 'Het hartje toont de score voor die dag.';

  @override
  String get calendarAreaScore => 'Score per gebied';

  @override
  String get calendarDayDetails => 'Dagboekpagina';

  @override
  String get previousMonth => 'Vorige maand';

  @override
  String get nextMonth => 'Volgende maand';

  @override
  String get dataInfo => 'Je dagboek';

  @override
  String get recentEntries => 'Recente pagina’s';

  @override
  String get back => 'Terug';

  @override
  String get noMood => 'Geen stemming ingevuld';

  @override
  String get editLanguage => 'Taal wijzigen';

  @override
  String get migrationWarning =>
      'Sommige oudere pagina’s konden niet worden geïmporteerd. De originelen staan nog op dit apparaat.';

  @override
  String get done => 'Klaar';

  @override
  String get areas => 'Levensgebieden';

  @override
  String get manageAreas => 'Gebieden beheren';

  @override
  String get manage => 'Beheer';

  @override
  String get addArea => 'Voeg gebied toe';

  @override
  String get editArea => 'Wijzig gebied';

  @override
  String get areaName => 'Naam';

  @override
  String get areaExample => 'Bijvoorbeeld lezen';

  @override
  String get areaScale => 'Beoordelingsschaal';

  @override
  String get faces => 'Smileys';

  @override
  String get points => '1–5 punten';

  @override
  String get hearts => 'Hartjes';

  @override
  String get heartLow => 'Moeilijk';

  @override
  String get heartHigh => 'Samen';

  @override
  String get scaleHint =>
      'Deze schaal geldt voor nieuwe beoordelingen. Eerdere beoordelingen behouden hun oorspronkelijke schaal.';

  @override
  String get metricName => 'Extra getalveld';

  @override
  String get metricExample => 'Bijvoorbeeld aantal pagina’s';

  @override
  String get unit => 'Eenheid';

  @override
  String get showInJournal => 'Toon in dagboek';

  @override
  String get saveArea => 'Bewaar gebied';

  @override
  String get emptyName => 'Vul een naam in';

  @override
  String get duplicateName => 'Deze naam is al in gebruik';

  @override
  String get hidden => 'Verborgen';

  @override
  String get moveUp => 'Verplaats omhoog';

  @override
  String get moveDown => 'Verplaats omlaag';

  @override
  String get work => 'Werk';

  @override
  String get sport => 'Sport';

  @override
  String get love => 'Relaties';

  @override
  String get sleep => 'Slaap';

  @override
  String get duration => 'Duur';

  @override
  String get minutes => 'min';

  @override
  String get hours => 'uur';

  @override
  String get walk => 'Wandeling';

  @override
  String get draft => 'Concept';

  @override
  String get savedState => 'Bewaard';

  @override
  String get dayEdit => 'Bewerk';

  @override
  String get dayDiscard => 'Wijzigingen negeren';

  @override
  String get dayDiscardTitle => 'Concept verwijderen?';

  @override
  String get dayDiscardHint =>
      'De wijzigingen die je voor deze dag nog niet hebt bewaard, gaan verloren. De bewaarde pagina blijft behouden.';

  @override
  String get dayDelete => 'Verwijder pagina';

  @override
  String dayDeleteTitle(String date) {
    return 'Pagina van $date verwijderen?';
  }

  @override
  String get dayDeleteHint =>
      'De stemming, dagboektekst, beoordelingen en opmerkingen per levensgebied en het concept van deze dag worden verwijderd. Gekoppelde notities en de trackergeschiedenis blijven behouden. Je kunt dit niet ongedaan maken.';

  @override
  String get dayDeleted => 'Pagina verwijderd';

  @override
  String get dayDraftError =>
      'Het concept kon niet op dit apparaat worden bewaard.';

  @override
  String get dayInvalidFields =>
      'Controleer de waarden in de velden van de levensgebieden';

  @override
  String get dayDeleteError =>
      'De pagina kon niet worden verwijderd. Probeer het opnieuw.';

  @override
  String get dayActions => 'Pagina-acties';

  @override
  String get dayReadOnly => 'Alleen-lezen';

  @override
  String get dayOlderDrafts => 'Eerdere concepten';

  @override
  String get dayReadOnlyHint =>
      'Je kunt alleen de pagina’s van vandaag en de vijf voorgaande dagen bewerken.';

  @override
  String get dayGoalAdd => 'Voeg doel toe';

  @override
  String get dayGoalHint => 'Bijvoorbeeld drie keer per week wandelen.';

  @override
  String get dayGoalWalk => 'Meer wandelen';

  @override
  String get dayGoalWork => 'Notitie over werk';

  @override
  String get dayGoalFrequency => 'Dagen per week';

  @override
  String get dayGoalMinutes => 'Minimale duur per wandeling';

  @override
  String get dayGoalSave => 'Bewaar doel';

  @override
  String get dayGoalEdit => 'Bewerk doel';

  @override
  String get dayGoalRemove => 'Verwijder doel';

  @override
  String get dayGoalRule =>
      'Alleen bewaarde pagina’s van deze week tellen mee.';

  @override
  String get dayGoalError =>
      'Het doel kon niet worden bijgewerkt. Probeer het opnieuw.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count van $target';
  }

  @override
  String get dayGoalWeek => 'Weekdoel';

  @override
  String get areaNote => 'Notitie';

  @override
  String get invalidNumber => 'Vul een geheel getal in';

  @override
  String get manageHint =>
      'Tik op een gebied om het te wijzigen. Versleep de greep om de volgorde te veranderen.';

  @override
  String get removeArea => 'Verwijder gebied';

  @override
  String get removeAreaHint =>
      'Je eerdere notities blijven bewaard. Je kunt dit gebied herstellen via ‘Voeg gebied toe’.';

  @override
  String get removeCycleHint =>
      'Ook de herinneringen voor je cyclus worden uitgeschakeld.';

  @override
  String get removeLoveHint => 'De teller met emoji wordt uitgeschakeld.';

  @override
  String get dragArea => 'Sleep om de volgorde te wijzigen';

  @override
  String get areaTemplates => 'Standaardgebieden';

  @override
  String get restoreArea => 'Herstel gebied';

  @override
  String get customArea => 'Eigen gebied';

  @override
  String get removedAreas => 'Verwijderde gebieden';

  @override
  String get activeArea => 'Al toegevoegd';

  @override
  String get enableArea => 'Voeg toe aan dagboek';

  @override
  String get privateTrackers => 'Trackers';

  @override
  String get privacyHint =>
      'Als synchronisatie aanstaat, delen je geverifieerde apparaten de instellingen en dagstanden van de teller. Cyclusgegevens blijven op dit apparaat.';

  @override
  String get emojiCounter => 'Teller';

  @override
  String get counterHint =>
      'Verschijnt bij ‘Relaties’. Kies een symbool waarvan alleen jij de betekenis kent.';

  @override
  String get counterStats => 'Geschiedenis van de teller';

  @override
  String get counterUp => 'Eén erbij';

  @override
  String get counterDown => 'Eén eraf';

  @override
  String get activeDays => 'Actieve dagen';

  @override
  String get totalCount => 'Totaal';

  @override
  String get week => 'Week';

  @override
  String get month => 'Maand';

  @override
  String get year => 'Jaar';

  @override
  String get withEvents => 'Dagen met gebeurtenissen';

  @override
  String get withoutEvents => 'Andere dagen met een registratie';

  @override
  String get noEvents => 'Geen gebeurtenissen opgeslagen in deze periode';

  @override
  String get cycle => 'Cyclus';

  @override
  String get cycleDay => 'Cyclusdag';

  @override
  String get periodDay => 'Menstruatiedag';

  @override
  String get estimatedStart => 'Volgende menstruatie (schatting)';

  @override
  String get estimateHint =>
      'De datums zijn schattingen. Gebruik ze niet als anticonceptie.';

  @override
  String get periodStart => 'Menstruatie begonnen';

  @override
  String get periodEnd => 'Menstruatie afgelopen';

  @override
  String get periodHistory => 'Menstruatiekalender';

  @override
  String get periodOverlap =>
      'Controleer de datums. Menstruaties mogen elkaar niet overlappen of in de toekomst beginnen.';

  @override
  String get flow => 'Bloedverlies';

  @override
  String get lightFlow => 'Licht';

  @override
  String get mediumFlow => 'Matig';

  @override
  String get heavyFlow => 'Hevig';

  @override
  String get feeling => 'Hoe voel je je?';

  @override
  String get symptoms => 'Klachten';

  @override
  String get pain => 'Pijn';

  @override
  String get tired => 'Vermoeidheid';

  @override
  String get bloating => 'Opgeblazen gevoel';

  @override
  String get confirm => 'Bevestig';

  @override
  String get cancel => 'Annuleer';

  @override
  String get cycleDayHint =>
      'De details worden automatisch bij de dagboekpagina opgeslagen.';

  @override
  String get addPeriod => 'Menstruatie toevoegen';

  @override
  String get editPeriod => 'Datums wijzigen';

  @override
  String get startDate => 'Begindatum';

  @override
  String get endDate => 'Laatste dag';

  @override
  String get ongoing => 'Nog bezig';

  @override
  String get removePeriod => 'Datums verwijderen';

  @override
  String get removePeriodHint =>
      'Alleen de datums worden verwijderd. Je dagelijkse gegevens blijven bewaard.';

  @override
  String get noPeriods =>
      'Voer de datums van je laatste menstruatie in om te beginnen.';

  @override
  String get cycleLength => 'Cyclusduur';

  @override
  String get periodLength => 'Menstruatieduur';

  @override
  String get daysUnit => 'dagen';

  @override
  String get optional => 'Optioneel';

  @override
  String get cycleHint =>
      'Vul de gebruikelijke duur in dagen in als je die weet. Na drie volledige cycli zijn de schattingen gebaseerd op je recente gegevens.';

  @override
  String get reminder => 'Privéherinnering';

  @override
  String get reminderHint =>
      'Op de verwachte begindatum, zonder persoonlijke details.';

  @override
  String get reminderBody => 'Neem even tijd voor jezelf.';

  @override
  String get reminderError =>
      'De herinnering kon niet worden ingesteld. Controleer of meldingen zijn toegestaan.';

  @override
  String get reminderTime => 'Tijdstip van herinnering';

  @override
  String get lengthError =>
      'Vul hele dagen in. De menstruatie kan niet langer duren dan de cyclus.';

  @override
  String get cycleDetails => 'Dagelijkse registraties';

  @override
  String get areaIconTitle => 'Symbool voor het gebied';

  @override
  String get areaQuestionLabel => 'Vraag voor je notitie';

  @override
  String get areaQuestionHint => 'Wat is je bijgebleven?';

  @override
  String get areaWorkPrompt => 'Wat ging er vandaag goed?';

  @override
  String get areaSportPrompt => 'Hoe ging je training?';

  @override
  String get areaLovePrompt => 'Wat bracht ons vandaag dichter bij elkaar?';

  @override
  String get areaSleepPrompt => 'Hoe heb je geslapen?';

  @override
  String get areaPreviewTitle => 'Voorbeeld van de dagboekkaart';

  @override
  String get areaCreate => 'Maak gebied aan';

  @override
  String get areaCreated => 'Gebied toegevoegd';

  @override
  String get areaFieldsTitle => 'Dagelijkse velden';

  @override
  String get areaAddField => 'Voeg veld toe';

  @override
  String get areaEditField => 'Wijzig veld';

  @override
  String get areaRemoveField => 'Verwijder veld';

  @override
  String get areaRemoveFieldHint =>
      'Dit veld verschijnt niet meer op nieuwe dagboekpagina’s. Eerdere antwoorden blijven bewaard.';

  @override
  String get areaFieldName => 'Veldnaam';

  @override
  String get areaFieldDuplicate => 'Er bestaat al een veld met deze naam';

  @override
  String get areaFieldKind => 'Type antwoord';

  @override
  String get areaFieldNumber => 'Getal';

  @override
  String get areaFieldText => 'Tekst';

  @override
  String get areaFieldYesNo => 'Ja of nee';

  @override
  String get areaYes => 'Ja';

  @override
  String get areaNo => 'Nee';

  @override
  String get areaFocus => 'Focustijd';

  @override
  String get areaMeetings => 'Aantal vergaderingen';

  @override
  String get areaDistance => 'Afstand';

  @override
  String get areaTogether => 'Tijd samen';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Vergroot notitie';

  @override
  String get areaApplyNote => 'Terug naar de dagboekpagina';

  @override
  String get areaDecimalHint =>
      'Vul een getal van 0 tot en met 999999 in met maximaal drie decimalen.';

  @override
  String get areaNoteLimit => 'Maximaal 2.000 tekens';

  @override
  String get areaPreviousField => 'Veld van een eerdere pagina';

  @override
  String get areaAnswerHint => 'Je antwoord';

  @override
  String get areaFieldSample => 'Voorbeeld in het dagboek';

  @override
  String get areaFieldOptional => 'Alle velden zijn optioneel.';

  @override
  String get areaFieldAdded => 'Veld toegevoegd';

  @override
  String get areaGood => 'Goed';

  @override
  String get cycleNoEstimate =>
      'Vul voor een schatting een begindatum en je gebruikelijke cyclusduur in, of registreer vier begindatums.';

  @override
  String get cycleMissed =>
      'De geschatte datum is voorbij. Vul ontbrekende datums in om de schatting bij te werken.';

  @override
  String get cycleOpen =>
      'Vul de laatste dag in zodra je menstruatie voorbij is.';

  @override
  String get privateOnly =>
      'Dit wordt apart van je dagboek bewaard. Andere registraties voor deze dag blijven ongewijzigd.';

  @override
  String get editCheckIn => 'Daggegevens wijzigen';

  @override
  String get privateDraft =>
      'Je nog niet bewaarde wijzigingen voor deze datum zijn meegenomen.';

  @override
  String get privateNoData => 'Geen registraties op deze datum';

  @override
  String get editCounter => 'Aantal wijzigen';

  @override
  String get privateCounterHint =>
      'Kies een datum om gebeurtenissen toe te voegen of het aantal te wijzigen. Zet de teller op nul om de markering te verwijderen.';

  @override
  String get privateRestore =>
      'Schakel de tracker weer in om je geschiedenis te zien. Herinneringen moet je apart weer inschakelen.';

  @override
  String get privateCounterHidden =>
      'Toon het levensgebied ‘Relaties’ om de teller bij ‘Mijn dag’ te zien.';

  @override
  String get voiceTitle => 'Spraaknotitie';

  @override
  String get voiceStart => 'Opname starten';

  @override
  String get voiceRecording => 'Opname bezig';

  @override
  String get voicePaused => 'Opname gepauzeerd';

  @override
  String get voiceResume => 'Opname hervatten';

  @override
  String get voicePause => 'Opname pauzeren';

  @override
  String get voiceFinish => 'Opname stoppen';

  @override
  String get voicePlay => 'Opname beluisteren';

  @override
  String get voicePausePlay => 'Afspelen pauzeren';

  @override
  String get voiceRedo => 'Opnieuw opnemen';

  @override
  String get voiceHint =>
      'Audio wordt alleen met aparte toestemming gesynchroniseerd. Je kunt tekst aan je pagina toevoegen.';

  @override
  String get voicePermission =>
      'Geef Denoti in de systeeminstellingen toegang tot de microfoon om een spraaknotitie op te nemen.';

  @override
  String get voiceInterrupted =>
      'Opname onderbroken. Luister de opname terug voordat je verdergaat.';

  @override
  String get voiceTooShort => 'De opname is te kort. Probeer het opnieuw.';

  @override
  String get voiceLimit => 'De maximale opnameduur van 10 minuten is bereikt.';

  @override
  String get voiceUnavailable =>
      'Geen microfoon beschikbaar. Controleer het invoerapparaat.';

  @override
  String get voiceError => 'Audio niet beschikbaar. Probeer het opnieuw.';

  @override
  String get voiceDraftSaved =>
      'Spraakopname opgeslagen in het concept van deze dag';

  @override
  String get mediaNoSpace =>
      'Onvoldoende opslagruimte. Maak ruimte vrij en probeer het opnieuw.';

  @override
  String get mediaAttach => 'Aan pagina toevoegen';

  @override
  String get mediaDiscardTitle => 'Wijzigingen negeren?';

  @override
  String get mediaDiscardHint =>
      'Niet-bewaarde wijzigingen aan deze bijlage gaan verloren. Je pagina blijft ongewijzigd.';

  @override
  String get mediaDiscard => 'Wijzigingen negeren';

  @override
  String get inkTitle => 'Handgeschreven notitie';

  @override
  String get inkPen => 'Pen';

  @override
  String get inkEraser => 'Gum';

  @override
  String get inkUndo => 'Ongedaan maken';

  @override
  String get inkRedo => 'Opnieuw uitvoeren';

  @override
  String get inkClear => 'Tekenvlak wissen';

  @override
  String get inkPreview => 'Voorvertoning';

  @override
  String get inkEdit => 'Tekening bewerken';

  @override
  String get inkHint =>
      'Schrijf met een stylus, je vinger of een muis. Je notitie wordt als tekening bewaard.';

  @override
  String get inkError => 'De tekening kan niet worden geopend.';

  @override
  String get inkColor => 'Penkleur';

  @override
  String get inkSize => 'Lijndikte';

  @override
  String get inkLimit =>
      'Het maximale aantal lijnen is bereikt. Maak een lijn ongedaan of wis het tekenvlak.';

  @override
  String get mediaVoice => 'Spraak';

  @override
  String get mediaInk => 'Handschrift';

  @override
  String get mediaRemove => 'Bijlage verwijderen';

  @override
  String get mediaRemoveHint => 'Andere notities blijven behouden.';

  @override
  String get mediaOpenError =>
      'De bijlage kan niet worden geopend. Probeer het opnieuw.';

  @override
  String get mediaMicUsage =>
      'Denoti gebruikt de microfoon om spraaknotities op te nemen en aan je dag toe te voegen. Audio wordt alleen met aparte toestemming gesynchroniseerd.';

  @override
  String get voicePlaying => 'Wordt afgespeeld';

  @override
  String get journalPromptTitle => 'Dagboekherinneringen';

  @override
  String get journalPromptQuestion =>
      'Wanneer wil je een herinnering om te schrijven?';

  @override
  String get journalPromptBody =>
      'Hoe was je dag? Neem even de tijd om te schrijven.';

  @override
  String get journalMorning => 'Ochtend';

  @override
  String get journalNoon => 'Lunchtijd';

  @override
  String get journalEvening => 'Avond';

  @override
  String get journalCustomTime => 'Eigen tijd';

  @override
  String get journalWeekdays => 'Dagen van de week';

  @override
  String get journalChooseDay => 'Kies minstens één dag van de week.';

  @override
  String get journalSkipSaved =>
      'Geen herinneringen meer na het opslaan van je dag';

  @override
  String get journalSameTime =>
      'Als twee tijden samenvallen, krijg je maar één melding.';

  @override
  String get journalCustomHint =>
      'Je kunt een eigen tijd combineren met andere herinneringen.';

  @override
  String get journalChooseTime => 'Kies het uur en de minuten.';

  @override
  String get journalPermissionHint =>
      'Sta meldingen van Denoti toe om herinneringen te ontvangen.';

  @override
  String get journalTimeHint => 'Je kunt meerdere opties kiezen.';

  @override
  String get journalChooseSlot => 'Kies een tijd voor de herinnering.';

  @override
  String get journalSavedToday =>
      'Je dagboeknotitie voor vandaag is al opgeslagen.';

  @override
  String get journalOtherReminders => 'Andere herinneringen';

  @override
  String get goalsTitle => 'Mijn doelen';

  @override
  String get goalNew => 'Nieuw doel';

  @override
  String get goalCreate => 'Maak doel aan';

  @override
  String get goalName => 'Naam van het doel';

  @override
  String get goalArea => 'Levensgebied';

  @override
  String get goalRuleTitle => 'Zo telt een dag mee';

  @override
  String get goalNoteRule =>
      'Schrijf een notitie in het gekozen levensgebied. Er telt maar één pagina per dag mee.';

  @override
  String get goalWalkRule => 'Kies ‘Wandeling’ bij ‘Sport’ en vul de duur in.';

  @override
  String get goalNoteDays => 'Dagen met een notitie';

  @override
  String get goalWalkFrom => 'Wandelingen van minstens';

  @override
  String get goalPrefs => 'Waar houd je van?';

  @override
  String get goalPark => 'Park';

  @override
  String get goalMusic => 'Muziek';

  @override
  String get goalFriends => 'Vrienden';

  @override
  String get goalPrefsHint => 'Je tips zijn gebaseerd op deze voorkeuren.';

  @override
  String get goalRemindDays => 'Dagen voor herinneringen';

  @override
  String get goalRemindHint => 'Je voortgang telt op elke dag van de week mee.';

  @override
  String get goalAlertBody => 'Tijd om een stap te zetten richting je doel.';

  @override
  String get goalEnd => 'Beëindig doel';

  @override
  String get goalEndHint =>
      'De herinneringen stoppen. Je voortgang van deze en eerdere weken blijft in je geschiedenis staan.';

  @override
  String get goalEnded => 'Doel beëindigd';

  @override
  String get goalAdded => 'Doel toegevoegd';

  @override
  String get goalThisWeek => 'Deze week';

  @override
  String get goalLastWeek => 'Vorige week';

  @override
  String get goalEmpty => 'Nog geen actieve doelen';

  @override
  String get goalEmptyHint =>
      'Kies een levensgebied en bepaal hoeveel dagen per week je er tijd aan wilt besteden.';

  @override
  String get goalNoAreas =>
      'Voeg in Instellingen een levensgebied toe of schakel er een in om een doel te maken.';

  @override
  String get goalIdea => 'Idee voor een nieuw doel';

  @override
  String get goalWorkHint => 'Schrijf op wat je vandaag hebt gedaan.';

  @override
  String get goalParkHint => 'Volg een vertrouwd pad door het park.';

  @override
  String get goalMusicHint =>
      'Zet je favoriete muziek op tijdens je wandeling.';

  @override
  String get goalFriendsHint => 'Vraag vrienden om mee te wandelen.';

  @override
  String get goalCounted => 'Pagina’s die meetellen';

  @override
  String get goalNoEntries => 'Er tellen nog geen pagina’s mee';

  @override
  String get goalReward => 'Je beloning';

  @override
  String get goalRewardItems => 'Thema ‘Dageraad’ en geluid ‘Golven’';

  @override
  String get goalRewardHint =>
      'Je beloning voor het behalen van dit doel is bewaard. Je kunt de vormgeving later aanpassen.';

  @override
  String get goalArchived => 'Eerdere weken kun je alleen bekijken.';

  @override
  String get goalHistoryEmpty => 'Vorige week waren er geen doelen';

  @override
  String get goalInactive =>
      'Dit levensgebied is verborgen. Herinneringen zijn gepauzeerd.';

  @override
  String get goalProgressTitle => 'Voortgang van je doel';

  @override
  String get goalOpenEntry => 'Open pagina';

  @override
  String get goalCountedToday => 'Vandaag telt al mee';

  @override
  String get calendarFirstTitle => 'Hier komen je dagboekpagina’s';

  @override
  String get calendarFirstHint =>
      'Schrijf je eerste pagina. Je vindt die later terug op datum.';

  @override
  String get calendarFirstAction => 'Eerste pagina schrijven';

  @override
  String get calendarNoMatches =>
      'Deze maand zijn er geen pagina’s voor het gekozen gebied.';

  @override
  String get calendarClearFilter => 'Alle gebieden tonen';

  @override
  String get calendarToday => 'Naar vandaag';

  @override
  String get archiveWeek => 'Weekstatistieken';

  @override
  String get archiveWeekEmpty => 'Er zijn geen pagina’s voor deze week.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Dagen met een score · $count van $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Je gaf $count van de $total dagen een 4 of 5.';
  }

  @override
  String get statsViewEntries => 'Alle pagina’s bekijken';

  @override
  String get statsBestMonth => 'Beste maand';

  @override
  String get statsStreak => 'Langste reeks (dagen)';

  @override
  String get statsUnrated => 'Pagina’s zonder score';

  @override
  String get statsRatings => 'Scores';

  @override
  String get statsPrevious => 'Vorige periode';

  @override
  String get statsNext => 'Volgende periode';

  @override
  String get statsCurrent => 'Huidige periode';

  @override
  String get statsPeriod => 'Overzichtsperiode';

  @override
  String statsThrough(String date) {
    return 'Tot en met $date';
  }

  @override
  String get statsYearEmpty => 'Geen dagboekpagina’s dit jaar';

  @override
  String get statsSample => 'Voorbeeld · Weekoverzicht';

  @override
  String get statsStart => 'Waar word je vrolijk van?';

  @override
  String get statsHint =>
      'Geef je dag een score en schrijf op wat je hebt gedaan. Na een paar dagen zie je wanneer je je beter voelde.';

  @override
  String get statsChange => 'Vergeleken met dezelfde dagen van de vorige week';

  @override
  String get statsInsight => 'De week in het kort';

  @override
  String statsPeak(String score) {
    return 'Beste stemming · $score van 5';
  }

  @override
  String get statsNoRatings =>
      'Geef je stemming een score om je gemiddelde te zien.';

  @override
  String get statsFieldSummary => 'Extra velden';

  @override
  String get statsAverage => 'Gemiddelde';

  @override
  String get statsWalks => 'Wandelingen';

  @override
  String get statsWalkTime => 'Wandeltijd';

  @override
  String get statsTimedWalks => 'Wandelingen met tijdsduur';

  @override
  String get statsScaleNote =>
      'Alleen scores op dezelfde schaal worden vergeleken.';

  @override
  String get statsNoAreaScore =>
      'Er zijn in deze periode geen scores voor dit gebied.';

  @override
  String get statsRelated => 'Bijbehorende pagina’s';

  @override
  String get statsWalkMood => 'Wandelingen en stemming';

  @override
  String get statsWithWalk => 'Wandeling aangevinkt';

  @override
  String get statsNoWalkMark => 'Geen wandeling aangevinkt';

  @override
  String get statsWalkMissing =>
      'Geef je stemming een score op dagen met en zonder aangevinkte wandeling om ze te vergelijken.';

  @override
  String get statsWalkCaution =>
      'Eén week is te kort om conclusies te trekken. Misschien heb je op andere dagen ook gewandeld zonder dat aan te vinken.';

  @override
  String get statsLocalTip => 'Op basis van je pagina’s · Op dit apparaat';

  @override
  String statsWalkIdea(String minutes) {
    return 'Zin in een wandeling van $minutes minuten? Geef daarna je stemming een score.';
  }

  @override
  String get statsWalkPlan => 'Wandelplan bekijken';

  @override
  String get statsCreateWalk => 'Een wandeling plannen';

  @override
  String get statsEnableSport =>
      'Schakel ‘Sport’ in om een wandeling te plannen.';

  @override
  String get statsWalkDiff => 'Verschil in gemiddelde stemmingsscore';

  @override
  String get statsRatedDays => 'Dagen met een score';

  @override
  String get statsWalkDays => 'Dagen met aangevinkte wandeling';

  @override
  String get statsLowest => 'Laagste stemmingsscore';

  @override
  String get planWhenAlert => 'Wanneer wil je een herinnering?';

  @override
  String get planAlertPast => 'Het tijdstip voor de herinnering is al voorbij.';

  @override
  String get planAlertMissing =>
      'Dit tijdstip bestaat op die dag niet omdat de klok wordt verzet.';

  @override
  String get planAlertNone =>
      'Er staan geen meldingen meer gepland voor deze taak.';

  @override
  String get planAlertSkip => 'Bewaren zonder melding?';

  @override
  String get planAlertLater =>
      'Alleen toekomstige herinneringen worden ingepland.';

  @override
  String get planAlertFull =>
      'De wachtrij voor meldingen is vol. Open Denoti kort voor de taakdatum om de planning bij te werken.';

  @override
  String get planSaved => 'Taak bewaard';

  @override
  String get planAlertScheduled => 'Melding ingepland';

  @override
  String get planAlertNotSet => 'Melding niet ingepland';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes minuten van tevoren';
  }

  @override
  String get planHourBefore => '1 uur van tevoren';

  @override
  String get repeatReminderMonth =>
      'Komt de gekozen dag niet voor, dan valt de herinnering op de laatste dag van die maand. De volgende datums blijven gelijk.';

  @override
  String get repeatAlarmMonth =>
      'Komt de gekozen dag niet voor, dan gaat de wekker op de laatste dag van die maand. De volgende datums blijven gelijk.';

  @override
  String get repeatTaskCount =>
      'Elke geplande taak telt één keer mee, ook als je die overslaat.';

  @override
  String get repeatReminderCount =>
      'Elk tijdstip telt apart mee. De einddatum schuift niet op als je de herinnering pauzeert.';

  @override
  String get repeatAlarmCount =>
      'Elke geplande wekker telt één keer mee. Sluimeren telt niet als extra herhaling.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Per dag – $times · Geplande dagen – $days';
  }

  @override
  String get repeatLastAlert => 'Laatste melding';

  @override
  String get repeatLastAlarm => 'Laatste wekker';

  @override
  String get soundRemoveFailed =>
      'Kan het geluid niet verwijderen. Probeer het opnieuw.';

  @override
  String get soundFromArea => 'Geluid van het gebied';

  @override
  String get soundFromGroup => 'Groepsgeluid';

  @override
  String get soundForReminder => 'Voor deze herinnering';

  @override
  String get scheduleStartHint => 'De planning begint op deze dag.';

  @override
  String get scheduleEndTitle => 'Einddatum';

  @override
  String get scheduleEndHint => 'Deze dag telt mee in de planning.';

  @override
  String get scheduleChooseEnd => 'Kies een datum';

  @override
  String scheduleTaskAt(String time) {
    return 'Taak om $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Kies een begindatum op of vóór de einddatum.';

  @override
  String get notesAllTab => 'Alles';

  @override
  String get notesFolders => 'Mappen';

  @override
  String get notesFolder => 'Map';

  @override
  String get notesFolderName => 'Mapnaam';

  @override
  String get notesUnfiled => 'Zonder map';

  @override
  String get notesMyFolders => 'Mijn mappen';

  @override
  String get notesByDate => 'Op datum';

  @override
  String get notesNewFolder => 'Nieuwe map';

  @override
  String get notesEditFolder => 'Map bewerken';

  @override
  String get notesFolderColor => 'Mapkleur';

  @override
  String get notesMoveFolder => 'Map verplaatsen';

  @override
  String get notesMove => 'Naar map verplaatsen';

  @override
  String get notesDeleteFolder => 'Map verwijderen?';

  @override
  String get notesDeleteFolderHint =>
      'Notities gaan naar ‘Zonder map’. Submappen gaan één niveau omhoog.';

  @override
  String get notesSorting => 'Sortering';

  @override
  String get notesSortName => 'Op naam';

  @override
  String get notesSortChanged => 'Laatst gewijzigd';

  @override
  String get notesSortNew => 'Nieuwste eerst';

  @override
  String get notesSortOld => 'Oudste eerst';

  @override
  String get notesSortManual => 'Eigen volgorde';

  @override
  String get notesFolderSearch => 'Mappen zoeken';

  @override
  String get notesEmptyFolder => 'Lege map';

  @override
  String get notesSubfolders => 'Submappen';

  @override
  String get notesLinkDay => 'Aan dag koppelen';

  @override
  String get notesCreate => 'Notitie maken';

  @override
  String get notesEmptyTitle => 'Schrijf je eerste gedachte op';

  @override
  String get notesEmptyBody => 'Begin met een paar woorden.';

  @override
  String get notesSearch => 'Zoek in notities';

  @override
  String get notesPinned => 'Vastgezet';

  @override
  String get notesRecent => 'Recent';

  @override
  String get notesResults => 'Zoekresultaten';

  @override
  String get notesNoResults => 'Geen notities gevonden';

  @override
  String get notesClearSearch => 'Zoekopdracht wissen';

  @override
  String get notesTitle => 'Titel';

  @override
  String get notesBody => 'Schrijf op wat je denkt…';

  @override
  String get notesSaving => 'Bewaren…';

  @override
  String get notesSaveError =>
      'De notitie kon niet worden bewaard. Je tekst staat nog in de editor.';

  @override
  String get notesPin => 'Notitie vastzetten';

  @override
  String get notesUnpin => 'Notitie losmaken';

  @override
  String get notesDelete => 'Notitie verwijderen';

  @override
  String get notesDeleteTitle => 'Deze notitie verwijderen?';

  @override
  String get notesDeleteBody =>
      'De notitie en de koppelingen worden verwijderd. Je dagboek en taken blijven ongewijzigd.';

  @override
  String get notesActionError =>
      'Kan de notities niet bijwerken. Probeer het opnieuw.';

  @override
  String get notesEmptyError =>
      'Voeg een titel of tekst toe om de notitie te bewaren.';

  @override
  String get notesEdit => 'Notitie bewerken';

  @override
  String get noteLink => 'Koppelen';

  @override
  String get noteLinkTitle => 'Notitie koppelen';

  @override
  String get noteLinkHint => 'Je kunt meerdere koppelingen toevoegen.';

  @override
  String get noteUnlink => 'Ontkoppelen';

  @override
  String get noteLinkTask => 'Taak kiezen';

  @override
  String get noteLinkArea => 'Gebied kiezen';

  @override
  String get noteLinkDay => 'Dag kiezen';

  @override
  String get noteLinkSeries => 'Hele reeks';

  @override
  String get noteLinkOnce => 'Alleen deze keer';

  @override
  String get noteLinkDayHint =>
      'Een dag koppelen verandert de beoordeling en de statistieken van die dag niet.';

  @override
  String get noteLinkNoResults => 'Geen resultaten';

  @override
  String get notesForDay => 'Notities voor deze dag';

  @override
  String get notesAll => 'Alle notities';

  @override
  String get notesLinkExisting => 'Bestaande notitie koppelen';

  @override
  String get notesNoneForDay => 'Nog geen notities voor deze dag';

  @override
  String get notesLinkEmpty => 'Er zijn geen andere notities om te koppelen';

  @override
  String get notesUnlinkDayHint =>
      'De notitie blijft in de lijst staan. Andere koppelingen blijven behouden.';

  @override
  String get notesForDayFilter => 'Deze dag';

  @override
  String get notesForArea => 'Notities per gebied';

  @override
  String get notesAllInArea => 'Alle in dit gebied';

  @override
  String notesOnDate(String date) {
    return 'Op $date';
  }

  @override
  String get notesNoneForArea => 'Nog geen notities in dit gebied';

  @override
  String get notesNoneForAreaDay =>
      'Geen notities in dit gebied voor de gekozen dag';

  @override
  String get notesUnlinkAreaHint =>
      'De notitie en de andere koppelingen blijven behouden.';

  @override
  String get notesInactiveArea =>
      'Dit gebied is verborgen of verwijderd. Zet het terug in ‘Mijn dag’ om notities te koppelen.';

  @override
  String get notesCreateHere => 'Hier maken';

  @override
  String get notesNoActiveAreas =>
      'Voeg in ‘Dag’ een gebied toe om er notities aan te koppelen.';

  @override
  String get notesLinkAreaDay =>
      'De notitie wordt aan zowel het gebied als de gekozen dag gekoppeld.';

  @override
  String get notesForTask => 'Taaknotities';

  @override
  String get notesThisOccurrence => 'Deze keer';

  @override
  String get notesNoneForTask => 'Nog geen notities voor deze taak';

  @override
  String get notesNoneForOccurrence => 'Nog geen notities voor deze herhaling';

  @override
  String get notesNoneForSeries => 'Nog geen notities voor de hele reeks';

  @override
  String get notesUnlinkTaskHint =>
      'De notitie en de andere koppelingen blijven behouden.';

  @override
  String get notesUnlinkSeriesHint =>
      'De notitie geldt niet meer voor de hele reeks. Koppelingen aan afzonderlijke herhalingen blijven behouden.';

  @override
  String get notesAttachSeriesHint =>
      'De notitie is beschikbaar bij elke herhaling van deze taak.';

  @override
  String get notesAttachOccurrenceHint =>
      'De notitie wordt alleen aan deze herhaling gekoppeld.';

  @override
  String get notesTaskUnavailable => 'Deze herhaling is niet meer beschikbaar.';

  @override
  String get notesTaskCalendarHint =>
      'Kies een dag waarop de taak gepland staat.';

  @override
  String get notesTextMode => 'Tekst';

  @override
  String get notesReadMode => 'Lezen';

  @override
  String get notesFormatting => 'Opmaak';

  @override
  String get notesPlain => 'Zonder opmaak';

  @override
  String get notesHeading => 'Kop';

  @override
  String get notesBold => 'Vet';

  @override
  String get notesItalic => 'Cursief';

  @override
  String get notesBullets => 'Opsomming';

  @override
  String get notesNumbered => 'Genummerde lijst';

  @override
  String get notesChecklist => 'Checklist';

  @override
  String get notesQuote => 'Citaat';

  @override
  String get notesCode => 'Code';

  @override
  String get notesStrike => 'Doorhalen';

  @override
  String get notesLargerText => 'Tekst vergroten';

  @override
  String get notesNormalText => 'Normale tekstgrootte';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done van $total';
  }

  @override
  String get notesUndo => 'Ongedaan maken';

  @override
  String get notesRedo => 'Opnieuw uitvoeren';

  @override
  String get notesImportFile => '.md importeren';

  @override
  String get notesExportFile => 'Opslaan als .md';

  @override
  String get notesFilePreview => 'Alleen-lezen';

  @override
  String get notesFileCopyHint =>
      'Denoti voegt een kopie toe. Het originele bestand blijft ongewijzigd.';

  @override
  String get notesFileAdd => 'Aan notities toevoegen';

  @override
  String get notesFileInvalid =>
      'Kies een tekstbestand met de extensie .md of .markdown en UTF-8-codering.';

  @override
  String get notesFileTooLarge => 'Kies een bestand van maximaal 2 MB.';

  @override
  String get notesFileEmpty => 'Het bestand bevat geen tekst.';

  @override
  String get notesFileReadError => 'Het bestand kon niet worden gelezen.';

  @override
  String get notesFileChooseAnother => 'Ander bestand kiezen';

  @override
  String get notesFileWriteError =>
      'Het bestand kon niet worden opgeslagen. Kies een andere locatie of probeer het opnieuw.';

  @override
  String get notesFileSaved => 'Bestand opgeslagen';

  @override
  String get notesFileExportTitle => 'Opslaan als bestand';

  @override
  String get notesFileExportHint =>
      'Het bestand bevat alleen de titel en tekst. Koppelingen blijven in Denoti. Je appwachtwoord beschermt het bestand niet.';

  @override
  String get notesFileBack => 'Terug naar notitie';

  @override
  String get notesFileName => 'Bestandsnaam';

  @override
  String get notesFileDuplicate =>
      'Deze notitie bestaat al. Als je doorgaat, wordt er nog een kopie gemaakt.';

  @override
  String get notesFileUnsupported =>
      'Op dit apparaat kun je geen bestanden kiezen.';

  @override
  String get hideKeyboard => 'Toetsenbord verbergen';

  @override
  String get localDevice => 'Je dagboek alleen op dit apparaat';

  @override
  String get settingsDevice => 'Op dit apparaat';

  @override
  String get storagePrivacy =>
      'Je dagboek staat op dit apparaat. Met je toestemming synchroniseert Denoti wijzigingen tussen geverifieerde apparaten met end-to-endversleuteling. De server verwijdert wijzigingen zodra de opslag is bevestigd, uiterlijk na 30 dagen.';

  @override
  String get welcomeTasksDetail => 'Eenmalige en terugkerende taken.';

  @override
  String get subtaskList => 'Subtaken';

  @override
  String get subtaskAdd => 'Subtaak toevoegen';

  @override
  String get subtaskEdit => 'Subtaak bewerken';

  @override
  String get subtaskDetails => 'Beschrijving';

  @override
  String get subtaskClose => 'Subtaak afronden';

  @override
  String get subtaskRemoved => 'Subtaak afgerond';

  @override
  String get areaCloseToday => 'Afvinken voor deze dag';

  @override
  String get areaReopenToday => 'Vinkje verwijderen';

  @override
  String get areaClosedToday => 'Levensgebied afgevinkt voor deze dag';

  @override
  String get areaUndo => 'Ongedaan maken';

  @override
  String get timerNotifications => 'Timermeldingen';

  @override
  String get timerLockScreen => 'Toon op toegangsscherm';

  @override
  String get timerLockDenied =>
      'Sta live activiteiten voor Denoti toe in de instellingen van je iPhone.';

  @override
  String get timerLockFailed =>
      'De timer kon niet op het toegangsscherm worden weergegeven.';

  @override
  String get timerNextTask => 'Volgende';

  @override
  String get timerPause => 'Pauze';

  @override
  String get timerResume => 'Hervat';

  @override
  String get timerEndedBody => 'De tijd is om. Controleer de timer in Denoti.';

  @override
  String get buildLabel => 'Build';

  @override
  String get workTimer => 'Timer';

  @override
  String get workEndTime => 'Eindtijd';

  @override
  String get workTimerReset => 'Timer resetten';

  @override
  String get workTimerResetHint =>
      'De timer en de verstreken tijd worden gereset.';

  @override
  String get workTimerExpired => 'De tijd is om';

  @override
  String get workTimerAlert => 'Meld als de tijd om is';

  @override
  String get workTimerRunning => 'Loopt';

  @override
  String get subtaskClearConfirm =>
      'Deze taak voltooien en de subtaken behouden?';

  @override
  String get workScheduleConfirm =>
      'Als je het schema wijzigt, worden sommige herhalingen met hun timers en subtaken verwijderd. Wijzigingen opslaan?';

  @override
  String get healthIntegrations => 'Integraties';

  @override
  String get healthAutoImport => 'Automatisch toevoegen aan dagboek';

  @override
  String get healthAutoHint =>
      'De slaapduur en het type en de duur van elke training worden automatisch bijgewerkt, ook voor eerdere dagen. Als synchronisatie is ingeschakeld, worden deze gegevens naar je vertrouwde apparaten gestuurd.';

  @override
  String get healthAutoRemove =>
      'Automatische totalen van uitgeschakelde categorieën uit je dagboek en van je gesynchroniseerde apparaten verwijderen? Handmatige invoer blijft behouden.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Trainingen';

  @override
  String get healthHint =>
      'Bekijk de geselecteerde gegevens op deze iPhone. Denoti slaat ze niet op in je dagboek en stuurt ze niet naar een server.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'Ga in Gezondheid naar je profiel → Apps en voorzieningen → Connect. Geef Connect toestemming om slaap en trainingen vast te leggen. Houd Garmin Connect open terwijl je je horloge synchroniseert. Geef Denoti toestemming om de gekozen gegevens te lezen.';

  @override
  String get healthSourceReview =>
      'Ga terug naar Denoti. De geopende voorvertoning wordt automatisch bijgewerkt. Als twee bronnen dezelfde training tonen, voeg je die maar één keer toe.';

  @override
  String get healthSources => 'Gegevensbronnen';

  @override
  String get healthSourceSetup => 'Zo koppel je apps';

  @override
  String get healthStravaGuide =>
      'Ga in Strava naar Jij → Instellingen → Apps en apparaten beheren → Health. Tik op ‘+’ → ‘Connect’, geef toestemming om trainingen vast te leggen en schakel ‘Send to Health’ in.';

  @override
  String get healthPolarGuide =>
      'Ga in Polar Flow naar Meer → Algemene instellingen en schakel Apple Health in. Geef toestemming om slaap en trainingen vast te leggen. Zie je geen gegevens? Tik dan op ‘Nu synchroniseren’.';

  @override
  String get healthOuraGuide =>
      'Ga in het Oura-menu naar Instellingen → Gegevens delen → Apple Health en schakel ‘Connect to Health’ in. Geef toestemming om trainingen en slaap, inclusief slaapfasen, vast te leggen. Voor Gen3 en nieuwere ringen heb je een actief Oura-lidmaatschap nodig.';

  @override
  String get healthSleepStages => 'Slaapfasen';

  @override
  String get healthSleepCore => 'Lichte slaap';

  @override
  String get healthSleepDeep => 'Diepe slaap';

  @override
  String get healthSleepREM => 'Remslaap';

  @override
  String get healthSleepUnspecified => 'Fase niet opgegeven';

  @override
  String get healthAllSources => 'Alle bronnen';

  @override
  String get healthWorkoutDuplicate =>
      'Verschillende bronnen hebben mogelijk dezelfde training vastgelegd. Kies welke registratie je wilt toevoegen.';

  @override
  String get healthRead => 'Vraag toegang en bekijk';

  @override
  String get healthUnavailable =>
      'Apple Gezondheid is niet beschikbaar op dit apparaat.';

  @override
  String get healthEmpty => 'Geen gegevens beschikbaar';

  @override
  String get healthHelp =>
      'Controleer de toegang van Denoti via Gezondheid → Profiel → Apps. Je kunt nog steeds handmatig gegevens invoeren.';

  @override
  String get healthError => 'Lezen van gegevens mislukt. Probeer het opnieuw.';

  @override
  String get healthCancelled => 'Verzoek geannuleerd.';

  @override
  String get healthSleepWindow =>
      'Je nachtrust telt mee voor de dag waarop je wakker wordt. Dutjes kun je apart toevoegen.';

  @override
  String get healthOverlap =>
      'Overlappende trainingen tellen niet mee voor het totaal.';

  @override
  String get healthWalking => 'Wandelen';

  @override
  String get healthRunning => 'Hardlopen';

  @override
  String get healthCycling => 'Fietsen';

  @override
  String get healthSwimming => 'Zwemmen';

  @override
  String get healthOtherWorkout => 'Andere training';

  @override
  String get healthTotal => 'Totaal';

  @override
  String get healthPreview => 'Voorbeeld';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Krachttraining';

  @override
  String get healthHiking => 'Hiken';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthHiit => 'Intensieve intervaltraining';

  @override
  String get healthElliptical => 'Crosstrainer';

  @override
  String get healthRowing => 'Roeien';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Aan dag toevoegen';

  @override
  String get healthSkip => 'Overslaan';

  @override
  String get healthAdded => 'Aan dag toegevoegd';

  @override
  String get healthSkipped => 'Overgeslagen';

  @override
  String get healthKeep => 'Handmatige invoer behouden';

  @override
  String get healthSeparate => 'Apart meetellen';

  @override
  String get healthConflict => 'Al meegeteld?';

  @override
  String get healthConflictHint =>
      'Als dit een andere training is, tel die dan apart mee. Je invoer en timer blijven ongewijzigd.';

  @override
  String get healthManual => 'Handmatige invoer';

  @override
  String get healthReplace => 'Overlappende training vervangen?';

  @override
  String get healthReplaceHint =>
      'Alleen de geselecteerde training telt mee voor het totaal.';

  @override
  String get healthShowSport => 'Toon ‘Beweging’ in ‘Mijn dag’';

  @override
  String get healthClear => 'Trainingskeuzes wissen';

  @override
  String get healthClearHint =>
      'Alle keuzes wissen die voor dit dagboek op deze iPhone zijn opgeslagen? Gegevens in Gezondheid en handmatige invoer blijven ongewijzigd.';

  @override
  String get healthMissing =>
      'Sommige bevestigde trainingen zijn niet beschikbaar. Controleer je gegevens en toegangsrechten in de app Gezondheid.';

  @override
  String get healthClearDay => 'Keuzes voor deze dag wissen';

  @override
  String get healthClearDayHint =>
      'De trainingskeuzes voor deze dag op deze iPhone wissen? Handmatige invoer en gegevens in Gezondheid blijven ongewijzigd.';

  @override
  String get healthWorkoutHint =>
      'Op deze iPhone zie je alleen bevestigde trainingen in ‘Beweging’. Je gezondheidsgegevens worden nooit naar de server gestuurd.';

  @override
  String get healthFrom => 'Uit Apple Gezondheid';

  @override
  String get healthReview => 'Trainingen beoordelen';

  @override
  String get healthNight => 'Nachtrust';

  @override
  String get healthNap => 'Dutje';

  @override
  String get healthReviewSleep => 'Slaap bekijken';

  @override
  String get healthSleepHint =>
      'Op deze iPhone zie je in ‘Slaap’ alleen bevestigde registraties. Je gegevens blijven op dit apparaat.';

  @override
  String get healthSleepManual =>
      'Er is al een handmatige invoer. Je kunt die behouden of je slaapgegevens uit Apple Health apart tonen. De tijd telt maar één keer mee.';

  @override
  String get healthSleepSeparate => 'Apart tonen';

  @override
  String get healthSleepOverlap => 'Kies één bron per slaapperiode.';

  @override
  String get healthSleepReplace =>
      'De gekozen bron voor deze slaapperiode vervangen?';

  @override
  String get healthShowSleep => 'Toon ‘Slaap’ in ‘Mijn dag’';

  @override
  String get healthSleepMissing =>
      'Sommige slaapgegevens zijn niet beschikbaar. Controleer je gegevens en toegangsrechten in de app Gezondheid.';

  @override
  String get healthClearSleep => 'Slaapkeuzes wissen';

  @override
  String get healthClearSleepDay => 'Slaapkeuzes voor deze dag wissen';

  @override
  String get healthClearSleepHint =>
      'De slaapkeuzes voor dit dagboek op deze iPhone wissen? Handmatige invoer en gegevens in Gezondheid blijven ongewijzigd.';

  @override
  String get healthClearSleepDayHint =>
      'De slaapkeuzes voor deze dag wissen? Handmatige invoer en gegevens in Gezondheid blijven ongewijzigd.';

  @override
  String get healthAsNap => 'Markeer als dutje';

  @override
  String get healthAsNight => 'Markeer als nachtrust';
}
