package main

import "testing"

// Oracle indépendant par comptage, sans réutiliser le classement de l'application.
func TestCombinaisons(t *testing.T) {
	total := 0
	for n := 2; n <= 5; n++ {
		for code := 0; code < 1<<(3*n); code++ {
			items := make([]Clue, n)
			slots := [4][]int{}
			ignored := false
			for i := range items {
				v := code >> (3 * i) & 7
				items[i] = Clue{v & 3, v >= 4}
				if items[i].Taken {
					ignored = true
					continue
				}
				slots[v] = append(slots[v], i+1)
			}
			expected := priority{0, allTaken, ignored}
			for score := 3; score >= 0; score-- {
				ids := slots[score]
				if len(ids) == 0 {
					continue
				}
				if score == 0 {
					expected.reason = noClue
				} else if len(ids) > 1 {
					expected.reason = tiedBest
				} else {
					expected.reason = uniqueBest
					expected.position = ids[0]
				}
				break
			}
			if got, err := priorityFor(items); err != nil || got != expected {
				t.Fatalf("écart %v %v %v", items, got, expected)
			}
			total++
		}
	}
	if total != 37440 {
		t.Fatal(total)
	}
	t.Log(total, "combinaisons conformes")
}
