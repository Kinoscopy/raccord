package main

import (
	"bytes"
	"io"
	"net/http"
	"net/url"
	"strings"
	"testing"
	"time"
)

// Vérifie le chargement de l'interface et l'arrêt. Aucune app ni aucun moteur n'est lancé.
func TestDemarrage(t *testing.T) {
	cli := &http.Client{Timeout: 3 * time.Second, Transport: &http.Transport{DisableKeepAlives: true}, CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }}
	var launch string
	err := lancer(func(addr string) bool {
		launch = addr
		if !strings.HasPrefix(addr, "http://127.0.0.1:") {
			t.Error("adresse")
			return false
		}
		r, e := cli.Get(addr)
		if e != nil {
			t.Error(e)
			return false
		}
		b, e := io.ReadAll(r.Body)
		r.Body.Close()
		if e != nil || !bytes.Equal(b, page) || r.StatusCode != 200 {
			t.Error("page locale absente")
			return false
		}
		u, _ := url.Parse(addr)
		for _, route := range []string{"ping", "quit"} {
			req, _ := http.NewRequest("POST", addr+route, strings.NewReader("{}"))
			req.Header.Set("Origin", "http://"+u.Host)
			req.Header.Set("Content-Type", "application/json")
			req.Header.Set("X-Raccord", "1")
			resp, e := cli.Do(req)
			if e != nil {
				t.Error(e)
				return false
			}
			resp.Body.Close()
			if resp.StatusCode != 204 {
				t.Error("échec", route)
				return false
			}
		}
		return true
	})
	if err != nil {
		t.Fatal(err)
	}
	if res, e := cli.Get(launch); e == nil {
		res.Body.Close()
		t.Fatal("service encore actif")
	}
}
