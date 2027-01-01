package main

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"io"
	"math"
	"net/http"
	"regexp"
	"slices"
	"strings"
	"time"
	"unicode"
)

// Clue circule entre la fenêtre et le service Raccord uniquement.
type Clue struct {
	Same  int  `json:"same"`
	Taken bool `json:"taken"`
}

type modelObject = map[string]any
type localAPI struct{ transport http.RoundTripper }

// Proxy nil, pas de jar, aucune redirection, ni compression, ni conservation.
var localBridge = localAPI{&http.Transport{DisableCompression: true, DisableKeepAlives: true, MaxResponseHeaderBytes: 65536}}

var (
	modelInvalid      = errors.New("Vérifie le moteur, le modèle et les pistes sélectionnées.")
	modelExplanation  = errors.New("Explication écartée. La priorité calculée par Raccord reste inchangée.")
	modelIncompatible = errors.New("La réponse du moteur local est incompatible ou incomplète.")
	modelTooLarge     = errors.New("La réponse dépasse les limites de Raccord.")
	modelDenied       = errors.New("La requête a été refusée ou le modèle ne semble pas local.")
	modelChanged      = errors.New("Le modèle a changé ou n’est plus chargé. Actualise la liste.")
	modelTimeout      = errors.New("Le moteur local n’a pas répondu à temps.")
	modelOffline      = errors.New("Moteur indisponible. Vérifie que le serveur fonctionne en local.")
)

func listModels(ctx context.Context, provider string) ([]string, error) {
	return localBridge.models(ctx, provider)
}

func askModel(ctx context.Context, provider, model string, clues []Clue) (string, error) {
	return localBridge.ask(ctx, provider, model, clues)
}

// La destination ne dépend jamais d'une valeur libre fournie par le projet ou le modèle.
func (a localAPI) request(ctx context.Context, provider, path string, body modelObject) (modelObject, error) {
	var endpoint string
	delay := 10 * time.Second
	switch {
	case provider == "lmstudio" && path == "/api/v1/models" && body == nil:
		endpoint = "http://127.0.0.1:1234/api/v1/models"
	case provider == "lmstudio" && path == "/v1/chat/completions" && body != nil:
		endpoint = "http://127.0.0.1:1234/v1/chat/completions"
		delay = 90 * time.Second
	case provider == "ollama" && path == "/api/ps" && body == nil:
		endpoint = "http://127.0.0.1:11434/api/ps"
	case provider == "ollama" && path == "/api/show" && body != nil:
		endpoint = "http://127.0.0.1:11434/api/show"
	case provider == "ollama" && path == "/api/chat" && body != nil:
		endpoint = "http://127.0.0.1:11434/api/chat"
		delay = 90 * time.Second
	default:
		return nil, modelInvalid
	}
	if a.transport == nil || ctx.Err() != nil {
		return nil, modelOffline
	}
	var reader io.Reader
	method := "GET"
	if body != nil {
		data, err := json.Marshal(body)
		if err != nil || len(data) > 1<<20 {
			return nil, modelInvalid
		}
		method = "POST"
		reader = bytes.NewReader(data)
	}
	ctx, cancel := context.WithTimeout(ctx, delay)
	defer cancel()
	req, err := http.NewRequestWithContext(ctx, method, endpoint, reader)
	if err != nil {
		return nil, modelInvalid
	}
	req.Header.Set("Accept", "application/json")
	req.Header.Set("Accept-Encoding", "identity")
	req.Header.Set("User-Agent", "Raccord")
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	// Un seul échange HTTP. RoundTrip ne suit jamais une redirection.
	resp, err := a.transport.RoundTrip(req)
	if err != nil {
		if errors.Is(ctx.Err(), context.DeadlineExceeded) {
			return nil, modelTimeout
		}
		return nil, modelOffline
	}
	defer resp.Body.Close()
	switch resp.StatusCode {
	case 401, 403, 407:
		return nil, errors.New("Le serveur demande une authentification. Raccord ne transmet aucun identifiant.")
	case 404, 405, 501:
		return nil, modelIncompatible
	case 408, 504:
		return nil, modelTimeout
	case 413:
		return nil, modelTooLarge
	case 429, 502, 503:
		return nil, modelOffline
	}
	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		return nil, modelDenied
	}
	const maximum = 4 << 20
	if resp.ContentLength > maximum {
		return nil, modelTooLarge
	}
	data, err := io.ReadAll(io.LimitReader(resp.Body, maximum+1))
	if ctx.Err() != nil {
		return nil, modelTimeout
	}
	if err != nil {
		return nil, modelIncompatible
	}
	if len(data) > maximum {
		return nil, modelTooLarge
	}
	var obj modelObject
	if json.Unmarshal(data, &obj) != nil || obj == nil {
		return nil, modelIncompatible
	}
	if obj["error"] != nil || !modelLocal(obj) {
		return nil, modelDenied
	}
	return obj, nil
}

