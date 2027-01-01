# Raccord 1.4.0 · Bêta publique 1 · Compilation 13 · 1er janvier 2027

[Télécharger Raccord 1.4.0](https://github.com/Kinoscopy/raccord/releases/tag/v1.4.0-beta.1) · [Guide illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Guide.pdf)

Les démos intégrées fonctionnent immédiatement. Pour recréer les dossiers fictifs de la carte et de la sauvegarde, suis les [instructions du kit](../Exemples/README.md).

La mention « Bêta privée 13 » en bas de la console est le libellé d’origine de la compilation 13. Cette bêta publique conserve les exécutables testés à l’identique.

<a id="bibliotheque"></a>
## Bibliothèque

### Démarrer

| Édition | Ouverture |
| --- | --- |
| HTML sur Mac ou PC | Décompresse l’archive et ouvre `Raccord-1.4.0-Portable.html` dans un navigateur récent. Aucune installation ni connexion requise. |
| Mac, macOS 14 ou ultérieur | Ouvre `Raccord.app`. La Bibliothèque s’affiche dans la fenêtre de l’application. Elle utilise une page locale dans une vue WebKit non persistante. |
| Windows x64 ou ARM64 | Ouvre `Raccord.exe` pour ton processeur. Le navigateur affiche la page servie sur cet ordinateur. Clique sur **Quitter Raccord** pour arrêter le service. |

Si la Bibliothèque intégrée au Mac ne s’affiche pas, choisis **Fichier > Ouvrir la bibliothèque dans le navigateur**. La page s’ouvre dans une session séparée. Sélectionne à nouveau tes fichiers. Si le système bloque une application, conserve ses protections et utilise le HTML portable.

<a id="carte"></a>
### Explorer la carte avant de déplacer un dossier

Tu veux réorganiser tes sons sur un disque externe. Quels morceaux risquent de perdre leurs liens ? À l’ouverture, clique sur **Carte** sous la console. Tu peux explorer cinq projets fictifs sans choisir de fichiers.

1. Clique sur **Nord**. Il partage avec **Aube** le chemin qui finit par `Sillage/Mer.wav` et avec **Rive** celui qui finit par `Sillage/Pluie.wav`. Ce sont deux liens directs.
2. Clique sur **Aube**. Son lien avec **Rive** est indirect. Nord fait le lien entre ces deux projets, qui ne citent aucun son en commun.
3. Essaie le filtre par nom, puis efface-le. **Solo** cite `Traverse/Pluie.wav`. Le même nom dans un autre dossier ne suffit pas à le relier à Nord et Rive. **Clair** reste également isolé. Le nom `Copie de pluie.wav` ne prouve pas qu’il s’agit d’une copie exacte.

Pour simuler une absence, choisis le dossier où se trouve un son, puis essaie son dossier parent. Compare les projets qui citent des chemins situés sous chaque dossier.

| Dossier supposé indisponible | Projets qui citent des sons dans ce dossier ou ses sous-dossiers |
| --- | --- |
| `Albums/Sillage` | Aube, Nord et Rive |
| `Albums` | Aube, Nord, Rive, Solo et Clair |

La simulation ne déplace et ne supprime aucun fichier. Elle indique les références à vérifier. Elle ne confirme ni l’existence des médias ni leur contenu. Un projet isolé peut lui aussi dépendre d’un dossier.

### Afficher tes propres projets sur la carte

1. Ouvre **Mes fichiers…**. Dans **Projets**, choisis **Dossier…** pour conserver l’arborescence ou **Fichiers…** pour sélectionner directement les documents. Sélectionne jusqu’à 100 projets REAPER (`.rpp`, `.rpp-bak`) ou Ableton Live (`.als`). Pour reprendre l’exemple, choisis le dossier `Projets` du [kit de la carte](../Exemples/Carte/LISEZ-MOI.md).
2. Choisis le parcours qui te convient.

| Ce que tu veux faire | Marche à suivre |
| --- | --- |
| Examiner les références sans lire les médias | Clique sur **Carte seule**. Tu n’as besoin ni des originaux ni de la sauvegarde. |
| Comparer aussi le contenu des fichiers | Choisis les dossiers à contrôler et clique sur **Lancer l’analyse**. Une fois le travail terminé, ouvre **Carte** pour voir les liens des résultats courants. |

**Comment lire les indices ?** Un chemin absolu indique un emplacement complet, par exemple `/Volumes/Fictif/Albums/Sillage/Mer.wav`. Un chemin relatif comme `Samples/Mer.wav` dépend du dossier de départ. Avec **Dossier…**, Raccord peut rapprocher des chemins relatifs si l’arborescence fournit une base fiable. Avec **Fichiers…**, il manque cette information. La carte ne relie jamais une référence relative à une référence absolue. Un lien absent ne garantit donc pas que deux projets utilisent des sons différents.

### Essayer la console d’analyse

Pour la [démo d’analyse](../Exemples/Bibliotheque/README.md), appuie sur **Lancer** dès l’ouverture. Raccord lit deux projets, neuf originaux et huit copies. Seule cette démo espace les lectures. Le bouton devient **Arrêt** pour interrompre l’analyse.

L’aiguille indique l’avancement des opérations. Pendant le travail, les arcs bleus apparaissent au hasard dans le tube et ne signalent aucune erreur. Coche **Lumière fixe** pour désactiver l’animation.

**Sources**, **Doublons** et **Sauvegarde** résument l’analyse. Ouvre **Résultats** pour examiner les détails. Dans **Médias**, déplie `Pluie.wav` pour voir les projets qui le citent. Tu peux filtrer cette liste par projet, rechercher un fichier ou un dossier et choisir un type de résultat.

### Lancer une analyse avec tes fichiers

Clique sur **Mes fichiers…** pour choisir tes sources. Les fichiers sélectionnés sont lus à vitesse normale. Tu peux examiner des projets seuls ou rechercher des doublons dans un dossier sans charger de projet.

1. **Projets**. Sélectionne plusieurs fichiers avec **Fichiers…** ou recherche les `.als`, `.rpp`, `.rpp-bak` et `.fcpxml` avec **Dossier…**. Ajoute les listes de chemins `.txt` uniquement par **Fichiers…**.
2. **Originaux**. Choisis le dossier contenant les médias. Par défaut, Raccord lit les fichiers audio reconnus, les projets et les listes TXT. **Inclure tous les fichiers visibles** étend la lecture à d’autres types, par exemple les vidéos.
3. **Sauvegarde**. Pour contrôler une copie, sélectionne aussi un dossier distinct au même niveau de l’arborescence. Évite les dossiers imbriqués. Si les deux dossiers portent le même nom, vérifie leurs emplacements avant de confirmer qu’ils sont distincts.
4. Clique sur **Lancer l’analyse**. Pour interrompre la lecture, clique sur **Arrêt**. Une fois l’analyse terminée, ouvre **Résultats** et consulte les **Alertes de lecture** avant de tirer une conclusion.

### Comprendre les résultats

Dans **Résultats**, la liste **Médias** regroupe les chemins absolus communs. Les références relatives y restent propres à chaque projet. La [carte](#carte) peut présenter des indices supplémentaires pour une sélection par dossier. Déplie la ligne pour voir les projets et les candidats de même nom, casse et extension comprises. Les dossiers parents communs peuvent indiquer quelle prise vérifier en premier. Les anciens chemins restent du texte et Raccord ne les ouvre jamais. Un fichier renommé peut rester absent de cet onglet même si la sauvegarde en contient une copie.

**Doublons audio** compare les fichiers audio des originaux, même ceux qu’aucun projet ne cite.

| Mention | Ce que Raccord a vérifié |
| --- | --- |
| Copies exactes | Les fichiers coïncident octet par octet, même si leurs noms diffèrent. |
| Même son PCM | Les échantillons et le format audio correspondent. Des métadonnées peuvent différer. Cette comparaison supplémentaire se limite aux WAV PCM simples mono ou stéréo, en 8, 16, 24 ou 32 bits entiers. |
| Homonymes différents | Les noms sont identiques et les fichiers diffèrent. Vérifie les prises avant toute décision. |

Raccord ne reconnaît pas un morceau à l’oreille et ne rapproche pas les réencodages. Même une copie exacte peut être indispensable à un autre projet.

**Sauvegarde** compare les chemins relatifs en priorité. **Identique** exige tous les octets au même chemin. **Modifié** signale une différence, même à taille égale. Si le chemin manque, une copie exacte disponible ailleurs apparaît comme **Déplacé ou renommé**. Chaque copie sert au plus une fois. Vérifie les lignes **Absent**, **Non vérifié** et **En plus** avant de conclure.

### Portée et confidentialité

Les projets sélectionnés séparément ne sont contrôlés dans la sauvegarde que s’ils figurent aussi parmi les originaux. Les éléments cachés, certains paquets et raccourcis ainsi que les fichiers non fournis par le navigateur peuvent échapper au contrôle. Raccord ne vérifie ni les droits d’accès sauvegardés, ni les dossiers vides, ni les plug-ins requis. Il ne garantit pas la restauration d’une session.

La Bibliothèque travaille sur cet appareil, sans envoi ni recours à un modèle. **Carte seule** lit les projets sélectionnés. La recherche de doublons et la vérification d’une sauvegarde lisent aussi le contenu des fichiers retenus dans les dossiers choisis. Choisis uniquement des dossiers stables et disponibles hors ligne. Une synchronisation peut entraîner un téléchargement. Le navigateur peut mémoriser les derniers emplacements. Raccord ne modifie aucun fichier analysé.

**Bilan** couvre toute l’analyse, même après filtrage. Par défaut, il contient uniquement des totaux anonymes. N’active les détails que si tu souhaites inclure des noms et chemins privés.

- Dans l’application Mac, sélectionne le texte du bilan puis appuie sur **⌘C** pour le copier dans le presse-papiers.
- Sur PC ou en HTML portable, clique sur **Enregistrer le bilan .txt** pour télécharger le rapport.

Pour vider la sélection, ouvre **Mes fichiers…** puis utilise **Effacer**. Sous Windows, clique sur **Quitter Raccord** avant de fermer l’onglet.

Le lecteur accepte jusqu’à 100 projets par analyse, 8 Mio par fichier de projet, 64 Mio de XML ALS décompressé, 5 000 références distinctes par document et 50 000 références au total. Chaque dossier est limité à 50 000 fichiers et 32 niveaux. Si le lot contient trop de chemins ou d’homonymes, réduis la sélection.

## Projet unique sur Mac

Clique sur **Projet unique** pour passer à la vue native dans la même fenêtre. Reviens à la Bibliothèque avec **⌘⇧B**. Chaque mode garde sa propre sélection. L’application Mac est signée localement, sans notarisation Apple.

Sous [Windows et en HTML portable](../PC/LISEZ-MOI.md), utilise les boutons **Projet unique** et **Bibliothèque** pour changer de mode dans le navigateur.

## Commencer par un exemple

Clique sur **Essayer REAPER**, sélectionne **Ambiance.wav** puis ouvre **Comparer**. Deux fichiers portent le même nom. Le projet cherche le dossier **Prise A**. Raccord te suggère de vérifier ce fichier en premier. Sélectionne un fichier puis clique sur **Retenir ce lien** pour essayer la sélection en mémoire, puis **Bilan** pour la consulter.

[Le kit d’essai](../Exemples/README.md) permet de refaire cette comparaison avec le projet fictif **Demo-REAPER.rpp** et le dossier **Medias**. Les exemples sont réservés au lecteur de Raccord. Passer à une démo remplace la recherche en cours.

## Lire un projet ou une sauvegarde REAPER

1. Dans Raccord, choisis un fichier `.rpp` ou `.rpp-bak` contenant **un seul projet REAPER en texte UTF-8 de 8 Mio maximum**. Une sauvegarde qui regroupe plusieurs versions sort de ce périmètre. [Types de fichiers dans le guide de REAPER, p. 28](https://www.reaper.fm/userguide/ReaperUserGuide734e.pdf#page=28)
2. Choisis le dossier où se trouvent les médias. Sélectionne une référence pour voir la piste de sa première occurrence et le nombre d’utilisations du média.
3. Vérifie les emplacements proposés. Raccord ne restaure aucune sauvegarde et ne modifie aucun lien dans le projet. La reconnexion se fait dans ton logiciel.

Recherche **Piste 2** pour isoler les médias dont la première occurrence se trouve sur la deuxième piste. Tu peux aussi saisir son nom. **P1** et **P2** désignent les fichiers proposés dans la comparaison.

**Comment lire le compteur ?** Si deux éléments du projet citent le même chemin dans deux lignes `FILE` valides, le média apparaît avec deux utilisations, même si tu ne l’as jamais écouté. Le compteur est indépendant du nombre de fichiers trouvés. La première piste et le nombre d’utilisations restent à l’écran, hors du bilan même détaillé et des demandes au modèle.

Le lecteur repère les lignes `FILE` directement dans les blocs `SOURCE` reconnus, y compris les sources imbriquées. Il ne valide pas toute la structure du projet et n’ouvre aucun ancien chemin. La comparaison fonctionne sans installer ni lancer REAPER et sans extension.

## Ableton Live 12

1. Choisis une copie locale d’un set enregistré au format `.als`. Raccord ne lance pas Live. La lecture repose sur les références de médias reconnues dans le document et peut être incomplète.
2. Choisis le dossier de la nouvelle bibliothèque, par exemple le dossier Samples du projet. Les sous-dossiers sont inclus. Un disque externe local convient si tu sélectionnes un dossier précis.
3. Recherche le nom d’une prise. Vérifie les sous-dossiers et les éventuels doublons. Clique sur **Voir dans le Finder** pour retrouver le fichier sélectionné.
4. Retourne dans le gestionnaire de fichiers de Live pour rétablir les liens et écouter le résultat. Avant de déplacer à nouveau le projet, consulte les fonctions de collecte des fichiers externes du [manuel Live 12](https://www.ableton.com/fr/live-manual/12/managing-files-and-sets/).

Une piste MIDI sans échantillon ne produit pas de référence audio. Les plug-ins, préréglages et sons incorporés ne sont pas inventoriés comme des fichiers audio externes. L’import ALS recherche les chemins `Path` et, à défaut, `RelativePath` sous `SampleRef/FileRef`. Un fichier peut contenir des médias dont la structure diffère. Aucune installation d’Ableton ou de Final Cut n’est requise pour la comparaison.

## Autres entrées

Les exports Final Cut Pro XML (.fcpxml) et les listes de chemins UTF-8 (.txt, un par ligne) restent disponibles. Les paquets .fcpxmld ne sont pas pris en charge. Pour les autres logiciels, prépare une liste TXT.

## Lire les résultats

| Mention | Signification |
| --- | --- |
| Nom unique | Un nom identique a été trouvé une seule fois sans ambiguïté dans les références. Vérifie la prise avant de la retenir. |
| À départager | Plusieurs références ou plusieurs fichiers portent le même nom. Les sous-dossiers communs sont classés en tête. |
| Absent | Aucun nom identique parmi les fichiers examinés. Vérifie aussi les différences de casse et les renommages. |
| Retenu | Un emplacement a été choisi en mémoire. Il ne peut pas être retenu deux fois. |

Le bilan complet se consulte en activant **Inclure les noms et chemins privés**. Les destinations y sont relatives au dossier choisi. Une nouvelle sélection réussie remplace la recherche précédente. Une lecture annulée ou en erreur conserve la dernière session valide.

## Vérifier la priorité

**Comparer** fait apparaître la proposition de Raccord dès qu’il y a plusieurs emplacements. Le calcul part du dossier contenant le média, puis remonte tant que les noms des dossiers concordent. Les fichiers déjà retenus pour une autre référence sont écartés. En cas d’égalité en tête ou si aucun dossier ne correspond, Raccord affiche **Indéterminé**. Le filtre ne change ni les numéros ni la priorité.

Dans la démo Ableton Live 12, **Interview 02.wav** existe dans les dossiers Voix et Mix. Le projet attend Voix. Le fichier P1 est à examiner en premier. **Port au matin.wav** ne partage aucun dossier parent avec les fichiers disponibles. Le résultat reste donc indéterminé. Dans les deux cas, écoute la prise dans ton logiciel avant de la retenir. On peut retenir un autre lien ou revenir sur son choix.

Avec ou sans modèle, Raccord affiche un avertissement adapté à la comparaison. Par exemple, pour **Interview 02.wav**, il rappelle que la ressemblance des dossiers ne suffit pas pour reconnaître la prise. Si tous les fichiers sont déjà retenus, il invite à vérifier les associations existantes.

## Demander un conseil au modèle local (facultatif)

1. Charge un modèle de conversation sur ce Mac et active le serveur local de LM Studio ou d’Ollama. Vérifie que les requêtes ne sont pas relayées à un autre appareil ou au cloud.
2. Clique sur **Modèle local**, choisis le moteur puis **Actualiser** et sélectionne un modèle chargé. Le choix reste en mémoire.
3. Pour 2 à 24 homonymes, **Comparer** montre les fichiers proposés et le sélecteur. Utilise **Voir la demande** pour lire le texte destiné au modèle. Clique sur **Expliquer les contrôles**. Depuis la 1.3.3, la consigne demande une phrase qui décrit un geste précis et le défaut à repérer.

Par exemple, écoute dans ton logiciel le début de chaque prise pour repérer un bruit de fond. Le modèle ne voit pas les médias et ne réalise pas le contrôle.

Le filtre introduit en 1.3.3 tient compte de certaines formulations de prudence et des mentions d’une sélection déjà faite. Il vise à écarter les ordres de choisir un fichier. Ses règles couvrent une partie des formulations françaises. Vérifie chaque conseil à l’écoute ou à l’image. Si sa réponse est écartée, la priorité et l’avertissement de Raccord restent visibles. La décision reste manuelle. [Fonctionnement du modèle local](Modeles-locaux.md)

<a id="confidentialite"></a>
## Confidentialité du mode Projet unique sur Mac

Le document choisi est lu en mémoire. Les anciens chemins ne sont jamais ouverts. L’inventaire utilise uniquement les noms et les métadonnées accessibles dans le dossier sélectionné. Les montages réseau, liens symboliques, éléments cachés, paquets et emplacements cloud reconnus sont écartés. Choisis une copie locale si nécessaire.

Raccord n’écrit pas de projet, ne crée aucun compte et n’envoie pas de statistiques. Les commandes **Actualiser**, **Expliquer les contrôles** et **Réessayer** déclenchent un échange avec l’API du moteur local. Le serveur peut enregistrer des journaux. **Effacer** vide la session en mémoire. Les fenêtres système, le Finder et le presse-papiers si tu copies du texte relèvent de macOS.

Les documents de référence sont limités à 8 Mio en entrée, le XML ALS décompressé à 64 Mio et les références distinctes à 5 000. Le dossier est limité à 50 000 entrées et 32 niveaux. Le fichier d’entrée .als doit être un flux gzip unique contenant le XML UTF-8 attendu ou un XML UTF-8 brut.

[Retour à la présentation](../README.md)
