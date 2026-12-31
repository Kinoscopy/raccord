# Raccord 1.3.1 • Retrouver les fichiers d’un projet

Mac Apple Silicon et Intel, macOS 14 ou version ultérieure. L’application est signée localement. Elle ne bénéficie pas de la notarisation Apple. Si le système la bloque, garde les protections en place.

## Commencer par un exemple

Lance Raccord et clique sur **À départager**. Sélectionne **Interview 02.wav**, puis **Comparer**. La prise existe dans deux dossiers fictifs, Voix et Mix. Choisis Voix, puis **Retenir ce lien**. Le bouton **Bilan** résume tes décisions.

Pour tester le lecteur, ouvre **Choisir un fichier…** et sélectionne [Demonstration.als](../Exemples/Demonstration.als), puis **Choisir un dossier…** et sélectionne [Medias](../Exemples/Medias). Ce fichier de démonstration a été créé pour Raccord uniquement. Ne l’ouvre pas dans Live.

## REAPER

Sélectionne un projet texte .rpp dans Raccord. Le lecteur repère les lignes FILE dans les blocs SOURCE, y compris les sources imbriquées. Il ne valide pas toute la structure du projet et ne remplace aucun média. Les anciens chemins ne sont pas ouverts.

Pour essayer sans projet personnel, ouvre [Demo-REAPER.rpp](../Exemples/Demo-REAPER.rpp) dans Raccord, choisis le dossier [Medias](../Exemples/Medias) et examine Ambiance.wav. Prise A est la priorité car le nom du dossier parent correspond. L’exemple sert uniquement au lecteur de Raccord.

## Ableton Live 12

1. Choisis une copie locale d’un set enregistré au format `.als`. Raccord ne lance pas Live. La lecture repose sur les références de médias reconnues dans le document et peut être incomplète.
2. Choisis le dossier de la nouvelle bibliothèque, par exemple le dossier Samples du projet. Les sous-dossiers sont inclus. Un disque externe local convient si tu sélectionnes un dossier précis.
3. Recherche le nom d’une prise. Vérifie les sous-dossiers et les éventuels doublons. Clique sur **Voir dans le Finder** pour retrouver la piste sélectionnée.
4. Retourne dans le gestionnaire de fichiers de Live pour rétablir les liens et écouter le résultat. Avant de déplacer à nouveau le projet, consulte les fonctions de collecte des fichiers externes du [manuel Live 12](https://www.ableton.com/fr/live-manual/12/managing-files-and-sets/).

Une piste MIDI sans échantillon ne produit pas de référence audio. Les plug-ins, préréglages et sons incorporés ne sont pas inventoriés comme des fichiers audio externes. L’import ALS recherche les chemins `Path` et, à défaut, `RelativePath` sous `SampleRef/FileRef`. Un fichier peut contenir des médias dont la structure diffère. Aucune installation d’Ableton ou de Final Cut n’est requise pour la comparaison.

## Autres entrées

Les fichiers REAPER en texte (.rpp), les exports Final Cut Pro XML (.fcpxml) et les listes de chemins UTF-8 (.txt, un par ligne) restent disponibles. Les paquets .fcpxmld ne sont pas pris en charge. Pour les autres logiciels, prépare une liste TXT.

## Lire les résultats

| Mention | Signification |
| --- | --- |
| Nom unique | Un nom identique a été trouvé une seule fois sans ambiguïté dans les références. Vérifie la prise avant de la retenir. |
| À départager | Plusieurs références ou plusieurs fichiers portent le même nom. Les sous-dossiers communs sont classés en tête. |
| Absent | Aucun nom identique parmi les fichiers examinés. Vérifie aussi les différences de casse et les renommages. |
| Retenu | Un emplacement a été choisi en mémoire. Il ne peut pas être retenu deux fois. |

Le bilan complet se consulte en activant **Inclure les noms et chemins privés**. Les destinations y sont relatives au dossier choisi. Une nouvelle sélection réussie remplace la recherche précédente. Une lecture annulée ou en erreur conserve la dernière session valide.

## Vérifier la priorité

**Comparer** fait apparaître la proposition de Raccord dès qu’il y a plusieurs emplacements. Le calcul part du dossier contenant le média, puis remonte tant que les noms des dossiers concordent. Les pistes déjà retenues pour une autre référence sont écartées. En cas d’égalité en tête ou si aucun dossier ne correspond, Raccord affiche **Indéterminé**. Le filtre ne change ni les numéros ni la priorité.

Dans l’exemple, **Interview 02.wav** a une piste sous Voix et une autre sous Mix. Le projet attend Voix. La piste P1 est à examiner en premier. **Port au matin.wav** ne partage aucun dossier parent avec les pistes disponibles. Le résultat reste donc indéterminé. Dans les deux cas, écoute la prise dans ton logiciel avant de la retenir. On peut retenir un autre lien ou revenir sur son choix.

Avec ou sans modèle, Raccord affiche un avertissement adapté à la comparaison. Par exemple, pour **Interview 02.wav**, il rappelle que la ressemblance des dossiers ne suffit pas pour reconnaître la prise. Si toutes les pistes sont déjà retenues, il invite à vérifier les associations existantes.

## Demander comment vérifier un média

1. Charge un modèle de conversation sur ce Mac et active le serveur local de LM Studio ou d’Ollama. Vérifie que les requêtes ne sont pas relayées à un autre appareil ou au cloud.
2. Clique sur **Modèle local**, choisis le moteur puis **Actualiser** et sélectionne un modèle chargé. Le choix reste en mémoire.
3. Pour 2 à 24 homonymes, **Comparer** montre les pistes et le sélecteur. Utilise **Voir la demande** pour lire le texte destiné au modèle. Clique sur **Expliquer les contrôles** pour demander une vérification concrète et une brève explication de la manière de la réaliser.

Par exemple, une suggestion peut t’indiquer comment comparer les durées dans ton logiciel de montage. Le modèle ne voit pas les médias et ne réalise pas le contrôle. Si sa réponse est écartée, la priorité et l’avertissement de Raccord restent visibles. La décision reste manuelle. [Fonctionnement du modèle local](Modeles-locaux.md)

<a id="confidentialite"></a>
## Confidentialité

Le document choisi est lu en mémoire. Les anciens chemins ne sont jamais ouverts. L’inventaire utilise uniquement les noms et les métadonnées accessibles dans le dossier sélectionné. Les montages réseau, liens symboliques, éléments cachés, paquets et emplacements cloud reconnus sont écartés. Choisis une copie locale si nécessaire.

Raccord n’écrit pas de projet, ne crée aucun compte et n’envoie pas de statistiques. Les commandes **Actualiser**, **Expliquer les contrôles** et **Réessayer** déclenchent un échange avec l’API du moteur local. Le serveur peut enregistrer des journaux. **Effacer** vide la session en mémoire. Les fenêtres système, le Finder et le presse-papiers si tu copies du texte relèvent de macOS.

Les documents de référence sont limités à 8 Mio en entrée, le XML ALS décompressé à 64 Mio et les références distinctes à 5 000. Le dossier est limité à 50 000 entrées et 32 niveaux. Le fichier d’entrée .als doit être un flux gzip unique contenant le XML UTF-8 attendu ou un XML UTF-8 brut.

[Retour à la présentation](../README.md)