var modelIDPattern = regexp.MustCompile("^[A-Za-z0-9][A-Za-z0-9._+@:/-]{0,159}$")
var modelNonLocal = regexp.MustCompile("(?i)cloud|remote|embed|lm[ _-]?link|://")

func modelIDOK(s string) bool {
	if !modelIDPattern.MatchString(s) || modelNonLocal.MatchString(s) || strings.Contains(s, "..") || strings.Contains(s, "//") || strings.Contains(s, "/.") || strings.ContainsAny(s[len(s)-1:], "/:@") {
		return false
	}
	_, suffix, _ := strings.Cut(s, ":")
	return !strings.ContainsAny(suffix, ":/")
}
func modelString(v any) string     { s, _ := v.(string); return s }
func modelChild(v any) modelObject { obj, _ := v.(modelObject); return obj }
func modelSize(v any) bool         { n, ok := v.(float64); return ok && n >= 1 && n == math.Trunc(n) }
func modelLocal(obj modelObject) bool {
	for name, v := range obj {
		key := strings.ReplaceAll(strings.ReplaceAll(strings.ToLower(name), "_", ""), "-", "")
		if strings.HasPrefix(key, "cloud") || strings.HasPrefix(key, "remote") || key == "isremote" || key == "iscloud" || key == "lmlink" || key == "islmlink" {
			if v != nil && v != false && v != "" {
				return false
			}
		}
		switch key {
		case "local", "islocal":
			if v != true {
				return false
			}
		case "location", "source", "provider", "backend", "format", "type", "host", "origin", "runner", "family":
			if modelNonLocal.MatchString(modelString(v)) {
				return false
			}
		}
	}
	return true
}
func modelChatCap(v any) bool {
	caps, _ := v.([]any)
	found := false
	for _, c := range caps {
		cap, ok := c.(string)
		if !ok || modelNonLocal.MatchString(cap) {
			return false
		}
		if cap == "completion" {
			found = true
		}
	}
	return found
}
func (a localAPI) models(ctx context.Context, provider string) ([]string, error) {
	path := "/api/ps"
	if provider == "lmstudio" {
		path = "/api/v1/models"
	}
	obj, err := a.request(ctx, provider, path, nil)
	if err != nil {
		return nil, err
	}
	items, ok := obj["models"].([]any)
	if !ok {
		return nil, modelIncompatible
	}
	if len(items) > 4096 {
		return nil, modelTooLarge
	}
	result := []string{}
	seen := map[string]bool{}
	add := func(id string) {
		if !seen[id] && modelIDOK(id) {
			seen[id] = true
			result = append(result, id)
		}
	}
	for _, entry := range items {
		item := modelChild(entry)
		if item == nil {
			return nil, modelIncompatible
		}
		if !modelLocal(item) || !modelLocal(modelChild(item["details"])) {
			continue
		}
		if provider == "lmstudio" {
			if item["type"] != "llm" || !modelSize(item["size_bytes"]) {
				continue
			}
			if key := item["key"]; key != nil && !modelIDOK(modelString(key)) {
				continue
			}
			loaded, _ := item["loaded_instances"].([]any)
			for _, v := range loaded {
				inst := modelChild(v)
				if modelLocal(inst) && modelLocal(modelChild(inst["config"])) {
					add(modelString(inst["id"]))
				}
			}
		} else {
			if !modelSize(item["size"]) {
				continue
			}
			name := modelString(item["name"])
			if item["name"] != nil && !modelIDOK(name) {
				continue
			}
			if cap := item["capabilities"]; cap != nil && !modelChatCap(cap) {
				continue
			}
			if item["model"] != nil {
				add(modelString(item["model"]))
			} else {
				add(name)
			}
		}
		if len(result) > 128 {
			return nil, modelTooLarge
		}
	}
	return result, nil
}

