# Raccord 1.3.1 · Bêta publique 1 · compilation 8

[Télécharger la bêta](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.1-beta.1) · [Kit d’essai](https://github.com/Kinoscopy/raccord/releases/download/v1.3.1-beta.1/Raccord-1.3.1-Exemples.zip)

Les exemples fictifs se trouvent dans [Exemples](Exemples/README.md).

Dans la démo, ouvre **Comparer** sur **Interview 02.wav**, puis sur **Port au matin.wav**. Une piste doit être proposée dans le premier cas. Dans le second, le résultat reste indéterminé. Tu gardes la décision finale.

Pour le test REAPER, ouvre **Demo-REAPER.rpp** dans Raccord, choisis **Medias**, puis examine **Ambiance.wav**. Raccord doit proposer **Prise A** sans sélectionner de fichier. [Autres vérifications](Exemples/README.md)

Sans activer l’IA, vérifie que la mise en garde apparaît avec la priorité. Sur **Interview 02.wav**, Raccord rappelle qu’il faut encore vérifier le contenu. Sur **Port au matin.wav**, il explique pourquoi le nom seul ne suffit pas.

Sur Mac ou Windows, si tu utilises déjà LM Studio ou Ollama en local, sélectionne un modèle chargé et clique sur **Expliquer les contrôles**. La suggestion doit décrire brièvement une vérification concrète. Si la réponse est écartée, vérifie que la priorité et la mise en garde restent visibles et que la sélection reste inchangée. [Test de ponctuation sous Windows](https://github.com/Kinoscopy/raccord/actions/workflows/ponctuation-131.yml)

Un conseil peut contenir un deux-points explicatif. Si la phrase affichée est entre guillemets droits ou comporte un trait d’union insécable, vérifie que la ponctuation reste lisible. Le choix du fichier doit toujours te revenir. Les textes peuvent être erronés même après filtrage. Garde tes projets et médias privés.

[Partager un retour sur GitHub](https://github.com/Kinoscopy/raccord/issues/new/choose). Les retours sont publics. Indique ton système et le résultat obtenu, sans noms de fichiers personnels ni journaux.
