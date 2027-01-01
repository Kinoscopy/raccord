# Essayer Raccord 1.4.0 · Bêta publique 1 · Compilation 13 · 1er janvier 2027

## Démos et dossiers de test

Pour découvrir les fonctions sans installer d’outil, ouvre Raccord puis clique sur **Carte** ou **Lancer**. Les exemples du mode **Projet unique** sont aussi fournis dans cette archive.

Pour reproduire les essais sur disque, décompresse entièrement le ZIP et place-toi dans le dossier contenant `Exemples`, `TestsWeb` et `PC`. Avec Python 3, exécute ces deux commandes, en remplaçant `python3` par `py -3` sous Windows si nécessaire.

```sh
python3 -B -I TestsWeb/kit14.py
python3 -B -I PC/exemple-carte.py
```

Le premier générateur crée les deux projets et leurs sons de test dans `Exemples/Bibliotheque`. Le second crée les [cinq projets de la carte](Carte/LISEZ-MOI.md) dans `Exemples/Carte/Projets`. Ils utilisent uniquement la bibliothèque standard, sans réseau ni projet personnel.

## Bibliothèque

Dans l’application Mac, sur PC ou dans la page HTML portable, la démo attend ton clic sur **Lancer**. Les lectures des exemples intégrés sont espacées. Clique sur **Résultats** puis sur **Médias** pour retrouver le fichier partagé entre les deux projets fictifs.

Pour reproduire les résultats à vitesse normale, clique sur **Mes fichiers…** et suis les [étapes du kit](Bibliotheque/README.md). La Bibliothèque fonctionne sans IA.

## Projet unique

Sélectionne **Projet unique** dans la Bibliothèque. Sur Mac, **⌘⇧B** permet de revenir à la Bibliothèque. Clique sur **Essayer REAPER** sur Mac ou **REAPER** dans Windows et HTML. Le projet fictif et les trois fichiers sont représentés en mémoire. La démo Ableton Live 12 conserve ses propres exemples.

Pour utiliser les fichiers de ce kit, sélectionne **Demo-REAPER.rpp** ou **Demonstration.als**, puis le dossier **Medias**. Ces extraits fictifs servent uniquement au lecteur de Raccord. Ne les ouvre pas comme projets dans une station audio.

| Référence | Résultat attendu |
| --- | --- |
| Signal & témoin.wav | Un seul fichier de ce nom dans Samples/Imported. |
| Ambiance.wav | Deux fichiers, dans Prise A et Prise B. Dans le RPP, le nom du dossier parent donne la priorité à Prise A. |
| Voix absente.wav | Aucune correspondance. |

Dans le projet REAPER, **Ambiance.wav** est cité une fois sur la piste **Ambiance**. Les deux fichiers trouvés correspondent à deux emplacements possibles pour cette seule utilisation.

Raccord n’ouvre pas les anciens chemins inscrits dans ces extraits. Dans le comparateur, essaie de filtrer la liste, de retenir un lien puis de retirer ce choix. Une priorité sert à orienter la vérification. La reconnexion reste manuelle dans ton logiciel.

Les trois WAV sont des fichiers synthétiques silencieux, mono, 16 bits, 48 kHz et d’une durée de 0,1 seconde. Aucun enregistrement personnel n’est inclus.
