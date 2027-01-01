# Versions de Raccord

## 1.4.0 · Bêta publique 1 · Compilation 13 · 1er janvier 2027

[Télécharger Raccord 1.4.0](https://github.com/Kinoscopy/raccord/releases/tag/v1.4.0-beta.1) · [Guide illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Guide.pdf)

La première bêta publique de la 1.4 regroupe la carte, la console analogique, les comparaisons audio et les contrôles de sauvegarde décrits ci-dessous. La mention « Bêta privée 13 » en bas de la console est le libellé d’origine de la compilation 13. Cette bêta publique conserve les exécutables testés à l’identique.

- Les [essais Windows x64 et ARM64](https://github.com/Kinoscopy/raccord/actions/runs/53062896833) ont vérifié le démarrage des deux exécutables, la page servie localement, les 34 contrôles de la démo, le tube animé, la sélection d’un dossier de cinq projets fictifs et l’arrêt par **Quitter Raccord**.
- **Carte** sous la console ouvre une [démo de cinq projets](Exemples/Carte/LISEZ-MOI.md) au démarrage ou les résultats courants après **Lancer l’analyse**. Un clic sur un projet permet de suivre ses liens directs et indirects. Un filtre permet de chercher par nom.
- Ouvre **Mes fichiers…**, puis choisis **Dossier…** ou **Fichiers…** sous **Projets**. **Carte seule** lit jusqu’à 100 projets REAPER (`.rpp`, `.rpp-bak`) ou Live (`.als`) sans ouvrir les médias. Seule la sélection par dossier avec une base fiable fournit des indices relatifs. Raccord les sépare des chemins absolus.
- La [simulation](Documentation/Guide.md#carte) indique quels projets dépendent du dossier d’un son ou d’un dossier parent. Elle ne modifie aucun fichier. **Bilan** présente des totaux anonymes et, sur demande, des détails qui peuvent contenir des chemins privés.

## 1.4.0 · Version privée · Compilation 12 · 1er janvier 2027

- La console attend le clic sur **Lancer**. Seule la démo espace ses lectures. L’aiguille suit les opérations, **Arrêt** interrompt le travail et **Lumière fixe** désactive l’animation.
- **Mes fichiers…** ouvre la sélection. Les résumés **Sources**, **Doublons** et **Sauvegarde** renvoient à une analyse que tu peux examiner dans **Résultats**.
- Sur Mac, la Bibliothèque s’ouvre dans une vue WebKit locale. **Projet unique** affiche la vue native et **⌘⇧B** ramène à la Bibliothèque. Le bilan se copie avec **⌘C** après sélection du texte. Le navigateur conserve le téléchargement TXT.

## 1.4.0 · Version privée · Compilation 11 · 31 décembre 2026

- Le mode **Bibliothèque** regroupe les références communes à plusieurs projets et indique les médias à départager.
- La comparaison audio distingue les copies exactes, les mêmes échantillons dans des WAV PCM simples et les homonymes de contenus différents.
- Le contrôle de sauvegarde compare les fichiers retenus dans deux dossiers. Il signale les déplacements, modifications, absences, ajouts et lectures incomplètes.
- La [démo](Exemples/Bibliotheque/README.md) et le bilan TXT fonctionnent localement sans IA. La Bibliothèque est accessible depuis le HTML portable, l’application Mac et Windows. À cette date, la bêta publique était la **1.3.2**, compilation 9.

## 1.3.3 · Version privée · Compilation 10 · 31 décembre 2026

À cette date, la bêta publique était la **1.3.2**, compilation 9.

- Sur Mac et Windows, le filtre tient compte de certaines formulations de prudence et des descriptions d’une sélection existante. Les consignes qui imposent un choix restent à écarter. Ces règles ne couvrent pas toutes les nuances du français.
- La consigne adressée au modèle local précise le geste à décrire et le défaut à repérer. L’IA reste facultative. Raccord calcule la priorité et l’utilisateur décide du lien à retenir.
- Les formats lus et le fonctionnement du HTML autonome sans modèle restent inchangés.
- Le [protocole de test](Documentation/Verification.md) distingue la comparaison des filtres sur les mêmes textes de celle des réponses obtenues avec les deux consignes.

## 1.3.2 · Bêta publique 1 · 31 décembre 2026

- [Applications et page HTML, compilation 9](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.2-beta.1). [Manuel illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Manuel.pdf).

- Démo REAPER intégrée sur Mac, Windows et HTML, à côté de la démo Ableton Live 12. Deux fichiers **Ambiance.wav** permettent d’examiner la priorité donnée à **Prise A**.
- Lecture des projets `.rpp` et sauvegardes `.rpp-bak` contenant un seul projet REAPER en texte UTF-8 de 8 Mio maximum. Raccord ne restaure aucune sauvegarde.
- Affichage de la piste de première occurrence et du nombre de références `FILE` valides par média. Ces deux indications restent hors du bilan et des demandes au modèle.
- Recherche par nom ou numéro de la première piste, par exemple **Piste 2**.

## 1.3.1 · Bêta publique 1 · 31 décembre 2026

- [Applications Mac et Windows, page HTML et exemples](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.1-beta.1). La compilation 8 de la 1.3.1 devient la première bêta publique de cette version.
- Raccord affiche lui-même une mise en garde adaptée à la comparaison, même si le serveur est indisponible ou que la réponse du modèle est écartée. La sélection reste manuelle.
- Le bouton **Expliquer les contrôles** demande au modèle local de décrire un geste concret et l’indice à repérer. Le filtre accepte certains deux-points explicatifs, y compris dans une phrase entre guillemets droits.
- [Comparaison des filtres 7 et 8 sur les mêmes 48 réponses](https://github.com/Kinoscopy/raccord/actions/runs/52997325764). Le nouveau filtre laisse passer 30 conseils au lieu de 23 sur ce jeu de cas fictifs. [Méthode et limites](Documentation/Verification.md).

## 1.3.0 · Bêta 1 · 31 décembre 2026

- [Applications Mac, Windows, version HTML et exemples](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.0-beta.1).
- Priorité calculée hors ligne. Les fichiers déjà retenus sont exclus. Une égalité ou l’absence d’indices donne un résultat indéterminé.
- Facultative, l’explication de LM Studio ou d’Ollama porte sur un constat général sans numéros ni scores. Elle ne modifie aucun choix.
- Exemple REAPER, tests du lecteur RPP et vérification de 37 440 combinaisons par implémentation.
- Essais Windows sur données fictives avec Mistral et Qwen.

## 1.2.0 · Téléchargements de la bêta · 31 décembre 2026

- [Fichier HTML autonome et applications à décompresser](https://github.com/Kinoscopy/raccord/releases/tag/v1.2.0-beta.1).
- Mac universel pour Apple Silicon et Intel dès macOS 14. Signature locale sans notarisation Apple. Lancement sur Intel à tester.
- Windows x64 et ARM64, interface dans le navigateur du PC et service local temporaire. Exécutables non signés et démarrage sur Windows à tester.
- 41 contrôles de lecture sous WebKit, 18 vérifications de l’interface autonome et 23 de l’interface PC avec moteur simulé. Le service local a été testé séparément sur Mac.

## 1.2.0 · Compilation 3 · 30 décembre 2026

- Choix du serveur LM Studio ou Ollama et du modèle local déjà chargé.
- Avis directement dans la comparaison de 2 à 24 fichiers. Affichage préalable des indices et annulation possible.
- Service XPC distinct, cinq routes sur la boucle locale, aucun nom de fichier ou chemin dans la comparaison envoyée.
- 100 contrôles supplémentaires, cinq routes et neuf scénarios de transport simulé. Deux appels à LM Studio ont ensuite abouti. Treize scénarios simulés couvrent le protocole Ollama, à confirmer sur moteur réel.

## 1.1.0 · Compilation 2 · 30 décembre 2026

- Lecture expérimentale des fichiers Ableton Live 12 (.als) dans le sélecteur de projets.
- Décompression gzip bornée, analyse XML locale et prise en compte du chemin relatif si le chemin principal est inexploitable.
- Nouvelle démonstration musicale et dossier d’essai avec des WAV silencieux.
- Fiche facultative pour comparer de 2 à 24 homonymes avec un modèle local par transfert manuel de texte.
- 60 contrôles supplémentaires pour le lecteur, le parcours de sélection et la fiche IA.
- Les projets restent inchangés. La compatibilité avec des sets enregistrés par Live 12 reste à confirmer.

## 1.0.0 · Compilation 1 · 30 décembre 2026

Première version locale pour TXT, REAPER et Final Cut Pro XML. Recherche par nom, comparaison de doublons et bilan sans chemins par défaut.

[Protocole et historique des vérifications](Documentation/Verification.md)
