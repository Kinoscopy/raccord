# Versions de Raccord

## 1.3.0 · Bêta 1 · 31 décembre 2026

- [Applications Mac, Windows, version HTML et exemples](https://github.com/Kinoscopy/raccord/releases/tag/v1.3.0-beta.1).
- Priorité calculée hors ligne. Les pistes déjà retenues sont exclues. Une égalité ou l’absence d’indices donne un résultat indéterminé.
- Facultative, l’explication de LM Studio ou d’Ollama porte sur un constat général sans numéros ni scores. Elle ne modifie aucun choix.
- Exemple REAPER, tests du lecteur RPP et vérification de 37 440 combinaisons par implémentation.
- [Essais Windows sur données fictives avec Mistral et Qwen](https://github.com/Kinoscopy/raccord/actions/workflows/windows-13.yml).

## 1.2.0 · Téléchargements de la bêta · 31 décembre 2026

- [Fichier HTML autonome et applications à décompresser](https://github.com/Kinoscopy/raccord/releases/tag/v1.2.0-beta.1).
- Mac universel pour Apple Silicon et Intel dès macOS 14. Signature locale sans notarisation Apple. Lancement sur Intel à tester.
- Windows x64 et ARM64, interface dans le navigateur du PC et service local temporaire. Exécutables non signés et démarrage sur Windows à tester.
- 41 contrôles de lecture sous WebKit, 18 vérifications de l’interface autonome et 23 de l’interface PC avec moteur simulé. Le service local a été testé séparément sur Mac.

## 1.2.0 · Compilation 3 · 30 décembre 2026

- Choix du serveur LM Studio ou Ollama et du modèle local déjà chargé.
- Avis directement dans la comparaison de 2 à 24 pistes. Affichage préalable des indices et annulation possible.
- Service XPC distinct, cinq routes sur la boucle locale, aucun nom de fichier ou chemin dans la comparaison envoyée.
- 100 contrôles supplémentaires, cinq routes et neuf scénarios de transport simulé. Deux appels à LM Studio ont ensuite abouti. Treize scénarios simulés couvrent le protocole Ollama, à confirmer sur moteur réel.

## 1.1.0 · Compilation 2 · 30 décembre 2026

- Lecture expérimentale des fichiers Ableton Live 12 (.als) dans le sélecteur de projets.
- Décompression gzip bornée, analyse XML locale et prise en compte du chemin relatif si le chemin principal est inexploitable.
- Nouvelle démonstration musicale et dossier d’essai avec des WAV silencieux.
- Fiche facultative pour comparer de 2 à 24 homonymes avec un modèle local par transfert manuel de texte.
- 60 contrôles supplémentaires pour le lecteur, le parcours de sélection et la fiche IA.
- Les projets restent inchangés. La compatibilité avec des sets enregistrés par Live 12 reste à confirmer.

## 1.0.0 · Compilation 1 · 30 décembre 2026

Première version locale pour TXT, REAPER et Final Cut Pro XML. Recherche par nom, comparaison de doublons et bilan sans chemins par défaut.

[Contrôles de la version 1.2](Documentation/Verification.md)