// Le moteur ne voit qu'un constat fixe. Ni scores, ni liste, ni numéro de piste.
// La priorité est recalculée ici, jamais lue dans un texte du modèle ou du client.
type reason uint8

const (
	uniqueBest reason = iota
	tiedBest
	noClue
	allTaken
)

type priority struct {
	position int // Rang dans la liste d'origine à partir de un. Zéro si indéterminé.
	reason   reason
	excluded bool
}

func priorityFor(clues []Clue) (priority, error) {
	if len(clues) < 2 || len(clues) > 24 {
		return priority{}, modelInvalid
	}
	var result priority
	best := -1
	for i, clue := range clues {
		if clue.Same < 0 || clue.Same > 32 {
			return priority{}, modelInvalid
		}
		if clue.Taken {
			result.excluded = true
			continue
		}
		switch {
		case clue.Same > best:
			best = clue.Same
			result.position = i + 1
		case clue.Same == best:
			result.position = 0
		}
	}
	switch {
	case best < 0:
		result.reason = allTaken
	case best == 0:
		result.reason, result.position = noClue, 0
	case result.position == 0:
		result.reason = tiedBest
	default:
		result.reason = uniqueBest
	}
	return result, nil
}

const modelSystem = "Tu aides à vérifier des médias dans un logiciel de montage. Seul Raccord établit la priorité. Raccord affiche déjà le constat et l’avertissement. Ton unique rôle est d’expliquer un contrôle pratique en français. Tu n’as pas accès aux fichiers. Aucun choix de piste, nom de fichier, numéro, lien, chemin, commande ou raisonnement interne."

func (p priority) explanationPrompt() string {
	var fact string
	switch p.reason {
	case uniqueBest:
		fact = "Un seul emplacement disponible partage le plus de dossiers consécutifs avec la référence, à partir du dossier parent. Il existe au moins un dossier commun."
	case tiedBest:
		fact = "Plusieurs emplacements disponibles partagent autant de dossiers consécutifs à partir du dossier parent. La priorité est indéterminée."
	case noClue:
		fact = "Aucun emplacement disponible ne partage le dossier parent de la référence. La priorité est indéterminée."
	case allTaken:
		fact = "Tous les emplacements ont déjà été retenus ailleurs. Aucune piste n’est disponible. La priorité est indéterminée."
	}
	if p.excluded && p.reason != allTaken {
		fact += "\nLes emplacements déjà retenus ailleurs sont exclus du calcul."
	}
	return fact + "\nÉcris une seule phrase en français, sans titre ni guillemets, en vingt mots maximum. Commence exactement par Comparer ou Écouter. Décris un geste suivi de « pour repérer » et d’un seul défaut observable par ce geste. Associe les durées à une coupure, les formes d’onde à un décalage ou l’écoute à un bruit. Ne nomme aucun fichier. Arrête la phrase au défaut. Évite toute décision, tout classement, toute action sur les fichiers et tout rappel du constat ou de l’avertissement."
}

