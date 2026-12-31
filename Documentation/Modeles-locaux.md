# Un second avis sans copier-coller

Dans Raccord 1.2, un modèle peut t’indiquer quelle piste vérifier en premier quand plusieurs fichiers portent le même nom. Il ne voit ni ton projet ni les chemins. Il ne peut pas écouter une prise, identifier une version par son contenu ou rétablir un lien.

## Essayer sur un exemple fictif

1. Si tu as déjà un moteur local, active son serveur sur ce Mac et charge un modèle de conversation dans le moteur. Par exemple, une variante locale de Qwen ou de Mistral. Vérifie que le calcul reste bien sur cet ordinateur.
2. Dans Raccord, ouvre **Modèle local**, choisis **LM Studio** ou **Ollama**, puis clique sur **Actualiser**. Choisis un modèle dans la liste et ferme la fenêtre. La liste est relue à la demande. Aucune saisie d’identifiant n’est nécessaire.
3. Dans **À départager**, sélectionne **Interview 02.wav** et ouvre **Comparer**. Tu peux aussi choisir le moteur et le modèle ici.
4. Clique sur **Voir les indices** pour examiner la consigne de comparaison puis **Demander un avis**. La réponse apparaît à côté des pistes. **Annuler** interrompt l’attente. Le serveur peut avoir déjà reçu la demande.
5. Pour vérifier P1, clique sur sa ligne, puis sur **Retenir ce lien** si tu confirmes ton choix. Aucune réponse ne change la sélection. Vérifie toujours le contenu dans ton logiciel avant toute reconnexion.

![Comparaison de deux prises fictives avec un avis simulé](../docs/comparaison-1.2.png)

En démonstration aussi, le bouton **Demander un avis** sollicite le moteur que tu as sélectionné. L’avis sur l’illustration est un exemple écrit pour l’aperçu.

## Ce qui circule

Aucune requête au lancement, en ouvrant un document, en choisissant un moteur ou en consultant les indices. **Actualiser** demande la liste au moteur choisi. **Demander un avis** vérifie que le modèle figure encore dans cette liste, vérifie ses capacités pour Ollama et transmet une consigne fixe avec les indices des 2 à 24 pistes. Le numéro P1, P2, etc. reste le même si tu filtres la liste.

```text
P1 · dossiers concordants = 1 · disponible
P2 · dossiers concordants = 0 · disponible
```

Le compteur part du dossier parent et remonte jusqu’à la première différence. La disponibilité indique si tu as retenu cette piste pour une autre référence. La requête contient aussi l’identifiant du modèle, des instructions fixes sur la réponse et des réglages de génération. Les noms, chemins et extraits des médias ne sont pas inclus. Raccord affiche du texte brut et ne lance aucune action proposée par le modèle.

Raccord ne demande ni abonnement ChatGPT, ni compte, ni clé d’API. Un modèle exécuté sur ton Mac traite des tokens et utilise sa mémoire, sa puissance de calcul et de l’électricité. Cette opération n’appelle pas l’API OpenAI. Raccord ne lance pas de serveur et ne télécharge pas de modèle.

## Confidentialité du moteur

Raccord vise uniquement les deux adresses de boucle locale ci-dessous. Le moteur constitue un logiciel distinct qui peut garder des journaux ou relayer des demandes. Le filtrage écarte les indicateurs distants reconnus. Une adresse locale ne prouve pas que le calcul est local.

- **LM Studio** — vérifie que le modèle choisi est chargé sur ce Mac et que [LM Link](https://lmstudio.ai/docs/developer/core/lmlink) ne relaie pas la demande vers un autre appareil.
- **Ollama** — privilégie le [mode local sans cloud](https://docs.ollama.com/faq#how-do-i-disable-ollamas-cloud-features). Les modèles identifiés comme cloud sont exclus.

En cas de doute, poursuis la comparaison manuelle. Raccord ne lit ni ne modifie les réglages des moteurs.

## Si la liste est vide

| Situation | Suite possible |
| --- | --- |
| Serveur inaccessible | Vérifie que le moteur choisi écoute sur son adresse habituelle. Les ports personnalisés et le réseau local ne sont pas pris en charge. |
| Modèle téléchargé mais absent | Charge-le dans le moteur puis actualise. Les modèles déchargés, les identifiants atypiques et certains modèles sans métadonnées suffisantes peuvent être absents. |
| Accès protégé | Cette version ne gère pas les clés. Garde tes protections et compare les pistes manuellement. |
| Modèle changé ou déchargé | Actualise et sélectionne à nouveau le modèle. Aucun autre modèle ne prend le relais automatiquement. |
| Réponse vide ou délai dépassé | Essaie un modèle conversationnel plus léger ou continue sans IA. |

## Détails de la version 1.2.0

| Moteur | Adresse | Liste | Vérification et avis |
| --- | --- | --- | --- |
| LM Studio | `127.0.0.1:1234` | [GET /api/v1/models](https://lmstudio.ai/docs/developer/rest/list), instances chargées de type llm | [POST /v1/chat/completions](https://lmstudio.ai/docs/developer/openai-compat/chat-completions) |
| Ollama | `127.0.0.1:11434` | [GET /api/ps](https://docs.ollama.com/api/ps), modèles en mémoire | [POST /api/show](https://docs.ollama.com/api/show) puis [POST /api/chat](https://docs.ollama.com/api/chat) |

La liste dépend des réponses du serveur. De nouveaux modèles peuvent apparaître sans modifier Raccord si ces interfaces restent compatibles. Le contrôle juste avant la demande ne garantit pas que le serveur ne changera pas d’état ensuite. Deux appels réels à LM Studio ont été vérifiés avec des données fictives. Les essais Ollama [restent simulés](Ollama.md). [Portée de la vérification](Verification.md).

Le processus principal garde ses droits de lecture seule sur les fichiers choisis. Un service XPC séparé possède le droit macOS de connexion sortante, sans droit de lecture des fichiers sélectionnés. La restriction aux deux destinations est assurée par le code. L’autorisation réseau macOS est plus large. Le service utilise une session éphémère, sans cookies, cache ni identifiants enregistrés. Les redirections sont refusées. Limites de 10 secondes par vérification, 90 secondes pour la génération, 4 Mio par réponse HTTP et 1 500 caractères pour l’avis.

En fermant la comparaison tu effaces l’avis. Le modèle sélectionné reste en mémoire pour la suite de la session. **Effacer** ou quitter Raccord réinitialise ce choix.

Documentation des moteurs consultée le 30 décembre 2026. [Retour au guide](Guide.md)
