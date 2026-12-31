# Priorité locale et explications

La comparaison utilise les fichiers de même nom, casse et extension comprises. Raccord compte jusqu’à 32 dossiers consécutifs de même nom en remontant depuis le parent. L’ordre visuel conserve toutes les pistes. Une piste déjà retenue par une autre référence est exclue du calcul. La priorité s’affiche seulement en présence d’un maximum positif unique. Aucune piste n’est retenue sans confirmation.

La priorité reste disponible sans moteur et au-delà de 24 pistes. Sur Mac et Windows, entre 2 et 24 pistes, la demande facultative d’explication s’effectue depuis le panneau de comparaison. Le résultat complet reste visible si le serveur est indisponible ou si l’explication est écartée. La version HTML autonome ne contient pas de client réseau.

## Ce qui circule

L’application envoie au service Raccord des couples composés d’un nombre de dossiers concordants et d’un indicateur de réservation. Sur Mac, ce service communique avec l’application par XPC. Sur Windows, il communique avec l’interface par une adresse locale temporaire. Le service recalcule le résultat avant de produire un bref constat.

Au clic sur **Expliquer ce résultat**, le moteur choisi reçoit son identifiant de modèle, des consignes fixes, le constat et les réglages de génération. Le constat distingue une priorité, une égalité, l’absence d’indice ou l’absence de piste disponible. Il peut préciser que des pistes réservées sont exclues. Aucune liste, position, valeur de score, donnée audio, référence de fichier ou arborescence ne figure dans les messages.

| Moteur | Adresse locale | Modèles chargés | Explication |
| --- | --- | --- | --- |
| LM Studio | 127.0.0.1 sur le port 1234 | /api/v1/models | /v1/chat/completions |
| Ollama | 127.0.0.1 sur le port 11434 | /api/ps | /api/show puis /api/chat |

Raccord n’installe ni moteur ni modèle. Utiliser uniquement des modèles de conversation chargés en local, sans mode cloud ni relais. Le serveur tiers peut conserver des journaux ou relayer des demandes selon ses réglages. L’application ne fournit ni clé d’API ni identifiants de connexion.

La réponse s’affiche en texte simple. Un filtre rejette notamment les numéros, les liens, les explications trop longues et certaines formulations qui imposent un choix. Le filtre peut rejeter une réponse utile ou laisser passer une explication incorrecte. Aucune réponse ne modifie la priorité, les fichiers ou la sélection.