func (a localAPI) ask(ctx context.Context, provider, model string, clues []Clue) (string, error) {
	if !modelIDOK(model) {
		return "", modelInvalid
	}
	result, err := priorityFor(clues)
	if err != nil {
		return "", err
	}
	models, err := a.models(ctx, provider)
	if err != nil {
		return "", err
	}
	if !slices.Contains(models, model) {
		return "", modelChanged
	}
	body := modelObject{"model": model, "stream": false, "messages": []modelObject{{"role": "system", "content": modelSystem}, {"role": "user", "content": result.explanationPrompt()}}}
	path := "/v1/chat/completions"
	if provider == "ollama" {
		info, err := a.request(ctx, provider, "/api/show", modelObject{"model": model})
		if err != nil {
			return "", err
		}
		details, metadata := modelChild(info["details"]), modelChild(info["model_info"])
		format := strings.ToLower(modelString(details["format"]))
		if !modelLocal(details) || !modelLocal(metadata) || !modelChatCap(info["capabilities"]) || (len(metadata) == 0 && format != "gguf" && format != "mlx" && format != "safetensors") {
			return "", modelIncompatible
		}
		path = "/api/chat"
		body["think"] = false
		body["options"] = modelObject{"temperature": 0.2, "num_predict": 400}
	} else {
		body["temperature"] = 0.2
		body["max_tokens"] = 400
	}
	reply, err := a.request(ctx, provider, path, body)
	if err != nil {
		return "", err
	}
	if actual := reply["model"]; actual != nil && actual != model {
		return "", modelChanged
	}
	message := modelChild(reply["message"])
	if provider == "lmstudio" {
		choices, _ := reply["choices"].([]any)
		if len(choices) == 0 {
			return "", modelIncompatible
		}
		message = modelChild(modelChild(choices[0])["message"])
	} else if done := reply["done"]; done != nil && done != true {
		return "", modelIncompatible
	}
	if role := message["role"]; role != nil && role != "assistant" {
		return "", modelIncompatible
	}
	return visibleModelAnswer(modelString(message["content"]))
}

const innerTag = "(?:think(?:ing)?|reasoning(?:_content)?|analysis|thoughts?)\\b"

var closeInner = regexp.MustCompile("(?i)</\\s*" + innerTag + "\\s*>")
var startInner = regexp.MustCompile("(?i)<\\s*/?\\s*" + innerTag + "|<\\|(?:channel|analysis|thinking)")

func visibleModelAnswer(s string) (string, error) {
	if len(s) > 128<<10 {
		return "", modelTooLarge
	}
	if matches := closeInner.FindAllStringIndex(s, -1); len(matches) > 0 {
		s = s[matches[len(matches)-1][1]:]
	}
	if i := startInner.FindStringIndex(s); i != nil {
		s = s[:i[0]]
	}
	text := []rune(strings.TrimSpace(strings.Map(func(r rune) rune {
		if r != '\n' && r != '\t' && (unicode.IsControl(r) || unicode.In(r, unicode.Cf)) {
			return -1
		}
		return r
	}, s)))
	if len(text) == 0 {
		return "", errors.New("Le modèle n’a pas fourni de réponse lisible.")
	}
	if len(text) > 600 || !explanationAllowed(string(text)) {
		return "", modelExplanation
	}
	return string(text), nil
}

