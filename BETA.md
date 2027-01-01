# Essayer Raccord 1.4.0 · Bêta publique 1 · Compilation 13 · 1er janvier 2027

[Télécharger Raccord 1.4.0](https://github.com/Kinoscopy/raccord/releases/tag/v1.4.0-beta.1) · [Guide illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Guide.pdf)

Les démos intégrées fonctionnent immédiatement. Pour recréer les dossiers fictifs de la carte et de la sauvegarde, suis les [instructions du kit](Exemples/README.md).

La mention « Bêta privée 13 » en bas de la console est le libellé d’origine de la compilation 13. Cette bêta publique conserve les exécutables testés à l’identique.

## Explorer les cinq projets de la carte

Ouvre la page HTML portable ou lance l’application Mac ou Windows. Dès l’ouverture, clique sur **Carte** sous la console.

1. Clique sur **Nord**. Il cite `Mer.wav` comme **Aube**, et `Pluie.wav` comme **Rive**. Aube et Rive sont reliés indirectement par Nord.
2. Essaie le filtre par nom, puis efface le filtre. **Solo** cite aussi un fichier nommé `Pluie.wav`, dans un autre dossier. Solo et **Clair** restent isolés.
3. Simule l’absence de **Sillage**, le dossier qui contient les deux sons partagés. Trois projets le citent. Choisis ensuite le dossier parent **Albums**. Les cinq projets citent des sons situés sous ce dossier. La simulation ne déplace aucun fichier.

Pour refaire ce parcours avec le [kit de la carte](Exemples/Carte/LISEZ-MOI.md), ouvre **Mes fichiers…**. Dans **Projets**, clique sur **Dossier…**, sélectionne `Exemples/Carte/Projets`, puis clique sur **Carte seule**. Raccord lit les projets sans ouvrir les médias.

Tu peux choisir jusqu’à 100 projets `.als`, `.rpp` ou `.rpp-bak` par **Dossier…** ou **Fichiers…**. Les indices tirés des chemins relatifs nécessitent un dossier sélectionné et une base fiable. Raccord les sépare des chemins absolus. [Comprendre les limites de la carte](Documentation/Guide.md#carte)

## Comparer les médias et vérifier une sauvegarde

Pour cet exercice indépendant, ouvre Raccord sur la démo de la Bibliothèque. Clique sur **Lancer** pour essayer l’analyse de deux projets. Seules les lectures des [exemples intégrés](Exemples/Bibliotheque/README.md) sont espacées. Pendant le travail, le bouton devient **Arrêt**. L’aiguille suit l’analyse. Les arcs bleus aléatoires ne signalent aucune erreur. Essaie **Lumière fixe** pour couper l’animation.

Parcours les résumés **Sources**, **Doublons** et **Sauvegarde**, puis ouvre **Résultats**.

1. Dans **Médias**, repère six chemins distincts pour deux projets. Tous deux citent `Pluie.wav`. Les deux candidats pour `Vent.wav` restent à départager.
2. Dans **Doublons audio**, distingue la copie exacte de la pluie, les échantillons PCM identiques des deux fichiers de mer et les deux vents de contenus différents.
3. Dans **Sauvegarde**, vérifie les neuf originaux. Six sont identiques au même chemin. L’entretien a changé de nom, la porte est modifiée et les pas sont absents.
4. Filtre la liste, ferme **Résultats** et ouvre **Bilan**. Les totaux anonymes couvrent toujours l’analyse entière. Active les détails uniquement si tu souhaites voir les noms et chemins privés.

Dans l’application Mac, sélectionne le texte du bilan puis utilise **⌘C**. Sur PC et en HTML portable, clique sur **Enregistrer le bilan .txt**.

Pour refaire cette analyse à vitesse normale avec le [kit de la Bibliothèque](Exemples/Bibliotheque/README.md), choisis **Mes fichiers…**, puis **Lancer l’analyse** après la sélection. **Carte** ouvre alors les résultats courants.

Pour les deux essais suivants, choisis **Projet unique**. Sur Mac, **⌘⇧B** ramène à la Bibliothèque.

## Démo REAPER

1. Clique sur **Essayer REAPER** sur Mac ou sur **REAPER** dans Windows et HTML. Attends-toi à un nom unique, un doublon et une référence absente.
2. Sélectionne **Ambiance.wav**. Vérifie que le projet indique une utilisation sur la piste **Ambiance**, même si la recherche propose deux fichiers.
3. Saisis **Piste 2** dans la recherche puis ouvre **Comparer**. Raccord doit proposer **Prise A** et montrer sa mise en garde sans sélectionner de fichier. Vérifie que tu peux choisir **Prise B** et annuler ce choix.
4. Consulte le bilan. La première piste et le nombre d’utilisations doivent rester absents, même avec les chemins activés.
5. Pour vérifier le lecteur, ouvre **Demo-REAPER.rpp** puis le dossier **Medias** du [kit](Exemples/README.md). Compare le résultat avec la démo.

## Démo Ableton Live 12

Dans la démo, ouvre **Comparer** sur **Interview 02.wav**, puis sur **Port au matin.wav**. Un fichier doit être proposé dans le premier cas. Dans le second, le résultat reste indéterminé. Tu gardes la décision finale.

Sans activer l’IA, vérifie que la mise en garde apparaît avec la priorité. Sur **Interview 02.wav**, Raccord rappelle qu’il faut encore vérifier le contenu. Sur **Port au matin.wav**, il explique pourquoi le nom seul ne suffit pas.

## Explications facultatives sur Mac et Windows

Sur Mac ou Windows, si tu utilises déjà LM Studio ou Ollama en local, sélectionne un modèle chargé et clique sur **Expliquer les contrôles**. Raccord doit conserver la même priorité avec ou sans conseil. Si la réponse est écartée, vérifie que la priorité et la mise en garde restent visibles et que la sélection reste inchangée. [Test de ponctuation de la 1.3.1 sous Windows](https://github.com/Kinoscopy/raccord/actions/workflows/ponctuation-131.yml)

## Vérifications du filtre introduit dans la 1.3.3

- Vérifie que le conseil nomme un geste précis et le défaut à repérer. Par exemple, « Comparer les durées des prises pour repérer une coupure. »
- Distingue une mise en garde, la description d’une sélection existante et un ordre de choisir un fichier. Le filtre vise à écarter les ordres. Ses règles ne couvrent pas toutes les formulations françaises.
- Suis le [protocole de comparaison](Documentation/Verification.md) pour isoler l’effet du filtre de celui de la consigne.

## Ponctuation et confidentialité

Un conseil peut contenir un deux-points explicatif. Si la phrase affichée est entre guillemets droits ou comporte un trait d’union insécable, vérifie que la ponctuation reste lisible. Le choix du fichier doit toujours te revenir. Les textes peuvent être erronés même après filtrage. Garde tes projets et médias privés.
