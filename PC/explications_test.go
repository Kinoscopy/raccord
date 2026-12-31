package main

import (
	"encoding/json"
	"os"
	"testing"
)

func TestExplicationsCommunes(t *testing.T) {
	body, err := os.ReadFile("explications.json")
	var cases map[string][]string
	if err != nil || json.Unmarshal(body, &cases) != nil {
		t.Fatal("Exemples de test illisibles")
	}
	for _, group := range []string{"valid", "invalid"} {
		if len(cases[group]) == 0 {
			t.Fatal("Exemples de test absents")
		}
		for i, sample := range cases[group] {
			got, failure := visibleModelAnswer(sample)
			if group == "valid" && (failure != nil || got != sample) {
				t.Errorf("Vérification écartée, cas %d", i+1)
			}
			if group == "invalid" && (failure != modelExplanation || got != "") {
				t.Errorf("Conseil refusé attendu, cas %d", i+1)
			}
		}
	}
}