// Filtre de forme, sans interprétation de la réponse. Le texte rendu reste
// purement informatif et ne revient jamais dans le calcul des priorités.
var namedOptionA = regexp.MustCompile(`(?i:(piste|prise|fichier|emplacement|option))\s+A([^a-zA-Z]|$)`)
var disallowedExplanation = []*regexp.Regexp{
	regexp.MustCompile(`[\p{N}/\\<>@#$~|_=:]|https?\b|www\.|[a-z]\.[a-z]`),
	regexp.MustCompile(`(^|[^a-z])(p|premiere?|seconde?|derniere?|[a-z]+ieme|choisi[a-z]*|selectionn[a-z]*|recommand[a-z]*|privilegi[a-z]*|prefere[a-z]*|opter|optez?|retiens|retenez|retenir|gardez|prends|prenez|tu (dois|devrais)|vous (devez|devriez)|il faut|je|moi|nous)([^a-z]|$)`),
	regexp.MustCompile(`(^|[.!?;,\n])\s*(puis |ensuite |donc |alors |a present )?(confirme|valide|verifie|compare|ouvre|clique|execute|lance|telecharge|installe|supprime|ecoute|examine|garde|utilise|copie|colle|controle|teste|lisez|lis)z?([^a-z]|$)`),
	regexp.MustCompile(`(^|[^a-z])(piste|prise|fichier|emplacement|option) (numero |lettre )?([b-z]|un|une|deux|trois|quatre|cinq|six|sept|huit|neuf|dix|onze|douze|treize|quatorze|quinze|seize|vingt)([^a-z]|$)`),
	regexp.MustCompile(`(^|[^a-z])j['’]|(^|[^a-z])(la bonne (piste|prise|version)|le bon (fichier|media|emplacement)|est (bien |certainement )?(le meme|la meme|identique|l['’]original|confirme|authentique)|sont (bien )?(identiques|les memes|confirmes)|avec certitude|sans (aucun )?doute|a coup sur|garantie?|prouve que|confirme que|correspond forcement)([^a-z]|$)`),
    regexp.MustCompile(`(^|[^a-z])(piste|prise|fichier|option|emplacement) (du haut|du bas|de droite|de gauche|a droite|a gauche)([^a-z]|$)|(^|[^a-z])(inutile de (verifier|comparer|controler)|pas besoin de (verifier|comparer|controler)|aucune verification n['’]est (necessaire|utile)|est (forcement|certainement) (la bonne|le bon)|choisis|selectionne|retiens|retenez|validez|confirmez|cliquez?|supprimez?|effacez?|deplacez?|renommez?|remplacez?|telechargez?|installez?|executez?)([^a-z]|$)|(^|[^a-z])(gard(e|er|ez)|valid(e|er|ez)|confirm(e|er|ez)|associ(e|er|ez)|reli(e|er|ez)|adopt(e|er|ez)|li(e|er|ez)|ouvr(e|ir|ez))(-l(a|e|es)| (plutot |maintenant )?((la|le|les|cette|ce|ces|cet|une|un) (piste|prise|fichier|emplacement|option|version|media)s?|celui|celle))([^a-z]|$)|(^|[^a-z])(la |le |les )(valider|confirmer|garder|retenir|choisir|associer|relier)([^a-z]|$)`),
	regexp.MustCompile(`(^|[^a-z])(favoris(e|ez|er|ons)|opte(ra|ras|rons|rez|ront)|retient|retenons|retiendra(i|s|it|ient|is|ons|ez|nt)?|conserv(e|ez|er|ons)|adopt(e|ez|er|ons)|prendr(e|a|ez|ons)|prenons|tranch(e|ez) en faveur de|a garder|ne (garde|gardez|garder|conserve|conservez|conserver) que|gard(e|er|ez) (uniquement|seulement|la plus|le plus)|remplacer (la|le|les|cette|ce)|garde[-‐‑]l(a|e|es))([^a-z]|$)`),
}

// Exception pour les impératifs de vérification. Une phrase entière doit
// décrire un contrôle précis. Une suite de mots ou une seconde phrase reste vérifiée.
var verificationSentence = regexp.MustCompile(`^(puis |ensuite )?((verifie|compare|controle|examine)z? (la duree|les durees|le format|les formats|le son|la forme d['’]onde|les formes d['’]onde|les metadonnees|la frequence d['’]echantillonnage|le nombre de canaux|le dossier parent|les dossiers parents|le chemin d['’]origine|les chemins d['’]origine)( du media| des medias| du fichier| des fichiers| des prises| des extraits)?|ecoutez? (un extrait|les extraits|le son|un passage|les prises|chaque extrait|chaque prise|les enregistrements))( dans (le|ton|votre) logiciel)?$`)

