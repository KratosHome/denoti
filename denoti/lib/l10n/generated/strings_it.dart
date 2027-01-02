// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class StringsIt extends Strings {
  StringsIt([String locale = 'it']) : super(locale);

  @override
  String get welcomeTitle => 'Cosa migliora\nla tua giornata?';

  @override
  String get welcomeJournal => 'Umore e note';

  @override
  String get welcomeJournalDetail => 'Valuta lavoro, sport e relazioni.';

  @override
  String get welcomePlans => 'Piani ricorrenti';

  @override
  String get welcomePlansDetail => 'Attività, promemoria e sveglie.';

  @override
  String get welcomeStats => 'Statistiche e calendario';

  @override
  String get welcomeStatsDetail => 'Scopri in quali giorni stavi meglio.';

  @override
  String get localPhone => 'Il diario resta sul telefono';

  @override
  String get localMac => 'Il diario resta sul Mac';

  @override
  String get localDetail => 'Gratis, senza registrazione.';

  @override
  String get sync => 'Sincronizzazione tra dispositivi';

  @override
  String get syncDetail => 'In arrivo · 5 USD al mese';

  @override
  String get syncPrivacy =>
      'Il server conserva le modifiche cifrate fino alla consegna, per un massimo di 30 giorni.';

  @override
  String get syncOnlineOnly =>
      'Entrambi i dispositivi devono essere online nello stesso momento. Le modifiche restano sul dispositivo in cui le hai fatte finché l’altro non ne conferma la ricezione.';

  @override
  String get syncConsentRequired =>
      'Per la consegna differita serve di nuovo il tuo consenso.';

  @override
  String get syncQueueConsent => 'Attiva consegna differita';

  @override
  String get syncQueueTerms =>
      'Quando apri Denoti, ricevi automaticamente le modifiche anche se l’altro dispositivo è offline. La sincronizzazione usa la crittografia end-to-end. Disattivandola, interrompi i trasferimenti. Il server elimina le modifiche già ricevute appena il dispositivo destinatario ne conferma il salvataggio, al più tardi dopo 30 giorni.';

  @override
  String get authTitle => 'Account';

  @override
  String get authLocal => 'Modalità locale';

  @override
  String get authLocalInfo =>
      'Quando accedi, Denoti sincronizza automaticamente la cronologia, le modifiche e le eliminazioni tra dispositivi dello stesso account per le categorie selezionate su entrambi. Se attivi le relative categorie, sono inclusi anche i valori giornalieri del contatore e i collegamenti delle attività a «Relazioni».';

  @override
  String get authUnavailable =>
      'L’accesso non è ancora configurato in questa versione.';

  @override
  String get authSignIn => 'Accedi senza password Denoti';

  @override
  String get authEnter => 'Accedi a Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Accedi con $provider';
  }

  @override
  String get authConnected => 'Accesso effettuato';

  @override
  String get authMethods => 'Metodi di accesso';

  @override
  String get authCode => 'Codice monouso';

  @override
  String get authCodeHint =>
      'Copia il codice di 12 caratteri dalla pagina di Denoti nel browser e incollalo qui entro 2 minuti.';

  @override
  String get authCodeInvalid =>
      'Il codice non è valido o è scaduto. Accedi di nuovo.';

  @override
  String get authLink => 'Aggiungi un metodo di accesso';

  @override
  String get authConfirmLink =>
      'Aggiungere questo metodo di accesso al profilo attuale? Usa solo il tuo account.';

  @override
  String get authConflict =>
      'Questo metodo di accesso è già collegato a un altro profilo o è già stato aggiunto.';

  @override
  String get authError => 'Impossibile effettuare l’accesso. Riprova.';

  @override
  String get authSignOut => 'Esci dal profilo';

  @override
  String get authSessionEnded => 'La sessione è terminata. Accedi di nuovo.';

  @override
  String get authSignOutError =>
      'Impossibile terminare la sessione sul server. Controlla la connessione e riprova.';

  @override
  String get trustTitle => 'Dispositivi attendibili';

  @override
  String get trustStart => 'Riprova a connetterti';

  @override
  String get trustHere => 'Questo dispositivo';

  @override
  String get trustReady => 'Attendibile';

  @override
  String get trustRefresh => 'Aggiorna elenco';

  @override
  String get trustRevoke => 'Revoca accesso';

  @override
  String get trustRevokeHint =>
      'La sessione sul dispositivo verrà chiusa. Le voci locali resteranno sul dispositivo. Per ricollegarlo, accedi di nuovo da lì.';

  @override
  String get trustReset => 'Cambia chiave del dispositivo';

  @override
  String get trustResetHint =>
      'La chiave attuale verrà eliminata e la sessione terminerà. Accedi di nuovo per creare una nuova chiave.';

  @override
  String get trustDelete => 'Elimina profilo';

  @override
  String get trustDeleteHint =>
      'Il profilo, i metodi di accesso e le sessioni su tutti i dispositivi verranno eliminati definitivamente. Le annotazioni locali saranno conservate.';

  @override
  String get trustError =>
      'Impossibile confermare l’accesso. Aggiorna l’elenco e riprova.';

  @override
  String get trustUnlock => 'Consenti accesso al portachiavi';

  @override
  String get trustUnlockHint =>
      'Per ripristinare l’accesso, consenti a Denoti di leggere la sessione salvata nel portachiavi di macOS. Inserisci la password solo nella finestra di sistema.';

  @override
  String get syncAwaitingPair =>
      'Accedi allo stesso account da un altro dispositivo. La sincronizzazione si avvierà automaticamente.';

  @override
  String get syncUpdateDevice =>
      'Aggiorna e apri Denoti sull’altro dispositivo.';

  @override
  String get trustVaultError =>
      'L’archivio protetto non è disponibile. Sblocca il dispositivo e riprova.';

  @override
  String get trustSignOutHint =>
      'Se esci, la chiave di questo dispositivo verrà eliminata. Le annotazioni locali saranno conservate.';

  @override
  String get syncConflicts => 'Modifiche in conflitto';

  @override
  String get syncConflictHint =>
      'Scegli quale versione mantenere. Gli altri campi resteranno invariati.';

  @override
  String get syncNoConflicts => 'Tutti i conflitti sono stati risolti.';

  @override
  String get syncQueue => 'In attesa di consegna';

  @override
  String get syncToSend => 'In attesa di invio';

  @override
  String get syncOnServer => 'Sul server';

  @override
  String get syncNeedsChoice => 'Scelta richiesta';

  @override
  String get syncCompare => 'Confronta versioni';

  @override
  String get syncDecideLater => 'Decidi più tardi';

  @override
  String get syncOtherDevice => 'Altro dispositivo';

  @override
  String get syncMergeManually => 'Unisci manualmente';

  @override
  String get syncKeepBoth => 'Conserva entrambe';

  @override
  String get syncPreview => 'Anteprima';

  @override
  String get syncOriginal => 'Originale';

  @override
  String get syncCopy => 'Copia';

  @override
  String get syncLinks => 'Collegamenti';

  @override
  String get syncNoLinks => 'Nessun collegamento';

  @override
  String get syncChoose => 'Mantieni questa versione';

  @override
  String get syncRemoved => 'Elimina annotazione';

  @override
  String get syncKeep => 'Mantieni annotazione';

  @override
  String get syncCleared => 'Svuota il campo';

  @override
  String get syncLocalVersion => 'Su questo dispositivo';

  @override
  String get syncStale =>
      'L’annotazione è cambiata. Controlla di nuovo le versioni.';

  @override
  String get syncAreaName => 'Nome dell’ambito';

  @override
  String get syncAreaIcon => 'Icona dell’ambito';

  @override
  String get syncAreaQuestion => 'Domanda sull’ambito';

  @override
  String get syncCounterValue => 'Valore giornaliero del contatore';

  @override
  String get syncRelationshipLink => 'Collegamento dell’attività a «Relazioni»';

  @override
  String get syncEntry => 'Annotazione';

  @override
  String get syncQueueHint =>
      'Le modifiche restano in coda su questo dispositivo finché ogni destinatario non ne conferma il salvataggio. Con la consegna differita, il server le conserva cifrate per un massimo di 30 giorni.';

  @override
  String get syncStart => 'Attiva sincronizzazione';

  @override
  String get syncScope =>
      'I dispositivi verificati sincronizzeranno la cronologia salvata, le nuove voci, le modifiche e le eliminazioni solo per le categorie attive su entrambi. Possono essere inclusi anche le impostazioni e i valori giornalieri del contatore e i collegamenti delle attività a «Relazioni».';

  @override
  String get syncCategories => 'Categorie da sincronizzare';

  @override
  String get syncCategoriesHint =>
      'La scelta vale per questo dispositivo. La cronologia salvata, le nuove voci, le modifiche e le eliminazioni si sincronizzano solo per le categorie attive su entrambi i dispositivi. Se disattivi una categoria, si disattivano anche quelle che ne dipendono. I dati locali restano sul dispositivo. Attiva gli allegati separatamente.';

  @override
  String syncRequires(String categories) {
    return 'Attiva prima $categories';
  }

  @override
  String get syncCatDay => 'Umore e testo del giorno';

  @override
  String get syncCatAreas => 'Aree, campi e ordine';

  @override
  String get syncCatEntries => 'Voci e valutazioni delle aree';

  @override
  String get syncCatPlans => 'Attività, ripetizioni e sottoattività';

  @override
  String get syncCatNotes => 'Note e collegamenti';

  @override
  String get syncCatTimers => 'Timer';

  @override
  String get syncCatGoals => 'Obiettivi e ricompense';

  @override
  String get syncCatReminders => 'Promemoria e avvisi';

  @override
  String get syncCatAlarms => 'Sveglie';

  @override
  String get syncCatCounter => 'Contatore e valori giornalieri';

  @override
  String get syncCatRelationships =>
      'Collegamenti delle attività a «Relazioni»';

  @override
  String get syncCatRules => 'Regole sui limiti di tempo delle app';

  @override
  String get syncCatPreferences => 'Lingua, tema e schede statistiche';

  @override
  String get syncAttachments => 'Note vocali e disegni';

  @override
  String get syncAttachmentsHint =>
      'Attiva l’opzione separatamente su entrambi i dispositivi compatibili.';

  @override
  String get syncAttachmentsConsent =>
      'I dispositivi verificati sincronizzeranno le note vocali e i disegni di tutti i giorni salvati, anche quelli passati, comprese le modifiche e le eliminazioni. Le bozze e i file oltre 5 MiB rimangono qui. Se disattivi l’opzione, le copie salvate restano sui dispositivi.';

  @override
  String get syncAttachmentsLarge => 'File locali oltre 5 MiB';

  @override
  String get syncAttachmentKeep => 'Mantieni allegato';

  @override
  String get syncExcluded =>
      'Le note e le altre voci di «Relazioni», i dati del ciclo, le bozze, i dati sanitari e le impostazioni di sicurezza restano su questo dispositivo. Per le note vocali e i disegni serve un consenso separato.';

  @override
  String get syncWaiting => 'In attesa di sincronizzazione';

  @override
  String get syncSending => 'Invio modifiche…';

  @override
  String get syncOnline => 'Connesso';

  @override
  String get syncRetrying => 'Nuovo tentativo automatico';

  @override
  String get syncLastExchange => 'Ultima sincronizzazione riuscita';

  @override
  String get syncNever => 'Ancora nessuna sincronizzazione';

  @override
  String get syncQueued => 'Di cui sul server';

  @override
  String get syncExpires => 'Prossima scadenza';

  @override
  String get syncNoPackets => 'Coda vuota';

  @override
  String get syncRecovering => 'Nuova verifica';

  @override
  String get syncFailed => 'Sincronizzazione non riuscita';

  @override
  String get syncConnectionError =>
      'Controlla la connessione a Internet e la disponibilità del server.';

  @override
  String get syncLocalError =>
      'Impossibile preparare le modifiche su questo dispositivo.';

  @override
  String get syncNow => 'Sincronizza ora';

  @override
  String get syncServerMissing =>
      'Nessun server di sincronizzazione configurato per questa versione.';

  @override
  String get syncNeedsPeer => 'In attesa di un altro dispositivo';

  @override
  String get syncWaitingDelivery => 'In attesa di conferma della consegna';

  @override
  String get syncReconcileHint =>
      'Il periodo di conservazione è scaduto. Denoti invierà di nuovo le modifiche più recenti.';

  @override
  String get supportTitle => 'Assistenza';

  @override
  String get supportWrite => 'Scrivici';

  @override
  String get supportIntro =>
      'Il team di Denoti riceverà il tuo messaggio in una chat privata di Telegram.';

  @override
  String get supportTopic => 'Argomento';

  @override
  String get supportBug => 'Errore';

  @override
  String get supportIdea => 'Idea';

  @override
  String get supportQuestion => 'Domanda';

  @override
  String get supportMessage => 'Messaggio';

  @override
  String get supportHint => 'Cos’è successo o cosa potremmo migliorare?';

  @override
  String get supportContact => 'Recapito per la risposta';

  @override
  String get supportContactHint => 'Email o @username';

  @override
  String get supportNoContact => 'Senza un recapito non possiamo risponderti.';

  @override
  String get supportInvalidContact =>
      'Inserisci un’email valida o un nome utente Telegram nel formato @username.';

  @override
  String get supportDevice => 'Includi piattaforma e versione dell’app';

  @override
  String get supportPrivacyTitle => 'Cosa inviamo';

  @override
  String get supportScreenshotAdd => 'Aggiungi screenshot';

  @override
  String get supportScreenshot => 'Screenshot';

  @override
  String get supportScreenshotPreview => 'Vedi screenshot';

  @override
  String get supportScreenshotRemove => 'Rimuovi screenshot';

  @override
  String get supportScreenshotError =>
      'Impossibile aprire l’immagine. Scegline un’altra.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Con uno screenshot puoi inviare fino a $limit caratteri. Accorcia il testo o rimuovi lo screenshot.';
  }

  @override
  String get supportPrivacy =>
      'Viene allegato solo lo screenshot che scegli. Nascondi password e codici di accesso. Le voci del diario e i registri degli errori non vengono aggiunti automaticamente.';

  @override
  String get supportSend => 'Invia';

  @override
  String get supportSending => 'Invio in corso…';

  @override
  String get supportSent => 'Messaggio consegnato';

  @override
  String get supportThanks => 'Grazie per aiutarci a migliorare Denoti!';

  @override
  String get supportNew => 'Nuovo messaggio';

  @override
  String get supportOffline => 'Nessuna connessione';

  @override
  String get supportDraftSaved => 'Bozza salvata su questo dispositivo.';

  @override
  String get supportDraftError =>
      'Impossibile salvare la bozza su questo dispositivo.';

  @override
  String get supportUnknown => 'In attesa di conferma';

  @override
  String get supportUnknownDetail =>
      'Non sappiamo ancora se il messaggio è arrivato. Controlla lo stato per non inviarlo due volte.';

  @override
  String get supportCheck => 'Controlla lo stato';

  @override
  String get supportLimited => 'Troppe richieste. Riprova tra un minuto.';

  @override
  String get supportDailyLimit =>
      'Da questa rete puoi inviare fino a 5 richieste in 24 ore. Riprova più tardi.';

  @override
  String get supportUnavailable => 'Invio non riuscito. Riprova più tardi.';

  @override
  String get supportInvalid => 'Controlla il messaggio e il recapito.';

  @override
  String get supportRetry => 'Invia di nuovo';

  @override
  String get supportNumber => 'Numero richiesta';

  @override
  String get supportReply => 'Ti risponderemo al recapito indicato.';

  @override
  String get supportTeam => 'Team Denoti';

  @override
  String get supportExplain =>
      'Descrivi il problema o condividi un’idea. Non serve un abbonamento.';

  @override
  String get supportRequired => 'Obbligatorio';

  @override
  String get supportSyncTitle => 'Se non vedi le modifiche';

  @override
  String get supportSyncOnline =>
      'Collega entrambi i dispositivi a Internet e apri Denoti su ciascuno.';

  @override
  String get supportSyncAccount =>
      'Assicurati di usare lo stesso profilo Denoti su entrambi.';

  @override
  String get supportSyncTrust =>
      'Verifica che entrambi i dispositivi siano attendibili e che la sincronizzazione dei dati desiderati sia attiva.';

  @override
  String get supportMine => 'La mia richiesta';

  @override
  String get supportNotProvided => 'Non indicato';

  @override
  String get supportCheckInfo =>
      'Il controllo dello stato non crea una nuova richiesta.';

  @override
  String get supportChecking => 'Verifica in corso…';

  @override
  String get analyticsTitle => 'Analisi tecnica';

  @override
  String get analyticsLocal =>
      'Denoti calcola le statistiche del diario su questo dispositivo.';

  @override
  String get analyticsReport =>
      'Con il tuo consenso, il server di sincronizzazione di Denoti riceve solo la versione dell’app, la piattaforma e la categoria dell’esito della sincronizzazione. I rapporti non contengono voci del diario né identificativi.';

  @override
  String get analyticsRetention =>
      'Il server tiene in memoria solo i conteggi aggregati e li azzera ogni giorno alle 00:00 UTC.';

  @override
  String get analyticsToggle => 'Invia rapporti tecnici';

  @override
  String get analyticsChoice =>
      'Puoi disattivare i rapporti qui in qualsiasi momento. La sincronizzazione continuerà a funzionare.';

  @override
  String get analyticsUnavailable =>
      'In questa versione il server di sincronizzazione non è configurato. I rapporti non vengono inviati.';

  @override
  String get planColor => 'Colore attività';

  @override
  String get colorAuto => 'Automatico';

  @override
  String get colorAccent => 'Colore di accento';

  @override
  String get colorLavender => 'Lavanda';

  @override
  String get colorBlue => 'Blu';

  @override
  String get colorMint => 'Menta';

  @override
  String get colorGold => 'Oro';

  @override
  String get colorPink => 'Rosa';

  @override
  String get backupTitle => 'Backup crittografato';

  @override
  String get backupAutomatic => 'Backup automatici';

  @override
  String get backupAutomaticHint =>
      'Denoti salva un backup separato su questo dispositivo 5 minuti dopo l’ultima modifica.';

  @override
  String get backupAutomaticUnlock =>
      'Crea o verifica un backup manuale per consentire a Denoti di salvare la chiave nel portachiavi di questo dispositivo.';

  @override
  String get backupAutomaticActive =>
      'I backup riprendono automaticamente quando sblocchi o riavvii l’app.';

  @override
  String get backupAutomaticKeyError =>
      'Impossibile accedere alla chiave del backup nel portachiavi. Verifica di nuovo il backup manuale.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'I backup automatici sono disattivati. Sblocca il portachiavi per rimuovere la chiave salvata.';

  @override
  String get backupAutomaticKeyPending => 'Verifica del portachiavi…';

  @override
  String get backupAutomaticFailed =>
      'Impossibile aggiornare il backup automatico.';

  @override
  String get backupAutomaticExport => 'Salva backup automatico…';

  @override
  String get backupAutomaticLatest => 'Ultimo backup su questo dispositivo';

  @override
  String get backupFolderLatest => 'Ultimo salvataggio nella cartella';

  @override
  String get backupTimeUnknown => 'Ancora nessun dato';

  @override
  String get backupFolder => 'Cartella per il backup aggiuntivo';

  @override
  String get backupFolderHint =>
      'Denoti conserva gli ultimi 7 backup cifrati di questo dispositivo nella cartella che scegli in locale o su iCloud Drive.';

  @override
  String get backupFolderChoose => 'Scegli cartella…';

  @override
  String get backupFolderChange => 'Cambia cartella…';

  @override
  String get backupFolderRemove => 'Smetti di usare la cartella';

  @override
  String get backupFolderError =>
      'Cartella non disponibile. Verifica i permessi o scegline un’altra.';

  @override
  String get backupFolderWriteError =>
      'La copia locale è al sicuro. Non è stato possibile salvare la copia aggiuntiva.';

  @override
  String get backupFolderLocal => 'Solo su questo dispositivo';

  @override
  String get backupAutomaticReadError =>
      'Impossibile caricare questa preferenza.';

  @override
  String get backupAutomaticError =>
      'Impossibile salvare la preferenza. Riprova.';

  @override
  String get backupIntro =>
      'Il backup include le annotazioni del diario, le note vocali e i disegni. Puoi crearlo e verificarlo senza accedere al tuo account.';

  @override
  String get backupPasswordHint =>
      'Usa una password diversa di almeno 12 caratteri. Conservala in un luogo sicuro. Denoti non potrà recuperarla.';

  @override
  String get backupCreate => 'Crea e verifica';

  @override
  String get backupReplace => 'Sostituisci backup';

  @override
  String get backupReplacePrompt =>
      'Sostituire il backup precedente dopo aver verificato quello nuovo?';

  @override
  String get backupVerify => 'Prova il ripristino';

  @override
  String get backupSuccess =>
      'Ripristino verificato. Le annotazioni del diario sono rimaste invariate.';

  @override
  String get backupCreateError =>
      'Impossibile creare e verificare il backup. Controlla lo spazio disponibile e riprova.';

  @override
  String get backupVerifyError =>
      'Controlla la password. Il backup potrebbe essere danneggiato o non disponibile.';

  @override
  String get backupReadError =>
      'Impossibile verificare la presenza di un backup.';

  @override
  String get backupTooLarge =>
      'Il diario è troppo grande per il backup su questo dispositivo.';

  @override
  String get backupExport => 'Salva file…';

  @override
  String get backupExportHint =>
      'Il file conterrà i dati così com’erano al momento della creazione del backup. Per aprirlo ti servirà la password di quel backup.';

  @override
  String get backupExportSuccess => 'File crittografato salvato.';

  @override
  String get backupExportError =>
      'Impossibile salvare il file. Controlla lo spazio disponibile o scegli un’altra cartella.';

  @override
  String get backupExportStale =>
      'Il backup locale è cambiato o non è disponibile. Aggiorna i dati e riprova.';

  @override
  String get backupImport => 'Ripristina da file…';

  @override
  String get backupImportHint =>
      'Inserisci la password del backup selezionato per verificarlo senza modificare il diario.';

  @override
  String get backupImportCheck => 'Verifica file';

  @override
  String get backupImportPreview => 'Anteprima';

  @override
  String get backupImportDate => 'Data di modifica del file';

  @override
  String get backupImportAttachments => 'Allegati';

  @override
  String get backupImportWarning =>
      'Il ripristino sostituirà il diario attuale con i dati del backup. Le modifiche non incluse nel backup andranno perse.';

  @override
  String get backupImportReadError =>
      'Impossibile aprire il file. Scegli un backup in formato .denoti a cui hai accesso.';

  @override
  String get backupImportIncompatible =>
      'Questa versione di Denoti non supporta il formato o la struttura dei dati di questo backup.';

  @override
  String get backupImportTooLarge =>
      'Il file supera le dimensioni massime consentite per un backup.';

  @override
  String get backupRestore => 'Ripristina diario…';

  @override
  String get backupRestoreConfirm => 'Sostituisci diario';

  @override
  String get backupRestoreHint =>
      'Inserisci di nuovo la password di questo backup per confermare la sostituzione. La sincronizzazione verrà disattivata su questo dispositivo. In caso di errore, i dati attuali verranno conservati.';

  @override
  String get backupRestoreProgress => 'Ripristino del diario…';

  @override
  String get backupRestoreSuccess =>
      'Diario ripristinato. La sincronizzazione è disattivata su questo dispositivo.';

  @override
  String get backupRestoreError =>
      'Impossibile ripristinare il diario. I dati attuali sono rimasti intatti.';

  @override
  String get backupRestorePasswordError =>
      'La password del backup non è corretta. Riprova.';

  @override
  String get backupRestoreWarning =>
      'Le modifiche non inviate verranno rimosse dalla coda. Le voci ripristinate rimarranno su questo dispositivo finché non riattiverai la sincronizzazione.';

  @override
  String get backupRestoreAlarms =>
      'Le sveglie ripristinate verranno messe in pausa.';

  @override
  String get start => 'Inizia';

  @override
  String get storage => 'Archiviazione dei dati';

  @override
  String get close => 'Chiudi';

  @override
  String get macFree => 'Sul Mac · Gratis';

  @override
  String get phoneFree => 'Sul telefono · Gratis';

  @override
  String get offline =>
      'Puoi scrivere offline. Le tue pagine vengono salvate su questo dispositivo.';

  @override
  String get comingPrice => 'In arrivo · 5 USD al mese';

  @override
  String get planDetails =>
      'L’abbonamento servirà solo per sincronizzare il diario tra dispositivi.';

  @override
  String get goJournal => 'Apri il diario';

  @override
  String get day => 'Giorno';

  @override
  String get calendar => 'Calendario';

  @override
  String get plans => 'Piani';

  @override
  String get tasks => 'Attività';

  @override
  String get reminders => 'Promemoria';

  @override
  String get alarms => 'Sveglie';

  @override
  String get alarm => 'Sveglia';

  @override
  String get alarmAdd => 'Aggiungi sveglia';

  @override
  String get alarmNew => 'Nuova sveglia';

  @override
  String get alarmEdit => 'Modifica sveglia';

  @override
  String get alarmDelete => 'Elimina sveglia';

  @override
  String get alarmRemoveHint =>
      'La sveglia verrà eliminata insieme all’eventuale avviso posticipato.';

  @override
  String get alarmName => 'Nome della sveglia';

  @override
  String get alarmWake => 'Sveglia mattutina';

  @override
  String get alarmNext => 'Prossima sveglia';

  @override
  String get alarmEmpty => 'Non hai ancora sveglie';

  @override
  String get alarmNoNext => 'Nessuna sveglia programmata';

  @override
  String get alarmSnooze => 'Posticipa di 10 min';

  @override
  String get alarmStop => 'Interrompi';

  @override
  String get alarmSnoozed => 'Posticipata';

  @override
  String get alarmRinging => 'È ora';

  @override
  String get alarmTest => 'Prova suono';

  @override
  String get alarmPermission => 'Consenti sveglie';

  @override
  String get alarmDenied =>
      'Le sveglie sono disattivate nelle impostazioni di sistema. La programmazione è salvata.';

  @override
  String get alarmFallback =>
      'Su questo dispositivo sono disponibili solo i normali promemoria. Il suono dipende dalle impostazioni delle notifiche e della modalità Full immersion.';

  @override
  String get alarmLimit =>
      'Non è stato possibile programmare alcune sveglie. Disattiva quelle che non usi o riduci il periodo di ripetizione.';

  @override
  String get alarmPast => 'Scegli un orario futuro o modifica la ripetizione.';

  @override
  String get alarmDevice => 'Dispositivo della sveglia';

  @override
  String get alarmDeviceHint =>
      'Apri Denoti sul dispositivo scelto per ricevere la programmazione e consentire le sveglie.';

  @override
  String get alarmSignal => 'Ora della sveglia';

  @override
  String get alarmEnabled => 'Attiva';

  @override
  String get alarmDisabled => 'Disattivata';

  @override
  String get alarmUnavailable =>
      'Impossibile impostare la sveglia. Controlla le autorizzazioni e riprova.';

  @override
  String get alarmHorizon =>
      'Per le ripetizioni complesse, Denoti imposta in anticipo le prossime sveglie. Apri regolarmente l’app per programmare le successive.';

  @override
  String get alarmUsage =>
      'Denoti usa le sveglie per avvisarti all’ora che hai scelto, anche con lo schermo bloccato.';

  @override
  String get alarmPreview => 'Anteprima';

  @override
  String get alarmCancelSnooze => 'Annulla il posticipo';

  @override
  String get alarmCheck => 'Anteprima della sveglia';

  @override
  String get alarmMacNotice =>
      'Il Mac usa le notifiche. Il suono dipende dalle impostazioni delle notifiche e dalla modalità Full immersion. Se il Mac è in stop, l’avviso potrebbe non suonare.';

  @override
  String get alarmHaptics => 'Vibrazione';

  @override
  String get alarmHapticsSystem => 'Gestita da iOS';

  @override
  String get alarmTrial => 'Avviso di prova';

  @override
  String get alarmTrialAction => 'Programma un avviso di prova';

  @override
  String get alarmTrialHint =>
      'Salva per programmare un solo avviso reale. Può suonare anche in modalità Silenzioso.';

  @override
  String get alarmTrialFallback =>
      'Salva per programmare una sola notifica di prova.';

  @override
  String get alarmSoundFallback =>
      'Suono non disponibile. Verrà usato il suono di sistema.';

  @override
  String get newReminder => 'Nuovo promemoria';

  @override
  String get editReminder => 'Modifica promemoria';

  @override
  String get addReminder => 'Aggiungi promemoria';

  @override
  String get createReminder => 'Crea promemoria';

  @override
  String get deleteReminder => 'Elimina promemoria';

  @override
  String get deleteReminderHint =>
      'Questo promemoria e tutte le sue notifiche future verranno eliminati.';

  @override
  String get reminderText => 'Testo del promemoria';

  @override
  String get reminderPlaceholder => 'Ad esempio, annaffiare le piante';

  @override
  String get reminderTimes => 'Orari delle notifiche';

  @override
  String get reminderTimeHint =>
      'Fino a tre volte al giorno. Ogni notifica viene conteggiata separatamente.';

  @override
  String get addTime => 'Aggiungi orario';

  @override
  String get removeTime => 'Rimuovi orario';

  @override
  String get duplicateTime => 'Questo orario è già selezionato';

  @override
  String get noReminderTimes =>
      'Tutti gli orari sono già passati. Cambia l’ora o la data.';

  @override
  String get activeReminders => 'Attivi';

  @override
  String get taskReminders => 'Promemoria delle attività';

  @override
  String get noReminders => 'Ancora nessun promemoria';

  @override
  String get noRemindersHint =>
      'Scegli i giorni e gli orari in cui vuoi ricevere le notifiche.';

  @override
  String get pauseReminder => 'Metti in pausa';

  @override
  String get resumeReminder => 'Riprendi';

  @override
  String get paused => 'In pausa';

  @override
  String get active => 'Attivo';

  @override
  String get ended => 'Terminato';

  @override
  String get nextAlert => 'Prossima notifica';

  @override
  String get alertSound => 'Suono';

  @override
  String get alertSounds => 'Suoni delle notifiche';

  @override
  String get alerts => 'Notifiche';

  @override
  String get alertOff => 'Nessuna notifica';

  @override
  String get alertAtStart => 'All’inizio';

  @override
  String get alertBefore => 'Prima dell’inizio';

  @override
  String get alertDenied =>
      'Le notifiche sono disattivate. Autorizzale nelle impostazioni di sistema.';

  @override
  String get alertFailed => 'Impossibile aggiornare le notifiche. Riprova.';

  @override
  String get enableAlerts => 'Attiva notifiche';

  @override
  String get alertEnabled => 'Notifiche autorizzate';

  @override
  String get alertHorizon =>
      'Denoti programma fino a 60 notifiche future. Apri l’app per aggiornare la programmazione.';

  @override
  String get soundSystem => 'Suono di sistema';

  @override
  String get soundSilent => 'Silenzioso';

  @override
  String get soundInherit => 'Predefinito';

  @override
  String get soundDew => 'Goccia';

  @override
  String get soundOrbit => 'Note delicate';

  @override
  String get soundChime => 'Campanello';

  @override
  String get soundTide => 'Marea';

  @override
  String get soundAdd => 'Importa suono';

  @override
  String get soundBuiltIn => 'Suoni integrati';

  @override
  String get soundCustom => 'I miei suoni';

  @override
  String get soundPreview => 'Ascolta';

  @override
  String get soundRemove => 'Elimina suono';

  @override
  String get soundRemoveHint =>
      'Al posto di questo suono verrà usato quello predefinito.';

  @override
  String get soundInvalid =>
      'Impossibile aprire il suono. Scegli un altro file audio.';

  @override
  String get soundLimit =>
      'Scegli un file audio di durata inferiore a 30 secondi.';

  @override
  String get soundGroups => 'Tipi di notifiche';

  @override
  String get soundAreaHint =>
      'Il suono dell’ambito ha la precedenza su quello del gruppo. Puoi scegliere un suono anche per un singolo promemoria.';

  @override
  String get soundImportHint =>
      'L’audio deve durare meno di 30 secondi. Il file resta su questo dispositivo.';

  @override
  String get reminderLabel => 'Promemoria';

  @override
  String get planAdd => 'Aggiungi attività';

  @override
  String get planNew => 'Nuova attività';

  @override
  String get planCreate => 'Crea attività';

  @override
  String get planNameHint => 'Ad esempio, una passeggiata lungo il fiume';

  @override
  String get planEdit => 'Modifica attività';

  @override
  String get planRemove => 'Elimina attività';

  @override
  String get planRemoveConfirm => 'Eliminare l’attività?';

  @override
  String get planOnlyThis => 'Solo questa attività';

  @override
  String get planFollowing => 'Questa e le successive';

  @override
  String get planOnce => 'Una volta';

  @override
  String get planDaily => 'Ogni giorno';

  @override
  String get planWeekly => 'Scegli i giorni';

  @override
  String get planWeekdays => 'Da lunedì a venerdì';

  @override
  String get planRepeat => 'Ripetizione';

  @override
  String get planChooseDays => 'Scegli almeno un giorno della settimana';

  @override
  String get planNoArea => 'Nessun ambito';

  @override
  String get planDate => 'Data';

  @override
  String get planTime => 'Ora';

  @override
  String get planPending => 'Da fare';

  @override
  String get planCompleted => 'Completate';

  @override
  String get planEmpty => 'Nessuna attività in programma per questo giorno';

  @override
  String get planNext => 'Prossima ricorrenza';

  @override
  String get planPrevWeek => 'Settimana precedente';

  @override
  String get planNextWeek => 'Settimana successiva';

  @override
  String get planError => 'Impossibile salvare le modifiche. Riprova.';

  @override
  String get planUndo => 'Segna come da fare';

  @override
  String get planCheck => 'Segna come completata';

  @override
  String get planAllDone => 'Tutte le attività completate';

  @override
  String get planOnceHint =>
      'Una volta completata, l’attività non si ripeterà.';

  @override
  String get planDailyHint => 'L’attività apparirà ogni giorno.';

  @override
  String get planScope => 'Cosa vuoi modificare?';

  @override
  String get planSeriesHint => 'I giorni precedenti resteranno invariati.';

  @override
  String get repeatNone => 'Non ripetere';

  @override
  String get repeatWeekends => 'Nel fine settimana';

  @override
  String get repeatWeekly => 'Ogni settimana';

  @override
  String get repeatMonthly => 'Ogni mese';

  @override
  String get repeatYearly => 'Ogni anno';

  @override
  String get repeatCustom => 'Programmazione personalizzata';

  @override
  String get repeatCustomHint =>
      'Intervallo, giorni della settimana o del mese';

  @override
  String get repeatApply => 'Applica';

  @override
  String get repeatEnd => 'Fine';

  @override
  String get repeatNever => 'Mai';

  @override
  String get repeatUnlimited => 'Senza data di fine';

  @override
  String get repeatUntil => 'In una data';

  @override
  String get repeatCount => 'Dopo un numero di ripetizioni';

  @override
  String get repeatCountHint => 'Ogni ripetizione viene contata separatamente.';

  @override
  String get repeatInclusive => 'Questa data è inclusa';

  @override
  String get repeatEndTitle => 'Quando terminano le ripetizioni?';

  @override
  String get repeatDays => 'Giorni';

  @override
  String get repeatWeeks => 'Settimane';

  @override
  String get repeatMonths => 'Mesi';

  @override
  String get repeatYears => 'Anni';

  @override
  String get repeatDayUnit => 'g';

  @override
  String get repeatWeekUnit => 'sett.';

  @override
  String get repeatMonthUnit => 'm.';

  @override
  String get repeatYearUnit => 'a.';

  @override
  String get repeatEvery => 'Ripeti ogni';

  @override
  String get repeatOnDays => 'Giorni della settimana';

  @override
  String get repeatByDate => 'Per data';

  @override
  String get repeatByWeekday => 'Per giorno della settimana';

  @override
  String get repeatOrdinal => 'Settimana del mese';

  @override
  String get repeatFirst => 'Primo';

  @override
  String get repeatSecond => 'Secondo';

  @override
  String get repeatThird => 'Terzo';

  @override
  String get repeatFourth => 'Quarto';

  @override
  String get repeatLast => 'Ultimo';

  @override
  String get repeatDayOfMonth => 'Giorno del mese';

  @override
  String get repeatSchedule => 'Programmazione';

  @override
  String get repeatNoDates =>
      'Nessuna data corrisponde. Modifica la ripetizione o la data di fine.';

  @override
  String get repeatMonday => 'La settimana inizia di lunedì.';

  @override
  String get repeatUpcoming => 'Prossime date';

  @override
  String get repeatShortMonth =>
      'Se il giorno scelto non esiste, l’attività cade l’ultimo giorno del mese. Per le ripetizioni successive resta valido il giorno scelto.';

  @override
  String repeatEveryDays(String value) {
    return 'Ogni $value giorni';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Ogni $value settimane';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Ogni $value mesi';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Ogni $value anni';
  }

  @override
  String repeatOnDate(String value) {
    return 'Giorno $value';
  }

  @override
  String repeatUpTo(String value) {
    return 'Fino al $value incluso';
  }

  @override
  String repeatAfter(String value) {
    return 'Dopo $value rip.';
  }

  @override
  String get stats => 'Statistiche';

  @override
  String get apps => 'App';

  @override
  String get usageDevices => 'Per dispositivo';

  @override
  String get usagePhone => 'Telefono';

  @override
  String get usageComputer => 'Computer';

  @override
  String get usageSum => 'Tempo totale sui dispositivi';

  @override
  String get usageSumHint =>
      'Se usi più dispositivi insieme, il tempo viene conteggiato separatamente. I limiti si applicano a ciascun dispositivo.';

  @override
  String get usageShare => 'Condividi i totali giornalieri';

  @override
  String get usageShareHint =>
      'Condividi solo il tempo giornaliero e il tipo di dispositivo, senza i nomi delle app. Se disattivi la condivisione, i totali verranno rimossi alla prossima sincronizzazione.';

  @override
  String get usageManual => 'Inserisci il totale del giorno';

  @override
  String get usageManualSource => 'Inserito manualmente';

  @override
  String get usageAppleHint =>
      'Apple mostra il tempo di utilizzo solo nel resoconto di sistema. Per vedere il tempo dell’iPhone sul computer, inserisci a mano il totale del giorno.';

  @override
  String get usageWaiting =>
      'Attiva la condivisione dei totali su entrambi i dispositivi.';

  @override
  String get usageNoSource =>
      'Il dispositivo non ha inviato dati per questo periodo.';

  @override
  String get usageUpdated => 'Aggiornato';

  @override
  String get usageInvalid => 'Inserisci una durata tra 0 e 24 ore.';

  @override
  String get usageNotConnected =>
      'Per condividere i totali, attiva la sincronizzazione Denoti su entrambi i dispositivi.';

  @override
  String get usageUpgrade =>
      'Il server ed entrambi i dispositivi devono supportare la condivisione dei totali.';

  @override
  String get usagePartial => 'Sono inclusi solo i giorni con dati.';

  @override
  String get usageClear => 'Rimuovi il totale del giorno';

  @override
  String get usageDeviceLocal => 'Questo dispositivo';

  @override
  String get usageAutomatic => 'Automatico';

  @override
  String get usageOff => 'Monitoraggio del tempo disattivato';

  @override
  String get appTimeTitle => 'Tempo nelle app';

  @override
  String get appTimeEmpty => 'Nessun dato per questo periodo';

  @override
  String get appTimeUnavailable =>
      'Il monitoraggio automatico non è disponibile in questa versione.';

  @override
  String get appTimePermission => 'Consentire il monitoraggio del tempo?';

  @override
  String get appTimeConsent =>
      'Consenti a Denoti di accedere a Tempo di utilizzo. Puoi revocare il permesso nelle impostazioni di sistema.';

  @override
  String get appTimeAndroidConsent =>
      'Nelle impostazioni di Android, consenti a Denoti di accedere alle statistiche di utilizzo. I dati di ogni app restano su questo dispositivo. Il totale giornaliero viene condiviso solo con il tuo consenso.';

  @override
  String get appTimeAndroidSettings => 'Apri impostazioni';

  @override
  String get appTimeAndroidAlerts =>
      'L’app resta disponibile. Android potrebbe consegnare le notifiche in ritardo.';

  @override
  String get appTimeAndroidTask =>
      'Il resoconto include tutto il tempo trascorso nell’app. Il timer dell’attività funziona separatamente.';

  @override
  String get appTimeAllow => 'Consenti accesso';

  @override
  String get appTimeDenied =>
      'L’accesso a Tempo di utilizzo è disattivato. Controlla le impostazioni di sistema.';

  @override
  String get appTimeCheck => 'Verifica accesso';

  @override
  String get appTimeAppleGuide =>
      'In Impostazioni, apri Tempo di utilizzo e attiva Attività app e siti web. Il sistema registra il tempo anche quando Denoti è chiusa.';

  @override
  String get appTimePrivacy => 'Denoti non legge il contenuto dello schermo.';

  @override
  String get appTimeTracking => 'Monitoraggio del tempo';

  @override
  String get appTimeTrackingHint =>
      'Se attivi questa opzione, Denoti registra il tempo trascorso nell’app attiva mentre Denoti è in esecuzione. I dati di ogni app restano su questo dispositivo. Il totale giornaliero viene condiviso solo con il tuo consenso.';

  @override
  String get appTimeDesktopHint =>
      'Mentre è in esecuzione, Denoti registra il tempo trascorso nell’app attiva. I dati di ogni app restano su questo dispositivo. Il totale giornaliero viene condiviso solo con il tuo consenso.';

  @override
  String get appTimeWayland =>
      'Denoti non può identificare l’app attiva in questa sessione Wayland. Puoi usare il timer di un’attività o passare a una sessione X11.';

  @override
  String get appTimeIdle =>
      'La registrazione del tempo va in pausa dopo 5 minuti di inattività.';

  @override
  String get appTimeWaiting =>
      'Usa un’altra app per qualche secondo, poi torna qui.';

  @override
  String get appTimeError =>
      'Impossibile aggiornare il monitoraggio del tempo. Riprova.';

  @override
  String get appTimeManual =>
      'Per registrare il tempo manualmente, avvia il timer di un’attività.';

  @override
  String get appTimeTasks => 'Vai alle attività';

  @override
  String get appTimeLink => 'Collega al diario';

  @override
  String get appTimeByArea => 'Per ambito';

  @override
  String get appTimeUnlinked => 'Senza collegamento';

  @override
  String get appTimeAutomatic =>
      'Tutto il tempo trascorso nell’app viene attribuito all’ambito scelto.';

  @override
  String get appTimeDuringTask =>
      'Si conta solo il tempo trascorso nell’app mentre è in funzione il timer dell’attività scelta o di una delle sue sottoattività. Il timer resta invariato.';

  @override
  String get appTimeSelectApps => 'Scegli app';

  @override
  String get appTimeFilterHint =>
      'Scegli le singole app senza includere categorie o siti web. Il report mostra il tempo di utilizzo totale delle app separatamente dal tempo misurato dal timer.';

  @override
  String get appTimeNoTask => 'Nessuna attività';

  @override
  String get appTimeLinkError =>
      'Impossibile modificare il collegamento. Riprova.';

  @override
  String get appTimeAllApps => 'Tutte le app';

  @override
  String get appRules => 'Regole condivise';

  @override
  String get appRuleName => 'Nome della regola';

  @override
  String get appRuleCreate => 'Crea regola condivisa';

  @override
  String get appRuleUse => 'Applica regola';

  @override
  String get appRulesHint =>
      'Il nome della regola, il limite di tempo, i promemoria e il collegamento al diario si sincronizzano tra i dispositivi verificati. Scegli l’app separatamente su ogni dispositivo. Il tempo di utilizzo e le impostazioni di blocco restano sul singolo dispositivo.';

  @override
  String get appRuleStop => 'Scollega app';

  @override
  String get appRuleStopHint =>
      'Le impostazioni attuali resteranno su questo dispositivo.';

  @override
  String get appRuleDelete => 'Eliminare la regola da tutti i dispositivi?';

  @override
  String get appRulePending => 'Rivedi modifiche';

  @override
  String get appRulesUpdate =>
      'Per condividere le regole, aggiorna Denoti su entrambi i dispositivi e sul server.';

  @override
  String get appRulesOffline =>
      'Attiva la sincronizzazione del diario per condividere le regole.';

  @override
  String get appRulePrivate =>
      'Questo collegamento non può essere condiviso con altri dispositivi.';

  @override
  String get appLimits => 'Limiti di tempo';

  @override
  String get appLimit => 'Limite di tempo';

  @override
  String get appLimitAdd => 'Aggiungi limite';

  @override
  String get appLimitRemove => 'Rimuovi limite';

  @override
  String get appLimitDaily => 'Al giorno';

  @override
  String get appLimitWeekly => 'A settimana';

  @override
  String get appLimitMonthly => 'Al mese';

  @override
  String get appLimitCustom => 'Periodo personalizzato';

  @override
  String get appLimitGoal => 'Obiettivo del periodo';

  @override
  String get appLimitLeft => 'Tempo rimanente';

  @override
  String get appLimitReached => 'Limite raggiunto';

  @override
  String get appLimitOver => 'Tempo in eccesso';

  @override
  String get appLimitUpcoming => 'Non ancora iniziato';

  @override
  String get appLimitEnded => 'Periodo terminato';

  @override
  String get appLimitUsed => 'Tempo utilizzato';

  @override
  String get appLimitHint =>
      'Il limite mostra quanto tempo hai trascorso nell’app durante il periodo scelto. L’app resta disponibile.';

  @override
  String get appLimitSelect =>
      'Scegli una sola app senza selezionare categorie o siti web.';

  @override
  String get appLimitError => 'Impossibile aggiornare i limiti. Riprova.';

  @override
  String get appLimitMax => 'Massimo';

  @override
  String get appLimitAtEnd => 'Al raggiungimento del limite';

  @override
  String get appLimitNotifyHint =>
      'Ti avviseremo allo scadere del tempo. Puoi anche ricevere un avviso in anticipo.';

  @override
  String appLimitWarning(int minutes) {
    return 'Mancano $minutes min al raggiungimento del limite.';
  }

  @override
  String get appLimitRestrict => 'Limita l’accesso';

  @override
  String get appLimitRestricted => 'Accesso limitato';

  @override
  String appLimitRestore(String date) {
    return 'Potrai usare di nuovo l’app il $date alle 00:00.';
  }

  @override
  String get appLimitRestrictHint =>
      'Allo scadere del tempo, Tempo di utilizzo bloccherà l’accesso all’app.';

  @override
  String get appLimitAlertsOnly => 'Solo notifiche';

  @override
  String get appLimitRestrictError =>
      'Impossibile impostare la restrizione. Verifica l’accesso a Tempo di utilizzo e riprova.';

  @override
  String get appLimitGoalHint =>
      'Per periodi superiori a 7 giorni, questo dispositivo mostra solo il tempo di utilizzo, senza inviare notifiche né bloccare l’app.';

  @override
  String get appLimitMonitorError =>
      'Impossibile attivare le notifiche per questo limite. Prova a disattivare un altro limite o a cambiare il periodo.';

  @override
  String get settings => 'Impostazioni';

  @override
  String get settingsJournal => 'Il mio diario';

  @override
  String get settingsData => 'I miei dati';

  @override
  String get settingsOffline => 'Funziona offline';

  @override
  String get settingsOn => 'Attivo';

  @override
  String get settingsOff => 'Disattivato';

  @override
  String get settingsVisibleAreas => 'Nel diario';

  @override
  String get settingsCustomSounds => 'Suoni modificati';

  @override
  String get settingsSystemSounds => 'Suoni di sistema';

  @override
  String get settingsSync => 'Sincronizzazione';

  @override
  String get settingsSoon => 'In arrivo';

  @override
  String get settingsFree => 'Gratis';

  @override
  String get settingsNow => 'Ora';

  @override
  String get settingsPrice => '5 USD al mese';

  @override
  String get settingsPhone => 'Sul telefono';

  @override
  String get settingsMac => 'Sul Mac';

  @override
  String get settingsSyncInfo =>
      'Quando apri Denoti, ricevi automaticamente le modifiche anche se l’altro dispositivo è offline.';

  @override
  String get protectTitle => 'Protezione dell’app';

  @override
  String get protectEnabled => 'Diario protetto';

  @override
  String get protectDisabled => 'Accesso senza password';

  @override
  String get protectIntro =>
      'Crea una password per consentire solo a te di aprire il diario su questo dispositivo.';

  @override
  String get protectLocal => 'La password vale per questo dispositivo.';

  @override
  String get protectUnlocking => 'Sblocco';

  @override
  String get protectAppPassword => 'Password dell’app';

  @override
  String get protectPassword => 'Password';

  @override
  String get protectCreate => 'Crea una password';

  @override
  String get protectChange => 'Cambia password';

  @override
  String get protectDisable => 'Disattiva protezione';

  @override
  String get protectDisableHint =>
      'Se disattivi la protezione, il diario si aprirà senza password.';

  @override
  String get protectBioHint => 'Al posto della password';

  @override
  String get protectBioUnavailable =>
      'Biometria non disponibile. Usa la password.';

  @override
  String get protectBioReason => 'Conferma l’accesso al tuo diario Denoti.';

  @override
  String get protectConfirm => 'Conferma l’accesso';

  @override
  String get protectAuto => 'Blocco automatico';

  @override
  String get protectWhen => 'Quando bloccare il diario dopo che esci dall’app?';

  @override
  String get protectNow => 'Subito';

  @override
  String get protectOne => 'Dopo 1 minuto';

  @override
  String get protectFive => 'Dopo 5 minuti';

  @override
  String get protectLock => 'Blocca ora';

  @override
  String get protectNew => 'Nuova password';

  @override
  String get protectHeading => 'Password del diario';

  @override
  String get protectCurrent => 'Password attuale';

  @override
  String get protectRepeat => 'Ripeti la password';

  @override
  String get protectMinimum => 'Almeno 8 caratteri';

  @override
  String get protectMatches => 'Le password corrispondono';

  @override
  String get protectMismatch => 'Le password non corrispondono';

  @override
  String get protectSave => 'Salva password';

  @override
  String get protectSaved => 'Password salvata';

  @override
  String get protectChanged => 'Password modificata';

  @override
  String get protectNext => 'Al prossimo accesso, inserisci la nuova password.';

  @override
  String get protectCheck => 'Prova il blocco';

  @override
  String get protectCheckHint =>
      'Blocca il diario ora per vedere la schermata di accesso.';

  @override
  String get protectLocked => 'Diario bloccato';

  @override
  String get protectEnter => 'Inserisci la password dell’app.';

  @override
  String get protectOpen => 'Apri il diario';

  @override
  String get protectInvalid => 'Password errata. Riprova.';

  @override
  String get protectWait =>
      'Troppi tentativi. Attendi qualche minuto o recupera l’accesso.';

  @override
  String get protectForgot => 'Hai dimenticato la password?';

  @override
  String get protectRecover => 'Recupera l’accesso';

  @override
  String get protectRecoveryHint =>
      'Puoi reimpostare la password confermando la tua identità su questo dispositivo. Chiunque conosca il codice o la password del dispositivo può farlo.';

  @override
  String get protectRecoveryReason =>
      'Conferma la tua identità per reimpostare la password di Denoti.';

  @override
  String get protectRecoveryFailed =>
      'Impossibile confermare la tua identità. Controlla le impostazioni di sicurezza del dispositivo.';

  @override
  String get protectError =>
      'Impossibile verificare le impostazioni di protezione. Riprova.';

  @override
  String get protectShow => 'Mostra password';

  @override
  String get protectHide => 'Nascondi password';

  @override
  String get protectBiometrics => 'Biometria';

  @override
  String protectBiometricLogin(String method) {
    return 'Sblocca con $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Inserisci la password dell’app o usa $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'Al prossimo accesso, inserisci la nuova password o usa $method.';
  }

  @override
  String get myDay => 'La mia giornata';

  @override
  String get today => 'Oggi';

  @override
  String get yesterday => 'Ieri';

  @override
  String get moodTitle => 'Com’è andata la giornata?';

  @override
  String get mood1 => 'Malissimo';

  @override
  String get mood2 => 'Male';

  @override
  String get mood3 => 'Così così';

  @override
  String get mood4 => 'Bene';

  @override
  String get mood5 => 'Benissimo';

  @override
  String get note => 'La mia nota';

  @override
  String get noteHint => 'Cosa ti ha colpito oggi?';

  @override
  String get save => 'Salva';

  @override
  String get saveError => 'Salvataggio non riuscito. Riprova.';

  @override
  String get readError =>
      'Impossibile leggere le tue pagine. Sono ancora su questo dispositivo.';

  @override
  String get retry => 'Riprova';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLocalOnly => 'Tema solo su questo dispositivo';

  @override
  String get themeLocalHint =>
      'Disattiva per ripristinare l’ultimo tema dell’account.';

  @override
  String get themeSharedHint =>
      'Il tema è condiviso. Attiva per mantenere qui il tema attuale.';

  @override
  String get themeOrbit => 'Orbita';

  @override
  String get themePorcelain => 'Porcellana';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Bagliore serale';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Standard';

  @override
  String get themeHoliday => 'Festività';

  @override
  String themeBase(String name) {
    return 'Tema base · $name';
  }

  @override
  String themeActive(String name) {
    return 'Ora · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return 'Ritorno di «$name» · $date';
  }

  @override
  String themeUntil(String date) {
    return 'Ultimo giorno · $date';
  }

  @override
  String get holidayEnabled => 'Cambia tema per le festività';

  @override
  String get holidayHint => 'Da 7 giorni prima a 7 giorni dopo ogni festa';

  @override
  String get holidayCalendar => 'Calendario delle festività';

  @override
  String get holidayAutomatic => 'Automatico';

  @override
  String get holidayInternational => 'Festività internazionali';

  @override
  String holidayDeviceRegion(String name) {
    return 'Regione del dispositivo · $name';
  }

  @override
  String get holidayLanguageHint => 'La lingua dell’app non cambierà';

  @override
  String get holidayRegionSearch => 'Paese o regione';

  @override
  String get holidayRegions => 'Paesi e regioni';

  @override
  String get holidayNow => 'Ora';

  @override
  String get holidayUpNext => 'Prossimo tema';

  @override
  String holidayFrom(String date, String name) {
    return 'Dal $date — $name';
  }

  @override
  String get holidayPreview => 'Anteprima';

  @override
  String get holidayPreviewAction => 'Vedi anteprima';

  @override
  String get holidayPreviewTitle => 'Anteprima temi';

  @override
  String get holidayBrowse => 'Tutte le festività';

  @override
  String get holidayCatalog => 'Temi festivi';

  @override
  String get holidayPreviewHint => 'L’anteprima non cambia il tema base';

  @override
  String get holidaySearch => 'Nome della festività';

  @override
  String get holidayEndPreview => 'Chiudi anteprima';

  @override
  String get holidayDisable => 'Disattiva i temi festivi';

  @override
  String get holidayEmpty => 'Non ci sono ancora temi festivi';

  @override
  String get holidayEmptyHint =>
      'Quando saranno disponibili i primi temi, potrai attivare qui il cambio automatico.';

  @override
  String get holidayBackToStandard => 'Torna ai temi standard';

  @override
  String get holidayNoResults => 'Nessun risultato';

  @override
  String get holidayNoUpcoming => 'Nessun cambio previsto';

  @override
  String get holidayLocalHint => 'Temi e calendario salvati qui';

  @override
  String get holidaySharedHint =>
      'I temi e il calendario delle festività si sincronizzano tra i dispositivi compatibili';

  @override
  String get holidayNewYear => 'Capodanno';

  @override
  String get holidayChristmas => 'Natale';

  @override
  String get holidayEaster => 'Pasqua';

  @override
  String get holidayValentinesDay => 'San Valentino';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Festa del lavoro';

  @override
  String get holidayPolandConstitution => 'Festa della Costituzione polacca';

  @override
  String get holidayVyshyvanka => 'Giornata della vyshyvanka';

  @override
  String get holidayUkraineConstitution => 'Festa della Costituzione ucraina';

  @override
  String get holidayUkraineIndependence =>
      'Giorno dell’indipendenza dell’Ucraina';

  @override
  String get holidaySaintNicholas => 'Festa di San Nicola';

  @override
  String get holidaySpringFestival => 'Festa di primavera';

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
  String get holidayThanksgiving => 'Giorno del Ringraziamento';

  @override
  String get holidayCanadaDay => 'Festa del Canada';

  @override
  String get holidayUsIndependence =>
      'Giorno dell’indipendenza degli Stati Uniti';

  @override
  String get holidayQuebecNationalDay => 'Festa nazionale del Québec';

  @override
  String get holidayBastilleDay => 'Festa nazionale francese';

  @override
  String get holidayKingsDay => 'Giorno del Re';

  @override
  String get holidayBelgiumNationalDay => 'Festa nazionale belga';

  @override
  String get holidayGermanUnity => 'Giorno dell’unità tedesca';

  @override
  String get holidayPolandIndependence =>
      'Festa dell’indipendenza della Polonia';

  @override
  String get holidayItalyRepublic => 'Festa della Repubblica';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Epifania';

  @override
  String get holidaySpainNationalDay => 'Festa nazionale spagnola';

  @override
  String get holidayPortugalFreedom => 'Giorno della libertà';

  @override
  String get holidayPortugalDay => 'Giorno del Portogallo';

  @override
  String get holidayBrazilCarnival => 'Carnevale brasiliano';

  @override
  String get holidayBrazilIndependence => 'Festa dell’indipendenza del Brasile';

  @override
  String get holidayMexicoIndependence => 'Festa dell’indipendenza del Messico';

  @override
  String get holidayDayOfTheDead => 'Giorno dei Morti';

  @override
  String get holidayLanternFestival => 'Festa delle lanterne';

  @override
  String get holidayDragonBoat => 'Festa delle barche drago';

  @override
  String get holidayMidAutumn => 'Festa di metà autunno';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Giornata del verde';

  @override
  String get holidayChildrensDay => 'Festa dei bambini';

  @override
  String get holidayMarineDay => 'Giornata del mare';

  @override
  String get holidayMountainDay => 'Giornata della montagna';

  @override
  String get holidayHangulDay => 'Giorno dell’hangul';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence =>
      'Festa dell’indipendenza del Vietnam';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Festa della Repubblica indiana';

  @override
  String get holidayIndiaIndependence => 'Festa dell’indipendenza dell’India';

  @override
  String get holidayDurgaPuja => 'Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Capodanno bengalese';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Vesak';

  @override
  String get holidayIndonesiaIndependence =>
      'Festa dell’indipendenza dell’Indonesia';

  @override
  String get holidayBangladeshIndependence =>
      'Festa dell’indipendenza del Bangladesh';

  @override
  String get holidayUaeUnion => 'Festa dell’Unione degli Emirati Arabi Uniti';

  @override
  String get holidayShamElNessim => 'Sham el-Nessim';

  @override
  String get holidayTurkeyChildren =>
      'Festa della sovranità nazionale e dei bambini';

  @override
  String get holidayTurkeyRepublic => 'Festa della Repubblica turca';

  @override
  String get holidaySaintDavid => 'Festa di San Davide';

  @override
  String get holidaySaintGeorge => 'Festa di San Giorgio';

  @override
  String get holidayWomensDay => 'Giornata internazionale della donna';

  @override
  String get holidaySaintPatrick => 'Festa di San Patrizio';

  @override
  String get holidayAprilFools => 'Pesce d’aprile';

  @override
  String get holidayInternationalCatDay => 'Giornata internazionale del gatto';

  @override
  String get holidayInternationalDogDay => 'Giornata internazionale del cane';

  @override
  String get holidayWorldTourismDay => 'Giornata mondiale del turismo';

  @override
  String get holidayInternationalCoffeeDay =>
      'Giornata internazionale del caffè';

  @override
  String get holidayInternationalMusicDay =>
      'Giornata internazionale della musica';

  @override
  String get holidayWorldSmileDay => 'Giornata mondiale del sorriso';

  @override
  String get holidayWorldAnimalDay => 'Giornata mondiale degli animali';

  @override
  String get holidayWorldKindnessDay => 'Giornata mondiale della gentilezza';

  @override
  String get holidayInternationalMensDay => 'Giornata internazionale dell’uomo';

  @override
  String get holidayInternationalHappinessDay =>
      'Giornata internazionale della felicità';

  @override
  String get holidayWorldHealthDay => 'Giornata mondiale della salute';

  @override
  String get holidayEarthDay => 'Giornata della Terra';

  @override
  String get holidayWorldBookDay => 'Giornata mondiale del libro';

  @override
  String get holidayMothersDay => 'Festa della mamma';

  @override
  String get holidayInternationalFamilyDay =>
      'Giornata internazionale della famiglia';

  @override
  String get holidayWorldOceansDay => 'Giornata mondiale degli oceani';

  @override
  String get holidayFathersDay => 'Festa del papà';

  @override
  String get holidayInternationalYogaDay =>
      'Giornata internazionale dello yoga';

  @override
  String get holidayInternationalFriendshipDay =>
      'Giornata internazionale dell’amicizia';

  @override
  String get holidayInternationalPeaceDay =>
      'Giornata internazionale della pace';

  @override
  String get holidayWorldMentalHealthDay =>
      'Giornata mondiale della salute mentale';

  @override
  String get holidayWorldChildrensDay => 'Giornata mondiale dell’infanzia';

  @override
  String get holidayWorldMeditationDay => 'Giornata mondiale della meditazione';

  @override
  String get holidayUkraineUnity => 'Giornata dell’unità dell’Ucraina';

  @override
  String get holidayUkraineTrinity => 'Pentecoste';

  @override
  String get holidayIvanKupala => 'Ivan Kupala';

  @override
  String get holidayUkraineStatehood => 'Giornata dello Stato ucraino';

  @override
  String get holidayUkraineFlag =>
      'Giornata della bandiera nazionale dell’Ucraina';

  @override
  String get holidayUkraineDefenders =>
      'Giornata dei difensori e delle difensore dell’Ucraina';

  @override
  String get holidayUkraineArmedForces => 'Giornata delle forze armate ucraine';

  @override
  String get holidayBirthday => 'Compleanno';

  @override
  String get holidayBirthdaySet => 'Imposta data';

  @override
  String get holidayBirthdayHint =>
      'Si salvano solo il giorno e il mese. Il tema appare su questo dispositivo solo il giorno del tuo compleanno.';

  @override
  String get holidayBirthdayRemove => 'Rimuovi data';

  @override
  String get language => 'Lingua';

  @override
  String get systemLanguage => 'Lingua di sistema';

  @override
  String get languageSyncHint =>
      'La lingua si sincronizza tramite il tuo account. Con «Lingua di sistema» ogni dispositivo usa la propria lingua.';

  @override
  String get searchLanguage => 'Cerca una lingua';

  @override
  String get noResults => 'Nessuna lingua trovata';

  @override
  String get preferences => 'Preferenze';

  @override
  String get localOnly => 'Solo su questo dispositivo';

  @override
  String get monthEmpty => 'Nessuna pagina questo mese';

  @override
  String get weekEmpty =>
      'Aggiungi la prima pagina per vedere le tue statistiche.';

  @override
  String get entries => 'Pagine';

  @override
  String get lastWeek => 'Ultimi 7 giorni';

  @override
  String get averageMood => 'Umore medio';

  @override
  String get mood => 'Umore';

  @override
  String get notes => 'Note';

  @override
  String get noEntry => 'Nessuna pagina per questo giorno';

  @override
  String get editDay => 'Apri in «Giorno»';

  @override
  String get statsAllTime => 'Da sempre';

  @override
  String get statsCustomDates => 'Date personalizzate';

  @override
  String get statsEmptyRange => 'Nessun dato per queste date';

  @override
  String get statsCompare => 'Confronta con il periodo precedente';

  @override
  String get statsReset => 'Ripristina';

  @override
  String get statsAreas => 'Aree';

  @override
  String get statsMyAi => 'La mia IA';

  @override
  String get statsCards => 'Personalizza indicatori';

  @override
  String get statsByArea => 'Indicatori per area';

  @override
  String get statsCompletedDaily => 'Completate al giorno';

  @override
  String get statsRemaining => 'Rimanenti';

  @override
  String get statsMultiHint =>
      'Tocca un nome per una sola area o selezionane più di una.';

  @override
  String get statsSeparate =>
      'Il tempo di concentrazione e il timer sono conteggiati separatamente.';

  @override
  String get statsLow => 'Minimo';

  @override
  String get statsHigh => 'Massimo';

  @override
  String get statsDaily => 'Per giorno';

  @override
  String get statsSavedTimers => 'Tempo dei timer salvati';

  @override
  String get statsTimerHint =>
      'Quando completi un’attività, i timer si mettono in pausa e il tempo registrato viene conservato.';

  @override
  String get statsShortGoals => 'Obiettivi';

  @override
  String get statsShortFocus => 'Concentrazione';

  @override
  String get statsShortMeetings => 'Riunioni';

  @override
  String get statsAiIntro =>
      'Scegli il periodo, le aree e gli indicatori. Controlla l’anteprima, poi copia il rapporto con le istruzioni e incollalo nella chat con la tua IA.';

  @override
  String get statsAiPrompt =>
      'Questo rapporto proviene dal mio diario Denoti. Rispondi in italiano usando solo i dati mostrati. Se ho incluso una domanda, rispondi prima a quella. Evidenzia gli andamenti ricorrenti, confronta i periodi se possibile e suggerisci due passi concreti da compiere. Segnala le lacune e non considerare pari a zero i valori mancanti.';

  @override
  String get statsAiNoteCount => 'Numero di note';

  @override
  String get statsAiDaysWithData => 'Solo giorni con dati';

  @override
  String get statsAiWeeklyGoals => 'Obiettivi settimanali';

  @override
  String get statsAiSummary => 'Riepilogo';

  @override
  String get statsAiMetrics => 'Da includere nel rapporto';

  @override
  String get statsAiQuestion => 'Domanda per l’IA';

  @override
  String get statsAiTemplates => 'Modelli di domande';

  @override
  String get statsAiPatterns => 'Individua gli schemi ricorrenti';

  @override
  String get statsAiCompare => 'Confronta i periodi';

  @override
  String get statsAiPlan => 'Proponi un piano';

  @override
  String get statsAiNoQuestion => 'Senza domanda';

  @override
  String get statsAiExcluded => 'Esclusi dal rapporto';

  @override
  String get statsAiPrivate =>
      'Testi delle voci del diario e delle note, allegati, nomi delle attività e delle aree personalizzate, registri privati, dati di Apple Health, tempo di utilizzo ed eventi del calendario. Per «Relazioni» sono incluse solo le valutazioni con i cuori.';

  @override
  String get statsAiOpen => 'Anteprima del rapporto';

  @override
  String get statsAiPreview => 'Anteprima';

  @override
  String get statsAiMissing => '—  Nessun valore per questo giorno';

  @override
  String get statsAiSelect => 'Scegli almeno un indicatore';

  @override
  String get statsAiNoData => 'Nessun dato per il rapporto';

  @override
  String get statsAiCopied => 'Rapporto copiato';

  @override
  String get statsAiFailed =>
      'Impossibile condividere il rapporto. Prova un altro metodo.';

  @override
  String get statsOverview => 'Riepilogo';

  @override
  String get calendarAll => 'Tutti gli ambiti';

  @override
  String get calendarDots => 'Pallini';

  @override
  String get calendarScores => 'Voti';

  @override
  String get calendarFaces => 'Faccine';

  @override
  String get calendarFilter => 'Ambito';

  @override
  String get calendarFilterHint => 'Cosa vuoi vedere sotto ogni data?';

  @override
  String get calendarMood => 'Umore del giorno';

  @override
  String get calendarUnrated => 'Senza voto';

  @override
  String get calendarAreaEmpty =>
      'Nessuna pagina per questo ambito in quel giorno';

  @override
  String get calendarDotsHint =>
      'Un pallino indica un giorno con una pagina di diario.';

  @override
  String get calendarHeartHint => 'Il cuore mostra il voto del giorno.';

  @override
  String get calendarAreaScore => 'Voto per l’ambito';

  @override
  String get calendarDayDetails => 'Pagina del giorno';

  @override
  String get previousMonth => 'Mese precedente';

  @override
  String get nextMonth => 'Mese successivo';

  @override
  String get dataInfo => 'Il tuo diario';

  @override
  String get recentEntries => 'Pagine recenti';

  @override
  String get back => 'Indietro';

  @override
  String get noMood => 'Umore non indicato';

  @override
  String get editLanguage => 'Cambia lingua';

  @override
  String get migrationWarning =>
      'Non è stato possibile importare alcune pagine meno recenti. Gli originali sono ancora su questo dispositivo.';

  @override
  String get done => 'Fine';

  @override
  String get areas => 'Ambiti di vita';

  @override
  String get manageAreas => 'Gestisci ambiti';

  @override
  String get manage => 'Gestisci';

  @override
  String get addArea => 'Aggiungi ambito';

  @override
  String get editArea => 'Modifica ambito';

  @override
  String get areaName => 'Nome';

  @override
  String get areaExample => 'Ad esempio, lettura';

  @override
  String get areaScale => 'Scala di valutazione';

  @override
  String get faces => 'Faccine';

  @override
  String get points => 'Punti da 1 a 5';

  @override
  String get hearts => 'Cuori';

  @override
  String get heartLow => 'Difficile';

  @override
  String get heartHigh => 'Insieme';

  @override
  String get scaleHint =>
      'Questa scala si applica alle nuove valutazioni. Le precedenti mantengono la scala originale.';

  @override
  String get metricName => 'Campo numerico aggiuntivo';

  @override
  String get metricExample => 'Ad esempio, pagine';

  @override
  String get unit => 'Unità di misura';

  @override
  String get showInJournal => 'Mostra nel diario';

  @override
  String get saveArea => 'Salva ambito';

  @override
  String get emptyName => 'Inserisci un nome';

  @override
  String get duplicateName => 'Questo nome è già in uso';

  @override
  String get hidden => 'Nascosto';

  @override
  String get moveUp => 'Sposta su';

  @override
  String get moveDown => 'Sposta giù';

  @override
  String get work => 'Lavoro';

  @override
  String get sport => 'Sport';

  @override
  String get love => 'Relazioni';

  @override
  String get sleep => 'Sonno';

  @override
  String get duration => 'Durata';

  @override
  String get minutes => 'min';

  @override
  String get hours => 'h';

  @override
  String get walk => 'Passeggiata';

  @override
  String get draft => 'Bozza';

  @override
  String get savedState => 'Salvato';

  @override
  String get dayEdit => 'Modifica';

  @override
  String get dayDiscard => 'Annulla modifiche';

  @override
  String get dayDiscardTitle => 'Scartare la bozza?';

  @override
  String get dayDiscardHint =>
      'Le modifiche non salvate di questa giornata andranno perse. La pagina salvata resterà intatta.';

  @override
  String get dayDelete => 'Elimina pagina';

  @override
  String dayDeleteTitle(String date) {
    return 'Eliminare la pagina del $date?';
  }

  @override
  String get dayDeleteHint =>
      'L’umore, il testo della voce, le valutazioni e i commenti per ambito e la bozza di questa giornata verranno eliminati. Le note collegate e la cronologia di monitoraggio resteranno intatte. L’azione è irreversibile.';

  @override
  String get dayDeleted => 'Pagina eliminata';

  @override
  String get dayDraftError => 'Impossibile salvare la bozza sul dispositivo.';

  @override
  String get dayInvalidFields => 'Controlla i valori nei campi degli ambiti';

  @override
  String get dayDeleteError => 'Impossibile eliminare la pagina. Riprova.';

  @override
  String get dayActions => 'Azioni sulla pagina';

  @override
  String get dayReadOnly => 'Sola lettura';

  @override
  String get dayOlderDrafts => 'Bozze precedenti';

  @override
  String get dayReadOnlyHint =>
      'Puoi modificare solo le pagine di oggi e dei cinque giorni precedenti.';

  @override
  String get dayGoalAdd => 'Aggiungi obiettivo';

  @override
  String get dayGoalHint =>
      'Ad esempio, fare una passeggiata tre volte a settimana.';

  @override
  String get dayGoalWalk => 'Camminare di più';

  @override
  String get dayGoalWork => 'Nota sul lavoro';

  @override
  String get dayGoalFrequency => 'Giorni a settimana';

  @override
  String get dayGoalMinutes => 'Durata minima per passeggiata';

  @override
  String get dayGoalSave => 'Salva obiettivo';

  @override
  String get dayGoalEdit => 'Modifica obiettivo';

  @override
  String get dayGoalRemove => 'Elimina obiettivo';

  @override
  String get dayGoalRule =>
      'Contano solo le pagine salvate di questa settimana.';

  @override
  String get dayGoalError => 'Impossibile aggiornare l’obiettivo. Riprova.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count su $target';
  }

  @override
  String get dayGoalWeek => 'Obiettivo settimanale';

  @override
  String get areaNote => 'Nota';

  @override
  String get invalidNumber => 'Inserisci un numero intero';

  @override
  String get manageHint =>
      'Tocca un ambito per modificarlo. Trascina la maniglia per cambiare l’ordine.';

  @override
  String get removeArea => 'Rimuovi ambito';

  @override
  String get removeAreaHint =>
      'Le voci precedenti resteranno nel diario. Puoi ripristinare questo ambito da «Aggiungi ambito».';

  @override
  String get removeCycleHint =>
      'Anche i promemoria del ciclo verranno disattivati.';

  @override
  String get removeLoveHint => 'Il contatore con emoji verrà disattivato.';

  @override
  String get dragArea => 'Trascina per riordinare';

  @override
  String get areaTemplates => 'Ambiti predefiniti';

  @override
  String get restoreArea => 'Ripristina ambito';

  @override
  String get customArea => 'Ambito personalizzato';

  @override
  String get removedAreas => 'Ambiti rimossi';

  @override
  String get activeArea => 'Già aggiunto';

  @override
  String get enableArea => 'Aggiungi al diario';

  @override
  String get privateTrackers => 'Monitoraggio';

  @override
  String get privacyHint =>
      'Con la sincronizzazione attiva, i dispositivi verificati condividono le impostazioni e i valori giornalieri del contatore. I dati del ciclo restano su questo dispositivo.';

  @override
  String get emojiCounter => 'Contatore';

  @override
  String get counterHint =>
      'Compare in «Relazioni». Scegli un simbolo di cui solo tu conosci il significato.';

  @override
  String get counterStats => 'Cronologia del contatore';

  @override
  String get counterUp => 'Aggiungi uno';

  @override
  String get counterDown => 'Sottrai uno';

  @override
  String get activeDays => 'Giorni attivi';

  @override
  String get totalCount => 'Totale';

  @override
  String get week => 'Settimana';

  @override
  String get month => 'Mese';

  @override
  String get year => 'Anno';

  @override
  String get withEvents => 'Giorni con eventi';

  @override
  String get withoutEvents => 'Altri giorni registrati';

  @override
  String get noEvents => 'Nessun evento salvato in questo intervallo';

  @override
  String get cycle => 'Ciclo';

  @override
  String get cycleDay => 'Giorno del ciclo';

  @override
  String get periodDay => 'Giorno di mestruazioni';

  @override
  String get estimatedStart => 'Prossimo inizio previsto';

  @override
  String get estimateHint =>
      'Le date sono indicative. Non usarle come metodo contraccettivo.';

  @override
  String get periodStart => 'Inizio mestruazioni';

  @override
  String get periodEnd => 'Fine mestruazioni';

  @override
  String get periodHistory => 'Calendario mestruale';

  @override
  String get periodOverlap =>
      'Controlla le date. Le mestruazioni non possono sovrapporsi né iniziare in una data futura.';

  @override
  String get flow => 'Flusso';

  @override
  String get lightFlow => 'Leggero';

  @override
  String get mediumFlow => 'Moderato';

  @override
  String get heavyFlow => 'Abbondante';

  @override
  String get feeling => 'Come ti senti?';

  @override
  String get symptoms => 'Sintomi';

  @override
  String get pain => 'Dolore';

  @override
  String get tired => 'Stanchezza';

  @override
  String get bloating => 'Gonfiore';

  @override
  String get confirm => 'Conferma';

  @override
  String get cancel => 'Annulla';

  @override
  String get cycleDayHint =>
      'I dettagli vengono salvati automaticamente insieme alla pagina del giorno.';

  @override
  String get addPeriod => 'Aggiungi mestruazioni';

  @override
  String get editPeriod => 'Modifica date';

  @override
  String get startDate => 'Data di inizio';

  @override
  String get endDate => 'Ultimo giorno';

  @override
  String get ongoing => 'In corso';

  @override
  String get removePeriod => 'Elimina date';

  @override
  String get removePeriodHint =>
      'Verranno eliminate solo le date. I dati giornalieri resteranno salvati.';

  @override
  String get noPeriods =>
      'Inserisci le date delle ultime mestruazioni per iniziare il monitoraggio.';

  @override
  String get cycleLength => 'Durata del ciclo';

  @override
  String get periodLength => 'Durata delle mestruazioni';

  @override
  String get daysUnit => 'giorni';

  @override
  String get optional => 'Facoltativo';

  @override
  String get cycleHint =>
      'Se conosci le durate abituali, inseriscile in giorni. Dopo tre cicli completi, le stime si baseranno sui dati più recenti.';

  @override
  String get reminder => 'Promemoria privato';

  @override
  String get reminderHint =>
      'Nella data di inizio prevista, senza dettagli personali.';

  @override
  String get reminderBody => 'Prenditi un momento per te.';

  @override
  String get reminderError =>
      'Impossibile impostare il promemoria. Controlla le autorizzazioni per le notifiche.';

  @override
  String get reminderTime => 'Ora del promemoria';

  @override
  String get lengthError =>
      'Inserisci giorni interi. Le mestruazioni non possono durare più del ciclo.';

  @override
  String get cycleDetails => 'Registrazioni giornaliere';

  @override
  String get areaIconTitle => 'Icona dell’ambito';

  @override
  String get areaQuestionLabel => 'Domanda per la nota';

  @override
  String get areaQuestionHint => 'Cosa ti è rimasto in mente?';

  @override
  String get areaWorkPrompt => 'Cosa ti è riuscito bene oggi?';

  @override
  String get areaSportPrompt => 'Com’è andato l’allenamento?';

  @override
  String get areaLovePrompt => 'Cosa ci ha avvicinato oggi?';

  @override
  String get areaSleepPrompt => 'Come hai dormito?';

  @override
  String get areaPreviewTitle => 'Anteprima della scheda';

  @override
  String get areaCreate => 'Crea ambito';

  @override
  String get areaCreated => 'Ambito aggiunto';

  @override
  String get areaFieldsTitle => 'Campi giornalieri';

  @override
  String get areaAddField => 'Aggiungi campo';

  @override
  String get areaEditField => 'Modifica campo';

  @override
  String get areaRemoveField => 'Rimuovi campo';

  @override
  String get areaRemoveFieldHint =>
      'Il campo non comparirà più nelle nuove pagine. Le risposte precedenti saranno conservate.';

  @override
  String get areaFieldName => 'Nome del campo';

  @override
  String get areaFieldDuplicate => 'Esiste già un campo con questo nome';

  @override
  String get areaFieldKind => 'Tipo di risposta';

  @override
  String get areaFieldNumber => 'Numero';

  @override
  String get areaFieldText => 'Testo';

  @override
  String get areaFieldYesNo => 'Sì o no';

  @override
  String get areaYes => 'Sì';

  @override
  String get areaNo => 'No';

  @override
  String get areaFocus => 'Tempo di concentrazione';

  @override
  String get areaMeetings => 'Numero di riunioni';

  @override
  String get areaDistance => 'Distanza';

  @override
  String get areaTogether => 'Tempo insieme';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Espandi nota';

  @override
  String get areaApplyNote => 'Torna alla pagina del giorno';

  @override
  String get areaDecimalHint =>
      'Inserisci un numero da 0 a 999999 con un massimo di tre decimali.';

  @override
  String get areaNoteLimit => 'Fino a 2.000 caratteri';

  @override
  String get areaPreviousField => 'Campo di una pagina precedente';

  @override
  String get areaAnswerHint => 'La tua risposta';

  @override
  String get areaFieldSample => 'Anteprima nel diario';

  @override
  String get areaFieldOptional => 'Tutti i campi sono facoltativi.';

  @override
  String get areaFieldAdded => 'Campo aggiunto';

  @override
  String get areaGood => 'Bene';

  @override
  String get cycleNoEstimate =>
      'Per ottenere una stima, indica la data di inizio e la durata abituale del ciclo oppure registra quattro date di inizio.';

  @override
  String get cycleMissed =>
      'La data prevista è passata. Aggiungi le date mancanti per aggiornare la stima.';

  @override
  String get cycleOpen =>
      'Quando finiscono le mestruazioni, indica l’ultimo giorno.';

  @override
  String get privateOnly =>
      'I dati vengono salvati separatamente dal diario. Le altre registrazioni del giorno restano invariate.';

  @override
  String get editCheckIn => 'Modifica i dati del giorno';

  @override
  String get privateDraft =>
      'Sono incluse le modifiche non salvate per questa data.';

  @override
  String get privateNoData => 'Nessun dato per questa data';

  @override
  String get editCounter => 'Modifica il conteggio';

  @override
  String get privateCounterHint =>
      'Scegli una data per aggiungere eventi o modificarne il numero. Azzera il contatore per rimuovere il segno.';

  @override
  String get privateRestore =>
      'Riattiva il monitoraggio per vedere la cronologia. I promemoria vanno riattivati separatamente.';

  @override
  String get privateCounterHidden =>
      'Per vedere il contatore in «La mia giornata», mostra l’ambito «Relazioni».';

  @override
  String get voiceTitle => 'Nota vocale';

  @override
  String get voiceStart => 'Avvia registrazione';

  @override
  String get voiceRecording => 'Registrazione in corso';

  @override
  String get voicePaused => 'Registrazione in pausa';

  @override
  String get voiceResume => 'Riprendi registrazione';

  @override
  String get voicePause => 'Metti in pausa';

  @override
  String get voiceFinish => 'Termina registrazione';

  @override
  String get voicePlay => 'Ascolta la registrazione';

  @override
  String get voicePausePlay => 'Sospendi riproduzione';

  @override
  String get voiceRedo => 'Registra di nuovo';

  @override
  String get voiceHint =>
      'La sincronizzazione audio richiede un consenso separato. Puoi aggiungere del testo alla pagina.';

  @override
  String get voicePermission =>
      'Per registrare una nota vocale, consenti a Denoti di accedere al microfono nelle impostazioni di sistema.';

  @override
  String get voiceInterrupted =>
      'Registrazione interrotta. Ascoltala prima di continuare.';

  @override
  String get voiceTooShort => 'Registrazione troppo breve. Riprova.';

  @override
  String get voiceLimit =>
      'Hai raggiunto il limite di 10 minuti per la registrazione.';

  @override
  String get voiceUnavailable =>
      'Nessun microfono disponibile. Controlla il dispositivo di ingresso.';

  @override
  String get voiceError => 'Audio non disponibile. Riprova.';

  @override
  String get voiceDraftSaved =>
      'Registrazione vocale salvata nella bozza del giorno';

  @override
  String get mediaNoSpace =>
      'Spazio insufficiente. Libera un po’ di spazio e riprova.';

  @override
  String get mediaAttach => 'Allega alla pagina';

  @override
  String get mediaDiscardTitle => 'Annullare le modifiche?';

  @override
  String get mediaDiscardHint =>
      'Le modifiche non salvate a questo allegato andranno perse. La pagina resterà invariata.';

  @override
  String get mediaDiscard => 'Annulla modifiche';

  @override
  String get inkTitle => 'Nota scritta a mano';

  @override
  String get inkPen => 'Penna';

  @override
  String get inkEraser => 'Gomma';

  @override
  String get inkUndo => 'Annulla';

  @override
  String get inkRedo => 'Ripristina';

  @override
  String get inkClear => 'Cancella tutto';

  @override
  String get inkPreview => 'Anteprima';

  @override
  String get inkEdit => 'Modifica disegno';

  @override
  String get inkHint =>
      'Scrivi con una penna digitale, il dito o il mouse. La nota verrà salvata come disegno.';

  @override
  String get inkError => 'Impossibile aprire il disegno.';

  @override
  String get inkColor => 'Colore della penna';

  @override
  String get inkSize => 'Spessore del tratto';

  @override
  String get inkLimit =>
      'Hai raggiunto il limite di tratti. Annulla un tratto o cancella tutto.';

  @override
  String get mediaVoice => 'Voce';

  @override
  String get mediaInk => 'A mano';

  @override
  String get mediaRemove => 'Rimuovi allegato';

  @override
  String get mediaRemoveHint => 'Le altre note resteranno invariate.';

  @override
  String get mediaOpenError => 'Impossibile aprire l’allegato. Riprova.';

  @override
  String get mediaMicUsage =>
      'Denoti usa il microfono per registrare note vocali da allegare alla tua giornata. La sincronizzazione audio richiede un consenso separato.';

  @override
  String get voicePlaying => 'Riproduzione in corso';

  @override
  String get journalPromptTitle => 'Promemoria del diario';

  @override
  String get journalPromptQuestion =>
      'Quando vuoi che ti ricordiamo di scrivere?';

  @override
  String get journalPromptBody =>
      'Com’è andata la giornata? È ora di scrivere una nota.';

  @override
  String get journalMorning => 'Mattina';

  @override
  String get journalNoon => 'Pranzo';

  @override
  String get journalEvening => 'Sera';

  @override
  String get journalCustomTime => 'Ora personalizzata';

  @override
  String get journalWeekdays => 'Giorni della settimana';

  @override
  String get journalChooseDay => 'Scegli almeno un giorno della settimana.';

  @override
  String get journalSkipSaved =>
      'Sospendi i promemoria dopo aver salvato la giornata';

  @override
  String get journalSameTime =>
      'Se due orari coincidono, riceverai una sola notifica.';

  @override
  String get journalCustomHint =>
      'Puoi combinare un’ora personalizzata con gli altri promemoria.';

  @override
  String get journalChooseTime => 'Scegli l’ora e i minuti.';

  @override
  String get journalPermissionHint =>
      'Consenti le notifiche di Denoti per ricevere i promemoria.';

  @override
  String get journalTimeHint => 'Puoi scegliere più opzioni.';

  @override
  String get journalChooseSlot => 'Scegli l’ora del promemoria.';

  @override
  String get journalSavedToday => 'Hai già salvato la giornata di oggi.';

  @override
  String get journalOtherReminders => 'Altri promemoria';

  @override
  String get goalsTitle => 'I miei obiettivi';

  @override
  String get goalNew => 'Nuovo obiettivo';

  @override
  String get goalCreate => 'Crea obiettivo';

  @override
  String get goalName => 'Nome dell’obiettivo';

  @override
  String get goalArea => 'Ambito';

  @override
  String get goalRuleTitle => 'Come far contare il giorno';

  @override
  String get goalNoteRule =>
      'Scrivi una nota nell’ambito scelto. Conta una sola pagina al giorno.';

  @override
  String get goalWalkRule =>
      'In «Sport», seleziona «Passeggiata» e indica la durata.';

  @override
  String get goalNoteDays => 'Giorni con una nota';

  @override
  String get goalWalkFrom => 'Passeggiate di almeno';

  @override
  String get goalPrefs => 'Cosa ti piace?';

  @override
  String get goalPark => 'Parco';

  @override
  String get goalMusic => 'Musica';

  @override
  String get goalFriends => 'Amici';

  @override
  String get goalPrefsHint => 'I suggerimenti si basano su queste preferenze.';

  @override
  String get goalRemindDays => 'Giorni dei promemoria';

  @override
  String get goalRemindHint =>
      'Puoi fare progressi in qualsiasi giorno della settimana.';

  @override
  String get goalAlertBody => 'È ora di fare un passo verso il tuo obiettivo.';

  @override
  String get goalEnd => 'Termina obiettivo';

  @override
  String get goalEndHint =>
      'Non riceverai più promemoria. I progressi di questa settimana e di quelle precedenti resteranno nella cronologia.';

  @override
  String get goalEnded => 'Obiettivo terminato';

  @override
  String get goalAdded => 'Obiettivo aggiunto';

  @override
  String get goalThisWeek => 'Questa settimana';

  @override
  String get goalLastWeek => 'Settimana scorsa';

  @override
  String get goalEmpty => 'Ancora nessun obiettivo attivo';

  @override
  String get goalEmptyHint =>
      'Scegli un ambito e decidi quanti giorni alla settimana vuoi dedicargli.';

  @override
  String get goalNoAreas =>
      'Per creare un obiettivo, aggiungi o attiva un ambito nelle impostazioni.';

  @override
  String get goalIdea => 'Idea per un nuovo obiettivo';

  @override
  String get goalWorkHint => 'Annota cosa hai fatto oggi.';

  @override
  String get goalParkHint => 'Segui un sentiero che conosci al parco.';

  @override
  String get goalMusicHint => 'Ascolta la tua musica preferita mentre cammini.';

  @override
  String get goalFriendsHint => 'Invita gli amici a fare una passeggiata.';

  @override
  String get goalCounted => 'Pagine conteggiate';

  @override
  String get goalNoEntries => 'Ancora nessuna pagina conteggiata';

  @override
  String get goalReward => 'La tua ricompensa';

  @override
  String get goalRewardItems => 'Tema «Alba» e suono «Onde»';

  @override
  String get goalRewardHint =>
      'La ricompensa per aver raggiunto l’obiettivo è stata salvata. Le opzioni di personalizzazione saranno disponibili più avanti.';

  @override
  String get goalArchived => 'Le settimane precedenti sono di sola lettura.';

  @override
  String get goalHistoryEmpty => 'Nessun obiettivo la settimana scorsa';

  @override
  String get goalInactive => 'L’ambito è nascosto. I promemoria sono in pausa.';

  @override
  String get goalProgressTitle => 'Progressi verso l’obiettivo';

  @override
  String get goalOpenEntry => 'Apri pagina';

  @override
  String get goalCountedToday => 'Oggi è già stato conteggiato';

  @override
  String get calendarFirstTitle => 'Qui appariranno le tue pagine';

  @override
  String get calendarFirstHint =>
      'Scrivi la prima pagina. Potrai ritrovarla per data.';

  @override
  String get calendarFirstAction => 'Scrivi la prima pagina';

  @override
  String get calendarNoMatches =>
      'Nessuna pagina per l’ambito scelto in questo mese.';

  @override
  String get calendarClearFilter => 'Mostra tutti gli ambiti';

  @override
  String get calendarToday => 'Vai a oggi';

  @override
  String get archiveWeek => 'Statistiche settimanali';

  @override
  String get archiveWeekEmpty => 'Nessuna pagina questa settimana.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Giorni con voto · $count su $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Hai dato 4 o 5 a $count giorni su $total.';
  }

  @override
  String get statsViewEntries => 'Vedi tutte le pagine';

  @override
  String get statsBestMonth => 'Mese migliore';

  @override
  String get statsStreak => 'Serie più lunga (giorni)';

  @override
  String get statsUnrated => 'Pagine senza voto';

  @override
  String get statsRatings => 'Voti';

  @override
  String get statsPrevious => 'Periodo precedente';

  @override
  String get statsNext => 'Periodo successivo';

  @override
  String get statsCurrent => 'Periodo corrente';

  @override
  String get statsPeriod => 'Periodo del riepilogo';

  @override
  String statsThrough(String date) {
    return 'Fino al $date incluso';
  }

  @override
  String get statsYearEmpty => 'Nessuna pagina quest’anno';

  @override
  String get statsSample => 'Esempio · Riepilogo settimanale';

  @override
  String get statsStart => 'Cosa ti mette di buon umore?';

  @override
  String get statsHint =>
      'Dai un voto alla giornata e annota cosa hai fatto. Dopo qualche giorno vedrai quando ti sentivi meglio.';

  @override
  String get statsChange =>
      'Rispetto agli stessi giorni della settimana precedente';

  @override
  String get statsInsight => 'La settimana in breve';

  @override
  String statsPeak(String score) {
    return 'Umore migliore · $score su 5';
  }

  @override
  String get statsNoRatings => 'Dai un voto al tuo umore per vedere la media.';

  @override
  String get statsFieldSummary => 'Campi aggiuntivi';

  @override
  String get statsAverage => 'Media';

  @override
  String get statsWalks => 'Passeggiate';

  @override
  String get statsWalkTime => 'Durata delle passeggiate';

  @override
  String get statsTimedWalks => 'Passeggiate con durata indicata';

  @override
  String get statsScaleNote =>
      'Vengono confrontati solo i voti sulla stessa scala.';

  @override
  String get statsNoAreaScore =>
      'Nessun voto per quest’area nel periodo selezionato.';

  @override
  String get statsRelated => 'Pagine correlate';

  @override
  String get statsWalkMood => 'Passeggiate e umore';

  @override
  String get statsWithWalk => 'Passeggiata segnata';

  @override
  String get statsNoWalkMark => 'Nessuna passeggiata segnata';

  @override
  String get statsWalkMissing =>
      'Per fare un confronto, dai un voto al tuo umore sia nei giorni in cui hai segnato una passeggiata sia negli altri.';

  @override
  String get statsWalkCaution =>
      'Una settimana è troppo poco per trarre conclusioni. Forse hai fatto altre passeggiate senza segnarle.';

  @override
  String get statsLocalTip => 'In base alle tue pagine · Su questo dispositivo';

  @override
  String statsWalkIdea(String minutes) {
    return 'Che ne dici di una passeggiata di $minutes minuti? Al ritorno dai un voto al tuo umore.';
  }

  @override
  String get statsWalkPlan => 'Vedi il piano delle passeggiate';

  @override
  String get statsCreateWalk => 'Pianifica una passeggiata';

  @override
  String get statsEnableSport =>
      'Attiva l’area «Sport» per pianificare una passeggiata.';

  @override
  String get statsWalkDiff => 'Differenza tra i voti medi dell’umore';

  @override
  String get statsRatedDays => 'Giorni con voto';

  @override
  String get statsWalkDays => 'Giorni con passeggiata segnata';

  @override
  String get statsLowest => 'Voto più basso per l’umore';

  @override
  String get planWhenAlert => 'Quando avvisarmi';

  @override
  String get planAlertPast => 'L’ora del promemoria è già passata.';

  @override
  String get planAlertMissing =>
      'Questo orario non esiste in quella data a causa del cambio dell’ora.';

  @override
  String get planAlertNone =>
      'Non ci sono notifiche in programma per questa attività.';

  @override
  String get planAlertSkip => 'Salvare senza notifica?';

  @override
  String get planAlertLater => 'Verranno programmati solo i promemoria futuri.';

  @override
  String get planAlertFull =>
      'La coda delle notifiche è piena. Apri Denoti quando si avvicina la data dell’attività per aggiornare la programmazione.';

  @override
  String get planSaved => 'Attività salvata';

  @override
  String get planAlertScheduled => 'Notifica programmata';

  @override
  String get planAlertNotSet => 'Notifica non programmata';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes minuti prima';
  }

  @override
  String get planHourBefore => '1 ora prima';

  @override
  String get repeatReminderMonth =>
      'Se il giorno scelto non esiste, il promemoria cade l’ultimo giorno del mese. Le date successive non cambiano.';

  @override
  String get repeatAlarmMonth =>
      'Se il giorno scelto non esiste, la sveglia suona l’ultimo giorno del mese. Le date successive non cambiano.';

  @override
  String get repeatTaskCount =>
      'Ogni attività programmata conta una volta, anche se la salti.';

  @override
  String get repeatReminderCount =>
      'Ogni orario del promemoria conta separatamente. La pausa non prolunga la programmazione.';

  @override
  String get repeatAlarmCount =>
      'Ogni sveglia programmata conta una volta. Posticiparla non aggiunge una ripetizione.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Avvisi al giorno – $times · Giorni previsti – $days';
  }

  @override
  String get repeatLastAlert => 'Ultima notifica';

  @override
  String get repeatLastAlarm => 'Ultima sveglia';

  @override
  String get soundRemoveFailed => 'Impossibile eliminare il suono. Riprova.';

  @override
  String get soundFromArea => 'Suono dell’ambito';

  @override
  String get soundFromGroup => 'Suono del gruppo';

  @override
  String get soundForReminder => 'Per questo promemoria';

  @override
  String get scheduleStartHint => 'La programmazione inizia il giorno scelto.';

  @override
  String get scheduleEndTitle => 'Data di fine';

  @override
  String get scheduleEndHint => 'La programmazione include questo giorno.';

  @override
  String get scheduleChooseEnd => 'Scegli una data';

  @override
  String scheduleTaskAt(String time) {
    return 'Attività · $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Scegli una data di inizio uguale o precedente alla data di fine.';

  @override
  String get notesAllTab => 'Tutte';

  @override
  String get notesFolders => 'Cartelle';

  @override
  String get notesFolder => 'Cartella';

  @override
  String get notesFolderName => 'Nome cartella';

  @override
  String get notesUnfiled => 'Senza cartella';

  @override
  String get notesMyFolders => 'Le mie cartelle';

  @override
  String get notesByDate => 'Per data';

  @override
  String get notesNewFolder => 'Nuova cartella';

  @override
  String get notesEditFolder => 'Modifica cartella';

  @override
  String get notesFolderColor => 'Colore cartella';

  @override
  String get notesMoveFolder => 'Sposta cartella';

  @override
  String get notesMove => 'Sposta in cartella';

  @override
  String get notesDeleteFolder => 'Eliminare la cartella?';

  @override
  String get notesDeleteFolderHint =>
      'Le note passeranno a «Senza cartella». Le sottocartelle saliranno di un livello.';

  @override
  String get notesSorting => 'Ordinamento';

  @override
  String get notesSortName => 'Per nome';

  @override
  String get notesSortChanged => 'Ultima modifica';

  @override
  String get notesSortNew => 'Prima le più recenti';

  @override
  String get notesSortOld => 'Prima le più vecchie';

  @override
  String get notesSortManual => 'Ordine personalizzato';

  @override
  String get notesFolderSearch => 'Cerca cartelle';

  @override
  String get notesEmptyFolder => 'Cartella vuota';

  @override
  String get notesSubfolders => 'Sottocartelle';

  @override
  String get notesLinkDay => 'Collega al giorno';

  @override
  String get notesCreate => 'Crea nota';

  @override
  String get notesEmptyTitle => 'Scrivi il tuo primo pensiero';

  @override
  String get notesEmptyBody => 'Inizia con poche parole.';

  @override
  String get notesSearch => 'Cerca nelle note';

  @override
  String get notesPinned => 'Fissate';

  @override
  String get notesRecent => 'Recenti';

  @override
  String get notesResults => 'Risultati di ricerca';

  @override
  String get notesNoResults => 'Nessuna nota trovata';

  @override
  String get notesClearSearch => 'Cancella ricerca';

  @override
  String get notesTitle => 'Titolo';

  @override
  String get notesBody => 'Scrivi un pensiero…';

  @override
  String get notesSaving => 'Salvataggio…';

  @override
  String get notesSaveError =>
      'Impossibile salvare la nota. Il testo è ancora nell’editor.';

  @override
  String get notesPin => 'Fissa nota';

  @override
  String get notesUnpin => 'Rimuovi nota dalle fissate';

  @override
  String get notesDelete => 'Elimina nota';

  @override
  String get notesDeleteTitle => 'Eliminare questa nota?';

  @override
  String get notesDeleteBody =>
      'La nota e i suoi collegamenti verranno eliminati. Il diario e le attività resteranno invariati.';

  @override
  String get notesActionError => 'Impossibile aggiornare le note. Riprova.';

  @override
  String get notesEmptyError =>
      'Aggiungi un titolo o del testo per salvare la nota.';

  @override
  String get notesEdit => 'Modifica nota';

  @override
  String get noteLink => 'Collega';

  @override
  String get noteLinkTitle => 'Collega nota';

  @override
  String get noteLinkHint => 'Puoi aggiungere più collegamenti.';

  @override
  String get noteUnlink => 'Scollega';

  @override
  String get noteLinkTask => 'Scegli un’attività';

  @override
  String get noteLinkArea => 'Scegli un ambito';

  @override
  String get noteLinkDay => 'Scegli un giorno';

  @override
  String get noteLinkSeries => 'Tutta la serie';

  @override
  String get noteLinkOnce => 'Solo questa volta';

  @override
  String get noteLinkDayHint =>
      'Il collegamento a un giorno non modifica la valutazione del giorno né le statistiche.';

  @override
  String get noteLinkNoResults => 'Nessun risultato';

  @override
  String get notesForDay => 'Note del giorno';

  @override
  String get notesAll => 'Tutte le note';

  @override
  String get notesLinkExisting => 'Collega una nota esistente';

  @override
  String get notesNoneForDay => 'Non ci sono ancora note per questo giorno';

  @override
  String get notesLinkEmpty => 'Non ci sono altre note da collegare';

  @override
  String get notesUnlinkDayHint =>
      'La nota resterà nell’elenco e manterrà gli altri collegamenti.';

  @override
  String get notesForDayFilter => 'Questo giorno';

  @override
  String get notesForArea => 'Note dell’ambito';

  @override
  String get notesAllInArea => 'Tutte nell’ambito';

  @override
  String notesOnDate(String date) {
    return 'Del $date';
  }

  @override
  String get notesNoneForArea => 'Non ci sono ancora note in questo ambito';

  @override
  String get notesNoneForAreaDay =>
      'Non ci sono note in questo ambito per il giorno selezionato';

  @override
  String get notesUnlinkAreaHint =>
      'La nota e gli altri collegamenti saranno mantenuti.';

  @override
  String get notesInactiveArea =>
      'Questo ambito è nascosto o è stato eliminato. Ripristinalo in «La mia giornata» per collegare le note.';

  @override
  String get notesCreateHere => 'Crea qui';

  @override
  String get notesNoActiveAreas =>
      'Aggiungi un ambito in «Giorno» per collegare le note.';

  @override
  String get notesLinkAreaDay =>
      'La nota verrà collegata sia all’ambito sia al giorno selezionato.';

  @override
  String get notesForTask => 'Note dell’attività';

  @override
  String get notesThisOccurrence => 'Questa volta';

  @override
  String get notesNoneForTask => 'Non ci sono ancora note per questa attività';

  @override
  String get notesNoneForOccurrence =>
      'Non ci sono ancora note per questa occorrenza';

  @override
  String get notesNoneForSeries => 'Non ci sono ancora note per tutta la serie';

  @override
  String get notesUnlinkTaskHint =>
      'La nota e gli altri collegamenti saranno mantenuti.';

  @override
  String get notesUnlinkSeriesHint =>
      'La nota non sarà più associata a tutta la serie. I collegamenti alle singole occorrenze resteranno invariati.';

  @override
  String get notesAttachSeriesHint =>
      'La nota sarà disponibile per tutte le occorrenze di questa attività.';

  @override
  String get notesAttachOccurrenceHint =>
      'La nota verrà collegata solo a questa occorrenza.';

  @override
  String get notesTaskUnavailable => 'Questa occorrenza non è più disponibile.';

  @override
  String get notesTaskCalendarHint =>
      'Scegli un giorno in cui è prevista l’attività.';

  @override
  String get notesTextMode => 'Testo';

  @override
  String get notesReadMode => 'Leggi';

  @override
  String get notesFormatting => 'Formattazione';

  @override
  String get notesPlain => 'Senza formattazione';

  @override
  String get notesHeading => 'Intestazione';

  @override
  String get notesBold => 'Grassetto';

  @override
  String get notesItalic => 'Corsivo';

  @override
  String get notesBullets => 'Elenco puntato';

  @override
  String get notesNumbered => 'Elenco numerato';

  @override
  String get notesChecklist => 'Lista di controllo';

  @override
  String get notesQuote => 'Citazione';

  @override
  String get notesCode => 'Codice';

  @override
  String get notesStrike => 'Barrato';

  @override
  String get notesLargerText => 'Ingrandisci il testo';

  @override
  String get notesNormalText => 'Dimensioni normali del testo';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done su $total';
  }

  @override
  String get notesUndo => 'Annulla';

  @override
  String get notesRedo => 'Ripristina';

  @override
  String get notesImportFile => 'Importa .md';

  @override
  String get notesExportFile => 'Salva in .md';

  @override
  String get notesFilePreview => 'Sola lettura';

  @override
  String get notesFileCopyHint =>
      'Denoti aggiungerà una copia. Il file originale resterà invariato.';

  @override
  String get notesFileAdd => 'Aggiungi alle note';

  @override
  String get notesFileInvalid =>
      'Scegli un file di testo .md o .markdown con codifica UTF-8.';

  @override
  String get notesFileTooLarge =>
      'Scegli un file di dimensioni non superiori a 2 MB.';

  @override
  String get notesFileEmpty => 'Il file non contiene testo.';

  @override
  String get notesFileReadError => 'Impossibile leggere il file.';

  @override
  String get notesFileChooseAnother => 'Scegli un altro file';

  @override
  String get notesFileWriteError =>
      'Impossibile salvare il file. Scegli un’altra posizione o riprova.';

  @override
  String get notesFileSaved => 'File salvato';

  @override
  String get notesFileExportTitle => 'Salva come file';

  @override
  String get notesFileExportHint =>
      'Il file conterrà solo il titolo e il testo. I collegamenti rimarranno in Denoti. La password dell’app non proteggerà il file.';

  @override
  String get notesFileBack => 'Torna alla nota';

  @override
  String get notesFileName => 'Nome del file';

  @override
  String get notesFileDuplicate =>
      'Questa nota esiste già. Se continui, verrà creata un’altra copia.';

  @override
  String get notesFileUnsupported =>
      'La selezione dei file non è disponibile su questo dispositivo.';

  @override
  String get hideKeyboard => 'Nascondi tastiera';

  @override
  String get localDevice => 'Pagine solo su questo dispositivo';

  @override
  String get settingsDevice => 'Su questo dispositivo';

  @override
  String get storagePrivacy =>
      'Le voci sono salvate su questo dispositivo. Con il tuo consenso, Denoti sincronizza le modifiche tra dispositivi verificati con crittografia end-to-end. Il server le elimina alla conferma del salvataggio, al più tardi dopo 30 giorni.';

  @override
  String get welcomeTasksDetail => 'Attività singole e ricorrenti.';

  @override
  String get subtaskList => 'Sottoattività';

  @override
  String get subtaskAdd => 'Aggiungi sottoattività';

  @override
  String get subtaskEdit => 'Modifica sottoattività';

  @override
  String get subtaskDetails => 'Descrizione';

  @override
  String get subtaskClose => 'Completa sottoattività';

  @override
  String get subtaskRemoved => 'Sottoattività completata';

  @override
  String get areaCloseToday => 'Segna come completato per questo giorno';

  @override
  String get areaReopenToday => 'Rimuovi il segno di spunta';

  @override
  String get areaClosedToday => 'Ambito completato per questo giorno';

  @override
  String get areaUndo => 'Annulla';

  @override
  String get timerNotifications => 'Notifiche del timer';

  @override
  String get timerLockScreen => 'Mostra sulla schermata di blocco';

  @override
  String get timerLockDenied =>
      'Consenti le attività in tempo reale per Denoti nelle impostazioni di iPhone.';

  @override
  String get timerLockFailed =>
      'Impossibile mostrare il timer sulla schermata di blocco.';

  @override
  String get timerNextTask => 'Successiva';

  @override
  String get timerPause => 'Pausa';

  @override
  String get timerResume => 'Riprendi';

  @override
  String get timerEndedBody => 'Tempo scaduto. Controlla il timer in Denoti.';

  @override
  String get buildLabel => 'Build';

  @override
  String get workTimer => 'Timer';

  @override
  String get workEndTime => 'Ora di fine';

  @override
  String get workTimerReset => 'Azzera timer';

  @override
  String get workTimerResetHint =>
      'Il timer e il tempo trascorso verranno azzerati.';

  @override
  String get workTimerExpired => 'Tempo scaduto';

  @override
  String get workTimerAlert => 'Avvisami allo scadere del tempo';

  @override
  String get workTimerRunning => 'In corso';

  @override
  String get subtaskClearConfirm =>
      'Completare l’attività e mantenere le sottoattività?';

  @override
  String get workScheduleConfirm =>
      'La modifica della pianificazione eliminerà alcune occorrenze insieme ai relativi timer e alle sottoattività. Salvare le modifiche?';

  @override
  String get healthIntegrations => 'Integrazioni';

  @override
  String get healthAutoImport => 'Aggiungi automaticamente al diario';

  @override
  String get healthAutoHint =>
      'La durata del sonno, il tipo e la durata di ogni allenamento si aggiornano automaticamente, anche per i giorni precedenti. Se la sincronizzazione è attiva, questi dati vengono inviati ai tuoi dispositivi autorizzati.';

  @override
  String get healthAutoRemove =>
      'Rimuovere i totali automatici delle categorie disattivate dal diario e dai dispositivi sincronizzati? Le voci manuali verranno conservate.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Allenamenti';

  @override
  String get healthHint =>
      'Visualizza i dati selezionati su questo iPhone. Denoti non li salva nel diario e non li invia a un server.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'In Salute, vai al tuo profilo → App e servizi → Connect. Consenti a Connect di registrare sonno e allenamenti. Tieni Garmin Connect aperto mentre sincronizzi l’orologio. In Denoti, consenti la lettura dei dati che scegli.';

  @override
  String get healthSourceReview =>
      'Torna a Denoti. L’anteprima aperta si aggiorna automaticamente. Se due fonti mostrano lo stesso allenamento, aggiungilo una sola volta.';

  @override
  String get healthSources => 'Fonti dei dati';

  @override
  String get healthSourceSetup => 'Come collegare le app';

  @override
  String get healthStravaGuide =>
      'In Strava, vai su Tu → Impostazioni → Gestisci app e dispositivi → Health. Tocca «+» → «Connect», consenti la registrazione degli allenamenti e attiva «Send to Health».';

  @override
  String get healthPolarGuide =>
      'In Polar Flow, vai su Altro → Impostazioni generali e attiva Apple Health. Consenti la registrazione del sonno e degli allenamenti. Se non vedi dati, tocca «Sincronizza ora».';

  @override
  String get healthOuraGuide =>
      'Nel menu di Oura, vai su Impostazioni → Condivisione dati → Apple Health e attiva «Connect to Health». Consenti la registrazione degli allenamenti e del sonno, incluse le fasi del sonno. Per Gen3 e modelli successivi serve un abbonamento Oura attivo.';

  @override
  String get healthSleepStages => 'Fasi del sonno';

  @override
  String get healthSleepCore => 'Sonno leggero';

  @override
  String get healthSleepDeep => 'Sonno profondo';

  @override
  String get healthSleepREM => 'Sonno REM';

  @override
  String get healthSleepUnspecified => 'Fase non specificata';

  @override
  String get healthAllSources => 'Tutte le fonti';

  @override
  String get healthWorkoutDuplicate =>
      'Più fonti potrebbero aver registrato lo stesso allenamento. Scegli quale registrazione aggiungere.';

  @override
  String get healthRead => 'Richiedi accesso e visualizza';

  @override
  String get healthUnavailable =>
      'Salute di Apple non è disponibile su questo dispositivo.';

  @override
  String get healthEmpty => 'Nessun dato disponibile';

  @override
  String get healthHelp =>
      'Verifica l’accesso di Denoti in Salute → Profilo → App. Puoi sempre inserire i dati manualmente.';

  @override
  String get healthError => 'Lettura dei dati non riuscita. Riprova.';

  @override
  String get healthCancelled => 'Richiesta annullata.';

  @override
  String get healthSleepWindow =>
      'Il sonno notturno viene conteggiato nel giorno del risveglio. Puoi aggiungere i sonnellini separatamente.';

  @override
  String get healthOverlap =>
      'Gli allenamenti sovrapposti sono esclusi dal totale.';

  @override
  String get healthWalking => 'Camminata';

  @override
  String get healthRunning => 'Corsa';

  @override
  String get healthCycling => 'Ciclismo';

  @override
  String get healthSwimming => 'Nuoto';

  @override
  String get healthOtherWorkout => 'Altro allenamento';

  @override
  String get healthTotal => 'Totale';

  @override
  String get healthPreview => 'Anteprima';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Allenamento della forza';

  @override
  String get healthHiking => 'Escursionismo';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthHiit => 'Intervalli ad alta intensità';

  @override
  String get healthElliptical => 'Ellittica';

  @override
  String get healthRowing => 'Canottaggio';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Aggiungi alla giornata';

  @override
  String get healthSkip => 'Ignora';

  @override
  String get healthAdded => 'Aggiunto alla giornata';

  @override
  String get healthSkipped => 'Ignorato';

  @override
  String get healthKeep => 'Mantieni la voce manuale';

  @override
  String get healthSeparate => 'Conta separatamente';

  @override
  String get healthConflict => 'Già conteggiato?';

  @override
  String get healthConflictHint =>
      'Se si tratta di un altro allenamento, contalo separatamente. La voce e il timer resteranno invariati.';

  @override
  String get healthManual => 'Voce manuale';

  @override
  String get healthReplace => 'Sostituire l’allenamento che si sovrappone?';

  @override
  String get healthReplaceHint =>
      'Solo l’allenamento selezionato verrà incluso nel totale.';

  @override
  String get healthShowSport => 'Mostra “Esercizio” in “La mia giornata”';

  @override
  String get healthClear => 'Cancella le scelte sugli allenamenti';

  @override
  String get healthClearHint =>
      'Cancellare tutte le scelte salvate per questo diario su questo iPhone? I dati di Salute e le voci manuali resteranno invariati.';

  @override
  String get healthMissing =>
      'Alcuni allenamenti confermati non sono disponibili. Controlla le registrazioni e le autorizzazioni nell’app Salute.';

  @override
  String get healthClearDay => 'Cancella le scelte del giorno';

  @override
  String get healthClearDayHint =>
      'Cancellare le scelte sugli allenamenti di questa giornata su questo iPhone? Le voci manuali e i dati di Salute resteranno invariati.';

  @override
  String get healthWorkoutHint =>
      'Su questo iPhone, in “Esercizio” appaiono solo gli allenamenti confermati. I tuoi dati sanitari non vengono mai inviati al server.';

  @override
  String get healthFrom => 'Da Salute di Apple';

  @override
  String get healthReview => 'Rivedi allenamenti';

  @override
  String get healthNight => 'Sonno notturno';

  @override
  String get healthNap => 'Sonnellino';

  @override
  String get healthReviewSleep => 'Rivedi il sonno';

  @override
  String get healthSleepHint =>
      'Su questo iPhone, in “Sonno” appaiono solo le registrazioni confermate. I dati restano sul dispositivo.';

  @override
  String get healthSleepManual =>
      'C’è già una voce manuale. Puoi mantenerla o mostrare separatamente il sonno registrato dall’app Salute. Il tempo viene conteggiato una sola volta.';

  @override
  String get healthSleepSeparate => 'Mostra separatamente';

  @override
  String get healthSleepOverlap =>
      'Scegli una sola fonte per ogni periodo di sonno.';

  @override
  String get healthSleepReplace =>
      'Sostituire la fonte scelta per questo periodo di sonno?';

  @override
  String get healthShowSleep => 'Mostra “Sonno” in “La mia giornata”';

  @override
  String get healthSleepMissing =>
      'Alcune registrazioni del sonno non sono disponibili. Controlla i dati e le autorizzazioni nell’app Salute.';

  @override
  String get healthClearSleep => 'Cancella le scelte sul sonno';

  @override
  String get healthClearSleepDay =>
      'Cancella le scelte sul sonno di questa giornata';

  @override
  String get healthClearSleepHint =>
      'Cancellare le scelte sul sonno per questo diario su questo iPhone? Le voci manuali e i dati di Salute resteranno invariati.';

  @override
  String get healthClearSleepDayHint =>
      'Cancellare le scelte sul sonno di questa giornata? Le voci manuali e i dati di Salute resteranno invariati.';

  @override
  String get healthAsNap => 'Segna come sonnellino';

  @override
  String get healthAsNight => 'Segna come sonno notturno';
}
