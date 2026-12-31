<p align="center"><img src="docs/raccord.png" width="90" height="90" alt="Deux maillons entrelacés"></p>
<h1 align="center">Raccord 1.3.2 · Bêta publique 1 · Compilation 9</h1>
<p align="center"><strong>Retrouve les médias de ton projet après un changement de disque.</strong></p>
<p align="center">macOS 14+ · Windows x64 et ARM64 · HTML hors ligne · Lecture seule · Interface en français</p>
<p align="center"><a href="BETA.md">Tester la bêta</a> · <a href="README.en.md">English</a> · <a href="Documentation/Guide.md">Guide</a> · <a href="Exemples/README.md">Exemples REAPER et Live 12</a> · <a href="CHANGELOG.md">Versions</a></p>

**[Manuel illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Manuel.pdf)** · [Notes de version](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.2-beta.1)

## Télécharger Raccord

Choisis une archive ZIP et décompresse-la. Pour un premier essai sans installation ni IA, choisis **HTML hors ligne**. La démo fonctionne sans tes fichiers personnels.

| Téléchargement direct | Démarrage | À savoir |
| --- | --- | --- |
| **[Mac universel](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-beta-Mac-universel.zip)** | Ouvre **Raccord.app** sur macOS 14 ou ultérieur. | Apple Silicon et Intel. Signature locale, sans notarisation Apple. Le lancement sur Intel reste à confirmer. |
| **[Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-beta-Windows-x64.zip)** | Ouvre **Raccord.exe** sur un PC Intel ou AMD 64 bits. | Exécutable non signé. |
| **[Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-beta-Windows-ARM64.zip)** | Ouvre **Raccord.exe** sur un PC Windows à processeur ARM64. | Exécutable non signé. |
| **[HTML hors ligne](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Portable.zip)** | Ouvre le fichier HTML dans un navigateur récent. | Sans serveur ni connexion à un modèle. |

Sur Windows, l’interface s’ouvre dans le navigateur par défaut sur une adresse locale. Utilise **Quitter** pour arrêter le service. Les exécutables ont été compilés depuis macOS. Leur lancement sous Windows reste à vérifier. Si ton système bloque l’application, garde ses protections et utilise la version HTML.

[Exemples REAPER et Live 12](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Exemples.zip) · [Toutes les archives](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.2-beta.1) · [Empreintes SHA-256](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/SHA256SUMS.txt) · [Sources et tests](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Sources.zip)

> **Deux fichiers `Ambiance.wav`. Lequel vérifier en premier ?** [Essai guidé et retours sur la bêta 1.3.1](https://github.com/Kinoscopy/raccord/issues/2) · du 31 décembre au 14 janvier 2027.

## Essayer REAPER sans ouvrir de projet personnel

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

## Demander un contrôle au modèle local

Sur Mac et Windows, pour 2 à 24 fichiers, choisis LM Studio ou Ollama dans **Comparer** et actualise la liste des modèles chargés. Sélectionne un modèle puis clique sur **Expliquer les contrôles**. Raccord lui demande une phrase sur le geste à faire et ce qu’il permet de repérer. Le modèle ne reçoit ni noms de fichiers, ni chemins, ni scores, ni numéros de piste.

Le filtre peut laisser passer un deux-points qui introduit une explication, comme dans « Comparer les durées : un écart peut signaler une coupe. » Si le modèle place la phrase entière entre guillemets droits, Raccord vérifie aussi son contenu. La suggestion peut être erronée. Raccord garde la priorité et son avertissement visibles si le serveur est indisponible ou si le filtre écarte la réponse. Le choix du média reste manuel.

Le moteur peut conserver ses propres journaux. Vérifie que le modèle s’exécute en local sans relais distant. [Fonctionnement et confidentialité](Documentation/Modeles-locaux.md)

[Windows et HTML](PC/LISEZ-MOI.md) · [Résultats et limites des essais](Documentation/Verification.md)

## Vie privée

**Windows et HTML.** Seul le fichier de projet est lu pour en extraire les références. Le choix du dossier fournit des chemins relatifs. Même si le navigateur parle d’envoi, le comparateur traite ces données dans la page. Le navigateur peut retenir les derniers dossiers choisis et l’adresse locale. Sur Windows, Raccord.exe utilise 127.0.0.1 pour servir la fenêtre et joindre les moteurs locaux sur demande. Le fichier HTML autonome fonctionne sans accès réseau.

**Application Mac.**

Aucun compte, serveur ou service d’IA n’est nécessaire à l’application. Les anciens chemins restent du texte. Raccord lit la source que tu sélectionnes et recense les noms et métadonnées des fichiers du dossier choisi. Le processus principal ne dispose pas du droit réseau. Un service séparé possède le droit de connexion sortante et cible par code uniquement les deux serveurs sur 127.0.0.1. Raccord ne conserve pas d’historique. Le moteur peut tenir ses propres journaux. Le bilan ne montre que des compteurs par défaut. [Périmètre et limites](Documentation/Guide.md#confidentialite).

Les [retours sur la bêta publique 1.3.2](https://github.com/Kinoscopy/raccord/issues/new/choose) sont visibles de tous. Garde tes projets, captures, médias, chemins et journaux privés.

Projet indépendant. Les noms des logiciels servent à identifier les formats. La licence de diffusion du projet reste à déterminer.
