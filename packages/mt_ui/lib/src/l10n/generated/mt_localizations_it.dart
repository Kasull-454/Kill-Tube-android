// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'mt_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class MTLocalizationsIt extends MTLocalizations {
  MTLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get about => 'Informazioni';

  @override
  String get aboutApp => 'Informazioni sull\'app';

  @override
  String get aboutDescriptionLite =>
      'Un\'app leggera e veloce che scarica video da molte piattaforme tramite il tuo server Kill-Tube, li porta sul dispositivo e poi ripulisce il server, con player e playlist integrati.';

  @override
  String get aboutDescriptionSuper =>
      'L\'edizione per chi gestisce il server: un\'unica libreria tra server e dispositivo, streaming, tag, disponibilità offline, download in blocco e cambio dell\'indirizzo del server.';

  @override
  String get activeDownloads => 'Download attivi';

  @override
  String activeDownloadsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count download in corso',
      one: '1 download in corso',
    );
    return '$_temp0';
  }

  @override
  String get activeDownloadsSheet => 'Download attivi';

  @override
  String get activeNow => 'Attivo ora';

  @override
  String get addEndpoint => 'Aggiungi indirizzo';

  @override
  String get addLinkFab => 'Aggiungi link';

  @override
  String get addTo => 'Aggiungi a…';

  @override
  String get addToFavorites => 'Aggiungi ai preferiti';

  @override
  String get addToPlaylist => 'Aggiungi alla playlist';

  @override
  String get addUrl => 'Aggiungi URL';

  @override
  String addedNToServer(int count) {
    return '$count aggiunti al server';
  }

  @override
  String get addedToFavorites => 'Aggiunto ai preferiti';

  @override
  String addedToPlaylistCount(int count) {
    return '$count aggiunti alla playlist';
  }

  @override
  String get addingToServer => 'Invio al server…';

  @override
  String get allDownloadsFinished => 'Tutti i download sono finiti!';

  @override
  String get allPlatforms => 'Tutte le piattaforme';

  @override
  String get alreadyInPlaylist => 'Già aggiunto';

  @override
  String get alreadySubscribed => 'Segui già questo canale';

  @override
  String get appTitle => 'Kill-Tube';

  @override
  String audioChannels(int count) {
    return '$count canali';
  }

  @override
  String get audioMono => 'Mono';

  @override
  String get audioOnly => 'Solo audio';

  @override
  String get audioStereo => 'Stereo';

  @override
  String get authHelper => 'Lascia vuoto per i server aperti (senza password)';

  @override
  String get authentication => 'Autenticazione (facoltativa)';

  @override
  String get autoBuilt => 'Automatica';

  @override
  String get autoCheckUpdates => 'Controlla automaticamente';

  @override
  String get autoCheckUpdatesHelp =>
      'Cerca una nuova versione in background circa due volte al giorno.';

  @override
  String get autoRestoreSuccess => 'Dati ripristinati dal backup!';

  @override
  String get autoRetry => 'Riprova quando torna la rete';

  @override
  String get autoRetryHelp =>
      'Ciò che è fallito per una caduta di rete viene riprovato da solo quando la rete torna. I rifiuti del server non vengono riprovati: ripeterli uguali fallirebbe di nuovo.';

  @override
  String get autoSwitchDisabledHint =>
      'Il cambio automatico è spento: l\'app usa l\'unico URL del server delle Impostazioni.';

  @override
  String get autoUrlSwitching => 'Cambio automatico dell\'URL';

  @override
  String get autoUrlSwitchingDesc =>
      'Usa l\'URL locale quando è raggiungibile e le connessioni esterne altrove';

  @override
  String get availability => 'Disponibilità';

  @override
  String get availabilityOffline => 'Offline (copia locale)';

  @override
  String get availabilityServer => 'Server (streaming)';

  @override
  String get availableOfflineNow => 'Ora disponibile offline';

  @override
  String get backgroundDownload => 'Download dei file in background...';

  @override
  String get backupNote =>
      'Include playlist, tag, indice offline, link delle copertine e impostazioni. Password e nomi utente non vengono mai salvati, e i file multimediali non sono inclusi.';

  @override
  String get backupSettings => 'Backup di tutti i dati';

  @override
  String get backupSettingsSubtitle =>
      'Sette copie datate che si rinnovano da sole: ripristinane una qualsiasi o esportala per condividerla';

  @override
  String backupSuccess(Object path) {
    return 'Backup salvato in: $path';
  }

  @override
  String backupsKept(int count) {
    return '$count backup conservati';
  }

  @override
  String get batchDownloadSelected => 'Scarica i selezionati';

  @override
  String get batchLoading => 'Lettura della playlist…';

  @override
  String get batchNothingSelected => 'Seleziona almeno un elemento';

  @override
  String get batchSaveToDevice => 'Salva una copia sul dispositivo';

  @override
  String batchSelectedOf(int selected, int total) {
    return '$selected di $total selezionati';
  }

  @override
  String get batchThisVideoOnly => 'Scarica solo questo video';

  @override
  String get batchTitle => 'Download in blocco';

  @override
  String bitrateKbps(String value) {
    return '$value kb/s';
  }

  @override
  String bitrateMbps(String value) {
    return '$value Mb/s';
  }

  @override
  String get builtWith => 'Realizzata con';

  @override
  String get cancel => 'Annulla';

  @override
  String get changeQuality => 'Cambia qualità';

  @override
  String get channelUrl => 'Link del canale o della playlist';

  @override
  String get channelUrlHint => 'https://www.youtube.com/@nome';

  @override
  String get checkEvery => 'Ogni quanto controllare';

  @override
  String get checkForUpdates => 'Controlla aggiornamenti';

  @override
  String get checkNow => 'Controlla ora';

  @override
  String get checkQueued =>
      'Controllo in corso. Le novità compariranno nella libreria.';

  @override
  String get chooseOptions => 'Opzioni';

  @override
  String get cleaningServer => 'Pulizia del server...';

  @override
  String get clear => 'Cancella';

  @override
  String get clearLogs => 'Cancella i log';

  @override
  String get clearLogsConfirm => 'Eliminare tutti i log di diagnostica?';

  @override
  String get clipboardFound => 'C\'è un link pronto negli appunti';

  @override
  String get clipboardLinkReady => 'Incolla link';

  @override
  String get closePlayer => 'Chiudi il player';

  @override
  String get compactView => 'Vista compatta';

  @override
  String get compatiblePlayback => 'Massima compatibilità di riproduzione';

  @override
  String get compatiblePlaybackHelp =>
      'Chiede al server H.264/AAC, che ogni telefono decodifica in hardware. Senza, YouTube può fornire AV1, che molti dispositivi mostrano come un\'immagine rovinata. Spegnendola si ottiene la risoluzione più alta a scapito della compatibilità.';

  @override
  String get completed => 'Completato';

  @override
  String get connectionFailed => 'Connessione non riuscita';

  @override
  String get connectionSuccessful => 'Connesso: impostazioni salvate';

  @override
  String get continueAsAudio => 'Continua come audio';

  @override
  String get continueAsAudioBody =>
      'Continuare ad ascoltarlo come audio dallo stesso secondo?';

  @override
  String get continueAsAudioNo => 'No, ferma';

  @override
  String get continueAsAudioTitle => 'Continuare in background?';

  @override
  String get cookies => 'Cookie';

  @override
  String get cookiesAbsent => 'Il server non ha cookie';

  @override
  String get cookiesDelete => 'Elimina i cookie';

  @override
  String get cookiesDeleteBody =>
      'Il server smette di usarli e le piattaforme che richiedevano l\'accesso rifiuteranno di nuovo.';

  @override
  String get cookiesDeleted => 'Cookie eliminati dal server';

  @override
  String get cookiesHelp =>
      'Nel browser usa un\'estensione che esporta i cookie in formato Netscape, un file per piattaforma, e scegli qui i file. Il server li userà per ogni download, e yt-dlp decide quando servono. I cookie scadono: se un download torna a fallire, di solito è ora di esportarli di nuovo.';

  @override
  String get cookiesNotNetscape =>
      'Nessuno di questi file contiene cookie in formato Netscape';

  @override
  String get cookiesPresent => 'Il server ha i cookie';

  @override
  String get cookiesPrivacy =>
      'Il file va direttamente al tuo server e non viene mai salvato su questo telefono. Contiene le credenziali dei tuoi account: caricalo solo su un server tuo.';

  @override
  String get cookiesReplace => 'Sostituisci i file dei cookie';

  @override
  String get cookiesReplaceNote =>
      'Ogni caricamento sostituisce l\'intero file dei cookie del server. Per tenere più piattaforme, scegli ogni volta tutti i loro file insieme, anche quelli inviati prima. Per sceglierne più di uno, tieni premuto il primo file.';

  @override
  String cookiesSentFor(String sites) {
    return 'Cookie inviati per: $sites';
  }

  @override
  String get cookiesSubtitle =>
      'Per le piattaforme che non scaricano senza accesso';

  @override
  String get cookiesTooLarge =>
      'Il file supera 1 MB, più di quanto il server accetti.';

  @override
  String get cookiesUnknown => 'Questo Kill-Tube non sa dire se ha i cookie';

  @override
  String get cookiesUpload => 'Scegli i file dei cookie';

  @override
  String get cookiesUploaded => 'Cookie inviati al server';

  @override
  String get cookiesWhat =>
      'Alcune piattaforme non consegnano un video se la richiesta non sembra quella di un browser con accesso. Un file di cookie esportato dal browser dà questo al server.';

  @override
  String get copiedToClipboard => 'Copiato negli appunti';

  @override
  String get copyright => '© 2026 Yasir Sagheer';

  @override
  String get couldNotLoadPlaylist =>
      'Impossibile caricare questa playlist. Controlla l\'URL e la connessione.';

  @override
  String get create => 'Crea';

  @override
  String get createPlaylist => 'Crea playlist';

  @override
  String get creator => 'Autore';

  @override
  String get defaultQuality => 'Qualità video predefinita';

  @override
  String get delete => 'Elimina';

  @override
  String get deleteFromServer => 'Elimina dal server';

  @override
  String get deleteFromServerConfirm => 'Rimuovere questo elemento dal server?';

  @override
  String deleteMultipleConfirm(int count) {
    return 'Eliminare $count video?\n\nI file verranno rimossi dal dispositivo.';
  }

  @override
  String deletePlaylistConfirm(Object name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String get deleteSelected => 'Elimina selezionati';

  @override
  String get deleteTag => 'Elimina tag';

  @override
  String deleteTagConfirm(Object tag) {
    return 'Eliminare il tag \"$tag\" da tutti gli elementi? I video non vengono eliminati.';
  }

  @override
  String get deleteVideo => 'Elimina video';

  @override
  String deleteVideoConfirm(Object title) {
    return 'Eliminare \"$title\"?\n\nIl file verrà rimosso dal dispositivo.';
  }

  @override
  String deletedCount(Object count) {
    return '$count eliminati';
  }

  @override
  String get deletedFromServer => 'Eliminato dal server';

  @override
  String deletedTitle(Object title) {
    return 'Eliminato: $title';
  }

  @override
  String get deselectAll => 'Deseleziona tutto';

  @override
  String get details => 'Dettagli';

  @override
  String get developer => 'Sviluppatore';

  @override
  String get developerName => 'Yasir Sagheer';

  @override
  String get diagnosticLogs => 'Log di diagnostica';

  @override
  String get diagnosticLogsSubtitle =>
      'Visualizza, cerca e condividi i log dell\'app (anonimizzati)';

  @override
  String get disclaimer => 'Avvertenza';

  @override
  String get disclaimerText =>
      'Questa app è un client per il server Kill-Tube. Lo sviluppatore non è responsabile dell\'uso che ne fanno gli utenti. Rispetta le leggi sul diritto d\'autore e i termini di servizio delle piattaforme.';

  @override
  String get dismiss => 'Chiudi';

  @override
  String get done => 'Fatto';

  @override
  String get download => 'Scarica';

  @override
  String get downloadComplete => 'Download completato';

  @override
  String get downloadCompleteTitle => 'Completato!';

  @override
  String get downloadDate => 'Data di download';

  @override
  String get downloadFailed => 'Download non riuscito';

  @override
  String get downloadFailedTitle => 'Download non riuscito';

  @override
  String get downloadNow => 'Scarica';

  @override
  String get downloadStarted => 'Download avviato...';

  @override
  String downloadStartedQuality(Object quality) {
    return 'Download avviato · $quality';
  }

  @override
  String get downloading => 'Download in corso...';

  @override
  String get downloadingTitle => 'Download in corso';

  @override
  String get editSubscription => 'Modifica';

  @override
  String get emptyLibraryMessage =>
      'Aggiungi il link di un video o trascina verso il basso per aggiornare.';

  @override
  String get emptyPlaylist => 'Playlist vuota';

  @override
  String get emptyPlaylistMessage => 'Aggiungi video dalla libreria';

  @override
  String get endpointUrl => 'URL dell\'indirizzo';

  @override
  String get enterFullscreen => 'Schermo intero';

  @override
  String get errAuth => 'Nome utente o password errati';

  @override
  String get errNetwork => 'Impossibile raggiungere il server';

  @override
  String get errNoApi => 'L\'indirizzo risponde ma non ha l\'API di Kill-Tube';

  @override
  String get errNotKillTube => 'Questo indirizzo non è un server Kill-Tube';

  @override
  String get errPlatformBlocked =>
      'La piattaforma richiede l\'accesso: chi gestisce il server deve aggiornare i cookie';

  @override
  String get errPlatformBlockedCookies =>
      'La piattaforma richiede l\'accesso: inviagli un file di cookie da Impostazioni → Cookie';

  @override
  String get errPollTimeout => 'Il server ci ha messo troppo: riprova';

  @override
  String errServer(Object message) {
    return 'Errore del server: $message';
  }

  @override
  String errorGeneric(Object message) {
    return 'Errore: $message';
  }

  @override
  String get every30Minutes => 'Ogni 30 minuti';

  @override
  String everyHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ogni $count ore',
      one: 'Ogni ora',
    );
    return '$_temp0';
  }

  @override
  String get exitFullscreen => 'Esci dallo schermo intero';

  @override
  String get exportShare => 'Esporta e condividi';

  @override
  String get exportShareSubtitle =>
      'Una copia datata da inviare o conservare altrove';

  @override
  String get externalNetworkDesc =>
      'Quando l\'URL locale non è raggiungibile, l\'app si collega al primo URL raggiungibile qui sotto, dall\'alto verso il basso.';

  @override
  String get externalNetworkSection => 'Rete esterna';

  @override
  String get externalPlayerShort => 'Altro player';

  @override
  String get failed => 'Non riuscito';

  @override
  String get failedToLoadPlaylist => 'Impossibile caricare la playlist';

  @override
  String get favorites => 'Preferiti';

  @override
  String get file => 'File';

  @override
  String get fileName => 'Nome del file';

  @override
  String get fileSize => 'Dimensione del file';

  @override
  String get filterAll => 'Tutti';

  @override
  String get filterAudio => 'Audio';

  @override
  String get filterOffline => 'Offline';

  @override
  String get filterServer => 'Server';

  @override
  String get filterVideo => 'Video';

  @override
  String get follow => 'Segui';

  @override
  String get followChannel => 'Segui un canale';

  @override
  String get format => 'Formato';

  @override
  String framesPerSecond(int count) {
    return '$count fps';
  }

  @override
  String get helpAboutField => 'Informazioni su questo campo';

  @override
  String get inPlaylists => 'Nelle playlist';

  @override
  String get invalidUrl => 'Inserisci un link valido';

  @override
  String get itemOptions => 'Opzioni dell\'elemento';

  @override
  String get itemUnavailable => 'Non più disponibile';

  @override
  String knownVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count video noti',
      one: '1 video noto',
      zero: 'Ancora nessun video noto',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Lingua';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get languageSystemHint => 'Segue la lingua del telefono';

  @override
  String lastBackup(String when) {
    return 'Ultimo backup $when';
  }

  @override
  String lastCheckedAt(String when) {
    return 'Ultimo controllo $when';
  }

  @override
  String get latestAdditions => 'Ultime aggiunte';

  @override
  String get licensedUnder => 'Distribuita con licenza GPL-3.0';

  @override
  String get licenses => 'Licenze open source';

  @override
  String get listSeparator => ', ';

  @override
  String get listenInBackground => 'Ascolta in background';

  @override
  String get localCopyRemoved => 'Copia locale rimossa';

  @override
  String get localNetworkDesc =>
      'L\'app si collega al server tramite questo URL quando è raggiungibile.';

  @override
  String get localNetworkSection => 'Rete locale';

  @override
  String get localUrlLabel => 'URL locale del server';

  @override
  String get lockTouch => 'Blocca il tocco';

  @override
  String get logsEmpty => 'Il log è vuoto';

  @override
  String get logsSanitizedNote =>
      'Link, indirizzi e credenziali vengono rimossi prima della condivisione';

  @override
  String get madeOffline => 'Salvato per l\'uso offline';

  @override
  String get makeOffline => 'Rendi disponibile offline';

  @override
  String get manageTags => 'Gestisci tag';

  @override
  String get materialYou => 'Colori Material You';

  @override
  String get materialYouHelp =>
      'Prende il colore d\'accento dallo sfondo, come lo sceglie Android 12 e successivi. Lo sfondo resta nero o bianco.';

  @override
  String get mediaAccessBlockedMessage =>
      'Android non lo chiederà più. Attiva foto e video per questa app nelle impostazioni di sistema, poi torna qui.';

  @override
  String get mediaAccessGrant => 'Consenti';

  @override
  String get mediaAccessMessage =>
      'I tuoi download sono nella cartella Download del telefono, e Android chiede il tuo permesso prima che l\'app possa elencarli.';

  @override
  String get mediaAccessOpenSettings => 'Apri impostazioni';

  @override
  String get mediaAccessTitle =>
      'Consenti l\'accesso ai tuoi contenuti multimediali';

  @override
  String get metubeCredit =>
      'Il server self-hosted di cui questa app è un client';

  @override
  String get modeAutoNext => 'Automatico';

  @override
  String get modeRepeatAll => 'Ripeti tutto';

  @override
  String get modeRepeatOne => 'Ripeti uno';

  @override
  String get modeStopAtEnd => 'Ferma alla fine';

  @override
  String get navLibrary => 'Libreria';

  @override
  String get navMyDownloads => 'I miei download';

  @override
  String get navPlaylists => 'Playlist';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get needsAttention => 'Richiede la tua attenzione';

  @override
  String get networkSettings => 'Reti';

  @override
  String get networkSettingsSubtitle =>
      'Cambio automatico tra URL locale ed esterno del server';

  @override
  String get neverChecked => 'Non ancora controllato';

  @override
  String newFromSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novità dai canali che segui',
      one: '1 novità da un canale che segui',
    );
    return '$_temp0';
  }

  @override
  String get newPlaylistAction => 'Nuova playlist';

  @override
  String get newTagHint => 'Nuovo tag';

  @override
  String get next => 'Avanti';

  @override
  String get noBackupsYet => 'Ancora nessun backup';

  @override
  String get noDownloads => 'Nessun download';

  @override
  String get noDownloadsMessage =>
      'I video scaricati compariranno qui.\nCondividi il link di un video o usa il pulsante Aggiungi URL.';

  @override
  String get noExternalPlayer => 'Nessun player esterno su questo dispositivo';

  @override
  String get noLogsFound => 'Nessun log trovato';

  @override
  String get noPlayableSource =>
      'Questo elemento non ha una sorgente riproducibile';

  @override
  String get noPlaylistsMessage =>
      'Crea una playlist per organizzare i tuoi video';

  @override
  String get noResults => 'Nessun risultato';

  @override
  String get noResultsMessage => 'Nessun elemento corrisponde alla ricerca.';

  @override
  String get noServerMessage =>
      'Inserisci l\'indirizzo del tuo server Kill-Tube nelle Impostazioni per iniziare a scaricare';

  @override
  String get noServerTitle => 'Ancora nessun server';

  @override
  String get noTagsYet => 'Ancora nessun tag. Creane uno qui sotto.';

  @override
  String get noVideosFound => 'La tua libreria è vuota';

  @override
  String get noWarranty => 'Fornita così com\'è, senza alcuna garanzia.';

  @override
  String get notAffiliated =>
      'Kill-Tube è un fork personale non ufficiale: non affiliato né approvato dagli autori delle app e del server da cui deriva, né da yt-dlp.';

  @override
  String get nothingHereYet => 'Ancora niente qui';

  @override
  String get notifyArrivals => 'Avvisami di ciò che arriva da solo';

  @override
  String get notifyArrivalsDesc =>
      'Un avviso quando i nuovi video di un canale che segui arrivano sul server. Compare quando apri l\'app, ci torni o aggiorni la libreria, non mentre l\'app è in background.';

  @override
  String get nowPlaying => 'In riproduzione';

  @override
  String get offlineSmartList => 'Offline';

  @override
  String get ok => 'OK';

  @override
  String get onServerPhase => 'Sul server';

  @override
  String onServerProgress(Object percent) {
    return 'Sul server · $percent%';
  }

  @override
  String get onlyNewVideos =>
      'Viene scaricato solo ciò che compare da ora in poi. I video già presenti sul canale restano dove sono.';

  @override
  String get openChannel => 'Apri il canale';

  @override
  String get openInExternalPlayer => 'Apri in un altro player';

  @override
  String get openOriginalLink => 'Apri il link originale';

  @override
  String get password => 'Password';

  @override
  String get pasteUrlHint => 'Incolla qui il link…';

  @override
  String get pause => 'Pausa';

  @override
  String get pauseSubscription => 'Metti in pausa';

  @override
  String percentValue(Object percent) {
    return '$percent%';
  }

  @override
  String get pickAnotherFile => 'Da un altro file…';

  @override
  String get pickAnotherFileSubtitle =>
      'Un backup da un altro telefono o da una versione precedente';

  @override
  String get pinPlaylist => 'Fissa in alto';

  @override
  String get platform => 'Piattaforma';

  @override
  String platformCount(Object name, int count) {
    return '$name · $count';
  }

  @override
  String get platformOther => 'Altro';

  @override
  String get play => 'Riproduci';

  @override
  String get playAll => 'Riproduci tutto';

  @override
  String get playModeLabel => 'Modalità';

  @override
  String get playbackSpeed => 'Velocità di riproduzione';

  @override
  String get playerError => 'Impossibile riprodurre questo file';

  @override
  String get playingFromDevice => 'In riproduzione dal dispositivo';

  @override
  String get playlist => 'Playlist';

  @override
  String get playlistCreated => 'Playlist creata';

  @override
  String get playlistDeleted => 'Playlist eliminata';

  @override
  String get playlistDetails => 'Dettagli della playlist';

  @override
  String get playlistName => 'Nome della playlist';

  @override
  String get playlistNameHint => 'La mia playlist';

  @override
  String playlistOf(int current, int total) {
    return '$current / $total';
  }

  @override
  String get playlists => 'Playlist';

  @override
  String get preferences => 'Preferenze';

  @override
  String get previous => 'Precedente';

  @override
  String get pullingToDevice => 'Salvataggio sul dispositivo…';

  @override
  String pullingToDeviceProgress(Object percent) {
    return 'Salvataggio sul dispositivo · $percent%';
  }

  @override
  String get quality => 'Qualità';

  @override
  String get quality1080 => '1080p';

  @override
  String get quality480 => '480p';

  @override
  String get quality720 => '720p';

  @override
  String get qualityAudio => 'Audio';

  @override
  String get qualityBest => 'Migliore';

  @override
  String get qualityHelper =>
      'Usata dal download rapido, dai download di intere playlist e da \"Scarica\" nella barra degli appunti, ed è l\'opzione preselezionata nel foglio per aggiungere un link. Conta quindi che il download rapido sia acceso o no.';

  @override
  String get qualityReading => 'Lettura del file…';

  @override
  String get qualityUnavailable => 'Non disponibile';

  @override
  String get qualityVideo => 'Video';

  @override
  String queueItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '1 elemento',
      zero: 'Nessun elemento',
    );
    return '$_temp0';
  }

  @override
  String get queueLabel => 'Coda';

  @override
  String get queued => 'In coda';

  @override
  String get queuedSection => 'In attesa';

  @override
  String get quickDownload => 'Download rapido';

  @override
  String get quickDownloadHelp =>
      'Un link condiviso o incollato inizia subito a scaricarsi alla qualità predefinita, senza foglio di opzioni. Le qualità numeriche valgono solo per YouTube: il resto si scarica alla qualità migliore, e un predefinito \"solo audio\" vale ovunque.';

  @override
  String get reelsEndBack => 'Torna alla libreria';

  @override
  String get reelsEndContinue => 'Continua col resto della lista';

  @override
  String get reelsEndReplay => 'Ricomincia dall\'inizio';

  @override
  String get reelsEndTitle => 'Fine degli short';

  @override
  String get reelsSwipeHint => 'Scorri in alto per il prossimo short';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get remove => 'Rimuovi';

  @override
  String get removeFromFavorites => 'Rimuovi dai preferiti';

  @override
  String get removeLocalCopy => 'Rimuovi la copia locale';

  @override
  String removeUnavailable(int count) {
    return 'Rimuovi $count non disponibili';
  }

  @override
  String get removedFromFavorites => 'Rimosso dai preferiti';

  @override
  String get removedFromPlaylist => 'Rimosso dalla playlist';

  @override
  String get rename => 'Rinomina';

  @override
  String get renameTag => 'Rinomina tag';

  @override
  String get reportBug => 'Segnala un problema';

  @override
  String get restoreConfirm =>
      'Ripristinare i dati dal file di backup? Playlist, tag e impostazioni attuali verranno sovrascritti.';

  @override
  String get restoreData => 'Ripristina';

  @override
  String get restoreFailed =>
      'Ripristino non riuscito: file di backup non valido';

  @override
  String get restoreSettings => 'Ripristina tutti i dati';

  @override
  String get restoreSuccess => 'Dati ripristinati';

  @override
  String resultsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risultati',
      one: '1 risultato',
    );
    return '$_temp0';
  }

  @override
  String get resumeSubscription => 'Riprendi';

  @override
  String get retry => 'Riprova';

  @override
  String get saveSettings => 'Salva impostazioni';

  @override
  String get saveToDevice => 'Salva sul dispositivo';

  @override
  String get savedOnDevice => 'Salvato sul dispositivo';

  @override
  String get searchLogs => 'Cerca nei log…';

  @override
  String get searchVideos => 'Cerca video...';

  @override
  String get seekBackward10 => 'Indietro di 10 secondi';

  @override
  String get seekForward10 => 'Avanti di 10 secondi';

  @override
  String get selectAll => 'Seleziona tutto';

  @override
  String selected(int count) {
    return '$count selezionati';
  }

  @override
  String selectedCount(int count) {
    return '$count selezionati';
  }

  @override
  String get serverConfiguration => 'Configurazione del server';

  @override
  String serverFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file sul server',
      one: '1 file sul server',
      zero: 'Nessun file sul server',
    );
    return '$_temp0';
  }

  @override
  String get serverKeepsFilesBody =>
      'La voce della cronologia viene rimossa ma il file resta su disco, e il server si riempie. Imposta DELETE_FILE_ON_TRASHCAN=true sul container di Kill-Tube.';

  @override
  String get serverKeepsFilesTitle => 'Il tuo server non elimina i file';

  @override
  String serverQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in coda',
      one: '1 in coda',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get serverStatusChecking => 'Controllo della connessione…';

  @override
  String get serverStatusConnected => 'Connesso al server';

  @override
  String get serverStatusOffline => 'Server non raggiungibile';

  @override
  String get serverStatusUnconfigured => 'Nessun server configurato';

  @override
  String get serverUnreachableLocalHint =>
      'I video salvati su questo telefono si possono ancora riprodurre.';

  @override
  String get serverUrl => 'URL del server (Kill-Tube)';

  @override
  String get serverUrlHelpBody =>
      'L\'indirizzo del tuo server Kill-Tube, per esempio http://192.168.1.10:8081. Usa l\'IP della rete locale per l\'HTTP semplice a casa, o un indirizzo HTTPS (per esempio un Cloudflare Tunnel) per l\'accesso da fuori.';

  @override
  String get serverUrlHelpTitle => 'Informazioni sull\'URL del server';

  @override
  String get serverUrlHint => 'http://192.168.1.5:8086 o https://dominio.it';

  @override
  String get serverUrlRequired => 'L\'URL del server è obbligatorio';

  @override
  String serverVersionLabel(String version) {
    return 'Kill-Tube $version';
  }

  @override
  String serverVersionOutdated(String latest) {
    return 'Aggiornamento disponibile: $latest';
  }

  @override
  String get serverVersionUnknown => 'Versione sconosciuta';

  @override
  String get settings => 'Impostazioni';

  @override
  String get settingsSaved => 'Impostazioni salvate';

  @override
  String get setupServer => 'Configura il server';

  @override
  String get share => 'Condividi';

  @override
  String get shareLogs => 'Condividi i log';

  @override
  String get shareSelected => 'Condividi selezionati';

  @override
  String get shortsFilter => 'Short';

  @override
  String showChannel(String channel) {
    return 'Tutto da $channel';
  }

  @override
  String get shuffle => 'Casuale';

  @override
  String get signInRequired => 'Accesso richiesto';

  @override
  String get signInRequiredHint =>
      'Il server ha rifiutato le credenziali salvate. Aggiorna nome utente e password nelle impostazioni.';

  @override
  String get size => 'Dimensione';

  @override
  String get smartPlaylists => 'Playlist intelligenti';

  @override
  String get sortBy => 'Ordina per';

  @override
  String get sortLargest => 'Più grandi';

  @override
  String get sortNameAZ => 'Nome A–Z';

  @override
  String get sortNameZA => 'Nome Z–A';

  @override
  String get sortNewest => 'Più recenti';

  @override
  String get sortOldest => 'Meno recenti';

  @override
  String get sortSmallest => 'Più piccoli';

  @override
  String get sortedByLastPlayed => 'Per ultima riproduzione';

  @override
  String get source => 'Sorgente';

  @override
  String get sourceCode => 'Codice sorgente';

  @override
  String get startDownload => 'Avvia download';

  @override
  String get status => 'Stato';

  @override
  String get streamingFromServer => 'Streaming dal server';

  @override
  String subscriptionAdded(String name) {
    return 'Ora segui $name';
  }

  @override
  String get subscriptionName => 'Nome';

  @override
  String get subscriptionPaused => 'In pausa';

  @override
  String get subscriptionQuality => 'Qualità per questo canale';

  @override
  String get subscriptionQualityHelp =>
      'Il server mantiene la qualità scelta quando inizi a seguire, e non permette di cambiarla. Per cambiarla: Controlla ora, poi smetti di seguire e segui di nuovo.\n\n\"Migliore\" può voler dire 4K in formato AV1. I telefoni recenti lo riproducono fluido; se vedi scatti, il tuo telefono non decodifica AV1 in hardware: scegli 1080p, o attiva \"Massima compatibilità di riproduzione\" prima di seguire.';

  @override
  String get subscriptionQualityNote =>
      'Non si può cambiare dopo aver iniziato a seguire.';

  @override
  String get subscriptions => 'Iscrizioni';

  @override
  String get subscriptionsEmpty => 'Ancora nessun canale seguito';

  @override
  String get subscriptionsEmptyBody =>
      'Segui un canale e il server scarica da solo ogni nuovo video, direttamente nella tua libreria. Ciò che è già sul canale resta dov\'è.';

  @override
  String get subscriptionsSubtitle => 'I canali che il server segue per te';

  @override
  String get subscriptionsUnsupported =>
      'Questo Kill-Tube è più vecchio delle iscrizioni';

  @override
  String get subscriptionsUnsupportedBody =>
      'Aggiorna il container di Kill-Tube a una versione con le iscrizioni ai canali, poi torna qui. Il resto dell\'app non cambia.';

  @override
  String get tagActionsHint =>
      'Tieni premuto un tag per rinominarlo o eliminarlo.';

  @override
  String get tags => 'Tag';

  @override
  String get tagsOnServer =>
      'Salvati sul server, accanto al video: la pagina web e le altre app vedono gli stessi tag.';

  @override
  String get tagsOpenFiltered => 'Apre la libreria filtrata';

  @override
  String get tagsSaveFailed => 'Impossibile salvare i tag sul server';

  @override
  String get testingConnection => 'Prova della connessione…';

  @override
  String get theme => 'Tema';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get titleFilter => 'Scarica solo i titoli che contengono';

  @override
  String get titleFilterHelp =>
      'Il server scarica un nuovo video di questo canale solo se il titolo contiene ciò che scrivi qui.\n\n• Basta una parola: Puntata\n• Una tra più parole: Puntata|Parte (la | vuol dire \"oppure\")\n• Maiuscole e minuscole contano: puntata non trova Puntata. Scrivi [Pp]untata, o entrambe le parole.\n\nUn video escluso dal filtro conta come visto per sempre: togliendo il filtro più tardi si scarica ciò che viene dopo, non ciò che è stato saltato.';

  @override
  String get titleFilterHelper =>
      'Più parole: separale con | . Lascia vuoto per tutto.';

  @override
  String get titleFilterHint => 'es. Puntata';

  @override
  String get titleLabel => 'Titolo';

  @override
  String totalDuration(Object duration) {
    return 'Totale: $duration';
  }

  @override
  String get transcript => 'Trascrizione';

  @override
  String get transcriptFind => 'Cerca nella trascrizione';

  @override
  String get transcriptFull => 'Trascrizione completa';

  @override
  String transcriptMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corrispondenze',
      one: '1 corrispondenza',
      zero: 'Nessuna corrispondenza',
    );
    return '$_temp0';
  }

  @override
  String get transcriptNextMatch => 'Corrispondenza successiva';

  @override
  String get transcriptPreviousMatch => 'Corrispondenza precedente';

  @override
  String transcriptSaidMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Detto altre $count volte',
      one: 'Detto un\'altra volta',
    );
    return '$_temp0';
  }

  @override
  String transcriptsClips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clip',
      one: '1 clip',
      zero: 'Ancora nessuna clip',
    );
    return '$_temp0';
  }

  @override
  String get transcriptsDeleteAll => 'Elimina tutto';

  @override
  String get transcriptsDeleteBody =>
      'Vengono rimosse da questo telefono. Solo un file che hai esportato può riportarle.';

  @override
  String get transcriptsDeleteTitle => 'Eliminare tutte le trascrizioni?';

  @override
  String transcriptsDisableBody(String size) {
    return 'Le trascrizioni salvate ($size) restano su questo telefono finché non le elimini.';
  }

  @override
  String get transcriptsDisableTitle => 'Smettere di cercare nelle clip?';

  @override
  String get transcriptsEnable => 'Attiva';

  @override
  String get transcriptsEnableBody =>
      'Prima di scaricare ogni clip di YouTube che aggiungi, l\'app prende le sue parole dal tuo server, nella lingua dell\'app e in inglese (fino a 40 secondi), e le tiene solo su questo telefono. Le clip già nella libreria sono incluse solo se il server ha salvato i sottotitoli accanto (la guida di configurazione spiega come). Puoi spegnerla in qualsiasi momento.';

  @override
  String get transcriptsExport => 'Esporta';

  @override
  String transcriptsExported(Object path) {
    return 'Trascrizioni salvate in: $path';
  }

  @override
  String get transcriptsHelp =>
      'L\'app conserva le parole dette in ogni clip di YouTube che aggiungi, così una ricerca nella libreria trova anche ciò che è stato detto nelle clip, non solo i titoli.\n\nLe parole vengono prese dal server subito prima del download e tenute su questo telefono; il backup completo non le include. Per spostarle su un altro telefono usa Esporta qui e Importa lì. Un\'importazione si aggiunge a ciò che c\'è già e non cancella niente.\n\nUn server impostato per scrivere i sottotitoli accanto a ogni clip (una riga nella sua configurazione; la guida la mostra) copre tutto ciò che scarica da quel momento, iscrizioni e altri siti compresi: l\'app legge da sola quei file, nella lingua dell\'app e in inglese.';

  @override
  String get transcriptsImport => 'Importa';

  @override
  String get transcriptsImportInvalid =>
      'Questo file non contiene trascrizioni.';

  @override
  String transcriptsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trascrizioni importate',
      one: '1 trascrizione importata',
    );
    return '$_temp0';
  }

  @override
  String get transcriptsKeep => 'Ferma e conserva';

  @override
  String get transcriptsSaidInside => 'Detto nelle clip';

  @override
  String get transcriptsSearch => 'Cerca nelle clip';

  @override
  String get transcriptsSearchHelp =>
      'Conserva le parole di ogni clip di YouTube che aggiungi, così puoi cercare ciò che è stato detto.';

  @override
  String get transcriptsSection => 'Trascrizioni';

  @override
  String get transcriptsStopAndDelete => 'Ferma ed elimina';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get undo => 'Annulla';

  @override
  String get unfollow => 'Smetti di seguire';

  @override
  String unfollowConfirm(String name) {
    return 'Smettere di seguire $name?';
  }

  @override
  String get unfollowConfirmBody =>
      'Il server dimentica quali video ha già visto. Se in futuro segui di nuovo questo canale, tutto ciò che contiene in quel momento conta come visto, e ciò che hai perso non viene recuperato. La pausa conserva questa memoria.';

  @override
  String get unlockTouch => 'Sblocca';

  @override
  String get unpinPlaylist => 'Togli dall\'alto';

  @override
  String get upNext => 'Prossimo';

  @override
  String upNextIn(String name) {
    return 'Prossimo in «$name»';
  }

  @override
  String get updateAllowInstallBody =>
      'Android ti chiede il permesso prima che l\'app possa installare i propri aggiornamenti. Concedilo una volta nelle impostazioni di sistema, poi tocca di nuovo Installa.';

  @override
  String get updateAllowInstallTitle =>
      'Consenti l\'installazione degli aggiornamenti';

  @override
  String get updateAvailable => 'Aggiornamento disponibile';

  @override
  String get updateCheckFailed => 'Impossibile controllare gli aggiornamenti';

  @override
  String get updateChecking => 'Controllo…';

  @override
  String get updateCredentials => 'Aggiorna le credenziali';

  @override
  String get updateDownloadFailed => 'Impossibile scaricare l\'aggiornamento';

  @override
  String get updateDownloading => 'Download dell\'aggiornamento…';

  @override
  String get updateFailedToStart =>
      'Impossibile aprire il programma di installazione';

  @override
  String get updateInstall => 'Installa';

  @override
  String get updateLater => 'Più tardi';

  @override
  String get updateNever => 'Non ancora';

  @override
  String get updateNow => 'Scarica l\'aggiornamento';

  @override
  String get updateOpenSystemSettings => 'Apri impostazioni';

  @override
  String get updateReady => 'Pronto per l\'installazione';

  @override
  String updateSizeMb(String size) {
    return '$size MB';
  }

  @override
  String get updateSkipVersion => 'Salta questa versione';

  @override
  String get updateUpToDate => 'Hai l\'ultima versione';

  @override
  String updateVersionAvailable(String version) {
    return 'È disponibile la versione $version';
  }

  @override
  String get updateWhatsNew => 'Novità';

  @override
  String get updates => 'Aggiornamenti';

  @override
  String get username => 'Nome utente';

  @override
  String get version => 'Versione';

  @override
  String get videoAdded => 'Aggiunto alla playlist';

  @override
  String get videoPlayer => 'Player video';

  @override
  String get viewAll => 'Vedi tutto';

  @override
  String get viewAllInPlaylists => 'Vedi tutto';

  @override
  String get viewCards => 'Schede';

  @override
  String get viewGrid => 'Griglia';

  @override
  String get viewList => 'Elenco';

  @override
  String get viewMode => 'Vista';

  @override
  String get waitingForWifi => 'In attesa del Wi-Fi';

  @override
  String get whatsNewGotIt => 'Ho capito';

  @override
  String get whatsNewReleasePage => 'Pagina della versione';

  @override
  String get whatsNewThisVersion => 'Novità di questa versione';

  @override
  String whatsNewTitle(String version) {
    return 'Novità della $version';
  }

  @override
  String get whatsNewUnavailable =>
      'Le novità di questa versione sono nella pagina della versione.';

  @override
  String get wifiOnly => 'Scarica solo con Wi-Fi';

  @override
  String get wifiOnlyHelp =>
      'Non scarica file sul dispositivo con i dati mobili. Le attività attendono e riprendono da sole col Wi-Fi.';

  @override
  String get yourPlaylists => 'Le tue playlist';

  @override
  String get yourTags => 'I tuoi tag';

  @override
  String get ytdlpCredit => 'Il downloader usato da Kill-Tube';

  @override
  String get appearance => 'Aspetto';

  @override
  String get appearanceHelp => 'Tema, vetro e colore d\'accento';

  @override
  String get suggestedLooks => 'Look suggeriti';

  @override
  String get lookKillTube => 'Kill-Tube';

  @override
  String get lookNebulaGlass => 'Vetro nebula';

  @override
  String get lookIndigoGlass => 'Vetro indaco';

  @override
  String get lookVividTeal => 'Verde acqua vivo';

  @override
  String get lookMonoGlass => 'Vetro mono';

  @override
  String get lookDaylight => 'Luce del giorno';

  @override
  String get lookTealGlass => 'Vetro verde acqua';

  @override
  String get glassEffect => 'Effetto vetro';

  @override
  String get glassEffectHelp =>
      'Bagliori di colore dietro superfici traslucide';

  @override
  String get glassStyle => 'Stile del vetro';

  @override
  String get accentColor => 'Colore d\'accento';

  @override
  String get accentDefault => 'Kill-Tube (monocromatico)';

  @override
  String get accentMaterialYouNote =>
      'Material You è attivo: l\'accento viene dallo sfondo';

  @override
  String get resetAppearance => 'Ripristina l\'aspetto';

  @override
  String get navActivity => 'Attività';

  @override
  String get activityTitle => 'Attività download';

  @override
  String get activityRunning => 'In corso';

  @override
  String get activityWaiting => 'In attesa';

  @override
  String get activitySaved => 'Salvati';

  @override
  String get activityFailed => 'Falliti';

  @override
  String get activityEmptyRunning => 'Nessun download in corso';

  @override
  String get activityEmptyWaiting => 'Niente in attesa';

  @override
  String get activityEmptySaved => 'Ancora niente salvato';

  @override
  String get activityEmptyFailed => 'Nessun download fallito';

  @override
  String get activitySearch => 'Cerca nell\'attività…';

  @override
  String get uploadLocalVideo => 'Carica video locale';

  @override
  String get uploadBadge => 'Upload';

  @override
  String get uploadSaving => 'Salvataggio sul server';
}
