# Raccord 1.3 · Beta 1

Find media after moving a project to a new drive. Mac and Windows, read-only, French interface. [Français](README.md)

[Portable HTML](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-Portable.zip) · [Mac](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-beta-Mac-universel.zip) · [Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-beta-Windows-x64.zip) · [Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-beta-Windows-ARM64.zip) · [Checksums](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/SHA256SUMS.txt)

Extract the portable ZIP and open the HTML file offline. The Mac app requires macOS 14 or later and is locally signed without Apple notarization. Windows builds are unsigned and use the default browser on a temporary loopback address. Keep system protections enabled if the app is blocked.

## How to try it

In the demo, select **Interview 02.wav** and press **Comparer**. Raccord counts consecutive matching folders starting at the parent, excluding items already taken by another reference. It suggests which file to check first only when a single available candidate has the highest positive score. Ties and missing evidence return **Indéterminé**. Only you can retain a link. The project is never rewritten.

[Download the REAPER and Live 12 sample kit](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-Exemples.zip). In Raccord, select **Demo-REAPER.rpp** or **Demonstration.als**, then **Medias**. Expect one unique match, one ambiguous name and one missing file. The RPP fixture prioritizes Prise A. These synthetic files are for the importer only. They are not production sessions. The reader also accepts Final Cut Pro XML and UTF-8 path lists. Live 12 support is experimental.

## Optional explanations

On Mac or Windows, for 2–24 candidates, choose LM Studio or Ollama, refresh, select a loaded local model and press **Expliquer ce résultat**. Only a generic observation and fixed instructions are sent to the model. The output cannot select a file. Check for remote relays or logging in your model server. The portable page has no model connection.

[Windows and REAPER tests](https://github.com/Kinoscopy/raccord/actions/workflows/windows-13.yml) · [Beta release](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.0-beta.1) · [Feedback](https://github.com/Kinoscopy/raccord/issues/new/choose)

Please keep all projects, media, paths, screenshots and logs private. This independent project has no distribution license specified yet.
