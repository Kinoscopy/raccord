# Essayer Raccord sans ses propres fichiers

Choisissez `Demonstration.als` dans Raccord, puis le dossier `Medias`. Les trois noms représentent des cas fictifs. L’extrait sert à tester la lecture des chemins dans Raccord. **Ce n’est pas un projet à ouvrir dans Ableton Live.**

| Référence | Ce que contient le dossier |
| --- | --- |
| Signal & témoin.wav | Une correspondance dans `Samples/Imported`. Le nom vérifie aussi le décodage de l’esperluette et des accents. |
| Ambiance.wav | Deux candidats, dans `Prise A` et `Prise B`. Le nom seul ne permet pas de choisir. |
| Voix absente.wav | Aucune correspondance. |

## Origine et reproduction

Tout est généré localement à partir de valeurs fictives. Les trois WAV sont silencieux, de même contenu, en PCM mono 16 bits à 48 kHz pendant un dixième de seconde. Aucun échantillon musical ni projet tiers n’est inclus.

L’archive gzip contient un XML UTF-8 réduit aux éléments utiles au test. Chaque clip possède une paire de chemins absolu et relatif pour un même fichier. La [description du format observé dans Live 12](https://github.com/vividfeverdreams/ableton-warp-grid/blob/main/references/als-format.md) et la [documentation des références audio](https://fileformats.org/audio/music-project/als/clips/) ont été consultées le 30 décembre 2026. Ces sources indépendantes ne constituent pas une spécification officielle. Le test ne suppose aucune interprétation du nombre `RelativePathType`.

Pour reproduire le jeu, placez une copie de `Generer.py` dans un dossier vide puis exécutez `python3 -B Generer.py` avec Python 3.9 ou ultérieur. Aucun module externe n’est nécessaire. Le générateur fixe la date de l’en-tête gzip à zéro et refuse d’écraser un fichier différent.
