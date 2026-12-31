# Raccord 1.3.2 · Bêta publique 1 · Compilation 9 · Windows et HTML autonome

[Télécharger Raccord 1.3.2](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.2-beta.1) · [Manuel illustré pour débuter (PDF)](https://github.com/Kinoscopy/raccord/releases/download/v1.3.2-beta.1/Raccord-1.3.2-Manuel.pdf)

Décompresse ton archive ZIP. Ouvre **Raccord.exe** pour Windows ou **Raccord-1.3.2-Portable.html** pour la version autonome. Si le système bloque l’application, maintiens les protections et utilise la version HTML.

L’interface calcule le classement et la priorité en JavaScript et affiche la mise en garde de Raccord. Sur Windows, **Expliquer les contrôles** demande au modèle local une vérification concrète. La mise en garde reste visible si le serveur est indisponible ou si la réponse est écartée. Le service Go recalcule le constat depuis les indices avant de le transmettre au moteur. L’édition HTML portable fonctionne sans service et interdit les connexions réseau. Le champ de filtre n’affecte jamais le calcul.

## Essayer REAPER

Dans **Démos**, choisis **REAPER**, puis **Ambiance.wav** et **Comparer**. Le dossier **Prise A** correspond à celui du projet. Les deux fichiers trouvés sont des propositions pour une seule utilisation. La démo Ableton Live 12 reste disponible.

Pour lire un autre fichier, sélectionne un `.rpp` ou `.rpp-bak` contenant un seul projet REAPER en texte UTF-8 de 8 Mio maximum. Choisis ensuite le dossier des médias. La première piste et le nombre de références `FILE` valides par média restent à l’écran, hors du bilan et des échanges avec le modèle. Aucun projet n’est modifié, aucune sauvegarde n’est restaurée. REAPER et ses extensions ne sont pas nécessaires.

## Windows x64 et ARM64

L’exécutable ouvre le navigateur par défaut sur une page locale. Utiliser **Quitter** pour arrêter le service. Les fichiers ne sont pas signés. Les deux exécutables ont été compilés sur macOS. Leur lancement sous Windows reste à vérifier. Les limites et le contenu du message destiné au modèle sont détaillés dans le guide joint aux sources.
