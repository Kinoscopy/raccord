# Raccord 1.2 · Beta 1

**Find a project's media after moving to a new drive.**

Mac and Windows · Read-only · French interface · [Français](README.md)

## Download and try it

**[Portable for Mac and PC](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-Portable.zip)** · Extract the ZIP and open the HTML file in a recent browser. The demo works offline without an AI model or account. Select **Comparer** to compare two takes.

For optional local model support, download [Mac universal](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-beta-Mac-universel.zip) for macOS 14+ or [Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-beta-Windows-x64.zip) / [Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-beta-Windows-ARM64.zip). Extract the ZIP and open Raccord.app or Raccord.exe. Windows opens the app in your default browser on this PC. Choose **Quitter** to stop its local service.

The Mac app is ad hoc signed and has no Apple notarization. Intel launch remains unverified. Windows builds are unsigned. The interface and service were tested on Mac. Actual Windows launch still needs testing. If your system blocks a build, keep its protections enabled and use the offline HTML version.

[Release notes](https://github.com/Kinoscopy/raccord/releases/tag/v1.2.0-beta.1) · [SHA-256](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/SHA256SUMS.txt) · [Windows and HTML sources](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-Sources-PC-et-HTML.zip) · [Feedback](https://github.com/Kinoscopy/raccord/issues/1)

Two different takes can both be named `Ambiance.wav`. Raccord compares the media references in a project with filenames in a folder you choose. It shows the full folder context so you can pick a candidate and relink it yourself in your editor. It never rewrites the project.

![Two same-name candidates in Raccord’s native comparison window](docs/comparateur-natif.png)

## Try the idea without installing anything

Your project expects `Voix/Interview 02.wav`. You found one take in **Voix** and one in **Mix**. Which would you check first?

<details>
<summary>Show the clue</summary>

Check the one in **Voix** first. Its parent folder matches the original path. Listen before relinking. If neither parent matched, the names alone would leave the choice open.

</details>

Would you use this on another project? Choose **Issues → New issue → Test de Raccord**. Please indicate whether you tried the screenshot, portable HTML, Windows or Mac app. All feedback is public. Leave out paths, logs, project files and screenshots.

## What it reads

- Experimental Ableton Live 12 `.als` support for recognized audio and video references. Tested on synthetic data only. Real-world coverage has yet to be verified.
- REAPER `.rpp` media source references.
- Original media references from Final Cut Pro `.fcpxml` exports.
- UTF-8 text lists with one path per line.

The name match is case-sensitive and includes the extension. Raccord does not analyze audio or verify that two recordings are identical. A missing result only means the filename was not found among the entries examined.

## Build the Mac app from source (optional)

On an Apple silicon Mac with Swift and the macOS SDK, run `bash Verifier.sh` and `bash Construire.sh` at the repository root. The result is `.build/Raccord.app`, signed locally and not notarized by Apple. Leave system protections enabled. The app starts with a fictional example.

To test the reader, click **Choisir un fichier…** and select [Demonstration.als](Exemples/Demonstration.als). Click **Choisir un dossier…** and select [Medias](Exemples/Medias). Expect one unique match, one ambiguous name and one missing file. The fixture is a minimal synthetic XML fragment compressed with gzip. Use it only with Raccord. It is not a playable Live project.

## Optional local model on Mac

Use **Modèle local** to choose LM Studio or Ollama. With the local server running, click **Actualiser** and select a loaded chat model. For 2–24 candidates, choose **Comparer → Demander un avis** to read the reply next to the files. **Voir les indices** previews the comparison. The reply never selects or relinks a file.

## Privacy on Mac and feedback

No accounts or telemetry. A sandboxed XPC helper with the outgoing network entitlement targets only 127.0.0.1 on ports 1234 or 11434 in code. The main app has no network entitlement. The helper receives candidate numbers by order, folder match counts and availability. No media, filenames or paths are sent. Use a trusted local server without LM Link or cloud routing. The server may retain logs. A local Qwen model in LM Studio returned two replies on fictional cases. Ollama was exercised with simulated responses only. We are looking for a volunteer who already runs Ollama locally. The packaged XPC launch remains unverified.

Old paths are treated as text. Folder access is read-only. The **Bilan** report hides filenames and paths by default. Local sessions and decisions are discarded when cleared or closed.

For Live 12 feedback, try a disposable test session with one non-sensitive recording. State your Live version and expected and actual reference counts. Do not share sessions, recordings, full paths, logs or screenshots. See [test instructions](CONTRIBUTING.md).

Independent project. Distribution license pending.
