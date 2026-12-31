# Essayer Raccord 1.3.2 · Bêta publique 1 · Compilation 9

[Télécharger Raccord 1.3.2](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.2-beta.1) · [Manuel illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Manuel.pdf)

Tu peux essayer les deux démos sans ouvrir de projet personnel. Les étapes ci-dessous indiquent les résultats attendus.

## Démo REAPER

1. Clique sur **Essayer REAPER** sur Mac ou sur **REAPER** dans Windows et HTML. Attends-toi à un nom unique, un doublon et une référence absente.
2. Sélectionne **Ambiance.wav**. Vérifie que le projet indique une utilisation sur la piste **Ambiance**, même si la recherche propose deux fichiers.
3. Saisis **Piste 2** dans la recherche puis ouvre **Comparer**. Raccord doit proposer **Prise A** et montrer sa mise en garde sans sélectionner de fichier. Vérifie que tu peux choisir **Prise B** et annuler ce choix.
4. Consulte le bilan. La première piste et le nombre d’utilisations doivent rester absents, même avec les chemins activés.
5. Pour vérifier le lecteur, ouvre **Demo-REAPER.rpp** puis le dossier **Medias** du [kit](Exemples/README.md). Compare le résultat avec la démo.

## Démo Ableton Live 12

Dans la démo, ouvre **Comparer** sur **Interview 02.wav**, puis sur **Port au matin.wav**. Un fichier doit être proposé dans le premier cas. Dans le second, le résultat reste indéterminé. Tu gardes la décision finale.

Sans activer l’IA, vérifie que la mise en garde apparaît avec la priorité. Sur **Interview 02.wav**, Raccord rappelle qu’il faut encore vérifier le contenu. Sur **Port au matin.wav**, il explique pourquoi le nom seul ne suffit pas.

## Explications facultatives

Sur Mac ou Windows, si tu utilises déjà LM Studio ou Ollama en local, sélectionne un modèle chargé et clique sur **Expliquer les contrôles**. La suggestion doit décrire brièvement une vérification concrète. Si la réponse est écartée, vérifie que la priorité et la mise en garde restent visibles et que la sélection reste inchangée. [Test de ponctuation de la 1.3.1 sous Windows](https://github.com/Kinoscopy/raccord/actions/workflows/ponctuation-131.yml)

Un conseil peut contenir un deux-points explicatif. Si la phrase affichée est entre guillemets droits ou comporte un trait d’union insécable, vérifie que la ponctuation reste lisible. Le choix du fichier doit toujours te revenir. Les textes peuvent être erronés même après filtrage. Garde tes projets et médias privés.
