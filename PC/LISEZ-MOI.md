# Raccord 1.3.1 · Windows et HTML autonome

L’interface calcule le classement et la priorité en JavaScript et affiche la mise en garde de Raccord. Sur Windows, **Expliquer les contrôles** demande au modèle local une vérification concrète. La mise en garde reste visible si le serveur est indisponible ou si la réponse est écartée. Le service Go recalcule le constat depuis les indices avant de le transmettre au moteur. L’édition HTML portable fonctionne sans service et interdit les connexions réseau. Le champ de filtre n’affecte jamais le calcul.

## Construction depuis le dossier PC

Utiliser Python 3, Node.js pour la vérification des priorités, Clang compatible COFF et Go 1.26 ou ultérieur. Le projet emploie la bibliothèque standard sans dépendances externes.

```sh
python3 assembler.py
python3 ressources.py
node combinaisons.js
go test -buildvcs=false -count=1 ./...
GOOS=windows GOARCH=amd64 CGO_ENABLED=0 go build -buildvcs=false -trimpath -ldflags="-s -w -H=windowsgui -buildid=" -o Raccord.exe .
```

Utiliser GOARCH=arm64 pour un PC Windows ARM64. Joindre LICENCE-Go.txt aux exécutables. Le dossier parent reçoit Raccord-1.3.1-Portable.html. Le test de démarrage utilise un port temporaire sur 127.0.0.1 et le ferme. Les réponses LM Studio et Ollama sont simulées. Les scripts de test WebKit sont séparés de l’interface embarquée.

L’exécutable ouvre le navigateur par défaut sur une page locale. Utiliser **Quitter** pour arrêter le service. Les fichiers ne sont pas signés. Les tests sur les machines de GitHub ne couvrent pas les alertes et les réglages d’un PC personnel. Les limites et le contenu du message destiné au modèle sont détaillés dans le guide joint aux sources.
