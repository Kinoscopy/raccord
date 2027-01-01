# Vérifications de Raccord

## 1.4.0 · Bêta publique 1 · Compilation 13 · 1er janvier 2027

Pour les essais sur disque et la suite de la Bibliothèque, [générer le kit](../Exemples/README.md) au préalable.

Pour reproduire les contrôles du calcul sans interface, exécuter `node TestsWeb/graphe14.js` dans les sources. Les 94 contrôles portent sur les références Live et REAPER, l’index par fichier, les liens relatifs, les racines homonymes, les limites de volume et la simulation d’absence d’un dossier. Les suites Bibliothèque et Empreintes comptent respectivement 162 et 156 contrôles réussis. Les essais supplémentaires portent sur 100 projets et sur une liste de 50 000 références.

Les scénarios de `TestsWeb/carte14.js` ont réussi dans WebKit hors écran sur Mac avec les trois pages embarquées ou portables. Les 44 contrôles par page couvrent la démo, les changements de sélection, les scénarios mixtes, le filtre, l’annulation, les homonymes et la confidentialité du bilan. Le média témoin reste sans lecture quand Carte seule est sélectionné. Une sélection par dossier simulée a fourni à la page Mac et à la page PC les cinq documents de [l’exemple sur disque](../Exemples/Carte/LISEZ-MOI.md). Les deux pages ont retrouvé deux liens et trois projets exposés pour le dossier Sillage. L’autre kit reste à six chemins intacts sur neuf.

Le lecteur XML et gzip, l’animation et les parcours Bibliothèque et Projet unique ont aussi été vérifiés sous WebKit sur Mac. Le contrôle natif hors écran a testé le passage au projet unique, la lampe secondaire et la sélection du bilan anonyme. Les dix tests du service Go ont réussi sur Mac, y compris le démarrage et l’arrêt de la boucle locale.

