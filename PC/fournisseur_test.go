package main

import (
	"context"
	"encoding/json"
	"io"
	"net/http"
	"slices"
	"strings"
	"testing"
	"time"
)

type fauxMoteur func(*http.Request) (*http.Response, error)

func (f fauxMoteur) RoundTrip(req *http.Request) (*http.Response, error) { return f(req) }

func moteurTest(t *testing.T, status int, reponses ...string) (localAPI, *[]string) {
	t.Helper()
	appels := []string{}
	return localAPI{fauxMoteur(func(req *http.Request) (*http.Response, error) {
		i := len(appels)
		if i >= len(reponses) {
			t.Fatalf("Appel superflu %d", i)
		}
		appels = append(appels, req.Method+" "+req.URL.String())
		if req.Header.Get("Authorization") != "" || req.Header.Get("Cookie") != "" || req.Header.Get("Accept-Encoding") != "identity" {
			t.Fatal("En-têtes")
		}
		deadline, ok := req.Context().Deadline()
		expected := 10 * time.Second
		if strings.Contains(req.URL.Path, "/chat") {
			expected = 90 * time.Second
		}
		if !ok || time.Until(deadline) > expected || time.Until(deadline) < expected-time.Second {
			t.Fatal("Délai")
		}
		if req.Body != nil {
			content, err := io.ReadAll(req.Body)
			req.Body.Close()
			if err != nil || strings.Contains(string(content), "PRIVÉ") {
				t.Fatal("Métadonnées retransmises")
			}
			if strings.Contains(req.URL.Path, "/chat") {
				var payload struct {
					Messages []map[string]string
					Stream   *bool
				}
				if json.Unmarshal(content, &payload) != nil || payload.Stream == nil || *payload.Stream || len(payload.Messages) != 2 {
					t.Fatal("Structure de la demande d’explication")
				}
				system, user := payload.Messages[0], payload.Messages[1]
				if system["role"] != "system" || system["content"] != modelSystem ||
					user["role"] != "user" || user["content"] != (priority{1, uniqueBest, true}).explanationPrompt() ||
					strings.ContainsAny(user["content"], "0123456789") || strings.Contains(string(content), "\"clues\"") {
					t.Error("Seul le constat abstrait peut parvenir au modèle")
				}
			}
		}
		return &http.Response{StatusCode: status, Body: io.NopCloser(strings.NewReader(reponses[i])), Header: http.Header{"Location": {"https://example.invalid"}}}, nil
	})}, &appels
}

const psJSON = `{"models":[{"model":"qwen:8b","size":1},{"model":"qwen:8b","size":1},{"model":"qwen:cloud","size":3},{"model":"m","size":true},{"model":"x","size":2,"details":{"remote":true}},{"name":"mistral","size":50},{"name":"bad","size":0}]}`
const showJSON = `{"capabilities":["completion"],"details":{"format":"gguf"},"system":"PRIVÉ"}`
const lmJSON = `{"models":[{"type":"llm","size_bytes":10,"loaded_instances":[{"id":"qwen/qwen3","config":{"temperature":1}},{"id":"m","config":{"is_cloud":true}}]},{"type":"llm","size_bytes":3,"loaded_instances":[]},{"type":"embedding","size_bytes":2,"loaded_instances":[{"id":"bad"}]}]}`

