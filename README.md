<p align="center"><img src="docs/raccord.png" width="90" height="90" alt="Deux maillons entrelacés"></p>
<h1 align="center">Raccord 1.3 · Bêta 1</h1>
<p align="center"><strong>Retrouve les médias de ton projet après un changement de disque.</strong></p>
<p align="center">Mac et Windows · Lecture seule · Interface en français</p>
<p align="center"><a href="BETA.md">Participer à la bêta</a> · <a href="README.en.md">English</a> · <a href="Documentation/Guide.md">Guide</a> · <a href="Exemples/README.md">Exemples REAPER et Live 12</a> · <a href="CHANGELOG.md">Versions</a></p>

## Essayer sans compiler

**[Télécharger Raccord Portable pour Mac et PC](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-Portable.zip)**. Décompresse le ZIP et ouvre le fichier HTML dans un navigateur récent. Dans la démo, sélectionne **Interview 02.wav** et clique sur **Comparer**. Tu peux tout essayer hors ligne, sans compte ni modèle.

| Version | Démarrage après extraction | À savoir |
| --- | --- | --- |
| [Mac universel](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-beta-Mac-universel.zip) | Ouvre Raccord.app sur macOS 14 ou ultérieur. | Apple Silicon et Intel. Signature locale, sans notarisation Apple. Le lancement sur Intel reste à confirmer. |
| [Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-beta-Windows-x64.zip) · [Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-beta-Windows-ARM64.zip) | Ouvre Raccord.exe. L’interface apparaît dans le navigateur par défaut sur ce PC. | Exécutables non signés. Utilise **Quitter** pour arrêter le service local. |

Si ton système bloque une application, conserve ses protections et préfère la version HTML. [Toutes les archives](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.0-beta.1) · [Empreintes SHA-256](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/SHA256SUMS.txt) · [Sources et tests](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-Sources.zip) · [Tests Windows](https://github.com/Kinoscopy/raccord/actions/workflows/windows-13.yml)

## Quelle piste vérifier en premier ?

Quand plusieurs fichiers portent le même nom, Raccord 1.3 calcule la priorité sur ton ordinateur. Il ignore les pistes déjà retenues ailleurs et compare les noms des dossiers en remontant depuis le dossier parent. Une piste doit être seule en tête et partager au moins un dossier. À égalité ou sans indice suffisant, le résultat reste **Indéterminé**.

![Comparateur de la bêta 1.3 avec la priorité locale à gauche et une explication simulée à droite](docs/comparaison-1.3.png)

Dans la démo, le projet cherche **Voix/Interview 02.wav**. Vérifie la prise dans **Voix** avant celle dans **Mix**. Pour **Port au matin.wav**, aucun dossier parent ne correspond. Une ressemblance de nom ne prouve jamais l’identité d’un média. La sélection et la confirmation restent manuelles.

## Essayer REAPER et Ableton Live

1. Décompresse le [kit d’essai REAPER et Live 12](https://github.com/Kinoscopy/raccord/releases/download/v1.3.0-beta.1/Raccord-1.3-Exemples.zip).
2. Dans Raccord, choisis **Demo-REAPER.rpp** ou **Demonstration.als**, puis le dossier **Medias** du kit.
3. Vérifie les trois références. Il y a un nom unique, deux fichiers appelés **Ambiance.wav** et un média absent. Avec le RPP, Raccord donne la priorité à **Prise A**.

Ces fichiers fictifs servent uniquement au lecteur de Raccord. Les trois WAV sont silencieux. Pas besoin d’installer un logiciel de montage. [Détails du kit](Exemples/README.md)

| Format | Lecture |
| --- | --- |
| REAPER · `.rpp` | Lignes FILE directement dans les blocs SOURCE reconnus. Les anciens chemins restent du texte. |
| Ableton Live 12 · `.als` | Références de médias dans les blocs reconnus du set, prise en charge expérimentale. |
| Final Cut Pro · `.fcpxml` | Médias d’origine d’un export XML. |
| Texte · `.txt` | Un chemin UTF-8 par ligne. |

## Explication facultative sur Mac et Windows

Dans **Comparer**, pour 2 à 24 pistes, choisis LM Studio ou Ollama et actualise la liste des modèles locaux déjà chargés. Sélectionne un modèle puis clique sur **Expliquer ce résultat**. Le modèle reçoit un constat général et des consignes fixes. Il ne voit ni noms, ni chemins, ni scores, ni numéros de piste. Son texte peut être erroné et ne modifie aucun choix. Les priorités restent disponibles sans modèle et au-delà de 24 pistes.

Le moteur peut conserver ses propres journaux. Vérifie que le modèle s’exécute en local sans relais distant. [Fonctionnement et confidentialité](Documentation/Modeles-locaux.md)

## Construire et vérifier

Sur Mac Apple Silicon avec les outils de développement d’Apple, utilise `bash Verifier.sh` puis `bash Construire.sh`. L’application universelle est produite dans `.build/Raccord.app`. [Windows et HTML](PC/LISEZ-MOI.md) · [Vérifications locales](Documentation/Verification.md) · [Tests Windows avec modèles et import REAPER](https://github.com/Kinoscopy/raccord/actions/workflows/windows-13.yml)

## Vie privée

**Windows et HTML.** Seul le fichier de projet est lu pour en extraire les références. Le choix du dossier fournit des chemins relatifs. Même si le navigateur parle d’envoi, le comparateur traite ces données dans la page. Le navigateur peut retenir les derniers dossiers choisis et l’adresse locale. Sur Windows, Raccord.exe utilise 127.0.0.1 pour servir la fenêtre et joindre les moteurs locaux sur demande. Le fichier HTML autonome fonctionne sans accès réseau.

**Application Mac.**

Aucun compte, serveur ou service d’IA n’est nécessaire à l’application. Les anciens chemins restent du texte. Raccord lit la source que tu sélectionnes et recense les noms et métadonnées des fichiers du dossier choisi. Le processus principal ne dispose pas du droit réseau. Un service séparé possède le droit de connexion sortante et cible par code uniquement les deux serveurs sur 127.0.0.1. Raccord ne conserve pas d’historique. Le moteur peut tenir ses propres journaux. Le bilan ne montre que des compteurs par défaut. [Périmètre et limites](Documentation/Guide.md#confidentialite).

## Faire un retour

Quel résultat as-tu obtenu sur l’exemple REAPER ou Live 12 ? [Donner un avis sur la bêta](https://github.com/Kinoscopy/raccord/issues/new/choose). Les retours sont publics. Garde tes projets, captures, médias, chemins et journaux privés.

Projet indépendant. Les noms des logiciels servent à identifier les formats. La licence de diffusion du projet reste à déterminer.
