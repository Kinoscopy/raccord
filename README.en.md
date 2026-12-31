# Raccord 1.3.2 · Public beta 1 · Build 9

Find missing media after moving a project to a new drive. Read-only, French interface. macOS 14+, Windows x64/ARM64 and offline HTML. [Français](README.md)

**[Illustrated beginner’s guide in French (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Manuel.pdf)**

## Download Raccord

Choose a ZIP archive and extract it. To try the demo without installing anything or using your own projects, choose **Offline HTML**.

- **[Mac universal](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-beta-Mac-universel.zip)** for macOS 14 or later, Apple Silicon and Intel. Extract and open **Raccord.app**. The app is locally signed without Apple notarization. Launch on Intel remains unverified.
- **[Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-beta-Windows-x64.zip)** for 64-bit Intel and AMD PCs or **[Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-beta-Windows-ARM64.zip)** for ARM PCs. Extract all files and open **Raccord.exe**. Click **Quitter** to stop the local service. Both builds are unsigned. These builds were compiled on macOS. Launch on Windows remains unverified.
- **[Offline HTML](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Portable.zip)** works in a recent browser without a model. Keep system protections enabled if your computer blocks the app.

[Demo projects](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Exemples.zip) · [Checksums](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/SHA256SUMS.txt) · [Source and tests](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Sources.zip) · [Release notes](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.2-beta.1)

> **Two files named `Ambiance.wav`. Which one would you check first?** [Guided trial and feedback for beta 1.3.1](https://github.com/Kinoscopy/raccord/issues/2) · 31 December to 14 January 2027.

## Try the built-in REAPER demo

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

## Optional guidance on checking a file

Raccord displays its own caution alongside the priority, even offline. On Mac or Windows, for 2–24 candidates, choose LM Studio or Ollama, refresh, select a loaded local model and press **Expliquer les contrôles**. The model is asked to explain one practical check briefly. Raccord sends no filenames, paths, scores or candidate numbers to the model. Check your model server for remote relays or logging. The portable HTML page never contacts a model.

The filter can accept a colon introducing an explanation. When a pair of straight double quotes surrounds the whole sentence, the filter checks the text inside. It also recognizes hyphens and nonbreaking hyphens. The original punctuation stays visible if the answer passes all checks, including those for paths, links and directions to select a file. The suggestion can be wrong. If the server is unavailable or the filter rejects the answer, the priority and caution remain visible. You retain control over the file selection. [1.3.1 Windows punctuation test with Mistral and Qwen](https://github.com/Kinoscopy/raccord/actions/workflows/ponctuation-131.yml)

The default report contains counts only. The detailed report may expose private filenames and paths. The browser can remember recent locations. Windows uses a local service on 127.0.0.1. The offline HTML edition works without a server or network connection.
