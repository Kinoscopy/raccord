# Contrôles de Raccord 1.3.0 · Compilation 4

Contrôles préalables à la publication du 31 décembre 2026 sur données fictives. [Essais Windows de la bêta publiée et import REAPER](https://github.com/Kinoscopy/raccord/actions/workflows/windows-13.yml).

## Règle de priorité

Les dix scénarios du test de pertinence de la 1.2 donnent les décisions attendues avec le code de la 1.3. Les nombres sont les longueurs des suites de dossiers concordants en partant du parent. Une croix indique une destination déjà retenue par une autre référence.

| P1 | P2 | P3 | Priorité |
| --- | --- | --- | --- |
| 3 | 0 | | P1 |
| 0 | 3 | | P2 |
| 2 | 1 | | P1 |
| 1 | 2 | | P2 |
| 3 × | 2 | 1 | P2 |
| 3 × | 1 | 2 | P3 |
| 2 | 2 | | Indéterminé |
| 0 | 0 | | Indéterminé |
| 3 × | 1 | 1 | Indéterminé |
| 2 × | 0 | | Indéterminé |

Les vérifications Swift, JavaScript et Go couvrent séparément les mêmes 37 440 combinaisons de deux à cinq pistes, avec zéro à trois dossiers communs et deux états de réservation par piste. Elles vérifient la règle, sans évaluer l’identité réelle des médias ou la justesse d’un modèle.

## Essais complémentaires

- Mac Apple Silicon. Les tests de Verifier.sh couvrent lecture, rapprochement, session, priorité et échanges avec des moteurs simulés. Ils vérifient aussi un canal XPC anonyme et cinq routes de transport fictives. Les deux architectures de l’application et du service universel ont été vérifiées après extraction de l’archive.
- Windows. Les neuf tests Go sont passés sur l’hôte Mac. Ils couvrent entre autres le chargement de la page, l’arrêt du service sur la boucle locale, l’exclusion de pistes, le refus d’indices incomplets, les explications filtrées et les interfaces de LM Studio et Ollama simulées.
- WebKit hors écran. Les deux pages ont réussi chacune 72 contrôles de lecture et de calcul, puis 28 contrôles de parcours pour la page autonome et 36 pour la page Windows avec moteur simulé. Le filtrage visuel conserve la priorité. Un choix manuel différent est possible. Une réponse arrivée après fermeture est ignorée.

## REAPER

Sur Mac Apple Silicon, 29 contrôles du lecteur REAPER ont réussi sur les données du kit et des cas en mémoire. Le test JavaScript vérifie quatre situations à partir de références lues dans un projet fictif, dont un doublon déjà pris et une égalité. Les contrôles portent sur Raccord sans démarrer la station audio. Pour les répéter, utiliser la suite Mac ou la commande `node TestsWeb/reaper13.js` avec Node.js 22 ou ultérieur.

## Limites

Les tests privés ne comprennent ni exécution sous Windows ou sur Mac Intel, ni utilisation d’un serveur IA réel, ni projet de production. Les applications Windows ne sont pas signées. L’application Mac porte une signature locale et n’est pas notariée. Aucun moteur n’est intégré aux applications. Ne pas désactiver les protections du système.
