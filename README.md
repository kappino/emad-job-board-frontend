# EMAD Job Board — Front-end (Flutter)

Applicazione mobile **Flutter (Android)** per la gestione di una bacheca di annunci di lavoro (progetto MVP per il corso *Enterprise Mobile Application Development*, Università degli Studi di Salerno).

- **Back-end (FastAPI + SQLite):** [`kappino/emad-job-board-backend`](https://github.com/kappino/emad-job-board-backend)
- **Documentazione di progetto:** [Requirements Analysis Document (RAD)](https://github.com/kappino/emad-job-board-backend/blob/main/docs/RAD.md) · [System Design Document (SDD)](https://github.com/kappino/emad-job-board-backend/blob/main/docs/SDD.md)

---

## Funzionalità e Scenari coperti (R1–R7, S1–S3)

- **S1 — Pubblicare un annuncio (`R1`, `R2`, `R4`):**
  Registrazione azienda → Login con email e password → Accesso all'area riservata (`CompanyHomeScreen`) → Creazione nuovo annuncio → Verifica pubblicazione nella tab **Bacheca**.
- **S2 — Candidarsi a un annuncio (`R5`, `R6`):**
  Accesso diretto senza login alla **Bacheca Annunci** → Dettaglio annuncio → Form candidatura (`nome`, `cognome`, `email`) + allegato **CV PDF** (`file_picker`, invio `multipart/form-data`) → Messaggio di conferma.
- **S3 — Consultare le candidature e uscire (`R7`, `R3`):**
  Elenco **I miei annunci** (con contatore candidature) → Lista candidature ricevute → Dettaglio candidato → **Download autenticato e apertura CV PDF** → **Logout** con revoca token e reset completo dello stack di navigazione (`pushNamedAndRemoveUntil`).

---

## Architettura

- **State Management:** `Provider` (`AuthProvider` estende `ChangeNotifier`, persistenza token su `SharedPreferences`, ripristino sessione via `/api/auth/me` e gestione automatica `401`).
- **Networking (`lib/services/api_client.dart`):** client HTTP centralizzato con supporto JSON (`get`/`post`), `multipart/form-data` (`postMultipart` per upload CV) e download binario autenticato (`getBytes` per aprire CV protetti in cache temporanea via `path_provider` + `open_filex`).
- **Routing (`lib/routes.dart`):** route guard sull'area azienda (`/company`) e regola di dominio rispettata lato UI (il pulsante *Candidati* è nascosto alle aziende autenticate).
- **Configurazione ambiente (`lib/config/api_config.dart`):** URL del back-end iniettato a build/run-time tramite `--dart-define=API_BASE_URL=...` (default `http://127.0.0.1:8000`).

---

## 1. Avvio in locale su smartphone Android

### Prerequisiti
- Flutter SDK (`flutter doctor` verde su Android toolchain)
- Back-end avviato sulla porta `8000` (vedi README del back-end)
- Smartphone Android collegato con **Debug USB** attivo

### Opzione A — Via USB con `adb reverse` *(consigliata in locale)*
Inoltra la porta `8000` del telefono alla `8000` del PC (nessun problema di firewall o isolamento Wi-Fi):
```bash
flutter pub get
adb reverse tcp:8000 tcp:8000
flutter run
```

### Opzione B — Sulla stessa rete Wi-Fi (IP LAN del PC)
```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://<IP_LOCALE_PC>:8000
```

---

## 2. Collegamento a un server remoto (Proxmox / Dominio HTTPS)

Se il back-end è deployato su un server remoto (es. Docker su Proxmox dietro reverse proxy HTTPS):

### Esecuzione in debug
```bash
flutter run --dart-define=API_BASE_URL=https://jobs-api.tuodominio.it
```

### Build APK Release installabile ovunque
```bash
flutter build apk --release --dart-define=API_BASE_URL=https://jobs-api.tuodominio.it
```
L'APK verrà generato in `build/app/outputs/flutter-apk/app-release.apk` (il permesso `android.permission.INTERNET` è già configurato in `android/app/src/main/AndroidManifest.xml`).
