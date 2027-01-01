# Raccord 1.4.0 · Bêta publique 1 · Compilation 13 · 1er janvier 2027 · Windows et HTML autonome

## Démarrer la 1.4.0

- **HTML portable** sur Mac ou PC. Ouvre `Raccord-1.4.0-Portable.html` après décompression dans un navigateur récent qui accepte la sélection d’un dossier. Aucun serveur ni installation.
- **Windows x64 ou ARM64**. Décompresse la version de ton processeur et ouvre `Raccord.exe`. La page s’ouvre dans ton navigateur sur 127.0.0.1. Clique sur **Quitter Raccord** dans la Bibliothèque ou **Quitter** dans Projet unique pour arrêter le service.

### Afficher la carte des projets

Dès l’ouverture, clique sur **Carte** sous la console pour explorer les [cinq projets fictifs](../Exemples/Carte/LISEZ-MOI.md). Clique sur **Nord** pour voir ses liens directs avec **Aube** et **Rive**. Aube et Rive sont liés indirectement par Nord. Essaie le filtre par nom. Simule ensuite l’absence du dossier d’un son ou d’un dossier parent. La simulation ne modifie aucun fichier.

Pour ta propre carte, ouvre **Mes fichiers…**. Dans **Projets**, sélectionne **Dossier…** ou **Fichiers…**, puis choisis jusqu’à 100 projets REAPER (`.rpp`, `.rpp-bak`) ou Live (`.als`). **Carte seule** lit uniquement les projets. Raccord ne rapproche des chemins relatifs que si tu as choisi un dossier et qu’il dispose d’une base fiable. Ces indices restent séparés des chemins absolus. [Comprendre les liens](../Documentation/Guide.md#carte)

### Analyser les médias

Appuie sur **Lancer** pour commencer la [démo d’analyse de deux projets](../Exemples/Bibliotheque/README.md) et sur **Arrêt** pour interrompre l’analyse. Seule la démo espace les lectures. Les arcs bleus aléatoires ne signalent aucune erreur. Coche **Lumière fixe** pour désactiver l’animation.

**Sources**, **Doublons** et **Sauvegarde** donnent un résumé. Ouvre **Résultats** pour filtrer les détails et consulter les **Alertes de lecture**. **Bilan** affiche des totaux anonymes par défaut. Si tu actives les détails, le rapport peut révéler des noms et chemins privés. Clique sur **Enregistrer le bilan .txt** pour le télécharger.

Pour une analyse à vitesse normale, clique sur **Mes fichiers…** et sélectionne des projets ou un dossier d’originaux. Pour vérifier une sauvegarde, ajoute aussi la copie des originaux. Clique sur **Lancer l’analyse**. Si tu as inclus des projets, ouvre **Carte** pour voir leurs liens.

Pour les comparaisons, la page lit le contenu des fichiers retenus sur l’appareil, sans envoi ni IA. Choisis des dossiers locaux, stables et distincts. Un navigateur peut mémoriser les emplacements. [Portée de la vérification et limites](../Documentation/Guide.md#bibliotheque)

[Télécharger Raccord 1.4.0](https://github.com/Kinoscopy/raccord/releases/tag/v1.4.0-beta.1) · [Guide illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.4.0-beta.1/Raccord-1.4.0-Guide.pdf)

La mention « Bêta privée 13 » en bas de la console est le libellé d’origine de la compilation 13. Cette bêta publique conserve les exécutables testés à l’identique.

Si ton système bloque l’application, garde tes protections et choisis le HTML portable.

## Projet unique

Depuis la Bibliothèque, clique sur **Projet unique**. L’interface calcule le classement et la priorité en JavaScript et affiche la mise en garde de Raccord. L’IA est facultative. Sur Windows, **Expliquer les contrôles** demande au modèle local une vérification concrète. La mise en garde reste visible si le serveur est indisponible ou si la réponse est écartée. Le service Go recalcule le constat depuis les indices avant de le transmettre au moteur. L’édition HTML portable fonctionne sans service et interdit les connexions réseau. Le champ de filtre n’affecte jamais le calcul.

### Conseils affinés dans la 1.3.3 sous Windows

La nouvelle consigne demande au modèle de décrire un geste précis et le défaut à repérer. Le filtre distingue certaines précautions et descriptions d’une sélection existante des ordres de choisir un fichier. Ses règles ne couvrent pas toutes les formulations en français. Raccord calcule toujours la priorité. Tu décides quel lien retenir. [Fonctionnement du filtre](../Documentation/Modeles-locaux.md)

### Essayer REAPER

Dans **Démos**, choisis **REAPER**, puis **Ambiance.wav** et **Comparer**. Le dossier **Prise A** correspond à celui du projet. Les deux fichiers trouvés sont des propositions pour une seule utilisation. La démo Ableton Live 12 reste disponible.

Pour lire un autre fichier, sélectionne un `.rpp` ou `.rpp-bak` contenant un seul projet REAPER en texte UTF-8 de 8 Mio maximum. Choisis ensuite le dossier des médias. La première piste et le nombre de références `FILE` valides par média restent à l’écran, hors du bilan et des échanges avec le modèle. Aucun projet n’est modifié, aucune sauvegarde n’est restaurée. REAPER et ses extensions ne sont pas nécessaires.

## Vérifications Windows

Les [essais Windows x64 et ARM64](https://github.com/Kinoscopy/raccord/actions/runs/53062896833) ont vérifié le démarrage des deux exécutables, la page servie localement, les 34 contrôles de la démo, le tube animé, la sélection d’un dossier de cinq projets fictifs et l’arrêt par **Quitter Raccord**. Les exécutables ne sont pas signés.