func TestChoixLocaux(t *testing.T) {
	a, _ := moteurTest(t, 200, psJSON, lmJSON)
	ids, err := a.models(context.Background(), "ollama")
	if err != nil || !slices.Equal(ids, []string{"qwen:8b", "mistral"}) {
		t.Fatal(ids, err)
	}
	ids, err = a.models(context.Background(), "lmstudio")
	if err != nil || !slices.Equal(ids, []string{"qwen/qwen3"}) {
		t.Fatal(ids, err)
	}
}
func TestExplicationsLocales(t *testing.T) {
	c := []Clue{{1, false}, {0, true}}
	a, calls := moteurTest(t, 200, psJSON, showJSON, `{"done":true,"message":{"content":"<think>PRIVÉ</think> La proximité des dossiers constitue un indice.","thinking":"PRIVÉ"}}`, lmJSON, `{"choices":[{"message":{"role":"assistant","content":"La proximité des dossiers constitue un indice.<analysis>PRIVÉ"}}]}`)
	ctx := context.Background()
	if s, err := a.ask(ctx, "ollama", "qwen:8b", c); err != nil || s != "La proximité des dossiers constitue un indice." {
		t.Fatal(s, err)
	}
	if s, err := a.ask(ctx, "lmstudio", "qwen/qwen3", c); err != nil || s != "La proximité des dossiers constitue un indice." {
		t.Fatal(s, err)
	}
	want := []string{"GET http://127.0.0.1:11434/api/ps", "POST http://127.0.0.1:11434/api/show", "POST http://127.0.0.1:11434/api/chat", "GET http://127.0.0.1:1234/api/v1/models", "POST http://127.0.0.1:1234/v1/chat/completions"}
	if !slices.Equal(*calls, want) {
		t.Fatal(*calls)
	}
}
func TestRefusMoteur(t *testing.T) {
	ctx := context.Background()
	c := []Clue{{1, false}, {0, true}}
	for _, payloads := range [][]string{
		{`{"models":[]}`}, {psJSON, `{"capabilities":["embedding"],"details":{"format":"gguf"}}`},
		{psJSON, `{"capabilities":["completion"],"remote_host":"PRIVÉ"}`},
		{psJSON, showJSON, `{"message":{"content":"PRIVÉ"},"model":"bad"}`},
		{psJSON, showJSON, `{"message":{"content":"PRIVÉ"},"done":false}`},
		{psJSON, showJSON, `{"message":{"content":"PRIVÉ"},"is_remote":true}`},
		{psJSON, showJSON, `{"message":{"content":"<think>PRIVÉ"}}`},
		{psJSON, showJSON, `{"error":"PRIVÉ"}`},
	} {
		a, calls := moteurTest(t, 200, payloads...)
		s, err := a.ask(ctx, "ollama", "qwen:8b", c)
		if s != "" || err == nil || strings.Contains(err.Error(), "PRIVÉ") || len(*calls) != len(payloads) {
			t.Fatal(err)
		}
	}
	a, _ := moteurTest(t, 200)
	for _, model := range []string{"", "../q", "https://h", "model:remote", "q:cloud", "C:/u", "q:1:2", "q\nm", "a/..", "m:abc/x", "/q", "a//m"} {
		if _, err := a.ask(ctx, "ollama", model, c); err == nil {
			t.Fatal(model)
		}
	}
	for _, bad := range [][]Clue{nil, {{1, false}}, {{-1, false}, {0, true}}, {{33, false}, {0, true}}, make([]Clue, 25)} {
		if _, err := a.ask(ctx, "ollama", "qwen", bad); err == nil {
			t.Error("Indices invalides")
		}
	}
	if _, err := a.models(ctx, "inconnu"); err == nil {
		t.Fatal("moteur inconnu")
	}
	if _, err := a.request(ctx, "ollama", "/autre", nil); err == nil {
		t.Fatal("route non autorisée")
	}
	for _, code := range []int{302, 401, 404, 429, 500} {
		a, _ := moteurTest(t, code, psJSON)
		if _, err := a.models(ctx, "ollama"); err == nil {
			t.Fatal(code)
		}
	}
	a, _ = moteurTest(t, 200, strings.Repeat(" ", (4<<20)+1))
	if _, err := a.models(ctx, "ollama"); err != modelTooLarge {
		t.Fatal("limite de réponse")
	}
}