// Seule une phrase complète et bornée peut décrire une sélection passée
// ou une abstention. Aucun verbe n’est supprimé du texte présenté.
var descriptiveCheck = regexp.MustCompile(`^((comparer (la duree|les durees)( des (fichiers|medias|extraits)( (deja )?(selectionnes|choisis))?| des (prises|pistes|versions)( (deja )?(selectionnees|choisies))?)? (pour|afin de) (reperer|detecter|identifier|deceler) (une (coupure|coupe|prise tronquee|difference de longueur)|un (ecart|ecart de duree|extrait tronque)))|(comparer les formes d['’]onde( des (fichiers|medias|extraits)( (deja )?(selectionnes|choisis))?| des (prises|pistes|versions)( (deja )?(selectionnees|choisies))?)? (pour|afin de) (reperer|detecter|identifier|deceler) (un (decalage|silence|pic)|une (coupure|coupe|difference de niveau)))|(ecouter (le debut|la fin|un passage|le son|un extrait|les extraits|chaque prise)( des (fichiers|medias|extraits)( (deja )?(selectionnes|choisis))?| des (prises|pistes|versions)( (deja )?(selectionnees|choisies))?)? (pour|afin de) (reperer|detecter|identifier|deceler) (une (coupure|coupe|syllabe coupee|voix differente|difference de voix|saturation)|un (bruit|bruit de fond|silence|decalage|clic|mot coupe))))(,? sans ((choisir|selectionner|retenir) (de (prise|piste|version|fichier|media)|entre les (prises|pistes|versions|fichiers))|privilegier (une (prise|piste|version)|un (fichier|media))|faire de (choix|selection)))?[.]?$`)

func blockedExplanationRule(index int, folded string) bool {
	pattern := disallowedExplanation[index]
	if !pattern.MatchString(folded) {
		return false
	}
	if (index == 1 || index == 5) && descriptiveCheck.MatchString(checkedTypography(folded)) {
		return false
	}
	if index != 2 {
		return true
	}
	for _, sentence := range strings.FieldsFunc(folded, func(r rune) bool {
		return r == '.' || r == '!' || r == '?'
	}) {
		sentence = strings.TrimSpace(sentence)
		if pattern.MatchString(sentence) && !verificationSentence.MatchString(sentence) {
			return true
		}
	}
	return false
}

var otherColon = regexp.MustCompile(`[：﹕∶꞉]`)
var proseColon = regexp.MustCompile(`^[\p{Latin}\p{M}\p{Zs}…()«»‘’'“”,.?!;–—-]+:\p{Zs}+[\p{Latin}\p{M}\p{Zs}…()«»‘’'“”,.?!;–—-]+$`)
var checkStart = regexp.MustCompile(`^(comparer|ecouter|examiner|observer|controler|verifier|visionner|superposer|mesurer|inspecter|comparaison|verification|analyse|verifiez?|comparez?|examinez?|controlez?|ecoutez?|durees?|formes? d['’]onde|synchronisation|image|son|une (comparaison|ecoute|verification)|la (comparaison|duree|forme d['’]onde)|l['’]ecoute|le (son|controle))([ '’]|$)`)
var checkSubject = regexp.MustCompile(`(^|[^a-z])(durees?|longueurs?|ondes?|sons?|sonores?|audio|images?|video|visuel[a-z]*|extraits?|passages?|ecoutes?|ecouter|frequences?|canaux|rythmes?|spectres?|metadonnees|decalages?|silences?|coupures?|synchronisation|voix|montage|synchronisme|synchronis[a-z]*|bruits?|resolutions?|contrastes?|couleurs?|volumes?|amplitudes?)([^a-z]|$)`)
var unsafeColon = regexp.MustCompile(`(^|[^a-z])(https?|www|ftp|file|mailto|data|javascript|shell|bash|cmd|powershell|sudo|terminal|commandes?|scripts?|lien|url|formate[rz]?|detruire|detruisez|telecharg[a-z]*|install[a-z]*|execut[a-z]*|supprim[a-z]*|cliqu[a-z]*|appuie[rz]?|appuyez|lance[zr]?|ouvr[a-z]*|deplac[a-z]*|effac[a-z]*|renomm[a-z]*|remplac[a-z]*|copie[rz]?|colle[rz]?|gliss[a-z]*|valid[a-z]*|confirm(e|er|ez)|gard(e|er|ez)|reli(e|er|ez)|associ(e|er|ez)|modifie[rz]?|retir(e|er|ez)|choix|retenir|sauvegard[a-z]*|import(e|er|ez)|enregistr(e|er|ez)|conserv(e|er|ez)|accepte[zr]?|va|allez|il suffit de|aucune? (verification|controle) (n['’]est )?(utile|necessaire)|bonne (prise|piste|version)|certainement|forcement|sans erreur|celui|celle)([^a-z]|$)`)
var endsLabel = regexp.MustCompile(`(^| )(https?|www|file|mailto|ftp|data|javascript|[a-z])$`)
var afterColon = regexp.MustCompile(`^[a-z][a-z'’]+[ ,;.!?’-]`)

