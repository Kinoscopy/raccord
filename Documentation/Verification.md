# Contrôles de Raccord 1.2.0

**30 décembre 2026 · Compilation 3 · macOS 27.0.1 · Mac Apple Silicon · Swift 6.4 en mode Swift 5**

Les commandes `bash Verifier.sh` puis `bash Construire.sh` depuis la racine utilisent le compilateur et la bibliothèque zlib du système. Les résultats temporaires restent dans `.build`. Les programmes de test n’ouvrent ni sélecteur de fichiers, ni Finder, ni station audio.

| Suite | Contrôles réussis | Portée |
| --- | ---: | --- |
| AbletonTests | 32 | gzip, XML, références absolues et relatives, limites, refus des entrées invalides |
| ImportTests | 23 | listes TXT, REAPER et Final Cut Pro XML |
| LocalFilesTests | 24 | sélection locale, liens et fichiers exclus |
| MatchingTests | 44 | comparaison des noms, homonymes, filtres et bilan |
| WorkspaceTests | 16 | annulation, sélection et changement de session |
| LiveIntegrationTests | 16 | lecture de l’extrait fictif livré, inventaire de WAV silencieux, sélection et préservation de l’original |
| AdviceTests | 12 | Numérotation, noms et chemins exclus, disponibilité, seuils et absence de modification |
| PanelTests | 25 | Choix explicite, liste vide, annulation, réponses tardives, réinitialisation |
| ProviderTests | 57 | Modèles chargés, refus des indices de relais ou d’incompatibilité, validation des réponses des deux moteurs |
| BridgeTests | 18 | Validation des indices, sélecteur, vrai canal XPC anonyme dans le processus de test, données HTTP simulées |
| OllamaContractTests | 13 | Contrat JSON, modèles Qwen et Mistral fictifs, exclusions et compatibilité |
| **Total** | **280** | Contrôles et scénarios synthétiques |

La suite LoopbackTests vérifie en plus cinq routes autorisées et neuf scénarios de réponse, dont une redirection, des erreurs et une annulation. Les requêtes d’essai utilisent un protocole fictif en mémoire. Aucun port de serveur n’est sollicité par ces tests.

## Essais complémentaires du 30 décembre 2026

Les essais ci-dessous sont distincts des vérifications de `Verifier.sh`.

- **Fenêtre native** — 19 contrôles ont réussi sur les vues SwiftUI dans une fenêtre de test AppKit invisible. Le parcours couvre la démonstration, les filtres, la comparaison, le choix provisoire, la confirmation, le bilan, le retrait, les fenêtres d’aide et de réglage, le redimensionnement et l’effacement. Quatre essais ont aussi vérifié le retour à 1 110 × 790 après un changement de dimensions.
- **Ollama simulé dans la fenêtre** — sept contrôles complémentaires ont vérifié le changement de moteur, l’actualisation, la sélection programmée d’un identifiant fictif, le bouton de demande, l’affichage du résultat, l’absence de sélection automatique et l’effacement au changement de moteur. Les clics ont été envoyés à la seule fenêtre de test. L’identifiant du modèle a été choisi par le code de test. [Limites du protocole Ollama](Ollama.md).
- **LM Studio réel** — sur deux comparaisons fictives, un modèle Qwen déjà chargé sur le Mac a répondu par le serveur local. La première réponse contenait P1 et la seconde une mention « indéterminé ». Cette vérification automatique ne juge pas la qualité de l’explication.
- **À vérifier** — la liaison XPC testée utilise un écouteur anonyme. Le lancement du service embarqué depuis l’application signée, l’interaction avec le menu natif des modèles, le Finder, les sélecteurs de fichiers et Ollama en conditions réelles restent à tester.

![Bilan natif après avoir retenu une piste dans la démonstration](../docs/bilan-natif.png)

Le lecteur expérimental traite les références `SampleRef/FileRef` reconnues. Le schéma a été étudié à partir de [notes indépendantes sur le format ALS](https://github.com/vividfeverdreams/ableton-warp-grid/blob/main/references/als-format.md) et de la [description des clips](https://fileformats.org/audio/music-project/als/clips/). La structure des fichiers d’Ableton peut évoluer.

Les aperçus produits par Preview.swift utilisent une liste et un champ de recherche statiques à la place du défilement et du contrôle de saisie natifs. La signature locale et les droits déclarés ont été vérifiés. Il reste à vérifier le parcours avec les sélecteurs macOS, le Finder et des sets créés dans Live 12. Les résultats ne valent ni certification, ni validation d’une utilisation publique.

[Guide](Guide.md) · [Accueil](../README.md)
