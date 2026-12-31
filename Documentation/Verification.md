# Vérifications de Raccord

## 1.3.2 · Bêta publique 1 · Compilation 9 · Essais du 31 décembre 2026

Tous les essais de cette compilation portent sur des données fictives. Les deux lecteurs ont accepté un projet texte de 8 Mio contenant 5 000 références et rejeté les essais à 8 Mio plus un octet, à 5 001 références distinctes et en UTF-8 invalide.

| Composant | Résultat observé |
| --- | --- |
| Mac | 45 contrôles REAPER et 27 contrôles du parcours. 32 contrôles ALS et 16 du parcours Live réussis. |
| Lecteur JavaScript | 25 contrôles REAPER, puis les quatre scénarios de priorité du test antérieur. |
| WebKit hors écran | 77 contrôles du moteur dans chaque interface. 60 vérifications du parcours HTML et 79 de la page intégrée à Windows. |
| Service Windows | 10 tests Go sur macOS avec moteurs simulés. Le démarrage et l’arrêt du service ont été vérifiés sur la boucle locale. |
| Priorités | 37 440 combinaisons par implémentation en Swift, JavaScript et Go. |

La recherche par première piste, l’absence du contexte dans le bilan et dans les indices transmis au modèle, l’annulation et les changements de démo ont été contrôlés. Les exécutables Windows x64 et ARM64 ont été compilés depuis macOS. Ces vérifications locales ne couvrent ni l’exécution des programmes sous Windows, ni l’ouverture dans REAPER, ni les réponses de modèles réels avec cette compilation.

### Parcours à reproduire

Ces points indiquent les résultats attendus. Les essais antérieurs de la 1.3.1 ne valident pas la compilation 9.

- Comparer la [démo REAPER](../BETA.md) au kit sur Mac, Windows et HTML. Vérifier la priorité **Prise A** et le résultat indéterminé sur **Port au matin.wav** dans la démo Ableton.
- Vérifier qu’un projet fictif UTF-8 de 8 Mio maximum donne les mêmes références sous les extensions `.rpp` et `.rpp-bak`. Examiner séparément le refus des sauvegardes multiprojets, du texte invalide et des fichiers trop volumineux.
- Citer le même chemin dans deux sources de média sur deux pistes distinctes. Attendre une référence, deux utilisations et la première piste à l’écran. Vérifier l’absence de ces indications dans le bilan et dans la demande au modèle.

# Historique de la bêta publique 1.3.1 · Compilation 8

La bêta publique 1 du 31 décembre 2026 complète les cas de ponctuation de `PC/explications.json`. Les contrôles sur Mac et les tests Go du dossier PC après assemblage utilisent les mêmes exemples. Les quatre exceptions sur les négations ont été étudiées à part et ne font pas partie de cette compilation.

## Vérifier la répartition des rôles

1. Sans serveur, compare **Interview 02.wav** et **Port au matin.wav** dans la démonstration. La mise en garde doit suivre la priorité dans le premier cas et signaler l’insuffisance du nom seul dans le second.
2. Sur Mac ou Windows, si un modèle est déjà chargé, choisis **Expliquer les contrôles**. Lorsque le conseil apparaît, vérifie qu’il décrit brièvement une vérification réalisable dans ton logiciel. La mise en garde de Raccord doit rester distincte.
3. En cas d’indisponibilité, d’annulation ou de réponse écartée, vérifie que la priorité, la mise en garde et le choix manuel sont conservés.

## Comparer les filtres

Vérifie que « Comparer les durées : un écart peut signaler une coupe. » peut être affiché et que « Comparer les durées : gardez la première piste. » reste bloqué. Ces deux exemples sont fictifs. Lorsqu’une paire de guillemets droits entoure chaque phrase, les verdicts doivent rester les mêmes. Une phrase admise doit conserver ses guillemets et ses traits d’union à l’affichage.

Le [test de ponctuation sous Windows avec Mistral et Qwen](https://github.com/Kinoscopy/raccord/actions/workflows/ponctuation-131.yml) utilise uniquement des cas fictifs. Les filtres des compilations 7 et 8 examinent les mêmes réponses. La consigne et les avertissements de Raccord restent inchangés.

Le diagnostic classe les caractères par catégorie et indique le code Unicode de certains signes courants. Le test ne publie pas les réponses des modèles. La présence d’un signe ne prouve pas qu’il explique un refus. Vérifie aussi les autres motifs et compare les deux verdicts sur la même réponse. Distingue la réussite technique du test, le nombre de réponses affichées et la pertinence des conseils.

## Essai Windows du 31 décembre 2026

[Huit configurations GitHub Actions](https://github.com/Kinoscopy/raccord/actions/runs/52997325764) ont testé le composant de filtrage de la compilation 8 avec LM Studio ou Ollama sur Windows x64 et ARM64. Le code Go du filtre testé est identique à celui de cette bêta. Les tests portent sur six cas fictifs, dont quatre pour REAPER. La comparaison porte sur les filtres des compilations 7 et 8 de la 1.3.1.

| Modèle | Réponses | Admises par le filtre 7 | Admises par le filtre 8 |
| --- | --- | --- | --- |
| Mistral 7B Instruct v0.3 | 24 | 5 | 12 |
| Qwen2.5 7B Instruct | 24 | 18 | 18 |

Les deux filtres ont reçu les mêmes textes. Les sept réponses réadmises étaient entourées de guillemets droits. Une réponse admise peut contenir une erreur. La relecture par l’autre modèle est indicative. Les textes bruts restent temporaires sur les machines de test.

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

Les vérifications Swift, JavaScript et Go couvrent séparément les mêmes 37 440 combinaisons de deux à cinq fichiers, avec zéro à trois dossiers communs et deux états de réservation par fichier. Elles vérifient la règle, sans évaluer l’identité réelle des médias ou la justesse d’un modèle.

## Périmètre des essais complémentaires

- **Mac Apple Silicon** — Les tests de `Verifier.sh` couvrent la lecture, le rapprochement, la session, la priorité et les échanges avec des moteurs simulés. Ils vérifient aussi un canal XPC anonyme et cinq routes de transport fictives.
- **Service Windows** — Les tests Go couvrent notamment le chargement de la page, l’arrêt du service sur la boucle locale, l’exclusion de fichiers, le refus d’indices incomplets, les réponses filtrées et les interfaces de LM Studio et Ollama simulées.
- **WebKit hors écran** — La page autonome et la page Windows avec moteur simulé servent à vérifier la lecture et le parcours de comparaison. Le filtrage visuel doit conserver la priorité. Un autre choix manuel reste possible et une réponse arrivée après fermeture doit être ignorée.

## REAPER

La suite Mac contrôle le lecteur REAPER sur les données du kit et des cas en mémoire. Le test JavaScript vérifie quatre situations à partir de références lues dans un projet fictif, dont un doublon déjà pris et une égalité. Les contrôles portent sur Raccord sans démarrer la station audio.

## Limites

Les essais avec modèles sur les machines Windows temporaires portent sur le composant chargé des conseils et sur des cas fictifs. Ils ne valident pas le lancement des exécutables sur un PC personnel ni sur Mac Intel. La version Windows est non signée. L’application Mac porte une signature locale sans notarisation Apple. Les contrôles locaux sur Mac utilisent des simulations. Une note attribuée par un autre modèle reste indicative.