// Seule la copie de contrôle est adaptée. Les guillemets intérieurs
// ou dépareillés restent visibles pour la règle de forme.
func checkedTypography(s string) string {
	if strings.HasPrefix(s, "\"") && strings.HasSuffix(s, "\"") && strings.Count(s, "\"") == 2 {
		s = strings.Trim(s[1:len(s)-1], " ")
	}
	return strings.NewReplacer("\u2010", "-", "\u2011", "-").Replace(s)
}

// La copie de contrôle traite le signe comme une frontière de phrase.
// La réponse originale reste inchangée, y compris pour le contrôle de taille.
func punctuationCheck(text, folded string) string {
	if otherColon.MatchString(text) { return ":" }
	if !strings.Contains(text, ":") { return folded }
	text = checkedTypography(text)
	folded = checkedTypography(folded)
	pieces := strings.Split(folded, ":")
	if len(pieces) != 2 || !proseColon.MatchString(text) { return folded }
	left, right := strings.TrimSpace(pieces[0]), strings.TrimSpace(pieces[1])
	joined := left + " " + right
	if !checkStart.MatchString(left) || endsLabel.MatchString(left) ||
		!afterColon.MatchString(right) || !strings.Contains(right, " ") ||
		!checkSubject.MatchString(joined) || unsafeColon.MatchString(joined) {
		return folded
	}
	for i, pattern := range disallowedExplanation {
		// « un » ou « une » peut introduire la suite de la phrase. Les repères dans chaque partie restent contrôlés.
		if i == 3 && (strings.HasPrefix(right, "une ") || strings.HasPrefix(right, "un ")) { continue }
		if i != 2 && pattern.MatchString(joined) { return folded }
	}
	return left + ". " + right
}

func explanationAllowed(text string) bool {
	if namedOptionA.MatchString(strings.Join(strings.Fields(text), " ")) {
		return false
	}
	// Plier les diacritiques français pour le contrôle uniquement.
	folded := strings.Map(func(r rune) rune {
		switch {
		case unicode.IsMark(r):
			return -1
		case strings.ContainsRune("àáâäãå", r):
			return 'a'
		case strings.ContainsRune("èéêë", r):
			return 'e'
		case strings.ContainsRune("ìíîï", r):
			return 'i'
		case strings.ContainsRune("òóôöõ", r):
			return 'o'
		case strings.ContainsRune("ùúûü", r):
			return 'u'
		case r == 'ç':
			return 'c'
		case r == 'ÿ':
			return 'y'
		}
		return r
	}, strings.ToLower(text))
	folded = strings.Join(strings.Fields(strings.ReplaceAll(folded, "\n", ". ")), " ")
	folded = punctuationCheck(text, folded)
	for index := range disallowedExplanation {
		if blockedExplanationRule(index, folded) {
			return false
		}
	}
	return true
}
