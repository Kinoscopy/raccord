package main

import (
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

func TestSession(t *testing.T) {
	s := creer("127.0.0.1:19876")
	origin := "http://" + s.host
	call := func(method, path, host, from, body string, code int) {
		t.Helper()
		r := httptest.NewRequest(method, path, strings.NewReader(body))
		r.Host = host
		r.Header.Set("Origin", from)
		r.Header.Set("Content-Type", "application/json")
		r.Header.Set("X-Raccord", "1")
		w := httptest.NewRecorder()
		s.ServeHTTP(w, r)
		if w.Code != code {
			t.Fatalf("%s reçu %d au lieu de %d", method, w.Code, code)
		}
		if code == 200 && (!strings.Contains(w.Body.String(), "Raccord") || w.Header().Get("Referrer-Policy") != "no-referrer" || w.Header().Get("Cache-Control") != "no-store") {
			t.Fatal("interface")
		}
	}
	call("GET", s.path, s.host, "", "", 200)
	call("GET", "/", s.host, "", "", 404)
	call("GET", s.path, "exemple.invalid", "", "", 404)
	call("POST", s.path+"ping", s.host, "https://exemple.invalid", "{}", 403)
	call("POST", s.path+"ping", s.host, origin, "{}", 204)
	call("POST", s.path+"models", s.host, origin, `{"provider":"autre"}`, 400)
	call("POST", s.path+"models", s.host, origin, `{"provider":"ollama","file":"x.wav"}`, 400)
	call("POST", s.path+"advise", s.host, origin, `{"provider":"ollama","model":"X","clues":[{"same":0}]}`, 400)
	call("POST", s.path+"advise", s.host, origin, `{"provider":"lmstudio","model":"X","clues":[{"same":-1,"taken":false},{"same":0,"taken":false}]}`, 400)
	for _, bad := range []string{
		`{}`, `null`, `{"same":0}`, `{"taken":true}`, `{"same":null,"taken":true}`,
		`{"same":1,"taken":null}`, `{"same":33,"taken":true}`, `{"same":0,"taken":false,"path":"x"}`,
	} {
		call("POST", s.path+"advise", s.host, origin,
			`{"provider":"ollama","model":"X","clues":[{"same":0,"taken":false},`+bad+`]}`, 400)
	}
	call("POST", s.path+"quit", s.host, origin, "{}", 204)
	select {
	case <-s.end:
	case <-time.After(time.Second):
		t.Fatal("arrêt impossible")
	}
}
