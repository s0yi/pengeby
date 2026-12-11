# Pengeby

Dette prosjektet inneholder Pengeby som et lokalt nettleserspill. Du kan spille
det på nettet her: <https://futtiiz.github.io/pengeby/>.

## Hvordan spillet fungerer

- `index.html` er startsiden. Derfra starter du introduksjonsvideoen og spillet.
- Spillets logikk er i `wp-content/themes/pengeby2018/js/`. `intro.js` håndterer
  introen, mens `game.js` starter PixiJS-spillet og håndterer spillområdene.
- Bilder, lyd, video, animasjoner og spilltekster ligger i `images/`, `files/`
  og `gameadmin/getcontent/`. Den lokale serveren leverer disse filene til
  nettleseren etter behov.
- `.vscode/serve.ps1` starter serveren. Den bruker den medfølgende
  `.vscode/PengebyHttpServer.cs`-serveren til å levere flere filer samtidig,
  slik at en mediefil ikke blokkerer lasting av resten av spillet.
- Serveren lytter bare på `http://localhost:8080` på denne maskinen. Den gjør
  ikke prosjektet tilgjengelig på internett og er ikke en database eller en
  flerspiller-backend.
- Ved første oppstart kan du velge **Gem på denne enhed** for å lagre profilen
  og fremgangen i nettleseren, eller **Spil uden at gemme** for å la være.
  Lagrede data ligger lokalt i nettleserens lagring for `localhost:8080`; de
  synkroniseres ikke med en server. Bruk samme nettleser og profil for å finne
  igjen lagringen, og ikke slett nettsteddata hvis du vil beholde den.

## Kjør på din egen Windows-maskin

### 1. Hent prosjektet

Last ned eller klon hele prosjektmappen til en plass du vil beholde den. Ikke
åpne `index.html` direkte som en `file://`-fil; start den lokale serveren og
bruk adressen `http://localhost:8080`.

Du trenger Windows PowerShell, .NET og en moderne nettleser med WebGL-støtte.
PowerShell og .NET følger normalt med Windows. Det trengs ingen
pakkeinstallasjon, konto eller ekstern backend.

### 2. Velg hvordan du vil starte spillet

**Skrivebordsikon (anbefalt):**

1. Åpne PowerShell i prosjektmappen og kjør denne kommandoen én gang:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\create-desktop-shortcut.ps1
   ```

2. Dobbeltklikk på **Pengeby**-ikonet på skrivebordet. Det starter serveren og
   åpner spillet i standardnettleseren.
3. La PowerShell-vinduet stå åpent mens du spiller. Lukk vinduet for å stoppe
   serveren.

Hvis prosjektmappen flyttes, kjør kommandoen på nytt for å oppdatere
skrivebordsikonet.

**Fra VS Code:**

1. Åpne prosjektmappen i VS Code.
2. Åpne **Run and Debug** (F5) og velg **Launch Integrated Browser against
   localhost**.
3. Serveren starter automatisk, og spillet åpnes på `http://localhost:8080`.
   Stopp den fra terminalens **Terminate Task**-handling når du er ferdig.

**Fra PowerShell:**

Kjør kommandoen fra prosjektmappen:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\.vscode\serve.ps1 -OpenBrowser
```

Serveren åpner nettleseren når den er klar. Hvis du starter serveren uten
`-OpenBrowser`, åpner du selv `http://localhost:8080`.

## Lagring og personvern

Valget **Gem på denne enhed** lagrer spillerprofilen og fremgangen i
nettleserens lokale `localStorage`, sammen med et lokalt samtykkevalg. Dataene
blir på maskinen og deles ikke med prosjektets server eller andre spillere.
Valget **Spil uden at gemme** lar spillet kjøre uten å lagre profilen. Privat
nettlesermodus, en annen nettleser eller en annen nettleserprofil kan ha egen
lagring.

Dette er lokal nettleserlagring, ikke sikkerhetskopi. Sletter du nettsteddata
for `localhost:8080`, kan den lokale profilen og fremgangen gå tapt.

## Feilsøking

- **Siden åpnes ikke:** Kontroller at PowerShell-vinduet eller VS Code-oppgaven
  fortsatt kjører, og prøv `http://localhost:8080` på nytt.
- **Port 8080 er opptatt:** Stopp en annen lokal tjeneste som bruker porten,
  og start Pengeby igjen.
- **Svart skjerm eller manglende innhold:** Start serveren først, last siden
  på nytt, og kontroller at nettleseren støtter WebGL. Ikke åpne `index.html`
  direkte fra filsystemet.
- **Profilen vises ikke:** Bruk samme nettleserprofil som da du valgte å lagre,
  og kontroller at nettsteddata for `localhost:8080` ikke er slettet.

Spileksporten inneholder bare vinterbakgrunnen og hus 25 til Familiespillet.
Manglende sesong- og husvarianter bruker eksisterende bilder i stedet for å
vise manglende teksturer.
