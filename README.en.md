# Raccord 1.3.1 · Public beta 1

Find media after moving a project to a new drive. Read-only, French interface. [Français](README.md)

> **Two files named `Ambiance.wav`. Which one would you check first?** [Try the demo and share feedback](https://github.com/Kinoscopy/raccord/issues/2) · 31 December to 14 January 2027.
> Review the screenshot or open the [offline HTML version](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-Portable.zip) with the sample project. No DAW or AI model needed.

## Direct downloads

- **[Mac universal](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-beta-Mac-universel.zip)** for macOS 14 or later, Apple Silicon and Intel. Extract and open **Raccord.app**. The app is locally signed without Apple notarization. Launch on Intel remains unverified.
- **[Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-beta-Windows-x64.zip)** for 64-bit Intel and AMD PCs or **[Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-beta-Windows-ARM64.zip)** for ARM PCs. Extract all files and open **Raccord.exe**. Click **Quitter** to stop the local service. Both builds are unsigned. Launch on a personal PC remains unverified.
- **[Offline HTML](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-Portable.zip)** works in a recent browser without a model. Keep system protections enabled if your computer blocks the app.

[Demo projects](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-Exemples.zip) · [Checksums](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/SHA256SUMS.txt) · [Source and tests](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-Sources.zip) · [Release notes](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.1-beta.1)

## How to try it

In the demo, select **Interview 02.wav** and press **Comparer**. Raccord counts consecutive matching folders starting at the parent, excluding items already taken by another reference. It suggests which file to check first only when a single available candidate has the highest positive score. Ties and missing evidence return **Indéterminé**. Only you can retain a link. The project is never rewritten.

[See the included examples](Exemples/README.md). In Raccord, select **Demo-REAPER.rpp** or **Demonstration.als**, then **Medias**. Expect one unique match, one ambiguous name and one missing file. The RPP fixture prioritizes Prise A. These synthetic files are for the importer only. They are not production sessions. The reader also accepts Final Cut Pro XML and UTF-8 path lists. Live 12 support is experimental.

## Optional guidance on checking a file

Raccord displays its own caution alongside the priority, even offline. On Mac or Windows, for 2–24 candidates, choose LM Studio or Ollama, refresh, select a loaded local model and press **Expliquer les contrôles**. The model is asked to explain one practical check briefly. Raccord sends no filenames, paths, scores or candidate numbers to the model. Check your model server for remote relays or logging. The portable HTML page never contacts a model.

The filter can accept a colon introducing an explanation. When a pair of straight double quotes surrounds the whole sentence, the filter checks the text inside. It also recognizes hyphens and nonbreaking hyphens. The original punctuation stays visible if the answer passes all checks, including those for paths, links and directions to select a file. The suggestion can be wrong. If the server is unavailable or the filter rejects the answer, the priority and caution remain visible. You retain control over the file selection. [Windows punctuation test with Mistral and Qwen](https://github.com/Kinoscopy/raccord/actions/workflows/ponctuation-131.yml)
