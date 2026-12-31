// Le seul contenu servi est l'interface embarquée. Aucun accès au disque.
package main

import (
	"context"
	"crypto/rand"
	_ "embed"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net"
	"net/http"
	"strings"
	"sync/atomic"
	"time"
)

//go:embed fenetre.html
var page []byte

// Un indice absent ou nul ne doit jamais devenir implicitement disponible.
type clueInput struct {
	Same  *int  `json:"same"`
	Taken *bool `json:"taken"`
}

type commande struct {
	Provider string      `json:"provider"`
	Model    string      `json:"model"`
	Clues    []clueInput `json:"clues"`
}
type session struct {
	host, path string
	touch      atomic.Int64
	busy       atomic.Bool
	end        chan struct{}
}

func (s *session) signal() { s.touch.Store(time.Now().Unix()) }
func creer(host string) *session {
	s := &session{host: host, path: "/" + rand.Text() + "/", end: make(chan struct{}, 1)}
	s.signal()
	return s
}
func (s *session) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	h := w.Header()
	h.Set("Content-Security-Policy", "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data:; connect-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'; object-src 'none'")
	h.Set("X-Content-Type-Options", "nosniff")
	h.Set("Referrer-Policy", "no-referrer")
	h.Set("Cache-Control", "no-store")
	h.Set("Cross-Origin-Resource-Policy", "same-origin")
	h.Set("Cross-Origin-Opener-Policy", "same-origin")
	h.Set("Permissions-Policy", "camera=(), microphone=(), geolocation=()")
	if r.Host != s.host || r.URL.IsAbs() || r.URL.RawQuery != "" || !strings.HasPrefix(r.URL.Path, s.path) {
		w.WriteHeader(404)
		return
	}
	route := strings.TrimPrefix(r.URL.Path, s.path)
	if r.Method == http.MethodGet && route == "" {
		if site := r.Header.Get("Sec-Fetch-Site"); site != "" && site != "none" && site != "same-origin" {
			w.WriteHeader(403)
			return
		}
		s.signal()
		h.Set("Content-Type", "text/html; charset=utf-8")
		w.Write(page)
		return
	}
	if r.Method != http.MethodPost || r.Header.Get("Origin") != "http://"+s.host || r.Header.Get("Content-Type") != "application/json" || r.Header.Get("X-Raccord") != "1" {
		w.WriteHeader(403)
		return
	}
	h.Set("Content-Type", "application/json; charset=utf-8")
	var q commande
	decoder := json.NewDecoder(http.MaxBytesReader(w, r.Body, 4096))
	decoder.DisallowUnknownFields()
	if decoder.Decode(&q) != nil || decoder.Decode(&struct{}{}) != io.EOF {
		w.WriteHeader(400)
		return
	}
	switch route {
	case "ping":
		s.signal()
		w.WriteHeader(204)
		return
	case "quit":
		w.WriteHeader(204)
		if f, ok := w.(http.Flusher); ok {
			f.Flush()
		}
		select {
		case s.end <- struct{}{}:
		default:
		}
		return
	case "models", "advise":
	default:
		w.WriteHeader(404)
		return
	}
	if q.Provider != "ollama" && q.Provider != "lmstudio" {
		w.WriteHeader(400)
		return
	}
	if !s.busy.CompareAndSwap(false, true) {
		w.WriteHeader(429)
		return
	}
	defer s.busy.Store(false)
	s.signal()
	var data any
	var err error
	if route == "models" {
		if q.Model != "" || len(q.Clues) != 0 {
			w.WriteHeader(400)
			return
		}
		data, err = listModels(r.Context(), q.Provider)
	} else {
		if len(q.Clues) < 2 || len(q.Clues) > 24 || len(q.Model) < 1 || len(q.Model) > 160 {
			w.WriteHeader(400)
			return
		}
		clues := make([]Clue, len(q.Clues))
		for i, c := range q.Clues {
			if c.Same == nil || c.Taken == nil || *c.Same < 0 || *c.Same > 32 {
				w.WriteHeader(400)
				return
			}
			clues[i] = Clue{Same: *c.Same, Taken: *c.Taken}
		}
		data, err = askModel(r.Context(), q.Provider, q.Model, clues)
	}
	if err != nil {
		json.NewEncoder(w).Encode(map[string]any{"error": err.Error()})
		return
	}
	json.NewEncoder(w).Encode(map[string]any{"data": data})
}
func lancer(ouvrir func(string) bool) error {
	l, e := net.Listen("tcp4", "127.0.0.1:0")
	if e != nil {
		return fmt.Errorf("La connexion locale est indisponible. Essaie la version HTML autonome.")
	}
	defer l.Close()
	s := creer(l.Addr().String())
	srv := &http.Server{Handler: s, ReadHeaderTimeout: 4 * time.Second, ReadTimeout: 8 * time.Second, WriteTimeout: 150 * time.Second, IdleTimeout: 30 * time.Second, MaxHeaderBytes: 8192, ErrorLog: log.New(io.Discard, "", 0)}
	done := make(chan error, 1)
	go func() { done <- srv.Serve(l) }()
	defer srv.Close()
	if !ouvrir("http://" + s.host + s.path) {
		return fmt.Errorf("Impossible d’ouvrir le navigateur par défaut. Essaie la version HTML autonome.")
	}
	tick := time.NewTicker(5 * time.Second)
	defer tick.Stop()
	for {
		select {
		case <-s.end:
			ctx, cancel := context.WithTimeout(context.Background(), time.Second)
			defer cancel()
			srv.Shutdown(ctx)
			return nil
		case <-done:
			return fmt.Errorf("La session locale a été interrompue.")
		case t := <-tick.C:
			if t.Unix()-s.touch.Load() > 180 && !s.busy.Load() {
				return nil
			}
		}
	}
}
