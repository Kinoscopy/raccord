# Raccord 1.4.0 · Public beta 1 · Build 13 · 1 January 2027

Find projects that rely on the same sound, compare audio files and check backup copies. Read-only, French interface. macOS 14+, Windows x64/ARM64 and offline HTML. [Français](README.md)

## Download Raccord 1.4.0

[Illustrated guide in French (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Guide.pdf)

Choose a ZIP archive and extract it. To try the demo without installing anything or using your own projects, choose **Offline HTML**.

- **[Mac universal](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-beta-Mac-universel.zip)** for macOS 14 or later, Apple Silicon and Intel. Extract and open **Raccord.app**. The app is locally signed without Apple notarization. Launch on Intel remains unverified.
- **[Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-beta-Windows-x64.zip)** for 64-bit Intel and AMD PCs or **[Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-beta-Windows-ARM64.zip)** for ARM PCs. Extract all files and open **Raccord.exe**. Click **Quitter** to stop the local service. Both builds are unsigned. [Both Windows builds passed the launch, interface and shutdown checks](https://github.com/Kinoscopy/raccord/actions/runs/53062896833).
- **[Offline HTML](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Portable.zip)** works in a recent browser without a model. Keep system protections enabled if your computer blocks the app.

[Demo projects](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Exemples.zip) · [Checksums](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/SHA256SUMS.txt) · [Source and tests](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Sources.zip) · [Release notes](https://github.com/Kinoscopy/raccord/releases/tag/v1.4.0-beta.1)

Try the built-in demos immediately. For optional on-disk examples, see the [fixture generators](Exemples/README.md).

This public beta uses the exact tested binaries. The original “Bêta privée 13” label is still visible at the bottom of the console.

![Raccord comparing audio files](docs/console-14.png)

## Try the library

Open the extracted `Raccord-1.4.0-Portable.html` in a recent browser, start `Raccord.app` on Mac or open `Raccord.exe` on Windows. The Mac app displays the library in an embedded WebKit view. Windows opens your browser. Use **Quitter Raccord** to stop its local service.

### Which projects would a folder move affect?

At startup, click **Carte** below the console to explore five sample projects. Click **Nord**. It shares a path to `Mer.wav` with **Aube** and a path to `Pluie.wav` with **Rive**. Aube and Rive are linked indirectly through Nord. Filter by name and simulate the loss of the **Sillage** folder to see the three projects affected. You can also select a parent folder. This simulation leaves your files untouched.

For your own map, choose **Mes fichiers…** and select **Dossier…** or **Fichiers…** under **Projets**. Choose up to 100 REAPER (`.rpp`, `.rpp-bak`) or Ableton Live (`.als`) projects. **Carte seule** reads only the projects, leaving media files unopened. After **Lancer l’analyse**, click **Carte** to explore the current results.

Only a folder selection with a reliable base can provide clues from relative paths. Raccord keeps those clues separate from absolute paths. The map cannot confirm whether a sound is available or whether two recordings match. [Map guide in French](Documentation/Guide.md#carte) · [Five sample projects](Exemples/Carte/LISEZ-MOI.md)

### Compare files and check a backup

Press **Lancer** to start the [two-project analysis demo](Exemples/Bibliotheque/README.md). Only the built-in demo spaces out file reads. Press **Arrêt** to cancel. Random blue arcs during analysis carry no error information. **Lumière fixe** disables the animation.

**Sources**, **Doublons** and **Sauvegarde** summarize the analysis. Open **Résultats** for details and filters. **Bilan** shows anonymous totals by default. Optional details can expose private names and paths. Select the report text and press **⌘C** in the Mac app or download a TXT file in the browser.

Select **Mes fichiers…** to choose projects, an originals folder or both. Add a backup folder for comparison, then click **Lancer l’analyse**.

For duplicate and backup checks, Raccord reads the selected files locally, without AI. It distinguishes exact copies, matching sample data in supported PCM WAV files, and same-name files with different contents. Review **Alertes de lecture** and check the scope. A matching backup covers only the files checked. Raccord never deletes or restores files. [Full instructions in French](Documentation/Guide.md#bibliotheque)

## Try the built-in REAPER demo

In the 1.4.0 library, select **Projet unique**. On Mac, this opens the native single-project view. Press **⌘⇧B** to return to the library.

1. Click **Essayer REAPER** on Mac or **REAPER** on Windows and offline HTML. The demo reproduces [Demo-REAPER.rpp and its three test files](Exemples/README.md).
2. Select **Ambiance.wav**. The project references the file once on the **Ambiance** track. Two files in the search folder share that name.
3. Press **Comparer**. Raccord suggests checking **Prise A** first because the parent folder matches. You choose the file.

![Fictional REAPER project showing three media references](docs/raccord-1.3.2.png)

Search for **Piste 2** to display media first referenced on the second track, or enter its name. **P1** and **P2** are file options in the comparison.

![Comparing two files named Ambiance.wav without AI](docs/comparaison-1.3.2.png)

The **Ableton Live 12** demo still includes **Interview 02.wav** and **Port au matin.wav**. Try both to compare a clear priority with an inconclusive result.

## Check a project or a backup

Select a `.rpp` or `.rpp-bak` file containing a single UTF-8 REAPER project of up to 8 MiB. Then select the folder containing your media. No REAPER installation, running session or extension is required. Raccord never follows the old paths, rewrites projects or restores backups. Check the recording and reconnect it manually in your editor. [REAPER file types, User Guide p. 28](https://www.reaper.fm/userguide/ReaperUserGuide734e.pdf#page=28)

For each media path, the screen shows the track of the first occurrence and the number of uses. Each valid `FILE` reference directly inside a recognized media `SOURCE` counts once, regardless of playback. Both details stay out of the report and model requests.

Raccord also reads Ableton Live 12 sets (experimental), Final Cut Pro XML and UTF-8 path lists. Raccord counts consecutive matching folders starting at the parent, excluding items already taken by another reference. It suggests which file to check first only when a single available candidate has the highest positive score. Ties and missing evidence return **Indéterminé**.

## Optional guidance in single-project mode

Raccord displays its own caution alongside the priority, even offline. On Mac or Windows, for 2–24 candidates, choose LM Studio or Ollama, refresh, select a loaded local model and press **Expliquer les contrôles**. Since 1.3.3 the prompt asks for a single sentence describing a precise action and the defect to look for. For example, listen to the start of each take for background noise. Raccord sends no filenames, paths, scores or candidate numbers to the model. Check your model server for remote relays or logging. The portable HTML page never contacts a model.

The filter introduced in 1.3.3 distinguishes some words of caution and descriptions of an existing selection from instructions to pick a file. Its rules cover a limited set of French phrases. It can hide useful advice or let a mistake through. If the server is unavailable or the filter rejects the answer, the priority and caution remain visible. You retain control over the file selection.

[Tests by version (in French)](Documentation/Verification.md) · [1.3.1 Windows punctuation test with Mistral and Qwen](https://github.com/Kinoscopy/raccord/actions/workflows/ponctuation-131.yml)

The default report contains counts only. The detailed report may expose private filenames and paths. The browser can remember recent locations. Windows uses a local service on 127.0.0.1. The offline HTML edition works without a server or network connection.