func TestPriorityFor(t *testing.T) {
	// Les dix scénarios de comparaison et les cas limites de l’API.
	datasets := []struct {
		input    []int // une valeur négative désigne une piste retenue
		position int
		why      reason
	}{
		{[]int{3, 0}, 1, uniqueBest},
		{[]int{0, 3}, 2, uniqueBest},
		{[]int{2, 1}, 1, uniqueBest},
		{[]int{1, 2}, 2, uniqueBest},
		{[]int{-3, 2, 1}, 2, uniqueBest},
		{[]int{-3, 1, 2}, 3, uniqueBest},
		{[]int{2, 2}, 0, tiedBest},
		{[]int{0, 0}, 0, noClue},
		{[]int{-3, 1, 1}, 0, tiedBest},
		{[]int{-2, 0}, 0, noClue},
		{[]int{-3, -2}, 0, allTaken},
		{[]int{1, 1, 32}, 3, uniqueBest},
		{[]int{32, 1, 32}, 0, tiedBest},
		{[]int{32, -32}, 1, uniqueBest},
	}
	for i, tc := range datasets {
		clues := make([]Clue, len(tc.input))
		excluded := false
		for j, score := range tc.input {
			if score < 0 {
				clues[j] = Clue{-score, true}
				excluded = true
			} else {
				clues[j] = Clue{score, false}
			}
		}
		before := slices.Clone(clues)
		result, err := priorityFor(clues)
		if err != nil || result != (priority{tc.position, tc.why, excluded}) || !slices.Equal(clues, before) {
			t.Fatalf("Cas %d, priorité inattendue %+v", i+1, result)
		}
		prompt := result.explanationPrompt()
		if strings.Contains(prompt, "sont exclus du calcul") != (excluded && tc.why != allTaken) ||
			strings.Contains(prompt, "indéterminée") != (tc.position == 0) ||
			strings.ContainsAny(prompt+modelSystem, "0123456789/\\") {
			t.Errorf("Cas %d, constat inexact ou trop détaillé", i+1)
		}
	}
	// Même constat pour deux listes de tailles, d’ordres et de valeurs différents.
	a, _ := priorityFor([]Clue{{0, false}, {2, false}})
	b, _ := priorityFor([]Clue{{32, false}, {20, false}, {3, false}})
	if a.explanationPrompt() != b.explanationPrompt() {
		t.Error("La demande contient des détails inutiles")
	}
	c := make([]Clue, 24)
	c[23].Same = 32
	if result, err := priorityFor(c); err != nil || result.position != 24 {
		t.Error("Dernière position valide")
	}
}

func TestFiltreExplication(t *testing.T) {
	for _, valid := range []string{
		"Un nom identique ne confirme pas le contenu du média.",
		"Raccord compare les dossiers parents. La durée peut aider à vérifier la prise.",
		"Le choix reste incertain, car des dossiers peuvent avoir des noms similaires.",
		"Une piste à vérifier peut partager le même dossier parent.",
		"Le nom seul ne suffit pas. La personne peut vérifier le son dans son logiciel.",
		strings.Repeat("é", 600),
	} {
		if got, err := visibleModelAnswer(valid); err != nil || got != valid {
			t.Errorf("Explication légitime écartée, %v", err)
		}
	}
	for _, invalid := range []string{
		"Vérifie la première piste.", "Vérifiez la prise.", "Cherche P2.", "La piste B.", "Piste A.",
		"Le fichier numéro deux.", "Piste un.", "Choisis l’autre piste.", "La deuxième version.",
		"Tu devrais la prendre.", "Je l’ai vérifié.", "J’ai reconnu le contenu.", "C’est le bon média.",
		"La version est identique.", "Une piste est mieux placée. Puis sélectionne-la.",
		"Le chemin /tmp/test", "C:\\exemple", "exemple.invalid", "www.exemple", "<img>", "P００",
		"P\u200b1", "P²", "Un indice.\nClique ici.", "Le fichier Ambiance.wav.", strings.Repeat("é", 601),
	} {
		if got, err := visibleModelAnswer(invalid); got != "" || err != modelExplanation {
			t.Errorf("Filtre inopérant pour un exemple de longueur %d", len(invalid))
		}
	}
}

func TestRefusDecisionDesDeuxMoteurs(t *testing.T) {
	clues := []Clue{{1, false}, {0, true}}
	a, _ := moteurTest(t, 200, psJSON, showJSON, `{"message":{"content":"La piste P2."}}`, lmJSON,
		`{"choices":[{"message":{"content":"Choisis le second fichier."}}]}`)
	for _, engine := range [][2]string{{"ollama", "qwen:8b"}, {"lmstudio", "qwen/qwen3"}} {
		if got, err := a.ask(context.Background(), engine[0], engine[1], clues); got != "" || err != modelExplanation {
			t.Fatal("Une décision du modèle ne doit jamais être affichée")
		}
	}
}