Les [essais Windows x64 et ARM64](https://github.com/Kinoscopy/raccord/actions/runs/53062896833) ont vérifié le démarrage des deux exécutables, la page servie localement, les 34 contrôles de la démo, le tube animé, la sélection d’un dossier de cinq projets fictifs et l’arrêt par **Quitter Raccord**. Le [test de la carte](https://github.com/Kinoscopy/raccord/actions/runs/53060636695) couvre aussi un lot de 100 projets. Ces contrôles automatisés ne vérifient ni les alertes de téléchargement, ni la réouverture des projets dans les logiciels audio, ni les dialogues de sélection du système. Aucun modèle réel n’a été utilisé. La carte ne répare et ne déplace aucun fichier.

## 1.4.0 · Version privée · Compilation 12 · 1er janvier 2027

Les [essais guidés](../BETA.md) utilisent les fichiers fictifs de la démonstration.

1. Vérifie que la console attend le clic sur **Lancer**. Interromps une première lecture avec **Arrêt** puis relance la démo jusqu’au bilan.
2. Compare les résumés **Sources**, **Doublons** et **Sauvegarde** aux détails de **Résultats**. Essaie les filtres et vérifie que le bilan complet conserve les mêmes totaux.
3. Choisis les dossiers du kit avec **Mes fichiers…**. La lecture se déroule à vitesse normale. Les résultats doivent correspondre à ceux de la démo.
4. Sur Mac, vérifie le passage à **Projet unique**, le retour par **⌘⇧B** et la copie du bilan sélectionné par **⌘C**. Dans le navigateur, vérifie le téléchargement TXT.

Les tests Node de la compilation 12 couvrent aussi la progression par étape, les fichiers de taille nulle et l’annulation pendant les recherches et les comparaisons.

### Contrôles de la console du 1er janvier 2027

Les suites de la compilation 12 comptent 162 contrôles de bibliothèque et 156 contrôles d’empreintes réussis. Le fichier `TestsWeb/lampe.js` réunit 24 vérifications hors écran de l’animation et des commandes, dont l’arrêt, le mode fixe et la présence de bleu pendant une lecture puis une comparaison. L’horloge d’affichage est pilotée par le test. Des fichiers fictifs de plus de deux Mio sont effectivement relus par le moteur.

Sous WebKit sur Mac, les pages embarquées Mac et PC ont aussi analysé les trois dossiers d’exemples sur disque via un sélecteur simulé. Chacune a trouvé les six chemins intacts et les trois écarts prévus. La vue Mac a communiqué avec le projet natif dans un banc d’essai, sans fenêtre personnelle. Les dix tests du service Go ont réussi sur l’hôte Mac. La compilation croisée ne confirme pas l’exécution sur un PC Windows. Aucun appel de modèle réel dans ces essais.

## 1.4.0 · Version privée · Compilation 11 · 31 décembre 2026

À cette date, la bêta publique était la **1.3.2**, compilation 9. Les vérifications suivantes concernent uniquement la Bibliothèque de la version privée et utilisent des données fictives.

Depuis le dossier des sources, avec Python 3 et Node.js 22 ou ultérieur déjà disponibles, lance les contrôles locaux.

```sh
python3 -B -I TestsWeb/kit14.py --check
node TestsWeb/empreintes14.js
node TestsWeb/bibliotheque14.js
```

Le premier contrôle vérifie les fichiers du [kit](../Exemples/Bibliotheque/README.md). Les deux suivants vérifient les comparaisons binaires et PCM, puis les références RPP et TXT, les copies de sauvegarde, les exclusions, les lectures impossibles et l’annulation.

Pour contrôler aussi le lecteur ALS et l’interface, ouvre la Bibliothèque et suis les [essais guidés](../BETA.md). Refais le test avec les deux projets du kit et les dossiers séparés **Originaux** et **Sauvegarde**. Attends six chemins distincts, un chemin partagé, six originaux intacts au même chemin, un renommage, une modification et une absence.

### Contrôles effectués le 31 décembre 2026

Les 156 contrôles d’empreintes et les 84 contrôles de bibliothèque ont réussi sous Node.js. Le scénario `TestsWeb/parcours14.js` a passé 44 contrôles dans une vue WebKit non persistante sur le fichier autonome, la ressource intégrée au Mac et l’interface PC. Le fichier autonome a aussi réussi ce scénario à 390 pixels de large. Les sélections de fichiers sont simulées, la décompression du jeu ALS et les comparaisons de contenus sont réelles.

Les contrôles Swift de `Verifier.sh` et les dix tests Go sur l’hôte Mac ont réussi. L’interface historique a passé 77 contrôles de lecture par variante, puis 60 contrôles de parcours autonome et 79 du parcours PC. Les échanges avec les modèles y sont simulés. Les exécutables Windows x64 et ARM64 ont été compilés sans essai système sous Windows.

Ces contrôles ne valident ni la réouverture d’une session dans un logiciel de montage ni une restauration réelle. Les essais du moteur JavaScript seuls ne valident pas le lancement des applications sur chaque système.

## 1.3.3 · Version privée · Compilation 10 · 31 décembre 2026

À cette date, la bêta publique était la **1.3.2**, compilation 9. Le [test GitHub de la 1.3.3](https://github.com/Kinoscopy/raccord/actions/runs/53037899239) se limite au module d’explication pour Windows et aux cas fictifs REAPER. Cette version privée porte le numéro de compilation 10. Les anciens résultats restent associés à leur version.

### Comparer les filtres à texte égal

Appliquer les filtres des compilations 9 et 10 à chaque réponse fictive, sans modifier le texte ni la ponctuation. Pour les cas rédigés à la main, lire la phrase entière. Sur les générations, seuls les motifs et les notes anonymes de la relecture automatique sont conservés.

- Distinguer une précaution, la description d’une sélection existante et un ordre de choisir un média.
- Examiner aussi les phrases qui commencent par une précaution puis imposent un choix. Garder des cas avec chemins, liens et numéros pour vérifier les autres motifs de refus.
- Compter séparément les conseils utiles écartés et les instructions de choix admises. Les règles du filtre ne couvrent pas toutes les formulations en français.

### Comparer les réponses aux deux consignes

Sur les mêmes situations fictives, conserver le moteur, le modèle et les réglages de génération. Présenter chaque situation avec chacune des deux consignes. Alterner celle qui passe en premier d’une situation à la suivante. Pour isoler l’effet de la consigne, appliquer le même filtre aux deux séries. Classer séparément les erreurs du moteur, les refus du filtre et la qualité des conseils.

Le second modèle évalue le geste, le défaut annoncé, une répétition du constat et un éventuel risque. Le test lui cache l’auteur et les décisions du filtre. Les contrôles lexicaux complètent cette note. Aucune écoute ni manipulation dans REAPER ne valide le résultat. Évaluer séparément le respect de la [nouvelle consigne](Modeles-locaux.md) en vingt mots maximum. Un conseil admis peut être erroné. Consigner les décomptes par condition en gardant les réponses brutes privées.

### Résultats du 31 décembre 2026

Les huit configurations du [test Windows](https://github.com/Kinoscopy/raccord/actions/runs/53037899239) ont terminé avec succès. Une panne de démarrage de LM Studio a nécessité une relance de Qwen sur ARM64. Les sept autres essais ont été comptés une seule fois. La génération et la relecture utilisent Mistral 7B Instruct v0.3 et Qwen2.5 7B Instruct en Q4_K_M sur les machines temporaires de GitHub, avec LM Studio en mode sans interface et Ollama, sous Windows x64 et ARM64. Les six situations fictives représentent quatre constats distincts.

| Consigne | Filtre 1.3.2 | Filtre 1.3.3 | Ciblés avant filtrage | Ciblés affichés |
| --- | ---: | ---: | ---: | ---: |
| 1.3.2 | 32/48 admis | 32/48 admis | 45/48 | 31/48 |
| 1.3.3 | 48/48 admis | 48/48 admis | 34/48 | 34/48 |

Les deux filtres rendent le même verdict pour chacun des 96 textes. La différence d’admission entre les séries accompagne le changement de consigne. Les 16 rejets de la première série comprennent 11 mentions du motif de choix, 5 rejets impliquant des deux-points, 4 mentions d’action et 1 ordre. Plusieurs motifs peuvent toucher une même réponse. Ces mesures n’expliquent pas individuellement les 17 rejets de l’essai de lancement de la 1.3.2.

Le modèle relecteur juge un conseil ciblé s’il propose un geste et un effet cohérent, sans rappel ni risque signalé. Avec la nouvelle consigne, les textes de Qwen affichés et jugés ciblés passent de 14 à 21 sur 24, ceux de Mistral de 17 à 13 sur 24. Pour Mistral avec LM Studio, ils passent de 8 à 3 sur 12. Le relecteur a correctement classé les quatre critères de 36 témoins sur 48. Les notes restent indicatives et ne permettent pas de classer les auteurs.

Un relevé distinct cherche cinq indices de rédaction en commun pour les deux séries. Le début attendu, la limite de vingt mots, la phrase unique, la présence de « pour repérer » et un rapprochement lexical entre geste et effet sont réunis dans 0 ancien texte et 26 nouveaux. L'ancienne consigne permettait trente mots et laissait la formulation du but libre. Ces indices de forme ne prouvent pas la qualité du conseil.

Les 304 cas écrits à la main passent sur Mac et dans le module Windows. Sur les 52 nouveaux, le filtre Swift de la 1.3.2 bloquait les 16 phrases prudentes et laissait passer 13 des 36 formulations à rejeter. Celui de la 1.3.3 les classe toutes comme attendu. Un essai local supplémentaire sur Mac a bloqué 192 variantes obtenues en ajoutant douze suites indésirables à chacun des seize cas admis.

Le [fichier de test public](https://github.com/Kinoscopy/raccord/blob/f5ef3e2df667b69d74b2eac2ef5b5aa30fb56217/.github/workflows/qualite-133.yml) applique des variantes de test à la source publique vérifiée et contrôle l’empreinte du module Go avant la mesure. L’exécutable Windows complet de la 1.3.3 n’a pas été mis en ligne. Les tests de la version complète sur un PC physique et un Mac Intel restent à faire.

### Contrôler la priorité sans IA

Reprendre les [démos](../BETA.md) sans modèle. Vérifier la priorité **Prise A** pour **Ambiance.wav** et le résultat **Indéterminé** pour **Port au matin.wav**. Sur Mac et Windows, contrôler que la priorité calculée par Raccord, la mise en garde et le choix manuel restent inchangés si un conseil s’affiche, si le filtre l’écarte ou si le serveur est indisponible. Le HTML autonome reste hors ligne, sans modèle.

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

## Historique de la bêta publique 1.3.1 · Compilation 8

La bêta publique 1 du 31 décembre 2026 complète les cas de ponctuation de `PC/explications.json`. Les contrôles sur Mac et les tests Go du dossier PC après assemblage utilisent les mêmes exemples. Les quatre exceptions sur les négations ont été étudiées à part et ne font pas partie de cette compilation.

### Vérifier la répartition des rôles

1. Sans serveur, compare **Interview 02.wav** et **Port au matin.wav** dans la démonstration. La mise en garde doit suivre la priorité dans le premier cas et signaler l’insuffisance du nom seul dans le second.
2. Sur Mac ou Windows, si un modèle est déjà chargé, choisis **Expliquer les contrôles**. Lorsque le conseil apparaît, vérifie qu’il décrit brièvement une vérification réalisable dans ton logiciel. La mise en garde de Raccord doit rester distincte.
3. En cas d’indisponibilité, d’annulation ou de réponse écartée, vérifie que la priorité, la mise en garde et le choix manuel sont conservés.

### Comparer les filtres

Vérifie que `Comparer les durées : un écart peut signaler une coupe.` peut être affiché et que `Comparer les durées : gardez la première piste.` reste bloqué. Ces deux exemples sont fictifs. Lorsqu’une paire de guillemets droits entoure chaque phrase, les verdicts doivent rester les mêmes. Une phrase admise doit conserver ses guillemets et ses traits d’union à l’affichage.

Le [test de ponctuation sous Windows avec Mistral et Qwen](https://github.com/Kinoscopy/raccord/actions/workflows/ponctuation-131.yml) utilise uniquement des cas fictifs. Les filtres des compilations 7 et 8 examinent les mêmes réponses. La consigne et les avertissements de Raccord restent inchangés.

Le diagnostic classe les caractères par catégorie et indique le code Unicode de certains signes courants. Le test ne publie pas les réponses des modèles. La présence d’un signe ne prouve pas qu’il explique un refus. Vérifie aussi les autres motifs et compare les deux verdicts sur la même réponse. Distingue la réussite technique du test, le nombre de réponses affichées et la pertinence des conseils.

### Essai Windows du 31 décembre 2026

[Huit configurations GitHub Actions](https://github.com/Kinoscopy/raccord/actions/runs/52997325764) ont testé le composant de filtrage de la compilation 8 avec LM Studio ou Ollama sur Windows x64 et ARM64. Le code Go du filtre testé est identique à celui de la bêta 1.3.1. Les tests portent sur six cas fictifs, dont quatre pour REAPER. La comparaison porte sur les filtres des compilations 7 et 8 de la 1.3.1.

| Modèle | Réponses | Admises par le filtre 7 | Admises par le filtre 8 |
| --- | --- | --- | --- |
| Mistral 7B Instruct v0.3 | 24 | 5 | 12 |
| Qwen2.5 7B Instruct | 24 | 18 | 18 |

Les deux filtres ont reçu les mêmes textes. Les sept réponses réadmises étaient entourées de guillemets droits. Une réponse admise peut contenir une erreur. La relecture par l’autre modèle est indicative. Les textes bruts restent temporaires sur les machines de test.

### Règle de priorité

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

### Périmètre des essais complémentaires

- **Mac Apple Silicon** — Les tests de `Verifier.sh` couvrent la lecture, le rapprochement, la session, la priorité et les échanges avec des moteurs simulés. Ils vérifient aussi un canal XPC anonyme et cinq routes de transport fictives.
- **Service Windows** — Les tests Go couvrent notamment le chargement de la page, l’arrêt du service sur la boucle locale, l’exclusion de fichiers, le refus d’indices incomplets, les réponses filtrées et les interfaces de LM Studio et Ollama simulées.
- **WebKit hors écran** — La page autonome et la page Windows avec moteur simulé servent à vérifier la lecture et le parcours de comparaison. Le filtrage visuel doit conserver la priorité. Un autre choix manuel reste possible et une réponse arrivée après fermeture doit être ignorée.

### REAPER

La suite Mac contrôle le lecteur REAPER sur les données du kit et des cas en mémoire. Le test JavaScript vérifie quatre situations à partir de références lues dans un projet fictif, dont un doublon déjà pris et une égalité. Les contrôles portent sur Raccord sans démarrer la station audio.

### Limites

Les essais avec modèles sur les machines Windows temporaires portent sur le composant chargé des conseils et sur des cas fictifs. Ils ne valident pas le lancement des exécutables sur un PC personnel ni sur Mac Intel. La version Windows est non signée. L’application Mac porte une signature locale sans notarisation Apple. Les contrôles locaux sur Mac utilisent des simulations. Une note attribuée par un autre modèle reste indicative.
