# Ollama · Contrat de Raccord 1.2

**30 décembre 2026.** Les 13 scénarios de `Tests/OllamaContractTests.swift` ont réussi sur Mac Apple Silicon. Le test fournit des réponses JSON fictives via `Providers.send`. Il compile uniquement le contrat partagé, l’adaptateur et le test. Aucun moteur, port, fichier de projet ou modèle réel n’intervient.

## Tu utilises déjà Ollama sur ce Mac ?

1. Si ton serveur est déjà actif, en mode local sans cloud, avec un modèle de conversation chargé, ouvre la démonstration de Raccord. Aucun projet personnel n’est utile.
2. Choisis **À départager → Interview 02.wav → Comparer** puis **Ollama → Actualiser**.
3. Sélectionne le modèle puis **Demander un avis**. Regarde si le modèle apparaît, si un avis lisible s’affiche et si le choix final reste manuel.
4. Si tu le souhaites, indique le résultat et la version d’Ollama dans **Issues → New issue → Test de Raccord**. Évite les identifiants personnalisés, extraits de réponse, noms, chemins, captures et journaux. Ne modifie pas les protections du serveur pour cet essai.

## Ce que les essais établissent

1. [GET /api/ps](https://docs.ollama.com/api/ps) fournit les modèles chargés. Les exemples Qwen et Mistral comportent des tailles supérieures à 4 Go et couvrent aussi le cas où `size_vram` vaut zéro. Une étiquette cloud explicite est écartée. Un alias ordinaire peut encore apparaître.
2. [POST /api/show](https://docs.ollama.com/api-reference/show-model-details) reçoit uniquement le nom du modèle. La déclaration d’un modèle ou hôte distant avec `remote_model` ou `remote_host` arrête la séquence avant la transmission des indices.
3. [POST /api/chat](https://docs.ollama.com/api/chat) reçoit deux messages, le modèle, `stream: false`, `think: false`, une température de 0,2 et une limite de 400 jetons. Le test contrôle les clés exactes, les indices fictifs et l’absence de reprise des données privées simulées de la fiche. Le [champ de réflexion](https://docs.ollama.com/capabilities/thinking) ne figure pas dans le résultat affiché.

## Limites de compatibilité et de confidentialité

Les [types officiels d’Ollama](https://github.com/ollama/ollama/blob/main/api/types.go) permettent d’omettre `capabilities` dans `ShowResponse`. Raccord exige une capacité explicite `completion`. Une réponse sans cette liste est donc refusée, même pour un modèle local. Ce cas est reproduit.

L’[API locale d’Ollama peut relayer une requête vers le cloud](https://docs.ollama.com/cloud). Si la première indication distante apparaît dans la réponse à la génération, Raccord écarte cette réponse, mais les indices ont déjà été transmis au moteur. L’essai couvre ce cas et ne prouve pas l’isolement d’un serveur réel. Pour un usage strictement local, consulter le [mode local exclusif d’Ollama](https://docs.ollama.com/faq#how-do-i-disable-ollamas-cloud-features). Aucune configuration du moteur n’a été modifiée.

## Reproduire sur macOS avec Swift

Depuis la racine du dépôt, dans un terminal ouvert pour l’essai, exécuter les commandes suivantes.

```sh
set -eu
mkdir -p .build/OllamaTests/tmp .build/OllamaTests/cache
export TMPDIR="$PWD/.build/OllamaTests/tmp"
/usr/bin/swiftc -swift-version 5 -target arm64-apple-macosx14.0 -warnings-as-errors \
  -module-cache-path "$PWD/.build/OllamaTests/cache" \
  Partage/Contracts.swift Moteur/Providers.swift Tests/OllamaContractTests.swift \
  -o .build/OllamaTests/ollama-contract
.build/OllamaTests/ollama-contract
```
