<p align="center"><img src="docs/raccord.png" width="90" height="90" alt="Deux maillons entrelacés"></p>
<h1 align="center">Raccord 1.2 · Bêta 1</h1>
<p align="center"><strong>Retrouve les médias de ton projet après un changement de disque.</strong></p>
<p align="center">Mac et Windows · Lecture seule · Interface en français</p>
<p align="center"><a href="BETA.md">Participer à la bêta</a> · <a href="README.en.md">English</a> · <a href="Documentation/Guide.md">Guide</a> · <a href="Exemples/README.md">Exemple Live 12</a> · <a href="CHANGELOG.md">Versions</a></p>

## Essayer sans compiler

**[Télécharger Raccord Portable pour Mac et PC](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-Portable.zip)** · Décompresse le ZIP et ouvre le fichier HTML dans un navigateur récent. La démo fonctionne hors ligne, sans compte ni IA. Dans **Interview 02.wav**, clique sur **Comparer**, choisis une prise et essaie **Retenir ce lien**.

Les applications ci-dessous ajoutent l’avis facultatif de LM Studio ou d’Ollama. Elles ne sont pas certifiées par un éditeur. Si le système bloque le lancement, garde tes protections et choisis le fichier HTML.

| Application | Après extraction du ZIP | Limites de cette bêta |
| --- | --- | --- |
| [Mac universel](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-beta-Mac-universel.zip) | Ouvre Raccord.app sur macOS 14 ou ultérieur, Apple Silicon ou Intel. | Signature locale, sans notarisation Apple. Le lancement sur Intel et le service intégré restent à vérifier. |
| [Windows x64](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-beta-Windows-x64.zip) · [Windows ARM64](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-beta-Windows-ARM64.zip) | Ouvre Raccord.exe. L’interface s’affiche dans le navigateur par défaut sur ce PC. Utilise **Quitter** pour arrêter le service. | Exécutables non signés. Interface et service testés sur Mac, démarrage sur Windows à confirmer. |

