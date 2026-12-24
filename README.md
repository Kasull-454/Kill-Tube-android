<p align="center"><img src="docs/icon.png" width="128" alt="L'icona di Kill-Tube"></p>

# Kill-Tube Android

> [!WARNING]
> **AI slop, per uso personale.** Le modifiche di questo fork le ha scritte quasi tutte un
> modello di intelligenza artificiale, seguendo le mie indicazioni. È fatto per il mio server e
> non ha garanzie: niente supporto, niente roadmap, può cambiare o sparire. Non è il progetto
> originale: per problemi di MeTube Super vai su
> [sagheerys/metube-mobile](https://github.com/sagheerys/metube-mobile), non qui. Se lo usi,
> fallo a tuo rischio.

Fork di **MeTube Super**, l'app Android di
[sagheerys/metube-mobile](https://github.com/sagheerys/metube-mobile) per un server
[MeTube](https://github.com/alexta69/metube). È pensata per l'uso con
**[Kill-Tube](https://github.com/Kasull-454/Kill-Tube)**, il mio fork del server, che tiene i tag
di ogni video in un file accanto al video e li espone con un'API. Con un server MeTube normale
l'app funziona, ma i tag restano solo sul telefono.

Tutte le funzioni e le impostazioni sono quelle di MeTube Super: coda dei download, libreria,
streaming e file offline, iscrizioni ai canali, ricerca nelle trascrizioni, playlist, backup.

## Cosa cambia rispetto a MeTube Super

- **Tag dal server.** I tag vengono dal server Kill-Tube (il campo `tags` di `/history`) e si
  modificano dall'app, uno per uno o tutti insieme: ogni modifica va al server con `POST /tags`,
  quindi la vedono anche la pagina web e gli altri dispositivi. I tag che avevi solo sul telefono
  vengono portati sul server al primo avvio. I preferiti restano locali.
- **Interfaccia in stile [Hazel](https://github.com/SibtainOcn/Hazel).** Palette monocromatica
  (nero di notte, bianco di giorno), barre a pillola, impostazioni a schede, chip pieni, schede
  della libreria più grandi, barra di navigazione con sole icone.
- **Material You**, anche questo da Hazel: un interruttore in Impostazioni → Tema prende i colori
  dallo sfondo del telefono (Android 12 e successivi).
- **Reels: scorrimento orizzontale per spostarsi nel video.** Nei video verticali, trascinando in
  orizzontale in qualsiasi punto del video si sposta la posizione sulla timeline. Una larghezza
  dello schermo vale tutto il video, al massimo due minuti per i video lunghi.
- **Traduzione italiana** completa, oltre all'arabo e all'inglese.
- **Aggiornamenti da questo fork.** Il controllo aggiornamenti dell'app legge le release di questo
  repository, quindi non propone mai la versione originale, che sostituirebbe il fork.
- **Icona nuova**: una "K" su un riquadro arrotondato blu, dall'azzurro al violetto.

## Installazione

L'APK firmato è nella [pagina delle release](https://github.com/Kasull-454/Kill-Tube-android/releases/latest)
(`kill-tube-super-v<versione>.apk`). Poi l'app si aggiorna da sola: **Impostazioni → Controlla aggiornamenti**.

Il pacchetto è `com.kasull.killtube`, diverso da MeTube Super (`com.yasir.metubesuper`): le due
app si installano una accanto all'altra e non vanno in conflitto, nemmeno in uno store F-Droid.
Per portare i dati da MeTube Super, esporta il backup (Impostazioni → Backup di tutti i dati) e
ripristinalo in Kill-Tube; poi puoi disinstallare l'altra.

Le versioni fino alla 2.4.8 usavano ancora `com.yasir.metubesuper`. Il loro controllo
aggiornamenti installa la nuova versione come app separata: anche qui, backup, ripristino e poi
disinstallazione della vecchia.

Al primo avvio, in **Impostazioni**, inserisci l'indirizzo del server Kill-Tube.

## Il server

Kill-Tube non pubblica un'immagine Docker: il compose la costruisce dal fork.

```yaml
services:
  kill-tube:
    build: https://github.com/Kasull-454/Kill-Tube.git#kill-tube
    image: kill-tube:latest
    container_name: kill-tube
    restart: unless-stopped
    ports:
      - "8081:8081"
    volumes:
      - /percorso/download:/downloads
```

Le altre opzioni (schema delle cartelle, sidecar, indicizzazione dei video già presenti) sono nel
[README di Kill-Tube](https://github.com/Kasull-454/Kill-Tube#readme).

## Compilare

Serve Flutter **3.47.2**.

```bash
git clone https://github.com/Kasull-454/Kill-Tube-android.git
cd Kill-Tube-android
flutter pub get
cd apps/metube_super && flutter build apk --release
```

La build release si firma con `apps/metube_super/android/key.properties`, che non è nel
repository: crea un tuo keystore, oppure compila in debug (`flutter run`). Su GitHub la workflow
`release.yml` compila e pubblica l'APK a ogni push su `main`, firmandolo con i secret del
repository.

L'icona si rigenera con `python tool/make_icons.py`, poi `dart run flutter_launcher_icons` in
`apps/metube_super`.

La documentazione tecnica del progetto originale (architettura, contratto con il server, test) è
in [docs/](docs/) e nei file `CONTRIBUTING.md` e `CHANGELOG.md`, in inglese.

## Crediti

- [sagheerys/metube-mobile](https://github.com/sagheerys/metube-mobile) di Yasir Sagheer: MeTube
  Super, l'app da cui parte questo fork.
- [Hazel](https://github.com/SibtainOcn/Hazel) di SibtainOcn: lo stile dell'interfaccia e il
  supporto Material You.
- [MeTube](https://github.com/alexta69/metube) di alexta69 e
  [yt-dlp](https://github.com/yt-dlp/yt-dlp): il server e il downloader.

## Licenza

[GPL-3.0](LICENSE), come il progetto originale: Copyright (C) 2026 Yasir Sagheer, più le modifiche
di questo fork. Il programma è distribuito **senza alcuna garanzia**; vedi la licenza.
