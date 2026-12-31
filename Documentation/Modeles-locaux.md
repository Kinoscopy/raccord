# Priorité, avertissement et contrôle du média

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

Raccord demande une phrase de 30 mots au maximum commençant par « Comparer » ou « Écouter ». Elle doit décrire un geste dans le logiciel et ce qu’il permet de repérer. Voici un exemple fictif.

> Écouter le même passage de chaque prise dans le logiciel pour repérer une différence de voix ou de bruit de fond.

Le modèle n’accède à aucun extrait et n’effectue aucune écoute. Les 30 mots sont une consigne de rédaction. Le filtre limite séparément la longueur à 600 caractères.

Une phrase entière comme « Vérifiez la durée. » ou « Écoutez un extrait. » peut être affichée. L’exception ne s’applique qu’à une liste limitée de contrôles, pour la seule règle des impératifs. Les autres règles sont systématiquement vérifiées. Par exemple, la consigne « Vérifiez la durée et gardez celle du haut. » reste bloquée. Raccord ne sélectionne aucun fichier en fonction du texte produit.

## Ponctuation des conseils

La compilation 8 conserve la consigne, les avertissements et les règles de priorité de la compilation 7. Le filtre peut admettre un deux-points qui introduit une explication, comme dans ce conseil fictif.

> Comparer les durées : un écart peut signaler une coupe.

Pour vérifier une phrase de ce type, Raccord travaille sur une copie. Il y traite le trait d’union (U+2010) et le trait d’union insécable (U+2011) comme le signe `-`. Si une seule paire de guillemets droits (`"`, U+0022) entoure toute la phrase, il examine le texte à l’intérieur. Une réponse admise conserve ces signes à l’affichage.

La vérification porte sur l’ensemble de la réponse, y compris le texte qui suit le deux-points. Les règles sur les chemins, les liens et les choix imposés restent actives. Une instruction comme « Comparer les durées : gardez la première piste. » doit être écartée.

Les quatre exceptions expérimentales pour les formulations négatives restent exclues. Le filtre peut encore masquer un conseil utile ou laisser passer une erreur. La comparaison et l’écoute dans le logiciel de montage restent indispensables.
