<p align="center"><img src="docs/raccord.png" width="90" height="90" alt="Deux maillons entrelacés"></p>
<h1 align="center">Raccord 1.3.1 · Bêta publique 1</h1>
<p align="center"><strong>Retrouve les médias de ton projet après un changement de disque.</strong></p>
<p align="center">Mac et Windows · Lecture seule · Interface en français</p>
<p align="center"><a href="BETA.md">Participer à la bêta</a> · <a href="README.en.md">English</a> · <a href="Documentation/Guide.md">Guide</a> · <a href="Exemples/README.md">Exemples REAPER et Live 12</a> · <a href="CHANGELOG.md">Versions</a></p>

> **Deux fichiers `Ambiance.wav`. Lequel vérifier en premier ?** [Essai guidé et retours sur la bêta 1.3.1](https://github.com/Kinoscopy/raccord/issues/2) · du 31 décembre au 14 janvier 2027.
> Découvre le comparateur sur une capture ou essaie le projet fictif dans la [version HTML hors ligne](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-Portable.zip), sans installer REAPER ni charger de modèle.

## Télécharger Raccord 1.3.1

Décompresse l’archive de ton système. Aucun compte, abonnement ou modèle n’est nécessaire pour comparer les médias.

| Téléchargement direct | Démarrage | À savoir |
| --- | --- | --- |
| **[Mac universel](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-beta-Mac-universel.zip)** | Ouvre **Raccord.app** sur macOS 14 ou ultérieur. | Apple Silicon et Intel. Signature locale, sans notarisation Apple. Le lancement sur Intel reste à confirmer. |
| **[Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-beta-Windows-x64.zip)** | Ouvre **Raccord.exe** sur un PC Intel ou AMD 64 bits. | Exécutable non signé. |
| **[Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-beta-Windows-ARM64.zip)** | Ouvre **Raccord.exe** sur un PC Windows à processeur ARM64. | Exécutable non signé. |
| **[HTML hors ligne](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-Portable.zip)** | Ouvre le fichier HTML dans un navigateur récent. | Sans serveur ni connexion à un modèle. |

Sur Windows, l’interface s’ouvre dans le navigateur par défaut sur une adresse locale. Utilise **Quitter** pour arrêter le service. Le lancement des deux exécutables sur un PC personnel reste à vérifier. Si ton système bloque l’application, garde ses protections et utilise la version HTML.

[Exemples REAPER et Live 12](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-Exemples.zip) · [Toutes les archives](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.1-beta.1) · [Empreintes SHA-256](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/SHA256SUMS.txt) · [Sources et tests](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-Sources.zip)

Dans la démo, choisis **Interview 02.wav** et clique sur **Comparer**. Raccord affiche son avertissement même sans modèle. Si tu utilises déjà LM Studio ou Ollama en local, **Expliquer les contrôles** permet de demander une vérification concrète.

## Quelle piste vérifier en premier ?

Quand plusieurs fichiers portent le même nom, Raccord 1.3.1 calcule la priorité sur ton ordinateur. Il ignore les pistes déjà retenues ailleurs et compare les noms des dossiers en remontant depuis le dossier parent. Une piste doit être seule en tête et partager au moins un dossier. À égalité ou sans indice suffisant, le résultat reste **Indéterminé**.

![Comparateur de la bêta 1.3.1 avec une suggestion simulée](docs/comparaison-1.3.1.png)

Dans la démo, le projet cherche **Voix/Interview 02.wav**. Vérifie la prise dans **Voix** avant celle dans **Mix**. Pour **Port au matin.wav**, aucun dossier parent ne correspond. Une ressemblance de nom ne prouve jamais l’identité d’un média. La sélection et la confirmation restent manuelles.

## Essayer REAPER et Ableton Live

1. Ouvre le [kit d’essai REAPER et Live 12](Exemples/README.md).
2. Dans Raccord, choisis **Demo-REAPER.rpp** ou **Demonstration.als**, puis le dossier **Medias** du kit.
3. Vérifie les trois références. Il y a un nom unique, deux fichiers appelés **Ambiance.wav** et un média absent. Avec le RPP, Raccord donne la priorité à **Prise A**.

Ces fichiers fictifs servent uniquement au lecteur de Raccord. Les trois WAV sont silencieux. Pas besoin d’installer un logiciel de montage. [Détails du kit](Exemples/README.md)

| Format | Lecture |
| --- | --- |
| REAPER · `.rpp` | Lignes FILE directement dans les blocs SOURCE reconnus. Les anciens chemins restent du texte. |
| Ableton Live 12 · `.als` | Références de médias dans les blocs reconnus du set, prise en charge expérimentale. |
| Final Cut Pro · `.fcpxml` | Médias d’origine d’un export XML. |
| Texte · `.txt` | Un chemin UTF-8 par ligne. |

## Demander un contrôle au modèle local

Sur Mac et Windows, pour 2 à 24 pistes, choisis LM Studio ou Ollama dans **Comparer** et actualise la liste des modèles chargés. Sélectionne un modèle puis clique sur **Expliquer les contrôles**. Raccord lui demande une phrase sur le geste à faire et ce qu’il permet de repérer. Le modèle ne reçoit ni noms de fichiers, ni chemins, ni scores, ni numéros de piste.

Le filtre peut laisser passer un deux-points qui introduit une explication, comme dans « Comparer les durées : un écart peut signaler une coupe. » Si le modèle place la phrase entière entre guillemets droits, Raccord vérifie aussi son contenu. La suggestion peut être erronée. Raccord garde la priorité et son avertissement visibles si le serveur est indisponible ou si le filtre écarte la réponse. Le choix du média reste manuel.

Le moteur peut conserver ses propres journaux. Vérifie que le modèle s’exécute en local sans relais distant. [Fonctionnement et confidentialité](Documentation/Modeles-locaux.md)

## Construire et vérifier

Sur Mac Apple Silicon avec les outils de développement d’Apple, utilise `bash Verifier.sh` puis `bash Construire.sh`. L’application universelle est produite dans `.build/Raccord.app`. [Windows et HTML](PC/LISEZ-MOI.md) · [Vérifications locales](Documentation/Verification.md) · [Test de ponctuation avec Mistral et Qwen sous Windows](https://github.com/Kinoscopy/raccord/actions/workflows/ponctuation-131.yml)

## Vie privée

**Windows et HTML.** Seul le fichier de projet est lu pour en extraire les références. Le choix du dossier fournit des chemins relatifs. Même si le navigateur parle d’envoi, le comparateur traite ces données dans la page. Le navigateur peut retenir les derniers dossiers choisis et l’adresse locale. Sur Windows, Raccord.exe utilise 127.0.0.1 pour servir la fenêtre et joindre les moteurs locaux sur demande. Le fichier HTML autonome fonctionne sans accès réseau.

**Application Mac.**

Aucun compte, serveur ou service d’IA n’est nécessaire à l’application. Les anciens chemins restent du texte. Raccord lit la source que tu sélectionnes et recense les noms et métadonnées des fichiers du dossier choisi. Le processus principal ne dispose pas du droit réseau. Un service séparé possède le droit de connexion sortante et cible par code uniquement les deux serveurs sur 127.0.0.1. Raccord ne conserve pas d’historique. Le moteur peut tenir ses propres journaux. Le bilan ne montre que des compteurs par défaut. [Périmètre et limites](Documentation/Guide.md#confidentialite).

## Faire un retour

Quel résultat as-tu obtenu sur l’exemple REAPER ou Live 12 ? [Donner un avis sur la bêta](https://github.com/Kinoscopy/raccord/issues/new/choose). Les retours sont publics. Garde tes projets, captures, médias, chemins et journaux privés.

Projet indépendant. Les noms des logiciels servent à identifier les formats. La licence de diffusion du projet reste à déterminer.
