# Raccord 1.3.2 · Bêta publique 1 · Compilation 9

[Télécharger Raccord 1.3.2](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.2-beta.1) · [Manuel illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Manuel.pdf)

Ce guide décrit l’application pour macOS 14 ou ultérieur, Apple Silicon et Intel. [Windows x64, ARM64 et HTML hors ligne](../PC/LISEZ-MOI.md). L’application Mac est signée localement, sans notarisation Apple. Si le système la bloque, garde les protections en place.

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

## Demander comment vérifier un média

1. Charge un modèle de conversation sur ce Mac et active le serveur local de LM Studio ou d’Ollama. Vérifie que les requêtes ne sont pas relayées à un autre appareil ou au cloud.
2. Clique sur **Modèle local**, choisis le moteur puis **Actualiser** et sélectionne un modèle chargé. Le choix reste en mémoire.
3. Pour 2 à 24 homonymes, **Comparer** montre les fichiers proposés et le sélecteur. Utilise **Voir la demande** pour lire le texte destiné au modèle. Clique sur **Expliquer les contrôles** pour demander une vérification concrète et une brève explication de la manière de la réaliser.

Par exemple, une suggestion peut t’indiquer comment comparer les durées dans ton logiciel de montage. Le modèle ne voit pas les médias et ne réalise pas le contrôle. Si sa réponse est écartée, la priorité et l’avertissement de Raccord restent visibles. La décision reste manuelle. [Fonctionnement du modèle local](Modeles-locaux.md)

<a id="confidentialite"></a>
## Confidentialité

Le document choisi est lu en mémoire. Les anciens chemins ne sont jamais ouverts. L’inventaire utilise uniquement les noms et les métadonnées accessibles dans le dossier sélectionné. Les montages réseau, liens symboliques, éléments cachés, paquets et emplacements cloud reconnus sont écartés. Choisis une copie locale si nécessaire.

Raccord n’écrit pas de projet, ne crée aucun compte et n’envoie pas de statistiques. Les commandes **Actualiser**, **Expliquer les contrôles** et **Réessayer** déclenchent un échange avec l’API du moteur local. Le serveur peut enregistrer des journaux. **Effacer** vide la session en mémoire. Les fenêtres système, le Finder et le presse-papiers si tu copies du texte relèvent de macOS.

Les documents de référence sont limités à 8 Mio en entrée, le XML ALS décompressé à 64 Mio et les références distinctes à 5 000. Le dossier est limité à 50 000 entrées et 32 niveaux. Le fichier d’entrée .als doit être un flux gzip unique contenant le XML UTF-8 attendu ou un XML UTF-8 brut.

[Retour à la présentation](../README.md)