[Donner un avis](https://github.com/Kinoscopy/raccord/issues/1) · [Version et vérifications](https://github.com/Kinoscopy/raccord/releases/tag/v1.2.0-beta.1) · [Empreintes SHA-256](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/SHA256SUMS.txt) · [Sources Windows et HTML](https://github.com/Kinoscopy/raccord/releases/download/v1.2.0-beta.1/Raccord-1.2-Sources-PC-et-HTML.zip)

## Deux prises portent le même nom. Laquelle vérifier en premier ?

Ton projet cherchait `Voix/Interview 02.wav`. Après avoir changé de disque, tu retrouves un fichier dans **Voix** et un autre dans **Mix**. Raccord affiche les deux emplacements et la référence d’origine. Tu décides quel fichier écouter avant de reconnecter le média dans ton logiciel.

![Comparateur natif de Raccord. P1 est dans Voix et P2 dans Mix.](docs/comparateur-natif.png)

<details>
<summary><strong>Ton choix fait ? Voir le premier indice</strong></summary>

Commence par **P1**. Le dossier parent correspond à celui du projet. Si les deux prises se trouvaient dans des dossiers sans rapport avec le chemin d’origine, les noms seuls ne suffiraient pas. Dans les deux cas, écoute la prise avant de la retenir.

</details>

**Cette comparaison t’aiderait-elle sur un autre projet ?** Dans **Issues → New issue → Test de Raccord**, indique si tu as seulement lu cet exemple ou essayé l’application. Une phrase sur ce qui t’a aidé ou bloqué suffit. Les réponses sont publiques. Garde tes projets, captures et chemins privés.

## En trois gestes

1. Choisis ton projet ou une liste de références.
2. Sélectionne le dossier local dans lequel tu as déplacé les médias.
3. Vérifie les noms et les sous-dossiers. Ouvre le **Bilan** ou utilise **Voir dans le Finder** pour localiser une prise.

La comparaison respecte la casse et les extensions. Une correspondance de nom ne prouve pas que le son ou l’image sont identiques. Les médias ne sont ni lus pour analyse ni recopiés.

| Entrée | Références recherchées |
| --- | --- |
| Ableton Live 12 · `.als` | Médias référencés dans les blocs reconnus du set, en lecture expérimentale |
| REAPER · `.rpp` | Fichiers des blocs source |
| Final Cut Pro · `.fcpxml` | Médias d’origine de l’export XML |
| Texte · `.txt` | Un chemin UTF-8 par ligne |

## Essayer sans partager de projet

Une démonstration fictive est intégrée. Pour essayer l’import, choisis [Demonstration.als](Exemples/Demonstration.als) dans Raccord puis le dossier [Medias](Exemples/Medias). Tu devrais voir un nom unique, deux candidats pour un même nom et un fichier absent. Ce petit fichier est un extrait de test destiné uniquement au lecteur de Raccord. Les trois WAV sont silencieux.

## Compiler soi-même l’application Mac (facultatif)

Sur un Mac Apple Silicon équipé du compilateur Swift et du SDK macOS, depuis la racine du dossier, lance ces commandes.

```sh
bash Verifier.sh
bash Construire.sh
```

L’application est créée dans `.build/Raccord.app`. Aucune installation automatique. La compilation de référence utilise Swift 6.4 en mode Swift 5 et la bibliothèque zlib du système. La signature est locale, sans notarisation Apple. Conserve les protections de macOS en cas d’avertissement. [Détails des contrôles](Documentation/Verification.md).

## Avis local facultatif · Interface Mac

Ouvre **Modèle local**, choisis LM Studio ou Ollama, puis **Actualiser**. Sélectionne un modèle de conversation déjà chargé sur ce Mac. Pour 2 à 24 homonymes, **Comparer** permet de voir les indices et de demander un avis. Les noms et les chemins restent hors de la demande. Vérifie que le moteur ne relaie pas la requête vers le cloud ou un autre appareil. [Guide des modèles locaux](Documentation/Modeles-locaux.md).

| Ce qui a été essayé | Portée des résultats |
| --- | --- |
| Interface macOS | 19 contrôles de la fenêtre native avec des données fictives, dont la sélection et le retrait d’une prise |
| LM Studio | Deux réponses reçues d’un modèle Qwen local sur des cas fictifs |
| Ollama | [Treize scénarios de protocole simulés](Documentation/Ollama.md). Un essai avec un vrai moteur reste à faire. |
| Ableton Live 12 | Lecture expérimentale sur des extraits synthétiques. Des Sets enregistrés avec Live restent à tester. |

Ces essais ne couvrent pas encore le lancement du service intégré depuis l’application signée. [Détail des vérifications](Documentation/Verification.md).

## Vie privée

**Windows et HTML.** Seul le fichier de projet est lu pour en extraire les références. Le choix du dossier fournit des chemins relatifs. Même si le navigateur parle d’envoi, le comparateur traite ces données dans la page. Le navigateur peut retenir les derniers dossiers choisis et l’adresse locale. Sur Windows, Raccord.exe utilise 127.0.0.1 pour servir la fenêtre et joindre les moteurs locaux sur demande. Le fichier HTML autonome fonctionne sans accès réseau.

**Application Mac.**

Aucun compte, serveur ou service d’IA n’est nécessaire à l’application. Les anciens chemins restent du texte. Raccord lit la source que tu sélectionnes et recense les noms et métadonnées des fichiers du dossier choisi. Le processus principal ne dispose pas du droit réseau. Un service séparé possède le droit de connexion sortante et cible par code uniquement les deux serveurs sur 127.0.0.1. Raccord ne conserve pas d’historique. Le moteur peut tenir ses propres journaux. Le bilan ne montre que des compteurs par défaut. [Périmètre et limites](Documentation/Guide.md#confidentialite).

## Aider à tester

Tu as déjà Ollama sur Mac ? Un essai avec la démonstration intégrée et un modèle local aiderait à vérifier la compatibilité. [Essayer en quelques clics](Documentation/Ollama.md).

Tu utilises Live 12 sur Mac ? Un retour sur une session d’essai contenant une seule prise fictive est particulièrement utile. Précise la version de Live, le nombre de fichiers attendus et le nombre trouvé. Garde tes projets, captures et chemins privés. [Protocole court](CONTRIBUTING.md).

Projet indépendant. Les noms des logiciels servent à identifier les formats. La licence de diffusion reste à déterminer.
