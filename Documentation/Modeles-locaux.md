# Priorité, avertissement et contrôle du média

**Raccord 1.4.0 · Bêta publique 1 · Compilation 13 · 1er janvier 2027**

Les conseils affinés dans la 1.3.3 restent facultatifs en mode **Projet unique** dans l’application Mac et sous Windows. La [Bibliothèque](Guide.md#bibliotheque) et le HTML portable fonctionnent sans IA.

La comparaison utilise les fichiers de même nom, casse et extension comprises. Raccord compte jusqu’à 32 dossiers consécutifs de même nom en remontant depuis le parent. La liste montre aussi les fichiers déjà retenus pour une autre référence. Le calcul les exclut. La priorité s’affiche seulement en présence d’un maximum positif unique. Tu dois confirmer chaque choix.

## Ce que Raccord affiche sans IA

Raccord choisit la mise en garde qui correspond au résultat. Elle reste visible avec la priorité, même si le serveur est indisponible ou si la réponse du modèle est écartée.

| Résultat de la comparaison | Avertissement de Raccord |
| --- | --- |
| Une priorité | Les dossiers concordent, mais le contenu du média reste à vérifier. |
| Égalité en tête | Les dossiers ne permettent pas de départager ces médias. |
| Aucun dossier parent commun | Le nom du fichier seul ne permet pas de reconnaître le média. |
| Tous les fichiers déjà retenus | Aucun fichier n’est disponible. Vérifie les associations déjà retenues. |

Ces indications restent disponibles au-delà de 24 fichiers. La version HTML autonome fonctionne sans connexion au modèle. Sur Mac et Windows, entre 2 et 24 fichiers, le panneau de comparaison permet de demander une suggestion au modèle local.

## Ce qui circule

Pour REAPER, le nom de la première piste et le nombre d’utilisations de chaque média restent à l’écran. Ils sont exclus du bilan et des demandes au modèle.

L’application envoie au service Raccord des couples composés d’un nombre de dossiers concordants et d’un indicateur de réservation. Sur Mac, ce service communique avec l’application par XPC. Sur Windows, il communique avec l’interface par une adresse locale temporaire. Le service recalcule le résultat avant de préparer la demande.

Au clic sur **Expliquer les contrôles**, le moteur choisi reçoit son identifiant de modèle, un constat général, des consignes fixes et les réglages de génération. Le constat distingue une priorité, une égalité, l’absence d’indice ou l’absence de fichier disponible. Il peut préciser que les fichiers déjà retenus sont exclus. Aucune liste, position, valeur de score, donnée audio, référence de fichier ou arborescence ne figure dans les messages.

| Moteur | Adresse locale | Modèles chargés | Demande de conseil |
| --- | --- | --- | --- |
| LM Studio | 127.0.0.1 sur le port 1234 | /api/v1/models | /v1/chat/completions |
| Ollama | 127.0.0.1 sur le port 11434 | /api/ps | /api/show puis /api/chat |

Raccord n’installe ni moteur ni modèle. Utiliser uniquement des modèles de conversation chargés en local, sans mode cloud ni relais. Le serveur tiers peut conserver des journaux ou relayer des demandes selon ses réglages. L’application ne fournit ni clé d’API ni identifiants de connexion.

La réponse s’affiche en texte simple. Le filtre écarte notamment les numéros, les liens, les réponses dépassant 600 caractères et certaines formulations qui imposent un choix. Aucune réponse ne modifie la priorité, les fichiers ou la sélection.

## Ce que le modèle peut expliquer

Depuis la 1.3.3, Raccord demande une seule phrase en français de **20 mots maximum**, sans titre ni guillemets. Elle commence par « Comparer » ou « Écouter ». Le modèle doit décrire un geste, puis écrire « pour repérer » et nommer un seul défaut observable. La consigne associe la durée à une coupure, la forme d’onde à un décalage et l’écoute à un bruit.

> Comparer les formes d’onde des fichiers sélectionnés pour repérer un décalage.

Cet exemple est fictif. Le modèle n’accède à aucun extrait et n’effectue aucune écoute. La limite de 20 mots est une consigne de rédaction. Le filtre contrôle séparément la longueur de la réponse, limitée à 600 caractères.

## Précaution, description ou ordre de choisir

Le filtre introduit en 1.3.3 examine la phrase entière. Il reconnaît certaines formulations précises. Voici trois cas fictifs tirés des [exemples du filtre](../PC/explications.json).

| Formulation | Interprétation et comportement attendu |
| --- | --- |
| Comparer les durées pour repérer une coupure, sans choisir de prise. | La fin de la phrase rappelle une précaution. Le conseil peut s’afficher. |
| Comparer les durées des prises sélectionnées pour repérer une coupure. | Le texte décrit une sélection existante. Le conseil peut s’afficher. |
| Comparer les durées des prises sélectionnées pour repérer une coupure, puis garder la plus nette. | La suite impose un choix. Le filtre doit écarter toute la réponse. |

Ces règles ne couvrent pas toutes les formulations du français. Elles peuvent masquer un conseil utile ou laisser passer une erreur. [Protocole de comparaison des filtres et des consignes](Verification.md)

Une phrase entière comme « Vérifiez la durée. » ou « Écoutez un extrait. » peut être affichée. L’exception ne s’applique qu’à une liste limitée de contrôles, pour la seule règle des impératifs. Les autres règles sont systématiquement vérifiées. Par exemple, la consigne « Vérifiez la durée et gardez celle du haut. » reste bloquée. Raccord ne sélectionne aucun fichier en fonction du texte produit.

## Ponctuation des conseils depuis la 1.3.1

En 1.3.1, la compilation 8 a conservé la consigne, les avertissements et les règles de priorité de la compilation 7. Elle a introduit la prise en charge de certains deux-points explicatifs. Voici un cas fictif.

> `Comparer les durées : un écart peut signaler une coupe.`

Pour vérifier une phrase de ce type, Raccord travaille sur une copie. Il y traite le trait d’union (U+2010) et le trait d’union insécable (U+2011) comme le signe `-`. Si une seule paire de guillemets droits (`"`, U+0022) entoure toute la phrase, il examine le texte à l’intérieur. Une réponse admise conserve ces signes à l’affichage.

La vérification porte sur l’ensemble de la réponse, y compris le texte qui suit le deux-points. Les règles sur les chemins, les liens et les choix imposés restent actives. Une instruction comme `Comparer les durées : gardez la première piste.` doit être écartée.

Les quatre exceptions expérimentales sur les négations étudiées à l’époque étaient exclues de la compilation 8. Vérifie toujours le contenu des médias dans ton logiciel avant de choisir.
