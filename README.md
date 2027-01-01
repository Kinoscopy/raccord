<p align="center"><img src="docs/raccord.png" width="90" height="90" alt="Deux maillons entrelacés"></p>
<h1 align="center">Raccord 1.4 · Bêta publique 1</h1>
<p align="center"><strong>Repère les projets qui dépendent du même son, compare les doublons audio et vérifie ta sauvegarde.</strong></p>
<p align="center">macOS 14+ · Windows x64 et ARM64 · HTML hors ligne · Lecture seule · Interface en français</p>
<p align="center"><a href="BETA.md">Essais guidés</a> · <a href="README.en.md">English</a> · <a href="Documentation/Guide.md">Guide</a> · <a href="Exemples/README.md">Exemples REAPER et Live 12</a> · <a href="CHANGELOG.md">Versions</a></p>

## Télécharger Raccord 1.4.0

**[Guide illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Guide.pdf)** · [Notes de version](https://github.com/Kinoscopy/raccord/releases/tag/v1.4.0-beta.1)

Choisis une archive ZIP et décompresse-la. Pour un premier essai sans installation ni IA, choisis **HTML hors ligne**. La démo fonctionne sans tes fichiers personnels.

| Téléchargement direct | Démarrage | À savoir |
| --- | --- | --- |
| **[Mac universel](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-beta-Mac-universel.zip)** | Ouvre **Raccord.app** sur macOS 14 ou ultérieur. | Apple Silicon et Intel. Signature locale, sans notarisation Apple. Le lancement sur Intel reste à confirmer. |
| **[Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-beta-Windows-x64.zip)** | Ouvre **Raccord.exe** sur un PC Intel ou AMD 64 bits. | Exécutable non signé. |
| **[Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-beta-Windows-ARM64.zip)** | Ouvre **Raccord.exe** sur un PC Windows à processeur ARM64. | Exécutable non signé. |
| **[HTML hors ligne](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Portable.zip)** | Ouvre le fichier HTML dans un navigateur récent. | Sans serveur ni connexion à un modèle. |

Sur Windows, l’interface s’ouvre dans le navigateur par défaut sur une adresse locale. Utilise **Quitter Raccord** pour arrêter le service. Les [essais Windows x64 et ARM64](https://github.com/Kinoscopy/raccord/actions/runs/53062896833) ont vérifié le démarrage des deux exécutables, la page servie localement, les 34 contrôles de la démo, le tube animé, la sélection d’un dossier de cinq projets fictifs et l’arrêt par **Quitter Raccord**. Si ton système bloque l’application, garde ses protections et utilise la version HTML.

[Exemples REAPER et Live 12](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Exemples.zip) · [Toutes les archives](https://github.com/Kinoscopy/raccord/releases/tag/v1.4.0-beta.1) · [Empreintes SHA-256](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/SHA256SUMS.txt) · [Sources et tests](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Sources.zip)

Les démos intégrées fonctionnent immédiatement. Pour recréer les dossiers fictifs de la carte et de la sauvegarde, suis les [instructions du kit](Exemples/README.md).

**Compilation 13.** La mention « Bêta privée 13 » en bas de la console est le libellé d’origine de la compilation 13. Cette bêta publique conserve les exécutables testés à l’identique.

![Comparaison audio sur la console de Raccord avec tube lumineux](docs/console-14.png)

## Essayer la Bibliothèque

- **Sans installation** sur Mac ou PC, ouvre `Raccord-1.4.0-Portable.html` décompressé dans un navigateur récent.
- **Sur Mac** avec macOS 14 ou ultérieur, ouvre `Raccord.app`. La Bibliothèque s’affiche directement dans l’application grâce à WebKit.
- **Sous Windows** x64 ou ARM64, ouvre `Raccord.exe` pour ton processeur. La Bibliothèque s’affiche dans le navigateur. Clique sur **Quitter Raccord** en fin de session pour arrêter le service local.

### Quels projets seraient touchés si tu déplaçais un dossier ?

Dès l’ouverture, clique sur **Carte** sous la console. Dans la démo de cinq projets, clique sur **Nord**. Il partage un chemin vers `Mer.wav` avec **Aube** et un chemin vers `Pluie.wav` avec **Rive**. Aube et Rive sont donc liés indirectement. Utilise le filtre par nom, puis simule l’absence du dossier **Sillage** pour voir les trois projets concernés. Essaie ensuite le dossier parent **Albums**. La simulation ne modifie aucun fichier.

Pour ta musique, ouvre **Mes fichiers…**. Dans **Projets**, choisis **Dossier…** ou **Fichiers…** pour sélectionner jusqu’à 100 projets REAPER (`.rpp`, `.rpp-bak`) ou Ableton Live (`.als`). Clique sur **Carte seule** pour lire les projets sans ouvrir les médias. Après **Lancer l’analyse**, clique sur **Carte** pour explorer les résultats courants.

Seul **Dossier…** peut fournir une base fiable pour rapprocher des chemins relatifs. Ces indices restent séparés des chemins absolus. La carte ne confirme ni la présence ni le contenu des sons. [Lire la carte et simuler une absence](Documentation/Guide.md#carte) · [Exemple de cinq projets](Exemples/Carte/LISEZ-MOI.md)

![Carte des liens entre les projets fictifs Aube, Nord et Rive](docs/carte-14.png)

### Comparer les fichiers et vérifier une sauvegarde

Pour la [démo d’analyse](Exemples/Bibliotheque/README.md) de deux projets, appuie sur **Lancer**. Le bouton devient **Arrêt** pendant le travail. Raccord espace les lectures des exemples pour laisser le temps de suivre l’aiguille. Les arcs bleus aléatoires dans le tube ne signalent aucune erreur. Coche **Lumière fixe** pour désactiver l’animation.

**Sources**, **Doublons** et **Sauvegarde** résument l’analyse. Clique sur **Résultats** pour voir les détails et les filtres. Dans **Médias**, repère le fichier partagé `Pluie.wav`. Dans **Sauvegarde**, un échantillon de `Porte.wav` a changé malgré une taille identique.

Pour tes propres fichiers, ouvre **Mes fichiers…**. Sélectionne des projets, un dossier d’originaux ou les deux. Ajoute la copie à contrôler si tu as choisi des originaux. Clique sur **Lancer l’analyse**. Raccord lit tes fichiers à vitesse normale. Vérifie les **Alertes de lecture** dans **Résultats**.

La Bibliothèque fonctionne **en local et sans IA**. Pour comparer les originaux et la sauvegarde, elle lit le contenu des fichiers retenus dans ces dossiers. Le contrôle porte uniquement sur ce périmètre. [Mode d’emploi et limites](Documentation/Guide.md#bibliotheque) · [Jeu d’essai](Exemples/Bibliotheque/README.md) · [Vérifications](Documentation/Verification.md)

## Essayer REAPER en mode Projet unique

Depuis la Bibliothèque, clique sur **Projet unique**. Sur Mac, tu retrouves la vue native dans la même fenêtre. Reviens à la Bibliothèque avec **⌘⇧B**. Dans le navigateur, utilise le bouton **Bibliothèque**.

1. Clique sur **Essayer REAPER** sur Mac ou sur **REAPER** dans Windows et HTML. La démo reproduit le [projet fictif du kit](Exemples/README.md) et ses trois fichiers de test.
2. Repère **Ambiance.wav**. Le projet utilise ce média une fois sur la piste **Ambiance**. Deux fichiers du dossier portent pourtant ce nom.
3. Ouvre **Comparer**. Le dossier **Prise A** correspond à celui du projet. Raccord propose de le vérifier en premier et te laisse choisir le fichier.

![Démo REAPER avec un nom unique, un doublon et un fichier absent](docs/raccord-1.3.2.png)

Recherche **Piste 2** pour isoler les médias dont la première occurrence se trouve sur la deuxième piste. Tu peux aussi saisir son nom. **P1** et **P2** désignent les fichiers proposés dans la comparaison.

![Comparaison des deux fichiers Ambiance.wav sans recours à un modèle](docs/comparaison-1.3.2.png)

La démo **Ableton Live 12** reste disponible. Essaie **Interview 02.wav** pour voir une priorité, puis **Port au matin.wav** pour un résultat indéterminé.

## Retrouver les médias de ton projet

Dans Raccord, choisis ton projet puis le dossier qui contient les médias déplacés. Aucun compte, abonnement, modèle ou logiciel de montage n’est nécessaire. Tu peux examiner un projet REAPER sans installer ni lancer REAPER et sans extension.

| Format | Lecture |
| --- | --- |
| REAPER · `.rpp`, `.rpp-bak` | Un seul projet texte UTF-8 de 8 Mio maximum. Raccord repère les lignes `FILE` directement dans les blocs `SOURCE` reconnus. |
| Ableton Live 12 · `.als` | Références de médias dans les blocs reconnus du set, prise en charge expérimentale. |
| Final Cut Pro · `.fcpxml` | Médias d’origine d’un export XML. |
| Texte · `.txt` | Un chemin UTF-8 par ligne. |

Pour REAPER, l’écran indique la piste de la première occurrence et le nombre d’utilisations de chaque média. Chaque référence `FILE` valide dans une source de média compte une fois, quel que soit le nombre d’écoutes. Ces deux indications restent hors du bilan et des demandes au modèle.

Raccord ne réécrit aucun projet et ne restaure aucune sauvegarde. Vérifie la prise à l’écoute et rétablis le lien dans ton logiciel. [Guide de Raccord](Documentation/Guide.md) · [Types de fichiers dans le guide de REAPER, p. 28](https://www.reaper.fm/userguide/ReaperUserGuide734e.pdf#page=28)

## Comment Raccord calcule la priorité

Raccord écarte les fichiers déjà retenus ailleurs. Il compte les noms de dossiers consécutifs qui correspondent, en partant du dossier parent. Il faut un seul fichier en tête et au moins un dossier commun. À égalité ou sans indice suffisant, le résultat reste **Indéterminé**. Un nom identique ne garantit jamais le contenu.

## Demander un conseil en mode Projet unique (facultatif)

Sur Mac et Windows, pour 2 à 24 fichiers, choisis LM Studio ou Ollama dans **Comparer** et actualise la liste des modèles chargés. Sélectionne un modèle puis clique sur **Expliquer les contrôles**. Depuis la 1.3.3, Raccord demande au modèle de décrire en une phrase un geste précis et le défaut à repérer. Par exemple, « Écouter le début de chaque prise pour repérer un bruit de fond. » Le modèle ne reçoit ni noms de fichiers, ni chemins, ni scores, ni numéros de piste.

Le filtre introduit en 1.3.3 peut laisser passer une mise en garde ou la description d’un choix déjà fait. Il vise à écarter les ordres de sélectionner un fichier. Ces règles couvrent une partie des formulations en français. Un conseil utile peut être écarté et un conseil affiché peut être erroné. Raccord garde la priorité et son avertissement visibles si le serveur est indisponible ou si le filtre écarte la réponse. Le choix du média reste manuel.

Le moteur peut conserver ses propres journaux. Vérifie que le modèle s’exécute en local sans relais distant. [Fonctionnement et confidentialité](Documentation/Modeles-locaux.md)

[Windows et HTML](PC/LISEZ-MOI.md) · [Vérifications par version](Documentation/Verification.md)

## Vie privée

**Bibliothèque.** Les anciens chemins restent du texte. Les fichiers retenus sont comparés dans la page, sans envoi à un serveur. Préfère des dossiers locaux disponibles hors ligne. Un service de synchronisation peut télécharger des fichiers à la demande. **Bilan** affiche uniquement des totaux anonymes par défaut. Dans l’application Mac, sélectionne le texte puis appuie sur **⌘C**. Dans le navigateur, utilise **Enregistrer le bilan .txt**. Les détails facultatifs peuvent révéler des noms et chemins privés.

**Projet unique sur Windows et HTML.** Seul le fichier de projet est lu pour en extraire les références. Le choix du dossier fournit des chemins relatifs. Même si le navigateur parle d’envoi, le comparateur traite ces données dans la page. Le navigateur peut retenir les derniers dossiers choisis et l’adresse locale. Sur Windows, Raccord.exe utilise 127.0.0.1 pour servir la fenêtre et joindre les moteurs locaux sur demande. Le fichier HTML autonome fonctionne sans accès réseau.

**Projet unique dans l’application Mac.**

Aucun compte, serveur ou service d’IA n’est nécessaire à l’application. Les anciens chemins restent du texte. Raccord lit la source que tu sélectionnes et recense les noms et métadonnées des fichiers du dossier choisi. Le processus principal ne dispose pas du droit réseau. Un service séparé possède le droit de connexion sortante et cible par code uniquement les deux serveurs sur 127.0.0.1. Raccord ne conserve pas d’historique. Le moteur peut tenir ses propres journaux. Le bilan ne montre que des compteurs par défaut. [Périmètre et limites](Documentation/Guide.md#confidentialite).

Les [retours sur la bêta publique 1.4.0](https://github.com/Kinoscopy/raccord/issues/new/choose) sont visibles de tous. Garde tes projets, captures, médias, chemins et journaux privés.

Projet indépendant. Les noms des logiciels servent à identifier les formats. La licence de diffusion du projet reste à déterminer.
